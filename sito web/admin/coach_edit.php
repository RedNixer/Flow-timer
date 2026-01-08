<?php
ini_set('display_errors', 0);
error_reporting(0);

require_once 'auth.php';
require_once '../api/config.php';

$id = isset($_GET['id']) ? (int) $_GET['id'] : 0;
$message = '';
$error = '';
$coach = null;
$teams = [];

// Load teams for dropdown
if ($pdo) {
    try {
        $teams = $pdo->query("SELECT id, name FROM teams ORDER BY name")->fetchAll();
    } catch (Exception $e) {
    }
}

// Load coach
if ($pdo === null) {
    $error = "Errore connessione database.";
} else {
    try {
        $stmt = $pdo->prepare("SELECT c.*, t.name as team_name FROM coaches c LEFT JOIN teams t ON c.team_id = t.id WHERE c.id = ?");
        $stmt->execute([$id]);
        $coach = $stmt->fetch();

        if (!$coach) {
            $error = "Coach non trovato.";
        }
    } catch (Exception $e) {
        $error = "Errore database.";
    }
}

// Handle form submission
if ($_SERVER['REQUEST_METHOD'] === 'POST' && $coach && $pdo !== null) {
    try {
        // Delete coach
        if (isset($_POST['delete'])) {
            $stmt = $pdo->prepare("DELETE FROM coaches WHERE id = ?");
            $stmt->execute([$id]);
            header("Location: coaches.php");
            exit();
        }

        // Change email - send verification
        if (isset($_POST['change_email'])) {
            $newEmail = trim($_POST['new_email'] ?? '');

            if (empty($newEmail) || !filter_var($newEmail, FILTER_VALIDATE_EMAIL)) {
                $error = "Email non valida.";
            } elseif ($newEmail === $coach['email']) {
                $error = "La nuova email è uguale a quella attuale.";
            } else {
                // Check if email already exists
                $stmt = $pdo->prepare("SELECT id FROM coaches WHERE email = ? AND id != ?");
                $stmt->execute([$newEmail, $id]);
                if ($stmt->fetch()) {
                    $error = "Questa email è già in uso da un altro coach.";
                } else {
                    // Generate verification token
                    $token = bin2hex(random_bytes(32));
                    $expires = date('Y-m-d H:i:s', strtotime('+24 hours'));

                    // Save pending email
                    $stmt = $pdo->prepare("UPDATE coaches SET pending_email = ?, email_verification_token = ?, email_verification_expires = ? WHERE id = ?");
                    $stmt->execute([$newEmail, $token, $expires, $id]);

                    // Build verification link
                    $verifyLink = "https://timerinfo.it/auth/verify-email-coach.php?token=" . $token;

                    // Email 1: Notification to OLD email
                    $oldEmailBody = "
                        <html>
                        <body style='font-family: Arial, sans-serif; background: #f4f4f4; padding: 20px;'>
                            <div style='max-width: 600px; margin: 0 auto; background: white; border-radius: 10px; padding: 30px;'>
                                <h1 style='color: #ff6b35;'>⚠️ Richiesta Cambio Email</h1>
                                <p>Ciao <strong>" . htmlspecialchars($coach['name'] ?? 'Coach') . "</strong>,</p>
                                <p>È stata richiesta una modifica dell'email per il tuo account Coach.</p>
                                <p><strong>Nuova email richiesta:</strong> " . htmlspecialchars($newEmail) . "</p>
                                <p>La modifica sarà effettiva solo se il proprietario della nuova email conferma cliccando sul link ricevuto.</p>
                                <p>Se non hai richiesto tu questa modifica, contatta immediatamente l'amministratore.</p>
                                <p style='font-size: 12px; color: #999; margin-top: 30px;'>© 2025 Point Fight</p>
                            </div>
                        </body>
                        </html>
                    ";

                    $headers = "MIME-Version: 1.0\r\n";
                    $headers .= "Content-Type: text/html; charset=UTF-8\r\n";
                    $headers .= "From: Point Fight <noreply@timerinfo.it>\r\n";

                    mail($coach['email'], "Richiesta Cambio Email - Point Fight", $oldEmailBody, $headers);

                    // Email 2: Verification to NEW email
                    $newEmailBody = "
                        <html>
                        <body style='font-family: Arial, sans-serif; background: #f4f4f4; padding: 20px;'>
                            <div style='max-width: 600px; margin: 0 auto; background: white; border-radius: 10px; padding: 30px;'>
                                <h1 style='color: #ff6b35; text-align: center;'>✅ Conferma Nuova Email</h1>
                                <p>Ciao <strong>" . htmlspecialchars($coach['name'] ?? 'Coach') . "</strong>,</p>
                                <p>È stata richiesta l'associazione di questo indirizzo email al tuo account Coach Point Fight.</p>
                                <p>Clicca sul pulsante per confermare:</p>
                                <div style='text-align: center; margin: 30px 0;'>
                                    <a href='" . $verifyLink . "' style='background: linear-gradient(135deg, #ff6b35, #ff4444); color: white; padding: 15px 40px; text-decoration: none; border-radius: 8px; font-weight: bold; display: inline-block;'>
                                        Conferma Email
                                    </a>
                                </div>
                                <p style='font-size: 13px; color: #999;'>Oppure copia questo link:</p>
                                <p style='font-size: 12px; background: #f9f9f9; padding: 10px; border-radius: 5px; word-break: break-all;'>" . $verifyLink . "</p>
                                <p style='font-size: 12px; color: #999;'>Questo link scadrà tra 24 ore.</p>
                                <p style='font-size: 12px; color: #999;'>Se non hai richiesto questa modifica, ignora questa email.</p>
                                <p style='font-size: 12px; color: #999; text-align: center; margin-top: 30px;'>© 2025 Point Fight</p>
                            </div>
                        </body>
                        </html>
                    ";

                    if (mail($newEmail, "Conferma Email Coach - Point Fight", $newEmailBody, $headers)) {
                        $message = "Email di verifica inviata a " . htmlspecialchars($newEmail) . ". Il coach deve confermare entro 24 ore.";
                        // Reload coach data
                        $stmt = $pdo->prepare("SELECT c.*, t.name as team_name FROM coaches c LEFT JOIN teams t ON c.team_id = t.id WHERE c.id = ?");
                        $stmt->execute([$id]);
                        $coach = $stmt->fetch();
                    } else {
                        $error = "Errore nell'invio dell'email.";
                    }
                }
            }
        }

        // Update name and team
        if (isset($_POST['update_info'])) {
            $name = trim($_POST['name'] ?? '');
            $teamId = intval($_POST['team_id'] ?? 0);

            if (empty($teamId)) {
                $error = "Team obbligatorio.";
            } else {
                $stmt = $pdo->prepare("UPDATE coaches SET name = ?, team_id = ? WHERE id = ?");
                if ($stmt->execute([$name, $teamId, $id])) {
                    $message = "Informazioni aggiornate!";
                    // Reload
                    $stmt = $pdo->prepare("SELECT c.*, t.name as team_name FROM coaches c LEFT JOIN teams t ON c.team_id = t.id WHERE c.id = ?");
                    $stmt->execute([$id]);
                    $coach = $stmt->fetch();
                } else {
                    $error = "Errore aggiornamento.";
                }
            }
        }
    } catch (Exception $e) {
        $error = "Errore: " . $e->getMessage();
    }
}
?>
<!DOCTYPE html>
<html lang="it">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Modifica Coach - Point Fight Admin</title>
    <link rel="stylesheet" href="../css/admin.css">
</head>

<body>
    <div class="container">
        <div class="header">
            <h1>✏️ Modifica Coach #
                <?php echo $coach['id'] ?? '?'; ?>
            </h1>
            <div class="nav-links">
                <a href="coaches.php" style="color: var(--text-secondary);">← Coach</a>
                <a href="logout.php" class="logout">Logout</a>
            </div>
        </div>

        <?php if ($message): ?>
            <div class="card" style="background: rgba(76, 175, 80, 0.15); border-color: var(--success);">
                <p style="color: var(--success); margin: 0;">✅
                    <?php echo htmlspecialchars($message); ?>
                </p>
            </div>
        <?php endif; ?>

        <?php if ($error): ?>
            <div class="card" style="background: rgba(239, 68, 68, 0.15); border-color: var(--danger);">
                <p style="color: var(--danger); margin: 0;">❌
                    <?php echo htmlspecialchars($error); ?>
                </p>
            </div>
        <?php endif; ?>

        <?php if ($coach): ?>
            <!-- Card Info Coach -->
            <div class="card">
                <h2>📋 Informazioni Coach</h2>
                <div class="stats" style="margin-bottom: 0;">
                    <div class="stat-card">
                        <h3>📧 Email Attuale</h3>
                        <p style="font-size: 16px; font-weight: 400; color: var(--text-primary);">
                            <?php echo htmlspecialchars($coach['email']); ?>
                        </p>
                    </div>
                    <div class="stat-card">
                        <h3>👤 Nome</h3>
                        <p style="font-size: 16px; font-weight: 400; color: var(--text-primary);">
                            <?php echo htmlspecialchars($coach['name'] ?? 'N/A'); ?>
                        </p>
                    </div>
                    <div class="stat-card">
                        <h3>🏆 Team</h3>
                        <p style="font-size: 16px; font-weight: 400;">
                            <span class="badge badge-primary">
                                <?php echo htmlspecialchars($coach['team_name'] ?? '-'); ?>
                            </span>
                        </p>
                    </div>
                    <?php if ($coach['pending_email']): ?>
                        <div class="stat-card">
                            <h3>⏳ Email in Attesa</h3>
                            <p style="font-size: 14px; font-weight: 400; color: var(--warning);">
                                <?php echo htmlspecialchars($coach['pending_email']); ?>
                                <br><small style="color: var(--text-secondary);">In attesa di verifica</small>
                            </p>
                        </div>
                    <?php endif; ?>
                </div>
            </div>

            <!-- Form Modifica Info -->
            <div class="card">
                <h2>⚙️ Modifica Informazioni</h2>
                <form method="POST">
                    <div class="form-row">
                        <div class="form-group">
                            <label>NOME COACH</label>
                            <input type="text" name="name" value="<?php echo htmlspecialchars($coach['name'] ?? ''); ?>"
                                placeholder="Es: Mario Rossi">
                        </div>

                        <div class="form-group">
                            <label>TEAM *</label>
                            <select name="team_id" required>
                                <?php foreach ($teams as $team): ?>
                                    <option value="<?php echo $team['id']; ?>" <?php echo $coach['team_id'] == $team['id'] ? 'selected' : ''; ?>>
                                        <?php echo htmlspecialchars($team['name']); ?>
                                    </option>
                                <?php endforeach; ?>
                            </select>
                        </div>
                    </div>

                    <button type="submit" name="update_info" class="btn btn-primary">💾 SALVA INFORMAZIONI</button>
                </form>
            </div>

            <!-- Form Cambio Email -->
            <div class="card">
                <h2>📧 Cambio Email (con verifica)</h2>
                <form method="POST">
                    <div class="form-group">
                        <label>NUOVA EMAIL</label>
                        <input type="email" name="new_email" placeholder="nuova@email.com" required>
                    </div>
                    <div
                        style="background: rgba(0, 217, 255, 0.1); border: 1px solid rgba(0, 217, 255, 0.3); padding: 12px; border-radius: 8px; margin-bottom: 16px;">
                        <p style="font-size: 13px; color: var(--secondary); margin: 0;">
                            ℹ️ Il coach riceverà un'email di verifica alla nuova email. La modifica sarà effettiva solo dopo
                            la conferma.
                        </p>
                    </div>
                    <button type="submit" name="change_email" class="btn btn-secondary">📧 INVIA VERIFICA EMAIL</button>
                </form>
            </div>

            <!-- Actions -->
            <div class="card">
                <h2>⚠️ Azioni Pericolose</h2>
                <form method="POST">
                    <button type="submit" name="delete" class="btn btn-danger"
                        onclick="return confirm('Eliminare questo coach? Azione irreversibile!');">
                        🗑️ ELIMINA COACH
                    </button>
                </form>
            </div>
        <?php else: ?>
            <div class="card">
                <h2>❌ Errore</h2>
                <p>Coach non trovato.</p>
                <a href="coaches.php" class="btn btn-primary" style="display: inline-block; margin-top: 16px;">← Torna ai
                    Coach</a>
            </div>
        <?php endif; ?>
    </div>
</body>

</html>