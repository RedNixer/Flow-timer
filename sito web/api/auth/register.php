<?php
ini_set('display_errors', 0);
error_reporting(0);

require_once '../config.php';
require_once '../../includes/jwt.php';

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
$username = trim($input['username']);

if (strlen($password) < 6) {
    http_response_code(400);
    echo json_encode(["error" => "Password must be at least 6 characters"]);
    exit;
}

try {
    $stmt = $pdo->prepare("SELECT id FROM users WHERE email = ?");
    $stmt->execute([$email]);
    if ($stmt->rowCount() > 0) {
        http_response_code(409);
        echo json_encode(["error" => "Email already exists"]);
        exit;
    }

    $password_hash = password_hash($password, PASSWORD_BCRYPT);

    $stmt = $pdo->prepare("INSERT INTO users (email, password_hash, username) VALUES (?, ?, ?)");
    if ($stmt->execute([$email, $password_hash, $username])) {
        $userId = $pdo->lastInsertId();

        $payload = [
            'user_id' => $userId,
            'email' => $email,
            'exp' => time() + (30 * 24 * 60 * 60)
        ];

        $token = JWT::encode($payload, JWT_SECRET);

        $stmt = $pdo->prepare("SELECT id, email, username, is_premium, subscription_plan, premium_until, created_at FROM users WHERE id = ?");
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