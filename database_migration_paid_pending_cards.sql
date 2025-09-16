-- Migration script to add separate paid and pending card fields
-- to the movement_types table

-- Create the movement_types table if it doesn't exist
CREATE TABLE IF NOT EXISTS movement_types (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  `key` VARCHAR(10) NOT NULL UNIQUE,
  has_category TINYINT(1) DEFAULT 1,
  category_required TINYINT(1) DEFAULT 1,
  has_bank TINYINT(1) DEFAULT 1,
  bank_required TINYINT(1) DEFAULT 1,
  show_paid_card TINYINT(1) DEFAULT 0,
  show_pending_card TINYINT(1) DEFAULT 0,
  show_paid_pending_split TINYINT(1) DEFAULT 0,
  is_active TINYINT(1) DEFAULT 1,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Add the new columns for separate card controls (if table already exists)
ALTER TABLE movement_types 
ADD COLUMN IF NOT EXISTS show_paid_card TINYINT(1) DEFAULT 0 COMMENT 'Show paid card on dashboard',
ADD COLUMN IF NOT EXISTS show_pending_card TINYINT(1) DEFAULT 0 COMMENT 'Show pending card on dashboard';

-- Insert initial movement types if they don't exist
INSERT IGNORE INTO movement_types (name, `key`, has_category, category_required, has_bank, bank_required, show_paid_card, show_pending_card, show_paid_pending_split) VALUES 
('Investimentos', '1', 1, 1, 1, 1, 0, 0, 0),
('Receitas', '4', 1, 1, 1, 1, 1, 1, 0),
('Despesas', '5', 1, 1, 1, 0, 1, 1, 1);

-- Update existing records based on the current showPaidPendingSplit field
-- If showPaidPendingSplit is true, enable both cards by default
UPDATE movement_types 
SET show_paid_card = 1, show_pending_card = 1 
WHERE show_paid_pending_split = 1;

-- For specific types, set default configurations:
-- Receitas (type 4) - show both cards
UPDATE movement_types 
SET show_paid_card = 1, show_pending_card = 1 
WHERE `key` = '4';

-- Despesas (type 5) - show both cards  
UPDATE movement_types 
SET show_paid_card = 1, show_pending_card = 1 
WHERE `key` = '5';

-- Investimentos (type 1) - no cards by default
UPDATE movement_types 
SET show_paid_card = 0, show_pending_card = 0 
WHERE `key` = '1';

-- Show the updated table structure
DESCRIBE movement_types;

-- Show the current data to verify the migration
SELECT id, name, `key`, show_paid_card, show_pending_card, show_paid_pending_split 
FROM movement_types;