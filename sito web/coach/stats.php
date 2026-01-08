<?php
ini_set('display_errors', 0);
error_reporting(0);

require_once 'auth.php';
require_once '../api/config.php';

// Periodo selezionato (7 o 30 giorni)
$period = isset($_GET['period']) && $_GET['period'] == '30' ? 30 : 7;

$stats = [
    'total_workouts' => 0,
    'active_students' => 0,
    'total_hours' => 0,
    'top_students' => [],
    'popular_workouts' => [],
    'daily_activity' => [],
    // New stats
    'prev_workouts' => 0,
    'prev_hours' => 0,
    'prev_active' => 0,
    'type_distribution' => [],
    'recent_activity' => []
];

if ($pdo) {
    try {
        // Allenamenti totali del team negli ultimi X giorni
        $stmt = $pdo->prepare("
            SELECT COUNT(*) as total
            FROM workout_stats ws
            JOIN users u ON u.id = ws.user_id
            WHERE u.team_id = ? AND ws.completed_at >= DATE_SUB(NOW(), INTERVAL ? DAY)
        ");
        $stmt->execute([$_SESSION['team_id'], $period]);
        $stats['total_workouts'] = $stmt->fetchColumn();

        // Ore totali di allenamento
        $stmt = $pdo->prepare("
            SELECT COALESCE(SUM(ws.duration_seconds) / 3600, 0) as hours
            FROM workout_stats ws
            JOIN users u ON u.id = ws.user_id
            WHERE u.team_id = ? AND ws.completed_at >= DATE_SUB(NOW(), INTERVAL ? DAY)
        ");
        $stmt->execute([$_SESSION['team_id'], $period]);
        $stats['total_hours'] = round($stmt->fetchColumn(), 1);

        // Studenti attivi (che hanno fatto almeno 1 workout)
        $stmt = $pdo->prepare("
            SELECT COUNT(DISTINCT u.id) as active
            FROM users u
            JOIN workout_stats ws ON ws.user_id = u.id
            WHERE u.team_id = ? AND ws.completed_at >= DATE_SUB(NOW(), INTERVAL ? DAY)
        ");
        $stmt->execute([$_SESSION['team_id'], $period]);
        $stats['active_students'] = $stmt->fetchColumn();

        // === PREVIOUS PERIOD (for trend comparison) ===
        $stmt = $pdo->prepare("
            SELECT COUNT(*) as total
            FROM workout_stats ws
            JOIN users u ON u.id = ws.user_id
            WHERE u.team_id = ? 
              AND ws.completed_at >= DATE_SUB(NOW(), INTERVAL ? DAY)
              AND ws.completed_at < DATE_SUB(NOW(), INTERVAL ? DAY)
        ");
        $stmt->execute([$_SESSION['team_id'], $period * 2, $period]);
        $stats['prev_workouts'] = $stmt->fetchColumn();

        $stmt = $pdo->prepare("
            SELECT COALESCE(SUM(ws.duration_seconds) / 3600, 0) as hours
            FROM workout_stats ws
            JOIN users u ON u.id = ws.user_id
            WHERE u.team_id = ? 
              AND ws.completed_at >= DATE_SUB(NOW(), INTERVAL ? DAY)
              AND ws.completed_at < DATE_SUB(NOW(), INTERVAL ? DAY)
        ");
        $stmt->execute([$_SESSION['team_id'], $period * 2, $period]);
        $stats['prev_hours'] = round($stmt->fetchColumn(), 1);

        $stmt = $pdo->prepare("
            SELECT COUNT(DISTINCT u.id) as active
            FROM users u
            JOIN workout_stats ws ON ws.user_id = u.id
            WHERE u.team_id = ? 
              AND ws.completed_at >= DATE_SUB(NOW(), INTERVAL ? DAY)
              AND ws.completed_at < DATE_SUB(NOW(), INTERVAL ? DAY)
        ");
        $stmt->execute([$_SESSION['team_id'], $period * 2, $period]);
        $stats['prev_active'] = $stmt->fetchColumn();

        // === WORKOUT TYPE DISTRIBUTION ===
        $stmt = $pdo->prepare("
            SELECT ws.workout_type, COUNT(*) as count
            FROM workout_stats ws
            JOIN users u ON u.id = ws.user_id
            WHERE u.team_id = ? AND ws.completed_at >= DATE_SUB(NOW(), INTERVAL ? DAY)
            GROUP BY ws.workout_type
            ORDER BY count DESC
        ");
        $stmt->execute([$_SESSION['team_id'], $period]);
        $stats['type_distribution'] = $stmt->fetchAll();

        // === RECENT ACTIVITY (timeline) ===
        $stmt = $pdo->prepare("
            SELECT ws.*, u.username, u.first_name, u.last_name, u.email
            FROM workout_stats ws
            JOIN users u ON u.id = ws.user_id
            WHERE u.team_id = ?
            ORDER BY ws.completed_at DESC
            LIMIT 10
        ");
        $stmt->execute([$_SESSION['team_id']]);
        $stats['recent_activity'] = $stmt->fetchAll();

        // Top 5 studenti più attivi (with names)
        $stmt = $pdo->prepare("
            SELECT u.username, u.email, u.first_name, u.last_name, COUNT(ws.id) as workout_count
            FROM users u
            JOIN workout_stats ws ON ws.user_id = u.id
            WHERE u.team_id = ? AND ws.completed_at >= DATE_SUB(NOW(), INTERVAL ? DAY)
            GROUP BY u.id
            ORDER BY workout_count DESC
            LIMIT 5
        ");
        $stmt->execute([$_SESSION['team_id'], $period]);
        $stats['top_students'] = $stmt->fetchAll();

        // Workout più popolari
        $stmt = $pdo->prepare("
            SELECT ws.workout_title, ws.workout_type, COUNT(*) as uses
            FROM workout_stats ws
            JOIN users u ON u.id = ws.user_id
            WHERE u.team_id = ? AND ws.completed_at >= DATE_SUB(NOW(), INTERVAL ? DAY)
            GROUP BY ws.workout_title
            ORDER BY uses DESC
            LIMIT 5
        ");
        $stmt->execute([$_SESSION['team_id'], $period]);
        $stats['popular_workouts'] = $stmt->fetchAll();

        // Attività giornaliera (ultimi 7 giorni)
        $stmt = $pdo->prepare("
            SELECT DATE(ws.completed_at) as day, COUNT(*) as count
            FROM workout_stats ws
            JOIN users u ON u.id = ws.user_id
            WHERE u.team_id = ? AND ws.completed_at >= DATE_SUB(NOW(), INTERVAL 7 DAY)
            GROUP BY DATE(ws.completed_at)
            ORDER BY day ASC
        ");
        $stmt->execute([$_SESSION['team_id']]);
        $stats['daily_activity'] = $stmt->fetchAll();

    } catch (Exception $e) {
        // Errore silenzioso
    }
}

// Totale studenti del team
$totalStudents = 0;
try {
    $stmt = $pdo->prepare("SELECT COUNT(*) FROM team_invites WHERE team_id = ?");
    $stmt->execute([$_SESSION['team_id']]);
    $totalStudents = $stmt->fetchColumn();
} catch (Exception $e) {
}

$participationRate = $totalStudents > 0 ? round(($stats['active_students'] / $totalStudents) * 100) : 0;

// Calculate trends
function calcTrend($current, $previous)
{
    if ($previous == 0)
        return $current > 0 ? 100 : 0;
    return round((($current - $previous) / $previous) * 100);
}
$workoutTrend = calcTrend($stats['total_workouts'], $stats['prev_workouts']);
$hoursTrend = calcTrend($stats['total_hours'], $stats['prev_hours']);
$activeTrend = $stats['active_students'] - $stats['prev_active'];

// Type colors and labels
$typeLabels = [
    'speed' => ['label' => 'Velocità', 'icon' => '⚡', 'color' => '#fbbf24'],
    'reaction' => ['label' => 'Reazione', 'icon' => '🎯', 'color' => '#34d399'],
    'technique' => ['label' => 'Tecnica', 'icon' => '🥊', 'color' => '#f472b6'],
    'hiit' => ['label' => 'HIIT', 'icon' => '🔥', 'color' => '#f97316'],
    'cardio' => ['label' => 'Cardio', 'icon' => '❤️', 'color' => '#ef4444'],
    'strength' => ['label' => 'Forza', 'icon' => '💪', 'color' => '#8b5cf6'],
];
?>
<!DOCTYPE html>
<html lang="it">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Statistiche -
        <?php echo htmlspecialchars($_SESSION['team_name'] ?? 'Team'); ?>
    </title>
    <link rel="stylesheet" href="../css/coach.css">
    <link rel="stylesheet" href="css/stats.css">
</head>

<body>
    <div class="container">
        <div class="header">
            <h1>📊 Statistiche - <?php echo htmlspecialchars($_SESSION['team_name'] ?? 'Team'); ?></h1>
            <a href="logout.php">🚪 Esci</a>
        </div>

        <nav class="nav">
            <a href="dashboard.php">Dashboard</a>
            <a href="students.php">Studenti</a>
            <a href="workouts.php">Workout</a>
            <a href="stats.php" class="active">Statistiche</a>
        </nav>

        <!-- Selettore periodo -->
        <div class="period-selector">
            <a href="?period=7" class="period-btn <?php echo $period == 7 ? 'active' : ''; ?>">📅 Ultimi 7 giorni</a>
            <a href="?period=30" class="period-btn <?php echo $period == 30 ? 'active' : ''; ?>">📆 Ultimi 30 giorni</a>
        </div>

        <!-- Hero Stats con Gradient -->
        <div class="hero-stats">
            <div class="hero-stat orange">
                <div class="icon">🏋️</div>
                <div class="value"><?php echo $stats['total_workouts']; ?></div>
                <div class="label">Allenamenti Completati</div>
                <?php if ($workoutTrend != 0): ?>
                    <span class="trend <?php echo $workoutTrend > 0 ? 'up' : 'down'; ?>">
                        <?php echo $workoutTrend > 0 ? '↑' : '↓'; ?> 
                        <?php echo abs($workoutTrend); ?>% vs periodo prec.
                    </span>
                <?php else: ?>
                    <span class="trend neutral">= Stabile</span>
                <?php endif; ?>
            </div>
            
            <div class="hero-stat blue">
                <div class="icon">👥</div>
                <div class="value"><?php echo $stats['active_students']; ?>/<?php echo $totalStudents; ?></div>
                <div class="label">Studenti Attivi (<?php echo $participationRate; ?>%)</div>
                <?php if ($activeTrend != 0): ?>
                    <span class="trend <?php echo $activeTrend > 0 ? 'up' : 'down'; ?>">
                        <?php echo $activeTrend > 0 ? '↑ +' : '↓ '; ?><?php echo $activeTrend; ?> studenti
                    </span>
                <?php else: ?>
                    <span class="trend neutral">= Stabile</span>
                <?php endif; ?>
            </div>
            
            <div class="hero-stat green">
                <div class="icon">⏱️</div>
                <div class="value"><?php echo $stats['total_hours']; ?>h</div>
                <div class="label">Ore di Allenamento</div>
                <?php if ($hoursTrend != 0): ?>
                    <span class="trend <?php echo $hoursTrend > 0 ? 'up' : 'down'; ?>">
                        <?php echo $hoursTrend > 0 ? '↑' : '↓'; ?> 
                        <?php echo abs($hoursTrend); ?>% vs periodo prec.
                    </span>
                <?php else: ?>
                    <span class="trend neutral">= Stabile</span>
                <?php endif; ?>
            </div>
            
            <div class="hero-stat pink">
                <div class="icon">📈</div>
                <div class="value"><?php echo $period > 0 ? round($stats['total_workouts'] / $period, 1) : 0; ?></div>
                <div class="label">Media Giornaliera</div>
                <span class="trend neutral">workout al giorno</span>
            </div>
        </div>

        <!-- Riga con Grafico e Distribuzione -->
        <div class="stats-grid">
            <!-- Grafico Attività -->
            <div class="card">
                <h2>📈 Trend Ultimi 7 Giorni</h2>
                <?php if (empty($stats['daily_activity'])): ?>
                    <div class="empty-state">
                        <div class="icon">📭</div>
                        Nessun dato disponibile
                    </div>
                <?php else: ?>
                    <div class="chart-container">
                        <div class="chart-bars">
                            <?php
                            $maxCount = max(array_column($stats['daily_activity'], 'count'));
                            $days = ['Dom', 'Lun', 'Mar', 'Mer', 'Gio', 'Ven', 'Sab'];
                            foreach ($stats['daily_activity'] as $day):
                                $height = $maxCount > 0 ? ($day['count'] / $maxCount) * 120 : 8;
                                $dayName = $days[date('w', strtotime($day['day']))];
                            ?>
                                <div class="chart-bar">
                                    <span class="count"><?php echo $day['count']; ?></span>
                                    <div class="bar" style="height: <?php echo $height; ?>px;"></div>
                                    <span class="day"><?php echo $dayName; ?></span>
                                </div>
                            <?php endforeach; ?>
                        </div>
                    </div>
                <?php endif; ?>
            </div>

            <!-- Distribuzione Tipi -->
            <div class="card">
                <h2>🎯 Distribuzione Workout</h2>
                <?php if (empty($stats['type_distribution'])): ?>
                    <div class="empty-state">
                        <div class="icon">📭</div>
                        Nessun dato disponibile
                    </div>
                <?php else: ?>
                    <?php
                    $totalTypes = array_sum(array_column($stats['type_distribution'], 'count'));
                    $gradientParts = [];
                    $currentDeg = 0;
                    foreach ($stats['type_distribution'] as $t) {
                        $percent = ($t['count'] / $totalTypes) * 360;
                        $color = $typeLabels[$t['workout_type']]['color'] ?? '#666';
                        $gradientParts[] = "$color {$currentDeg}deg " . ($currentDeg + $percent) . "deg";
                        $currentDeg += $percent;
                    }
                    $gradient = implode(', ', $gradientParts);
                    ?>
                    <div class="donut-container">
                        <div class="donut" style="background: conic-gradient(<?php echo $gradient; ?>);">
                            <div class="donut-center">🏆</div>
                        </div>
                        <div class="donut-legend">
                            <?php foreach ($stats['type_distribution'] as $t): 
                                $info = $typeLabels[$t['workout_type']] ?? ['label' => $t['workout_type'], 'icon' => '📋', 'color' => '#666'];
                                $percent = round(($t['count'] / $totalTypes) * 100);
                            ?>
                                <div class="legend-item">
                                    <div class="legend-dot" style="background: <?php echo $info['color']; ?>;"></div>
                                    <span class="legend-label"><?php echo $info['icon']; ?> <?php echo $info['label']; ?></span>
                                    <span class="legend-value"><?php echo $percent; ?>%</span>
                                </div>
                            <?php endforeach; ?>
                        </div>
                    </div>
                <?php endif; ?>
            </div>
        </div>

        <!-- Riga con Leaderboard e Timeline -->
        <div class="stats-grid">
            <!-- Leaderboard -->
            <div class="card">
                <h2>🏆 Top Studenti (<?php echo $period; ?> giorni)</h2>
                <?php if (empty($stats['top_students'])): ?>
                    <div class="empty-state">
                        <div class="icon">🏅</div>
                        Nessuno studente ha completato workout
                    </div>
                <?php else: ?>
                    <?php 
                    $maxWorkouts = $stats['top_students'][0]['workout_count'] ?? 1;
                    foreach ($stats['top_students'] as $index => $student): 
                        $fullName = trim(($student['first_name'] ?? '') . ' ' . ($student['last_name'] ?? ''));
                        $displayName = $fullName ?: ($student['username'] ?? $student['email']);
                        $progressWidth = ($student['workout_count'] / $maxWorkouts) * 100;
                    ?>
                        <div class="leaderboard-item">
                            <span class="rank-badge"><?php echo ['🥇', '🥈', '🥉', '4️⃣', '5️⃣'][$index]; ?></span>
                            <div class="leader-info">
                                <div class="leader-name"><?php echo htmlspecialchars($displayName); ?></div>
                                <div class="leader-email"><?php echo htmlspecialchars($student['email']); ?></div>
                            </div>
                            <div class="leader-stats">
                                <div class="leader-count"><?php echo $student['workout_count']; ?></div>
                                <div class="leader-progress">
                                    <div class="leader-progress-fill" style="width: <?php echo $progressWidth; ?>%;"></div>
                                </div>
                            </div>
                        </div>
                    <?php endforeach; ?>
                <?php endif; ?>
            </div>

            <!-- Timeline Attività Recente -->
            <div class="card">
                <h2>📍 Attività Recente</h2>
                <?php if (empty($stats['recent_activity'])): ?>
                    <div class="empty-state">
                        <div class="icon">📭</div>
                        Nessuna attività recente
                    </div>
                <?php else: ?>
                    <div class="timeline">
                        <?php foreach ($stats['recent_activity'] as $activity): 
                            $fullName = trim(($activity['first_name'] ?? '') . ' ' . ($activity['last_name'] ?? ''));
                            $displayName = $fullName ?: ($activity['username'] ?? 'Utente');
                            $initials = strtoupper(substr($displayName, 0, 2));
                            $timeAgo = strtotime($activity['completed_at']);
                            $diff = time() - $timeAgo;
                            if ($diff < 3600) {
                                $timeStr = round($diff / 60) . ' min fa';
                            } elseif ($diff < 86400) {
                                $timeStr = round($diff / 3600) . ' ore fa';
                            } else {
                                $timeStr = date('d/m H:i', $timeAgo);
                            }
                            $duration = isset($activity['duration_seconds']) ? round($activity['duration_seconds'] / 60) : 0;
                        ?>
                            <div class="timeline-item">
                                <div class="timeline-avatar"><?php echo $initials; ?></div>
                                <div class="timeline-content">
                                    <span class="timeline-user"><?php echo htmlspecialchars($displayName); ?></span>
                                    <span class="timeline-action"> ha completato </span>
                                    <span class="timeline-workout"><?php echo htmlspecialchars($activity['workout_title'] ?? 'Workout'); ?></span>
                                    <?php if ($duration > 0): ?>
                                        <span class="timeline-action"> (<?php echo $duration; ?> min)</span>
                                    <?php endif; ?>
                                    <div class="timeline-time"><?php echo $timeStr; ?></div>
                                </div>
                            </div>
                        <?php endforeach; ?>
                    </div>
                <?php endif; ?>
            </div>
        </div>

        <!-- Workout Popolari -->
        <div class="card">
            <h2>🔥 Workout Più Popolari</h2>
            <?php if (empty($stats['popular_workouts'])): ?>
                <div class="empty-state">
                    <div class="icon">🏋️</div>
                    Nessun workout completato
                </div>
            <?php else: ?>
                <ul class="student-list">
                    <?php foreach ($stats['popular_workouts'] as $workout): 
                        $typeInfo = $typeLabels[$workout['workout_type']] ?? ['label' => $workout['workout_type'], 'icon' => '📋'];
                    ?>
                        <li class="student-item">
                            <div>
                                <h3><?php echo htmlspecialchars($workout['workout_title']); ?></h3>
                                <p style="color: var(--text-secondary); font-size: 14px;">
                                    <?php echo $typeInfo['icon']; ?> <?php echo $typeInfo['label']; ?>
                                </p>
                            </div>
                            <span class="badge badge-active">
                                <?php echo $workout['uses']; ?> completamenti
                            </span>
                        </li>
                    <?php endforeach; ?>
                </ul>
            <?php endif; ?>
        </div>
    </div>
</body>

</html>