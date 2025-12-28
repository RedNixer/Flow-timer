<?php
/**
 * Refresh Token API
 * Issues new access token using valid refresh token
 */

ini_set('display_errors', 0);
error_reporting(0);

require_once '../config.php';
require_once '../middleware/rate_limit.php';
require_once '../../includes/jwt.php';

if ($pdo === null) {
    http_response_code(500);
    echo json_encode(["error" => "Database connection failed"]);
    exit;
}

// Rate limit refresh requests
checkRateLimit($pdo, 'api');

$input = json_decode(file_get_contents('php://input'), true);

if (!isset($input['refresh_token'])) {
    http_response_code(400);
    echo json_encode(["error" => "Missing refresh token"]);
    exit;
}

$refreshToken = $input['refresh_token'];

try {
    // Decode refresh token
    $payload = JWT::decode($refreshToken, JWT_SECRET);

    if (!$payload || ($payload['type'] ?? '') !== 'refresh') {
        http_response_code(401);
        echo json_encode(["error" => "Invalid refresh token"]);
        exit;
    }

    // Check expiration
    if (($payload['exp'] ?? 0) < time()) {
        http_response_code(401);
        echo json_encode(["error" => "Refresh token expired"]);
        exit;
    }

    $userId = $payload['user_id'];

    // Verify token hash in database (optional extra security)
    $refreshHash = hash('sha256', $refreshToken);
    $stmt = $pdo->prepare("SELECT id, email, username, is_premium, subscription_plan, premium_until, refresh_token_hash FROM users WHERE id = ?");
    $stmt->execute([$userId]);
    $user = $stmt->fetch();

    if (!$user) {
        http_response_code(401);
        echo json_encode(["error" => "User not found"]);
        exit;
    }

    // Optional: Verify refresh token hash matches
    if (!empty($user['refresh_token_hash']) && $user['refresh_token_hash'] !== $refreshHash) {
        http_response_code(401);
        echo json_encode(["error" => "Invalid refresh token"]);
        exit;
    }

    // Generate new access token
    $accessPayload = [
        'user_id' => $user['id'],
        'email' => $user['email'],
        'type' => 'access',
        'exp' => time() + JWT_EXPIRY
    ];
    $accessToken = JWT::encode($accessPayload, JWT_SECRET);

    unset($user['refresh_token_hash']);

    http_response_code(200);
    echo json_encode([
        "token" => $accessToken,
        "expires_in" => JWT_EXPIRY,
        "user" => $user
    ]);

} catch (Exception $e) {
    http_response_code(401);
    echo json_encode(["error" => "Invalid token"]);
}
