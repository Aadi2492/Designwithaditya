# Aditya Designs — Website + CRM starter

Responsive static portfolio website, enquiry form, admin inbox and Supabase starter schema.

## Files
- `index.html` — public responsive website and enquiry form.
- `admin.html` — starter admin login and private lead inbox.
- `config.js` — public Supabase Project URL and publishable-key placeholders.
- `supabase/schema.sql` — CRM tables, indexes, grants and Row Level Security policies.

## Status
- Website source has been added to GitHub.
- Portfolio cards are labelled as concepts. Replace them with genuine, approved work before public launch.
- Contact form is prepared to insert leads into Supabase after configuration.
- Admin login and lead listing are starter functionality and are not yet active.
- Domain registration is intentionally deferred.

## Connect Supabase
1. Create or select your Supabase project.
2. Run `supabase/schema.sql` in the Supabase SQL Editor.
3. Copy the Project URL and publishable key (starts with `sb_publishable_`) from Project Settings → API.
4. Add those values to `config.js` and commit the change.
5. Create your admin Auth user. Grant `app_metadata.role = admin` only through a trusted owner-controlled process. Never use user-editable metadata or public signup to grant admin rights.
6. Test lead submission, RLS and admin login before using the site with real clients.

## Cloudflare Pages
Connect this repository to Cloudflare Pages. Choose no framework, leave the build command empty, and use the repository root (`/`) as the output directory.

## Before launch
- Replace the placeholder email in `index.html` with your business email.
- Replace concept cards with real project images and approved descriptions.
- Add a privacy notice and anti-spam/rate-limiting protection.
- Test mobile layouts, form submission, authentication and access policies.
- Register and connect `adityadesigns.in` later, as planned.

## Security
Never commit Supabase secret/service_role keys, passwords or customer data. Keep RLS enabled; public visitors can submit enquiries but cannot read them.
