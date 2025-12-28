<?php
ini_set('display_errors', 0);
error_reporting(0);

require_once __DIR__ . '/jwt.php';

function getAuthToken()
{
    $headers = [];

    if (function_exists('apache_request_headers')) {
        $headers = apache_request_headers();
    } else {
        foreach ($_SERVER as $key => $value) {
            if (substr($key, 0, 5) == 'HTTP_') {
                $headerName = str_replace(' ', '-', ucwords(strtolower(str_replace('_', ' ', substr($key, 5)))));
                $headers[$headerName] = $value;
            }
        }
    }

    if (isset($headers['Authorization'])) {
        if (preg_match('/Bearer\s+(.*)$/i', $headers['Authorization'], $matches)) {
            return $matches[1];
        }
    }
    return null;
}

$token = getAuthToken();
if (!$token) {
    http_response_code(401);
    echo json_encode(["error" => "Missing authorization header"]);
    exit;
}

$decoded = JWT::decode($token, JWT_SECRET);
if (!$decoded || !isset($decoded['user_id'])) {
    http_response_code(401);
    echo json_encode(["error" => "Invalid or expired token"]);
    exit;
}

$userId = $decoded['user_id'];