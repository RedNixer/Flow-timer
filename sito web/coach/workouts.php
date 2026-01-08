<?php
ini_set('display_errors', 0);
error_reporting(0);

require_once 'auth.php';
require_once '../api/config.php';

$workouts = [];
$students = [];
$error = '';
$success = '';

// Handle success messages from redirects (PRG pattern)
if (isset($_GET['msg'])) {
    switch ($_GET['msg']) {
        case 'created': $success = 'Workout creato con successo!'; break;
        case 'updated': $success = 'Workout aggiornato!'; break;
        case 'deleted': $success = 'Workout eliminato.'; break;
    }
}


// Update workout
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['update_workout'])) {
    $workoutId = intval($_POST['workout_id'] ?? 0);
    $title = trim($_POST['title'] ?? '');
    $description = trim($_POST['description'] ?? '');
    $type = $_POST['workout_type'] ?? 'technique';
    $roundDuration = intval($_POST['round_duration'] ?? 60);
    $restDuration = intval($_POST['rest_duration'] ?? 30);
    $totalRounds = intval($_POST['total_rounds'] ?? 3);
    $instructions = trim($_POST['instructions'] ?? '');
    $assignedTo = !empty($_POST['assigned_to']) ? intval($_POST['assigned_to']) : null;

    if (empty($title)) {
        $error = "Il titolo è obbligatorio.";
    } elseif (!$workoutId) {
        $error = "ID workout non valido.";
    } else {
        try {
            $stmt = $pdo->prepare("UPDATE team_workouts 
                SET title = ?, description = ?, workout_type = ?, round_duration = ?, 
                    rest_duration = ?, total_rounds = ?, instructions = ?, assigned_to = ? 
                WHERE id = ? AND team_id = ?");
            $stmt->execute([
                $title,
                $description,
                $type,
                $roundDuration,
                $restDuration,
                $totalRounds,
                $instructions,
                $assignedTo,
                $workoutId,
                $_SESSION['team_id']
            ]);
            header('Location: workouts.php?msg=updated');
            exit;
        } catch (Exception $e) {
            $error = "Errore: " . $e->getMessage();
        }
    }
}

// Create workout
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['create_workout'])) {
    $title = trim($_POST['title'] ?? '');
    $description = trim($_POST['description'] ?? '');
    $type = $_POST['workout_type'] ?? 'technique';
    $roundDuration = intval($_POST['round_duration'] ?? 60);
    $restDuration = intval($_POST['rest_duration'] ?? 30);
    $totalRounds = intval($_POST['total_rounds'] ?? 3);
    $instructions = trim($_POST['instructions'] ?? '');
    $assignedTo = !empty($_POST['assigned_to']) ? intval($_POST['assigned_to']) : null;

    if (empty($title)) {
        $error = "Il titolo è obbligatorio.";
    } else {
        try {
            $stmt = $pdo->prepare("INSERT INTO team_workouts 
                (team_id, title, description, workout_type, round_duration, rest_duration, total_rounds, instructions, created_by, assigned_to) 
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)");
            $stmt->execute([
                $_SESSION['team_id'],
                $title,
                $description,
                $type,
                $roundDuration,
                $restDuration,
                $totalRounds,
                $instructions,
                $_SESSION['coach_id'],
                $assignedTo
            ]);
            header('Location: workouts.php?msg=created');
            exit;
        } catch (Exception $e) {
            $error = "Errore: " . $e->getMessage();
        }
    }
}

// Delete workout
if (isset($_GET['delete'])) {
    try {
        $stmt = $pdo->prepare("DELETE FROM team_workouts WHERE id = ? AND team_id = ?");
        $stmt->execute([$_GET['delete'], $_SESSION['team_id']]);
        header('Location: workouts.php?msg=deleted');
        exit;
    } catch (Exception $e) {
        $error = "Errore durante l'eliminazione.";
    }
}

// Load workout to edit
$editWorkout = null;
if (isset($_GET['edit'])) {
    try {
        $stmt = $pdo->prepare("SELECT * FROM team_workouts WHERE id = ? AND team_id = ?");
        $stmt->execute([$_GET['edit'], $_SESSION['team_id']]);
        $editWorkout = $stmt->fetch();
    } catch (Exception $e) {
        $error = "Errore caricamento workout.";
    }
}

// Pagination and filter parameters
$page = max(1, intval($_GET['page'] ?? 1));
$perPage = 15;
$offset = ($page - 1) * $perPage;
$search = trim($_GET['search'] ?? '');
$typeFilter = $_GET['type'] ?? 'all'; // all, team, template, personal

// Load workouts with pagination and filters
$totalWorkouts = 0;
$totalTeam = 0;
$totalTemplate = 0;
$totalPersonal = 0;

if ($pdo) {
    try {
        // Build WHERE clause
        $whereConditions = ["tw.team_id = ?"];
        $params = [$_SESSION['team_id']];
        
        // Search filter
        if (!empty($search)) {
            $whereConditions[] = "(tw.title LIKE ? OR tw.description LIKE ?)";
            $searchTerm = "%$search%";
            $params = array_merge($params, [$searchTerm, $searchTerm]);
        }
        
        // Type filter
        if ($typeFilter === 'team') {
            $whereConditions[] = "tw.assigned_to IS NULL";
        } elseif ($typeFilter === 'template') {
            $whereConditions[] = "tw.assigned_to = -1";
        } elseif ($typeFilter === 'personal') {
            $whereConditions[] = "tw.assigned_to > 0";
        }
        
        $whereClause = implode(" AND ", $whereConditions);
        
        // Count total for pagination
        $countSql = "SELECT COUNT(*) FROM team_workouts tw WHERE $whereClause";
        $stmt = $pdo->prepare($countSql);
        $stmt->execute($params);
        $totalWorkouts = $stmt->fetchColumn();
        $totalPages = max(1, ceil($totalWorkouts / $perPage));
        
        // Adjust page if out of bounds
        if ($page > $totalPages) $page = $totalPages;
        $offset = ($page - 1) * $perPage;
        
        // Count by type (for UI)
        $stmt = $pdo->prepare("SELECT COUNT(*) FROM team_workouts WHERE team_id = ? AND assigned_to IS NULL");
        $stmt->execute([$_SESSION['team_id']]);
        $totalTeam = $stmt->fetchColumn();
        
        $stmt = $pdo->prepare("SELECT COUNT(*) FROM team_workouts WHERE team_id = ? AND assigned_to = -1");
        $stmt->execute([$_SESSION['team_id']]);
        $totalTemplate = $stmt->fetchColumn();
        
        $stmt = $pdo->prepare("SELECT COUNT(*) FROM team_workouts WHERE team_id = ? AND assigned_to > 0");
        $stmt->execute([$_SESSION['team_id']]);
        $totalPersonal = $stmt->fetchColumn();
        
        // Paginated query
        $sql = "SELECT tw.*, 
                   CONCAT(COALESCE(u.first_name, ''), ' ', COALESCE(u.last_name, '')) as assigned_name,
                   u.email as assigned_email
            FROM team_workouts tw
            LEFT JOIN users u ON tw.assigned_to = u.id
            WHERE $whereClause
            ORDER BY tw.id DESC
            LIMIT $perPage OFFSET $offset";
        $stmt = $pdo->prepare($sql);
        $stmt->execute($params);
        $workouts = $stmt->fetchAll();

        // Load students for dropdown
        $stmt = $pdo->prepare("
            SELECT ti.id as invite_id, ti.student_email, u.id as user_id, 
                   CONCAT(COALESCE(u.first_name, ''), ' ', COALESCE(u.last_name, '')) as full_name,
                   u.username
            FROM team_invites ti 
            LEFT JOIN users u ON u.email = ti.student_email 
            WHERE ti.team_id = ? AND u.id IS NOT NULL
            ORDER BY u.first_name, u.last_name
        ");
        $stmt->execute([$_SESSION['team_id']]);
        $students = $stmt->fetchAll();
    } catch (Exception $e) {
        $error = "Errore caricamento: " . $e->getMessage();
    }
}

$types = [
    'speed' => '⚡ Velocità',
    'reaction' => '🎯 Reazione',
    'technique' => '🥊 Tecnica'
];
?>
<!DOCTYPE html>
<html lang="it">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Workout - <?php echo htmlspecialchars($_SESSION['team_name'] ?? 'Team'); ?></title>
    <link rel="stylesheet" href="../css/coach.css">
    <link rel="stylesheet" href="css/workouts.css">
</head>

<body>
    <div class="container">
        <div class="header">
            <h1>🏋️ Workout - <?php echo htmlspecialchars($_SESSION['team_name'] ?? 'Team'); ?></h1>
            <a href="logout.php">🚪 Esci</a>
        </div>

        <nav class="nav">
            <a href="dashboard.php">Dashboard</a>
            <a href="students.php">Studenti</a>
            <a href="workouts.php" class="active">Workout</a>
            <a href="stats.php">Statistiche</a>
        </nav>

        <?php if ($success): ?>
            <div class="success"><?php echo htmlspecialchars($success); ?></div>
        <?php endif; ?>
        <?php if ($error): ?>
            <div class="error"><?php echo htmlspecialchars($error); ?></div>
        <?php endif; ?>

        <div class="card">
            <h2><?php echo $editWorkout ? '✏️ Modifica Workout' : '➕ Crea Nuovo Workout'; ?></h2>
            <?php if ($editWorkout): ?>
                <p style="color: var(--text-secondary); margin-bottom: 16px;">
                    Stai modificando: <strong><?php echo htmlspecialchars($editWorkout['title']); ?></strong>
                    <a href="workouts.php" style="margin-left: 12px; color: var(--primary);">✖ Annulla</a>
                </p>
            <?php endif; ?>
            
            <form method="POST">
                <?php if ($editWorkout): ?>
                    <input type="hidden" name="workout_id" value="<?php echo $editWorkout['id']; ?>">
                <?php endif; ?>
                
                <div class="form-row">
                    <div class="form-group">
                        <label>Titolo *</label>
                        <input type="text" name="title" 
                               value="<?php echo htmlspecialchars($editWorkout['title'] ?? ''); ?>"
                               placeholder="Es: Circuito Esplosivo" required>
                    </div>
                    <div class="form-group">
                        <label>Tipo</label>
                        <select name="workout_type">
                            <?php foreach ($types as $key => $label): ?>
                                <option value="<?php echo $key; ?>" 
                                    <?php echo ($editWorkout && $editWorkout['workout_type'] == $key) ? 'selected' : ''; ?>>
                                    <?php echo $label; ?>
                                </option>
                            <?php endforeach; ?>
                        </select>
                    </div>
                </div>
                <div class="form-row">
                    <div class="form-group">
                        <label>Descrizione</label>
                        <input type="text" name="description" 
                               value="<?php echo htmlspecialchars($editWorkout['description'] ?? ''); ?>"
                               placeholder="Breve descrizione del workout">
                    </div>
                    <div class="form-group">
                        <label>👤 Visibilità</label>
                        <select name="assigned_to">
                            <option value="">👥 Tutti gli studenti</option>
                            <option value="-1" <?php echo ($editWorkout && $editWorkout['assigned_to'] == -1) ? 'selected' : ''; ?>>🔒 Solo io (template)</option>
                            <?php foreach ($students as $s): ?>
                                <?php 
                                $displayName = trim($s['full_name']) ?: $s['username'] ?: $s['student_email'];
                                $selected = ($editWorkout && $editWorkout['assigned_to'] == $s['user_id']) ? 'selected' : '';
                                ?>
                                <option value="<?php echo $s['user_id']; ?>" <?php echo $selected; ?>>
                                    👤 <?php echo htmlspecialchars($displayName); ?>
                                </option>
                            <?php endforeach; ?>
                        </select>
                    </div>
                </div>
                <div class="form-row">
                    <div class="form-group">
                        <label>Durata Round (sec)</label>
                        <input type="number" name="round_duration" 
                               value="<?php echo $editWorkout['round_duration'] ?? 60; ?>" 
                               min="10" max="300">
                    </div>
                    <div class="form-group">
                        <label>Riposo (sec)</label>
                        <input type="number" name="rest_duration" 
                               value="<?php echo $editWorkout['rest_duration'] ?? 30; ?>" 
                               min="5" max="120">
                    </div>
                </div>
                <div class="form-group">
                    <label>Numero Round</label>
                    <input type="number" name="total_rounds" 
                           value="<?php echo $editWorkout['total_rounds'] ?? 3; ?>" 
                           min="1" max="20">
                </div>
                <div class="form-group">
                    <label>Istruzioni (opzionale)</label>
                    <textarea name="instructions" placeholder="Istruzioni dettagliate per gli studenti..."><?php echo htmlspecialchars($editWorkout['instructions'] ?? ''); ?></textarea>
                </div>
                <button type="submit" name="<?php echo $editWorkout ? 'update_workout' : 'create_workout'; ?>" class="btn btn-primary">
                    <?php echo $editWorkout ? '✅ Salva Modifiche' : '➕ Crea Workout'; ?>
                </button>
            </form>
        </div>

        <div class="card">
            <h2>📋 Workout del Team</h2>
            
            <!-- Search and Filter Toolbar -->
            <div class="toolbar">
                <div class="search-box">
                    <form method="GET" style="margin: 0;">
                        <input type="text" name="search" placeholder="Cerca workout per titolo..." 
                               value="<?php echo htmlspecialchars($search); ?>">
                        <?php if ($typeFilter !== 'all'): ?>
                            <input type="hidden" name="type" value="<?php echo htmlspecialchars($typeFilter); ?>">
                        <?php endif; ?>
                    </form>
                </div>
                <div class="filter-tabs">
                    <?php 
                    $baseUrl = 'workouts.php' . (!empty($search) ? '?search=' . urlencode($search) . '&' : '?');
                    ?>
                    <a href="<?php echo $baseUrl; ?>type=all" class="filter-tab <?php echo $typeFilter === 'all' ? 'active' : ''; ?>">
                        Tutti <span class="count"><?php echo $totalTeam + $totalTemplate + $totalPersonal; ?></span>
                    </a>
                    <a href="<?php echo $baseUrl; ?>type=team" class="filter-tab <?php echo $typeFilter === 'team' ? 'active' : ''; ?>">
                        👥 Team <span class="count"><?php echo $totalTeam; ?></span>
                    </a>
                    <a href="<?php echo $baseUrl; ?>type=template" class="filter-tab <?php echo $typeFilter === 'template' ? 'active' : ''; ?>">
                        🔒 Template <span class="count"><?php echo $totalTemplate; ?></span>
                    </a>
                    <a href="<?php echo $baseUrl; ?>type=personal" class="filter-tab <?php echo $typeFilter === 'personal' ? 'active' : ''; ?>">
                        👤 Personali <span class="count"><?php echo $totalPersonal; ?></span>
                    </a>
                </div>
            </div>
            
            <?php if (empty($workouts)): ?>
                <div class="empty">
                    <?php echo !empty($search) || $typeFilter !== 'all' ? 'Nessun risultato trovato' : 'Nessun workout creato'; ?>
                </div>
            <?php else: ?>
                <div class="workout-list">
                    <?php foreach ($workouts as $w): ?>
                        <div class="workout-item type-<?php echo $w['workout_type']; ?>">
                            <h3>
                                <?php echo htmlspecialchars($w['title']); ?>
                                <?php if ($w['assigned_to'] == -1): ?>
                                    <span style="background: #9333ea; color: white; padding: 2px 8px; border-radius: 12px; font-size: 12px; margin-left: 8px;">
                                        🔒 Template
                                    </span>
                                <?php elseif ($w['assigned_to'] && $w['assigned_to'] > 0): ?>
                                    <span style="background: #6366f1; color: white; padding: 2px 8px; border-radius: 12px; font-size: 12px; margin-left: 8px;">
                                        👤 <?php echo htmlspecialchars(trim($w['assigned_name']) ?: $w['assigned_email']); ?>
                                    </span>
                                <?php endif; ?>
                            </h3>
                            <p><?php echo htmlspecialchars($w['description'] ?? 'Nessuna descrizione'); ?></p>
                            <div class="workout-meta">
                                <span><?php echo $types[$w['workout_type']] ?? $w['workout_type']; ?></span>
                                <span>🕐 <?php echo $w['round_duration']; ?>s</span>
                                <span>💤 <?php echo $w['rest_duration']; ?>s</span>
                                <span>🔄 <?php echo $w['total_rounds']; ?> round</span>
                            </div>
                            <div class="workout-actions">
                                <a href="?edit=<?php echo $w['id']; ?>" style="margin-right: 12px;">✏️ Modifica</a>
                                <a href="?delete=<?php echo $w['id']; ?>"
                                    onclick="return confirm('Eliminare questo workout?')">🗑️ Elimina</a>
                            </div>
                        </div>
                    <?php endforeach; ?>
                </div>
                
                <!-- Pagination -->
                <?php if ($totalPages > 1): ?>
                    <div class="pagination">
                        <?php 
                        $paginationUrl = 'workouts.php?' . 
                            (!empty($search) ? 'search=' . urlencode($search) . '&' : '') .
                            ($typeFilter !== 'all' ? 'type=' . urlencode($typeFilter) . '&' : '');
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
</body>

</html>