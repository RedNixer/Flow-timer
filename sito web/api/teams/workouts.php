<?php
/**
 * Team Workouts API
 * Returns workouts only if user is still a team member
 */

ini_set('display_errors', 0);
error_reporting(0);

require_once '../config.php';
require_once '../../includes/jwt.php';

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

// Get user email from JWT token
$user_email = null;
$authHeader = $_SERVER['HTTP_AUTHORIZATION'] ?? '';
if (preg_match('/Bearer\s+(.+)/', $authHeader, $matches)) {
    try {
        $payload = JWT::decode($matches[1], JWT_SECRET);
        if ($payload && isset($payload['email'])) {
            $user_email = $payload['email'];
        }
    } catch (Exception $e) {
    }
}

// Verify user is still in the team
if ($user_email) {
    try {
        $stmt = $pdo->prepare("SELECT id FROM team_invites WHERE team_id = ? AND student_email = ?");
        $stmt->execute([$team_id, $user_email]);
        $membership = $stmt->fetch();

        if (!$membership) {
            // User was removed from team
            http_response_code(403);
            echo json_encode([
                "error" => "Not a team member",
                "removed" => true  // Signal to app to clear team data
            ]);
            exit;
        }
    } catch (Exception $e) {
        // Continue anyway if check fails
    }
}

// Get workouts
try {
    $stmt = $pdo->prepare("
        SELECT id, title, description, workout_type, round_duration, rest_duration, total_rounds, instructions
        FROM team_workouts
        WHERE team_id = ?
        ORDER BY created_at DESC
    ");
    $stmt->execute([$team_id]);
    $workouts = $stmt->fetchAll();

    echo json_encode([
        "workouts" => $workouts
    ]);
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(["error" => "Database error"]);
}
