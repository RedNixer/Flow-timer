<?php
ini_set('display_errors', 0);
error_reporting(0);

require_once 'auth.php';
require_once '../api/config.php';

$id = isset($_GET['id']) ? (int) $_GET['id'] : 0;
$message = '';
$error = '';
$user = null;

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
        if (isset($_POST['delete'])) {
            $stmt = $pdo->prepare("DELETE FROM users WHERE id = ?");
            $stmt->execute([$id]);
            header("Location: dashboard.php");
            exit();
        }

        $plan = $_POST['subscription_plan'] ?? 'none';
        $is_premium = ($plan !== 'none') ? 1 : 0;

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

        $stmt = $pdo->prepare("UPDATE users SET subscription_plan = ?, is_premium = ?, premium_until = ? WHERE id = ?");
        if ($stmt->execute([$plan, $is_premium, $premium_until, $id])) {
            $message = "Utente aggiornato!";
            $stmt = $pdo->prepare("SELECT * FROM users WHERE id = ?");
            $stmt->execute([$id]);
            $user = $stmt->fetch();
        } else {
            $error = "Errore aggiornamento.";
        }
    } catch (Exception $e) {
        $error = "Errore database.";
    }
}
?>
<!DOCTYPE html>
<html lang="it">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Modifica Utente - Point Fight Admin</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: Arial, sans-serif;
            background: #1a1a1a;
            color: #fff;
            min-height: 100vh;
            padding: 20px;
        }

        .back {
            display: inline-block;
            color: #888;
            text-decoration: none;
            margin-bottom: 20px;
        }

        .container {
            max-width: 500px;
            margin: 0 auto;
            background: #2a2a2a;
            padding: 30px;
            border-radius: 12px;
        }

        h1 {
            margin-bottom: 24px;
            font-size: 20px;
        }

        .form-group {
            margin-bottom: 20px;
        }

        label {
            display: block;
            margin-bottom: 8px;
            color: #888;
            font-size: 12px;
            text-transform: uppercase;
        }

        input,
        select {
            width: 100%;
            padding: 12px;
            border: 1px solid #444;
            border-radius: 6px;
            background: #333;
            color: #fff;
        }

        input:disabled {
            background: #222;
            color: #666;
        }

        .btn {
            padding: 12px 24px;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            font-weight: bold;
        }

        .btn-save {
            background: #2196F3;
            color: #fff;
        }

        .btn-delete {
            background: #F44336;
            color: #fff;
        }

        .success {
            background: #4CAF50;
            color: #fff;
            padding: 12px;
            border-radius: 6px;
            margin-bottom: 16px;
        }

        .error {
            background: #ff4444;
            color: #fff;
            padding: 12px;
            border-radius: 6px;
            margin-bottom: 16px;
        }

        .actions {
            margin-top: 24px;
            display: flex;
            justify-content: space-between;
        }
    </style>
</head>

<body>
    <a href="dashboard.php" class="back">← Torna alla Dashboard</a>

    <div class="container">
        <?php if ($user): ?>
            <h1>Modifica Utente #<?php echo $user['id']; ?></h1>
        <?php else: ?>
            <h1>Errore</h1>
        <?php endif; ?>

        <?php if ($message): ?>
            <div class="success"><?php echo htmlspecialchars($message); ?></div>
        <?php endif; ?>
        <?php if ($error): ?>
            <div class="error"><?php echo htmlspecialchars($error); ?></div>
        <?php endif; ?>

        <?php if ($user): ?>
            <form method="POST">
                <div class="form-group">
                    <label>Username</label>
                    <input type="text" value="<?php echo htmlspecialchars($user['username'] ?? ''); ?>" disabled>
                </div>

                <div class="form-group">
                    <label>Email</label>
                    <input type="text" value="<?php echo htmlspecialchars($user['email']); ?>" disabled>
                </div>

                <div class="form-group">
                    <label>Piano Abbonamento</label>
                    <select name="subscription_plan">
                        <option value="none" <?php echo $user['subscription_plan'] == 'none' ? 'selected' : ''; ?>>Nessuno
                            (Free)</option>
                        <option value="monthly" <?php echo $user['subscription_plan'] == 'monthly' ? 'selected' : ''; ?>>
                            Mensile</option>
                        <option value="quarterly" <?php echo $user['subscription_plan'] == 'quarterly' ? 'selected' : ''; ?>>
                            Trimestrale</option>
                        <option value="yearly" <?php echo $user['subscription_plan'] == 'yearly' ? 'selected' : ''; ?>>Annuale
                        </option>
                    </select>
                </div>

                <div class="form-group">
                    <label>Scadenza Premium</label>
                    <input type="text" value="<?php echo $user['premium_until'] ? $user['premium_until'] : 'Mai'; ?>"
                        disabled>
                </div>

                <div class="actions">
                    <button type="submit" class="btn btn-save">SALVA</button>
                    <button type="submit" name="delete" class="btn btn-delete"
                        onclick="return confirm('Eliminare questo utente?');">ELIMINA</button>
                </div>
            </form>
        <?php endif; ?>
    </div>
</body>

</html>