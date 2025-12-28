<?php
/**
 * Reset Password API
 * Verifies code and updates password
 */

ini_set('display_errors', 0);
error_reporting(0);

require_once '../config.php';
require_once '../middleware/rate_limit.php';

header("Content-Type: application/json");

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(["error" => "Method not allowed"]);
    exit;
}

// Rate limit
checkRateLimit($pdo, 'login');

$input = json_decode(file_get_contents('php://input'), true);
$email = filter_var($input['email'] ?? '', FILTER_VALIDATE_EMAIL);
$code = $input['code'] ?? '';
$newPassword = $input['new_password'] ?? '';
$userType = $input['user_type'] ?? 'user';

// Validation
if (!$email || !$code || !$newPassword) {
    http_response_code(400);
    echo json_encode(["error" => "Email, codice e nuova password sono richiesti"]);
    exit;
}

if (strlen($newPassword) < 6) {
    http_response_code(400);
    echo json_encode(["error" => "La password deve avere almeno 6 caratteri"]);
    exit;
}

if (!preg_match('/^\d{6}$/', $code)) {
    http_response_code(400);
    echo json_encode(["error" => "Codice non valido"]);
    exit;
}

try {
    // Hash the code to compare
    $tokenHash = hash('sha256', $code);

    // Find valid token
    $stmt = $pdo->prepare("
        SELECT id FROM password_resets 
        WHERE email = ? 
        AND token = ? 
        AND user_type = ?
        AND used = FALSE 
        AND expires_at > NOW()
    ");
    $stmt->execute([$email, $tokenHash, $userType]);
    $reset = $stmt->fetch();

    if (!$reset) {
        http_response_code(400);
        echo json_encode(["error" => "Codice non valido o scaduto"]);
        exit;
    }

    // Hash new password
    $passwordHash = password_hash($newPassword, PASSWORD_BCRYPT);

    // Update password based on user type
    if ($userType === 'admin') {
        $stmt = $pdo->prepare("UPDATE admins SET password_hash = ? WHERE email = ? OR username = ?");
        $stmt->execute([$passwordHash, $email, $email]);
    } elseif ($userType === 'coach') {
        $stmt = $pdo->prepare("UPDATE coaches SET password_hash = ? WHERE email = ?");
        $stmt->execute([$passwordHash, $email]);
    } else {
        $stmt = $pdo->prepare("UPDATE users SET password_hash = ? WHERE email = ?");
        $stmt->execute([$passwordHash, $email]);
    }

    // Mark token as used
    $stmt = $pdo->prepare("UPDATE password_resets SET used = TRUE WHERE id = ?");
    $stmt->execute([$reset['id']]);

    // Reset rate limiter for this email
    $limiter = new RateLimiter($pdo);
    $limiter->reset('login');

    echo json_encode([
        "success" => true,
        "message" => "Password aggiornata con successo"
    ]);

} catch (Exception $e) {
    error_log("Reset password error: " . $e->getMessage());
    http_response_code(500);
    echo json_encode(["error" => "Errore del server"]);
}
