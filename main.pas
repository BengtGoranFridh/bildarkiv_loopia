unit main;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, sqldb, mysql57conn, FileUtil, Forms, Controls, Graphics,
  Dialogs, StdCtrls, ExtCtrls, Grids, Buttons, Menus, IdHTTP, datamodule_nas,
  picture, search, Types, LazLogger, FPImage, FPReadJPEG,
  IdComponent, bufdataset, MyBufDataset, sok_bilder;

const jsonTmpFile = 'tmpFile.json';
      url = 'http://bildarkiv.trafikappar.se/';


type

  { TfrmMain }

  TfrmMain = class(TForm)
    btnUpdateDb: TButton;
    btnLoadGrid: TButton;
    btnLoadSubject: TButton;
    btnDelSubject: TButton;
    btnSearch: TButton;
    btnSokBilder: TButton;
    grdBilder: TStringGrid;
    Label1: TLabel;
    Label3: TLabel;
    Label5: TLabel;
    lblRecNo: TLabel;
    listBoxSelectedSubjects: TListBox;
    listBoxSubjects: TListBox;
    miRubrikerSidor: TMenuItem;
    miValdaRubrikerSidor: TMenuItem;
    pnlBottom: TPanel;
    pnlChanged: TPanel;
    pnlTop: TPanel;
    PopupRubriker: TPopupMenu;
    PopupValdaRubriker: TPopupMenu;
    procedure btnDelSubjectClick(Sender: TObject);
    procedure btnLoadGridClick(Sender: TObject);
    procedure btnLoadSubjectClick(Sender: TObject);
    procedure btnSearchClick(Sender: TObject);
    procedure btnSelectDirClick(Sender: TObject);
    procedure btnSokBilderClick(Sender: TObject);
    procedure btnUpdateDbClick(Sender: TObject);
    procedure eBildkatalogChange(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormPaint(Sender: TObject);
    procedure grdBilderBeforeSelection(Sender: TObject; aCol, aRow: Integer);
    procedure grdBilderDblClick(Sender: TObject);
    procedure grdBilderDrawCell(Sender: TObject; aCol, aRow: Integer;
      aRect: TRect; aState: TGridDrawState);
    procedure listBoxSelectedSubjectsDblClick(Sender: TObject);
    procedure listBoxSubjectsDblClick(Sender: TObject);
    procedure MenuItem1Click(Sender: TObject);
  private
    linksChanged: Boolean;
    FileList: TStringList;         // Lista över bildfiler i katalogen
    DbFileList: TDbFileInfoArr;    // Info om motsvarande filer i databasen
    function  getItemIndex(listBox: TListBox; str: String): integer;
    procedure sortItems(listBox: TListBox);
    procedure getSubjectList;
    procedure chkSave;
    procedure loadGrid;
    function  foundInDb(filename: string): boolean;
    function  foundOnDisk(filename: string): boolean;
    function  hasLinks(rowNo: integer; imgFileName: string): boolean;
    procedure selectPicture(rowNo: integer);
    function  getListBoxSubjectsIndex(str: string): integer;
  public

  end;

const
  IMG_DIR_NAME = '/home/bengt/LazarusProjects/Trafikappar/Redigera bildarkiv/bildkatalog.txt';

var
  frmMain: TfrmMain;
  frmPainted: Boolean;

implementation

{$R *.lfm}

{ TfrmMain }

procedure TfrmMain.FormCreate(Sender: TObject);
begin
  frmPainted:= false;
  FileList:= TStringList.Create;
  randomize;
end;

procedure TfrmMain.FormPaint(Sender: TObject);
begin
  if not frmPainted then
  begin
    frmPainted:= true;
    btnUpdateDb.Enabled:= false;
    btnLoadSubject.Enabled:= false;
    btnDelSubject.Enabled:= false;
    btnSearch.Enabled:= false;
    grdBilder.RowCount:= 1;
    dmNas.openDB;
    linksChanged:= false;
  end;
end;

procedure TfrmMain.grdBilderBeforeSelection(Sender: TObject; aCol, aRow: Integer);
// Flytt till rad som ännu ej valts med DblClick
begin
  chkSave;
  // Nollställ rubriker och bilder
  frmPicture.ClearPicture;
  frmPicture.Visible:= false;
  listBoxSubjects.Clear;
  listBoxSelectedSubjects.Clear;
  btnLoadSubject.Enabled:= false;
  btnDelSubject.Enabled:= false;
  btnSearch.Enabled:= false;
end;

procedure TfrmMain.grdBilderDblClick(Sender: TObject);
begin
  selectPicture(grdBilder.Row);
end;

procedure TfrmMain.grdBilderDrawCell(Sender: TObject; aCol, aRow: Integer;
  aRect: TRect; aState: TGridDrawState);
// Markera de rader bilder som är länkade till minst en rubrik
begin
  with TStringGrid(Sender), Canvas do
  begin
    if (aRow > 0) and (aCol = 1) then     // Kontrollera om det inte är rubrikraden och att det är col 1
    begin
        if hasLinks(aRow, Cells[aCol, aRow]) then
        begin
          Font.Color:= clLime;
          TextOut(aRect.Left + 2, aRect.Top + 2, Cells[aCol, aRow]);
        end;
    end;
  end;
end;

procedure TfrmMain.selectPicture(rowNo: integer);
var fName: string;
begin
  if grdBilder.RowCount > rowNo then
  begin
    chkSave;
    fName:= grdBilder.Cells[0, rowNo];
    dmNas.gotoRec(fName);
    getSubjectList;
    frmPicture.LoadImageFromPHP(fName);
    frmPicture.Caption:= fName;
    if not frmPicture.IsVisible then
      frmPicture.Show;
  end;
end;

procedure TfrmMain.listBoxSelectedSubjectsDblClick(Sender: TObject);
// Flytta markerat subject tillbaka till Subjects
var str: String;
    i: Integer;
begin
  if listBoxSelectedSubjects.Items.Count < 1 then
    exit;
  str:= listBoxSelectedSubjects.Items[listBoxSelectedSubjects.ItemIndex];
  dmNas.unselectSubject(str);
  listBoxSubjects.Items.Add(listBoxSelectedSubjects.Items[listBoxSelectedSubjects.ItemIndex]);
  listBoxSelectedSubjects.Items.Delete(listBoxSelectedSubjects.ItemIndex);
  sortItems(listBoxSubjects);
  i:= getItemIndex(listBoxSubjects, str);
  if i > -1 then
    listBoxSubjects.Selected[i]:= true;
  pnlChanged.Color:= clRed;
  linksChanged:= true;
end;

procedure TfrmMain.listBoxSubjectsDblClick(Sender: TObject);
// Flytta markerat subject till SelectedSubjects
var str: String;
    i: Integer;
begin
  if listBoxSubjects.Items.Count < 1 then
    exit;

  str:= listBoxSubjects.Items[listBoxSubjects.ItemIndex];
  dmNas.selectSubject(str);
  listBoxSelectedSubjects.Items.Add(listBoxSubjects.Items[listBoxSubjects.ItemIndex]);
  listBoxSubjects.Items.Delete(listBoxSubjects.ItemIndex);
  sortItems(listBoxSelectedSubjects);
  i:= getItemIndex(listBoxSelectedSubjects, str);
  if i > -1 then
    listBoxSelectedSubjects.Selected[i]:= true;
  pnlChanged.Color:= clRed;
  linksChanged:= true;
end;

procedure TfrmMain.MenuItem1Click(Sender: TObject);
var dsFix: TMyBufDataset;
    str, qryStr: string;
    rowNo: integer;
begin
  rowNo:= grdBilder.Row;
  str:= grdBilder.Cells[1, rowNo];
  if MessageDlg('Bekräftelse', 'Vill du radera ' + str + ' från databasen?',
     mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
     exit;

  qryStr:= 'DELETE FROM bildarkiv WHERE original_filnamn = ''' + str + '''';
  try
    dsFix:= TMyBufDataset.Create(self);
    dsFix.RunLoopia(qryStr);
    btnLoadGridClick(nil);
    if grdBilder.RowCount-1 > rowNo then
      grdBilder.Row:= rowNo
    else
      grdBilder.Row:= grdBilder.RowCount-1;

  finally
    dsFix.Free;
  end;

end;

function TfrmMain.getItemIndex(listBox: TListBox; str: String): integer;
// Sök och markera str i listBox
var i: Integer;
begin
  result:= -1;
  for i:= 0 to listBox.Items.Count-1 do
    if listBox.Items[i] = str then
    begin
      result:= i;
      break;
    end;
end;

function mySort(List: TStringList; Index1, Index2: Integer): Integer;
// Sortera med PChar så det blir rätt med svenska tecken
begin
   Result := stricomp( PChar(List[Index1]), PChar(List[Index2]) );
end;

procedure TfrmMain.sortItems(listBox: TListBox);
var
   StrLst: TStringList;
begin
   StrLst := TStringList.Create;
   StrLst.Assign(listBox.Items);
   StrLst.CustomSort(@mySort);
   listBox.Items.Assign(StrLst);
   FreeAndNil(StrLst);
end;

procedure TfrmMain.getSubjectList;
var i: integer;
begin
  pnlChanged.Color:= clDefault;
  linksChanged:= false;

  listBoxSubjects.Clear;
  for i:=0 to Length(dmNas.availableSubjects)-1 do
  begin
    listBoxSubjects.Items.Add(dmNas.availableSubjects[i].text_sv);
  end;
  listBoxSelectedSubjects.Clear;
  for i:=0 to Length(dmNas.selectedSubjects)-1 do
  begin
    listBoxSelectedSubjects.Items.Add(dmNas.selectedSubjects[i].text_sv);
  end;

  btnLoadSubject.Enabled:= listBoxSubjects.Count > 0;
  btnDelSubject.Enabled:= listBoxSubjects.Count > 0;
  btnSearch.Enabled:= listBoxSubjects.Count > 0;
end;

procedure TfrmMain.btnLoadGridClick(Sender: TObject);
var ds: TMyBufDataset;
begin
  // Hämta info som finns i databasen
  dmNas.read(DbFileList);

  // Gör dir på filkatalogen
  FileList.Clear;
  try
    ds:= TMyBufDataset.Create(self);
    ds.getImgList(FileList);
    FileList.Sort;
  finally
    ds.Free;
  end;

  // Ladda gridden
  loadGrid;
end;

procedure TfrmMain.btnDelSubjectClick(Sender: TObject);
var subject_id: integer;
    subject: string;
begin
  // Hämta subject_id för valt subject
  subject:= listBoxSubjects.Items[listBoxSubjects.ItemIndex];
  subject_id:= dmNas.getSubjectId(subject);

  if MessageDlg('Bekräftelse', 'Vill du radera rubriken ' + subject + '?' +
                LineEnding + LineEnding +
                '(Följande länkfiler kontrolleras före radering:' + LineEnding + LineEnding +
                'book_str_sv31_links' + LineEnding +
                'book_str_sv34_links' + LineEnding +
                'book_str_sv36_links' + LineEnding +
                'subject_question_links' + LineEnding +
                'subject_bildarkiv_links' + LineEnding + LineEnding +
                'Har du lagt till fler länkfiler bör dessa inkluderas i programmet innan du raderar.)',
     mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
     exit;

  // Kontrollera om det refereras till detta subject i någon av länkfilerna
  if dmNas.subjectIsLinked(subject_id, 'book_str_sv31_links') or
     dmNas.subjectIsLinked(subject_id, 'book_str_sv34_links') or
     dmNas.subjectIsLinked(subject_id, 'book_str_sv36_links') or
     dmNas.subjectIsLinked(subject_id, 'subject_question_links') or
     dmNas.subjectIsLinked(subject_id, 'subject_bildarkiv_links')
  then
  begin
    showMessage('Rubriken "' + subject + '" används och kan därför inte raderas.');
    exit;
  end;

  // Utför raderingen
  dmNas.delSubjectFromDB(subject_id);
  selectPicture(grdBilder.Row);
  showMessage('Rubriken "' + subject + '" raderad.');
end;

procedure TfrmMain.btnLoadSubjectClick(Sender: TObject);
var str: string;
begin
  if InputQuery('Ny rubrik', 'Skriv in rubriktext:', str) then
  begin
    if MessageDlg('Bekräftelse', 'Vill du lägga till rubriken ' + str + '?',
       mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    begin
      dmNas.addSubjectToDB(str);
      selectPicture(grdBilder.Row);
    end;
  end;
end;

function TfrmMain.getListBoxSubjectsIndex(str: string): integer;
// Returnera index för texten str i listBoxSubjects. Annars -1.
var i: integer;
begin
  result:= -1;
  for i:=0 to listBoxSubjects.Count-1 do
    if listBoxSubjects.Items[i] = str then
      begin
        result:= i;
        break;
      end;
end;

procedure TfrmMain.btnSearchClick(Sender: TObject);
var fName: string;
    newSubjects: TStringList;
    i, k: integer;
begin
  dmNas.saveLinks;
  listBoxSubjects.Clear;
  listBoxSelectedSubjects.Clear;

//  dmNas.saveLinks;
  linksChanged:= false;
  pnlChanged.Color:= clDefault;

  fName:= grdBilder.Cells[0, grdBilder.Row];
  dmNas.gotoRec(fName);
  getSubjectList;

  // Sök/Välj fler rubriker
  try
    newSubjects:= frmSearch.selNewSubjects;       // Hämta ev. lista
    for i:=0 to newSubjects.Count-1 do
    begin
      k:= getListBoxSubjectsIndex(newSubjects[i]);
      if k > -1 then
      begin
        listBoxSubjects.Selected[k]:= true;       // Markera denna rubrik
        listBoxSubjectsDblClick(nil);             // och simulera dbl-click
      end;
    end;
  finally
    newSubjects.Free;
  end;
end;

function TfrmMain.foundInDb(filename: string): boolean;
// Returnerar true om filename finns med i DbFileList (som laddats från Db)
var i: integer;
begin
  result:= false;
  for i:=0 to Length(DbFileList)-1 do
    if (filename = DbFileList[i].original_filnamn) then
    begin
      result:= true;
      break;
    end;
end;

function TfrmMain.hasLinks(rowNo: integer; imgFileName: string): boolean;
// Returnerar true om bilden är länkad till minst en rubrik
var i: integer;
begin
  result:= false;
  for i:=0 to Length(DbFileList)-1 do
  begin
    if (imgFileName = DbFileList[i].original_filnamn) then
    begin
      result:= DbFileList[i].subjects_linked;
      break;
    end;
  end;
  DebugLn(imgFileName + '    ' + boolToStr(result));
end;

function TfrmMain.foundOnDisk(filename: string): boolean;
// Returnerar true om filename finns på disken
var i: integer;
begin
  result:= false;
  for i:=0 to FileList.Count-1 do
    if (filename = FileList[i]) then
    begin
      result:= true;
      break;
    end;
end;

procedure TfrmMain.btnSelectDirClick(Sender: TObject);
begin
end;

procedure TfrmMain.btnSokBilderClick(Sender: TObject);
begin
  frmSokBilder.ShowModal;
end;

procedure TfrmMain.btnUpdateDbClick(Sender: TObject);
begin
  Screen.Cursor := crHourGlass;
  dmNas.save(FileList);
  btnLoadGridClick(nil);
  Screen.Cursor := crDefault;
end;

procedure TfrmMain.eBildkatalogChange(Sender: TObject);
begin
end;

procedure TfrmMain.chkSave;
begin
  if linksChanged then
  begin
    if MessageDlg('Question', 'Spara ändringar?', mtConfirmation,
      [mbYes, mbNo],0) = mrYes then
      begin
        dmNas.saveLinks;
        dmNas.chkImgLinkStatus(DbFileList);
      end;
    linksChanged:= false;
    pnlChanged.Color:= clDefault;
  end;
end;

procedure TfrmMain.loadGrid;
var
  i: integer;
begin
  grdBilder.RowCount:= 1;
  // Ladda först namnet på de filer som finns i katalogen till kolumn 0.
  // Om de finns registrerade i databasen så lägg även till dem i kolumn 1.
  // Om de finns registrerade i databasen så lägg in bildarkiv_id i kolumn 2.
  for i:=0 to FileList.Count-1 do
  begin
    grdBilder.RowCount:= grdBilder.RowCount + 1;
    grdBilder.Cells[0, grdBilder.RowCount-1]:= FileList.Strings[i];
    // Om filen är registrerad i db så skriv även namnet i kolumn 1
    if foundInDb(FileList.Strings[i]) then
      grdBilder.Cells[1, grdBilder.RowCount-1]:= FileList.Strings[i];
  end;

  // Gå sedan igenom det som är registrerat i databasen och jämför med
  // innehållet i katalogen. Om det finns filer i db som saknas i katalogen
  // så lägg till dem på slutet i kolumn 1.
  for i:=0 to Length(DbFileList)-1 do
    if not foundOnDisk(DbFileList[i].original_filnamn) then
    begin
      grdBilder.RowCount:= grdBilder.RowCount + 1;
      grdBilder.Cells[1, grdBilder.RowCount-1]:= DbFileList[i].original_filnamn;
    end;

  if grdBilder.RowCount > 1 then;
  begin
    btnUpdateDb.Enabled:= true;
  end;
end;

procedure TfrmMain.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  FileList.Free;
  chkSave;
end;

end.

