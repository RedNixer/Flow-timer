<?php
ini_set('display_errors', 0);
error_reporting(0);

require_once __DIR__ . '/../api/config.php';

$token = $_GET['token'] ?? '';
$message = '';
$error = '';
$success = false;

if ($token && $pdo) {
    try {
        // Verify token
        $stmt = $pdo->prepare("SELECT * FROM coaches WHERE email_verification_token = ? AND email_verification_expires > NOW()");
        $stmt->execute([$token]);
        $coach = $stmt->fetch();

        if ($coach && $coach['pending_email']) {
            // Update email
            $stmt = $pdo->prepare("UPDATE coaches SET email = ?, pending_email = NULL, email_verification_token = NULL, email_verification_expires = NULL WHERE id = ?");
            $stmt->execute([$coach['pending_email'], $coach['id']]);

            $message = "Email aggiornata con successo! La tua nuova email è ora: " . htmlspecialchars($coach['pending_email']);
            $success = true;

            // Send confirmation to new email
            $confirmBody = "
                <html>
                <body style='font-family: Arial, sans-serif; background: #f4f4f4; padding: 20px;'>
                    <div style='max-width: 600px; margin: 0 auto; background: white; border-radius: 10px; padding: 30px;'>
                        <h1 style='color: #4CAF50; text-align: center;'>✅ Email Confermata!</h1>
                        <p>Ciao <strong>" . htmlspecialchars($coach['name'] ?? 'Coach') . "</strong>,</p>
                        <p>La tua email è stata aggiornata con successo.</p>
                        <p><strong>Nuova email:</strong> " . htmlspecialchars($coach['pending_email']) . "</p>
                        <p>Usa questa email per accedere al pannello Coach.</p>
                        <p style='font-size: 12px; color: #999; text-align: center; margin-top: 30px;'>© 2025 Point Fight</p>
                    </div>
                </body>
                </html>
            ";

            $headers = "MIME-Version: 1.0\r\n";
            $headers .= "Content-Type: text/html; charset=UTF-8\r\n";
            $headers .= "From: Point Fight <noreply@timerinfo.it>\r\n";

            mail($coach['pending_email'], "Email Confermata - Point Fight", $confirmBody, $headers);

        } else {
            $error = "Link non valido o scaduto.";
        }
    } catch (Exception $e) {
        $error = "Errore durante la verifica: " . $e->getMessage();
    }
} else {
    $error = "Token mancante o database non disponibile.";
}
?>
<!DOCTYPE html>
<html lang="it">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Verifica Email Coach - Point Fight</title>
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
            max-width: 500px;
            width: 100%;
            background: rgba(20, 20, 20, 0.6);
            backdrop-filter: blur(20px);
            -webkit-backdrop-filter: blur(20px);
            border: 1px solid rgba(255, 255, 255, 0.1);
            border-radius: 24px;
            padding: 40px;
            box-shadow: 0 20px 80px rgba(0, 0, 0, 0.5);
            text-align: center;
        }

        h1 {
            font-size: 32px;
            background: linear-gradient(to right, #ff6b35, #ff4444);
            -webkit-background-clip: text;
            background-clip: text;
            -webkit-text-fill-color: transparent;
            margin-bottom: 16px;
        }

        .icon {
            font-size: 64px;
            margin-bottom: 20px;
        }

        .message {
            font-size: 16px;
            color: #ccc;
            margin-bottom: 24px;
            line-height: 1.6;
        }

        .success-box {
            background: rgba(76, 175, 80, 0.15);
            border: 1px solid rgba(76, 175, 80, 0.3);
            padding: 20px;
            border-radius: 12px;
            margin-bottom: 24px;
        }

        .error-box {
            background: rgba(239, 68, 68, 0.15);
            border: 1px solid rgba(239, 68, 68, 0.3);
            padding: 20px;
            border-radius: 12px;
            margin-bottom: 24px;
        }

        .btn {
            display: inline-block;
            padding: 14px 32px;
            background: linear-gradient(135deg, #ff6b35, #ff4444);
            color: #fff;
            text-decoration: none;
            border-radius: 12px;
            font-weight: 700;
            transition: all 0.2s;
        }

        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(255, 107, 53, 0.4);
        }

        .secondary-link {
            display: block;
            margin-top: 16px;
            color: #888;
            text-decoration: none;
            font-size: 14px;
        }

        .secondary-link:hover {
            color: #ff6b35;
        }
    </style>
</head>

<body>
    <div class="container">
        <?php if ($success): ?>
            <div class="icon">✅</div>
            <h1>Email Verificata!</h1>
            <div class="success-box">
                <p class="message">
                    <?php echo htmlspecialchars($message); ?>
                </p>
            </div>
            <a href="../coach/index.php" class="btn">Vai al Login Coach</a>
        <?php else: ?>
            <div class="icon">❌</div>
            <h1>Verifica Fallita</h1>
            <div class="error-box">
                <p class="message">
                    <?php echo htmlspecialchars($error); ?>
                </p>
            </div>
            <p style="color: #888; font-size: 14px; margin-bottom: 20px;">
                Il link potrebbe essere scaduto (valido 24 ore) o già utilizzato.
            </p>
            <a href="../coach/index.php" class="btn">Torna al Login</a>
            <a href="../index.php" class="secondary-link">← Home</a>
        <?php endif; ?>
    </div>
</body>

</html>