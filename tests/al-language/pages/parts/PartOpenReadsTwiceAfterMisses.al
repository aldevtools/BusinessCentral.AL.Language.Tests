// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the tables LT SF Day Row and LT SF Day Host of testpage/PnF06FindListMoves.al; own
//   walker codeunit 68139, own pages 68140 to 68144 (copies of the parts and hosts of
//   PartOpenReadsTwiceAfterHostCalls.al), test codeunit 68140
// local object: what the calls after the open read are what the tests measure.
// Probe (al-runner issue 10741, review of runner PR 11654): the three cells of PartOpenReadsTwiceOpenPage.al whose OnOpenPage
//   ends with FindFirst or Get, after their second read: a host GoToRecord and GoToKey to a row the table does not hold,
//   another value typed into the host's field, the part's First then Previous (no row before), and the part's Next then
//   the host's First. Each then Close. The host table has one row `A`.
//   The log is that of the walker of PartOpenReadsTwiceOpenPage.al: a whole window of 40 rows from day d is written W<d>;.
// BC versions: 27-29

codeunit 68139 "PAG HM Walker"
{
    // SingleInstance: the parts and the test share the log and the settings a test makes. The position stays in the part's
    // own variable.
    SingleInstance = true;

    var
        Entries: Text;
        Updates: Integer;
        Saves: Boolean;
        KeepRows: Boolean;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;

    // The part's procedure calls CurrPage.Update(NewSaves) NewUpdates times and empties its rows unless NewKeepRows.
    procedure SetAsk(NewUpdates: Integer; NewSaves: Boolean; NewKeepRows: Boolean)
    begin
        Updates := NewUpdates;
        Saves := NewSaves;
        KeepRows := NewKeepRows;
    end;

    procedure AskedUpdates(): Integer
    begin
        exit(Updates);
    end;

    procedure AskedSaves(): Boolean
    begin
        exit(Saves);
    end;

    procedure KeepsRows(): Boolean
    begin
        exit(KeepRows);
    end;

    procedure DayNo(Day: Date): Integer
    begin
        exit(Day - DMY2Date(1, 1, 2030) + 1);
    end;

    procedure DayOf(No: Integer): Date
    begin
        exit(DMY2Date(1, 1, 2030) + No - 1);
    end;

    procedure Find(var Row: Record "LT SF Day Row" temporary; var Pos: Date; Which: Text): Boolean
    var
        i: Integer;
        No: Integer;
        Found: Boolean;
    begin
        if Pos = 0D then
            Pos := DayOf(30);
        No := DayNo(Pos);
        for i := 1 to StrLen(Which) do
            if not Found then
                case Which[i] of
                    '=':
                        Found := (No >= 1) and (No <= 60);
                    '>':
                        if No < 60 then begin
                            No += 1;
                            Found := true;
                        end;
                    '<':
                        if No > 1 then begin
                            No -= 1;
                            Found := true;
                        end;
                    '-':
                        begin
                            No := 1;
                            Found := true;
                        end;
                    '+':
                        begin
                            No := 60;
                            Found := true;
                        end;
                end;
        if Found then begin
            Pos := DayOf(No);
            Fill(Row, Pos);
        end;
        Add('F(' + Which + ')=' + YesNo(Found) + ':' + Format(DayNo(Pos)));
        exit(Found);
    end;

    procedure Next(var Row: Record "LT SF Day Row" temporary; var Pos: Date; Steps: Integer): Integer
    var
        No: Integer;
        Target: Integer;
    begin
        Pos := Row.Day;
        No := DayNo(Pos);
        Target := No + Steps;
        if Target < 1 then
            Target := 1;
        if Target > 60 then
            Target := 60;
        if Target <> No then begin
            Pos := DayOf(Target);
            Fill(Row, Pos);
        end;
        Add('N(' + Format(Steps) + ')=' + Format(Target - No) + ':' + Format(DayNo(Pos)));
        exit(Target - No);
    end;

    local procedure Fill(var Row: Record "LT SF Day Row" temporary; Day: Date)
    begin
        if not Row.Get(Day) then begin
            Row.Init();
            Row.Day := Day;
            Row."Day No." := DayNo(Day);
            Row.Insert();
        end;
    end;

    local procedure YesNo(Value: Boolean): Text
    begin
        if Value then
            exit('Y');
        exit('N');
    end;
}

page 68140 "PAG HM First Part"
{
    PageType = ListPart;
    SourceTable = "LT SF Day Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Day No."; Rec."Day No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        No: Integer;
    begin
        for No := 28 to 32 do begin
            Rec.Init();
            Rec.Day := Walker.DayOf(No);
            Rec."Day No." := No;
            Rec.Insert();
        end;
        Rec.FindFirst();
        Walker.Add('O' + Format(Walker.DayNo(Rec.Day)));
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Walker.Find(Rec, Pos, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Walker.Next(Rec, Pos, Steps));
    end;

    trigger OnAfterGetRecord()
    begin
        Pos := Rec.Day;
        Walker.Add('R' + Format(Walker.DayNo(Rec.Day)));
    end;

    var
        Walker: Codeunit "PAG HM Walker";
        Pos: Date;

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

page 68141 "PAG HM Get Part"
{
    PageType = ListPart;
    SourceTable = "LT SF Day Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Day No."; Rec."Day No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        No: Integer;
    begin
        for No := 28 to 32 do begin
            Rec.Init();
            Rec.Day := Walker.DayOf(No);
            Rec."Day No." := No;
            Rec.Insert();
        end;
        Rec.Get(Walker.DayOf(29));
        Walker.Add('O' + Format(Walker.DayNo(Rec.Day)));
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Walker.Find(Rec, Pos, Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Walker.Next(Rec, Pos, Steps));
    end;

    trigger OnAfterGetRecord()
    begin
        Pos := Rec.Day;
        Walker.Add('R' + Format(Walker.DayNo(Rec.Day)));
    end;

    var
        Walker: Codeunit "PAG HM Walker";
        Pos: Date;

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

page 68142 "PAG HM First Card Host"
{
    PageType = Card;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "PAG HM First Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

page 68143 "PAG HM Get Card Host"
{
    PageType = Card;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "PAG HM Get Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

page 68144 "PAG HM First Host"
{
    PageType = ListPlus;
    SourceTable = "LT SF Day Host";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "PAG HM First Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

codeunit 68140 "PAG HM After Misses Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG HM Walker";
    begin
        HostRow.DeleteAll();
        HostRow.Code := 'A';
        HostRow.Insert();
        Walker.SetAsk(1, false, false);
        Walker.Take();
        Observer.Discard();
    end;

    local procedure Warm()
    var
        Walker: Codeunit "PAG HM Walker";
    begin
        Walker.Take();
    end;

    local procedure Cleanup()
    var
        HostRow: Record "LT SF Day Host";
    begin
        HostRow.DeleteAll();
    end;

    local procedure MovesWindow(Day: Integer) Result: Text
    var
        i: Integer;
    begin
        Result := 'R' + Format(Day) + ';';
        for i := Day + 1 to Day + 19 do
            Result += 'N(1)=1:' + Format(i) + ';R' + Format(i) + ';';
        Result += 'R' + Format(Day) + ';';
        for i := Day - 1 downto Day - 20 do
            Result += 'N(-1)=-1:' + Format(i) + ';R' + Format(i) + ';';
    end;

    local procedure MovesSqueeze(Log: Text) Result: Text
    var
        Day: Integer;
    begin
        Result := Log;
        for Day := 21 to 40 do
            Result := Result.Replace(MovesWindow(Day), 'W' + Format(Day) + ';');
    end;

    [Test]
    procedure OpenView_CardFindFirst_HostGoToRecordMissing_Close()
    var
        Walker: Codeunit "PAG HM Walker";
        HostRow: Record "LT SF Day Host";
        Host: TestPage "PAG HM First Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        HostRow.Code := 'ZZ';
        Moved := Host.GoToRecord(HostRow);
        Observer.Observe('Host GoToRecord', Format(Moved) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardFindFirst_HostGoToKeyMissing_Close()
    var
        Walker: Codeunit "PAG HM Walker";
        Host: TestPage "PAG HM First Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.GoToKey('ZZ');
        Observer.Observe('Host GoToKey', Format(Moved) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardFindFirst_HostTypeOtherCode_Close()
    var
        Walker: Codeunit "PAG HM Walker";
        HostRow: Record "LT SF Day Host";
        Host: TestPage "PAG HM First Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Code.SetValue('B');
        Moved := true;
        Observer.Observe('type Code', Format(Moved) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Observer.Observe('rows after type', Format(HostRow.Get('A')) + '|' + Format(HostRow.Get('B')) + '|' + Format(HostRow.Count()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Observer.Observe('rows after close', Format(HostRow.Get('A')) + '|' + Format(HostRow.Get('B')) + '|' + Format(HostRow.Count()));
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardFindFirst_PartFirstThenPrevious_Close()
    var
        Walker: Codeunit "PAG HM Walker";
        Host: TestPage "PAG HM First Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.First();
        Observer.Observe('First', Format(Moved) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Previous();
        Observer.Observe('Previous', Format(Moved) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardFindFirst_PartNextThenHostFirst_Close()
    var
        Walker: Codeunit "PAG HM Walker";
        Host: TestPage "PAG HM First Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Next', Format(Moved) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.First();
        Observer.Observe('Host First', Format(Moved) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardGetDay29_HostGoToRecordMissing_Close()
    var
        Walker: Codeunit "PAG HM Walker";
        HostRow: Record "LT SF Day Host";
        Host: TestPage "PAG HM Get Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        HostRow.Code := 'ZZ';
        Moved := Host.GoToRecord(HostRow);
        Observer.Observe('Host GoToRecord', Format(Moved) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardGetDay29_HostGoToKeyMissing_Close()
    var
        Walker: Codeunit "PAG HM Walker";
        Host: TestPage "PAG HM Get Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.GoToKey('ZZ');
        Observer.Observe('Host GoToKey', Format(Moved) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardGetDay29_HostTypeOtherCode_Close()
    var
        Walker: Codeunit "PAG HM Walker";
        HostRow: Record "LT SF Day Host";
        Host: TestPage "PAG HM Get Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Code.SetValue('B');
        Moved := true;
        Observer.Observe('type Code', Format(Moved) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Observer.Observe('rows after type', Format(HostRow.Get('A')) + '|' + Format(HostRow.Get('B')) + '|' + Format(HostRow.Count()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Observer.Observe('rows after close', Format(HostRow.Get('A')) + '|' + Format(HostRow.Get('B')) + '|' + Format(HostRow.Count()));
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardGetDay29_PartFirstThenPrevious_Close()
    var
        Walker: Codeunit "PAG HM Walker";
        Host: TestPage "PAG HM Get Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.First();
        Observer.Observe('First', Format(Moved) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Previous();
        Observer.Observe('Previous', Format(Moved) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure OpenView_CardGetDay29_PartNextThenHostFirst_Close()
    var
        Walker: Codeunit "PAG HM Walker";
        Host: TestPage "PAG HM Get Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Next', Format(Moved) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.First();
        Observer.Observe('Host First', Format(Moved) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_HostGoToRecordMissing_Close()
    var
        Walker: Codeunit "PAG HM Walker";
        HostRow: Record "LT SF Day Host";
        Host: TestPage "PAG HM First Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        HostRow.Code := 'ZZ';
        Moved := Host.GoToRecord(HostRow);
        Observer.Observe('Host GoToRecord', Format(Moved) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_HostGoToKeyMissing_Close()
    var
        Walker: Codeunit "PAG HM Walker";
        Host: TestPage "PAG HM First Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.GoToKey('ZZ');
        Observer.Observe('Host GoToKey', Format(Moved) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_HostTypeOtherCode_Close()
    var
        Walker: Codeunit "PAG HM Walker";
        HostRow: Record "LT SF Day Host";
        Host: TestPage "PAG HM First Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Code.SetValue('B');
        Moved := true;
        Observer.Observe('type Code', Format(Moved) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Observer.Observe('rows after type', Format(HostRow.Get('A')) + '|' + Format(HostRow.Get('B')) + '|' + Format(HostRow.Count()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Observer.Observe('rows after close', Format(HostRow.Get('A')) + '|' + Format(HostRow.Get('B')) + '|' + Format(HostRow.Count()));
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_PartFirstThenPrevious_Close()
    var
        Walker: Codeunit "PAG HM Walker";
        Host: TestPage "PAG HM First Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.First();
        Observer.Observe('First', Format(Moved) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Previous();
        Observer.Observe('Previous', Format(Moved) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Finish();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_PartNextThenHostFirst_Close()
    var
        Walker: Codeunit "PAG HM Walker";
        Host: TestPage "PAG HM First Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Next', Format(Moved) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.First();
        Observer.Observe('Host First', Format(Moved) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Finish();
    end;
}
