# Green African Health Nations

A responsive multi-page website for Green African Health Nations, a Kenya-focused NGO / community-based organization working across community transformation, economic empowerment, environmental restoration and social advocacy.

## Technology

- React 18 and Vite
- React Router
- Lucide icons
- Supabase (authentication and data)
- Netlify deployment

## Local configuration

Create a `.env` file with the following public client settings:

```env
VITE_SUPABASE_URL=https://YOUR_PROJECT.supabase.co
VITE_SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_KEY
```

The public website can be previewed without Supabase credentials. Admin authentication and database-backed features require a configured Supabase project.

## Supabase setup

1. Create or select the organization's Supabase project.
2. Open the SQL Editor.
3. Run `supabase/schema.sql`.
4. Add `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` to the Netlify environment variables.
5. Create the first user through Supabase Authentication.
6. Add that user's UUID to `public.profiles` with the `super_admin` role using the SQL Editor.
7. Disable public sign-ups after the initial authorized staff accounts have been created, unless open registration is an intentional organizational policy.

## Netlify deployment

Build command: `npm run build`

Publish directory: `dist`

The included `netlify.toml` configures SPA route fallback.

## Content and integrity

All impact figures, project achievements, leadership details, registration information and contact details must be supplied and verified by the organization before publication. Placeholder examples must not be represented as actual results.

## Author

Developed by Mickoryn

© 2026 Mickoryn. All rights reserved.