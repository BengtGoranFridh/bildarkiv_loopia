unit picture;

{$mode objfpc}{$H+}


interface

uses
  Classes, SysUtils, sqldb, mysql57conn, FileUtil, Forms, Controls, Graphics,
  Dialogs, ExtCtrls, Buttons, Menus, LazLogger, FPImage, FPReadJPEG,
  FPHttpClient;

type

  { TfrmPicture }

  TfrmPicture = class(TForm)
    Image1: TImage;
  private
  public
    procedure LoadImageFromPHP(FileName: string);
    procedure GetImageFromPHP(FileName: string; Image: TImage);
    procedure ClearPicture;
  end;

var
  frmPicture: TfrmPicture;

implementation

const url = 'http://bildarkiv.trafikappar.se/get_img.php';

{$R *.lfm}

type
  TImageDownloadThread = class(TThread)
  private
    FUrl, FExt: string;
    FImage: TImage;
    FPicture: TPicture;
  protected
    procedure Execute; override;
    procedure UpdateImage;
  public
    constructor Create(AImage: TImage; const AURL, AExt: string);
    destructor Destroy; override;
  end;

constructor TImageDownloadThread.Create(AImage: TImage; const AURL, AExt: string);
begin
  inherited Create(False); // Starta direkt
  FreeOnTerminate := True;
  FImage := AImage;
  FUrl := AURL;
  FExt := AExt;
  FPicture := TPicture.Create;
end;

destructor TImageDownloadThread.Destroy;
begin
  FPicture.Free;
  inherited Destroy;
end;

procedure TImageDownloadThread.Execute;
var
  Http: TFPHttpClient;
  Stream: TMemoryStream;
begin
  Http := TFPHttpClient.Create(nil);
  Stream := TMemoryStream.Create;
  try
    Http.Get(FUrl, Stream);
    Stream.Position := 0;
    FPicture.LoadFromStreamWithFileExt(Stream, FExt);
    Synchronize(@UpdateImage);
  finally
    Stream.Free;
    Http.Free;
  end;
end;

procedure TImageDownloadThread.UpdateImage;
begin
  FImage.Picture.Assign(FPicture);
end;

procedure TfrmPicture.LoadImageFromPHP(FileName: string);
var AURL, FileExt: string;
begin
  AURL:= url + '?name=' + FileName;
  FileExt:= ExtractFileExt(FileName);
  TImageDownloadThread.Create(Image1, AURL, FileExt);
end;

procedure TfrmPicture.GetImageFromPHP(FileName: string; Image: TImage);
// Returnerar bilden (objektet Image) till anropande procedure
var AURL, FileExt: string;
begin
  AURL:= url + '?name=' + FileName;
  FileExt:= ExtractFileExt(FileName);
  TImageDownloadThread.Create(Image, AURL, FileExt);
end;

procedure TfrmPicture.ClearPicture;
begin
  Image1.Picture.Clear;
end;

end.

