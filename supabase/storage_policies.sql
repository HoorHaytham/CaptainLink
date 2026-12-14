-- CaptainLink: Supabase Storage setup. Paste into Supabase → SQL Editor → Run.
-- Safe to run again (drops and recreates the policies).
--
-- Who is the user? The app sends its FIREBASE login token to Supabase
-- (third-party auth). Supabase checks the token's signature with Google,
-- then these rules read who it belongs to.
-- Firebase tokens have no `role: authenticated` claim (adding one needs
-- paid Cloud Functions), so requests run as the `anon` role. That's why the
-- policies don't trust the role: they check the token's issuer + audience
-- (= it's from OUR Firebase project) and use its `sub` (= Firebase uid).

-- 1) Bucket for profile photos. Public = anyone with the link can VIEW
--    the image (like a profile picture on any app). Writing is locked below.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('avatars', 'avatars', true, 2097152, array['image/jpeg', 'image/png'])
on conflict (id) do update
  set public = excluded.public,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

-- 2) Firebase uid of the caller, or NULL if the token isn't from our project.
create or replace function public.firebase_uid()
returns text
language sql
stable
as $$
  select case
    when auth.jwt() ->> 'iss' = 'https://securetoken.google.com/captain-link-c95e6'
     and auth.jwt() ->> 'aud' = 'captain-link-c95e6'
    then auth.jwt() ->> 'sub'
  end
$$;

-- 3) Each user may only touch files inside the folder named after their uid:
--    avatars/{uid}/avatar.jpg
drop policy if exists "avatars: read own" on storage.objects;
drop policy if exists "avatars: upload own" on storage.objects;
drop policy if exists "avatars: replace own" on storage.objects;
drop policy if exists "avatars: delete own" on storage.objects;

create policy "avatars: read own" on storage.objects
  for select to anon, authenticated
  using (bucket_id = 'avatars'
         and (storage.foldername(name))[1] = public.firebase_uid());

create policy "avatars: upload own" on storage.objects
  for insert to anon, authenticated
  with check (bucket_id = 'avatars'
              and (storage.foldername(name))[1] = public.firebase_uid());

create policy "avatars: replace own" on storage.objects
  for update to anon, authenticated
  using (bucket_id = 'avatars'
         and (storage.foldername(name))[1] = public.firebase_uid())
  with check (bucket_id = 'avatars'
              and (storage.foldername(name))[1] = public.firebase_uid());

create policy "avatars: delete own" on storage.objects
  for delete to anon, authenticated
  using (bucket_id = 'avatars'
         and (storage.foldername(name))[1] = public.firebase_uid());

-- ============================================================
-- Step 8: progress photos. PRIVATE bucket: no public links; the app asks
-- for a short-lived signed link, which only works if a policy below
-- lets that user read the file.
--   {clientUid}/{id}.jpg                      the client's own (private)
--   shared/{coachUid}/{clientUid}/{id}.jpg    a copy "sent to coach"
-- "Stop sharing" deletes the copy, so the coach really loses access.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('progress', 'progress', false, 5242880, array['image/jpeg', 'image/png'])
on conflict (id) do update
  set public = excluded.public,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "progress: own files" on storage.objects;
drop policy if exists "progress: client writes shared copy" on storage.objects;
drop policy if exists "progress: client reads shared copy" on storage.objects;
drop policy if exists "progress: client deletes shared copy" on storage.objects;
drop policy if exists "progress: coach reads shared" on storage.objects;

-- Own folder: read, upload, replace, delete.
create policy "progress: own files" on storage.objects
  for all to anon, authenticated
  using (bucket_id = 'progress'
         and (storage.foldername(name))[1] = public.firebase_uid())
  with check (bucket_id = 'progress'
              and (storage.foldername(name))[1] = public.firebase_uid());

-- shared/{coach}/{client}/…: the CLIENT (3rd folder) creates and removes it…
create policy "progress: client writes shared copy" on storage.objects
  for insert to anon, authenticated
  with check (bucket_id = 'progress'
              and (storage.foldername(name))[1] = 'shared'
              and (storage.foldername(name))[3] = public.firebase_uid());

create policy "progress: client reads shared copy" on storage.objects
  for select to anon, authenticated
  using (bucket_id = 'progress'
         and (storage.foldername(name))[1] = 'shared'
         and (storage.foldername(name))[3] = public.firebase_uid());

create policy "progress: client deletes shared copy" on storage.objects
  for delete to anon, authenticated
  using (bucket_id = 'progress'
         and (storage.foldername(name))[1] = 'shared'
         and (storage.foldername(name))[3] = public.firebase_uid());

-- …and the COACH (2nd folder) can only read it.
create policy "progress: coach reads shared" on storage.objects
  for select to anon, authenticated
  using (bucket_id = 'progress'
         and (storage.foldername(name))[1] = 'shared'
         and (storage.foldername(name))[2] = public.firebase_uid());

-- ============================================================
-- Step 9: chat images + voice notes. PRIVATE bucket.
--   {linkId}/{senderUid}/{id}.jpg | .m4a      linkId = {coachUid}_{clientUid}
-- Firebase uids never contain "_", so split_part() gives back the two
-- people of the link: both may READ, only the sender writes/deletes in
-- their own folder. (Firestore rules still decide who may SEND.)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('chat', 'chat', false, 10485760,
        array['image/jpeg', 'image/png', 'audio/mp4', 'audio/aac', 'audio/m4a'])
on conflict (id) do update
  set public = excluded.public,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "chat: members read" on storage.objects;
drop policy if exists "chat: sender uploads" on storage.objects;
drop policy if exists "chat: sender deletes" on storage.objects;

create policy "chat: members read" on storage.objects
  for select to anon, authenticated
  using (bucket_id = 'chat'
         and public.firebase_uid() in (
           split_part((storage.foldername(name))[1], '_', 1),
           split_part((storage.foldername(name))[1], '_', 2)));

create policy "chat: sender uploads" on storage.objects
  for insert to anon, authenticated
  with check (bucket_id = 'chat'
              and (storage.foldername(name))[2] = public.firebase_uid()
              and public.firebase_uid() in (
                split_part((storage.foldername(name))[1], '_', 1),
                split_part((storage.foldername(name))[1], '_', 2)));

create policy "chat: sender deletes" on storage.objects
  for delete to anon, authenticated
  using (bucket_id = 'chat'
         and (storage.foldername(name))[2] = public.firebase_uid());

-- ============================================================
-- Step 12: assessment files (PDF report or images) + photos. PRIVATE.
--   {linkId}/{assessmentId}/report.pdf | photo_….jpg
-- Both people of the link may READ; only the COACH (first part of the
-- link id) uploads, replaces and deletes. Firestore rules still decide
-- who may create an assessment (Pro coach, active link).
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('assessments', 'assessments', false, 10485760,
        array['application/pdf', 'image/jpeg', 'image/png'])
on conflict (id) do update
  set public = excluded.public,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "assessments: members read" on storage.objects;
drop policy if exists "assessments: coach writes" on storage.objects;

create policy "assessments: members read" on storage.objects
  for select to anon, authenticated
  using (bucket_id = 'assessments'
         and public.firebase_uid() in (
           split_part((storage.foldername(name))[1], '_', 1),
           split_part((storage.foldername(name))[1], '_', 2)));

-- for all = insert, update (upsert) and delete; the coach only.
create policy "assessments: coach writes" on storage.objects
  for all to anon, authenticated
  using (bucket_id = 'assessments'
         and split_part((storage.foldername(name))[1], '_', 1) = public.firebase_uid())
  with check (bucket_id = 'assessments'
              and split_part((storage.foldername(name))[1], '_', 1) = public.firebase_uid());

-- Exercise videos (Dec 14): see videos_bucket.sql (run it once in the SQL editor).
