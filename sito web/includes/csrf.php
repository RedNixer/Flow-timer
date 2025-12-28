<?php
/**
 * CSRF Protection Helper
 * Generates and validates CSRF tokens for forms
 */

class CSRF
{
    private static $tokenName = 'csrf_token';
    private static $tokenExpiry = 3600; // 1 hour

    /**
     * Initialize session if not started
     */
    private static function ensureSession()
    {
        if (session_status() === PHP_SESSION_NONE) {
            session_set_cookie_params([
                'lifetime' => 0,
                'path' => '/',
                'secure' => true,
                'httponly' => true,
                'samesite' => 'Strict'
            ]);
            session_start();
        }
    }

    /**
     * Generate a new CSRF token
     */
    public static function generateToken()
    {
        self::ensureSession();

        $token = bin2hex(random_bytes(32));
        $_SESSION[self::$tokenName] = [
            'token' => $token,
            'expires' => time() + self::$tokenExpiry
        ];

        return $token;
    }

    /**
     * Get current token or generate new one
     */
    public static function getToken()
    {
        self::ensureSession();

        if (isset($_SESSION[self::$tokenName])) {
            $data = $_SESSION[self::$tokenName];
            if ($data['expires'] > time()) {
                return $data['token'];
            }
        }

        return self::generateToken();
    }

    /**
     * Validate CSRF token from request
     */
    public static function validate($token = null)
    {
        self::ensureSession();

        if ($token === null) {
            $token = $_POST[self::$tokenName] ?? $_SERVER['HTTP_X_CSRF_TOKEN'] ?? '';
        }

        if (empty($token)) {
            return false;
        }

        if (!isset($_SESSION[self::$tokenName])) {
            return false;
        }

        $data = $_SESSION[self::$tokenName];

        // Check expiry
        if ($data['expires'] < time()) {
            unset($_SESSION[self::$tokenName]);
            return false;
        }

        // Constant-time comparison to prevent timing attacks
        return hash_equals($data['token'], $token);
    }

    /**
     * Generate hidden input field for forms
     */
    public static function inputField()
    {
        $token = self::getToken();
        return '<input type="hidden" name="' . self::$tokenName . '" value="' . htmlspecialchars($token) . '">';
    }

    /**
     * Get meta tag for AJAX requests
     */
    public static function metaTag()
    {
        $token = self::getToken();
        return '<meta name="csrf-token" content="' . htmlspecialchars($token) . '">';
    }

    /**
     * Validate and exit if invalid
     */
    public static function check()
    {
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            if (!self::validate()) {
                http_response_code(403);
                die('CSRF token validation failed. Please refresh the page and try again.');
            }
        }
    }
}

/**
 * Quick helper functions
 */
function csrf_field()
{
    return CSRF::inputField();
}

function csrf_token()
{
    return CSRF::getToken();
}

function csrf_check()
{
    CSRF::check();
}
