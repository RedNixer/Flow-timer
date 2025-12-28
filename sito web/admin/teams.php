<?php
ini_set('display_errors', 0);
error_reporting(0);

require_once 'auth.php';
require_once '../api/config.php';

$teams = [];
$error = '';
$success = '';

// Handle form submission
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $name = trim($_POST['name'] ?? '');
    $city = trim($_POST['city'] ?? '');

    if (empty($name)) {
        $error = "Il nome del team è obbligatorio.";
    } else {
        try {
            $stmt = $pdo->prepare("INSERT INTO teams (name, city) VALUES (?, ?)");
            $stmt->execute([$name, $city]);
            $success = "Team '$name' creato con successo!";
        } catch (Exception $e) {
            $error = "Errore durante la creazione del team.";
        }
    }
}

// Delete team
if (isset($_GET['delete'])) {
    try {
        $stmt = $pdo->prepare("DELETE FROM teams WHERE id = ?");
        $stmt->execute([$_GET['delete']]);
        $success = "Team eliminato.";
    } catch (Exception $e) {
        $error = "Impossibile eliminare il team.";
    }
}

// Load teams
if ($pdo) {
    try {
        $stmt = $pdo->query("SELECT t.*, 
            (SELECT COUNT(*) FROM coaches c WHERE c.team_id = t.id) as coach_count,
            (SELECT COUNT(*) FROM team_invites ti WHERE ti.team_id = t.id) as student_count
            FROM teams t ORDER BY t.id DESC");
        $teams = $stmt->fetchAll();
    } catch (Exception $e) {
        $error = "Errore caricamento team.";
    }
}
?>
<!DOCTYPE html>
<html lang="it">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Team - Point Fight Admin</title>
    <link rel="stylesheet" href="../css/admin.css">
</head>

<body>
    <div class="container">
        <div class="header">
            <h1>🏆 Gestione Team</h1>
            <nav class="nav">
                <a href="dashboard.php">Utenti</a>
                <a href="teams.php" class="active">Team</a>
                <a href="coaches.php">Coach</a>
                <a href="logout.php" class="logout">Logout</a>
            </nav>
        </div>

        <?php if ($success): ?>
            <div class="success"><?php echo htmlspecialchars($success); ?></div>
        <?php endif; ?>
        <?php if ($error): ?>
            <div class="error"><?php echo htmlspecialchars($error); ?></div>
        <?php endif; ?>

        <div class="card">
            <h2>➕ Crea Nuovo Team</h2>
            <form method="POST">
                <div class="form-row">
                    <div class="form-group">
                        <label>Nome Team *</label>
                        <input type="text" name="name" placeholder="Es: Boxing Club Roma" required>
                    </div>
                    <div class="form-group">
                        <label>Città</label>
                        <input type="text" name="city" placeholder="Es: Roma">
                    </div>
                </div>
                <button type="submit" class="btn btn-primary">Crea Team</button>
            </form>
        </div>

        <div class="card">
            <h2>📋 Team Esistenti</h2>
            <table>
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Nome</th>
                        <th>Città</th>
                        <th>Coach</th>
                        <th>Studenti</th>
                        <th>Azioni</th>
                    </tr>
                </thead>
                <tbody>
                    <?php if (empty($teams)): ?>
                        <tr>
                            <td colspan="6" class="text-center text-muted">Nessun team creato</td>
                        </tr>
                    <?php else: ?>
                        <?php foreach ($teams as $team): ?>
                            <tr>
                                <td>#<?php echo $team['id']; ?></td>
                                <td><strong><?php echo htmlspecialchars($team['name']); ?></strong></td>
                                <td><?php echo htmlspecialchars($team['city'] ?? '-'); ?></td>
                                <td><span class="badge badge-primary"><?php echo $team['coach_count']; ?></span></td>
                                <td><span class="badge badge-success"><?php echo $team['student_count']; ?></span></td>
                                <td>
                                    <a href="?delete=<?php echo $team['id']; ?>" class="btn btn-danger"
                                        onclick="return confirm('Eliminare questo team?')">Elimina</a>
                                </td>
                            </tr>
                        <?php endforeach; ?>
                    <?php endif; ?>
                </tbody>
            </table>
        </div>
    </div>
</body>

</html>