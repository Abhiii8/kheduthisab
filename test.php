<?php
require 'hosting/mailer.php';
$m = new Mailer();
$res = $m->sendForgotPasswordEmail('abhikiranpatel@gmail.com', '123456');
var_dump($res);
?>
