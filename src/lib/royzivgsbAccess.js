/** Lowercased emails allowed to use the private practice log (session entries sync in user_data). */
const PRACTICE_LOG_ALLOWED_EMAILS = new Set(
  ['ohadybmusic@gmail.com', 'baston123@gmail.com'].map((e) => e.trim().toLowerCase()),
)

/**
 * Gate for the ROYZIVGSB course PDFs: admin accounts only (profiles.is_admin).
 * This is the UI gate. The real gate is Storage RLS in
 * supabase/royzivgsb_admin_only.sql — the files live only in the private bucket.
 *
 * @param {{ isAdmin?: boolean } | null | undefined} ctx
 */
export function canAccessRoyzivGsbSheetLibrary(ctx) {
  return Boolean(ctx?.isAdmin)
}

/** Gate for the private practice log. */
export function canUsePrivatePracticeLog(email) {
  if (!email) return false
  return PRACTICE_LOG_ALLOWED_EMAILS.has(String(email).trim().toLowerCase())
}
