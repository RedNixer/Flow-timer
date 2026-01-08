<?php
ini_set('display_errors', 0);
error_reporting(0);

require_once __DIR__ . '/../api/config.php';

$token = $_GET['token'] ?? '';
$message = '';
$error = '';
$validToken = false;
$user = null;

// Verifica token
if ($token && $pdo) {
    try {
        $stmt = $pdo->prepare("SELECT * FROM users WHERE reset_token = ? AND reset_token_expires > NOW()");
        $stmt->execute([$token]);
        $user = $stmt->fetch();

        if ($user) {
            $validToken = true;
        } else {
            $error = "Link non valido o scaduto.";
        }
    } catch (Exception $e) {
        $error = "Errore connessione database.";
    }
}

// Processa reset password
if ($_SERVER['REQUEST_METHOD'] === 'POST' && $validToken && $user) {
    $newPassword = $_POST['new_password'] ?? '';
    $confirmPassword = $_POST['confirm_password'] ?? '';

    if (strlen($newPassword) < 6) {
        $error = "La password deve avere almeno 6 caratteri.";
    } elseif ($newPassword !== $confirmPassword) {
        $error = "Le password non coincidono.";
    } else {
        try {
            $hash = password_hash($newPassword, PASSWORD_BCRYPT);
            $stmt = $pdo->prepare("UPDATE users SET password_hash = ?, reset_token = NULL, reset_token_expires = NULL WHERE id = ?");
            $stmt->execute([$hash, $user['id']]);

            $message = "Password aggiornata con successo! Ora puoi accedere all'app con la nuova password.";
            $validToken = false; // Previene ulteriori tentativi
        } catch (Exception $e) {
            $error = "Errore durante l'aggiornamento della password.";
        }
    }
}
?>
<!DOCTYPE html>
<html lang="it">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Reset Password - Point Fight</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;600;800&display=swap" rel="stylesheet">
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Outfit', sans-serif;
            background: #000;
            color: #fff;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
            background-image:
                radial-gradient(circle at 10% 20%, rgba(255, 107, 53, 0.15) 0%, transparent 40%),
                radial-gradient(circle at 90% 80%, rgba(0, 217, 255, 0.1) 0%, transparent 40%);
        }

        .container {
            max-width: 450px;
            width: 100%;
            background: rgba(20, 20, 20, 0.6);
            backdrop-filter: blur(20px);
            -webkit-backdrop-filter: blur(20px);
            border: 1px solid rgba(255, 255, 255, 0.1);
            border-radius: 24px;
            padding: 40px;
            box-shadow: 0 20px 80px rgba(0, 0, 0, 0.5);
        }

        .logo {
            text-align: center;
            margin-bottom: 32px;
        }

        .logo h1 {
            font-size: 32px;
            background: linear-gradient(to right, #ff6b35, #ff4444);
            -webkit-background-clip: text;
            background-clip: text;
            -webkit-text-fill-color: transparent;
            margin-bottom: 8px;
        }

        .logo p {
            color: #888;
            font-size: 14px;
        }

        .form-group {
            margin-bottom: 20px;
        }

        .form-group label {
            display: block;
            margin-bottom: 8px;
            color: #888;
            font-size: 12px;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .form-group input {
            width: 100%;
            padding: 16px;
            border: 1px solid rgba(255, 255, 255, 0.1);
            border-radius: 14px;
            background: rgba(0, 0, 0, 0.4);
            color: #fff;
            font-size: 16px;
            font-family: 'Outfit', sans-serif;
        }

        .form-group input:focus {
            outline: none;
            border-color: #ff6b35;
            box-shadow: 0 0 0 4px rgba(255, 107, 53, 0.15);
            background: rgba(0, 0, 0, 0.6);
        }

        .btn {
            width: 100%;
            padding: 16px;
            border: none;
            border-radius: 14px;
            background: linear-gradient(135deg, #ff6b35, #ff4444);
            color: #fff;
            font-size: 16px;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.2s;
            font-family: 'Outfit', sans-serif;
        }

        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 30px rgba(255, 107, 53, 0.4);
        }

        .btn:disabled {
            opacity: 0.5;
            cursor: not-allowed;
        }

        .success {
            background: rgba(76, 175, 80, 0.15);
            border: 1px solid rgba(76, 175, 80, 0.3);
            color: #4CAF50;
            padding: 14px;
            border-radius: 12px;
            margin-bottom: 20px;
            text-align: center;
        }

        .error {
            background: rgba(239, 68, 68, 0.15);
            border: 1px solid rgba(239, 68, 68, 0.3);
            color: #ef4444;
            padding: 14px;
            border-radius: 12px;
            margin-bottom: 20px;
            text-align: center;
        }

        .info {
            background: rgba(0, 217, 255, 0.1);
            border: 1px solid rgba(0, 217, 255, 0.3);
            color: #00D9FF;
            padding: 14px;
            border-radius: 12px;
            margin-bottom: 20px;
            text-align: center;
            font-size: 13px;
        }

        .back-link {
            text-align: center;
            margin-top: 20px;
        }

        .back-link a {
            color: #888;
            text-decoration: none;
            font-size: 14px;
        }

        .back-link a:hover {
            color: #ff6b35;
        }
    </style>
</head>

<body>
    <div class="container">
        <div class="logo">
            <h1>🔐 Reset Password</h1>
            <p>Point Fight Timer</p>
        </div>

        <?php if ($message): ?>
            <div class="success">
                ✅
                <?php echo htmlspecialchars($message); ?>
            </div>
            <div class="back-link">
                <a href="../index.php">← Torna alla Home</a>
            </div>
        <?php elseif ($error && !$validToken): ?>
            <div class="error">
                ❌
                <?php echo htmlspecialchars($error); ?>
            </div>
            <div class="info">
                Il link potrebbe essere scaduto. I link di reset sono validi per 24 ore.
            </div>
            <div class="back-link">
                <a href="../index.php">← Torna alla Home</a>
            </div>
        <?php elseif ($validToken): ?>
            <?php if ($error): ?>
                <div class="error">❌
                    <?php echo htmlspecialchars($error); ?>
                </div>
            <?php endif; ?>

            <div class="info">
                Inserisci la tua nuova password per l'account <strong>
                    <?php echo htmlspecialchars($user['email']); ?>
                </strong>
            </div>

            <form method="POST">
                <div class="form-group">
                    <label>Nuova Password</label>
                    <input type="password" name="new_password" required minlength="6" placeholder="Minimo 6 caratteri"
                        autofocus>
                </div>

                <div class="form-group">
                    <label>Conferma Password</label>
                    <input type="password" name="confirm_password" required placeholder="Ripeti la password">
                </div>

                <button type="submit" class="btn">🔑 Aggiorna Password</button>
            </form>
        <?php else: ?>
            <div class="error">
                ❌ Link non valido o non fornito.
            </div>
            <div class="back-link">
                <a href="../index.php">← Torna alla Home</a>
            </div>
        <?php endif; ?>
    </div>
</body>

</html>