-- =====================================================================
-- BhuVetra — India's Verified Real Estate Operating System
-- Complete Supabase / PostgreSQL Schema (Multi-Tenant + LGD Geo-Tree + LMS)
-- =====================================================================

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 1. ORGANIZATIONS (Multi-Tenant SaaS Isolation)
CREATE TABLE organizations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  rera_number TEXT,
  plan_tier TEXT DEFAULT 'mvp',
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- 2. ALL-INDIA LGD GEO-TREE (State -> District -> Mandal/Taluka/Tehsil -> Revenue Village/City -> Locality)
CREATE TABLE geo_nodes (
  id BIGSERIAL PRIMARY KEY,
  parent_id BIGINT REFERENCES geo_nodes(id),
  node_type TEXT NOT NULL CHECK (node_type IN ('country','state','ut','district','sub_district','revenue_village','city','ward','locality')),
  lgd_code TEXT,
  pincode TEXT,
  name_en TEXT NOT NULL,
  name_local JSONB DEFAULT '{}'::jsonb,
  search_aliases TEXT[] DEFAULT '{}',
  lat DOUBLE PRECISION,
  lng DOUBLE PRECISION,
  is_active BOOLEAN DEFAULT TRUE
);
CREATE INDEX idx_geo_parent ON geo_nodes(parent_id);
CREATE INDEX idx_geo_type_pin ON geo_nodes(node_type, pincode);

-- 3. STATE TERMINOLOGY & COMPLIANCE PROFILES
CREATE TABLE state_compliance_profiles (
  id BIGSERIAL PRIMARY KEY,
  state_name TEXT UNIQUE NOT NULL,
  sub_district_label TEXT NOT NULL, -- Mandal, Taluka, Tehsil, C.D. Block
  rera_portal_name TEXT,
  default_stamp_duty_pct NUMERIC(5,2),
  default_registration_pct NUMERIC(5,2),
  tds_194ia_threshold NUMERIC(14,2) DEFAULT 5000000,
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- 4. PROJECTS & UNIVERSAL PROPERTIES (Plots, Flats, Villas, Commercial, Agri, Resale/Rent)
CREATE TABLE projects (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  org_id UUID NOT NULL REFERENCES organizations(id),
  name TEXT NOT NULL,
  property_category TEXT NOT NULL CHECK (property_category IN ('open_plot','apartment','villa','commercial','agricultural','resale_rent')),
  geo_node_id BIGINT REFERENCES geo_nodes(id),
  survey_number TEXT,
  approval_authority TEXT, -- LP, DTCP, HMDA, VMRDA, BDA, NA
  approval_number TEXT,
  rera_number TEXT,
  is_verified BOOLEAN DEFAULT FALSE,
  boundary_polygon JSONB,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- 5. INVENTORY UNITS (Plots / Flats / Units with Real-Time Lock)
CREATE TABLE inventory_units (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  org_id UUID NOT NULL REFERENCES organizations(id),
  project_id UUID NOT NULL REFERENCES projects(id),
  unit_code TEXT NOT NULL,
  tower_phase TEXT,
  facing TEXT,
  area_sqft NUMERIC(12,2) NOT NULL,
  carpet_area_sqft NUMERIC(12,2),
  uds_sqft NUMERIC(12,2),
  base_rate_per_sqft NUMERIC(12,2) NOT NULL,
  plc_amount NUMERIC(12,2) DEFAULT 0,
  status TEXT NOT NULL DEFAULT 'available' CHECK (status IN ('available','hold','mortgage_locked','ews_osr','sold')),
  created_at TIMESTAMPTZ DEFAULT now()
);

-- 6. ATOMIC PLOT/FLAT HOLDS (Time-Bound Countdown)
CREATE TABLE unit_holds (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  unit_id UUID NOT NULL REFERENCES inventory_units(id),
  advisor_id UUID NOT NULL,
  lead_id UUID,
  hold_expires_at TIMESTAMPTZ NOT NULL,
  status TEXT DEFAULT 'active' CHECK (status IN ('active','converted','expired','released')),
  created_at TIMESTAMPTZ DEFAULT now()
);

-- 7. CHANNEL PARTNERS & MULTI-TIER TEAM HIERARCHY
CREATE TABLE channel_partners (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  org_id UUID NOT NULL REFERENCES organizations(id),
  full_name TEXT NOT NULL,
  phone TEXT NOT NULL,
  rera_id TEXT,
  parent_cp_id UUID REFERENCES channel_partners(id), -- Multi-tier team tree
  tier_level TEXT DEFAULT 'advisor',
  is_certified BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- 8. LEADS & LEAD PROTECTION LOCK (45-90 Days Anti-Poaching)
CREATE TABLE leads (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  org_id UUID NOT NULL REFERENCES organizations(id),
  project_id UUID REFERENCES projects(id),
  full_name TEXT NOT NULL,
  phone_hash TEXT NOT NULL,
  preferred_language TEXT DEFAULT 'en',
  source_utm TEXT,
  buyer_type TEXT DEFAULT 'domestic' CHECK (buyer_type IN ('domestic','investor','nri')),
  lead_score TEXT DEFAULT 'warm' CHECK (lead_score IN ('hot','warm','cold')),
  assigned_cp_id UUID REFERENCES channel_partners(id),
  sla_due_at TIMESTAMPTZ,
  status TEXT DEFAULT 'new',
  created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE lead_protection_locks (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  lead_id UUID NOT NULL REFERENCES leads(id),
  cp_id UUID NOT NULL REFERENCES channel_partners(id),
  locked_until TIMESTAMPTZ NOT NULL,
  proof_type TEXT, -- 'otp','site_visit_gps'
  created_at TIMESTAMPTZ DEFAULT now()
);

-- 9. SITE VISITS & GEO-TAGGED MEDIA PROOF (NRI Trust)
CREATE TABLE site_visits (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  lead_id UUID NOT NULL REFERENCES leads(id),
  cp_id UUID REFERENCES channel_partners(id),
  project_id UUID NOT NULL REFERENCES projects(id),
  visit_type TEXT DEFAULT 'physical' CHECK (visit_type IN ('physical','live_video_nri')),
  gps_lat DOUBLE PRECISION,
  gps_lng DOUBLE PRECISION,
  proof_media_url TEXT,
  ai_voice_summary TEXT,
  visited_at TIMESTAMPTZ DEFAULT now()
);

-- 10. BOOKINGS, PAYMENT MILESTONES, COMMISSIONS & CLAWBACKS
CREATE TABLE bookings (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  org_id UUID NOT NULL REFERENCES organizations(id),
  unit_id UUID NOT NULL REFERENCES inventory_units(id),
  lead_id UUID NOT NULL REFERENCES leads(id),
  cp_id UUID REFERENCES channel_partners(id),
  total_value NUMERIC(14,2) NOT NULL,
  token_amount NUMERIC(14,2) NOT NULL,
  gst_amount NUMERIC(14,2) DEFAULT 0,
  stamp_duty_amount NUMERIC(14,2) DEFAULT 0,
  tds_194ia_amount NUMERIC(14,2) DEFAULT 0,
  status TEXT DEFAULT 'booked' CHECK (status IN ('booked','agreement','registered','cancelled','swapped')),
  created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE commissions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  booking_id UUID NOT NULL REFERENCES bookings(id),
  cp_id UUID NOT NULL REFERENCES channel_partners(id),
  gross_amount NUMERIC(14,2) NOT NULL,
  tds_194h_amount NUMERIC(14,2) DEFAULT 0,
  net_payout NUMERIC(14,2) NOT NULL,
  release_stage TEXT DEFAULT 'registration',
  status TEXT DEFAULT 'pending' CHECK (status IN ('pending','approved','paid','clawed_back')),
  created_at TIMESTAMPTZ DEFAULT now()
);

-- 11. LEGAL & COMPLIANCE VAULT
CREATE TABLE legal_documents (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id UUID NOT NULL REFERENCES projects(id),
  doc_type TEXT NOT NULL, -- 'RERA','LP','EC','LINK_DEED','1B_7_12','BANK_APF'
  file_url TEXT NOT NULL,
  verified_by UUID,
  verified_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- 12. TRAINING ACADEMY (LMS) — PDFs, Videos, Live Classes, Quizzes, Certificates
CREATE TABLE courses (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  level_no INT NOT NULL, -- 1: Foundation, 2: Marketing, 3: Sales/Closing, 4: NRI/Legal
  title TEXT NOT NULL,
  language_code TEXT DEFAULT 'en',
  unlocks_lead_tier TEXT, -- e.g. 'nri_high_ticket'
  created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE lessons (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  course_id UUID NOT NULL REFERENCES courses(id),
  lesson_type TEXT CHECK (lesson_type IN ('pdf','micro_video','live_class','quiz')),
  title TEXT NOT NULL,
  content_url TEXT,
  watermark_enabled BOOLEAN DEFAULT TRUE,
  scheduled_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE user_certificates (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  cp_id UUID NOT NULL REFERENCES channel_partners(id),
  course_id UUID NOT NULL REFERENCES courses(id),
  score_pct NUMERIC(5,2),
  qr_verify_code TEXT UNIQUE NOT NULL,
  issued_at TIMESTAMPTZ DEFAULT now()
);

-- 13. FRAUD FLAGS & TAMPER-PROOF AUDIT LOGS
CREATE TABLE fraud_flags (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  org_id UUID,
  entity_type TEXT,
  entity_id TEXT,
  reason TEXT NOT NULL,
  severity TEXT DEFAULT 'medium',
  resolved BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE audit_logs (
  id BIGSERIAL PRIMARY KEY,
  org_id UUID,
  actor_id UUID,
  action TEXT NOT NULL,
  entity_type TEXT NOT NULL,
  entity_id TEXT,
  old_value JSONB,
  new_value JSONB,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- RLS ENABLEMENT (Row Level Security)
ALTER TABLE projects ENABLE ROW LEVEL SECURITY;
ALTER TABLE inventory_units ENABLE ROW LEVEL SECURITY;
ALTER TABLE leads ENABLE ROW LEVEL SECURITY;
ALTER TABLE bookings ENABLE ROW LEVEL SECURITY;
ALTER TABLE commissions ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_logs ENABLE ROW LEVEL SECURITY;
