<?php
ini_set('display_errors', 0);
error_reporting(0);

require_once '../config.php';

header("Content-Type: application/json");

// Check if email is pre-approved for a team
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(["error" => "Method not allowed"]);
    exit;
}

$input = json_decode(file_get_contents('php://input'), true);
$email = trim($input['email'] ?? '');

if (empty($email)) {
    http_response_code(400);
    echo json_encode(["error" => "Email required"]);
    exit;
}

try {
    $stmt = $pdo->prepare("
        SELECT ti.team_id, t.name as team_name, t.city as team_city
        FROM team_invites ti
        JOIN teams t ON t.id = ti.team_id
        WHERE ti.student_email = ?
    ");
    $stmt->execute([$email]);
    $invite = $stmt->fetch();

    if ($invite) {
        echo json_encode([
            "has_team" => true,
            "team_id" => intval($invite['team_id']),
            "team_name" => $invite['team_name'],
            "team_city" => $invite['team_city']
        ]);
    } else {
        echo json_encode([
            "has_team" => false
        ]);
    }
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(["error" => "Database error"]);
}
