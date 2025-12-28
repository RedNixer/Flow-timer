<?php
session_start();

if (isset($_SESSION['coach_id'])) {
    header('Location: dashboard.php');
    exit;
}

require_once '../api/config.php';
require_once '../includes/csrf.php';

$error = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (!CSRF::validate()) {
        $error = 'Token non valido.';
    } else {
        $email = trim($_POST['email'] ?? '');
        $password = $_POST['password'] ?? '';

        if ($email && $password && $pdo) {
            try {
                $stmt = $pdo->prepare("SELECT c.*, t.name as team_name FROM coaches c JOIN teams t ON c.team_id = t.id WHERE c.email = ?");
                $stmt->execute([$email]);
                $coach = $stmt->fetch();

                if ($coach && password_verify($password, $coach['password_hash'])) {
                    $_SESSION['coach_id'] = $coach['id'];
                    $_SESSION['team_id'] = $coach['team_id'];
                    $_SESSION['team_name'] = $coach['team_name'];
                    $_SESSION['coach_name'] = $coach['name'];
                    session_regenerate_id(true);
                    header('Location: dashboard.php');
                    exit;
                } else {
                    $error = 'Credenziali non valide.';
                }
            } catch (Exception $e) {
                $error = 'Errore di sistema.';
            }
        } else {
            $error = 'Compila tutti i campi.';
        }
    }
}
?>
<!DOCTYPE html>
<html lang="it">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Coach Login - Point Fight</title>
    <?php echo CSRF::metaTag(); ?>
    <link rel="stylesheet" href="../css/coach.css">
</head>

<body class="login-container">
    <div class="login-box">
        <h1>👨‍🏫 Coach Login</h1>
        <p class="subtitle">Accedi per gestire il tuo team</p>

        <?php if ($error): ?>
            <div class="error"><?php echo htmlspecialchars($error); ?></div>
        <?php endif; ?>

        <form method="POST">
            <?php echo CSRF::inputField(); ?>
            <div class="form-group">
                <label>Email</label>
                <input type="email" name="email" placeholder="coach@team.com" required autofocus>
            </div>
            <div class="form-group">
                <label>Password</label>
                <input type="password" name="password" placeholder="La tua password" required>
            </div>
            <button type="submit" class="btn btn-primary" style="width:100%;">Accedi</button>
            <p style="margin-top:16px;text-align:center;">
                <a href="forgot-password.php" style="color:var(--primary);">Password dimenticata?</a>
            </p>
        </form>
    </div>
</body>

</html>