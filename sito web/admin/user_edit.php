<?php
ini_set('display_errors', 0);
error_reporting(0);

require_once 'auth.php';
require_once '../api/config.php';

$id = isset($_GET['id']) ? (int) $_GET['id'] : 0;
$message = '';
$error = '';
$user = null;
$teams = [];

// Load teams for dropdown
if ($pdo) {
    try {
        $teams = $pdo->query("SELECT id, name FROM teams ORDER BY name")->fetchAll();
    } catch (Exception $e) {
    }
}

if ($pdo === null) {
    $error = "Errore connessione database.";
} else {
    try {
        $stmt = $pdo->prepare("SELECT * FROM users WHERE id = ?");
        $stmt->execute([$id]);
        $user = $stmt->fetch();

        if (!$user) {
            $error = "Utente non trovato.";
        }
    } catch (Exception $e) {
        $error = "Errore database.";
    }
}

if ($_SERVER['REQUEST_METHOD'] === 'POST' && $user && $pdo !== null) {
    try {
        // Invia Email Reset Password
        if (isset($_POST['send_reset_email'])) {
            // Genera token sicuro
            $token = bin2hex(random_bytes(32)); // 64 caratteri
            $expires = date('Y-m-d H:i:s', strtotime('+24 hours'));

            // Salva token nel database
            $stmt = $pdo->prepare("UPDATE users SET reset_token = ?, reset_token_expires = ? WHERE id = ?");
            $stmt->execute([$token, $expires, $id]);

            // Costruisci link reset
            $resetLink = "https://timerinfo.it/auth/reset-password.php?token=" . $token;

            // Prepara email
            $to = $user['email'];
            $subject = "Reset Password - Point Fight";
            $emailBody = "
                <html>
                <body style='font-family: Arial, sans-serif; background: #f4f4f4; padding: 20px;'>
                    <div style='max-width: 600px; margin: 0 auto; background: white; border-radius: 10px; padding: 30px; box-shadow: 0 2px 10px rgba(0,0,0,0.1);'>
                        <h1 style='color: #ff6b35; text-align: center;'>🔐 Reset Password</h1>
                        <p style='font-size: 16px; color: #333;'>Ciao <strong>" . htmlspecialchars($user['username'] ?? 'Utente') . "</strong>,</p>
                        <p style='font-size: 14px; color: #666;'>Hai ricevuto questa email perché è stata richiesta una reimpostazione della password per il tuo account Point Fight.</p>
                        <p style='font-size: 14px; color: #666;'>Clicca sul pulsante qui sotto per resettare la tua password:</p>
                        <div style='text-align: center; margin: 30px 0;'>
                            <a href='" . $resetLink . "' style='background: linear-gradient(135deg, #ff6b35, #ff4444); color: white; padding: 15px 40px; text-decoration: none; border-radius: 8px; font-weight: bold; display: inline-block;'>
                                Reset Password
                            </a>
                        </div>
                        <p style='font-size: 13px; color: #999;'>Oppure copia e incolla questo link nel tuo browser:</p>
                        <p style='font-size: 12px; color: #666; background: #f9f9f9; padding: 10px; border-radius: 5px; word-break: break-all;'>" . $resetLink . "</p>
                        <hr style='border: none; border-top: 1px solid #eee; margin: 30px 0;'>
                        <p style='font-size: 12px; color: #999;'>Questo link scadrà tra 24 ore.</p>
                        <p style='font-size: 12px; color: #999;'>Se non hai richiesto questa reimpostazione, ignora questa email.</p>
                        <p style='font-size: 12px; color: #999; text-align: center; margin-top: 20px;'>© 2026 Point Fight - Timer & Workouts</p>
                    </div>
                </body>
                </html>
            ";

            $headers = "MIME-Version: 1.0\r\n";
            $headers .= "Content-Type: text/html; charset=UTF-8\r\n";
            $headers .= "From: Point Fight <noreply@timerinfo.it>\r\n";

            // Invia email
            if (mail($to, $subject, $emailBody, $headers)) {
                $message = "Email di reset password inviata a " . htmlspecialchars($user['email']) . "!";
            } else {
                $error = "Errore nell'invio dell'email. Verifica configurazione SMTP del server.";
            }
        }

        // Elimina utente
        if (isset($_POST['delete'])) {
            $stmt = $pdo->prepare("DELETE FROM users WHERE id = ?");
            $stmt->execute([$id]);
            header("Location: dashboard.php");
            exit();
        }

        // Aggiorna abbonamento
        if (isset($_POST['update_subscription'])) {
            $plan = $_POST['subscription_plan'] ?? 'none';
            $is_premium = ($plan !== 'none') ? 1 : 0;
            $team_id = isset($_POST['team_id']) && $_POST['team_id'] !== '' ? (int) $_POST['team_id'] : null;

            $premium_until = $user['premium_until'];
            if ($plan !== 'none' && $plan !== $user['subscription_plan']) {
                $date = new DateTime();
                if ($plan == 'monthly')
                    $date->modify('+1 month');
                if ($plan == 'quarterly')
                    $date->modify('+3 months');
                if ($plan == 'yearly')
                    $date->modify('+1 year');
                $premium_until = $date->format('Y-m-d H:i:s');
            } elseif ($plan == 'none') {
                $premium_until = null;
            }

            $stmt = $pdo->prepare("UPDATE users SET subscription_plan = ?, is_premium = ?, premium_until = ?, team_id = ? WHERE id = ?");
            if ($stmt->execute([$plan, $is_premium, $premium_until, $team_id, $id])) {
                $message = "Utente aggiornato!";
                $stmt = $pdo->prepare("SELECT * FROM users WHERE id = ?");
                $stmt->execute([$id]);
                $user = $stmt->fetch();
            } else {
                $error = "Errore aggiornamento.";
            }
        }
    } catch (Exception $e) {
        $error = "Errore database: " . $e->getMessage();
    }
}
?>
<!DOCTYPE html>
<html lang="it">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Modifica Utente - Point Fight Admin</title>
    <link rel="stylesheet" href="../css/admin.css">
</head>

<body>
    <div class="container">
        <!-- Header come dashboard -->
        <div class="header">
            <h1>✏️ Modifica Utente #<?php echo $user['id'] ?? '?'; ?></h1>
            <div class="nav-links">
                <a href="dashboard.php" style="color: var(--text-secondary);">← Dashboard</a>
                <a href="logout.php" class="logout">Logout</a>
            </div>
        </div>

        <?php if ($message): ?>
            <div class="card" style="background: rgba(76, 175, 80, 0.15); border-color: var(--success);">
                <p style="color: var(--success); margin: 0;">✅ <?php echo htmlspecialchars($message); ?></p>
            </div>
        <?php endif; ?>

        <?php if ($error): ?>
            <div class="card" style="background: rgba(239, 68, 68, 0.15); border-color: var(--danger);">
                <p style="color: var(--danger); margin: 0;">❌ <?php echo htmlspecialchars($error); ?></p>
            </div>
        <?php endif; ?>

        <?php if ($user): ?>
            <!-- Card Info Utente -->
            <div class="card">
                <h2>📋 Informazioni Utente</h2>
                <div class="stats" style="margin-bottom: 0;">
                    <div class="stat-card">
                        <h3>📧 Email</h3>
                        <p style="font-size: 16px; font-weight: 400; color: var(--text-primary);">
                            <?php echo htmlspecialchars($user['email']); ?>
                        </p>
                    </div>
                    <div class="stat-card">
                        <h3>👤 Username</h3>
                        <p style="font-size: 16px; font-weight: 400; color: var(--text-primary);">
                            <?php echo htmlspecialchars($user['username'] ?? 'N/A'); ?>
                        </p>
                    </div>
                    <div class="stat-card">
                        <h3>📅 Registrato</h3>
                        <p style="font-size: 16px; font-weight: 400; color: var(--text-primary);">
                            <?php echo date('d/m/Y', strtotime($user['created_at'])); ?>
                        </p>
                    </div>
                    <div class="stat-card">
                        <h3>💎 Status</h3>
                        <p style="font-size: 16px; font-weight: 400;">
                            <?php if ($user['is_premium']): ?>
                                <span class="badge badge-premium">⭐ Premium</span>
                            <?php else: ?>
                                <span class="badge badge-free">Free</span>
                            <?php endif; ?>
                        </p>
                    </div>
                </div>
            </div>

            <!-- Form Modifica -->
            <div class="card">
                <h2>⚙️ Modifica Abbonamento</h2>
                <form method="POST">
                    <div class="form-row">
                        <div class="form-group">
                            <label>USERNAME</label>
                            <input type="text" value="<?php echo htmlspecialchars($user['username'] ?? ''); ?>" disabled>
                        </div>

                        <div class="form-group">
                            <label>EMAIL</label>
                            <input type="text" value="<?php echo htmlspecialchars($user['email']); ?>" disabled>
                        </div>
                    </div>

                    <div class="form-row">
                        <div class="form-group">
                            <label>PIANO ABBONAMENTO</label>
                            <select name="subscription_plan">
                                <option value="none" <?php echo $user['subscription_plan'] == 'none' ? 'selected' : ''; ?>>
                                    Nessuno (Free)
                                </option>
                                <option value="monthly" <?php echo $user['subscription_plan'] == 'monthly' ? 'selected' : ''; ?>>
                                    Mensile
                                </option>
                                <option value="quarterly" <?php echo $user['subscription_plan'] == 'quarterly' ? 'selected' : ''; ?>>
                                    Trimestrale
                                </option>
                                <option value="yearly" <?php echo $user['subscription_plan'] == 'yearly' ? 'selected' : ''; ?>>
                                    Annuale
                                </option>
                            </select>
                        </div>

                        <div class="form-group">
                            <label>SCADENZA PREMIUM</label>
                            <input type="text"
                                value="<?php echo $user['premium_until'] ? date('d/m/Y H:i', strtotime($user['premium_until'])) : 'Mai'; ?>"
                                disabled>
                        </div>
                    </div>

                    <div class="form-group">
                        <label>🏆 TEAM (per statistiche coach)</label>
                        <select name="team_id">
                            <option value="">-- Nessun Team --</option>
                            <?php foreach ($teams as $team): ?>
                                <option value="<?php echo $team['id']; ?>" <?php echo $user['team_id'] == $team['id'] ? 'selected' : ''; ?>>
                                    <?php echo htmlspecialchars($team['name']); ?>
                                </option>
                            <?php endforeach; ?>
                        </select>
                        <small style="display: block; margin-top: 6px; color: var(--text-secondary); font-size: 12px;">
                            ℹ️ Assegna l'utente a un team per abilitare le statistiche coach
                        </small>
                    </div>

                    <div style="display: flex; gap: 12px; margin-top: 24px;">
                        <button type="submit" name="update_subscription" class="btn btn-primary" style="flex: 1;">💾 SALVA
                            MODIFICHE</button>
                        <button type="submit" name="send_reset_email" class="btn btn-secondary"
                            onclick="return confirm('Inviare email di reset password a <?php echo htmlspecialchars($user['email']); ?>?');">
                            📧 Invia Reset Password
                        </button>
                        <button type="submit" name="delete" class="btn btn-danger"
                            onclick="return confirm('Eliminare questo utente? Azione irreversibile!');">
                            🗑️ ELIMINA
                        </button>
                    </div>
                </form>
            </div>
        <?php else: ?>
            <div class="card">
                <h2>❌ Errore</h2>
                <p>Utente non trovato.</p>
                <a href="dashboard.php" class="btn btn-primary" style="display: inline-block; margin-top: 16px;">← Torna
                    alla Dashboard</a>
            </div>
        <?php endif; ?>
    </div>
</body>

</html>