<?php
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

require_once '../config/database.php';
require_once '../config/jwt.php';

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    http_response_code(405);
    echo json_encode(['error' => 'Method not allowed']);
    exit();
}

// Get auth token
$headers = getallheaders();
$authHeader = $headers['Authorization'] ?? '';

if (!preg_match('/Bearer\s+(.*)$/i', $authHeader, $matches)) {
    http_response_code(401);
    echo json_encode(['error' => 'Token non fornito']);
    exit();
}

$token = $matches[1];

try {
    // Verify JWT token
    $decoded = JWT::decode($token, JWT_SECRET);
    $userId = $decoded->user_id;

    // Get user data
    $stmt = $conn->prepare("SELECT id, email, username, is_premium, subscription_plan, created_at FROM users WHERE id = ?");
    $stmt->bind_param("i", $userId);
    $stmt->execute();
    $result = $stmt->get_result();
    $user = $result->fetch_assoc();
    $stmt->close();

    if (!$user) {
        http_response_code(404);
        echo json_encode(['error' => 'Utente non trovato']);
        exit();
    }

    // Get workout stats
    $stmt = $conn->prepare("
        SELECT workout_title, workout_type, duration_seconds, rounds_completed, completed_at 
        FROM workout_stats 
        WHERE user_id = ? 
        ORDER BY completed_at DESC
    ");
    $stmt->bind_param("i", $userId);
    $stmt->execute();
    $result = $stmt->get_result();
    $stats = [];
    while ($row = $result->fetch_assoc()) {
        $stats[] = $row;
    }
    $stmt->close();

    // Get team info if exists
    $teamInfo = null;
    if ($user['team_id'] ?? null) {
        $stmt = $conn->prepare("SELECT name FROM teams WHERE id = ?");
        $stmt->bind_param("i", $user['team_id']);
        $stmt->execute();
        $result = $stmt->get_result();
        $teamInfo = $result->fetch_assoc();
        $stmt->close();
    }

    // Prepare export data
    $exportData = [
        'export_date' => date('Y-m-d H:i:s'),
        'user' => [
            'id' => $user['id'],
            'email' => $user['email'],
            'username' => $user['username'],
            'is_premium' => (bool) $user['is_premium'],
            'subscription_plan' => $user['subscription_plan'],
            'created_at' => $user['created_at']
        ],
        'team' => $teamInfo,
        'statistics' => [
            'total_workouts' => count($stats),
            'total_duration_minutes' => array_sum(array_column($stats, 'duration_seconds')) / 60,
            'total_rounds' => array_sum(array_column($stats, 'rounds_completed'))
        ],
        'workout_history' => $stats
    ];

    http_response_code(200);
    echo json_encode($exportData, JSON_PRETTY_PRINT);

} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(['error' => 'Errore durante l\'esportazione: ' . $e->getMessage()]);
}
