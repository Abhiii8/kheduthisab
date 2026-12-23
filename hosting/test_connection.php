<?php
header("Content-Type: application/json");
echo json_encode([
    "status" => "online",
    "message" => "Server is reaching PHP correctly",
    "time" => date('Y-m-d H:i:s')
]);
?>
