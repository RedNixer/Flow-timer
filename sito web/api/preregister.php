<?php
ini_set('display_errors', 0);
error_reporting(0);

require_once __DIR__ . '/includes/validation.php';

header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(['success' => false, 'error' => 'Method not allowed']);
    exit();
}

// ==========================================
// RATE LIMITING (3 requests per hour per IP)
// ==========================================
$ip = $_SERVER['REMOTE_ADDR'] ?? 'unknown';
$rateLimitFile = sys_get_temp_dir() . '/preregister_ratelimit_' . md5($ip) . '.json';
$maxRequests = 3;
$timeWindow = 3600; // 1 hour in seconds

$rateData = [];
if (file_exists($rateLimitFile)) {
    $rateData = json_decode(file_get_contents($rateLimitFile), true) ?? [];
}

// Clean old entries
$now = time();
$rateData = array_filter($rateData, function ($timestamp) use ($now, $timeWindow) {
    return ($now - $timestamp) < $timeWindow;
});

// Check rate limit
if (count($rateData) >= $maxRequests) {
    http_response_code(429);
    echo json_encode([
        'success' => false,
        'error' => 'Troppe richieste. Riprova tra un\'ora.',
        'retry_after' => 3600
    ]);
    exit();
}

// Add current request
$rateData[] = $now;
file_put_contents($rateLimitFile, json_encode($rateData));

// ==========================================
// TELEGRAM CONFIGURATION
// ==========================================
$BOT_TOKEN = '8546484793:AAGe15eVlEjk3yzzr4WDtsz-EaaqcBIpoTE';
$CHAT_ID = '7775010013';

$data = json_decode(file_get_contents('php://input'), true);
if (!$data) {
    $data = $_POST;
}

if (empty($data['email'])) {
    http_response_code(400);
    echo json_encode(['success' => false, 'error' => 'Email richiesta']);
    exit();
}

$email = filter_var($data['email'], FILTER_VALIDATE_EMAIL);
if (!$email) {
    http_response_code(400);
    echo json_encode(['success' => false, 'error' => 'Email non valida']);
    exit();
}

$date = date('d/m/Y H:i:s');

// Validate phone number using InputValidator
$phoneValidation = InputValidator::validatePhone($data['phone'] ?? '');
$phone = $phoneValidation['sanitized'];

// Create Telegram message
$message = "🚀 *NUOVA PRE-REGISTRAZIONE*\n\n";
$message .= "━━━━━━━━━━━━━━━━━━━━\n";
$message .= "📧 *Email:* `$email`\n";
if (!empty($phone)) {
    $message .= "📱 *Telefono:* `$phone`\n";
}
$message .= "🕐 *Data:* $date\n";
$message .= "🌐 *IP:* $ip\n";
$message .= "━━━━━━━━━━━━━━━━━━━━\n\n";
$message .= "🎁 3 mesi gratis + giveaway \$50\n";
$message .= "📱 Point Fight Trainer";

// Send to Telegram
$telegramUrl = "https://api.telegram.org/bot$BOT_TOKEN/sendMessage";

$ch = curl_init();
curl_setopt($ch, CURLOPT_URL, $telegramUrl);
curl_setopt($ch, CURLOPT_POST, true);
curl_setopt($ch, CURLOPT_POSTFIELDS, http_build_query([
    'chat_id' => $CHAT_ID,
    'text' => $message,
    'parse_mode' => 'Markdown'
]));
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, false);
curl_setopt($ch, CURLOPT_TIMEOUT, 10);

$response = curl_exec($ch);
$httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
curl_close($ch);

$telegramResponse = json_decode($response, true);

if ($httpCode === 200 && isset($telegramResponse['ok']) && $telegramResponse['ok']) {
    echo json_encode([
        'success' => true,
        'message' => 'Pre-registrazione completata!'
    ]);
} else {
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'error' => 'Errore invio. Riprova.'
    ]);
}
