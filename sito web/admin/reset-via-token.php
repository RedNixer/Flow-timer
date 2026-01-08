<?php
/**
 * Reset password admin via token
 * 
 * Questa pagina permette di resettare la password usando un token
 * generato dallo script CLI reset-token.php
 */
session_start();
require_once '../api/config.php';
require_once '../includes/csrf.php';

$error = '';
$success = '';
$validToken = false;
$adminUsername = '';
$tokenExpires = '';

$token = $_GET['token'] ?? $_POST['token'] ?? '';

// Verifica token se presente
if ($token && $pdo) {
    try {
        $stmt = $pdo->prepare("
            SELECT id, username, reset_token_expires 
            FROM admins 
            WHERE reset_token = ? AND reset_token_expires > NOW()
        ");
        $stmt->execute([$token]);
        $admin = $stmt->fetch();

        if ($admin) {
            $validToken = true;
            $adminUsername = $admin['username'];
            $tokenExpires = $admin['reset_token_expires'];
        }
    } catch (Exception $e) {
        $error = 'Errore di sistema.';
    }
}

// Processa form di reset
if ($_SERVER['REQUEST_METHOD'] === 'POST' && $validToken) {
    if (!CSRF::validate()) {
        $error = 'Token CSRF non valido. Ricarica la pagina.';
    } else {
        $newPassword = $_POST['new_password'] ?? '';
        $confirmPassword = $_POST['confirm_password'] ?? '';

        if (strlen($newPassword) < 6) {
            $error = 'La password deve avere almeno 6 caratteri.';
        } elseif ($newPassword !== $confirmPassword) {
            $error = 'Le password non coincidono.';
        } else {
            try {
                // Hash nuova password e invalida token
                $hash = password_hash($newPassword, PASSWORD_BCRYPT);
                $stmt = $pdo->prepare("
                    UPDATE admins 
                    SET password_hash = ?, reset_token = NULL, reset_token_expires = NULL 
                    WHERE reset_token = ?
                ");
                $stmt->execute([$hash, $token]);

                $success = 'Password aggiornata con successo!';
                $validToken = false; // Token usato, non mostrare più il form
            } catch (Exception $e) {
                $error = 'Errore durante l\'aggiornamento della password.';
            }
        }
    }
}
?>
<!DOCTYPE html>
<html lang="it">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Reset Password - Admin</title>
    <link rel="stylesheet" href="../css/admin.css">
    <style>
        .token-info {
            background: rgba(0, 217, 255, 0.1);
            border: 1px solid rgba(0, 217, 255, 0.3);
            border-radius: 8px;
            padding: 12px;
            margin-bottom: 20px;
            font-size: 14px;
        }

        .token-info strong {
            color: #00d9ff;
        }

        .expires {
            color: #ffc107;
            font-size: 12px;
            margin-top: 8px;
        }

        .password-requirements {
            font-size: 12px;
            color: var(--text-secondary);
            margin-top: 4px;
        }
    </style>
</head>

<body class="login-container">
    <div class="login-box">
        <h1>🔐 Reset Password Admin</h1>

        <?php if ($success): ?>
            <!-- Successo -->
            <div class="success">
                <?php echo htmlspecialchars($success); ?>
            </div>
            <p style="color: var(--text-secondary); margin: 16px 0;">
                Ora puoi accedere con la nuova password.
            </p>
            <a href="index.php" class="btn btn-primary" style="width:100%; display:block; text-align:center;">
                🔓 Vai al Login
            </a>

        <?php elseif ($validToken): ?>
            <!-- Form reset password -->
            <div class="token-info">
                <strong>👤 Admin:</strong>
                <?php echo htmlspecialchars($adminUsername); ?>
                <div class="expires">
                    ⏱️ Token valido fino:
                    <?php echo htmlspecialchars($tokenExpires); ?>
                </div>
            </div>

            <?php if ($error): ?>
                <div class="error">
                    <?php echo htmlspecialchars($error); ?>
                </div>
            <?php endif; ?>

            <form method="POST">
                <?php echo CSRF::inputField(); ?>
                <input type="hidden" name="token" value="<?php echo htmlspecialchars($token); ?>">

                <div class="form-group">
                    <label>Nuova Password</label>
                    <input type="password" name="new_password" required minlength="6" placeholder="Inserisci nuova password"
                        autofocus>
                    <p class="password-requirements">Minimo 6 caratteri</p>
                </div>

                <div class="form-group">
                    <label>Conferma Password</label>
                    <input type="password" name="confirm_password" required placeholder="Ripeti la password">
                </div>

                <button type="submit" class="btn btn-primary" style="width:100%;">
                    🔑 Aggiorna Password
                </button>
            </form>

        <?php else: ?>
            <!-- Token non valido o scaduto -->
            <div class="error" style="text-align: center;">
                <p style="font-size: 48px; margin-bottom: 16px;">❌</p>
                <p><strong>Token non valido o scaduto</strong></p>
                <p style="font-size: 14px; margin-top: 8px; color: var(--text-secondary);">
                    Il link di reset potrebbe essere scaduto (validità 15 minuti)
                    o già utilizzato.
                </p>
            </div>

            <div style="margin-top: 24px; padding: 16px; background: rgba(255,255,255,0.05); border-radius: 8px;">
                <p style="font-size: 14px; color: var(--text-secondary); margin-bottom: 12px;">
                    <strong>Come generare un nuovo token:</strong>
                </p>
                <ol style="font-size: 13px; color: var(--text-secondary); padding-left: 20px; line-height: 1.8;">
                    <li>Accedi al server via SSH</li>
                    <li>Esegui: <code
                            style="background:#333;padding:2px 6px;border-radius:4px;">php reset-token.php admin</code></li>
                    <li>Copia l'URL generato</li>
                </ol>
            </div>

            <a href="index.php" class="btn" style="width:100%; display:block; text-align:center; margin-top: 20px;">
                ← Torna al Login
            </a>
        <?php endif; ?>
    </div>
</body>

</html>