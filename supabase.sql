/*
# Residence Ouerfelli — Property Management Schema

## Overview
Core schema for a property management system tracking apartments, clients,
reservations, and a cash journal. Single-tenant app (no auth screen) — all
tables allow anon + authenticated CRUD because data is intentionally shared.

## Tables

### apartments
- id (uuid, pk)
- code (text, unique) — e.g. "A3", "C5"
- type (text) — e.g. "Studio", "Appartement 2 chambres"
- price_per_night (numeric)
- image_url (text)
- color_code (text) — hex color for badges/calendar blocks, e.g. "#3b82f6"
- created_at (timestamptz)

### clients
- id (uuid, pk)
- full_name (text)
- phone (text)
- cin (text) — national ID number
- cin_photo_url (text) — URL to uploaded CIN photo in cin_uploads bucket
- created_at (timestamptz)

### reservations
- id (uuid, pk)
- apartment_id (uuid, fk -> apartments.id)
- client_id (uuid, fk -> clients.id)
- check_in (date)
- check_out (date)
- nights (int)
- nightly_rate (numeric)
- discount (numeric)
- net_amount (numeric)
- advance_paid (numeric)
- balance_due (numeric)
- created_at (timestamptz)

### cash_journal
- id (uuid, pk)
- date (date)
- category (text) — one of: Paiement Client / Loyer, Versement Bancaire,
  Ménage / Entretien, Maintenance / Travaux, Achats / Fournitures,
  Remboursement / Caution, Autre
- notes (text)
- cash_in (numeric, default 0)
- cash_out (numeric, default 0)
- created_at (timestamptz)

## Security
- RLS enabled on all tables.
- Policies: anon + authenticated full CRUD (single-tenant shared data).

## Storage
- A bucket named "cin_uploads" is expected for CIN photo uploads.
*/

CREATE TABLE IF NOT EXISTS apartments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text UNIQUE NOT NULL,
  type text NOT NULL,
  price_per_night numeric NOT NULL DEFAULT 0,
  image_url text,
  color_code text DEFAULT '#6e6e73',
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS clients (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  full_name text NOT NULL,
  phone text,
  cin text,
  cin_photo_url text,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS reservations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  apartment_id uuid NOT NULL REFERENCES apartments(id) ON DELETE CASCADE,
  client_id uuid NOT NULL REFERENCES clients(id) ON DELETE CASCADE,
  check_in date NOT NULL,
  check_out date NOT NULL,
  nights int NOT NULL DEFAULT 1,
  nightly_rate numeric NOT NULL DEFAULT 0,
  discount numeric NOT NULL DEFAULT 0,
  net_amount numeric NOT NULL DEFAULT 0,
  advance_paid numeric NOT NULL DEFAULT 0,
  balance_due numeric NOT NULL DEFAULT 0,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS cash_journal (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  date date NOT NULL DEFAULT CURRENT_DATE,
  category text NOT NULL,
  notes text,
  cash_in numeric NOT NULL DEFAULT 0,
  cash_out numeric NOT NULL DEFAULT 0,
  created_at timestamptz DEFAULT now()
);

ALTER TABLE apartments ENABLE ROW LEVEL SECURITY;
ALTER TABLE clients ENABLE ROW LEVEL SECURITY;
ALTER TABLE reservations ENABLE ROW LEVEL SECURITY;
ALTER TABLE cash_journal ENABLE ROW LEVEL SECURITY;

-- apartments policies
DROP POLICY IF EXISTS "anon_select_apartments" ON apartments;
CREATE POLICY "anon_select_apartments" ON apartments FOR SELECT
  TO anon, authenticated USING (true);
DROP POLICY IF EXISTS "anon_insert_apartments" ON apartments;
CREATE POLICY "anon_insert_apartments" ON apartments FOR INSERT
  TO anon, authenticated WITH CHECK (true);
DROP POLICY IF EXISTS "anon_update_apartments" ON apartments;
CREATE POLICY "anon_update_apartments" ON apartments FOR UPDATE
  TO anon, authenticated USING (true) WITH CHECK (true);
DROP POLICY IF EXISTS "anon_delete_apartments" ON apartments;
CREATE POLICY "anon_delete_apartments" ON apartments FOR DELETE
  TO anon, authenticated USING (true);

-- clients policies
DROP POLICY IF EXISTS "anon_select_clients" ON clients;
CREATE POLICY "anon_select_clients" ON clients FOR SELECT
  TO anon, authenticated USING (true);
DROP POLICY IF EXISTS "anon_insert_clients" ON clients;
CREATE POLICY "anon_insert_clients" ON clients FOR INSERT
  TO anon, authenticated WITH CHECK (true);
DROP POLICY IF EXISTS "anon_update_clients" ON clients;
CREATE POLICY "anon_update_clients" ON clients FOR UPDATE
  TO anon, authenticated USING (true) WITH CHECK (true);
DROP POLICY IF EXISTS "anon_delete_clients" ON clients;
CREATE POLICY "anon_delete_clients" ON clients FOR DELETE
  TO anon, authenticated USING (true);

-- reservations policies
DROP POLICY IF EXISTS "anon_select_reservations" ON reservations;
CREATE POLICY "anon_select_reservations" ON reservations FOR SELECT
  TO anon, authenticated USING (true);
DROP POLICY IF EXISTS "anon_insert_reservations" ON reservations;
CREATE POLICY "anon_insert_reservations" ON reservations FOR INSERT
  TO anon, authenticated WITH CHECK (true);
DROP POLICY IF EXISTS "anon_update_reservations" ON reservations;
CREATE POLICY "anon_update_reservations" ON reservations FOR UPDATE
  TO anon, authenticated USING (true) WITH CHECK (true);
DROP POLICY IF EXISTS "anon_delete_reservations" ON reservations;
CREATE POLICY "anon_delete_reservations" ON reservations FOR DELETE
  TO anon, authenticated USING (true);

-- cash_journal policies
DROP POLICY IF EXISTS "anon_select_cash_journal" ON cash_journal;
CREATE POLICY "anon_select_cash_journal" ON cash_journal FOR SELECT
  TO anon, authenticated USING (true);
DROP POLICY IF EXISTS "anon_insert_cash_journal" ON cash_journal;
CREATE POLICY "anon_insert_cash_journal" ON cash_journal FOR INSERT
  TO anon, authenticated WITH CHECK (true);
DROP POLICY IF EXISTS "anon_update_cash_journal" ON cash_journal;
CREATE POLICY "anon_update_cash_journal" ON cash_journal FOR UPDATE
  TO anon, authenticated USING (true) WITH CHECK (true);
DROP POLICY IF EXISTS "anon_delete_cash_journal" ON cash_journal;
CREATE POLICY "anon_delete_cash_journal" ON cash_journal FOR DELETE
  TO anon, authenticated USING (true);

-- Helpful indexes
CREATE INDEX IF NOT EXISTS idx_reservations_check_in ON reservations(check_in);
CREATE INDEX IF NOT EXISTS idx_reservations_apartment ON reservations(apartment_id);
CREATE INDEX IF NOT EXISTS idx_cash_journal_date ON cash_journal(date);
