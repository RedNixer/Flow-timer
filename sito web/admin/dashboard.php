<?php
ini_set('display_errors', 0);
error_reporting(0);

require_once 'auth.php';
require_once '../api/config.php';

$totalUsers = 0;
$premiumUsers = 0;
$totalTeams = 0;
$totalCoaches = 0;
$users = [];
$error = '';

if ($pdo === null) {
    $error = "Errore connessione database.";
} else {
    try {
        $totalUsers = $pdo->query("SELECT COUNT(*) FROM users")->fetchColumn();
        $premiumUsers = $pdo->query("SELECT COUNT(*) FROM users WHERE is_premium = 1")->fetchColumn();

        // Try to get teams/coaches count
        try {
            $totalTeams = $pdo->query("SELECT COUNT(*) FROM teams")->fetchColumn();
            $totalCoaches = $pdo->query("SELECT COUNT(*) FROM coaches")->fetchColumn();
        } catch (Exception $e) {
        }

        $search = isset($_GET['search']) ? $_GET['search'] : '';
        $query = "SELECT * FROM users";
        $params = [];

        if ($search) {
            $query .= " WHERE username LIKE ? OR email LIKE ?";
            $params = ["%$search%", "%$search%"];
        }
        $query .= " ORDER BY created_at DESC LIMIT 50";

        $stmt = $pdo->prepare($query);
        $stmt->execute($params);
        $users = $stmt->fetchAll();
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
    <title>Dashboard - Point Fight Admin</title>
    <link rel="stylesheet" href="../css/admin.css">
</head>

<body>
    <div class="container">
        <div class="header">
            <h1>🎮 Dashboard Admin</h1>
            <nav class="nav">
                <a href="dashboard.php" class="active">Utenti</a>
                <a href="teams.php">Team</a>
                <a href="coaches.php">Coach</a>
                <a href="logout.php" class="logout">Logout</a>
            </nav>
        </div>

        <?php if ($error): ?>
            <div class="error"><?php echo htmlspecialchars($error); ?></div>
        <?php endif; ?>

        <div class="stats">
            <div class="stat-card">
                <h3>Utenti Totali</h3>
                <p><?php echo $totalUsers; ?></p>
            </div>
            <div class="stat-card">
                <h3>Utenti Premium</h3>
                <p><?php echo $premiumUsers; ?></p>
            </div>
            <div class="stat-card">
                <h3>Team</h3>
                <p><?php echo $totalTeams; ?></p>
            </div>
            <div class="stat-card">
                <h3>Coach</h3>
                <p><?php echo $totalCoaches; ?></p>
            </div>
        </div>

        <form class="search" method="GET">
            <input type="text" name="search" placeholder="Cerca utente..."
                value="<?php echo htmlspecialchars($_GET['search'] ?? ''); ?>">
            <button type="submit">Cerca</button>
        </form>

        <table>
            <thead>
                <tr>
                    <th>ID</th>
                    <th>Username</th>
                    <th>Email</th>
                    <th>Status</th>
                    <th>Registrato</th>
                    <th>Azioni</th>
                </tr>
            </thead>
            <tbody>
                <?php if (empty($users)): ?>
                    <tr>
                        <td colspan="6" class="text-center text-muted">Nessun utente trovato</td>
                    </tr>
                <?php else: ?>
                    <?php foreach ($users as $user): ?>
                        <tr>
                            <td>#<?php echo $user['id']; ?></td>
                            <td><strong><?php echo htmlspecialchars($user['username']); ?></strong></td>
                            <td><?php echo htmlspecialchars($user['email']); ?></td>
                            <td>
                                <?php if ($user['is_premium']): ?>
                                    <span class="badge badge-premium">⭐ Premium</span>
                                <?php else: ?>
                                    <span class="badge badge-free">Free</span>
                                <?php endif; ?>
                            </td>
                            <td><?php echo date('d/m/Y', strtotime($user['created_at'])); ?></td>
                            <td>
                                <a href="user_edit.php?id=<?php echo $user['id']; ?>" class="btn btn-secondary">Modifica</a>
                            </td>
                        </tr>
                    <?php endforeach; ?>
                <?php endif; ?>
            </tbody>
        </table>
    </div>
</body>

</html>