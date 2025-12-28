<?php
/**
 * Coach Authentication Check
 * Include at the top of all coach pages
 */

session_start();

if (!isset($_SESSION['coach_id'])) {
    header('Location: index.php');
    exit;
}

// Regenerate session periodically for security
if (!isset($_SESSION['last_regenerate']) || time() - $_SESSION['last_regenerate'] > 300) {
    session_regenerate_id(true);
    $_SESSION['last_regenerate'] = time();
}

// Include CSRF for forms
require_once '../includes/csrf.php';
