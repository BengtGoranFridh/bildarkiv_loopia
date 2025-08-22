unit sok_bilder;

{$mode ObjFPC}{$H+}

interface

uses
//  StdCtrls, ExtCtrls, Graphics, Forms, FileUtil, Classes, SysUtils, Controls, Dialogs,
//  MyBufDataset;

Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
MyBufDataset, picture;


type

  { TfrmSokBilder }

  TfrmSokBilder = class(TForm)
    lblCount: TLabel;
    Label2: TLabel;
    btnShow: TButton;
    eSearchStart: TEdit;
    eSearch: TEdit;
    eSearchStop: TEdit;
    Label1: TLabel;
    listBoxSubjects: TListBox;
    Panel1: TPanel;
    ScrollBox1: TScrollBox;
    procedure btnShowClick(Sender: TObject);
    procedure eSearchChange(Sender: TObject);
    procedure eSearchStartChange(Sender: TObject);
    procedure eSearchStopChange(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  private
    dsFix: TMyBufDataset;
    procedure ChkAntal;
    procedure LaggTillBilder(Antal: Integer);

  public

  end;

var
  frmSokBilder: TfrmSokBilder;

implementation

{$R *.lfm}

{ TfrmSokBilder }

procedure TfrmSokBilder.FormCreate(Sender: TObject);
begin
  dsFix:= TMyBufDataset.Create(self);
end;

procedure TfrmSokBilder.FormDestroy(Sender: TObject);
begin
  dsFix.free;
end;

procedure TfrmSokBilder.btnShowClick(Sender: TObject);
begin
  LaggTillBilder(strToInt(lblCount.Caption));
end;

procedure TfrmSokBilder.eSearchChange(Sender: TObject);
begin
  chkAntal;
end;

procedure TfrmSokBilder.eSearchStartChange(Sender: TObject);
begin
  chkAntal;
end;

procedure TfrmSokBilder.eSearchStopChange(Sender: TObject);
begin
  chkAntal;
end;

procedure TfrmSokBilder.FormActivate(Sender: TObject);
begin
  // Rensa bort ev. gamla bilder
  while ScrollBox1.ControlCount > 0 do
  ScrollBox1.Controls[0].Free;
end;

procedure TfrmSokBilder.ChkAntal;
var str: string;
begin
  // Rensa bort ev. gamla bilder
  while ScrollBox1.ControlCount > 0 do
  ScrollBox1.Controls[0].Free;

  str:= eSearchStart.text + eSearch.Text + eSearchStop.text;
  dsFix.Clear;

  dsFix.SQL:= 'SELECT L.bildarkiv_id id, B.original_filnamn fName ' +
              'FROM subjects S ' +
              'JOIN subject_bildarkiv_links L ON S.subject_id = L.subject_id ' +
              'JOIN bildarkiv B ON L.bildarkiv_id = B.bildarkiv_id ' +
              'WHERE S.text_sv like ''' + str + ''' AND S.subject_id = L.subject_id ' +
              'GROUP BY L.bildarkiv_id, B.original_filnamn ' +
              'ORDER BY L.bildarkiv_id';
(*
  dsFix.SQL:= 'SELECT bildarkiv_id L FROM subjects S, subject_bildarkiv_links L ' +
              'WHERE S.text_sv like ''' + str + ''' AND S.subject_id = L.subject_id ' +
              'group by bildarkiv_id order by bildarkiv_id';
*)
  if not dsFix.GetLoopia then
    exit;

  lblCount.Caption:= intToStr(dsFix.RecordCount);
end;

procedure TfrmSokBilder.LaggTillBilder(Antal: Integer);
const
  BildBredd = 200;
  BildHojd = 200;
  Marginal  = 5;
  BilderPerRad = 5; // antal bilder per rad
var
  i, rad, kol: Integer;
  img: TImage;
begin
  // Rensa bort gamla bilder först (om du vill)
  while ScrollBox1.ControlCount > 0 do
    ScrollBox1.Controls[0].Free;

  dsFix.First;
  for i := 0 to Antal - 1 do
  begin
    rad := i div BilderPerRad;
    kol := i mod BilderPerRad;

    img := TImage.Create(ScrollBox1);
    img.Parent := ScrollBox1;
    img.Width := BildBredd;
    img.Height := BildHojd;
    img.Left := kol * (BildBredd + Marginal);
    img.Top := rad * (BildHojd + Marginal);
    img.Stretch := True;
    img.Proportional := True;

    // Exempel: fyll med en färg (i stället för riktig bild)
    img.Canvas.Brush.Color := RGBToColor(100 + i*10 mod 255, 150, 200);
    img.Canvas.FillRect(Rect(0,0,img.Width,img.Height));

    // Om du har en riktig bildfil:
    // img.Picture.LoadFromFile('minbild.png');

    frmPicture.GetImageFromPHP(dsFix.FieldByName('fName').AsString, img);
    dsFix.Next;
//    frmPicture.GetImageFromPHP('IMG_6518.JPG', img);
  end;
end;

end.

