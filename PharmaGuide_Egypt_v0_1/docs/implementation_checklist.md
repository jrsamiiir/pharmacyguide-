# Implementation checklist

## Step 1 — Accounts
- [ ] Create GitHub account and private repository.
- [ ] Create Supabase organization and development project.
- [ ] Create Lovable account and connect GitHub.
- [ ] Install Flutter SDK and Android Studio on a development computer.
- [ ] For local iOS builds, use macOS and Xcode. An iPhone alone is not enough to compile/sign a Flutter iOS app locally.

## Step 2 — Database
- [ ] Run the initial SQL migration.
- [ ] Confirm RLS is enabled on every exposed table.
- [ ] Create a separate reviewer/admin provisioning process (never allow users to self-assign privileged roles).
- [ ] Add approved source records and review workflow.
- [ ] Obtain permission/licensing for any external drug dataset.

## Step 3 — Mobile MVP
- [ ] Create Flutter project and add `supabase_flutter`.
- [ ] Configure Arabic/English localization.
- [ ] Implement authentication and profile.
- [ ] Connect published medicine search.
- [ ] Add medicine details with visible source and last-reviewed date.
- [ ] Add empty states for modules not yet implemented.

## Step 4 — Medical quality
- [ ] Establish pharmacist/physician editorial review.
- [ ] Verify drug identity, strength, form, route, country, and registration status.
- [ ] Distinguish generic equivalents from therapeutic alternatives.
- [ ] Validate dose calculators with independent test cases.
- [ ] Do not enable AI-generated patient-specific dosing in MVP.

## Step 5 — Production readiness
- [ ] Threat model and security testing.
- [ ] Privacy policy and consent flows.
- [ ] Backups, monitoring, incident response.
- [ ] App Store / Google Play policy review.
- [ ] Clinical and legal sign-off.
