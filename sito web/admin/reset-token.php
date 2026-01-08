<?php
/**
 * Reset Password Admin - Pagina Web Protetta
 * 
 * ISTRUZIONI:
 * 1. Carica questo file via FileZilla nella cartella /admin/
 * 2. Apri: https://timerinfo.it/admin/reset-token.php?secret=TUA_CHIAVE_SEGRETA
 * 3. Segui le istruzioni per resettare la password
 * 4. IMPORTANTE: Dopo l'uso, ELIMINA questo file o cambia la chiave segreta!
 */

session_start();
require_once '../api/config.php';
require_once '../includes/csrf.php';

// ═══════════════════════════════════════════════════════════════
// 🔐 CHIAVE SEGRETA - CAMBIA QUESTA STRINGA!
// ═══════════════════════════════════════════════════════════════
$SECRET_KEY = 'CAMBIA-QUESTA-CHIAVE-2024-reset';
// ═══════════════════════════════════════════════════════════════

$error = '';
$success = '';
$step = 'auth'; // auth -> select -> reset -> done

// Verifica chiave segreta
$providedSecret = $_GET['secret'] ?? $_POST['secret'] ?? '';
$isAuthorized = ($providedSecret === $SECRET_KEY);

// Rate limiting semplice via session
if (!isset($_SESSION['reset_attempts'])) {
    $_SESSION['reset_attempts'] = 0;
    $_SESSION['reset_first_attempt'] = time();
}

// Reset contatore dopo 1 ora
if (time() - $_SESSION['reset_first_attempt'] > 3600) {
    $_SESSION['reset_attempts'] = 0;
    $_SESSION['reset_first_attempt'] = time();
}

// Blocca dopo 5 tentativi
if ($_SESSION['reset_attempts'] >= 5) {
    die('❌ Troppi tentativi. Riprova tra 1 ora.');
}

if (!$isAuthorized && $_SERVER['REQUEST_METHOD'] === 'POST') {
    $_SESSION['reset_attempts']++;
}

// Assicurati che le colonne esistano
if ($pdo && $isAuthorized) {
    try {
        $pdo->exec("ALTER TABLE admins ADD COLUMN reset_token VARCHAR(64) NULL");
    } catch (Exception $e) {
    }
    try {
        $pdo->exec("ALTER TABLE admins ADD COLUMN reset_token_expires DATETIME NULL");
    } catch (Exception $e) {
    }
}

// Determina step
if ($isAuthorized) {
    if (isset($_POST['reset_password'])) {
        $step = 'reset';
    } elseif (isset($_POST['select_admin']) || isset($_GET['admin'])) {
        $step = 'select';
    } else {
        $step = 'select';
    }
}

// Processa reset password
if ($step === 'reset' && $_SERVER['REQUEST_METHOD'] === 'POST') {
    $adminId = $_POST['admin_id'] ?? '';
    $newPassword = $_POST['new_password'] ?? '';
    $confirmPassword = $_POST['confirm_password'] ?? '';

    if (!$adminId) {
        $error = 'Admin non selezionato.';
        $step = 'select';
    } elseif (strlen($newPassword) < 6) {
        $error = 'La password deve avere almeno 6 caratteri.';
    } elseif ($newPassword !== $confirmPassword) {
        $error = 'Le password non coincidono.';
    } else {
        try {
            $hash = password_hash($newPassword, PASSWORD_BCRYPT);
            $stmt = $pdo->prepare("UPDATE admins SET password_hash = ? WHERE id = ?");
            $stmt->execute([$hash, $adminId]);

            // Log per sicurezza
            $ip = getClientIP();
            error_log("[ADMIN RESET] Password reset for admin ID $adminId from IP $ip at " . date('Y-m-d H:i:s'));

            $success = 'Password aggiornata con successo!';
            $step = 'done';
        } catch (Exception $e) {
            $error = 'Errore durante l\'aggiornamento.';
        }
    }
}

// Carica lista admin
$admins = [];
$dbError = '';
if ($pdo && $isAuthorized) {
    try {
        // Prima prova con tutte le colonne
        $admins = $pdo->query("SELECT id, username, email, last_login FROM admins ORDER BY username")->fetchAll();
    } catch (Exception $e) {
        // Se fallisce, prova solo con le colonne base
        try {
            $admins = $pdo->query("SELECT id, username, NULL as email, NULL as last_login FROM admins ORDER BY username")->fetchAll();
        } catch (Exception $e2) {
            $dbError = $e2->getMessage();
        }
    }
} elseif (!$pdo) {
    $dbError = 'Connessione database non disponibile';
}
?>
<!DOCTYPE html>
<html lang="it">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="robots" content="noindex, nofollow">
    <title>🔐 Reset Admin Password</title>
    <link rel="stylesheet" href="../css/admin.css">
    <style>
        .warning-box {
            background: rgba(255, 193, 7, 0.15);
            border: 1px solid rgba(255, 193, 7, 0.5);
            border-radius: 8px;
            padding: 16px;
            margin-bottom: 20px;
            font-size: 13px;
            color: #ffc107;
        }

        .admin-card {
            background: rgba(255, 255, 255, 0.05);
            border: 1px solid rgba(255, 255, 255, 0.1);
            border-radius: 12px;
            padding: 16px;
            margin-bottom: 12px;
            cursor: pointer;
            transition: all 0.2s;
        }

        .admin-card:hover {
            background: rgba(255, 107, 53, 0.1);
            border-color: rgba(255, 107, 53, 0.5);
        }

        .admin-card.selected {
            background: rgba(255, 107, 53, 0.2);
            border-color: #ff6b35;
        }

        .admin-name {
            font-weight: bold;
            font-size: 16px;
        }

        .admin-meta {
            font-size: 12px;
            color: var(--text-secondary);
            margin-top: 4px;
        }

        .secret-form {
            max-width: 400px;
            margin: 100px auto;
            padding: 40px;
            background: var(--card-bg);
            border-radius: 16px;
            text-align: center;
        }
    </style>
</head>

<body class="login-container">

    <?php if (!$isAuthorized): ?>
        <!-- Richiesta chiave segreta -->
        <div class="secret-form">
            <h1 style="margin-bottom: 24px;">🔐 Accesso Protetto</h1>

            <?php if ($_SERVER['REQUEST_METHOD'] === 'POST'): ?>
                <div class="error">Chiave segreta non valida.</div>
            <?php endif; ?>

            <form method="GET">
                <div class="form-group">
                    <label>Chiave Segreta</label>
                    <input type="password" name="secret" placeholder="Inserisci chiave segreta" required autofocus>
                </div>
                <button type="submit" class="btn btn-primary" style="width:100%;">
                    🔓 Accedi
                </button>
            </form>

            <p style="margin-top: 20px; font-size: 12px; color: var(--text-secondary);">
                La chiave è definita nel file reset-token.php
            </p>
        </div>

    <?php else: ?>
        <div class="login-box" style="max-width: 450px;">
            <h1>🔐 Reset Password Admin</h1>

            <div class="warning-box">
                ⚠️ <strong>SICUREZZA:</strong> Dopo aver resettato la password,
                elimina questo file o cambia la chiave segreta nel codice!
            </div>

            <?php if ($error): ?>
                <div class="error"><?php echo htmlspecialchars($error); ?></div>
            <?php endif; ?>

            <?php if ($success): ?>
                <div class="success"><?php echo htmlspecialchars($success); ?></div>
            <?php endif; ?>

            <?php if ($step === 'done'): ?>
                <!-- Completato -->
                <a href="index.php" class="btn btn-primary" style="width:100%; display:block; text-align:center;">
                    🔓 Vai al Login
                </a>

            <?php elseif ($step === 'select' && !isset($_POST['select_admin'])): ?>
                <!-- Selezione admin -->
                <p style="margin-bottom: 16px; color: var(--text-secondary);">
                    Seleziona l'admin di cui vuoi resettare la password:
                </p>

                <?php if (empty($admins)): ?>
                    <div class="error">
                        Nessun admin trovato nel database.
                        <?php if ($dbError): ?>
                            <br><small style="opacity:0.7;">Debug:
                                <?php echo htmlspecialchars($dbError); ?>
                            </small>
                        <?php endif; ?>
                    </div>
                <?php else: ?>
                    <?php foreach ($admins as $admin): ?>
                        <form method="POST" style="margin: 0;">
                            <input type="hidden" name="secret" value="<?php echo htmlspecialchars($providedSecret); ?>">
                            <input type="hidden" name="select_admin" value="1">
                            <input type="hidden" name="admin_id" value="<?php echo $admin['id']; ?>">
                            <button type="submit" class="admin-card" style="width:100%; text-align:left; border:none;">
                                <div class="admin-name">👤 <?php echo htmlspecialchars($admin['username']); ?></div>
                                <div class="admin-meta">
                                    <?php if ($admin['email']): ?>
                                        📧 <?php echo htmlspecialchars($admin['email']); ?>
                                    <?php else: ?>
                                        📧 Email non configurata
                                    <?php endif; ?>
                                    <?php if ($admin['last_login']): ?>
                                        <br>🕐 Ultimo accesso: <?php echo $admin['last_login']; ?>
                                    <?php endif; ?>
                                </div>
                            </button>
                        </form>
                    <?php endforeach; ?>
                <?php endif; ?>

            <?php else: ?>
                <!-- Form nuova password -->
                <?php
                $selectedAdminId = $_POST['admin_id'] ?? $_GET['admin'] ?? '';
                $selectedAdmin = null;
                foreach ($admins as $a) {
                    if ($a['id'] == $selectedAdminId) {
                        $selectedAdmin = $a;
                        break;
                    }
                }
                ?>

                <?php if ($selectedAdmin): ?>
                    <div
                        style="background: rgba(0,217,255,0.1); border: 1px solid rgba(0,217,255,0.3); border-radius: 8px; padding: 12px; margin-bottom: 20px;">
                        <strong>👤 Admin:</strong> <?php echo htmlspecialchars($selectedAdmin['username']); ?>
                    </div>

                    <form method="POST">
                        <input type="hidden" name="secret" value="<?php echo htmlspecialchars($providedSecret); ?>">
                        <input type="hidden" name="admin_id" value="<?php echo $selectedAdminId; ?>">
                        <input type="hidden" name="reset_password" value="1">

                        <div class="form-group">
                            <label>Nuova Password</label>
                            <input type="password" name="new_password" required minlength="6" placeholder="Minimo 6 caratteri"
                                autofocus>
                        </div>

                        <div class="form-group">
                            <label>Conferma Password</label>
                            <input type="password" name="confirm_password" required placeholder="Ripeti la password">
                        </div>

                        <button type="submit" class="btn btn-primary" style="width:100%;">
                            🔑 Aggiorna Password
                        </button>
                    </form>

                    <a href="?secret=<?php echo urlencode($providedSecret); ?>"
                        style="display:block; text-align:center; margin-top:16px; color:var(--text-secondary);">
                        ← Seleziona altro admin
                    </a>
                <?php else: ?>
                    <div class="error">Admin non trovato.</div>
                    <a href="?secret=<?php echo urlencode($providedSecret); ?>" class="btn"
                        style="width:100%; display:block; text-align:center; margin-top:16px;">
                        ← Torna alla selezione
                    </a>
                <?php endif; ?>
            <?php endif; ?>
        </div>
    <?php endif; ?>

</body>

</html>