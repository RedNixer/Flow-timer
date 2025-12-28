<?php
/**
 * Forgot Password API
 * Generates reset code and sends email
 */

ini_set('display_errors', 0);
error_reporting(0);

require_once '../config.php';
require_once '../middleware/rate_limit.php';
require_once '../../includes/email.php';

header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(["error" => "Method not allowed"]);
    exit;
}

// Rate limit: max 3 requests per hour per email
checkRateLimit($pdo, 'api');

$input = json_decode(file_get_contents('php://input'), true);
$email = filter_var($input['email'] ?? '', FILTER_VALIDATE_EMAIL);
$userType = $input['user_type'] ?? 'user'; // user, admin, coach

if (!$email) {
    http_response_code(400);
    echo json_encode(["error" => "Email non valida"]);
    exit;
}

// Security: Always return success to prevent email enumeration
$successResponse = function () {
    echo json_encode([
        "success" => true,
        "message" => "Se l'email esiste, riceverai un codice di reset."
    ]);
    exit;
};

try {
    // Check if user exists based on type
    $user = null;

    if ($userType === 'admin') {
        $stmt = $pdo->prepare("SELECT id, username as name FROM admins WHERE email = ? OR username = ?");
        $stmt->execute([$email, $email]);
        $user = $stmt->fetch();
    } elseif ($userType === 'coach') {
        $stmt = $pdo->prepare("SELECT id, name FROM coaches WHERE email = ?");
        $stmt->execute([$email]);
        $user = $stmt->fetch();
    } else {
        $stmt = $pdo->prepare("SELECT id, username as name FROM users WHERE email = ?");
        $stmt->execute([$email]);
        $user = $stmt->fetch();
    }

    if (!$user) {
        // Don't reveal if email exists
        $successResponse();
    }

    // Generate 6-digit code
    $code = str_pad(random_int(0, 999999), 6, '0', STR_PAD_LEFT);

    // Hash the code for storage
    $tokenHash = hash('sha256', $code);

    // Invalidate any existing tokens
    $stmt = $pdo->prepare("UPDATE password_resets SET used = TRUE WHERE email = ? AND user_type = ?");
    $stmt->execute([$email, $userType]);

    // Store new token (expires in 1 hour)
    $stmt = $pdo->prepare("
        INSERT INTO password_resets (email, token, user_type, expires_at) 
        VALUES (?, ?, ?, DATE_ADD(NOW(), INTERVAL 1 HOUR))
    ");
    $stmt->execute([$email, $tokenHash, $userType]);

    // Send email
    $sent = sendPasswordResetEmail($email, $code, $user['name'] ?? null);

    if (!$sent) {
        // Log error but don't reveal to user
        error_log("Failed to send reset email to: $email");
    }

    $successResponse();

} catch (Exception $e) {
    error_log("Forgot password error: " . $e->getMessage());
    http_response_code(500);
    echo json_encode(["error" => "Errore del server"]);
}
