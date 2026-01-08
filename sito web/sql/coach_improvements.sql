-- ===============================================
-- SQL Miglioramenti Coach - Alta Priorità
-- ===============================================

-- Indice per query statistiche veloci (user + data)
CREATE INDEX idx_workout_stats_user_date 
ON workout_stats(user_id, completed_at);

-- Indice per contare workout popolari
CREATE INDEX idx_workout_stats_title 
ON workout_stats(workout_title);

-- Fine
-- Nota: Se gli indici esistono già, riceverai un errore "Duplicate key name" che puoi ignorare
