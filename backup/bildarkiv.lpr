program bildarkiv;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}{$IFDEF UseCThreads}
  cthreads,
  {$ENDIF}{$ENDIF}
  Interfaces, // this includes the LCL widgetset
  Forms, indylaz, main, datamodule_nas, picture, search, Kryptering, memdslaz,
  MyBufDataset, sok_bilder, unit1;

{$R *.res}

begin
  RequireDerivedFormResource:=True;
  Application.Initialize;
  Application.CreateForm(TfrmMain, frmMain);
  Application.CreateForm(TdmNas, dmNas);
  Application.CreateForm(TfrmPicture, frmPicture);
  Application.CreateForm(TfrmSearch, frmSearch);
  Application.CreateForm(TfrmSokBilder, frmSokBilder);
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.

