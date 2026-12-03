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
