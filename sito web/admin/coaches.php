<?php
ini_set('display_errors', 0);
error_reporting(0);

require_once 'auth.php';
require_once '../api/config.php';

$coaches = [];
$teams = [];
$error = '';
$success = '';

// Load teams for dropdown
if ($pdo) {
    try {
        $teams = $pdo->query("SELECT id, name FROM teams ORDER BY name")->fetchAll();
    } catch (Exception $e) {}
}

// Handle form submission
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $team_id = intval($_POST['team_id'] ?? 0);
    $email = trim($_POST['email'] ?? '');
    $name = trim($_POST['name'] ?? '');
    $password = $_POST['password'] ?? '';
    
    if (empty($team_id) || empty($email) || empty($password)) {
        $error = "Team, email e password sono obbligatori.";
    } else {
        try {
            $password_hash = password_hash($password, PASSWORD_BCRYPT);
            $stmt = $pdo->prepare("INSERT INTO coaches (team_id, email, password_hash, name) VALUES (?, ?, ?, ?)");
            $stmt->execute([$team_id, $email, $password_hash, $name]);
            $success = "Coach '$name' creato con successo!";
        } catch (Exception $e) {
            if (strpos($e->getMessage(), 'Duplicate') !== false) {
                $error = "Email già in uso.";
            } else {
                $error = "Errore durante la creazione del coach.";
            }
        }
    }
}

// Delete coach
if (isset($_GET['delete'])) {
    try {
        $stmt = $pdo->prepare("DELETE FROM coaches WHERE id = ?");
        $stmt->execute([$_GET['delete']]);
        $success = "Coach eliminato.";
    } catch (Exception $e) {
        $error = "Impossibile eliminare il coach.";
    }
}

// Load coaches
if ($pdo) {
    try {
        $stmt = $pdo->query("SELECT c.*, t.name as team_name FROM coaches c 
                             LEFT JOIN teams t ON c.team_id = t.id 
                             ORDER BY c.id DESC");
        $coaches = $stmt->fetchAll();
    } catch (Exception $e) {
        $error = "Errore caricamento coach.";
    }
}
?>
<!DOCTYPE html>
<html lang="it">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Coach - Point Fight Admin</title>
    <link rel="stylesheet" href="../css/admin.css">
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>👨‍🏫 Gestione Coach</h1>
            <nav class="nav">
                <a href="dashboard.php">Utenti</a>
                <a href="teams.php">Team</a>
                <a href="coaches.php" class="active">Coach</a>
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
            <h2>➕ Crea Nuovo Coach</h2>
            <?php if (empty($teams)): ?>
                <p class="text-muted">⚠️ Devi prima creare almeno un team. <a href="teams.php" style="color:#ff6b35;">Vai ai Team</a></p>
            <?php else: ?>
            <form method="POST">
                <div class="form-row">
                    <div class="form-group">
                        <label>Team *</label>
                        <select name="team_id" required>
                            <option value="">Seleziona team...</option>
                            <?php foreach ($teams as $team): ?>
                                <option value="<?php echo $team['id']; ?>"><?php echo htmlspecialchars($team['name']); ?></option>
                            <?php endforeach; ?>
                        </select>
                    </div>
                    <div class="form-group">
                        <label>Nome Coach</label>
                        <input type="text" name="name" placeholder="Es: Mario Rossi">
                    </div>
                </div>
                <div class="form-row">
                    <div class="form-group">
                        <label>Email *</label>
                        <input type="email" name="email" placeholder="coach@team.com" required>
                    </div>
                    <div class="form-group">
                        <label>Password *</label>
                        <input type="password" name="password" placeholder="Min 6 caratteri" required minlength="6">
                    </div>
                </div>
                <button type="submit" class="btn btn-primary">Crea Coach</button>
                <div class="info">
                    ℹ️ Il coach potrà accedere a <strong>/coach</strong> per gestire studenti e workout.
                </div>
            </form>
            <?php endif; ?>
        </div>
        
        <div class="card">
            <h2>📋 Coach Esistenti</h2>
            <table>
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Nome</th>
                        <th>Email</th>
                        <th>Team</th>
                        <th>Azioni</th>
                    </tr>
                </thead>
                <tbody>
                    <?php if (empty($coaches)): ?>
                        <tr><td colspan="5" class="text-center text-muted">Nessun coach creato</td></tr>
                    <?php else: ?>
                        <?php foreach ($coaches as $coach): ?>
                            <tr>
                                <td>#<?php echo $coach['id']; ?></td>
                                <td><strong><?php echo htmlspecialchars($coach['name'] ?? '-'); ?></strong></td>
                                <td><?php echo htmlspecialchars($coach['email']); ?></td>
                                <td><span class="badge badge-primary"><?php echo htmlspecialchars($coach['team_name'] ?? '-'); ?></span></td>
                                <td>
                                    <a href="?delete=<?php echo $coach['id']; ?>" class="btn btn-danger" onclick="return confirm('Eliminare questo coach?')">Elimina</a>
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
