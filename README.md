# PrithviNet – Smart Environmental Compliance & Monitoring Platform

Phase 0: Tables, Supabase client, seed data, authentication.

## Project Structure

```
frontend/          # Next.js 14 App Router, Tailwind, shadcn/ui, TanStack Query, Zustand
supabase/          # PostgreSQL + PostGIS, migrations, seed
shared/            # Shared config & Supabase client
```

## Quick Start

### 1. Install dependencies

```bash
npm install
cd frontend && npm install
cd ../shared && npm install
```

### 2. Supabase (local)

```bash
npx supabase init   # if needed
npx supabase start
npx supabase db reset   # runs migrations + seed.sql
```

### 3. Environment

Copy `frontend/.env.example` to `frontend/.env.local`:

```env
NEXT_PUBLIC_SUPABASE_URL=http://127.0.0.1:54321
NEXT_PUBLIC_SUPABASE_ANON_KEY=<from supabase status>
```

Get the anon key: `npx supabase status`

### 4. Run frontend

```bash
cd frontend && npm run dev
```

## Auth

- Sign up at `/auth/signup`
- Sign in at `/auth/login`
- For local dev, disable "Confirm email" in Supabase Dashboard → Auth → Providers

## Seed Data

`supabase/seed.sql` includes:

- Organizations (CECB, Korba Power, Bhilai Steel, RMC, Raigarh Mining)
- 11 monitoring locations across Raipur, Korba, Bhilai, Raigarh, Bilaspur, Ambikapur, Jagdalpur
- ~30 days of hourly air quality readings (PM2.5, PM10, AQI)
- Compliance records and alerts
