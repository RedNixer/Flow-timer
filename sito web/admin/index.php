<?php
session_start();

require_once '../api/config.php';
require_once '../includes/csrf.php';

if (isset($_SESSION['admin_logged_in']) && $_SESSION['admin_logged_in'] === true) {
    header('Location: dashboard.php');
    exit;
}

$error = '';

// Ensure admins table
if ($pdo) {
    try {
        $pdo->exec("CREATE TABLE IF NOT EXISTS admins (id INT AUTO_INCREMENT PRIMARY KEY, username VARCHAR(50) UNIQUE NOT NULL, password_hash VARCHAR(255) NOT NULL, email VARCHAR(100), created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP)");
        try {
            $pdo->exec("ALTER TABLE admins ADD COLUMN last_login TIMESTAMP NULL");
        } catch (Exception $e) {
        }
        $count = $pdo->query("SELECT COUNT(*) FROM admins")->fetchColumn();
        if ($count == 0) {
            $pdo->prepare("INSERT INTO admins (username, password_hash) VALUES (?, ?)")->execute(['admin', password_hash('pointfight2024', PASSWORD_BCRYPT)]);
        }
    } catch (Exception $e) {
    }
}

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (!CSRF::validate()) {
        $error = 'Token non valido.';
    } else {
        $username = trim($_POST['username'] ?? '');
        $password = $_POST['password'] ?? '';

        if ($username && $password && $pdo) {
            try {
                $stmt = $pdo->prepare("SELECT id, username, password_hash FROM admins WHERE username = ?");
                $stmt->execute([$username]);
                $admin = $stmt->fetch();

                if ($admin && password_verify($password, $admin['password_hash'])) {
                    try {
                        $pdo->prepare("UPDATE admins SET last_login = NOW() WHERE id = ?")->execute([$admin['id']]);
                    } catch (Exception $e) {
                    }
                    $_SESSION['admin_logged_in'] = true;
                    $_SESSION['admin_id'] = $admin['id'];
                    $_SESSION['admin_username'] = $admin['username'];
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
    <title>Admin Login - Point Fight</title>
    <?php echo CSRF::metaTag(); ?>
    <link rel="stylesheet" href="../css/admin.css">
</head>

<body class="login-container">
    <div class="login-box">
        <h1>🔐 Admin Login</h1>

        <?php if ($error): ?>
            <div class="error"><?php echo htmlspecialchars($error); ?></div>
        <?php endif; ?>

        <form method="POST">
            <?php echo CSRF::inputField(); ?>
            <div class="form-group">
                <label>Username</label>
                <input type="text" name="username" placeholder="admin" required autofocus>
            </div>
            <div class="form-group">
                <label>Password</label>
                <input type="password" name="password" placeholder="password" required>
            </div>
            <button type="submit" class="btn btn-primary" style="width:100%;">Accedi</button>
            <p style="margin-top:16px;text-align:center;">
                <a href="forgot-password.php" style="color:var(--primary);">Password dimenticata?</a>
            </p>
        </form>
    </div>
</body>

</html>