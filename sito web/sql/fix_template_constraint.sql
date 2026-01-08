-- ===============================================
-- FIX: RIMUOVI FOREIGN KEY PER PERMETTERE TEMPLATES (-1)
-- Esegui questo script nel database MySQL
-- ===============================================

-- Rimuovi la foreign key esistente
ALTER TABLE team_workouts 
DROP FOREIGN KEY fk_workout_assigned_to;

-- Ora assigned_to può essere:
-- NULL = tutti gli studenti
-- -1 = template (solo coach)
-- user_id = studente specifico
