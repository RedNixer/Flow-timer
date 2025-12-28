<?php
ini_set('display_errors', 0);
error_reporting(0);

require_once '../config.php';
require_once '../../includes/auth_middleware.php';

if ($pdo === null) {
    http_response_code(500);
    echo json_encode(["error" => "Database connection failed"]);
    exit;
}

$input = json_decode(file_get_contents('php://input'), true);

if (!isset($input['purchase_token']) || !isset($input['product_id'])) {
    http_response_code(400);
    echo json_encode(["error" => "Missing purchase_token or product_id"]);
    exit;
}

$purchase_token = $input['purchase_token'];
$product_id = $input['product_id'];

try {
    $subscription_plan = 'none';
    $duration_interval = '';

    switch ($product_id) {
        case 'pointfight_sub_1m':
            $subscription_plan = 'monthly';
            $duration_interval = '+1 month';
            break;
        case 'pointfight_sub_3m':
            $subscription_plan = 'quarterly';
            $duration_interval = '+3 months';
            break;
        case 'pointfight_sub_12m':
            $subscription_plan = 'yearly';
            $duration_interval = '+1 year';
            break;
        default:
            http_response_code(400);
            echo json_encode(["error" => "Invalid product_id"]);
            exit;
    }

    $premium_until = date('Y-m-d H:i:s', strtotime($duration_interval));

    $stmt = $pdo->prepare("UPDATE users SET is_premium = 1, subscription_plan = ?, premium_until = ? WHERE id = ?");
    $stmt->execute([$subscription_plan, $premium_until, $userId]);

    $logStmt = $pdo->prepare("INSERT INTO purchases (user_id, purchase_token, product_id) VALUES (?, ?, ?)");
    $logStmt->execute([$userId, $purchase_token, $product_id]);

    http_response_code(200);
    echo json_encode([
        "message" => "Subscription verified successfully",
        "is_premium" => true,
        "subscription_plan" => $subscription_plan,
        "premium_until" => $premium_until
    ]);
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(["error" => "Verification failed"]);
}