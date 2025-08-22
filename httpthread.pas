unit httpthread;

{$mode ObjFPC}{$H+}

INTERFACE
uses
  SysUtils, Classes, IdHTTP;

type
  THTTPThread = class(TThread)
  private
    FURL: string;
    FResponse: string;
  public
    constructor Create(const AURL: string);
    procedure Execute; override;
    property Response: string read FResponse;
  end;

IMPLEMENTATION

{ THTTPThread }

constructor THTTPThread.Create(const AURL: string);
begin
  inherited Create(False); // Skapar tråden och startar den omedelbart
  FURL := AURL;
end;

procedure THTTPThread.Execute;
var
  HTTP: TIdHTTP;
begin
  HTTP := TIdHTTP.Create;
  try
    try
      FResponse := HTTP.Get(FURL);
    except
      on E: Exception do
        FResponse := 'Error: ' + E.Message;
    end;
  finally
    HTTP.Free;
  end;
end;

end.
