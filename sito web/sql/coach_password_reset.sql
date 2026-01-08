-- Aggiungi colonne per reset password coach
ALTER TABLE coaches ADD COLUMN reset_token VARCHAR(64) NULL;
ALTER TABLE coaches ADD COLUMN reset_token_expires DATETIME NULL;

-- Fine
