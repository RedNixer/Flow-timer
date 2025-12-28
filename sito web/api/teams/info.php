<?php
ini_set('display_errors', 0);
error_reporting(0);

require_once '../config.php';

header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    http_response_code(405);
    echo json_encode(["error" => "Method not allowed"]);
    exit;
}

$team_id = intval($_GET['team_id'] ?? 0);

if ($team_id <= 0) {
    http_response_code(400);
    echo json_encode(["error" => "team_id required"]);
    exit;
}

try {
    $stmt = $pdo->prepare("SELECT id, name, city FROM teams WHERE id = ?");
    $stmt->execute([$team_id]);
    $team = $stmt->fetch();

    if ($team) {
        echo json_encode([
            "team_id" => intval($team['id']),
            "name" => $team['name'],
            "city" => $team['city']
        ]);
    } else {
        http_response_code(404);
        echo json_encode(["error" => "Team not found"]);
    }
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(["error" => "Database error"]);
}
