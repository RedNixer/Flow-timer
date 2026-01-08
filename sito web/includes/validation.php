<?php
/**
 * Input Validation Utility Class
 * Centralized validation for all API endpoints
 */

class InputValidator
{
    /**
     * Sanitize and truncate a string
     * @param mixed $input Input to sanitize
     * @param int $maxLength Maximum length
     * @param int $minLength Minimum length (0 = no minimum)
     * @return string Sanitized string
     */
    public static function sanitizeString($input, $maxLength = 255, $minLength = 0)
    {
        if (!is_string($input)) {
            $input = '';
        }
        $input = trim($input);
        if (strlen($input) > $maxLength) {
            $input = substr($input, 0, $maxLength);
        }
        return $input;
    }

    /**
     * Validate username (alphanumeric + underscore only)
     * @param string $username Username to validate
     * @param int $minLen Minimum length (default 3)
     * @param int $maxLen Maximum length (default 50)
     * @return array ['valid' => bool, 'error' => string|null, 'sanitized' => string]
     */
    public static function validateUsername($username, $minLen = 3, $maxLen = 50)
    {
        $username = trim($username);
        
        if (strlen($username) < $minLen) {
            return [
                'valid' => false,
                'error' => "Username deve avere almeno $minLen caratteri",
                'sanitized' => $username
            ];
        }
        
        if (strlen($username) > $maxLen) {
            return [
                'valid' => false,
                'error' => "Username non può superare $maxLen caratteri",
                'sanitized' => $username
            ];
        }
        
        // Only alphanumeric and underscore allowed
        if (!preg_match('/^[a-zA-Z0-9_]+$/', $username)) {
            return [
                'valid' => false,
                'error' => 'Username può contenere solo lettere, numeri e underscore',
                'sanitized' => $username
            ];
        }
        
        return [
            'valid' => true,
            'error' => null,
            'sanitized' => $username
        ];
    }

    /**
     * Validate password with requirements:
     * - Minimum length
     * - Maximum length
     * - At least 1 uppercase letter
     * - At least 1 number
     * 
     * @param string $password Password to validate
     * @param int $minLen Minimum length (default 6)
     * @param int $maxLen Maximum length (default 128)
     * @return array ['valid' => bool, 'error' => string|null]
     */
    public static function validatePassword($password, $minLen = 6, $maxLen = 128)
    {
        if (strlen($password) < $minLen) {
            return [
                'valid' => false,
                'error' => "La password deve avere almeno $minLen caratteri"
            ];
        }
        
        if (strlen($password) > $maxLen) {
            return [
                'valid' => false,
                'error' => "La password non può superare $maxLen caratteri"
            ];
        }
        
        // At least one uppercase letter
        if (!preg_match('/[A-Z]/', $password)) {
            return [
                'valid' => false,
                'error' => 'La password deve contenere almeno una lettera maiuscola'
            ];
        }
        
        // At least one number
        if (!preg_match('/[0-9]/', $password)) {
            return [
                'valid' => false,
                'error' => 'La password deve contenere almeno un numero'
            ];
        }
        
        return [
            'valid' => true,
            'error' => null
        ];
    }

    /**
     * Validate integer within a range
     * @param mixed $value Value to validate
     * @param int|null $min Minimum value (null = no minimum)
     * @param int|null $max Maximum value (null = no maximum)
     * @return int Clamped integer value
     */
    public static function validateInt($value, $min = null, $max = null)
    {
        $value = (int) $value;
        
        if ($min !== null && $value < $min) {
            $value = $min;
        }
        
        if ($max !== null && $value > $max) {
            $value = $max;
        }
        
        return $value;
    }

    /**
     * Validate phone number (optional field)
     * @param string $phone Phone number to validate
     * @return array ['valid' => bool, 'sanitized' => string]
     */
    public static function validatePhone($phone)
    {
        if (empty($phone)) {
            return ['valid' => true, 'sanitized' => ''];
        }
        
        // Remove all non-digit characters except + at start
        $sanitized = preg_replace('/[^\d+]/', '', $phone);
        
        // Keep + only at the start
        if (strpos($sanitized, '+') !== false && strpos($sanitized, '+') !== 0) {
            $sanitized = str_replace('+', '', $sanitized);
        }
        
        // Validate length (8-20 digits)
        $digitsOnly = preg_replace('/\D/', '', $sanitized);
        if (strlen($digitsOnly) < 8 || strlen($digitsOnly) > 20) {
            return ['valid' => false, 'sanitized' => ''];
        }
        
        return ['valid' => true, 'sanitized' => $sanitized];
    }

    /**
     * Validate datetime string (ISO format)
     * @param string $datetime Datetime string to validate
     * @return string Valid datetime or current datetime if invalid
     */
    public static function validateDateTime($datetime)
    {
        if (empty($datetime)) {
            return date('Y-m-d H:i:s');
        }
        
        // Accept formats like: 2024-01-15 10:30:00 or 2024-01-15T10:30:00
        if (preg_match('/^\d{4}-\d{2}-\d{2}[ T]\d{2}:\d{2}:\d{2}/', $datetime)) {
            // Additional validation: check if it's a valid date
            $timestamp = strtotime($datetime);
            if ($timestamp !== false && $timestamp > 0) {
                return date('Y-m-d H:i:s', $timestamp);
            }
        }
        
        return date('Y-m-d H:i:s');
    }

    /**
     * Validate email format
     * @param string $email Email to validate
     * @return array ['valid' => bool, 'sanitized' => string|null]
     */
    public static function validateEmail($email)
    {
        $email = trim($email);
        $filtered = filter_var($email, FILTER_VALIDATE_EMAIL);
        
        if ($filtered === false) {
            return ['valid' => false, 'sanitized' => null];
        }
        
        // Additional length check (RFC 5321)
        if (strlen($filtered) > 254) {
            return ['valid' => false, 'sanitized' => null];
        }
        
        return ['valid' => true, 'sanitized' => $filtered];
    }

    /**
     * Validate category against whitelist
     * @param string $category Category to validate
     * @param array $allowed Allowed categories
     * @param string $default Default if not in whitelist
     * @return string Valid category or default
     */
    public static function validateCategory($category, $allowed, $default = 'other')
    {
        return in_array($category, $allowed) ? $category : $default;
    }
}
