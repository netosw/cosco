-- Create tables

-- Enable UUID extension if not already
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Suppliers
CREATE TABLE suppliers (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL,
    contact_info TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Items
CREATE TABLE items (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    supplier_id UUID REFERENCES suppliers(id) ON DELETE SET NULL,
    name TEXT NOT NULL,
    description TEXT,
    category TEXT DEFAULT 'General', -- 'General', 'Furniture', 'Non-Consignment'
    commission_rate DECIMAL(5,2) DEFAULT 0.30,
    asking_price DECIMAL(10,2),
    status TEXT DEFAULT 'AVAILABLE', -- 'AVAILABLE', 'SOLD', 'PAID', 'RETURNED'
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Sales
CREATE TABLE sales (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    item_id UUID REFERENCES items(id) ON DELETE SET NULL,
    sale_price DECIMAL(10,2),
    commission_amt DECIMAL(10,2),
    payout_amt DECIMAL(10,2),
    sale_date TIMESTAMPTZ DEFAULT NOW(),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Payouts
CREATE TABLE payouts (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    supplier_id UUID REFERENCES suppliers(id) ON DELETE SET NULL,
    amount DECIMAL(10,2),
    payment_date TIMESTAMPTZ DEFAULT NOW(),
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Optional: Link payouts to specific items/sales if strictly needed, 
-- but usually tracking status on 'items' or 'sales' is enough for simple ledger.
-- We can add a paid_at column to sales or items to mark them as paid.
ALTER TABLE sales ADD COLUMN payout_id UUID REFERENCES payouts(id) ON DELETE SET NULL;
