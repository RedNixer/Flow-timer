<?php
ini_set('display_errors', 0);
error_reporting(0);

require_once 'auth.php';
require_once '../api/config.php';

$students = [];
$teamWorkouts = [];
$error = '';
$success = '';

// Handle success messages from redirects (PRG pattern)
if (isset($_GET['msg'])) {
    switch ($_GET['msg']) {
        case 'added':
            $success = 'Studente aggiunto con successo!';
            break;
        case 'assigned':
            $success = 'Workout assegnato con successo!';
            break;
        case 'removed':
            $success = 'Studente rimosso.';
            break;
        case 'workout_removed':
            $success = 'Workout rimosso.';
            break;
    }
}

// Add student
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['add_student'])) {
    $email = trim($_POST['email'] ?? '');
    if (empty($email) || !filter_var($email, FILTER_VALIDATE_EMAIL)) {
        $error = "Inserisci un'email valida.";
    } else {
        try {
            $stmt = $pdo->prepare("SELECT team_id FROM team_invites WHERE student_email = ?");
            $stmt->execute([$email]);
            if ($stmt->fetch()) {
                $error = "Questa email è già associata a un team.";
            } else {
                $stmt = $pdo->prepare("INSERT INTO team_invites (team_id, student_email, invited_by) VALUES (?, ?, ?)");
                $stmt->execute([$_SESSION['team_id'], $email, $_SESSION['coach_id']]);
                header('Location: students.php?msg=added');
                exit;
            }
        } catch (Exception $e) {
            $error = "Errore: " . $e->getMessage();
        }
    }
}

// Remove student
if (isset($_GET['remove'])) {
    try {
        $removeId = intval($_GET['remove']);
        $teamId = $_SESSION['team_id'];

        $stmt = $pdo->prepare("DELETE FROM team_invites WHERE id = ? AND team_id = ?");
        $stmt->execute([$removeId, $teamId]);

        if ($stmt->rowCount() > 0) {
            header('Location: students.php?msg=removed');
            exit;
        } else {
            $error = "Studente non trovato (ID: $removeId, Team: $teamId).";
        }
    } catch (Exception $e) {
        $error = "Errore: " . $e->getMessage();
    }
}

// Assign workout to student
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['assign_workout'])) {
    $userId = intval($_POST['user_id'] ?? 0);
    $workoutId = intval($_POST['workout_id'] ?? 0);

    if ($userId > 0 && $workoutId > 0) {
        try {
            // Copy workout with assigned_to set to this user
            // Works for team workouts (NULL) and templates (-1)
            $stmt = $pdo->prepare("
                INSERT INTO team_workouts 
                (team_id, title, description, workout_type, round_duration, rest_duration, 
                 total_rounds, instructions, created_by, assigned_to)
                SELECT team_id, title, description, workout_type, round_duration, rest_duration,
                       total_rounds, instructions, ?, ?
                FROM team_workouts 
                WHERE id = ? AND team_id = ? AND (assigned_to IS NULL OR assigned_to = -1)
            ");
            $stmt->execute([$_SESSION['coach_id'], $userId, $workoutId, $_SESSION['team_id']]);

            if ($stmt->rowCount() > 0) {
                header('Location: students.php?msg=assigned');
                exit;
            } else {
                $error = "Workout non trovato o già personale.";
            }
        } catch (Exception $e) {
            $error = "Errore assegnazione: " . $e->getMessage();
        }
    }
}

// Remove workout from student
if (isset($_GET['remove_workout'])) {
    try {
        $workoutId = intval($_GET['remove_workout']);
        // Only delete personal workouts (assigned_to > 0)
        $stmt = $pdo->prepare("DELETE FROM team_workouts WHERE id = ? AND team_id = ? AND assigned_to > 0");
        $stmt->execute([$workoutId, $_SESSION['team_id']]);
        if ($stmt->rowCount() > 0) {
            header('Location: students.php?msg=workout_removed');
            exit;
        }
    } catch (Exception $e) {
        $error = "Errore rimozione: " . $e->getMessage();
    }
}

// Pagination and search parameters
$page = max(1, intval($_GET['page'] ?? 1));
$perPage = 15;
$offset = ($page - 1) * $perPage;
$search = trim($_GET['search'] ?? '');
$statusFilter = $_GET['status'] ?? 'all'; // all, active, pending

// Load students with pagination and filters
$totalStudents = 0;
$totalActive = 0;
$totalPending = 0;

if ($pdo) {
    try {
        // Build WHERE clause
        $whereConditions = ["ti.team_id = ?"];
        $params = [$_SESSION['team_id']];

        // Search filter
        if (!empty($search)) {
            $whereConditions[] = "(ti.student_email LIKE ? OR u.first_name LIKE ? OR u.last_name LIKE ? OR u.username LIKE ?)";
            $searchTerm = "%$search%";
            $params = array_merge($params, [$searchTerm, $searchTerm, $searchTerm, $searchTerm]);
        }

        // Status filter
        if ($statusFilter === 'active') {
            $whereConditions[] = "u.id IS NOT NULL";
        } elseif ($statusFilter === 'pending') {
            $whereConditions[] = "u.id IS NULL";
        }

        $whereClause = implode(" AND ", $whereConditions);

        // Count total for pagination
        $countSql = "SELECT COUNT(*) FROM team_invites ti LEFT JOIN users u ON u.email = ti.student_email WHERE $whereClause";
        $stmt = $pdo->prepare($countSql);
        $stmt->execute($params);
        $totalStudents = $stmt->fetchColumn();
        $totalPages = max(1, ceil($totalStudents / $perPage));

        // Adjust page if out of bounds
        if ($page > $totalPages)
            $page = $totalPages;
        $offset = ($page - 1) * $perPage;

        // Count by status (for UI)
        $stmt = $pdo->prepare("SELECT COUNT(*) FROM team_invites ti LEFT JOIN users u ON u.email = ti.student_email WHERE ti.team_id = ? AND u.id IS NOT NULL");
        $stmt->execute([$_SESSION['team_id']]);
        $totalActive = $stmt->fetchColumn();

        $stmt = $pdo->prepare("SELECT COUNT(*) FROM team_invites ti LEFT JOIN users u ON u.email = ti.student_email WHERE ti.team_id = ? AND u.id IS NULL");
        $stmt->execute([$_SESSION['team_id']]);
        $totalPending = $stmt->fetchColumn();

        // Paginated query
        $sql = "SELECT ti.id, ti.student_email, u.id as user_id, u.username, u.first_name, u.last_name 
                FROM team_invites ti 
                LEFT JOIN users u ON u.email = ti.student_email 
                WHERE $whereClause
                ORDER BY COALESCE(u.first_name, ti.student_email) ASC
                LIMIT $perPage OFFSET $offset";
        $stmt = $pdo->prepare($sql);
        $stmt->execute($params);
        $students = $stmt->fetchAll();

        // Load team workouts for assignment dropdown (team-wide + templates)
        $stmt = $pdo->prepare("SELECT id, title, assigned_to FROM team_workouts WHERE team_id = ? AND (assigned_to IS NULL OR assigned_to = -1) ORDER BY title");
        $stmt->execute([$_SESSION['team_id']]);
        $teamWorkouts = $stmt->fetchAll();

        // Load personal workouts per student
        $studentWorkouts = [];
        $stmt = $pdo->prepare("SELECT id, title, assigned_to FROM team_workouts WHERE team_id = ? AND assigned_to > 0");
        $stmt->execute([$_SESSION['team_id']]);
        $personalWorkouts = $stmt->fetchAll();
        foreach ($personalWorkouts as $pw) {
            $studentWorkouts[$pw['assigned_to']][] = $pw;
        }
    } catch (Exception $e) {
        $error = "Errore caricamento: " . $e->getMessage();
    }
}
?>
<!DOCTYPE html>
<html lang="it">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Studenti - <?php echo htmlspecialchars($_SESSION['team_name'] ?? 'Team'); ?></title>
    <link rel="stylesheet" href="../css/coach.css">
    <link rel="stylesheet" href="css/students.css">
</head>

<body>
    <div class="container">
        <div class="header">
            <h1>👥 Studenti - <?php echo htmlspecialchars($_SESSION['team_name'] ?? 'Team'); ?></h1>
            <a href="logout.php">🚪 Esci</a>
        </div>

        <nav class="nav">
            <a href="dashboard.php">Dashboard</a>
            <a href="students.php" class="active">Studenti</a>
            <a href="workouts.php">Workout</a>
            <a href="stats.php">Statistiche</a>
        </nav>

        <?php if ($success): ?>
            <div class="success"><?php echo htmlspecialchars($success); ?></div>
        <?php endif; ?>
        <?php if ($error): ?>
            <div class="error"><?php echo htmlspecialchars($error); ?></div>
        <?php endif; ?>

        <div class="card">
            <h2>➕ Aggiungi Studente</h2>
            <form method="POST" class="add-form">
                <input type="email" name="email" placeholder="Email dello studente..." required>
                <button type="submit" name="add_student">Aggiungi</button>
            </form>
        </div>

        <div class="card">
            <h2>📋 Lista Studenti</h2>

            <!-- Search and Filter Toolbar -->
            <div class="toolbar">
                <div class="search-box">
                    <form method="GET" style="margin: 0;">
                        <input type="text" name="search" placeholder="Cerca per email o nome..."
                            value="<?php echo htmlspecialchars($search); ?>">
                        <?php if ($statusFilter !== 'all'): ?>
                            <input type="hidden" name="status" value="<?php echo htmlspecialchars($statusFilter); ?>">
                        <?php endif; ?>
                    </form>
                </div>
                <div class="filter-tabs">
                    <?php
                    $baseUrl = 'students.php' . (!empty($search) ? '?search=' . urlencode($search) . '&' : '?');
                    ?>
                    <a href="<?php echo $baseUrl; ?>status=all"
                        class="filter-tab <?php echo $statusFilter === 'all' ? 'active' : ''; ?>">
                        Tutti <span class="count"><?php echo $totalActive + $totalPending; ?></span>
                    </a>
                    <a href="<?php echo $baseUrl; ?>status=active"
                        class="filter-tab <?php echo $statusFilter === 'active' ? 'active' : ''; ?>">
                        ✅ Attivi <span class="count"><?php echo $totalActive; ?></span>
                    </a>
                    <a href="<?php echo $baseUrl; ?>status=pending"
                        class="filter-tab <?php echo $statusFilter === 'pending' ? 'active' : ''; ?>">
                        ⏳ In attesa <span class="count"><?php echo $totalPending; ?></span>
                    </a>
                </div>
            </div>

            <?php if (empty($students)): ?>
                <div class="empty">
                    <?php echo !empty($search) || $statusFilter !== 'all' ? 'Nessun risultato trovato' : 'Nessuno studente nel team'; ?>
                </div>
            <?php else: ?>
                <ul class="student-list">
                    <?php foreach ($students as $s): ?>
                        <?php
                        $fullName = trim(($s['first_name'] ?? '') . ' ' . ($s['last_name'] ?? ''));
                        $displayName = $fullName ?: ($s['username'] ? '@' . $s['username'] : '');
                        ?>
                        <li class="student-item" style="flex-direction: column; align-items: stretch;">
                            <div style="display: flex; justify-content: space-between; align-items: center; width: 100%;">
                                <div class="student-info">
                                    <h3><?php echo $displayName ?: htmlspecialchars($s['student_email']); ?></h3>
                                    <p>
                                        <?php echo htmlspecialchars($s['student_email']); ?>
                                        <?php if ($s['user_id'] && $s['username']): ?>
                                            • @<?php echo htmlspecialchars($s['username']); ?>
                                        <?php elseif (!$s['user_id']): ?>
                                            • <em>Non ancora registrato</em>
                                        <?php endif; ?>
                                    </p>
                                </div>
                                <div style="display: flex; align-items: center; gap: 12px;">
                                    <span class="badge <?php echo $s['user_id'] ? 'badge-active' : 'badge-pending'; ?>">
                                        <?php echo $s['user_id'] ? '✅ Attivo' : '⏳ In attesa'; ?>
                                    </span>
                                    <button type="button" class="btn-toggle"
                                        onclick="toggleSection(this, <?php echo $s['id']; ?>)">
                                        ✏️ Gestisci
                                    </button>
                                </div>
                            </div>

                            <div id="manage-<?php echo $s['id']; ?>" class="manage-section">
                                <div class="manage-grid">
                                    <div class="manage-box">
                                        <h4>➕ Assegna Workout</h4>
                                        <?php if ($s['user_id'] && !empty($teamWorkouts)): ?>
                                            <form method="POST">
                                                <input type="hidden" name="user_id" value="<?php echo $s['user_id']; ?>">
                                                <input type="hidden" name="assign_workout" value="1">
                                                <div class="form-group" style="margin-bottom: 12px;">
                                                    <select name="workout_id" required style="width: 100%;">
                                                        <option value="">Seleziona workout...</option>
                                                        <?php foreach ($teamWorkouts as $w): ?>
                                                            <option value="<?php echo $w['id']; ?>">
                                                                <?php echo $w['assigned_to'] == -1 ? '🔒 ' : ''; ?>
                                                                <?php echo htmlspecialchars($w['title']); ?>
                                                            </option>
                                                        <?php endforeach; ?>
                                                    </select>
                                                </div>
                                                <button type="submit" class="btn btn-primary" style="width: 100%;">Assegna</button>
                                            </form>
                                        <?php elseif (!$s['user_id']): ?>
                                            <p style="color: var(--warning); font-size: 13px;">
                                                ⚠️ L'utente deve registrarsi per ricevere workout.
                                            </p>
                                        <?php else: ?>
                                            <p style="color: var(--text-secondary); font-size: 13px;">Nessun workout disponibile.
                                            </p>
                                        <?php endif; ?>

                                        <div
                                            style="margin-top: 24px; padding-top: 16px; border-top: 1px solid rgba(255,255,255,0.1);">
                                            <a href="?remove=<?php echo $s['id']; ?>"
                                                onclick="return confirm('Rimuovere questo studente dal team?')"
                                                class="btn-remove" style="color: var(--danger); font-size: 13px;">
                                                🗑️ Rimuovi dal team
                                            </a>
                                        </div>
                                    </div>

                                    <div class="manage-box">
                                        <h4 style="color: #e5e7eb;">📋 Workout Assegnati
                                            (<?php echo !empty($studentWorkouts[$s['user_id']]) ? count($studentWorkouts[$s['user_id']]) : 0; ?>)
                                        </h4>
                                        <?php if ($s['user_id'] && !empty($studentWorkouts[$s['user_id']])): ?>
                                            <?php foreach ($studentWorkouts[$s['user_id']] as $sw): ?>
                                                <div class="workout-pill">
                                                    <span><?php echo htmlspecialchars($sw['title']); ?></span>
                                                    <a href="?remove_workout=<?php echo $sw['id']; ?>"
                                                        onclick="return confirm('Rimuovere questo workout?')" title="Rimuovi">✕</a>
                                                </div>
                                            <?php endforeach; ?>
                                        <?php else: ?>
                                            <p
                                                style="color: var(--text-secondary); font-size: 13px; text-align: center; padding: 30px 0;">
                                                Nessun workout assegnato
                                            </p>
                                        <?php endif; ?>
                                    </div>
                                </div>
                            </div>
                        </li>
                    <?php endforeach; ?>
                </ul>

                <!-- Pagination -->
                <?php if ($totalPages > 1): ?>
                    <div class="pagination">
                        <?php
                        $paginationUrl = 'students.php?' .
                            (!empty($search) ? 'search=' . urlencode($search) . '&' : '') .
                            ($statusFilter !== 'all' ? 'status=' . urlencode($statusFilter) . '&' : '');
                        ?>

                        <?php if ($page > 1): ?>
                            <a href="<?php echo $paginationUrl; ?>page=<?php echo $page - 1; ?>">← Precedente</a>
                        <?php endif; ?>

                        <span class="info">Pagina <?php echo $page; ?> di <?php echo $totalPages; ?></span>

                        <?php if ($page < $totalPages): ?>
                            <a href="<?php echo $paginationUrl; ?>page=<?php echo $page + 1; ?>">Successiva →</a>
                        <?php endif; ?>
                    </div>
                <?php endif; ?>
            <?php endif; ?>
        </div>
    </div>

    <script>
        function toggleSection(btn, id) {
            const section = document.getElementById('manage-' + id);
            const isOpen = section.classList.contains('open');

            // Close all open sections
            document.querySelectorAll('.manage-section.open').forEach(s => s.classList.remove('open'));
            document.querySelectorAll('.btn-toggle.active').forEach(b => {
                b.classList.remove('active');
                b.textContent = '✏️ Gestisci';
            });

            // Toggle this one
            if (!isOpen) {
                section.classList.add('open');
                btn.classList.add('active');
                btn.textContent = '✕ Chiudi';
            }
        }
    </script>
</body>

</html>