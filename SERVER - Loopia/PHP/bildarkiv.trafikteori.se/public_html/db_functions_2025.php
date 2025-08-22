<?php

function open_db () {	
	$host = 'mysql680.loopia.se';       // Eller IP
	$db   = 'pc_sms_com_db_7';    		// Namn på databasen
	$user = 'bengt@p252246';      		// MySQL-användarnamn
	$pass = 'elgrisenbertilPOIU';		// MySQL-lösenord
	$charset = 'utf8mb4';

	$dsn = "mysql:host=$host;dbname=$db;charset=$charset";

	$options = [
		PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION, // Bra för felsökning
		PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,       // Assoc-array
		PDO::ATTR_EMULATE_PREPARES   => false,                  // Säkerhet
	];

	try {
		$pdo = new PDO($dsn, $user, $pass, $options);
		return $pdo;
	} catch (PDOException $e) {
		// Returnera fel som JSON
		http_response_code(500);
		echo json_encode(['error' => 'Databasanslutning misslyckades: ' . $e->getMessage()]);
		exit;
	}
}

function get_data ($sql) {
// Avbryt om sql-kommandot inte är tillåtet
	if (sql_ok($sql) !== true) {
		// Returnera fel som JSON
		http_response_code(500);
		return json_encode([
			'success' => false,
			'message' => 'SQL - kommando ej tillåtet: ' . $sql]);
		exit;
	}
	
// annars öppna db och kör det	
	try {
		$pdo = open_db();
		$stmt = $pdo->query($sql);
		$data = $stmt->fetchAll();
		return json_encode([
			'success' => true,
			'data' => $data
		]);

	} catch (PDOException $e) {
		// Returnera fel som JSON
		http_response_code(500);
		return json_encode([
			'success' => false,
			'message' => 'Hämtningen misslyckades: ' . $e->getMessage()]);
		exit;
	}
}

function run_sql ($sql) {
// Avbryt om sql-kommandot inte är tillåtet
	if (sql_ok($sql) !== true) {
		// Returnera fel som JSON
		http_response_code(500);
		return json_encode([
			'success' => false,
			'message' => 'SQL - kommando ej tillåtet: ' . $sql]);
		exit;
	}
	
// annars öppna db och kör det	
	try {
		$pdo = open_db();

		$affectedRows = $pdo->exec($sql);

		if ($affectedRows > 0) {
			return json_encode([
				'success' => true,
				'message' => "OK – $affectedRows rad(er) sparades!"
			]);
		} else {
			return json_encode([
				'success' => true,
				'message' => "OK – men inga rader påverkades."
			]);
		}

	} catch (PDOException $e) {
		return json_encode([
			'success' => false,
			'message' => $e->getMessage()
		]);
	}
}
	
function contains($sub_str, $str) {
    return stripos($str, $sub_str) !== false;    // $strpos är case sensitive, $stripos är det inte
}

function containsAny(array $items, $str) {
    foreach ($items as $item) {
        if (contains($item, $str)) {
            return true; // så fort ett matchande ord hittas
        }
    }
    return false; // inget ord hittades
}

function sql_ok ($sql_str) {
	$is_ok = true;
	
// Ersätt alla alla former av blanktecken (som tab, flera mellanslag, radbrytningar m.m.) med ett vanligt mellanslag
	$sql_str = preg_replace('/\s+/', ' ', $sql_str);	
	
// Kolla så att inget av nedanstående kommando/ord finns med	
	$ddl_words = [" GRANT ", " CREATE ", " DROP ", " ALTER ", 						// DDL: Data Definition Language
				  " SHOW TABLES ", " INFORMATION_SCHEMA ", " TABLE_NAME "];
	if (containsAny($ddl_words, $sql_str)) {
		$is_ok = false;
	}

// Kolla så att ingen av nedanstående tabeller anropas
	$ddl_words = [" published_", " ios_"];
	if (containsAny($ddl_words, $sql_str)) {
		$is_ok = false;
	}

	return $is_ok;
}


?>

