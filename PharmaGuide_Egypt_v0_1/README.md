# PharmaGuide Egypt — Starter v0.1.0

This is a starter scaffold, not a production medical database or a published app.

## Included
- `supabase/migrations/0001_initial_schema.sql`: initial PostgreSQL schema, review workflow, and baseline RLS.
- `mobile/`: minimal Flutter app shell with Arabic RTL navigation and search UI.
- `prompts/lovable_admin_prompt.md`: prompt for generating the web admin dashboard.
- `docs/implementation_checklist.md`: setup and acceptance checklist.

## Prerequisites
- Git + GitHub account
- Supabase account/project
- Flutter SDK and Android Studio for Android builds
- macOS + Xcode for local iOS builds (or a suitable cloud macOS build service)
- Cursor or another coding agent
- Lovable for the admin dashboard (optional; keep code synced to GitHub)

## First setup
1. Create a private GitHub repository named `pharmaguide-egypt`.
2. Create a Supabase project named `pharmaguide-egypt-dev`.
3. In Supabase SQL Editor, run `supabase/migrations/0001_initial_schema.sql`.
4. Create the Flutter app:
   ```bash
   cd mobile
   flutter create . --org com.pharmaguide
   ```
   If Flutter reports that the directory is not empty, create the project in a new directory and copy `lib/` and `pubspec.yaml` into it.
5. Add Supabase credentials at build time; never commit secrets:
   ```bash
   flutter run \
     --dart-define=SUPABASE_URL=YOUR_PROJECT_URL \
     --dart-define=SUPABASE_ANON_KEY=YOUR_PUBLISHABLE_KEY
   ```
6. Add `supabase_flutter` and run `flutter pub get`.
7. Connect Lovable to the same Supabase project for the admin dashboard. Use the prompt in `prompts/`.
8. Do not import medicine records until source rights, provenance, and pharmacist review are in place.

## Important
- No real medicine catalogue is included. Do not treat demo UI as medical advice.
- The `anon`/publishable key may be used in a client app only with correctly configured RLS.
- Never put Supabase `service_role`, OpenAI secret keys, payment secrets, or admin credentials in Flutter.
- Before production, add tests, backups, monitoring, privacy/legal review, security review, and clinical validation.
