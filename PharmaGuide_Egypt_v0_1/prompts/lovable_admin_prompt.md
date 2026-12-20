Build a responsive Arabic-first RTL administration dashboard named PharmaGuide Egypt Admin.

Connect to the owner's existing Supabase project. Do not create a disconnected mock backend.

Roles:
- administrator
- scientific_reviewer
- content_editor
- read_only_auditor

Never allow public users to self-assign privileged roles.

Screens:
1. Overview dashboard: medicine counts by review status, pending reviews, recent alerts, data freshness.
2. Medicines: search, filters by country/manufacturer/status/form, create/edit draft records.
3. Ingredients and manufacturers.
4. Medicine ingredient composition.
5. References and source licensing records.
6. Medicine information sections with source attribution.
7. Alternatives: distinguish generic equivalent, pharmaceutical alternative, therapeutic alternative.
8. Interactions: severity, mechanism, clinical effect, management, source, reviewer.
9. Safety alerts.
10. Review queue: draft -> in_review -> approved/rejected -> archived.
11. Audit log.
12. Import jobs with validation report and duplicate detection.

Design:
- Professional medical SaaS dashboard.
- Arabic RTL by default, English switch.
- White background, navy/blue accents, accessible contrast.
- Responsive desktop/tablet/mobile.
- Clear review status chips and source/date visibility.

Critical safety rules:
- Only approved records can be published.
- Every clinical claim must have a source and review date.
- Do not generate or invent medicine records.
- Do not scrape restricted databases.
- Do not expose service-role keys in frontend code.
- Use server-side functions for privileged writes.
- Enforce Supabase RLS; frontend role checks are not security.
- Show explicit warning before archiving or withdrawing a record.

Deliver working CRUD screens connected to Supabase, schema-aware validation, loading/error/empty states, and audit events. Do not use fake clinical data. If no data exists, show a clear empty state.
