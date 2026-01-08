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

$BOT_TOKEN = '8546484793:AAGe15eVlEjk3yzzr4WDtsz-EaaqcBIpoTE';
$CHAT_ID = '7775010013';

$data = json_decode(file_get_contents('php://input'), true);
if (!$data) {
    $data = $_POST;
}

if (empty($data['suggestion'])) {
    http_response_code(400);
    echo json_encode(['success' => false, 'error' => 'Suggestion is required']);
    exit();
}

// Validate suggestion length (max 5000 chars)
if (strlen($data['suggestion']) > 5000) {
    http_response_code(400);
    echo json_encode(['success' => false, 'error' => 'Messaggio troppo lungo (max 5000 caratteri)']);
    exit();
}

// Sanitize and validate inputs
$name = htmlspecialchars(InputValidator::sanitizeString($data['name'] ?? 'Anonymous', 100));

// Validate email if provided
$email = $data['email'] ?? '';
if (!empty($email)) {
    $emailValidation = InputValidator::validateEmail($email);
    $email = $emailValidation['valid'] ? htmlspecialchars($emailValidation['sanitized']) : 'Formato non valido';
} else {
    $email = 'Non fornita';
}

// Validate category against whitelist
$allowedCategories = ['feature', 'improvement', 'bug', 'other'];
$category = InputValidator::validateCategory($data['category'] ?? '', $allowedCategories, 'other');

$suggestion = htmlspecialchars(InputValidator::sanitizeString($data['suggestion'], 5000));
$date = date('d/m/Y H:i:s');

$categoryEmoji = [
    'feature' => '💡',
    'improvement' => '🔧',
    'bug' => '🐛',
    'other' => '💬'
];

$emoji = $categoryEmoji[$category] ?? '💬';

$message = "📬 *NUOVO FEEDBACK - Point Fight*\n\n";
$message .= "━━━━━━━━━━━━━━━━━━━━\n";
$message .= "$emoji *Categoria:* " . ucfirst($category) . "\n";
$message .= "👤 *Nome:* $name\n";
$message .= "📧 *Email:* $email\n";
$message .= "🕐 *Data:* $date\n";
$message .= "━━━━━━━━━━━━━━━━━━━━\n\n";
$message .= "📝 *Messaggio:*\n$suggestion";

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

$response = curl_exec($ch);
$httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
curl_close($ch);

$telegramResponse = json_decode($response, true);

if ($httpCode === 200 && isset($telegramResponse['ok']) && $telegramResponse['ok']) {
    echo json_encode([
        'success' => true,
        'message' => 'Feedback sent successfully!'
    ]);
} else {
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'error' => 'Failed to send feedback'
    ]);
}