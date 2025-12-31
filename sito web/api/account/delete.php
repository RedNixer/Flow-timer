<?php
/**
 * Delete Account with OTP Verification
 * Requires valid OTP code to delete account
 */
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: DELETE, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

require_once __DIR__ . '/../config.php';
require_once __DIR__ . '/../../includes/jwt.php';

// Accept DELETE or POST (for compatibility with some clients)
if ($_SERVER['REQUEST_METHOD'] !== 'DELETE' && $_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(['error' => 'Method not allowed']);
    exit();
}

// Get auth token
$headers = getallheaders();
$authHeader = $headers['Authorization'] ?? '';

if (!preg_match('/Bearer\s+(.*)$/i', $authHeader, $matches)) {
    http_response_code(401);
    echo json_encode(['error' => 'Token non fornito']);
    exit();
}

$token = $matches[1];

// Get OTP from request body
$input = json_decode(file_get_contents('php://input'), true);
$otp = $input['otp'] ?? '';

if (empty($otp) || strlen($otp) !== 6) {
    http_response_code(400);
    echo json_encode(['error' => 'Codice OTP non valido. Deve essere di 6 cifre.']);
    exit();
}

try {
    // Verify JWT token
    $decoded = JWT::decode($token, JWT_SECRET);
    if (!$decoded) {
        http_response_code(401);
        echo json_encode(['error' => 'Token non valido']);
        exit();
    }
    $userId = $decoded['user_id'];

    // Verify OTP
    $stmt = $pdo->prepare("SELECT * FROM delete_otp WHERE user_id = ? AND otp_code = ? AND used = 0 AND expires_at > NOW()");
    $stmt->execute([$userId, $otp]);
    $otpRecord = $stmt->fetch();

    if (!$otpRecord) {
        http_response_code(400);
        echo json_encode(['error' => 'Codice OTP non valido o scaduto. Richiedi un nuovo codice.']);
        exit();
    }

    // Mark OTP as used
    $stmt = $pdo->prepare("UPDATE delete_otp SET used = 1 WHERE id = ?");
    $stmt->execute([$otpRecord['id']]);

    // Begin transaction for account deletion
    $pdo->beginTransaction();

    try {
        // Delete all user's workout stats
        $stmt = $pdo->prepare("DELETE FROM workout_stats WHERE user_id = ?");
        $stmt->execute([$userId]);

        // Delete all user's purchases
        $stmt = $pdo->prepare("DELETE FROM purchases WHERE user_id = ?");
        $stmt->execute([$userId]);

        // Delete all OTP records for this user
        $stmt = $pdo->prepare("DELETE FROM delete_otp WHERE user_id = ?");
        $stmt->execute([$userId]);

        // Delete user from team if present
        $stmt = $pdo->prepare("UPDATE users SET team_id = NULL WHERE id = ?");
        $stmt->execute([$userId]);

        // Finally, delete the user
        $stmt = $pdo->prepare("DELETE FROM users WHERE id = ?");
        $stmt->execute([$userId]);
        $affected = $stmt->rowCount();

        if ($affected === 0) {
            throw new Exception('Utente non trovato');
        }

        // Commit transaction
        $pdo->commit();

        http_response_code(200);
        echo json_encode([
            'success' => true,
            'message' => 'Account eliminato con successo'
        ]);

    } catch (Exception $e) {
        $pdo->rollBack();
        throw $e;
    }

} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(['error' => 'Errore durante l\'eliminazione: ' . $e->getMessage()]);
}
