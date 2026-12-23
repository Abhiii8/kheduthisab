<?php
require 'mailer.php';

$testEmail = $_GET['email'] ?? 'support@kheduthisab.arcenix.xyz';

echo "<pre>";
try {
    $mailer = new Mailer();
    $res = $mailer->sendWelcomeEmail($testEmail, 'Test User');

    if ($res) {
        echo "<h2>✅ Success!</h2><p>Welcome email successfully sent to <b>$testEmail</b>.</p>";
    } else {
        echo "<h2>❌ Failed (Mailer returned false)</h2>";
    }
} catch (Throwable $e) {
    echo "<h2>❌ Exception Caught!</h2>";
    echo "Message: " . $e->getMessage() . "\n";
    echo "File: " . $e->getFile() . "\n";
    echo "Line: " . $e->getLine() . "\n";
}
echo "</pre>";
