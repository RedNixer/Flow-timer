-- ===============================================
-- AGGIUNGI WORKOUT PERSONALIZZATI PER STUDENTE
-- Esegui questo script nel database MySQL
-- ===============================================

-- Aggiungi colonna assigned_to per indicare workout personale
ALTER TABLE team_workouts 
ADD COLUMN assigned_to INT NULL AFTER created_by;

-- Aggiungi foreign key
ALTER TABLE team_workouts
ADD CONSTRAINT fk_workout_assigned_to 
FOREIGN KEY (assigned_to) REFERENCES users(id) ON DELETE CASCADE;

-- Workout con assigned_to = NULL → visibile a tutti
-- Workout con assigned_to = user_id → visibile solo a quello studente
