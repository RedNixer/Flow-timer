-- ===============================================
-- SCRIPT CREAZIONE TABELLE SISTEMA TEAM
-- Esegui questo script nel database MySQL
-- ===============================================

-- Tabella teams
CREATE TABLE IF NOT EXISTS teams (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    city VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabella coaches
CREATE TABLE IF NOT EXISTS coaches (
    id INT PRIMARY KEY AUTO_INCREMENT,
    team_id INT NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    name VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (team_id) REFERENCES teams(id) ON DELETE CASCADE
);

-- Tabella team_invites (pre-approvazione studenti)
CREATE TABLE IF NOT EXISTS team_invites (
    id INT PRIMARY KEY AUTO_INCREMENT,
    team_id INT NOT NULL,
    student_email VARCHAR(255) NOT NULL,
    invited_by INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (team_id) REFERENCES teams(id) ON DELETE CASCADE,
    FOREIGN KEY (invited_by) REFERENCES coaches(id) ON DELETE CASCADE,
    UNIQUE KEY unique_student_email (student_email)
);

-- Tabella team_workouts
CREATE TABLE IF NOT EXISTS team_workouts (
    id INT PRIMARY KEY AUTO_INCREMENT,
    team_id INT NOT NULL,
    title VARCHAR(100) NOT NULL,
    description TEXT,
    workout_type VARCHAR(50) DEFAULT 'technique',
    round_duration INT DEFAULT 60,
    rest_duration INT DEFAULT 30,
    total_rounds INT DEFAULT 3,
    instructions TEXT,
    created_by INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (team_id) REFERENCES teams(id) ON DELETE CASCADE,
    FOREIGN KEY (created_by) REFERENCES coaches(id) ON DELETE CASCADE
);

-- Aggiungi campo team_id alla tabella users (ignora errore se esiste già)
-- Se ricevi errore "Duplicate column name" è OK, la colonna esiste già
ALTER TABLE users ADD COLUMN team_id INT NULL;
