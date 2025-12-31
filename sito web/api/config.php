<?php
/**
 * Point Fight - Secure Configuration
 * Loads sensitive data from PHP config file (secure) or .env (legacy)
 */

ini_set('display_errors', 0);
error_reporting(0);

// FIRST: Try to load from env.config.php (SECURE - PHP files cannot be downloaded)
$configFile = __DIR__ . '/../env.config.php';
if (file_exists($configFile)) {
    require_once $configFile;
}

// FALLBACK: Load from .env file (INSECURE on shared hosting - delete this file!)
$envFile = __DIR__ . '/../.env';
if (!defined('DB_HOST') && file_exists($envFile)) {
    $lines = file($envFile, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
    foreach ($lines as $line) {
        if (strpos(trim($line), '#') === 0)
            continue;
        if (strpos($line, '=') !== false) {
            list($key, $value) = explode('=', $line, 2);
            $_ENV[trim($key)] = trim($value);
            putenv(trim($key) . '=' . trim($value));
        }
    }
}

// Database Configuration
$db_host = defined('DB_HOST') ? DB_HOST : (getenv('DB_HOST') ?: $_ENV['DB_HOST'] ?? 'localhost');
$db_name = defined('DB_NAME') ? DB_NAME : (getenv('DB_NAME') ?: $_ENV['DB_NAME'] ?? '');
$db_user = defined('DB_USER') ? DB_USER : (getenv('DB_USER') ?: $_ENV['DB_USER'] ?? '');
$db_pass = defined('DB_PASS') ? DB_PASS : (getenv('DB_PASS') ?: $_ENV['DB_PASS'] ?? '');

// JWT Secret
if (!defined('JWT_SECRET')) {
    define('JWT_SECRET', getenv('JWT_SECRET') ?: $_ENV['JWT_SECRET'] ?? 'fallback-secret-change-me');
}

// Admin Setup Secret
if (!defined('ADMIN_SETUP_SECRET')) {
    define('ADMIN_SETUP_SECRET', getenv('ADMIN_SETUP_SECRET') ?: $_ENV['ADMIN_SETUP_SECRET'] ?? '');
}

// JWT Expiry (7 days)
define('JWT_EXPIRY', 7 * 24 * 60 * 60);

// Refresh token expiry (30 days)
define('REFRESH_TOKEN_EXPIRY', 30 * 24 * 60 * 60);

// Database Connection
$pdo = null;
try {
    $pdo = new PDO(
        "mysql:host=$db_host;dbname=$db_name;charset=utf8mb4",
        $db_user,
        $db_pass,
        [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false
        ]
    );
} catch (PDOException $e) {
    $pdo = null;
}

// CORS Headers for API
if (strpos($_SERVER['REQUEST_URI'], '/api/') !== false) {
    $allowedOriginsStr = defined('ALLOWED_ORIGINS') ? ALLOWED_ORIGINS : (getenv('ALLOWED_ORIGINS') ?: $_ENV['ALLOWED_ORIGINS'] ?? '*');
    $allowedOrigins = explode(',', $allowedOriginsStr);

    $origin = $_SERVER['HTTP_ORIGIN'] ?? '';

    if (in_array($origin, $allowedOrigins) || $allowedOriginsStr === '*') {
        header("Access-Control-Allow-Origin: " . ($origin ?: '*'));
    } else {
        header("Access-Control-Allow-Origin: " . $allowedOrigins[0]);
    }

    header("Content-Type: application/json; charset=UTF-8");
    header("Access-Control-Allow-Methods: POST, GET, OPTIONS, PUT, DELETE");
    header("Access-Control-Allow-Headers: Content-Type, Authorization, X-Requested-With");
    header("Access-Control-Allow-Credentials: true");
    header("X-Content-Type-Options: nosniff");
    header("X-Frame-Options: DENY");
    header("X-XSS-Protection: 1; mode=block");

    if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
        http_response_code(200);
        exit();
    }

    if ($pdo === null) {
        http_response_code(500);
        echo json_encode(["error" => "Database connection failed"]);
        exit();
    }
}

/**
 * Helper function to get client IP
 */
function getClientIP()
{
    $headers = ['HTTP_CF_CONNECTING_IP', 'HTTP_X_FORWARDED_FOR', 'HTTP_X_REAL_IP', 'REMOTE_ADDR'];
    foreach ($headers as $header) {
        if (!empty($_SERVER[$header])) {
            $ips = explode(',', $_SERVER[$header]);
            return trim($ips[0]);
        }
    }
    return '0.0.0.0';
}