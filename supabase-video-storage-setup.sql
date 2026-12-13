-- Run this once in Supabase: Dashboard -> SQL Editor -> New query -> Run
-- (safe to run again)
-- Creates a public bucket named "videos" with NO per-bucket size limit,
-- and lets the site upload/delete files in it.

insert into storage.buckets (id, name, public, file_size_limit)
values ('videos', 'videos', true, null)
on conflict (id) do update set public = true, file_size_limit = null;

drop policy if exists "videos public read"  on storage.objects;
drop policy if exists "videos anon upload"  on storage.objects;
drop policy if exists "videos anon delete"  on storage.objects;

create policy "videos public read"
  on storage.objects for select
  using (bucket_id = 'videos');

create policy "videos anon upload"
  on storage.objects for insert to anon
  with check (bucket_id = 'videos');

create policy "videos anon delete"
  on storage.objects for delete to anon
  using (bucket_id = 'videos');

-- NOTE: the overall limit is set in the dashboard, not SQL:
-- Storage -> Settings -> "Global file size limit"
-- Free plan: max 50 MB. Pro plan: up to 500 GB.
