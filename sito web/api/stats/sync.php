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

$input = json_decode(file_get_contents('php://input'), true);

if (!isset($input['stats']) || !is_array($input['stats'])) {
    http_response_code(400);
    echo json_encode(["error" => "Invalid stats data"]);
    exit;
}

$stats = $input['stats'];

try {
    $pdo->beginTransaction();

    $inserted = 0;
    $stmt = $pdo->prepare("INSERT INTO workout_stats (user_id, workout_title, workout_type, duration_seconds, rounds_completed, completed_at) VALUES (?, ?, ?, ?, ?, ?)");

    foreach ($stats as $stat) {
        $workout_title = $stat['workout_title'] ?? '';
        $workout_type = $stat['workout_type'] ?? '';
        $duration_seconds = (int) ($stat['duration_seconds'] ?? 0);
        $rounds_completed = (int) ($stat['rounds_completed'] ?? 0);
        $completed_at = $stat['completed_at'] ?? date('Y-m-d H:i:s');

        if ($stmt->execute([$userId, $workout_title, $workout_type, $duration_seconds, $rounds_completed, $completed_at])) {
            $inserted++;
        }
    }

    $pdo->commit();

    http_response_code(200);
    echo json_encode([
        "message" => "Stats synced successfully",
        "inserted" => $inserted
    ]);
} catch (Exception $e) {
    $pdo->rollBack();
    http_response_code(500);
    echo json_encode(["error" => "Failed to sync stats"]);
}