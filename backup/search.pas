unit search;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, FileUtil, Forms, Controls, Graphics, Dialogs, ExtCtrls,
  StdCtrls, datamodule_nas;

type

  { TfrmSearch }

  TfrmSearch = class(TForm)
    btnSave: TButton;
    eSearchStart: TEdit;
    eSearch: TEdit;
    eSearchStop: TEdit;
    Label1: TLabel;
    listBoxSubjects: TListBox;
    Panel1: TPanel;
    procedure btnSaveClick(Sender: TObject);
    procedure eSearchChange(Sender: TObject);
    procedure eSearchStartChange(Sender: TObject);
    procedure eSearchStopChange(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure listBoxSubjectsDblClick(Sender: TObject);
    procedure listBoxSubjectsEnter(Sender: TObject);
  private
    FReturnValue: TStringList;
    valSelected:boolean;
    procedure findSubjects;
    procedure saveList;
  public
    function selNewSubjects: TStringList;
  end;

var
  frmSearch: TfrmSearch;

implementation

{$R *.lfm}

{ TfrmSearch }

// Sök och returnera ett eller flera subject (rubriker) som passar till bilden
// OBS! Anroparen är ansvarig för att frigöra minnet för den returnerade listan.
function TfrmSearch.selNewSubjects: TStringList;
begin
  try
    FReturnValue:= TStringList.Create;
    valSelected:= false;
    findSubjects;
    ShowModal;
    Result:= FReturnValue;
    eSearch.SelectAll;
    eSearch.SetFocus;
  except
    FReturnValue.Free;  // Frigör minnet om något går fel
    raise;              // Återkasta undantaget
  end;

end;

procedure TfrmSearch.eSearchChange(Sender: TObject);
begin
  findSubjects;
end;

procedure TfrmSearch.eSearchStartChange(Sender: TObject);
begin
  findSubjects;
end;

procedure TfrmSearch.eSearchStopChange(Sender: TObject);
begin
  findSubjects;
end;

procedure TfrmSearch.findSubjects;
var i: integer;
begin
  valSelected:= false;
  listBoxSubjects.Clear;
  dmNas.refreshSearchSubjects(eSearchStart.Text + eSearch.Text + eSearchStop.Text, ListBoxSubjects.Items);
end;

procedure TfrmSearch.saveList;
// Spara markerade rubriker i FReturnValue
var i: integer;
begin
  valSelected:= false;
  for i:=0 to listBoxSubjects.Items.Count-1 do
  begin
    if ListBoxSubjects.Selected[i] then
    begin
      FReturnValue.Add(ListBoxSubjects.Items[i]);
      ListBoxSubjects.Selected[i]:= false;
    end;
  end;
end;

procedure TfrmSearch.btnSaveClick(Sender: TObject);
begin
  saveList;
  close;
end;

procedure TfrmSearch.listBoxSubjectsDblClick(Sender: TObject);
begin
  saveList;
  close;
end;

procedure TfrmSearch.listBoxSubjectsEnter(Sender: TObject);
begin
  valSelected:= true;
end;

procedure TfrmSearch.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  if valSelected then
    if MessageDlg('Question', 'Spara ändringar?', mtConfirmation,
      [mbYes, mbNo],0) = mrYes then
        saveList;
end;

end.

