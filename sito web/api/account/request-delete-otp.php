<?php
/**
 * Request OTP for Account Deletion
 * Sends a 6-digit code to user's email before allowing account deletion
 */
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

require_once __DIR__ . '/../config.php';
require_once __DIR__ . '/../../includes/jwt.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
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

try {
    // Verify JWT token
    $decoded = JWT::decode($token, JWT_SECRET);
    if (!$decoded) {
        http_response_code(401);
        echo json_encode(['error' => 'Token non valido']);
        exit();
    }
    $userId = $decoded['user_id'];

    // Get user email
    $stmt = $pdo->prepare("SELECT email, username FROM users WHERE id = ?");
    $stmt->execute([$userId]);
    $user = $stmt->fetch();

    if (!$user) {
        http_response_code(404);
        echo json_encode(['error' => 'Utente non trovato']);
        exit();
    }

    // Generate 6-digit OTP
    $otp = str_pad(random_int(0, 999999), 6, '0', STR_PAD_LEFT);
    $expiry = date('Y-m-d H:i:s', strtotime('+15 minutes'));

    // Check if table exists, create if not
    $pdo->exec("CREATE TABLE IF NOT EXISTS delete_otp (
        id INT AUTO_INCREMENT PRIMARY KEY,
        user_id INT NOT NULL,
        otp_code VARCHAR(6) NOT NULL,
        expires_at DATETIME NOT NULL,
        used TINYINT(1) DEFAULT 0,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
    )");

    // Delete any existing OTP for this user
    $stmt = $pdo->prepare("DELETE FROM delete_otp WHERE user_id = ?");
    $stmt->execute([$userId]);

    // Insert new OTP
    $stmt = $pdo->prepare("INSERT INTO delete_otp (user_id, otp_code, expires_at) VALUES (?, ?, ?)");
    $stmt->execute([$userId, $otp, $expiry]);

    // Send email with OTP
    $to = $user['email'];
    $subject = "FLOW Timer - Codice di Verifica Eliminazione Account";
    $message = "
    <html>
    <head>
        <style>
            body { font-family: Arial, sans-serif; background-color: #0D0D0D; color: #ffffff; padding: 20px; }
            .container { max-width: 500px; margin: 0 auto; background: #1A1A2E; border-radius: 15px; padding: 30px; }
            .logo { text-align: center; font-size: 24px; color: #FF6B35; margin-bottom: 20px; }
            .otp-code { font-size: 36px; font-weight: bold; text-align: center; color: #FF6B35; 
                        background: rgba(255,107,53,0.1); padding: 20px; border-radius: 10px; 
                        letter-spacing: 8px; margin: 20px 0; }
            .warning { background: rgba(255,68,68,0.2); border: 1px solid #FF4444; 
                       padding: 15px; border-radius: 8px; margin-top: 20px; }
            .footer { text-align: center; color: #888; font-size: 12px; margin-top: 30px; }
        </style>
    </head>
    <body>
        <div class='container'>
            <div class='logo'>🔥 FLOW Timer</div>
            <p>Ciao " . htmlspecialchars($user['username']) . ",</p>
            <p>Hai richiesto l'eliminazione del tuo account. Usa questo codice per confermare:</p>
            <div class='otp-code'>" . $otp . "</div>
            <p>Il codice scade tra <strong>15 minuti</strong>.</p>
            <div class='warning'>
                <strong>⚠️ Attenzione:</strong> Se non hai richiesto l'eliminazione dell'account, ignora questa email e cambia la tua password.
            </div>
            <div class='footer'>
                <p>FLOW Timer - Il Timer per Point Fighting</p>
            </div>
        </div>
    </body>
    </html>
    ";

    $headers_email = "MIME-Version: 1.0\r\n";
    $headers_email .= "Content-type: text/html; charset=UTF-8\r\n";
    $headers_email .= "From: FLOW Timer <noreply@timerinfo.it>\r\n";

    $mailSent = mail($to, $subject, $message, $headers_email);

    if ($mailSent) {
        // Mask email for response
        $emailParts = explode('@', $user['email']);
        $maskedEmail = substr($emailParts[0], 0, 2) . '****@' . $emailParts[1];

        http_response_code(200);
        echo json_encode([
            'success' => true,
            'message' => 'Codice OTP inviato',
            'email' => $maskedEmail,
            'expires_in' => 900 // 15 minutes in seconds
        ]);
    } else {
        http_response_code(500);
        echo json_encode(['error' => 'Impossibile inviare l\'email. Riprova.']);
    }

} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(['error' => 'Errore: ' . $e->getMessage()]);
}
