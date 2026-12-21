-- Make the ROYZIVGSB course PDFs readable by admin accounts only.
--
-- Run in Supabase SQL Editor AFTER per_user_pdf_uploads.sql.
-- Replaces the read policy from per_user_pdf_uploads.sql: the `royzivgsb/` folder
-- is no longer readable through the `allowed_pdf_users` allowlist, only by
-- profiles with is_admin = true. Per-user folders (`<user_id>/...`) are unchanged.
--
-- Admins are set in grant_admin_users.sql (public.profiles.is_admin).

drop policy if exists "practice_pdfs_private_read" on storage.objects;

create policy "practice_pdfs_private_read"
on storage.objects
for select
to authenticated
using (
  bucket_id = 'practice-pdfs-private'
  and (
    public.is_admin()
    or (storage.foldername(name))[1] = auth.uid()::text
  )
);

-- Optional cleanup: the allowlist is no longer used for PDFs.
-- delete from public.allowed_pdf_users where library_id = 'royzivgsb';

-- Verification
--   As an admin:      createSignedUrl('royzivgsb/lick-1-tabs.pdf', 3600) → ok
--   As a non-admin:   same call → error (object not found / policy violation)
--   Check who is admin:
--     select u.email from public.profiles p join auth.users u on u.id = p.id where p.is_admin;
