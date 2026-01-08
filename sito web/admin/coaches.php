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

// Send reset password email
if (isset($_GET['reset']) && $pdo) {
    $coachId = intval($_GET['reset']);
    try {
        $stmt = $pdo->prepare("SELECT * FROM coaches WHERE id = ?");
        $stmt->execute([$coachId]);
        $coach = $stmt->fetch();
        
        if ($coach) {
            // Generate token
            $token = bin2hex(random_bytes(32));
            $expires = date('Y-m-d H:i:s', strtotime('+24 hours'));
            
            // Save token
            $stmt = $pdo->prepare("UPDATE coaches SET reset_token = ?, reset_token_expires = ? WHERE id = ?");
            $stmt->execute([$token, $expires, $coachId]);
            
            // Build link
            $resetLink = "https://timerinfo.it/auth/reset-password-coach.php?token=" . $token;
            
            // Prepare email
            $to = $coach['email'];
            $subject = "Reset Password Coach - Point Fight";
            $emailBody = "
                <html>
                <body style='font-family: Arial, sans-serif; background: #f4f4f4; padding: 20px;'>
                    <div style='max-width: 600px; margin: 0 auto; background: white; border-radius: 10px; padding: 30px; box-shadow: 0 2px 10px rgba(0,0,0,0.1);'>
                        <h1 style='color: #ff6b35; text-align: center;'>👨‍🏫 Reset Password Coach</h1>
                        <p style='font-size: 16px; color: #333;'>Ciao <strong>" . htmlspecialchars($coach['name'] ?? 'Coach') . "</strong>,</p>
                        <p style='font-size: 14px; color: #666;'>È stata richiesta una reimpostazione della password per il tuo account Coach.</p>
                        <p style='font-size: 14px; color: #666;'>Clicca sul pulsante qui sotto per resettare la tua password:</p>
                        <div style='text-align: center; margin: 30px 0;'>
                            <a href='" . $resetLink . "' style='background: linear-gradient(135deg, #ff6b35, #ff4444); color: white; padding: 15px 40px; text-decoration: none; border-radius: 8px; font-weight: bold; display: inline-block;'>
                                Reset Password
                            </a>
                        </div>
                        <p style='font-size: 13px; color: #999;'>Oppure copia e incolla questo link:</p>
                        <p style='font-size: 12px; color: #666; background: #f9f9f9; padding: 10px; border-radius: 5px; word-break: break-all;'>" . $resetLink . "</p>
                        <hr style='border: none; border-top: 1px solid #eee; margin: 30px 0;'>
                        <p style='font-size: 12px; color: #999;'>Questo link scadrà tra 24 ore.</p>
                        <p style='font-size: 12px; color: #999; text-align: center; margin-top: 20px;'>© 2025 Point Fight - Coach Panel</p>
                    </div>
                </body>
                </html>
            ";
            
            $headers = "MIME-Version: 1.0\r\n";
            $headers .= "Content-Type: text/html; charset=UTF-8\r\n";
            $headers .= "From: Point Fight <noreply@timerinfo.it>\r\n";
            
            if (mail($to, $subject, $emailBody, $headers)) {
                $success = "Email di reset password inviata a " . htmlspecialchars($coach['email']) . "!";
            } else {
                $error = "Errore nell'invio dell'email.";
            }
        }
    } catch (Exception $e) {
        $error = "Errore: " . $e->getMessage();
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
                                    <a href="coach_edit.php?id=<?php echo $coach['id']; ?>" class="btn btn-secondary" style="margin-right: 8px;">✏️ Modifica</a>
                                    <a href="?reset=<?php echo $coach['id']; ?>" class="btn btn-secondary" onclick="return confirm('Inviare email di reset password a <?php echo htmlspecialchars($coach['email']); ?>?');" style="margin-right: 8px;">📧 Reset</a>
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
