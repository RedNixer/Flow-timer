<?php
ini_set('display_errors', 0);
error_reporting(0);

require_once '../config.php';
require_once '../../includes/jwt.php';
require_once '../../includes/validation.php';

if ($pdo === null) {
    http_response_code(500);
    echo json_encode(["error" => "Database connection failed"]);
    exit;
}

$input = json_decode(file_get_contents('php://input'), true);

if (!isset($input['email']) || !isset($input['password']) || !isset($input['username'])) {
    http_response_code(400);
    echo json_encode(["error" => "Missing required fields"]);
    exit;
}

$email = filter_var($input['email'], FILTER_VALIDATE_EMAIL);
if (!$email) {
    http_response_code(400);
    echo json_encode(["error" => "Invalid email format"]);
    exit;
}

$password = $input['password'];

// Validate username (alphanumeric + underscore only, 3-50 chars)
$usernameValidation = InputValidator::validateUsername($input['username']);
if (!$usernameValidation['valid']) {
    http_response_code(400);
    echo json_encode(["error" => $usernameValidation['error']]);
    exit;
}
$username = $usernameValidation['sanitized'];

// Validate password (min 6 chars, at least 1 uppercase, at least 1 number)
$passwordValidation = InputValidator::validatePassword($password);
if (!$passwordValidation['valid']) {
    http_response_code(400);
    echo json_encode(["error" => $passwordValidation['error']]);
    exit;
}

// Sanitize optional first_name and last_name (max 50 chars each)
$firstName = InputValidator::sanitizeString($input['first_name'] ?? '', 50);
$lastName = InputValidator::sanitizeString($input['last_name'] ?? '', 50);

try {
    $stmt = $pdo->prepare("SELECT id FROM users WHERE email = ?");
    $stmt->execute([$email]);
    if ($stmt->rowCount() > 0) {
        http_response_code(409);
        echo json_encode(["error" => "Email already exists"]);
        exit;
    }

    $password_hash = password_hash($password, PASSWORD_BCRYPT);

    // Check if user was invited by a coach (team_invites)
    $team_id = null;
    try {
        $stmt = $pdo->prepare("SELECT team_id FROM team_invites WHERE student_email = ? LIMIT 1");
        $stmt->execute([$email]);
        $invite = $stmt->fetch();
        if ($invite) {
            $team_id = $invite['team_id'];
        }
    } catch (Exception $e) {
        // If team_invites table doesn't exist or error, continue without team
    }

    // Insert user with team_id if found
    $stmt = $pdo->prepare("INSERT INTO users (email, password_hash, username, first_name, last_name, team_id) VALUES (?, ?, ?, ?, ?, ?)");
    if ($stmt->execute([$email, $password_hash, $username, $firstName, $lastName, $team_id])) {
        $userId = $pdo->lastInsertId();

        $payload = [
            'user_id' => $userId,
            'email' => $email,
            'exp' => time() + (30 * 24 * 60 * 60)
        ];

        $token = JWT::encode($payload, JWT_SECRET);

        $stmt = $pdo->prepare("SELECT id, email, username, first_name, last_name, is_premium, subscription_plan, premium_until, team_id, created_at FROM users WHERE id = ?");
        $stmt->execute([$userId]);
        $user = $stmt->fetch();

        http_response_code(201);
        echo json_encode([
            "token" => $token,
            "user" => $user
        ]);
    } else {
        http_response_code(500);
        echo json_encode(["error" => "Registration failed"]);
    }
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(["error" => "Database error"]);
}