<?php

// Använd endast funktionerna kryptera() och dekryptera()
// Allt övrigt i denna modul är att betrakta som private
	
// ***************************************************************************************
// ************************************* PRIVATE *****************************************	
// ***************************************************************************************
	
	define( 'CRYPT_ACTIVE', true );
	define( 'ERNIE_STR', '@;_-.01awxRVYb37JKBCLMNEFGHSWTOPQZXc4qrgh59Ao6nstpdeyzfiDUIjklm28uv' );
	define( 'START_STR', 'ELGRISENBERTIL');
	define( 'STOP_STR', 'HIMPLAVIMPLA');

    $img_directory =  '../jpg/';
	
	function get_ErnieKey () {
		$ErnieKey = array(26,13,39,42,4,20,4,20,24,4,10,26,6,19,45,17,10,20,29,31,16,27,21,26,19,24,4,10,26,6,44,49,20,29,16,27,21,46);	// 38 st
		return $ErnieKey;
	}
	
	
	// =================== Kryptering ===================

	function encryptChar($ch, $key) {
		// Om ch inte finns i ErnieStr ska det inte avkodas, utan i så fall
		// returneras det oavkodade tecknet.

		$ernieStr = ERNIE_STR;
		
		// Sök ch i ErnieStr
		$pos = -1;
		$pos = strpos($ernieStr, $ch);
	
		// Avbryt om ch inte finns i ErnieStr
		if ($pos < 0)
			return $ch;
	
		// Räkna ut positionen för det avkodade tecknet
		$newPos = $pos + $key;
		
		// Backa modulo om newPos pekar efter slutet på ErnieStr
		while ($newPos > strlen($ernieStr)-1) {
			$newPos = $newPos - strlen($ernieStr);
		}
		return $ernieStr[$newPos];
	}

	function encrypt($str) {
		// Om kryptering inte är aktiverat, så avbryt
		if (!CRYPT_ACTIVE)
			return $str;

		$ErnieKey = get_ErnieKey();
		$keyMax = 37;
		$keyLen = 38;
		$newStr = '';
 
		 // annars kryptera strängen
		 for ($i = 0; $i < strlen($str); $i++) {
			$keyPtr = $i;
			while ($keyPtr > $keyMax) {
				$keyPtr = $keyPtr - $keyLen;
			};
			$newStr = $newStr . encryptChar($str[$i], $ErnieKey[$keyPtr]);
		 }
		 return $newStr;
	}
	
// =================== Dekryptering ===================

	function decryptChar($ch, $key) {
		// Om ch inte finns i ErnieStr ska det inte avkodas, utan i så fall
		// returneras det oavkodade tecknet.

		$ernieStr = ERNIE_STR;
		
		// Sök ch i ErnieStr
		$pos = -1;
		$pos = strpos($ernieStr, $ch);
	
		// Avbryt om ch inte finns i ErnieStr
		if ($pos < 0)
			return $ch;
	
		// Räkna ut positionen för det avkodade tecknet
		$newPos = $pos - $key;
		
		// Öka modulo om newPos pekar före början på ErnieStr
		while ($newPos < 0) {
			$newPos = $newPos + strlen($ernieStr);
		}
		return $ernieStr[$newPos];
	}

	function decrypt($str) {
		if (!CRYPT_ACTIVE)
			return $str;

		$ErnieKey = get_ErnieKey();
		$keyMax = 37;
		$keyLen = 38;
		$newStr = '';
 
		 // annars dekryptera strängen
		 for ($i = 0; $i < strlen($str); $i++) {
			$keyPtr = $i;
			while ($keyPtr > $keyMax) {
				$keyPtr = $keyPtr - $keyLen;
			};
			$newStr = $newStr . decryptChar($str[$i], $ErnieKey[$keyPtr]);
		 }
		 return $newStr;
	}
	
// =================== Diverse ===================

    function myUrlEncode($str) {
		// Koda specialtecken
		$str = str_replace("\n", "@_10;", $str);
		$str = str_replace("!", "@_21;", $str);
		$str = str_replace("&", "@_26;", $str);
		$str = str_replace('"', "@_34;", $str);
		$str = str_replace("#", "@_35;", $str);
		$str = str_replace("$", "@_36;", $str);
		$str = str_replace("%", "@_37;", $str);
		$str = str_replace("'", "@_39;", $str);
		$str = str_replace("(", "@_40;", $str);
		$str = str_replace(")", "@_41;", $str);
		$str = str_replace("*", "@_42;", $str);
		$str = str_replace("+", "@_43;", $str);
		$str = str_replace(",", "@_44;", $str);
		$str = str_replace("-", "@_45;", $str);
		$str = str_replace(":", "@_58;", $str);
		$str = str_replace("<", "@_60;", $str);
		$str = str_replace("=", "@_61;", $str);
		$str = str_replace(">", "@_62;", $str);
		$str = str_replace("?", "@_63;", $str);
		$str = str_replace("[", "@_91;", $str);
		$str = str_replace("\\", "@_92;", $str);
		$str = str_replace("]", "@_93;", $str);
		$str = str_replace("^", "@_94;", $str);
		$str = str_replace("´", "@_96;", $str);
		$str = str_replace("{", "@_123;", $str);
		$str = str_replace("|", "@_124;", $str);
		$str = str_replace("}", "@_125;", $str);
		$str = str_replace("~", "@_126;", $str);
		$str = str_replace(" ", "@_160;", $str);
		$str = str_replace("§", "@_167;", $str);
		$str = str_replace("Ä", "@_196;", $str);
		$str = str_replace("Å", "@_197;", $str);
		$str = str_replace("Æ", "@_198;", $str);
		$str = str_replace("Ö", "@_214;", $str);
		$str = str_replace("Ø", "@_216;", $str);
		$str = str_replace("ä", "@_228;", $str);
		$str = str_replace("å", "@_229;", $str);
		$str = str_replace("æ", "@_230;", $str);
		$str = str_replace("ö", "@_246;", $str);
		$str = str_replace("ø", "@_248;", $str);
		$str = str_replace("/", "@_300;", $str);
		return $str;
	}
	
    function myUrlDecode($str) {
		// Avkoda specialtecken
		$str = str_replace("@_10;", "\n", $str);
		$str = str_replace("@_21;", "!", $str);
		$str = str_replace("@_26;", "&", $str);
		$str = str_replace("@_34;", '"', $str);
		$str = str_replace("@_35;", "#", $str);
		$str = str_replace("@_36;", "$", $str);
		$str = str_replace("@_37;", "%", $str);
		$str = str_replace("@_39;", "'", $str);
		$str = str_replace("@_40;", "(", $str);
		$str = str_replace("@_41;", ")", $str);
		$str = str_replace("@_42;", "*", $str);
		$str = str_replace("@_43;", "+", $str);
		$str = str_replace("@_44;", ",", $str);
		$str = str_replace("@_45;", "-", $str);
		$str = str_replace("@_58;", ":", $str);
		$str = str_replace("@_60;", "<", $str);
		$str = str_replace("@_61;", "=", $str);
		$str = str_replace("@_62;", ">", $str);
		$str = str_replace("@_63;", "?", $str);
		$str = str_replace("@_91;", "[", $str);
		$str = str_replace("@_92;", "\\", $str);
		$str = str_replace("@_93;", "]", $str);
		$str = str_replace("@_94;", "^", $str);
		$str = str_replace("@_96;", "´", $str);
		$str = str_replace("@_123;", "{", $str);
		$str = str_replace("@_124;", "|", $str);
		$str = str_replace("@_125;", "}", $str);
		$str = str_replace("@_126;", "~", $str);
		$str = str_replace("@_160;", " ", $str);
		$str = str_replace("@_167;", "§", $str);
		$str = str_replace("@_196;", "Ä", $str);
		$str = str_replace("@_197;", "Å", $str);
		$str = str_replace("@_198;", "Æ", $str);
		$str = str_replace("@_214;", "Ö", $str);
		$str = str_replace("@_216;", "Ø", $str);
		$str = str_replace("@_228;", "ä", $str);
		$str = str_replace("@_229;", "å", $str);
		$str = str_replace("@_230;", "æ", $str);
		$str = str_replace("@_246;", "ö", $str);
		$str = str_replace("@_248;", "ø", $str);
		$str = str_replace("@_300;", "/", $str);
		return $str;
	}
	
	function reverseStr($str) {
		// Vänd bak och fram på $str
		$newStr = '';
		$len = strlen($str);
		for ($i=0; $i<$len; $i++) {
			$newStr = $newStr . $str[$len-$i-1];
		}
		return $newStr;
	}

	function getRandomStr($maxNoOfChars) {
		// Returnera en slumpsträng av längden 0 - $maxNoOfChars

		$len = rand (0, $maxNoOfChars);
		$randomStr = '';
		for ($i=0; $i<$len; $i++) {
			$randomStr = $randomStr . ERNIE_STR[rand (0, strlen(ERNIE_STR)-1)];
		}
		return $randomStr;
	}
	
	function getStartStr() {
		return START_STR;
	}

	function getStopStr() {
		return STOP_STR;
	}
	
	function deleteDummy($str) {
		// Raderar dummy tecken i början och slutet av $str
		$startPos = strpos($str, START_STR);
		$stopPos = strpos($str, STOP_STR);
		if ($stopPos >= 0)
			$str = substr($str, 0, $stopPos);		// Ta bort dummy i slutet av strängen
		if ($startPos >= 0)
			$str = substr($str, $startPos + strlen(START_STR), strlen($str));		// Ta bort dummy i början av strängen
		return $str;
	}
	
	function filterStr($str) {
		// Filtrerar bort alla tecken som inte finns med i ERNIE_STR (samma som ERNIE_STR2 fast olika ordning).
		$newStr = '';
		$len = strlen($str);
		$ernieStr = ERNIE_STR;
		for ($i=0; $i<$len; $i++) {
			if (strpos($ernieStr, $str[$i]) !== FALSE) {
				$newStr = $newStr . $str[$i];
			}
		}
		return $newStr;
	}
	
// ***************************************************************************************
// ************************************* PUBLIC ******************************************
// ***************************************************************************************

	function kryptera($str) {
		$str = myUrlEncode($str);
		$str = getRandomStr(20) . getStartStr() . reverseStr(filterStr($str)) . getStopStr() . getRandomStr(20);
		$str = encrypt($str);
		return $str;
	}
	
	function dekryptera($str) {
		$str = decrypt($str);
		$str = deleteDummy($str);
		$str = reverseStr($str);
		$str = myUrlDecode($str);
		return $str;
	}
	
?>

