# Kadoma District Darts Association — Website & League Management System

A responsive, mobile-first KDDA public website and Node.js/Express + PostgreSQL management portal. The interface is updated to the five supplied KDDA visual proposals. It follows the public information architecture of kadomadistrictdartsassociation.com and adds club-level management, automatic league standings, player records, fixtures/results, tournaments, venues, documents, payments, reports and backup export.

## Requirements
- Node.js 20+
- PostgreSQL 14+

## Local installation (Windows PowerShell)
1. Install Node.js and PostgreSQL.
2. Create a database:
   ```powershell
   psql -U postgres
   CREATE DATABASE kdda_db;
   \q
   ```
3. Copy `.env.example` to `.env` and update `DATABASE_URL`, `JWT_SECRET`, and the initial admin credentials. Use a unique random JWT secret of 32+ characters.
4. Install packages and initialise the database:
   ```powershell
   npm install
   npm run db:init
   npm run db:seed
   npm run dev
   ```
5. Open http://localhost:3000

Initial admin email/password are the values in `.env` (`ADMIN_EMAIL` / `ADMIN_PASSWORD`). Change the password before exposing the application publicly. The seed script will not overwrite an existing account.

## Main functionality
- Public home, standings, fixtures/results, player stats, tournament list, venues, documents and association information.
- JWT authentication and role-based access (`admin`, `club_manager`, `scorer`).
- Club and player registration; club managers can add players for their assigned club.
- Match creation and result submission with an administrator approval queue. Submitted results remain pending until an administrator approves them; only completed/approved matches count toward public standings. League table: 3 points per win, then score difference and scores-for as tie-breakers.
- Tournament and venue creation, document links, payment recording, basic reports and JSON backup export.
- Responsive, mobile-first navigation and searchable public tables; touch-friendly score steppers; installable PWA shell with service-worker caching; offline result drafts are stored on the scoring device and submitted for approval when connectivity returns.

## Important setup notes
- Create a season in PostgreSQL before adding game weeks. Example:
  ```sql
  INSERT INTO seasons(name, year, active) VALUES ('2027 Season', 2027, true);
  ```
- Create game weeks in the dashboard, then add matches by calling `POST /api/matches` as an admin. The dashboard includes match-result entry for existing match IDs.
- `club_manager` accounts must be assigned a `club_id` when created. `scorer` accounts can submit match results.
- Public standings use completed matches in the active season. Ensure only verified results are marked completed. For stricter approval workflows, extend the result submission endpoint to require admin approval before completion.
- Document uploads are stored as URLs. Use managed object storage (e.g. S3-compatible storage) for uploaded PDFs/images rather than storing files in the database.
- Payment module records payments; it does not process card/mobile-money transactions. Integrate a payment provider separately before accepting online payments.

## Deployment
Deploy the Node application to a Node-compatible host (Render, Railway, Fly.io, VPS, etc.) and provision managed PostgreSQL. Set all environment variables in the host dashboard, run `npm run db:init` once, then `npm run db:seed` once. Set `NODE_ENV=production`, use HTTPS, restrict `CORS_ORIGIN` to your domain, and use a strong `JWT_SECRET`. Configure automated database backups at the PostgreSQL provider.

## API overview
- `POST /api/auth/login`, `GET /api/auth/me`
- Public: `/api/public/summary`, `/standings`, `/fixtures`, `/players`, `/tournaments`, `/venues`, `/documents`
- Authenticated management: `/api/clubs`, `/api/players`, `/api/matches`, `/api/game-weeks`, `/api/payments`, `/api/reports/*`, `/api/admin/users`

All management endpoints require `Authorization: Bearer <token>`.

## Before production
This is a complete runnable foundation, not a substitute for a live acceptance test with KDDA's actual data and committee workflow. Add password reset/email verification, stronger audit review, automated tests, upload scanning/storage, explicit match-result approval, privacy/retention policies and payment-provider integration before public production use. Confirm permission rules and league scoring/tie-break rules with KDDA officials.


## KDDA visual refresh

The front end now follows the supplied five proposal boards:
- Match-night live home with a current fixture feed, live league snapshot and shortcuts.
- Standings 2.0 with compact club rows, score-difference emphasis, points bars, title-race sidebar, WhatsApp sharing and print-to-PDF.
- Player Wall of Fame cards and shareable player stat profiles.
- Admin console with role-aware navigation, approval queue, overview metrics and existing club/player/match/payment/user management.
- Mobile-first fixture cards, thumb-sized score steppers, offline result drafts and installable PWA metadata.

The existing `/kdda-logo.svg`, `/nda-zimbabwe.svg`, and `/src-zimbabwe.svg` assets are retained and used in the refreshed header/footer and affiliation strip. The corresponding supplied PNG logo assets remain available in `public/`.

## Result approval workflow

1. A scorer, club manager or administrator enters a match score.
2. The result is saved with status `pending` and is not included in public standings.
3. An administrator opens **Result approvals** and approves or rejects the submission.
4. Approval changes the match status to `completed`; the public fixtures and standings endpoints then reflect the approved score.
5. Rejection returns the fixture to `scheduled` and clears the submitted score fields.

Offline score submissions are held in browser local storage on the device until the browser is online and the user has an authenticated session. They are then submitted to the same pending-approval workflow. Avoid clearing site data before queued scores have synced.

## PWA notes

The web app includes `manifest.webmanifest` and `sw.js`. The service worker caches the public shell and logo assets, but deliberately does not cache API responses or private/admin data. An internet connection and valid login are still required to sync score submissions or use management APIs.
