-- Aggiungi colonne per verifica email coach
ALTER TABLE coaches ADD COLUMN pending_email VARCHAR(255) NULL;
ALTER TABLE coaches ADD COLUMN email_verification_token VARCHAR(64) NULL;
ALTER TABLE coaches ADD COLUMN email_verification_expires DATETIME NULL;

-- Fine
-- Nota: pending_email = nuova email in attesa di verifica
-- email_verification_token = token per conferma
-- email_verification_expires = scadenza token (24h)
