-- ===============================================
-- AGGIUNGI NOME E COGNOME ALLA TABELLA USERS
-- Esegui questo script nel database MySQL
-- ===============================================

ALTER TABLE users 
ADD COLUMN first_name VARCHAR(50) NULL AFTER username,
ADD COLUMN last_name VARCHAR(50) NULL AFTER first_name;

-- Indice per ricerche per nome (opzionale)
CREATE INDEX idx_users_name ON users(first_name, last_name);
