-- Karibu Arusha AI Agent — Supabase migrations
-- Project: karibu-arusha (buvvljnhgkjmumxtvenq, eu-central-1, Postgres 17)
-- Review before applying. Applied via Supabase MCP `apply_migration` as named,
-- reviewable migrations (not run as one raw blob) — split into logical chunks below.

-- =====================================================================
-- Migration 1: new knowledge-base / logging tables (from spec, unchanged)
-- =====================================================================

create table if not exists public.kb_afcon (
  id bigserial primary key,
  topic text,
  question text,
  answer text,
  source text,
  updated_at timestamptz default now()
);

create table if not exists public.kb_facts (
  id bigserial primary key,
  topic text,
  category text,
  fact text,
  source text,
  confidence text default 'medium',
  created_at timestamptz default now()
);

create table if not exists public.wa_messages (
  id bigserial primary key,
  wa_from text,
  direction text,
  body text,
  lang text,
  msg_id text,
  created_at timestamptz default now()
);

-- =====================================================================
-- Migration 2: widen submissions.type to allow 'investor' (from spec)
-- =====================================================================

alter table public.submissions drop constraint if exists submissions_type_check;
alter table public.submissions add constraint submissions_type_check
  check (type = any (array['enquiry', 'review', 'challenge', 'mobile_payment', 'investor']));

-- =====================================================================
-- Migration 3: new catalog tables — NOT specified in the spec at column
-- level; minimum viable schema proposed during planning. Confirm before
-- applying, easy to extend later (add columns, doesn't break the agent).
-- =====================================================================

create table if not exists public.trips (
  id bigserial primary key,
  name text not null,
  price_usd numeric not null,
  days int not null default 1,
  category text,           -- e.g. 'park', 'culture', 'nature'
  highlights text,
  active boolean default true
);

create table if not exists public.attractions (
  id bigserial primary key,
  name text not null,
  category text,           -- 'park' | 'mountain' | 'museum' | 'culture' | 'nature'
  description text,
  active boolean default true
);

create table if not exists public.operators (
  id bigserial primary key,
  name text not null,
  category text,
  licensed boolean default true,
  contact text,
  active boolean default true
);

-- =====================================================================
-- Migration 4: seed trips & attractions from the system prompt's own
-- hardcoded price/attraction lists, so tools return real data on day one.
-- No seed data for `operators` — the spec names no actual operator
-- businesses; that table starts empty and must be populated with real,
-- verified/licensed operators before search_operators is useful.
-- =====================================================================

insert into public.trips (name, price_usd, days, category, highlights) values
  ('Ngorongoro day trip', 180, 1, 'park', 'Ngorongoro Crater day safari'),
  ('Tarangire day trip', 150, 1, 'park', 'Tarangire National Park day safari'),
  ('Arusha National Park day trip', 110, 1, 'park', 'Arusha NP day safari, Mt Meru views'),
  ('Materuni waterfalls & coffee tour', 65, 1, 'nature', 'Waterfall hike + local coffee tour'),
  ('Maasai boma visit', 55, 1, 'culture', 'Cultural visit to a Maasai homestead'),
  ('Lake Manyara + Ngorongoro (2 days)', 460, 2, 'park', 'Two-day combined safari'),
  ('Tarangire + Ngorongoro (2 days)', 440, 2, 'park', 'Two-day combined safari'),
  ('Serengeti + Ngorongoro (3 days)', 720, 3, 'park', 'Three-day combined safari')
on conflict do nothing;

insert into public.attractions (name, category, description) values
  ('Ngorongoro Crater', 'park', 'UNESCO-listed crater, dense wildlife'),
  ('Serengeti National Park', 'park', 'Iconic plains, the Great Migration'),
  ('Tarangire National Park', 'park', 'Known for elephants and baobabs'),
  ('Lake Manyara National Park', 'park', 'Tree-climbing lions, flamingos'),
  ('Arusha National Park', 'park', 'Mt Meru, Momella lakes, giraffes'),
  ('Mount Meru', 'mountain', 'Tanzania''s second-highest peak, trekking'),
  ('Mount Kilimanjaro', 'mountain', 'Africa''s highest peak, multi-day climbs'),
  ('Ol Doinyo Lengai', 'mountain', 'Active volcano, "Mountain of God"'),
  ('Lake Natron', 'nature', 'Alkaline lake, flamingo breeding ground'),
  ('Lake Duluti', 'nature', 'Crater lake near Arusha, canoeing & birding'),
  ('Chemka hot springs', 'nature', 'Natural spring-fed swimming pool'),
  ('Themi Falls', 'nature', 'Waterfall near Arusha town'),
  ('Arusha Declaration Museum', 'museum', 'History of the 1967 Arusha Declaration'),
  ('Natural History Museum', 'museum', 'Natural history exhibits in Arusha'),
  ('Tanzanite Experience', 'culture', 'Tanzanite gemstone education & shopping'),
  ('Cultural Heritage Centre', 'culture', 'Art, curios and cultural exhibits'),
  ('Maasai Market', 'culture', 'Local crafts and souvenir market'),
  ('Meserani Snake Park', 'nature', 'Snake park and Maasai cultural museum'),
  ('Longido', 'culture', 'Maasai community and cultural tourism area'),
  ('Mulala', 'culture', 'Community-based village tourism near Arusha')
on conflict do nothing;
