<?php
$url = 'https://www.napanta.com/market-price/gujarat/sabarkantha/himatnagar/' . date('d-M-Y');
$ch = curl_init($url);
curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
curl_setopt($ch, CURLOPT_USERAGENT, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)');
$html = curl_exec($ch);
curl_close($ch);
file_put_contents('napanta_test.html', $html);
echo "Fetched " . strlen($html) . " bytes\n";
