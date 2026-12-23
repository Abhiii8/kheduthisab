<?php
ob_start();
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json; charset=UTF-8");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    exit;
}

require_once 'config.php';
$host = DB_HOST;
$db   = DB_NAME;
$user = DB_USER;
$pass = DB_PASS;
$charset = 'utf8mb4';

$dsn = "mysql:host=$host;dbname=$db;charset=$charset";
$options = [
    PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    PDO::ATTR_EMULATE_PREPARES   => false,
];

try {
    $pdo = new PDO($dsn, $user, $pass, $options);
} catch (\PDOException $e) {
    echo json_encode(["error" => "DB_CONNECTION_FAILED", "success" => false]);
    exit;
}

require_once 'mailer.php';

// Auto-Migration Helper
function addColumnIfMissing($pdo, $table, $column, $definition) {
    $stmt = $pdo->query("SHOW COLUMNS FROM `$table` LIKE '$column'");
    if (!$stmt->fetch()) {
        $pdo->exec("ALTER TABLE `$table` ADD `$column` $definition");
    }
}

// Perform Auto-Migrations (Run only once to save server load)
$lockFile = __DIR__ . '/migrations_v2.lock';
if (!file_exists($lockFile)) {
    try {
        addColumnIfMissing($pdo, 'season_records', 'userId', 'INT DEFAULT 1 AFTER id');
        addColumnIfMissing($pdo, 'season_records', 'cropType', 'VARCHAR(50) DEFAULT "general" AFTER totalBhag');
        addColumnIfMissing($pdo, 'majoor_upad', 'total', 'DOUBLE DEFAULT 0 AFTER perDayAmount');
        addColumnIfMissing($pdo, 'majoor_upad', 'isLumpsum', 'TINYINT DEFAULT 0 AFTER total');
        addColumnIfMissing($pdo, 'majoor_upad', 'wageType', 'VARCHAR(50) DEFAULT "daily" AFTER isLumpsum');
        addColumnIfMissing($pdo, 'majoor_upad', 'subLabourName', 'VARCHAR(255) NULL AFTER wageType');
        addColumnIfMissing($pdo, 'majoor_upad', 'note', 'TEXT NULL AFTER subLabourName');
        addColumnIfMissing($pdo, 'anaj_upad', 'totalIncome', 'DOUBLE DEFAULT 0 AFTER pricePerMann');
        addColumnIfMissing($pdo, 'anaj_upad', 'isLabourWithdrawal', 'TINYINT DEFAULT 0 AFTER unit');
        addColumnIfMissing($pdo, 'anaj_upad', 'isLumpsum', 'TINYINT DEFAULT 0 AFTER isLabourWithdrawal');
        addColumnIfMissing($pdo, 'product_sales', 'totalAmount', 'DOUBLE DEFAULT 0 AFTER pricePerMann');
        addColumnIfMissing($pdo, 'product_sales', 'unit', 'VARCHAR(20) DEFAULT "mann" AFTER note');
        addColumnIfMissing($pdo, 'product_sales', 'isLumpsum', 'TINYINT DEFAULT 0 AFTER unit');
        
        // Convert all existing tables to utf8mb4 to fix Gujarati encoding (???)
        $tables = ['season_records', 'rokad', 'majoor_upad', 'anaj_upad', 'product_sales', 'general_kharcha', 'users', 'apmc_prices'];
        foreach ($tables as $t) {
            try {
                $pdo->exec("ALTER TABLE `$t` CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci");
            } catch (Exception $e) {}
        }
        
        // Auto-create users table if not exists
        $pdo->exec("CREATE TABLE IF NOT EXISTS users (
            id INT AUTO_INCREMENT PRIMARY KEY,
            name VARCHAR(100),
            email VARCHAR(100) UNIQUE,
            password VARCHAR(255),
            reset_otp VARCHAR(10) NULL,
            reset_otp_expires DATETIME NULL,
            createdAt DATETIME
        )");
        
        // Auto-create apmc_prices table if not exists
        $pdo->exec("CREATE TABLE IF NOT EXISTS apmc_prices (
            id INT AUTO_INCREMENT PRIMARY KEY,
            state VARCHAR(50),
            district VARCHAR(100),
            market VARCHAR(100),
            commodity VARCHAR(100),
            variety VARCHAR(100),
            grade VARCHAR(50),
            arrival_date DATE,
            min_price DOUBLE,
            max_price DOUBLE,
            modal_price DOUBLE,
            last_updated DATETIME,
            UNIQUE KEY idx_market_commodity_date (market(50), commodity(50), arrival_date)
        )");
        
        // Create lock file so this never runs again
        file_put_contents($lockFile, 'done');
    } catch (Exception $e) {}
}

$action = $_GET['action'] ?? '';

try {
    switch ($action) {
        case 'sync_apmc_prices':
            set_time_limit(300); // Allow script to run for 5 minutes
            $apiKey = "579b464db66ec23bdd000001361a6859c34d4fcc6cc622da773fa091";
            $baseUrl = "https://api.data.gov.in/resource/35985678-0d79-46b4-9ed6-6f13308a1d24";
            $limit = 10000;
            $totalInserted = 0;
            
            $stateFile = __DIR__ . '/apmc_backfill_offset.txt';
            $backfillOffset = file_exists($stateFile) ? (int)file_get_contents($stateFile) : 10000;
            
            $urlsToFetch = [];
            
            // 1. Fetch TODAY'S LIVE DATA using the Current Daily Price API
            $dailyBaseUrl = "https://api.data.gov.in/resource/9ef84268-d588-465a-a308-a864a43d0070";
            $urlsToFetch[] = "$dailyBaseUrl?api-key=$apiKey&format=json&filters[state.keyword]=Gujarat&limit=10000&offset=0";
            
            // 2. Fetch EVERY SINGLE District using the Historical API (Ensures old/inactive markets like Idar are fetched)
            $histBaseUrl = "https://api.data.gov.in/resource/35985678-0d79-46b4-9ed6-6f13308a1d24";
            $allDistricts = [
                'Ahmedabad', 'Amreli', 'Anand', 'Aravalli', 'Banaskanth', 'Banaskantha', 'Bharuch', 'Bhavnagar', 
                'Botad', 'Chhota Udaipur', 'Dahod', 'Dang', 'Devbhumi Dwarka', 'Gandhinagar', 'Gir Somnath', 
                'Jamnagar', 'Junagarh', 'Junagadh', 'Kachchh', 'Kheda', 'Mahisagar', 'Mehsana', 'Morbi', 
                'Narmada', 'Navsari', 'Panchmahals', 'Panchmahal', 'Patan', 'Porbandar', 'Rajkot', 'Sabarkantha', 
                'Surat', 'Surendranagar', 'Tapi', 'Vadodara(Baroda)', 'Vadodara', 'Valsad'
            ];
            foreach ($allDistricts as $district) {
                $urlsToFetch[] = "$histBaseUrl?api-key=$apiKey&format=json&filters[State]=Gujarat&filters[District]=".urlencode($district)."&sort[Arrival_Date]=desc&limit=500&offset=0";
            }
            
            // 3. Explicitly fetch specific inactive/missing markets
            $missingMarkets = ['Idar', 'Jadar', 'Himatnagar', 'Unjha', 'Unja'];
            foreach ($missingMarkets as $mkt) {
                $urlsToFetch[] = "$histBaseUrl?api-key=$apiKey&format=json&filters[State]=Gujarat&filters[Market]=".urlencode($mkt)."&sort[Arrival_Date]=desc&limit=50&offset=0";
            }
            $urlsToFetch[] = "$histBaseUrl?api-key=$apiKey&format=json&filters[State]=Gujarat&sort[Arrival_Date]=desc&limit=$limit&offset=$backfillOffset";
            $urlsToFetch[] = "$histBaseUrl?api-key=$apiKey&format=json&filters[State]=Gujarat&sort[Arrival_Date]=desc&limit=$limit&offset=".($backfillOffset + 10000);
            $urlsToFetch[] = "$histBaseUrl?api-key=$apiKey&format=json&filters[State]=Gujarat&sort[Arrival_Date]=desc&limit=$limit&offset=".($backfillOffset + 20000);
            
            foreach ($urlsToFetch as $url) {
                
                $ch = curl_init();
                curl_setopt($ch, CURLOPT_URL, $url);
                curl_setopt($ch, CURLOPT_RETURNTRANSFER, 1);
                curl_setopt($ch, CURLOPT_SSL_VERIFYPEER, false);
                $response = curl_exec($ch);
                curl_close($ch);
                
                if (!$response) continue;
                
                $data = json_decode($response, true);
                if (empty($data['records'])) continue;
                
                $pdo->beginTransaction();
                $stmt = $pdo->prepare("INSERT INTO apmc_prices 
                    (state, district, market, commodity, variety, grade, arrival_date, min_price, max_price, modal_price, last_updated)
                    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NOW())
                    ON DUPLICATE KEY UPDATE 
                    min_price = VALUES(min_price), max_price = VALUES(max_price), modal_price = VALUES(modal_price), last_updated = NOW()");
                    
                foreach ($data['records'] as $record) {
                    // Standardize keys (Daily API uses lowercase, Historical API uses uppercase)
                    $r = array_change_key_case($record, CASE_LOWER);
                    
                    $dateParts = explode('/', $r['arrival_date']); 
                    $formattedDate = isset($dateParts[2]) ? $dateParts[2] . '-' . $dateParts[1] . '-' . $dateParts[0] : null;
                    if (!$formattedDate) continue;
                    
                    // Standardize market name to ALWAYS end with ' APMC'
                    $marketName = trim(str_ireplace(' APMC', '', $r['market']));
                    $marketName = $marketName . ' APMC';
                    
                    $stmt->execute([
                        $r['state'],
                        $r['district'],
                        $marketName,
                        $r['commodity'],
                        $r['variety'],
                        $r['grade'],
                        $formattedDate,
                        $r['min_price'],
                        $r['max_price'],
                        $r['modal_price']
                    ]);
                    $totalInserted++;
                }
                $pdo->commit();
            }
            
            // Clean up existing duplicates by ensuring everything has ' APMC' at the end
            // First, strip it from everything to get a clean baseline
            $pdo->exec("UPDATE apmc_prices SET market = TRIM(REPLACE(market, ' APMC', '')) WHERE market LIKE '% APMC'");
            // Then, append it back to everything so they all uniformly end in ' APMC'
            $pdo->exec("UPDATE apmc_prices SET market = CONCAT(market, ' APMC') WHERE market NOT LIKE '% APMC'");
            
            // Update backfill state so next sync goes even deeper into history
            file_put_contents($stateFile, $backfillOffset + 30000);
            
            ob_clean();
            echo json_encode(["success" => true, "inserted" => $totalInserted, "backfilled_up_to" => $backfillOffset + 30000]);
            break;

        case 'get_apmc_prices':
            $market = $_GET['market'] ?? '';
            $commodity = $_GET['commodity'] ?? '';
            $date = $_GET['date'] ?? '';
            
            // Strictly fetch only today or yesterday's data as requested
            $query = "SELECT * FROM apmc_prices WHERE state = 'Gujarat' AND arrival_date >= DATE_SUB(CURDATE(), INTERVAL 2 DAY)";
            $params = [];
            
            if ($market) {
                $query .= " AND (market LIKE ? OR district LIKE ?)";
                $params[] = "%$market%";
                $params[] = "%$market%";
            }
            if ($commodity) {
                $query .= " AND commodity = ?";
                $params[] = $commodity;
            }
            if ($date) {
                $query .= " AND arrival_date = ?";
                $params[] = $date;
            }
            $query .= " ORDER BY 
                        CASE WHEN commodity LIKE '%Wheat%' THEN 1 
                             WHEN commodity LIKE '%Groundnut%' OR commodity LIKE '%Peanut%' THEN 2 
                             ELSE 3 END ASC, 
                        arrival_date DESC, commodity ASC LIMIT 500";
            
            $stmt = $pdo->prepare($query);
            $stmt->execute($params);
            $allPrices = $stmt->fetchAll(PDO::FETCH_ASSOC);
            
            // Filter to only keep the absolute latest entry for each commodity in a market
            $prices = [];
            $seen = [];
            foreach ($allPrices as $row) {
                // The query is ordered by arrival_date DESC, so the first one we see is the newest
                $key = $row['market'] . '|' . $row['commodity'];
                if (!isset($seen[$key])) {
                    $seen[$key] = true;
                    $prices[] = $row;
                }
            }
            
            ob_clean();
            echo json_encode(["success" => true, "prices" => $prices]);
            break;

        case 'get_apmc_markets':
            $stmt = $pdo->query("SELECT DISTINCT TRIM(REPLACE(REPLACE(market, ' APMC', ''), ' apmc', '')) as market FROM apmc_prices ORDER BY market ASC");
            $markets = $stmt->fetchAll(PDO::FETCH_COLUMN);
            $markets = array_unique($markets);
            sort($markets);
            ob_clean();
            echo json_encode(["success" => true, "markets" => $markets]);
            break;

        case 'signup':
            $data = json_decode(file_get_contents("php://input"), true);
            $name = $data['name'] ?? '';
            $email = $data['email'] ?? '';
            $password = $data['password'] ?? '';
            
            if (!$name || !$email || !$password) throw new Exception("MISSING_FIELDS");
            
            $stmt = $pdo->prepare("SELECT id FROM users WHERE email = ?");
            $stmt->execute([$email]);
            if ($stmt->fetch()) throw new Exception("EMAIL_EXISTS");
            
            $password_hash = password_hash($password, PASSWORD_DEFAULT);
            $stmt = $pdo->prepare("INSERT INTO users (name, email, password, createdAt) VALUES (?, ?, ?, ?)");
            $stmt->execute([$name, $email, $password_hash, date('Y-m-d H:i:s')]);
            $userId = $pdo->lastInsertId();
            
            // Send Welcome Email
            $mailer = new Mailer();
            $mailer->sendWelcomeEmail($email, $name);
            
            ob_clean();
            echo json_encode(["id" => $userId, "success" => true]);
            break;

        case 'forgot_password':
            $data = json_decode(file_get_contents("php://input"), true) ?? $_POST;
            $email = $data['email'] ?? '';
            
            if (!$email) throw new Exception("MISSING_EMAIL");
            
            // Check if user exists
            $stmt = $pdo->prepare("SELECT id, name FROM users WHERE email = ?");
            $stmt->execute([$email]);
            $user = $stmt->fetch();
            
            if (!$user) {
                ob_clean();
                echo json_encode(["success" => false, "error" => "EMAIL_NOT_FOUND"]);
                break;
            }
            
            // Generate 6-digit OTP
            $otp = sprintf("%06d", mt_rand(100000, 999999));
            // Expires in 15 minutes
            $expires = date('Y-m-d H:i:s', strtotime('+15 minutes'));
            
            // Save OTP to user record
            $stmt = $pdo->prepare("UPDATE users SET reset_otp = ?, reset_otp_expires = ? WHERE email = ?");
            $stmt->execute([$otp, $expires, $email]);
            
            // Send OTP Email
            $mailer = new Mailer();
            $emailSent = $mailer->sendForgotPasswordEmail($email, $otp);
            
            ob_clean();
            if ($emailSent === true) {
                echo json_encode(["success" => true]);
            } else {
                echo json_encode(["success" => false, "error" => "EMAIL_FAILED", "details" => $emailSent]);
            }
            break;

        case 'reset_password':
            $data = json_decode(file_get_contents("php://input"), true) ?? $_POST;
            $email = $data['email'] ?? '';
            $otp = $data['otp'] ?? '';
            $newPassword = $data['newPassword'] ?? $data['new_password'] ?? '';
            
            if (!$email || !$otp || !$newPassword) throw new Exception("MISSING_FIELDS");
            
            // Verify OTP
            $stmt = $pdo->prepare("SELECT id FROM users WHERE email = ? AND reset_otp = ? AND reset_otp_expires >= NOW()");
            $stmt->execute([$email, $otp]);
            $user = $stmt->fetch();
            
            if (!$user) {
                ob_clean();
                echo json_encode(["success" => false, "error" => "INVALID_OR_EXPIRED_OTP"]);
                break;
            }
            
            // Update Password and clear OTP
            $password_hash = password_hash($newPassword, PASSWORD_DEFAULT);
            $stmt = $pdo->prepare("UPDATE users SET password = ?, reset_otp = NULL, reset_otp_expires = NULL WHERE email = ?");
            $stmt->execute([$password_hash, $email]);
            
            ob_clean();
            echo json_encode(["success" => true]);
            break;

        case 'login':
            $data = json_decode(file_get_contents("php://input"), true) ?? $_POST;
            $email = $data['email'] ?? '';
            $password = $data['password'] ?? '';

            $stmt = $pdo->prepare("SELECT * FROM users WHERE email = ?");
            $stmt->execute([$email]);
            $user = $stmt->fetch();
            
            ob_clean();
            if ($user && password_verify($password, $user['password'])) {
                unset($user['password']);
                echo json_encode(["user" => $user, "success" => true]);
            } else {
                echo json_encode(["error" => "INVALID_CREDENTIALS", "success" => false]);
            }
            break;

        case 'get_seasons':
            $userId = $_GET['userId'] ?? 0;
            $stmt = $pdo->prepare("SELECT * FROM season_records WHERE userId = ? ORDER BY year DESC, createdAt DESC");
            $stmt->execute([$userId]);
            ob_clean();
            echo json_encode($stmt->fetchAll());
            break;

        case 'save_season':
            $data = json_decode(file_get_contents("php://input"), true);
            if (isset($data['id'])) {
                $stmt = $pdo->prepare("UPDATE season_records SET year = ?, season = ?, labourName = ?, labourBhag = ?, totalBhag = ?, cropType = ? WHERE id = ?");
                $stmt->execute([$data['year'], $data['season'], $data['labourName'], $data['labourBhag'], $data['totalBhag'], $data['cropType'], $data['id']]);
                $id = $data['id'];
            } else {
                $stmt = $pdo->prepare("INSERT INTO season_records (userId, year, season, labourName, labourBhag, totalBhag, cropType, createdAt) VALUES (?, ?, ?, ?, ?, ?, ?, ?)");
                $stmt->execute([$data['userId'], $data['year'], $data['season'], $data['labourName'], $data['labourBhag'], $data['totalBhag'], $data['cropType'], date('Y-m-d H:i:s')]);
                $id = $pdo->lastInsertId();
            }
            ob_clean();
            echo json_encode(["id" => $id, "success" => true]);
            break;

        case 'get_rokad':
            $id = $_GET['seasonId'] ?? 0;
            $stmt = $pdo->prepare("SELECT * FROM rokad WHERE seasonRecordId = ? ORDER BY date DESC");
            $stmt->execute([$id]);
            ob_clean();
            echo json_encode($stmt->fetchAll());
            break;

        case 'save_rokad':
            $data = json_decode(file_get_contents("php://input"), true);
            if (isset($data['id'])) {
                $stmt = $pdo->prepare("UPDATE rokad SET date = ?, amount = ?, note = ? WHERE id = ?");
                $stmt->execute([$data['date'], $data['amount'], $data['note'], $data['id']]);
                $id = $data['id'];
            } else {
                $stmt = $pdo->prepare("INSERT INTO rokad (seasonRecordId, date, amount, note) VALUES (?, ?, ?, ?)");
                $stmt->execute([$data['seasonRecordId'], $data['date'], $data['amount'], $data['note']]);
                $id = $pdo->lastInsertId();
            }
            ob_clean();
            echo json_encode(["id" => $id, "success" => true]);
            break;

        case 'get_majoor':
            $id = $_GET['seasonId'] ?? 0;
            $stmt = $pdo->prepare("SELECT * FROM majoor_upad WHERE seasonRecordId = ? ORDER BY date DESC");
            $stmt->execute([$id]);
            ob_clean();
            echo json_encode($stmt->fetchAll());
            break;

        case 'save_majoor':
            $data = json_decode(file_get_contents("php://input"), true);
            if (isset($data['id'])) {
                $stmt = $pdo->prepare("UPDATE majoor_upad SET date = ?, labourCount = ?, perDayAmount = ?, total = ?, isLumpsum = ?, wageType = ?, subLabourName = ?, note = ? WHERE id = ?");
                $stmt->execute([$data['date'], $data['labourCount'], $data['perDayAmount'], $data['total'], $data['isLumpsum'], $data['wageType'], $data['subLabourName'], $data['note'], $data['id']]);
                $id = $data['id'];
            } else {
                $stmt = $pdo->prepare("INSERT INTO majoor_upad (seasonRecordId, date, labourCount, perDayAmount, total, isLumpsum, wageType, subLabourName, note) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)");
                $stmt->execute([$data['seasonRecordId'], $data['date'], $data['labourCount'], $data['perDayAmount'], $data['total'], $data['isLumpsum'], $data['wageType'], $data['subLabourName'], $data['note']]);
                $id = $pdo->lastInsertId();
            }
            ob_clean();
            echo json_encode(["id" => $id, "success" => true]);
            break;

        case 'get_anaj':
            $id = $_GET['seasonId'] ?? 0;
            $stmt = $pdo->prepare("SELECT * FROM anaj_upad WHERE seasonRecordId = ?");
            $stmt->execute([$id]);
            ob_clean();
            echo json_encode($stmt->fetchAll());
            break;

        case 'save_anaj':
            $data = json_decode(file_get_contents("php://input"), true);
            if (isset($data['id'])) {
                $stmt = $pdo->prepare("UPDATE anaj_upad SET cropName = ?, productionMann = ?, pricePerMann = ?, totalIncome = ?, unit = ?, isLabourWithdrawal = ?, isLumpsum = ? WHERE id = ?");
                $stmt->execute([$data['cropName'], $data['productionMann'], $data['pricePerMann'], $data['totalIncome'], $data['unit'], $data['isLabourWithdrawal'], $data['isLumpsum'], $data['id']]);
                $id = $data['id'];
            } else {
                $stmt = $pdo->prepare("INSERT INTO anaj_upad (seasonRecordId, cropName, productionMann, pricePerMann, totalIncome, unit, isLabourWithdrawal, isLumpsum) VALUES (?, ?, ?, ?, ?, ?, ?, ?)");
                $stmt->execute([$data['seasonRecordId'], $data['cropName'], $data['productionMann'], $data['pricePerMann'], $data['totalIncome'], $data['unit'], $data['isLabourWithdrawal'], $data['isLumpsum']]);
                $id = $pdo->lastInsertId();
            }
            ob_clean();
            echo json_encode(["id" => $id, "success" => true]);
            break;

        case 'get_kharcha':
            $id = $_GET['seasonId'] ?? 0;
            $stmt = $pdo->prepare("SELECT * FROM general_kharcha WHERE seasonRecordId = ? ORDER BY date DESC");
            $stmt->execute([$id]);
            ob_clean();
            echo json_encode($stmt->fetchAll());
            break;

        case 'save_kharcha':
            $data = json_decode(file_get_contents("php://input"), true);
            if (isset($data['id'])) {
                $stmt = $pdo->prepare("UPDATE general_kharcha SET date = ?, amount = ?, category = ?, note = ? WHERE id = ?");
                $stmt->execute([$data['date'], $data['amount'], $data['category'], $data['note'], $data['id']]);
                $id = $data['id'];
            } else {
                $stmt = $pdo->prepare("INSERT INTO general_kharcha (seasonRecordId, date, amount, category, note) VALUES (?, ?, ?, ?, ?)");
                $stmt->execute([$data['seasonRecordId'], $data['date'], $data['amount'], $data['category'], $data['note']]);
                $id = $pdo->lastInsertId();
            }
            ob_clean();
            echo json_encode(["id" => $id, "success" => true]);
            break;

        case 'get_sales':
            $id = $_GET['seasonId'] ?? 0;
            $stmt = $pdo->prepare("SELECT * FROM product_sales WHERE seasonRecordId = ? ORDER BY saleDate DESC");
            $stmt->execute([$id]);
            ob_clean();
            echo json_encode($stmt->fetchAll());
            break;

        case 'save_sale':
            $data = json_decode(file_get_contents("php://input"), true);
            if (isset($data['id'])) {
                $stmt = $pdo->prepare("UPDATE product_sales SET saleDate = ?, productName = ?, quantity = ?, pricePerMann = ?, totalAmount = ?, buyerName = ?, note = ?, unit = ?, isLumpsum = ? WHERE id = ?");
                $stmt->execute([$data['saleDate'], $data['productName'], $data['quantity'], $data['pricePerMann'], $data['totalAmount'], $data['buyerName'], $data['note'], $data['unit'], $data['isLumpsum'], $data['id']]);
                $id = $data['id'];
            } else {
                $stmt = $pdo->prepare("INSERT INTO product_sales (seasonRecordId, saleDate, productName, quantity, pricePerMann, totalAmount, buyerName, note, unit, isLumpsum) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)");
                $stmt->execute([$data['seasonRecordId'], $data['saleDate'], $data['productName'], $data['quantity'], $data['pricePerMann'], $data['totalAmount'], $data['buyerName'], $data['note'], $data['unit'], $data['isLumpsum']]);
                $id = $pdo->lastInsertId();
            }
            ob_clean();
            echo json_encode(["id" => $id, "success" => true]);
            break;

        case 'delete_record':
            $table = $_GET['table'] ?? '';
            $id = $_GET['id'] ?? 0;
            $allowed_tables = ['season_records', 'rokad', 'majoor_upad', 'anaj_upad', 'general_kharcha', 'product_sales'];
            if (in_array($table, $allowed_tables)) {
                $stmt = $pdo->prepare("DELETE FROM `$table` WHERE id = ?");
                $stmt->execute([$id]);
                ob_clean();
                echo json_encode(["success" => true]);
            } else {
                throw new Exception("UNAUTHORIZED_TABLE");
            }
            break;

        default:
            ob_clean();
            echo json_encode(["error" => "INVALID_ACTION", "success" => false]);
            break;
    }
} catch (Exception $e) {
    ob_clean();
    http_response_code(400);
    echo json_encode(["error" => $e->getMessage(), "success" => false]);
}?>