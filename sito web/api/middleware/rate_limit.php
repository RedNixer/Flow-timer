<?php
/**
 * Rate Limiting Middleware
 * Prevents brute force attacks and API abuse
 */

class RateLimiter
{
    private $pdo;
    private $ip;

    // Rate limit configurations
    private $limits = [
        'login' => ['max' => 5, 'window' => 300],      // 5 attempts per 5 minutes
        'register' => ['max' => 3, 'window' => 3600],  // 3 per hour
        'api' => ['max' => 100, 'window' => 60],       // 100 per minute
        'default' => ['max' => 60, 'window' => 60]     // 60 per minute
    ];

    public function __construct($pdo)
    {
        $this->pdo = $pdo;
        $this->ip = $this->getClientIP();
        $this->ensureTableExists();
    }

    private function getClientIP()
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

    private function ensureTableExists()
    {
        try {
            $this->pdo->exec("
                CREATE TABLE IF NOT EXISTS rate_limits (
                    id INT AUTO_INCREMENT PRIMARY KEY,
                    ip_address VARCHAR(45) NOT NULL,
                    action_type VARCHAR(50) NOT NULL,
                    attempts INT DEFAULT 1,
                    first_attempt TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                    last_attempt TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                    blocked_until TIMESTAMP NULL,
                    INDEX idx_ip_action (ip_address, action_type),
                    INDEX idx_blocked (blocked_until)
                )
            ");
        } catch (Exception $e) {
            // Table might already exist
        }
    }

    /**
     * Check if request is rate limited
     * @param string $action Action type (login, register, api, default)
     * @return array ['allowed' => bool, 'remaining' => int, 'reset' => int]
     */
    public function check($action = 'default')
    {
        $config = $this->limits[$action] ?? $this->limits['default'];
        $now = time();

        // Clean old entries
        $this->cleanup();

        try {
            // Get current rate limit record
            $stmt = $this->pdo->prepare("
                SELECT * FROM rate_limits 
                WHERE ip_address = ? AND action_type = ?
            ");
            $stmt->execute([$this->ip, $action]);
            $record = $stmt->fetch();

            // Check if blocked
            if ($record && $record['blocked_until']) {
                $blockedUntil = strtotime($record['blocked_until']);
                if ($now < $blockedUntil) {
                    return [
                        'allowed' => false,
                        'remaining' => 0,
                        'reset' => $blockedUntil - $now,
                        'message' => 'Troppi tentativi. Riprova tra ' . ceil(($blockedUntil - $now) / 60) . ' minuti.'
                    ];
                }
            }

            if (!$record) {
                // First request
                $stmt = $this->pdo->prepare("
                    INSERT INTO rate_limits (ip_address, action_type, attempts) 
                    VALUES (?, ?, 1)
                ");
                $stmt->execute([$this->ip, $action]);

                return [
                    'allowed' => true,
                    'remaining' => $config['max'] - 1,
                    'reset' => $config['window']
                ];
            }

            $firstAttempt = strtotime($record['first_attempt']);
            $windowEnd = $firstAttempt + $config['window'];

            // Window expired, reset
            if ($now > $windowEnd) {
                $stmt = $this->pdo->prepare("
                    UPDATE rate_limits 
                    SET attempts = 1, first_attempt = NOW(), blocked_until = NULL 
                    WHERE ip_address = ? AND action_type = ?
                ");
                $stmt->execute([$this->ip, $action]);

                return [
                    'allowed' => true,
                    'remaining' => $config['max'] - 1,
                    'reset' => $config['window']
                ];
            }

            // Check if over limit
            if ($record['attempts'] >= $config['max']) {
                // Block for extended period after too many attempts
                $blockDuration = min($config['window'] * 2, 3600); // Max 1 hour block
                $stmt = $this->pdo->prepare("
                    UPDATE rate_limits 
                    SET blocked_until = FROM_UNIXTIME(?) 
                    WHERE ip_address = ? AND action_type = ?
                ");
                $stmt->execute([$now + $blockDuration, $this->ip, $action]);

                return [
                    'allowed' => false,
                    'remaining' => 0,
                    'reset' => $windowEnd - $now,
                    'message' => 'Limite raggiunto. Riprova più tardi.'
                ];
            }

            // Increment counter
            $stmt = $this->pdo->prepare("
                UPDATE rate_limits 
                SET attempts = attempts + 1, last_attempt = NOW() 
                WHERE ip_address = ? AND action_type = ?
            ");
            $stmt->execute([$this->ip, $action]);

            return [
                'allowed' => true,
                'remaining' => $config['max'] - $record['attempts'] - 1,
                'reset' => $windowEnd - $now
            ];

        } catch (Exception $e) {
            // On error, allow request but log
            error_log("Rate limiter error: " . $e->getMessage());
            return ['allowed' => true, 'remaining' => 0, 'reset' => 0];
        }
    }

    /**
     * Reset rate limit for current IP and action
     */
    public function reset($action)
    {
        try {
            $stmt = $this->pdo->prepare("
                DELETE FROM rate_limits 
                WHERE ip_address = ? AND action_type = ?
            ");
            $stmt->execute([$this->ip, $action]);
        } catch (Exception $e) {
        }
    }

    /**
     * Cleanup old entries
     */
    private function cleanup()
    {
        try {
            $this->pdo->exec("
                DELETE FROM rate_limits 
                WHERE last_attempt < DATE_SUB(NOW(), INTERVAL 24 HOUR)
            ");
        } catch (Exception $e) {
        }
    }
}

/**
 * Quick helper function to check rate limit
 */
function checkRateLimit($pdo, $action = 'default')
{
    $limiter = new RateLimiter($pdo);
    $result = $limiter->check($action);

    if (!$result['allowed']) {
        http_response_code(429);
        header('Retry-After: ' . $result['reset']);
        echo json_encode([
            'error' => $result['message'] ?? 'Rate limit exceeded',
            'retry_after' => $result['reset']
        ]);
        exit;
    }

    return $result;
}
