unit datamodule_nas;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, sqldb, db, Forms, mysql57conn, FileUtil, declarations,
  MyBufDataset;

type

  { TdmNas }

  TDbFileInfo = record
    bildarkiv_id: integer;
    original_filnamn: string;
    app_filnamn: string;
    subjects_linked: boolean;
  end;
  TDbFileInfoArr = array of TDbFileInfo;

  TdmNas = class(TDataModule)
    dataSourceBildarkiv: TDataSource;
    MySQL57NasConnection: TMySQL57Connection;
    qryLinks: TSQLQuery;
    qrySubjects: TSQLQuery;
    qryFix: TSQLQuery;
    SQLNasTransaction: TSQLTransaction;
    qryBildarkiv: TSQLQuery;
    procedure DataModuleDestroy(Sender: TObject);
  private
    dsBildarkiv: TMyBufDataset;
    dsLinks: TMyBufDataset;
    dsSubjects: TMyBufDataset;
    procedure openBildarkiv;
    procedure openLinks;
    procedure openSubjects;
    procedure runSql(sql:string);
    function idLinkFound(id: integer): boolean;
    procedure removeSubjectFromArr(var subject: TSubjectArray; elementNo: integer);
  public
    selectedBildarkivID: integer;
    selectedSubjects: TSubjectArray;
    availableSubjects: TSubjectArray;
    procedure openDB;
    procedure refreshLinks;
    procedure selectSubject(str: string);
    procedure unselectSubject(str: string);
    procedure addSubjectToDB(str: string);
    procedure delSubjectFromDB(subject_id: integer);
    function  getSubjectId(text_sv: string): integer;
    function  subjectIsLinked(subject_id: integer; linkTblName: string): boolean;
    procedure refreshSearchSubjects(searchStr: string; AStrings: TStrings);
    procedure gotoNextEmptyQuestion;
    procedure gotoRec(original_filnamn: string);
    procedure saveLinks;
    procedure Save(ImgFileNames: TStringList);
    procedure Read(var ImgFileInfo: TDbFileInfoArr);
    procedure chkImgLinkStatus(var ImgFileInfo: TDbFileInfoArr);

  end;

var
  dmNas: TdmNas;

implementation

{$R *.lfm}

procedure TdmNas.openDB;
begin
  dsLinks:= TMyBufDataset.Create(Self);
  dsBildarkiv:= TMyBufDataset.Create(Self);
  dsSubjects:= TMyBufDataset.Create(Self);
  openBildarkiv;
  openLinks;
  openSubjects;
  refreshLinks;
end;

procedure TdmNas.openBildarkiv;
begin
  dsBildarkiv.Close;
  dsBildarkiv.Clear;
  dsBildarkiv.SQL:= 'SELECT * from bildarkiv order by original_filnamn';
  if not dsBildarkiv.GetLoopia then
    raise Exception.Create('Bildarkiv kunde inte hämtas från Loopia!');
  dsBildarkiv.First;
  selectedBildarkivID:= dsBildarkiv.FieldByName('bildarkiv_id').AsInteger;
end;

procedure TdmNas.openLinks;
begin
  dsLinks.Close;
  dsLinks.Clear;
  dsLinks.SQL:= 'SELECT * from subject_bildarkiv_links where bildarkiv_id = ' + intToStr(selectedBildarkivID);
  if not dsLinks.GetLoopia then
    raise Exception.Create('Links kunde inte hämtas från Loopia!');
end;

procedure TdmNas.openSubjects;
begin
  dsSubjects.Close;
  dsSubjects.Clear;
  dsSubjects.SQL:= 'SELECT subject_id, text_sv from subjects order by text_sv';
  if not dsSubjects.GetLoopia then
    exit;
end;

procedure TdmNas.refreshLinks;
var i, id: integer;
    subjects: ^TSubjectArray;     // Pekare till antingen selectedSubjects eller availableSubjects
begin
  dsLinks.Close;
  dsLinks.Clear;
  dsLinks.SQL:= 'SELECT * from subject_bildarkiv_links where bildarkiv_id = ' + intToStr(selectedBildarkivID);
  if not dsLinks.GetLoopia then
    exit;

  setLength(selectedSubjects, 0);
  setLength(availableSubjects, 0);

  dsSubjects.First;
  while not dsSubjects.EOF do
  begin
    id:= dsSubjects.FieldByName('subject_id').AsInteger;
    if dsLinks.Locate('subject_id', id, []) then
      subjects:= @selectedSubjects
    else
      subjects:= @availableSubjects;

    i:= Length(subjects^);
    setLength(subjects^, i+1);
    with subjects^[i] do begin
      subject_id:= dsSubjects.FieldByName('subject_id').AsInteger;
      text_sv:= dsSubjects.FieldByName('text_sv').AsString;
    end;
    dsSubjects.Next;
  end;
end;

procedure TdmNas.refreshSearchSubjects(searchStr: string; AStrings: TStrings);
// Ladda searchSubjects med resultatet från sökningen
var id: integer;
    dsFix: TMyBufDataset;
begin
  try
    dsFix:= TMyBufDataset.Create(Self);
    dsFix.SQL:= 'SELECT subject_id, text_sv from subjects where ' +
                'text_sv like ''' + searchStr + ''' order by text_sv';
    if not dsFix.GetLoopia then
      exit;

    dsFix.First;
    while not dsFix.EOF do
    begin
      id:= dsFix.FieldByName('subject_id').AsInteger;
      if not dsLinks.Locate('subject_id', id, []) then
        AStrings.Add(dsFix.FieldByName('text_sv').AsString);
      dsFix.Next;
    end;
  finally
    dsFix.Free;
  end;
end;

function TdmNas.idLinkFound(id: integer): boolean;
begin
  result:= qryLinks.Locate('subject_id', id, []);
end;

procedure TdmNas.runSql(SQL:string);
var dsFix: TMyBufDataset;
begin
  try
    dsFix:= TMyBufDataset.Create(Self);
    dsFix.RunLoopia(SQL);
    Application.ProcessMessages;
  finally
    dsFix.free;
  end;
end;

procedure TdmNas.selectSubject(str: string);
var i, subject_id: integer;
begin
  for i:=0 to Length(availableSubjects)-1 do
    if availableSubjects[i].text_sv = str then
    begin
      subject_id:= availableSubjects[i].subject_id;

      setLength(selectedSubjects, Length(selectedSubjects)+1);
      selectedSubjects[Length(selectedSubjects)-1].subject_id:= subject_id;
      selectedSubjects[Length(selectedSubjects)-1].text_sv:= str;

      removeSubjectFromArr(availableSubjects, i);
      break;
    end;
end;

procedure TdmNas.unselectSubject(str: string);
var i, subject_id: integer;
begin
  for i:=0 to Length(selectedSubjects)-1 do
    if selectedSubjects[i].text_sv = str then
    begin
      subject_id:= selectedSubjects[i].subject_id;

      setLength(availableSubjects, Length(availableSubjects)+1);
      availableSubjects[Length(availableSubjects)-1].subject_id:= subject_id;
      availableSubjects[Length(availableSubjects)-1].text_sv:= str;

      removeSubjectFromArr(selectedSubjects, i);
      break;
    end;
end;

procedure TdmNas.removeSubjectFromArr(var subject: TSubjectArray; elementNo: integer);
var i: integer;
    tmp: TSubjectArray;
begin
  setLength(tmp, 0);
  for i:=0 to Length(subject)-1 do
  begin
    setLength(tmp, Length(tmp)+1);
    tmp[Length(tmp)-1].subject_id:= subject[i].subject_id;
    tmp[Length(tmp)-1].text_sv := subject[i].text_sv ;
  end;

  setLength(subject, 0);
  for i:= 0 to Length(tmp)-1 do
    if i <> elementNo then
    begin
      setLength(subject, Length(subject)+1);
      subject[Length(subject)-1].subject_id:= tmp[i].subject_id;
      subject[Length(subject)-1].text_sv:= tmp[i].text_sv;
    end;
end;

procedure TdmNas.addSubjectToDB(str: string);
begin
  // Stäng tabeller
//  qryLinks.Close;
//  qryBildarkiv.Close;

  // Lägg till str
  runSQL('INSERT INTO subjects(text_sv) VALUES (''' + str + ''')');

    // Öppna alla tabeller igen
  openBildarkiv;
  openLinks;
  openSubjects;
  refreshLinks;
  selectedBildarkivID:= -1;
end;

procedure TdmNas.delSubjectFromDB(subject_id: integer);
begin
  // Stäng tabeller
//  qryLinks.Close;
//  qryBildarkiv.Close;

  // Lägg till str
  runSQL('DELETE FROM subjects WHERE subject_id = ' + intToStr(subject_id));

    // Öppna alla tabeller igen
  openBildarkiv;
  openLinks;
  openSubjects;
  refreshLinks;
  selectedBildarkivID:= -1;
end;

function TdmNas.getSubjectId(text_sv: string): integer;
// Returnerar subject_id för subject med svenska texten text_sv, annars -1
var dsFix: TMyBufDataset;
begin
  result:= -1;
  try
    dsFix:= TMyBufDataset.Create(self);
    dsFix.SQL:= 'SELECT subject_id FROM subjects where text_sv = ''' + text_sv + '''';
    if not dsFix.GetLoopia then
      exit;

    result:= dsFix.FieldByName('subject_id').AsInteger;
  finally
    dsFix.Free;
  end;
end;

function TdmNas.subjectIsLinked(subject_id: integer; linkTblName: string): boolean;
// Returnerar true om subject_id refereras i linkTblName, annars false
var dsFix: TMyBufDataset;
begin
  result:= false;
  try
    dsFix:= TMyBufDataset.Create(self);
    dsFix.SQL:= 'SELECT * FROM ' + linkTblName + ' where subject_id = ' + intToStr(subject_id);
    if not dsFix.GetLoopia then
      exit;

    result:= dsFix.RecordCount > 0;
  finally
    dsFix.Free;
  end;
end;

procedure TdmNas.gotoNextEmptyQuestion;
begin
(*
  qryQuestion.Next;
  while (qryLinks.RecordCount > 0) and (not qryQuestion.EOF) do
    qryQuestion.Next;
*)
end;

procedure TdmNas.gotoRec(original_filnamn: string);
// Gå till post med valt filnamn och spara bildarkiv_id för denna post
begin

  if dsBildarkiv.Locate('original_filnamn', original_filnamn, []) then
  begin
    selectedBildarkivID:= dsBildarkiv.FieldByName('bildarkiv_id').AsInteger;
    refreshLinks;
  end;
end;

procedure TdmNas.SaveLinks;
var i: integer;
    sql: string;
begin
  if selectedBildarkivID < 0 then exit;

  // Radera befintliga länkar för denna bild
  sql:= 'delete from subject_bildarkiv_links where bildarkiv_id = ' + intToStr(selectedBildarkivID);

// sql:= 'INSERT INTO tmp_test (id) VALUES (456)';
  runSql(sql);

  // Spara de nya länkarna för denna fråga
  if Length(selectedSubjects) > 0 then
  begin
    sql:= 'INSERT INTO subject_bildarkiv_links (subject_id, bildarkiv_id) VALUES ';
    for i:=0 to Length(selectedSubjects)-1 do
    begin
      sql:= sql + '(' + intToStr(selectedSubjects[i].subject_id) + ', ' + intToStr(selectedBildarkivID) + ')';
      if i < Length(selectedSubjects)-1 then
        sql:= sql + ', ';
    end;
    runSql(sql);
  end;

  // Öppna alla tabeller igen
//  openBildarkiv;
//  openLinks;
//  openSubjects;
//  refreshLinks;
//  selectedBildarkivID:= -1;
end;

procedure TdmNas.Save(ImgFileNames: TStringList);
// Spara filnamn på bildfiler till databasen.
var i: integer;
    query: string;
begin
  if ImgFileNames.Count > 0 then
    for i:=0 to ImgFileNames.Count-1 do
    begin
      query:= 'INSERT INTO bildarkiv (original_filnamn) VALUES (''' +
              ImgFileNames.Strings[i] + ''')';
      try
        runSql(query);
      except
        // Dubbletter får inte sparas
      end;
    end;
end;

procedure TdmNas.Read(var ImgFileInfo: TDbFileInfoArr);
// Returnera filnamn på bildfiler från databasen.
var i: integer;
    ds: TMyBufDataset;
begin
  try
    i:= 0;
    SetLength(ImgFileInfo, i);

    ds:= TMyBufDataset.Create(self);
    ds.SQL:= 'SELECT bildarkiv_id, original_filnamn, app_filnamn FROM bildarkiv ORDER BY original_filnamn';
    if not ds.GetLoopia then
      exit;

    ds.First;
    while not ds.EOF do
    begin
      inc(i);
      SetLength(ImgFileInfo, i);
      ImgFileInfo[i-1].bildarkiv_id:= ds.FieldByName('bildarkiv_id').AsInteger;
      ImgFileInfo[i-1].original_filnamn:= ds.FieldByName('original_filnamn').AsString;
      ImgFileInfo[i-1].app_filnamn:= ds.FieldByName('app_filnamn').AsString;
      ImgFileInfo[i-1].subjects_linked:= false;
      ds.next;
    end;
//    qryFix.Close;
    chkImgLinkStatus(ImgFileInfo);
  finally
    ds.Free;
  end;
end;

procedure TdmNas.chkImgLinkStatus(var ImgFileInfo: TDbFileInfoArr);
// Kontrollera vilka av bilderna i ImgFileInfo som har minst en länk till en rubrik
var i: integer;
    ds: TMyBufDataset;
begin
  try
    ds:= TMyBufDataset.Create(self);
    ds.SQL:= 'SELECT bildarkiv_id FROM subject_bildarkiv_links GROUP BY bildarkiv_id';
    if not ds.GetLoopia then
      exit;

    for i:=0 to High(ImgFileInfo) do
      ImgFileInfo[i].subjects_linked:= ds.Locate('bildarkiv_id', ImgFileInfo[i].bildarkiv_id, []);
  finally
    ds.Free;
  end;
end;

procedure TdmNas.DataModuleDestroy(Sender: TObject);
begin
  dsBildarkiv.Free;
  dsLinks.Free;
  dsSubjects.Free;

  qryLinks.Close;
  qryBildarkiv.Close;
  qrySubjects.Close;
  qryFix.Close;
  MySQL57NasConnection.Close;
end;

end.

