<?php
ini_set('display_errors', 0);
error_reporting(0);

require_once 'auth.php';
require_once '../api/config.php';

$studentCount = 0;
$workoutCount = 0;

if ($pdo) {
    try {
        $stmt = $pdo->prepare("SELECT COUNT(*) FROM team_invites WHERE team_id = ?");
        $stmt->execute([$_SESSION['team_id']]);
        $studentCount = $stmt->fetchColumn();

        $stmt = $pdo->prepare("SELECT COUNT(*) FROM team_workouts WHERE team_id = ?");
        $stmt->execute([$_SESSION['team_id']]);
        $workoutCount = $stmt->fetchColumn();
    } catch (Exception $e) {
    }
}
?>
<!DOCTYPE html>
<html lang="it">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard - <?php echo htmlspecialchars($_SESSION['team_name'] ?? 'Coach'); ?></title>
    <link rel="stylesheet" href="../css/coach.css">
</head>

<body>
    <div class="container">
        <div class="header">
            <h1>👋 Ciao, <?php echo htmlspecialchars($_SESSION['coach_name'] ?? 'Coach'); ?>!</h1>
            <a href="logout.php">🚪 Esci</a>
        </div>

        <nav class="nav">
            <a href="dashboard.php" class="active">Dashboard</a>
            <a href="students.php">Studenti</a>
            <a href="workouts.php">Workout</a>
            <a href="stats.php">Statistiche</a>
        </nav>

        <div class="card">
            <h2>🏆 <?php echo htmlspecialchars($_SESSION['team_name'] ?? 'Il tuo Team'); ?></h2>
            <p style="color:var(--text-secondary);">Gestisci studenti e workout del tuo team.</p>
        </div>

        <div class="stats">
            <div class="stat-card">
                <h3>Studenti</h3>
                <p><?php echo $studentCount; ?></p>
            </div>
            <div class="stat-card">
                <h3>Workout</h3>
                <p><?php echo $workoutCount; ?></p>
            </div>
        </div>

        <div class="card">
            <h2>⚡ Azioni Rapide</h2>
            <div class="quick-actions">
                <a href="students.php" class="quick-action">
                    <div class="quick-action-icon orange">👥</div>
                    <div class="quick-action-text">
                        <h3>Aggiungi Studente</h3>
                        <p>Invita nuovi membri</p>
                    </div>
                </a>
                <a href="workouts.php" class="quick-action">
                    <div class="quick-action-icon blue">🏋️</div>
                    <div class="quick-action-text">
                        <h3>Crea Workout</h3>
                        <p>Nuovo allenamento</p>
                    </div>
                </a>
            </div>
        </div>
    </div>
</body>

</html>