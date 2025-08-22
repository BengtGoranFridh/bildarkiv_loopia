unit MyBufDataset;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, DB, BufDataset;

type
  TMyBufDataset = class(TBufDataset)
  private
    FSQL: string;
    FErrMsg: string;
    function  getHTTP:boolean;
    procedure parseJsonString(JSONStr: string; var strList: TStringList);
    function parseJsonObject(JSONStr: string): boolean;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    property SQL: string read FSQL write FSQL;
    property ErrMsg: string read FErrMsg;
    function GetLoopia: boolean;
    procedure RunLoopia(query: string);
    procedure GetImgList(var fNameList: TStringList);    // Returnera filnamn för bilderna
  end;

implementation

uses
  fpjson, jsonparser, kryptering, httpthread;

const URL = 'http://bildarkiv.trafikappar.se/get_data.php';

var useCrypt: boolean = true;    // Anger om kryptering skall användas vid
                                 // kommunikation med backend-server


constructor TMyBufDataset.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  // Egen initiering här
  FSQL:= '';
  FErrMsg:= '';
end;

destructor TMyBufDataset.Destroy;
begin
  inherited Destroy;
end;

function TMyBufDataset.GetLoopia: boolean;
// Hämtar data från Loopia till Self (BufDataset) enl FSQL
begin
  result:= false;
  if Length(FSQL) < 1 then
  begin
    FErrMsg:= 'ERROR - SQL query is empty!';
    exit;
  end;
  result:= getHTTP;
end;

procedure TMyBufDataset.RunLoopia(query: string);
// Kör FSQL på Loopia
var
  HTTPThread: THTTPThread;
  JSONStr, parStr: string;
begin
  if Length(query) < 1 then
  begin
    FErrMsg := 'ERROR - SQL query is empty!';
    Exit;
  end;

  if useCrypt then
    query := kryptera(query);

  JSONStr := '';
  parStr := '?par1=3&par2=' + query;

  HTTPThread := THTTPThread.Create(URL + parStr);
  try
    HTTPThread.Start;      // Kör Execute i separat tråd
    HTTPThread.WaitFor;    // Vänta tills tråden är klar
    JSONStr := HTTPThread.Response;

    // Radera ev. inledande LF från PHP-servern
    JSONStr := StringReplace(JSONStr, sLineBreak, '', [rfReplaceAll]);

    if useCrypt then
      JSONStr := dekryptera(JSONStr);

  finally
    HTTPThread.Free;
  end;
end;

procedure TMyBufDataset.GetImgList(var fNameList: TStringList);
// Detta anrop använder inte sql och databas i backend-servern, utan här
// returneras en lista över de bildfiler som finns i en bildkatalog på servern.
var HTTPThread: THTTPThread;
    JSONStr, parStr: string;
begin
  JSONStr:= '';
  parStr:= '?par1=1';
  HTTPThread := THTTPThread.Create(URL + parStr);
  try
//    HTTPThread.Execute;
    HTTPThread.Start;
    HTTPThread.WaitFor;
    JSONStr:= HTTPThread.Response;
    // Radera ev. inledande LF som lagts till av PHP på servern
    JSONStr:= StringReplace(JSONStr, sLineBreak, '', [rfReplaceAll]);

    if useCrypt = true then
      JSONStr:= dekryptera(JSONStr);

    fNameList:= TStringList.Create;
    parseJsonString(JSONStr, fNameList);

  finally
    HTTPThread.Free;
  end;
end;
(*
procedure TMyBufDataset.GetImgList(var fNameList: TStringList);
// Detta anrop använder inte sql och databas i backend-servern, utan här
// returneras en lista över de bildfiler som finns i en bildkatalog på servern.
var HTTPThread: THTTPThread;
    JSONStr, parStr: string;
begin
  JSONStr:= '';
  parStr:= '?par1=1';
  HTTPThread := THTTPThread.Create(URL + parStr);
  try
    HTTPThread.Execute;
    HTTPThread.WaitFor;
    JSONStr:= HTTPThread.Response;
    // Radera ev. inledande LF som lagts till av PHP på servern
    JSONStr:= StringReplace(JSONStr, sLineBreak, '', [rfReplaceAll]);

    if useCrypt = true then
      JSONStr:= dekryptera(JSONStr);

    fNameList:= TStringList.Create;
    parseJsonString(JSONStr, fNameList);

  finally
    HTTPThread.Free;
  end;
end;
*)
procedure TMyBufDataset.parseJsonString(JSONStr: string; var strList: TStringList);
// Anroparen ansvarar för create/free på strList
var JSONData: TJSONData;
    JSONArray: TJSONArray;
    i: integer;
begin
    // Parsar JSON-strängen
  JSONData := GetJSON(JSONStr);
  if JSONData.JSONType = jtArray then
  begin
    JSONArray := TJSONArray(JSONData);
    try
      // Gå igenom alla element i arrayen
      for i := 0 to JSONArray.Count - 1 do
        strList.Add(JSONArray.Strings[i]);
    finally
      JSONData.Free;
    end;
  end;
end;

function TMyBufDataset.getHTTP: boolean;
var HTTPThread: THTTPThread;
    JSONStr, parStr: string;
    i: integer;
begin
  result:= false;
  JSONStr:= '';
  if useCrypt = true then
    FSQL:= Kryptera(FSQL);
  parStr:= '?par1=2&par2=' + FSQL;
  HTTPThread := THTTPThread.Create(URL + parStr);
  try
//    HTTPThread.Execute;
    HTTPThread.Start;

    // Vänta på att tråden ska avslutas (kan använda events eller timer
    // för att undvika att blockera huvudtråden)
    HTTPThread.WaitFor;

    // Ta hand om svaret här
    JSONStr:= HTTPThread.Response;

    if useCrypt then
      JSONStr:= dekryptera(JSONStr);

    result:= parseJsonObject(JSONStr);
(*
    // Exempel: skriv ut alla poster
    Self.First;
    while not Self.EOF do
    begin
      WriteLn(Self.FieldByName('bildarkiv_id').AsString);
      for i := 0 to Self.FieldCount - 1 do
      begin
        WriteLn(
          Self.Fields[i].FieldName, ': ',
          Self.Fields[i].AsString
        );
      end;
      WriteLn('---'); // separator mellan poster
      Self.Next;
    end;
*)
  finally
    HTTPThread.Free;
  end;
end;

function TMyBufDataset.parseJsonObject(JSONStr: string): boolean;
// Anroparen ansvarar för att göra free på BufDataset
var
  JSONArray: TJSONArray;
  JSONObject: TJSONObject;
  JSONData: TJSONData;
  i, j: Integer;
  FieldName, Value: string;
begin
  result:= false;    // Returnerar true nedan om hämtningen fungerat

  try
    // Parsar JSON
    JSONData := GetJSON(JSONStr);
    JSONObject := TJSONObject(JSONData);

    if not JSONObject.Booleans['success'] then
    begin
      raise Exception.Create('Fel från server: ' + JSONObject.Strings['message']);
      exit;
    end;
    JSONArray := JSONObject.Arrays['data'];

    // Skapa datasetet
    Self.FieldDefs.Clear;

    // Skapa fält baserat på första posten
    if JSONArray.Count > 0 then
    begin
      JSONObject := JSONArray.Objects[0];
      for j := 0 to JSONObject.Count - 1 do
      begin
        FieldName := JSONObject.Names[j];
        Self.FieldDefs.Add(FieldName, ftString, 255);
      end;
    end
    else
    begin
      // Hämtningen har fungerat men tabellen var tom
      Self.FieldDefs.Add('Table_empty', ftString, 255);
      Self.CreateDataset;
      Self.Open;
      result:= true;
      exit;
    end;

    Self.CreateDataset;
    Self.Open;

    // Lägg in rader
    for i := 0 to JSONArray.Count - 1 do
    begin
      JSONObject := JSONArray.Objects[i];
      Self.Append;
      for j := 0 to JSONObject.Count - 1 do
      begin
        FieldName := JSONObject.Names[j];
        Value:= '';
        try
          Value:= JSONObject.Get(FieldName);
        except
          // nop
        end;
        Self.FieldByName(FieldName).AsString := Value;
      end;
      Self.Post;
    end;
    result:= true;    // Hämtningen har fungerat

  finally
    JSONArray.Free;
  end;
end;

end.

