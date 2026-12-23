<?php
require 'vendor/autoload.php';

use PHPMailer\PHPMailer\PHPMailer;
use PHPMailer\PHPMailer\Exception;

class Mailer {
    private $mail;

    public function __construct() {
        $this->mail = new PHPMailer(true);
        // Server settings
        $this->mail->isSMTP();
        $this->mail->Host       = 'kheduthisab.arcenix.xyz';
        $this->mail->SMTPAuth   = true;
        $this->mail->Username   = 'support@kheduthisab.arcenix.xyz';
        $this->mail->Password   = 'Abhi@6312';
        $this->mail->SMTPSecure = PHPMailer::ENCRYPTION_SMTPS; // SSL/TLS
        $this->mail->Port       = 465;
        
        $this->mail->SMTPDebug = 0; // Turn off debug to prevent JSON corruption
        $this->mail->setFrom('support@kheduthisab.arcenix.xyz', 'Khedut Hisab');
        $this->mail->isHTML(true);
        $this->mail->CharSet = 'UTF-8';
    }

    public function sendWelcomeEmail($toEmail, $toName) {
        try {
            $this->mail->clearAddresses();
            $this->mail->addAddress($toEmail, $toName);
            
            $this->mail->Subject = 'Welcome to Khedut Hisab!';
            
            // Load and parse HTML template
            $template = file_get_contents(__DIR__ . '/templates/welcome.html');
            $template = str_replace('{{name}}', htmlspecialchars($toName), $template);
            
            $this->mail->Body = $template;
            
            return $this->mail->send();
        } catch (Exception $e) {
            error_log("Welcome Email could not be sent. Mailer Error: {$this->mail->ErrorInfo}");
            return false;
        }
    }

    public function sendForgotPasswordEmail($toEmail, $otp) {
        try {
            $this->mail->clearAddresses();
            $this->mail->addAddress($toEmail);
            
            $this->mail->Subject = 'Khedut Hisab - Password Reset OTP';
            
            // Load and parse HTML template
            $template = file_get_contents(__DIR__ . '/templates/forgot_password.html');
            $template = str_replace('{{otp}}', htmlspecialchars($otp), $template);
            
            $this->mail->Body = $template;
            
            $this->mail->send();
            return true;
        } catch (Exception $e) {
            error_log("OTP Email could not be sent. Mailer Error: {$this->mail->ErrorInfo}");
            return $this->mail->ErrorInfo;
        }
    }
}
?>