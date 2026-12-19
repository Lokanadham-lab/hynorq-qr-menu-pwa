-- Hynorq Enterprise Multi-Venue QR Menu PWA — Supabase Schema

CREATE TABLE IF NOT EXISTS venues (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  type TEXT DEFAULT 'Restaurant',
  upi_id TEXT DEFAULT 'merchant@upi',
  gst_rate NUMERIC DEFAULT 5,
  google_review_url TEXT DEFAULT '',
  promo_code TEXT DEFAULT '',
  promo_pct NUMERIC DEFAULT 0,
  owner_pin TEXT DEFAULT '1234',
  cashier_pin TEXT DEFAULT '1111',
  kds_pin TEXT DEFAULT '2222',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS menu_items (
  id TEXT PRIMARY KEY,
  venue_id TEXT REFERENCES venues(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  category TEXT NOT NULL,
  price NUMERIC NOT NULL,
  is_veg BOOLEAN DEFAULT TRUE,
  available BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS orders (
  id TEXT PRIMARY KEY,
  venue_id TEXT REFERENCES venues(id) ON DELETE CASCADE,
  table_no TEXT NOT NULL,
  order_type TEXT DEFAULT 'Dine-In',
  items JSONB NOT NULL,
  subtotal NUMERIC NOT NULL,
  discount NUMERIC DEFAULT 0,
  gst NUMERIC NOT NULL,
  total NUMERIC NOT NULL,
  cash_paid NUMERIC DEFAULT 0,
  upi_paid NUMERIC DEFAULT 0,
  note TEXT DEFAULT '',
  customer_phone TEXT DEFAULT '',
  status TEXT DEFAULT 'Pending',
  created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER PUBLICATION supabase_realtime ADD TABLE orders;
