# Eyeclimate Website

The public website and content-management portal for **Eyeclimate**, an Earth-observation company building decision-ready intelligence for methane emissions, wildlife monitoring, and environmental research.

The application is built with Next.js and Supabase. It includes the public marketing site, an interactive methane-emissions globe, a database-driven newsroom and publications area, authentication, profile management, and a protected editorial portal.

## Features

- Responsive public marketing website
- Interactive WebGL methane-emissions globe powered by `globe.gl`
- Database-driven articles, featured stories, newsroom filters, and publications
- Protected portal for creating, editing, publishing, archiving, and deleting content
- Email/password authentication and password updates through Supabase Auth
- Author profiles and article attribution
- Contact submissions with optional Google Forms, Supabase, and Slack delivery
- Dynamic sitemap, robots metadata, canonical URLs, Open Graph images, and structured data
- Optimized local images and long-lived browser caching for static assets

## Technology

- [Next.js 16](https://nextjs.org/) with the App Router and Turbopack
- [React 19](https://react.dev/)
- [TypeScript](https://www.typescriptlang.org/)
- [Tailwind CSS 4](https://tailwindcss.com/)
- [Supabase](https://supabase.com/) for authentication and PostgreSQL data
- [`globe.gl`](https://globe.gl/) and `d3-dsv` for the interactive emissions globe
- `react-markdown` and `remark-gfm` for article rendering

## Requirements

- Node.js 20 or later
- npm
- A Supabase project
- A Vercel account for the recommended production deployment

## Local setup

1. Clone the private repository and enter the project directory.

   ```bash
   git clone <repository-url>
   cd website
   ```

2. Install dependencies.

   ```bash
   npm install
   ```

3. Copy the environment template.

   ```bash
   copy .env.example .env.local
   ```

   On macOS or Linux, use `cp .env.example .env.local`.

4. Add the required values to `.env.local`.

5. Apply the SQL files in `supabase/migrations` to the linked Supabase project in filename order.

6. Start the development server.

   ```bash
   npm run dev
   ```

7. Open [http://localhost:3000](http://localhost:3000).

## Environment variables

Never commit `.env.local`, Supabase service-role credentials, or Slack webhook URLs. Variables prefixed with `NEXT_PUBLIC_` are intentionally available to browser code and must not contain secrets.

### Required

| Variable                               | Visibility | Purpose                                                                                   |
| -------------------------------------- | ---------- | ----------------------------------------------------------------------------------------- |
| `NEXT_PUBLIC_SUPABASE_URL`             | Public     | Supabase project URL                                                                      |
| `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY` | Public     | Supabase publishable/anonymous key used by browser and SSR clients                        |
| `NEXT_PUBLIC_SITE_URL`                 | Public     | Canonical production origin used by metadata, sitemap, structured data, and sharing links |

For the final production deployment, use:

```env
NEXT_PUBLIC_SITE_URL=https://eyeclimate.com
```

The application currently falls back to `https://eyeclimate.com` when this variable is absent. A temporary Vercel deployment will still work, but its canonical and sharing URLs will continue to point to `eyeclimate.com`.

### Contact integrations

| Variable                                     | Visibility  | Purpose                                    |
| -------------------------------------------- | ----------- | ------------------------------------------ |
| `SUPABASE_SECRET_KEY`                        | Server only | Inserts contact inquiries into Supabase    |
| `SUPABASE_SERVICE_ROLE_KEY`                  | Server only | Legacy fallback for `SUPABASE_SECRET_KEY`  |
| `SLACK_CONTACT_WEBHOOK_URL`                  | Server only | Sends contact notifications to Slack       |
| `NEXT_PUBLIC_GOOGLE_FORM_ACTION`             | Public      | Optional Google Forms submission endpoint  |
| `NEXT_PUBLIC_GOOGLE_FORM_NAME_ENTRY`         | Public      | Google Forms name field identifier         |
| `NEXT_PUBLIC_GOOGLE_FORM_ORGANIZATION_ENTRY` | Public      | Google Forms organization field identifier |
| `NEXT_PUBLIC_GOOGLE_FORM_EMAIL_ENTRY`        | Public      | Google Forms email field identifier        |
| `NEXT_PUBLIC_GOOGLE_FORM_MESSAGE_ENTRY`      | Public      | Google Forms message field identifier      |

Contact integrations are handled by `app/api/contact/route.ts`. Configure only the destinations the deployment should use.

## Supabase setup

Database migrations live in `supabase/migrations` and should be applied in order:

1. `202608190001_auth_profiles.sql`
2. `202608190002_articles.sql`
3. `202608190003_featured_articles.sql`
4. `202608200001_contact_inquiries.sql`
5. `202608220001_publications.sql`

The migrations create the profile, article, featured-article, contact-inquiry, and publication structures together with their access policies.

In Supabase Auth, configure the local and deployed callback URLs used by `/auth/callback`. Add the Vercel production URL, any approved preview URLs, and eventually `https://eyeclimate.com` to the allowed redirect URLs.

## Content portal

Authenticated users can access `/portal` to manage:

- Articles and drafts
- Published, featured, and archived status
- Publications and external paper links
- Profile information and passwords
- Confirmed deletion of articles and publications

Public pages only query content intended for publication. Changes made through the portal revalidate the relevant homepage, newsroom, article, and publication routes.

## Main routes

| Route                     | Description                                             |
| ------------------------- | ------------------------------------------------------- |
| `/`                       | Homepage and interactive emissions globe                |
| `/about`                  | Company story, team, advisors, values, and publications |
| `/news`                   | Featured news presentation                              |
| `/newsroom`               | Published article index with dynamic category filters   |
| `/news/[slug]`            | Published article page                                  |
| `/contact`                | Contact and demo inquiry page                           |
| `/product/methanemapper`  | MethaneMapper product page                              |
| `/product/wildlifemapper` | WildlifeMapper product page                             |
| `/portal`                 | Authenticated editorial portal                          |
| `/profile`                | Authenticated user profile and password management      |

## Available scripts

```bash
npm run dev      # Start the development server
npm run lint     # Run ESLint
npm run build    # Create and validate the production build
npm start        # Serve the completed production build
```

Before opening a pull request or deploying, run:

```bash
npm run lint
npm run build
```

## Static assets and caching

Public assets are stored under `public/`:

- `public/images` — brand, team, advisor, and globe imagery
- `public/figma` — optimized page and case-study assets
- `public/partners` — monochrome partner logos
- `public/data_emissions.csv` — methane-emissions data used by the globe

`next.config.ts` applies one-year immutable browser caching to local images, partner assets, Figma assets, and the emissions CSV. When replacing a previously deployed asset, prefer a new versioned filename so returning visitors do not retain the old file.

The interactive globe is initialized after the browser load event. Its images, data, and compiled JavaScript are cached by the browser, although WebGL must be initialized again when the component remounts.

## Deploying to Vercel

1. Import the private Git repository into Vercel.
2. Keep the framework preset as **Next.js**.
3. Add all required environment variables under **Project → Settings → Environment Variables**.
4. Deploy the project.
5. Add the generated Vercel URL to the Supabase Auth redirect allowlist.
6. Verify login, portal access, contact delivery, article pages, `/robots.txt`, and `/sitemap.xml`.
7. When ready, connect `eyeclimate.com` to the Vercel project and add its authentication callback URL in Supabase.
8. Confirm `NEXT_PUBLIC_SITE_URL=https://eyeclimate.com`, then redeploy.

Do not rely on `.env.local` during deployment; Vercel does not receive that local file automatically.

## SEO and performance

The project includes:

- Per-page metadata and canonical URLs
- Dynamic Open Graph images and article social metadata
- Organization, website, and article structured data
- Dynamic `robots.txt` and `sitemap.xml`
- Incremental static regeneration for public database-driven pages
- WebP image assets and Next.js image optimization
- Cached globe textures and public static resources

The WebGL globe is intentionally a visually rich feature and has a measurable client-side JavaScript cost. Test performance against a production build (`npm run build` followed by `npm start`) rather than the development server.

## Security notes

- Keep all webhook URLs and privileged Supabase keys server-only.
- Never expose a Supabase service-role or secret key through a `NEXT_PUBLIC_` variable.
- A private repository does not make committed credentials safe; Git history and repository collaborators can still access them.
- Rotate any credential that has been pasted into chat, logs, issues, or source control.
- Review Supabase row-level security policies before granting portal access to additional users.

## Project structure

```text
app/                    Next.js routes, layouts, metadata, and server actions
components/             Reusable UI and interactive components
lib/                    Site URL helpers, content queries, and Supabase clients
public/                 Images, logos, globe textures, and public data
supabase/migrations/    Database schema and policy migrations
next.config.ts          Next.js image and cache configuration
proxy.ts                Supabase session refresh and route handling
```

## License

This is a private Eyeclimate project. No license is granted for external use, redistribution, or modification unless explicitly authorized by Eyeclimate.
