<?php
// Khedut Hisab - Database Configuration
define('DB_HOST', 'localhost');
define('DB_NAME', 'loadmarx_Kheduthisab');
define('DB_USER', 'loadmarx_Abhi');
define('DB_PASS', 'Abhi@6312');

function get_db_connection() {
    try {
        $pdo = new PDO("mysql:host=" . DB_HOST . ";dbname=" . DB_NAME . ";charset=utf8mb4", DB_USER, DB_PASS);
        $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
        $pdo->setAttribute(PDO::ATTR_DEFAULT_FETCH_MODE, PDO::FETCH_ASSOC);
        return $pdo;
    } catch (PDOException $e) {
        http_response_code(500);
        die(json_encode(["error" => "Database connection failed. Please check cPanel database settings.", "success" => false]));
    }
}
?>