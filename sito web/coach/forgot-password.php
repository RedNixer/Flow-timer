<?php
/**
 * Coach Forgot Password Page
 */

session_start();
require_once '../api/config.php';

$success = '';
$error = '';
$step = 'request'; // request, verify

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (isset($_POST['request_reset'])) {
        $email = filter_var($_POST['email'] ?? '', FILTER_VALIDATE_EMAIL);

        if (!$email) {
            $error = "Inserisci un'email valida.";
        } else {
            // Call API
            $ch = curl_init('https://timerinfo.it/api/auth/forgot-password.php');
            curl_setopt_array($ch, [
                CURLOPT_POST => true,
                CURLOPT_POSTFIELDS => json_encode(['email' => $email, 'user_type' => 'coach']),
                CURLOPT_HTTPHEADER => ['Content-Type: application/json'],
                CURLOPT_RETURNTRANSFER => true,
                CURLOPT_TIMEOUT => 30
            ]);
            $response = curl_exec($ch);
            curl_close($ch);

            $step = 'verify';
            $_SESSION['reset_email'] = $email;
            $success = "Se l'email è registrata, riceverai un codice.";
        }
    } elseif (isset($_POST['verify_code'])) {
        $email = $_SESSION['reset_email'] ?? '';
        $code = $_POST['code'] ?? '';
        $newPassword = $_POST['new_password'] ?? '';
        $confirmPassword = $_POST['confirm_password'] ?? '';

        if (!$code || !$newPassword) {
            $error = "Compila tutti i campi.";
            $step = 'verify';
        } elseif ($newPassword !== $confirmPassword) {
            $error = "Le password non coincidono.";
            $step = 'verify';
        } elseif (strlen($newPassword) < 6) {
            $error = "La password deve avere almeno 6 caratteri.";
            $step = 'verify';
        } else {
            $ch = curl_init('https://timerinfo.it/api/auth/reset-password.php');
            curl_setopt_array($ch, [
                CURLOPT_POST => true,
                CURLOPT_POSTFIELDS => json_encode([
                    'email' => $email,
                    'code' => $code,
                    'new_password' => $newPassword,
                    'user_type' => 'coach'
                ]),
                CURLOPT_HTTPHEADER => ['Content-Type: application/json'],
                CURLOPT_RETURNTRANSFER => true,
                CURLOPT_TIMEOUT => 30
            ]);
            $response = curl_exec($ch);
            $result = json_decode($response, true);
            curl_close($ch);

            if ($result['success'] ?? false) {
                unset($_SESSION['reset_email']);
                $success = "Password aggiornata! Ora puoi accedere.";
                $step = 'done';
            } else {
                $error = $result['error'] ?? "Codice non valido o scaduto.";
                $step = 'verify';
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
    <title>Reset Password - Coach</title>
    <link rel="stylesheet" href="../css/coach.css">
</head>

<body class="login-container">
    <div class="login-box">
        <h1>🔑 Reset Password</h1>
        <p class="subtitle">Coach Panel</p>

        <?php if ($success): ?>
            <div class="success"><?php echo htmlspecialchars($success); ?></div>
        <?php endif; ?>
        <?php if ($error): ?>
            <div class="error"><?php echo htmlspecialchars($error); ?></div>
        <?php endif; ?>

        <?php if ($step === 'request'): ?>
            <form method="POST">
                <div class="form-group">
                    <label>Email</label>
                    <input type="email" name="email" placeholder="La tua email" required autofocus>
                </div>
                <button type="submit" name="request_reset" class="btn btn-primary" style="width:100%;">Invia Codice</button>
            </form>
        <?php elseif ($step === 'verify'): ?>
            <form method="POST">
                <div class="form-group">
                    <label>Codice (6 cifre)</label>
                    <input type="text" name="code" placeholder="123456" maxlength="6" pattern="\d{6}" required autofocus
                        style="font-size:24px;text-align:center;letter-spacing:8px;">
                </div>
                <div class="form-group">
                    <label>Nuova Password</label>
                    <input type="password" name="new_password" placeholder="Min 6 caratteri" required minlength="6">
                </div>
                <div class="form-group">
                    <label>Conferma Password</label>
                    <input type="password" name="confirm_password" placeholder="Ripeti password" required>
                </div>
                <button type="submit" name="verify_code" class="btn btn-primary" style="width:100%;">Cambia
                    Password</button>
            </form>
        <?php else: ?>
            <a href="index.php" class="btn btn-primary" style="width:100%;display:block;text-align:center;">Vai al Login</a>
        <?php endif; ?>

        <p style="margin-top:20px;text-align:center;">
            <a href="index.php" style="color:var(--text-secondary);">← Torna al login</a>
        </p>
    </div>
</body>

</html>