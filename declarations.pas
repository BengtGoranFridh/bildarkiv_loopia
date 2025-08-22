unit declarations;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type

TSubject = record
  subject_id: integer;
  text_sv: string;
end;

TSubjectArray = array of TSubject;


(*
TBookReference = record
  startPage: integer;
  endPage: integer
end;

TBookReferenceArray = array of TBookReference;

TItemRecord = record
  itemText: string;
  bookRefs: TBookReferenceArray;
end;

TItemRecordArray = array of TItemRecord;
*)

implementation

end.

