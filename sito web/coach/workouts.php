<?php
ini_set('display_errors', 0);
error_reporting(0);

require_once 'auth.php';
require_once '../api/config.php';

$workouts = [];
$error = '';
$success = '';

// Create workout
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['create_workout'])) {
    $title = trim($_POST['title'] ?? '');
    $description = trim($_POST['description'] ?? '');
    $type = $_POST['workout_type'] ?? 'technique';
    $roundDuration = intval($_POST['round_duration'] ?? 60);
    $restDuration = intval($_POST['rest_duration'] ?? 30);
    $totalRounds = intval($_POST['total_rounds'] ?? 3);
    $instructions = trim($_POST['instructions'] ?? '');

    if (empty($title)) {
        $error = "Il titolo è obbligatorio.";
    } else {
        try {
            $stmt = $pdo->prepare("INSERT INTO team_workouts 
                (team_id, title, description, workout_type, round_duration, rest_duration, total_rounds, instructions, created_by) 
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)");
            $stmt->execute([
                $_SESSION['team_id'],
                $title,
                $description,
                $type,
                $roundDuration,
                $restDuration,
                $totalRounds,
                $instructions,
                $_SESSION['coach_id']
            ]);
            $success = "Workout '$title' creato!";
        } catch (Exception $e) {
            $error = "Errore: " . $e->getMessage();
        }
    }
}

// Delete workout
if (isset($_GET['delete'])) {
    try {
        $stmt = $pdo->prepare("DELETE FROM team_workouts WHERE id = ? AND team_id = ?");
        $stmt->execute([$_GET['delete'], $_SESSION['team_id']]);
        $success = "Workout eliminato.";
    } catch (Exception $e) {
        $error = "Errore durante l'eliminazione.";
    }
}

// Load workouts
if ($pdo) {
    try {
        $stmt = $pdo->prepare("SELECT * FROM team_workouts WHERE team_id = ? ORDER BY id DESC");
        $stmt->execute([$_SESSION['team_id']]);
        $workouts = $stmt->fetchAll();
    } catch (Exception $e) {
        $error = "Errore caricamento workout.";
    }
}

$types = [
    'speed' => '⚡ Velocità',
    'reaction' => '🎯 Reazione',
    'technique' => '🥊 Tecnica'
];
?>
<!DOCTYPE html>
<html lang="it">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Workout - <?php echo htmlspecialchars($_SESSION['team_name'] ?? 'Team'); ?></title>
    <link rel="stylesheet" href="../css/coach.css">
</head>

<body>
    <div class="container">
        <div class="header">
            <h1>🏋️ Workout - <?php echo htmlspecialchars($_SESSION['team_name'] ?? 'Team'); ?></h1>
            <a href="logout.php">🚪 Esci</a>
        </div>

        <nav class="nav">
            <a href="dashboard.php">Dashboard</a>
            <a href="students.php">Studenti</a>
            <a href="workouts.php" class="active">Workout</a>
        </nav>

        <?php if ($success): ?>
            <div class="success"><?php echo htmlspecialchars($success); ?></div>
        <?php endif; ?>
        <?php if ($error): ?>
            <div class="error"><?php echo htmlspecialchars($error); ?></div>
        <?php endif; ?>

        <div class="card">
            <h2>➕ Crea Nuovo Workout</h2>
            <form method="POST">
                <div class="form-row">
                    <div class="form-group">
                        <label>Titolo *</label>
                        <input type="text" name="title" placeholder="Es: Circuito Esplosivo" required>
                    </div>
                    <div class="form-group">
                        <label>Tipo</label>
                        <select name="workout_type">
                            <?php foreach ($types as $key => $label): ?>
                                <option value="<?php echo $key; ?>"><?php echo $label; ?></option>
                            <?php endforeach; ?>
                        </select>
                    </div>
                </div>
                <div class="form-group">
                    <label>Descrizione</label>
                    <input type="text" name="description" placeholder="Breve descrizione del workout">
                </div>
                <div class="form-row">
                    <div class="form-group">
                        <label>Durata Round (sec)</label>
                        <input type="number" name="round_duration" value="60" min="10" max="300">
                    </div>
                    <div class="form-group">
                        <label>Riposo (sec)</label>
                        <input type="number" name="rest_duration" value="30" min="5" max="120">
                    </div>
                </div>
                <div class="form-group">
                    <label>Numero Round</label>
                    <input type="number" name="total_rounds" value="3" min="1" max="20">
                </div>
                <div class="form-group">
                    <label>Istruzioni (opzionale)</label>
                    <textarea name="instructions" placeholder="Istruzioni dettagliate per gli studenti..."></textarea>
                </div>
                <button type="submit" name="create_workout" class="btn btn-primary">Crea Workout</button>
            </form>
        </div>

        <div class="card">
            <h2>📋 Workout del Team (<?php echo count($workouts); ?>)</h2>
            <?php if (empty($workouts)): ?>
                <div class="empty">Nessun workout creato</div>
            <?php else: ?>
                <div class="workout-list">
                    <?php foreach ($workouts as $w): ?>
                        <div class="workout-item type-<?php echo $w['workout_type']; ?>">
                            <h3><?php echo htmlspecialchars($w['title']); ?></h3>
                            <p><?php echo htmlspecialchars($w['description'] ?? 'Nessuna descrizione'); ?></p>
                            <div class="workout-meta">
                                <span><?php echo $types[$w['workout_type']] ?? $w['workout_type']; ?></span>
                                <span>🕐 <?php echo $w['round_duration']; ?>s</span>
                                <span>💤 <?php echo $w['rest_duration']; ?>s</span>
                                <span>🔄 <?php echo $w['total_rounds']; ?> round</span>
                            </div>
                            <div class="workout-actions">
                                <a href="?delete=<?php echo $w['id']; ?>"
                                    onclick="return confirm('Eliminare questo workout?')">🗑️ Elimina</a>
                            </div>
                        </div>
                    <?php endforeach; ?>
                </div>
            <?php endif; ?>
        </div>
    </div>
</body>

</html>