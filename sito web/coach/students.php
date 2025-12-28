<?php
ini_set('display_errors', 0);
error_reporting(0);

require_once 'auth.php';
require_once '../api/config.php';

$students = [];
$error = '';
$success = '';

// Add student
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['add_student'])) {
    $email = trim($_POST['email'] ?? '');
    if (empty($email) || !filter_var($email, FILTER_VALIDATE_EMAIL)) {
        $error = "Inserisci un'email valida.";
    } else {
        try {
            $stmt = $pdo->prepare("SELECT team_id FROM team_invites WHERE student_email = ?");
            $stmt->execute([$email]);
            if ($stmt->fetch()) {
                $error = "Questa email è già associata a un team.";
            } else {
                $stmt = $pdo->prepare("INSERT INTO team_invites (team_id, student_email, invited_by) VALUES (?, ?, ?)");
                $stmt->execute([$_SESSION['team_id'], $email, $_SESSION['coach_id']]);
                $success = "Studente '$email' aggiunto!";
            }
        } catch (Exception $e) {
            $error = "Errore: " . $e->getMessage();
        }
    }
}

// Remove student
if (isset($_GET['remove'])) {
    try {
        $removeId = intval($_GET['remove']);
        $teamId = $_SESSION['team_id'];

        $stmt = $pdo->prepare("DELETE FROM team_invites WHERE id = ? AND team_id = ?");
        $stmt->execute([$removeId, $teamId]);

        if ($stmt->rowCount() > 0) {
            $success = "Studente rimosso.";
        } else {
            $error = "Studente non trovato (ID: $removeId, Team: $teamId).";
        }
    } catch (Exception $e) {
        $error = "Errore: " . $e->getMessage();
    }
}

// Load students
if ($pdo) {
    try {
        $stmt = $pdo->prepare("SELECT ti.id, ti.student_email, u.id as user_id, u.username 
                               FROM team_invites ti 
                               LEFT JOIN users u ON u.email = ti.student_email 
                               WHERE ti.team_id = ?");
        $stmt->execute([$_SESSION['team_id']]);
        $students = $stmt->fetchAll();
    } catch (Exception $e) {
        $error = "Errore caricamento: " . $e->getMessage();
    }
}
?>
<!DOCTYPE html>
<html lang="it">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Studenti - <?php echo htmlspecialchars($_SESSION['team_name'] ?? 'Team'); ?></title>
    <link rel="stylesheet" href="../css/coach.css">
</head>

<body>
    <div class="container">
        <div class="header">
            <h1>👥 Studenti - <?php echo htmlspecialchars($_SESSION['team_name'] ?? 'Team'); ?></h1>
            <a href="logout.php">🚪 Esci</a>
        </div>

        <nav class="nav">
            <a href="dashboard.php">Dashboard</a>
            <a href="students.php" class="active">Studenti</a>
            <a href="workouts.php">Workout</a>
        </nav>

        <?php if ($success): ?>
            <div class="success"><?php echo htmlspecialchars($success); ?></div>
        <?php endif; ?>
        <?php if ($error): ?>
            <div class="error"><?php echo htmlspecialchars($error); ?></div>
        <?php endif; ?>

        <div class="card">
            <h2>➕ Aggiungi Studente</h2>
            <form method="POST" class="add-form">
                <input type="email" name="email" placeholder="Email dello studente..." required>
                <button type="submit" name="add_student">Aggiungi</button>
            </form>
        </div>

        <div class="card">
            <h2>📋 Lista Studenti (<?php echo count($students); ?>)</h2>
            <?php if (empty($students)): ?>
                <div class="empty">Nessuno studente nel team</div>
            <?php else: ?>
                <ul class="student-list">
                    <?php foreach ($students as $s): ?>
                        <li class="student-item">
                            <div class="student-info">
                                <h3><?php echo htmlspecialchars($s['student_email']); ?></h3>
                                <p><?php echo $s['user_id'] ? '@' . htmlspecialchars($s['username']) . ' - Registrato' : 'Non ancora registrato'; ?>
                                </p>
                            </div>
                            <div>
                                <span class="badge <?php echo $s['user_id'] ? 'badge-active' : 'badge-pending'; ?>">
                                    <?php echo $s['user_id'] ? '✅ Attivo' : '⏳ In attesa'; ?>
                                </span>
                                <a href="?remove=<?php echo $s['id']; ?>" class="btn-remove"
                                    onclick="return confirm('Rimuovere?')">❌</a>
                            </div>
                        </li>
                    <?php endforeach; ?>
                </ul>
            <?php endif; ?>
        </div>
    </div>
</body>

</html>