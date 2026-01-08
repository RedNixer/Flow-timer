<?php
ini_set('display_errors', 0);
error_reporting(0);

require_once '../config.php';
require_once '../../includes/auth_middleware.php';
require_once '../../includes/validation.php';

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

// Limit number of stats per request to prevent abuse
if (count($stats) > 100) {
    http_response_code(400);
    echo json_encode(["error" => "Too many stats in single request (max 100)"]);
    exit;
}

try {
    $pdo->beginTransaction();

    $inserted = 0;
    $stmt = $pdo->prepare("INSERT INTO workout_stats (user_id, workout_title, workout_type, duration_seconds, rounds_completed, completed_at) VALUES (?, ?, ?, ?, ?, ?)");

    foreach ($stats as $stat) {
        // Validate and sanitize string fields (max lengths)
        $workout_title = InputValidator::sanitizeString($stat['workout_title'] ?? '', 100);
        $workout_type = InputValidator::sanitizeString($stat['workout_type'] ?? '', 50);

        // Validate numeric fields with reasonable ranges
        $duration_seconds = InputValidator::validateInt($stat['duration_seconds'] ?? 0, 0, 86400); // Max 24h
        $rounds_completed = InputValidator::validateInt($stat['rounds_completed'] ?? 0, 0, 1000); // Max 1000 rounds

        // Validate datetime format
        $completed_at = InputValidator::validateDateTime($stat['completed_at'] ?? '');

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