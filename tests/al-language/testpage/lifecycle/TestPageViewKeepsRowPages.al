// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/methods-auto/testpage/testpage-view-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: none; the definitions below are what TestPageViewKeepsRow.al measures. BC versions: 27.5+
// local object: a stored and a temporary source with the same rows
table 87952 "TP View Row Day"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; Day; Integer) { }
    }

    keys
    {
        key(PK; Day) { Clustered = true; }
    }
}

// Rows 1 to 60; a page that holds no position yet starts on the row the test chose.
// local object: the log and the start row are shared by a page and its test
codeunit 87952 "TP View Row Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        StartDay: Integer;

    procedure Start(NewStartDay: Integer)
    begin
        StartDay := NewStartDay;
        Entries := '';
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    // what was logged since the last call; the middle of a long log is left out
    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
        if StrLen(Result) > 60 then
            Result := CopyStr(Result, 1, 24) + '~' + Format(StrLen(Result)) + '~' + CopyStr(Result, StrLen(Result) - 20);
    end;

    procedure Find(var Row: Record "TP View Row Day" temporary; var Pos: Integer; Which: Text) Found: Boolean
    var
        i: Integer;
    begin
        if Pos = 0 then
            Pos := StartDay;
        for i := 1 to StrLen(Which) do
            if not Found then
                case Which[i] of
                    '=':
                        Found := true;
                    '>':
                        Found := Move(Pos, 1);
                    '<':
                        Found := Move(Pos, -1);
                    '-':
                        begin
                            Pos := 1;
                            Found := true;
                        end;
                    '+':
                        begin
                            Pos := 60;
                            Found := true;
                        end;
                end;
        if Found then
            Fill(Row, Pos);
        Add('F' + Which + Format(Pos));
    end;

    procedure Next(var Row: Record "TP View Row Day" temporary; var Pos: Integer; Steps: Integer) Moved: Integer
    begin
        Pos := Row.Day;
        Moved := Pos + Steps;
        if Moved < 1 then
            Moved := 1;
        if Moved > 60 then
            Moved := 60;
        Moved -= Pos;
        if Moved <> 0 then begin
            Pos += Moved;
            Fill(Row, Pos);
        end;
        Add('N' + Format(Steps) + ':' + Format(Moved));
    end;

    local procedure Move(var Pos: Integer; Step: Integer): Boolean
    begin
        if not (Pos + Step in [1 .. 60]) then
            exit(false);
        Pos += Step;
        exit(true);
    end;

    local procedure Fill(var Row: Record "TP View Row Day" temporary; Day: Integer)
    begin
        if Row.Get(Day) then
            exit;
        Row.Init();
        Row.Day := Day;
        Row.Insert();
    end;
}

// local object: a list whose OnFindRecord remembers the last row read and answers `=` with it
page 87952 "TP View Row Remembers"
{
    PageType = List;
    SourceTable = "TP View Row Day";
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Day; Rec.Day) { }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Log.Find(Rec, Pos, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Log.Next(Rec, Pos, Steps));
    end;

    trigger OnAfterGetRecord()
    begin
        Pos := Rec.Day;
        Log.Add('R' + Format(Rec.Day));
    end;

    var
        Log: Codeunit "TP View Row Log";
        Pos: Integer;
}

// local object: a list whose OnFindRecord answers `=` with the row of Rec
page 87953 "TP View Row Follows"
{
    PageType = List;
    SourceTable = "TP View Row Day";
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Day; Rec.Day) { }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        if (Which = '=') and (Rec.Day <> 0) then
            Pos := Rec.Day;
        exit(Log.Find(Rec, Pos, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Log.Next(Rec, Pos, Steps));
    end;

    trigger OnAfterGetRecord()
    begin
        Pos := Rec.Day;
        Log.Add('R' + Format(Rec.Day));
    end;

    var
        Log: Codeunit "TP View Row Log";
        Pos: Integer;
}

// local object: a list whose OnFindRecord passes the call on to Rec
page 87954 "TP View Row Plain"
{
    PageType = List;
    SourceTable = "TP View Row Day";
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Day; Rec.Day) { }
            }
        }
    }

    trigger OnFindRecord(Which: Text) Found: Boolean
    begin
        Found := Rec.Find(Which);
        Log.Add('F' + Which + Format(Rec.Day));
    end;

    trigger OnNextRecord(Steps: Integer) Moved: Integer
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N' + Format(Steps) + ':' + Format(Moved));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Day));
    end;

    var
        Log: Codeunit "TP View Row Log";
}

// local object: a list whose OnFindRecord no OnFindRecord
page 87955 "TP View Row NoFind"
{
    PageType = List;
    SourceTable = "TP View Row Day";
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Day; Rec.Day) { }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Day));
    end;

    var
        Log: Codeunit "TP View Row Log";
}
