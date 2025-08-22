<?php
// Exempel på anrop:    https://bildarkiv.trafikappar.se/get_data.php?par1=1

// PARAMETRAR (par1 ($activity) är okrypterad, par2 ($sql) är krypterad)
// $activity=1	Hämta lista över bildfiler i katalogen på servern (par 2 används inte här)
// $activity=2	Hämta resultatet från sql-frågan (som anges i par2)
// $activity=3	Kör sql-kommandot som anges i par2 och returnera resultatet (ok eller felmeddelande)

// $sql=xxx	Krypterad data som innehåller sql-kommando/fråga


include 'functions_2024.php';
include 'db_functions_2025.php';

$activity = $_GET['par1'];
$sql = $_GET['par2'];

// Slå på/av kryptering/dekryptering
$crypt = true; // true eller false, små bokstäver

if ($crypt) {
	$sql = dekryptera($sql);
}

// get_data();

if ($activity === "1") {	// Hämta lista över bildfiler i katalogen
	// Hämta alla namn på filer och mappar i katalogen
	$files = scandir($img_directory);
	
	// Filtrera bort . och ..
	$files = array_diff($files, array('.', '..'));
	
	// Returnera en json-fil med alla filnamnen (krypterad eller okrypterad)
	ob_clean(); // rensar output buffer så det inte kommer ett antal LF först när man gör echo
	if ($crypt) {
		echo kryptera(json_encode(array_values($files)));
	} else {
		echo json_encode(array_values($files));
	}

} else if ($activity === "2") {
	$str = get_data($sql);
	ob_clean();
	if ($crypt) {
		echo kryptera($str);
	} else {
		echo $str;
	}

} else if ($activity === "3") {
	$str = run_sql($sql);
	ob_clean();
	if ($crypt) {
		echo kryptera($str);
	} else {
		echo $str;
	}

} else if ($activity === "10") {
	// Testfunktion vid kontroll av kryptering
	// Returnera en krypterad sträng "AAAA"
	    $str = kryptera("AAAA");
		ob_clean(); // rensar output buffer så det inte kommer ett antal LF först när man gör echo
		echo $str;	

} else {
	if ($crypt) {
		echo kryptera($par);
	} else {
		echo $par1;
	}
}	

?>
