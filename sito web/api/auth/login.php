<?php
/**
 * Login API - Secure Version
 * With rate limiting and improved JWT handling
 */

ini_set('display_errors', 0);
error_reporting(0);

require_once '../config.php';
require_once '../middleware/rate_limit.php';
require_once '../../includes/jwt.php';
require_once '../../includes/validation.php';

if ($pdo === null) {
    http_response_code(500);
    echo json_encode(["error" => "Database connection failed"]);
    exit;
}

// Apply rate limiting for login attempts
checkRateLimit($pdo, 'login');

$input = json_decode(file_get_contents('php://input'), true);

if (!isset($input['email']) || !isset($input['password'])) {
    http_response_code(400);
    echo json_encode(["error" => "Missing email or password"]);
    exit;
}

$email = filter_var($input['email'], FILTER_VALIDATE_EMAIL);
if (!$email) {
    http_response_code(400);
    echo json_encode(["error" => "Invalid email format"]);
    exit;
}

$password = $input['password'];

// Prevent bcrypt DoS with extremely long passwords
if (strlen($password) > 128) {
    http_response_code(400);
    echo json_encode(["error" => "Invalid credentials"]);
    exit;
}

try {
    $stmt = $pdo->prepare("SELECT id, email, username, password_hash, is_premium, subscription_plan, premium_until, created_at FROM users WHERE email = ?");
    $stmt->execute([$email]);
    $user = $stmt->fetch();

    if (!$user || !password_verify($password, $user['password_hash'])) {
        http_response_code(401);
        echo json_encode(["error" => "Invalid credentials"]);
        exit;
    }

    // Reset rate limit on successful login
    $limiter = new RateLimiter($pdo);
    $limiter->reset('login');

    // Generate access token (short-lived)
    $accessPayload = [
        'user_id' => $user['id'],
        'email' => $user['email'],
        'type' => 'access',
        'exp' => time() + JWT_EXPIRY  // 7 days from config
    ];
    $accessToken = JWT::encode($accessPayload, JWT_SECRET);

    // Generate refresh token (long-lived)
    $refreshPayload = [
        'user_id' => $user['id'],
        'type' => 'refresh',
        'exp' => time() + REFRESH_TOKEN_EXPIRY  // 30 days
    ];
    $refreshToken = JWT::encode($refreshPayload, JWT_SECRET);

    // Store refresh token hash in database
    try {
        $refreshHash = hash('sha256', $refreshToken);
        $stmt = $pdo->prepare("UPDATE users SET refresh_token_hash = ?, last_login = NOW() WHERE id = ?");
        $stmt->execute([$refreshHash, $user['id']]);
    } catch (Exception $e) {
        // Column might not exist yet, continue anyway
    }

    unset($user['password_hash']);

    http_response_code(200);
    echo json_encode([
        "token" => $accessToken,
        "refresh_token" => $refreshToken,
        "expires_in" => JWT_EXPIRY,
        "user" => $user
    ]);
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(["error" => "Database error"]);
}