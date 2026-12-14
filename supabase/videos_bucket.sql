-- ============================================================
-- Dec 14: coach exercise videos. PUBLIC bucket (clients play them from
-- a plan without a signed link), like exercise photos in `avatars`.
-- Max 50 MB (the free plan's limit per file), mp4 / mov only.
-- Each coach writes only in the folder named after their Firebase uid:
--   videos/{uid}/exercises/{exerciseId}.mp4
-- Uses public.firebase_uid() from storage_policies.sql (already created).
-- ============================================================
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('videos', 'videos', true, 52428800, array['video/mp4', 'video/quicktime'])
on conflict (id) do update
  set public = excluded.public,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "videos: read own" on storage.objects;
drop policy if exists "videos: upload own" on storage.objects;
drop policy if exists "videos: replace own" on storage.objects;
drop policy if exists "videos: delete own" on storage.objects;

create policy "videos: read own" on storage.objects
  for select to anon, authenticated
  using (bucket_id = 'videos'
         and (storage.foldername(name))[1] = public.firebase_uid());

create policy "videos: upload own" on storage.objects
  for insert to anon, authenticated
  with check (bucket_id = 'videos'
              and (storage.foldername(name))[1] = public.firebase_uid());

create policy "videos: replace own" on storage.objects
  for update to anon, authenticated
  using (bucket_id = 'videos'
         and (storage.foldername(name))[1] = public.firebase_uid())
  with check (bucket_id = 'videos'
              and (storage.foldername(name))[1] = public.firebase_uid());

create policy "videos: delete own" on storage.objects
  for delete to anon, authenticated
  using (bucket_id = 'videos'
         and (storage.foldername(name))[1] = public.firebase_uid());
