<?php
/**
 * Admin Authentication Check
 * Include this at the top of all admin pages
 */

session_start();

if (!isset($_SESSION['admin_logged_in']) || $_SESSION['admin_logged_in'] !== true) {
    header('Location: index.php');
    exit;
}

// Regenerate session periodically for security
if (!isset($_SESSION['last_regenerate']) || time() - $_SESSION['last_regenerate'] > 300) {
    session_regenerate_id(true);
    $_SESSION['last_regenerate'] = time();
}