unit Kryptering;


INTERFACE

  function kryptera(str: string): string;
  function dekryptera(str: string): string;
  function myUrlEncode(str: string): string;
  function myUrlDecode(str: string): string;


IMPLEMENTATION
uses sysUtils;

type TEarnieKeyArr = array[1..38] of integer;

const
  CRYPT_ACTIVE: boolean = true;
  ERNIE_STR = '@;_-.01awxRVYb37JKBCLMNEFGHSWTOPQZXc4qrgh59Ao6nstpdeyzfiDUIjklm28uv';
  START_STR = 'ELGRISENBERTIL';
  STOP_STR = 'HIMPLAVIMPLA';
  EARNIE_KEY: TEarnieKeyArr = (26,13,39,42,4,20,4,20,24,4,10,26,6,19,45,17,10,20,29,31,16,27,21,26,19,24,4,10,26,6,44,49,20,29,16,27,21,46);

	// =================== Kryptering ===================

  function encryptChar(ch: char; key: integer): char;
  var ernieStr: string;
      charPos, newPos: integer;
  begin
    // Om ch inte finns i ErnieStr ska det inte avkodas, utan i så fall
    // returneras det oavkodade tecknet.
    result:= ch;

    ernieStr:= ERNIE_STR;

    // Sök ch i ErnieStr
    charPos:= -1;
    charPos:= pos(ch, ernieStr);

    // Avbryt om ch inte finns i ErnieStr
    if (charPos < 1) then
      exit;

    // Räkna ut positionen för det avkodade tecknet
    newPos:= charPos + key;

    // Backa modulo om newPos pekar efter slutet på ErnieStr
    while (newPos > Length(ernieStr)) do
      newPos:= newPos - Length(ernieStr);

    result:= ernieStr[newPos];
    end;

  function encrypt(str: string): string;
  var i, keyMax, keyLen, keyPtr: integer;
      newStr: string;
  begin
    // $method_No (1 eller 2) avgör om ERNIE_STR1 eller ERNIE_STR2 skall användas
    // Om kryptering inte är aktiverat, så avbryt
    result:= str;
    if (not CRYPT_ACTIVE) then
      exit;

    keyMax:= 38;
    keyLen:= 38;
    newStr:= '';

     // annars kryptera strängen
    for i:=1 to Length(str) do
    begin
      keyPtr:= i;
      while (keyPtr > keyMax) do
        keyPtr:= keyPtr - keyLen;
      newStr:= newStr + encryptChar(str[i], EARNIE_KEY[keyPtr]);
    end;
    result:= newStr;
  end;

// =================== Dekryptering ===================

  function decryptChar(ch: char; key: integer): char;
  var ernieStr: string;
      charPos, newPos: integer;
  begin
    // Om ch inte finns i ErnieStr ska det inte avkodas, utan i så fall
    // returneras det oavkodade tecknet.
    result:= ch;

    ernieStr:= ERNIE_STR;

    // Sök ch i ErnieStr
    charPos:= -1;
    charPos:= pos(ch, ernieStr);

    // Avbryt om ch inte finns i ErnieStr
    if (charPos < 1) then
      exit;

    // Räkna ut positionen för det avkodade tecknet
    newPos:= charPos - key;

    // Backa modulo om newPos pekar efter slutet på ErnieStr
    while (newPos < 1) do
      newPos:= newPos + Length(ernieStr);

    result:= ernieStr[newPos];
  end;

  function decrypt(str: string): string;
  var i, keyMax, keyLen, keyPtr: integer;
      newStr: string;
  begin
    // Om kryptering inte är aktiverat, så avbryt
    result:= str;
    if (not CRYPT_ACTIVE) then
      exit;

    keyMax:= 38;
    keyLen:= 38;
    newStr:= '';

    // annars dekryptera strängen
    for i:=1 to Length(str) do
    begin
      keyPtr:= i;
      while (keyPtr > keyMax) do
        keyPtr:= keyPtr - keyLen;
      newStr:= newStr + decryptChar(str[i], EARNIE_KEY[keyPtr]);
    end;
    result:= newStr;
  end;

// =================== Diverse ===================

  function myStringReplace(str, fromPart, toPart: string): string;
  var i: integer;
  begin
     while pos(fromPart, str) > 0 do
     begin
       i:= pos(fromPart, str);
       delete(str, i, Length(fromPart));
       insert(toPart, str, i);
     end;
     result:= str;
  end;

  function myUrlEncode(str: string): string;
  begin
    str:= myStringReplace(str, '\n', '@_10;');
    str:= myStringReplace(str, '!', '@_21;');
    str:= myStringReplace(str, '&', '@_26;');
    str:= myStringReplace(str, '"', '@_34;');	// saknas i Android
    str:= myStringReplace(str, '#', '@_35;');
    str:= myStringReplace(str, '$', '@_36;');
    str:= myStringReplace(str, '%', '@_37;');
    str:= myStringReplace(str, '''', '@_39;');	// saknas i Android
    str:= myStringReplace(str, '(', '@_40;');
    str:= myStringReplace(str, ')', '@_41;');
    str:= myStringReplace(str, '*', '@_42;');
    str:= myStringReplace(str, '+', '@_43;');
    str:= myStringReplace(str, ',', '@_44;');	// saknas i Android
    str:= myStringReplace(str, '-', '@_45;');
    str:= myStringReplace(str, ':', '@_58;');	// saknas i Android
    str:= myStringReplace(str, '<', '@_60;');
    str:= myStringReplace(str, '=', '@_61;');
    str:= myStringReplace(str, '>', '@_62;');
    str:= myStringReplace(str, '?', '@_63;');
    str:= myStringReplace(str, '[', '@_91;');	// saknas i Android
    str:= myStringReplace(str, '\', '@_92;');	// saknas i Android
    str:= myStringReplace(str, ']', '@_93;');	// saknas i Android
    str:= myStringReplace(str, '^', '@_94;');
    str:= myStringReplace(str, '´', '@_96;');
    str:= myStringReplace(str, '{', '@_123;');	// saknas i Android
    str:= myStringReplace(str, '|', '@_124;');
    str:= myStringReplace(str, '}', '@_125;');	// saknas i Android
    str:= myStringReplace(str, '~', '@_126;');
    str:= myStringReplace(str, ' ', '@_160;');
    str:= myStringReplace(str, '§', '@_167;');
    str:= myStringReplace(str, 'Ä', '@_196;');
    str:= myStringReplace(str, 'Å', '@_197;');
    str:= myStringReplace(str, 'Æ', '@_198;');
    str:= myStringReplace(str, 'Ö', '@_214;');
    str:= myStringReplace(str, 'Ø', '@_216;');
    str:= myStringReplace(str, 'ä', '@_228;');
    str:= myStringReplace(str, 'å', '@_229;');
    str:= myStringReplace(str, 'æ', '@_230;');
    str:= myStringReplace(str, 'ö', '@_246;');
    str:= myStringReplace(str, 'ø', '@_248;');
    str:= myStringReplace(str, '/', '@_300;');

    result:= str;
  end;

  function myUrlDecode(str: string): string;
  begin
    str:= myStringReplace(str, '@_10;', '\n');
    str:= myStringReplace(str, '@_21;', '!');
    str:= myStringReplace(str, '@_26;', '&');
    str:= myStringReplace(str, '@_34;', '"');
    str:= myStringReplace(str, '@_35;', '#');
    str:= myStringReplace(str, '@_36;', '$');
    str:= myStringReplace(str, '@_37;', '%');
    str:= myStringReplace(str, '@_39;', '''');
    str:= myStringReplace(str, '@_40;', '(');
    str:= myStringReplace(str, '@_41;', ')');
    str:= myStringReplace(str, '@_42;', '*');
    str:= myStringReplace(str, '@_43;', '+');
    str:= myStringReplace(str, '@_44;', ',');
    str:= myStringReplace(str, '@_45;', '-');
    str:= myStringReplace(str, '@_58;', ':');
    str:= myStringReplace(str, '@_60;', '<');
    str:= myStringReplace(str, '@_61;', '=');
    str:= myStringReplace(str, '@_62;', '>');
    str:= myStringReplace(str, '@_63;', '?');
    str:= myStringReplace(str, '@_91;', '[');
    str:= myStringReplace(str, '@_92;', '\');
    str:= myStringReplace(str, '@_93;', ']');
    str:= myStringReplace(str, '@_94;', '^');
    str:= myStringReplace(str, '@_96;', '´');
    str:= myStringReplace(str, '@_123;', '{');
    str:= myStringReplace(str, '@_124;', '|');
    str:= myStringReplace(str, '@_125;', '}');
    str:= myStringReplace(str, '@_126;', '~');
    str:= myStringReplace(str, '@_160;', ' ');
    str:= myStringReplace(str, '@_167;', '§');
    str:= myStringReplace(str, '@_196;', 'Ä');
    str:= myStringReplace(str, '@_197;', 'Å');
    str:= myStringReplace(str, '@_198;', 'Æ');
    str:= myStringReplace(str, '@_214;', 'Ö');
    str:= myStringReplace(str, '@_216;', 'Ø');
    str:= myStringReplace(str, '@_228;', 'ä');
    str:= myStringReplace(str, '@_229;', 'å');
    str:= myStringReplace(str, '@_230;', 'æ');
    str:= myStringReplace(str, '@_246;', 'ö');
    str:= myStringReplace(str, '@_248;', 'ø');
    str:= myStringReplace(str, '@_300;', '/');

    result:= str;
  end;

  function reverseStr(str: string): string;
  var newStr: string;
      i, len: integer;
  begin
    // Vänd bak och fram på $str
    newStr:= '';
    len:= Length(str);
  for i:=1 to len do
    newStr:= newStr + str[len-i+1];

  result:= newStr;
  end;

  function getRandomStr(maxNoOfChars: integer): string;
  var randomStr: string;
      i, len: integer;
  begin
    // Returnera en slumpsträng av längden 0 - $maxNoOfChars

//    randomize;    // Kör randomize från main istället när programmet startar, annars blir det upprepningar
    len:= 1 + random(maxNoOfChars);      // The maxNoOfChars value gives a range 0..maxNoOfChars
    randomStr:= '';
    for i:=1 to len do
      randomStr:= randomStr + ERNIE_STR[1+random(strlen(ERNIE_STR)-1)];

    result:= randomStr;
  end;

  function getStartStr(): string;
  begin
    result:= START_STR;
  end;

  function getStopStr(): string;
  begin
    result:= STOP_STR;
  end;

  function deleteDummy(str: string): string;
  var startPos, stopPos: integer;
  begin
    // Raderar dummy tecken i början och slutet av $str
    startPos:=  pos(START_STR, str);
    stopPos:= pos(STOP_STR, str);
    if (stopPos > 1) then
      delete(str, stopPos, Length(str));		               // Ta bort dummy i slutet av strängen
    if (startPos > 1) then
      delete(str, 1, startPos+Length(START_STR)-1);		     // Ta bort dummy i början av strängen
    result:= str;
  end;

  function filterStr(str: string): string;
  var newStr: string;
      i, len: integer;
  begin
    newStr:= '';
    len:= Length(str);
    for i:=1 to len do
    begin
      if pos(str[i], ERNIE_STR) > 0 then
        newStr:= newStr + str[i];
    end;
    result:= newStr;
  end;

// =================== Interface ===================

  function kryptera(str: string): string;
  begin
(*
str:= 'Bengt är klok!';
str:= myUrlEncode(str);
str:= getRandomStr(20) + getStartStr() + reverseStr(filterStr(str)) + getStopStr() + getRandomStr(20);
str:= encrypt(str, nyckelNr);
str:= dekryptera(str, 1);
*)

    str:= myUrlEncode(str);
    str:= getRandomStr(20) + getStartStr() + reverseStr(filterStr(str)) + getStopStr() + getRandomStr(20);
    str:= encrypt(str);
    result:= str;
  end;

  function dekryptera(str: string): string;
  begin
    str:= decrypt(str);
    str:= deleteDummy(str);
    str:= reverseStr(str);
    str:= myUrlDecode(str);
    result:= str;
  end;

end.
