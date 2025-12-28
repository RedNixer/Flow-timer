<?php
ini_set('display_errors', 0);
error_reporting(0);

require_once '../config.php';
require_once '../../includes/auth_middleware.php';

if ($pdo === null) {
    http_response_code(500);
    echo json_encode(["error" => "Database connection failed"]);
    exit;
}

$limit = isset($_GET['limit']) ? (int) $_GET['limit'] : 100;
$offset = isset($_GET['offset']) ? (int) $_GET['offset'] : 0;

try {
    $stmt = $pdo->prepare("SELECT COUNT(*) as total FROM workout_stats WHERE user_id = ?");
    $stmt->execute([$userId]);
    $total = $stmt->fetch()['total'];

    $stmt = $pdo->prepare("SELECT id, workout_title, workout_type, duration_seconds, rounds_completed, completed_at FROM workout_stats WHERE user_id = ? ORDER BY completed_at DESC LIMIT ? OFFSET ?");
    $stmt->execute([$userId, $limit, $offset]);
    $stats = $stmt->fetchAll();

    http_response_code(200);
    echo json_encode([
        "stats" => $stats,
        "total" => $total,
        "limit" => $limit,
        "offset" => $offset
    ]);
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(["error" => "Database error"]);
}