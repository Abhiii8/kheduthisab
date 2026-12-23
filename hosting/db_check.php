<?php
header("Content-Type: application/json");

$host = "localhost";
$db_name = "loadmarx_Kheduthisab";
$username = "loadmarx_Abhi";
$password = "Abhi@6312";

$report = ["step1_connection" => "testing", "step2_table_check" => "testing"];

try {
    $pdo = new PDO("mysql:host=$host;dbname=$db_name;charset=utf8mb4", $username, $password);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    $report["step1_connection"] = "SUCCESS";
    
    // Check if table exists
    try {
        $stmt = $pdo->query("SELECT 1 FROM users LIMIT 1");
        $report["step2_table_check"] = "SUCCESS (Table 'users' exists)";
    } catch (Exception $e) {
        $report["step2_table_check"] = "FAILED: Table 'users' not found. Please import schema.sql";
    }
    
} catch (PDOException $e) {
    $report["step1_connection"] = "FAILED: " . $e->getMessage();
}

echo json_encode($report, JSON_PRETTY_PRINT);
?>
