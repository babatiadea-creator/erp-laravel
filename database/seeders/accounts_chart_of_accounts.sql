-- Chart of Accounts SQL Insert
-- Generated for ERP System

INSERT INTO "accounts" ("code", "name", "type", "created_at", "updated_at") VALUES
-- ASSET
('101', 'Kas', 'asset', NOW(), NOW()),
('102', 'Persediaan Material', 'asset', NOW(), NOW()),

-- EXPENSE
('501', 'Biaya Material Proyek', 'expense', NOW(), NOW()),
('502', 'Biaya Alat', 'expense', NOW(), NOW());
