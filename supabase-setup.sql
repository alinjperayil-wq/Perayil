-- Run this in your Supabase Dashboard -> SQL Editor

-- 1. Create the metadata table for Photo Dump entries
create table if not exists public.photo_dump (
  id uuid primary key default gen_random_uuid(),
  image_url text not null,
  storage_path text not null,
  caption text,
  uploaded_by text,
  created_at timestamptz not null default now()
);

-- Enable Row Level Security
alter table public.photo_dump enable row level security;

-- Allow anyone visiting the family website to view photos
create policy "Public read access for photo_dump"
  on public.photo_dump
  for select
  to anon, authenticated
  using (true);

-- Allow visitors to add new photo entries from the frontend
create policy "Public insert access for photo_dump"
  on public.photo_dump
  for insert
  to anon, authenticated
  with check (true);

-- 2. Create the public Storage bucket for uploaded photos
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'photodump',
  'photodump',
  true,
  10485760, -- 10 MB per photo
  array['image/jpeg', 'image/png', 'image/webp', 'image/gif', 'image/heic']
)
on conflict (id) do nothing;

-- Allow public viewing of images in the photodump bucket
create policy "Public read access for photodump bucket"
  on storage.objects
  for select
  to anon, authenticated
  using (bucket_id = 'photodump');

-- Allow uploading images to the photodump bucket
create policy "Public upload access for photodump bucket"
  on storage.objects
  for insert
  to anon, authenticated
  with check (bucket_id = 'photodump');
