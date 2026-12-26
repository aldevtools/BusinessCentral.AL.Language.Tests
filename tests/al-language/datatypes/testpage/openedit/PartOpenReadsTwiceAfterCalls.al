// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); from testpage/PnF06FindListMoves.al the tables "LT SF Day Row" (89310, temporary) and
//   "LT SF Day Host" (89311); own codeunit 69926 (the walker and log of datatypes/testpage/openedit/PartOpenReadsTwiceShapes.al, copied),
//   page 69927 (that file's find part) and page 69928 (that file's ListPlus host), test codeunit 69929
// local object: the moves of the test after the part's second read at the open are what the tests measure.
// Probe (al-runner issue 10489, review of runner PR 10509, round 3): PartOpenReadsTwiceShapes.al showed that when the
//   OnAfterGetRecord of a ListPlus host calls a procedure of its ListPart that asks CurrPage.Update(false), TestPage.OpenEdit
//   reads the part twice, and measured one move after that: the part's First, Last, Next or Previous, or the host's Next,
//   then Close. This file measures the TestPage lifecycle after that second read: two moves of the part, the part's GoToKey,
//   the host's GoToRecord, First, Last, Previous and two Nexts, and a move of the part and of the host in either order, each
//   followed by Close. Then the host's moves no test above made (review of probe PR 2118, round 1): Next on its last row,
//   GoToRecord to a row the table does not hold, GoToKey, and Previous, First and Last after a Next. Log as in
//   PartOpenReadsTwiceShapes.al, each whole window of 40 rows from day d (d, forward 19 days, d again, back 20 days) written
//   W<d>;. Each step is observed apart: what it returned, the host's row, the part's row and the log.
// Result (BC 27.5, 28.5 and 29.0 alike): each run of the host's OnAfterGetRecord by a host move asks the part's Update
//   again, and the part reads the row it stands on, OnFindRecord('=>') and its window from there (U(G);R30;F(=>)=Y:30;W30;):
//   once for First, Last, Next and Previous that land and for GoToRecord to the row it stands on; twice for GoToRecord and
//   GoToKey to the next row; three times for GoToRecord to a row the table does not hold, which answers No and stays. Next
//   on the last row and Previous on the first answer No and read nothing. The part's Next and Previous read nothing; its
//   First and GoToKey step up from the rows its open read held to day 1. Close reads the row the part stands on (R30;
//   after the host's moves, R31; after the part's Next, also when the host's Next came after it and refilled from day 31).
// Then (al-runner PR 10509, review round 3 of its third pass) what a host move refills after the test changed what the
//   part's procedure asks: each of the host's moves above with no Update, one Update(true), two and three Update(false), and
//   two and three Update(true); the host's Next and GoToRecord to the second row with the rows kept, and after the part's
//   Next to day 31 with the rows emptied or kept. And the part's Next 18 to 21 times and Previous 19 to 22 times, then
//   Close: the last rows its window holds and the first moves past them.
// Result (BC 27.5, 28.5 and 29.0 alike but one shape): each host read that asks any of these Updates refills the part
//   once, as one Update(false) does, with the rows emptied or kept and from the row the part stands on
//   (U(G);R30;F(=>)=Y:30;W30;, after the part's Next U(G);R31;F(=>)=Y:31;W31;): once for the moves that land on one row,
//   twice for GoToRecord and GoToKey to the second row, three times for GoToRecord to a row the table does not hold; Next on
//   the last row and Previous on the first answer No and read nothing. With no Update and the rows kept, no version reads
//   the part (U(G); per host read). With no Update and the rows emptied, BC 29.0 refills the part on each host read and BC
//   27.5 and 28.5 read nothing of it (#if BC29PLUS). Close reads the row the part stands on (R30;, R31; after the part's
//   Next). On this file's cell the part's Next 18 times lands on day 48 and reads nothing; the 19th, onto the last row the
//   window holds, reads days 48 and 49 and on to day 60 and past it (R48;R49;N(1)=1:50;...;N(1)=0:60;), and the 20th and
//   21st land on days 50 and 51 reading nothing. Previous 19 and 20 times land on days 11 and 10 reading nothing; the 21st,
//   on the top row the window holds, steps up to day 1 (N(-1)=-1:9;R9;...;N(-1)=0:1;), answers No and stays on day 10, and a
//   22nd lands on day 9. Close reads the row the part stands on (R48; to R51;, R11;, R10;, R9;), nothing after Previous 20
//   times, whose own read ended on day 10.
// Then (al-runner PR 10509, review round 4 of its third pass) the host's other moves above with the rows kept, each with
//   no Update, one Update(true) and two Update(false); and after a host Next or GoToRecord to the second row whose read asks
//   no Update and empties or keeps the part's rows, the part's Next, Previous, First, Last, 19 Next or 21 Previous, then
//   Close.
// Result (BC 27.5, 28.5 and 29.0 alike but one shape): with the rows kept every host move reads the part as above: no
//   Update reads nothing of it (U(G); per host read), and one Update(true) or two Update(false) refill it once per host read
//   (twice for GoToKey, three times for GoToRecord to a missing row, which answers No); Next on the only row and Previous on
//   the first answer No and read nothing. After a host read with no Update the part moves as it did before the host move,
//   rows emptied or kept, on every version: Next and Previous land on days 31 and 29 and read nothing; First reads day 30,
//   then day 10 and steps up to day 1 (R30;R10;N(-1)=-1:9;R9;...;N(-1)=0:1;); Last reads day 30, then day 49 and on to day 60
//   and past it (R30;R49;N(1)=1:50;...;N(1)=0:60;); 19 Next read on to day 60 and land on day 49; 21 Previous step up, land
//   on day 10. Close reads the row the part stands on (R31;, R29;, R49;, R10;), nothing after First or Last. The one
//   difference is the host read itself, with the rows emptied: BC 29.0 refills the part, BC 27.5 and 28.5 read nothing of it
//   (#if BC29PLUS).
// BC versions: 27-29

// The walker and log of PartOpenReadsTwiceShapes.al, a copy of this file's own (a SingleInstance codeunit serves one test codeunit).
codeunit 69926 "PAG OC Walker"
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

// PartOpenReadsTwiceShapes.al's find part on this file's walker.
page 69927 "PAG OC Find Part"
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
        Walker: Codeunit "PAG OC Walker";
        Pos: Date;

    procedure Ask(Who: Text)
    var
        i: Integer;
    begin
        Walker.Add('U(' + Who + ')');
        if not Walker.KeepsRows() then
            Rec.DeleteAll();
        for i := 1 to Walker.AskedUpdates() do
            CurrPage.Update(Walker.AskedSaves());
    end;
}

// PartOpenReadsTwiceShapes.al's ListPlus host: its OnAfterGetRecord calls the part's procedure.
page 69928 "PAG OC Host"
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
            part(Lines; "PAG OC Find Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

codeunit 69929 "PAG OC After Open Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    // Host rows A, B, C (Rows of them); the part's procedure asks one Update(false) and empties its rows.
    local procedure Initialize(Rows: Integer)
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        i: Integer;
    begin
        HostRow.DeleteAll();
        for i := 1 to Rows do begin
            HostRow.Code := CopyStr('ABC', i, 1);
            HostRow.Insert();
        end;
        Walker.SetAsk(1, false, false);
        Walker.Take();
    end;

    // The part's Next onto the last row its window holds (day 49) after the second read: it reads days 48 and 49, then on to
    // day 60 and past it.
    local procedure ReadOnToDaySixty() Result: Text
    var
        Day: Integer;
    begin
        Result := 'R48;R49;';
        for Day := 50 to 60 do
            Result += 'N(1)=1:' + Format(Day) + ';R' + Format(Day) + ';';
        Result += 'N(1)=0:60;';
    end;

    // The part's Previous on the top row its window holds (day 10) after the second read: each step up to day 1 (Next(-1)).
    local procedure StepUpPastDayTen() Result: Text
    var
        Day: Integer;
    begin
        for Day := 9 downto 1 do
            Result += 'N(-1)=-1:' + Format(Day) + ';R' + Format(Day) + ';';
        Result += 'N(-1)=0:1;';
    end;

    // The part's Last on the rows its window holds after the second read: it reads day 49, then on to day 60 and past it.
    local procedure ReadFromDayFortyNineToSixty() Result: Text
    var
        Day: Integer;
    begin
        Result := 'R49;';
        for Day := 50 to 60 do
            Result += 'N(1)=1:' + Format(Day) + ';R' + Format(Day) + ';';
        Result += 'N(1)=0:60;';
    end;

    // One step of the test: what it returned, the host's row, the part's row and the log.
    local procedure Step(Name: Text; Moved: Boolean; var Host: TestPage "PAG OC Host")
    var
        Walker: Codeunit "PAG OC Walker";
    begin
        Observer.Observe(Name, Format(Moved) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
    end;

    // The window the part reads from day Day: day Day, forward 19 days, day Day again, back 20 days.
    local procedure Window(Day: Integer) Result: Text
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

    // The log with each whole window from days 21 to 40 written W<day>; (the whole log does not fit one observation).
    local procedure Squeeze(Log: Text) Result: Text
    var
        Day: Integer;
    begin
        Result := Log;
        for Day := 21 to 40 do
            Result := Result.Replace(Window(Day), 'W' + Format(Day) + ';');
    end;

    // The open: the part's open read on day 30, then its second read.
    local procedure OpenReads(): Text
    begin
        exit('U(G);F(=><)=Y:30;W30;' + ReadAgain(30));
    end;

    // The part's read after the host asked its Update: the row it stands on, OnFindRecord('=>'), its window from there.
    local procedure ReadAgain(Day: Integer): Text
    begin
        exit('R' + Format(Day) + ';F(=>)=Y:' + Format(Day) + ';W' + Format(Day) + ';');
    end;

    // The part's step up from the rows its open read held to day 1.
    local procedure StepUpToDayOne() Result: Text
    var
        Day: Integer;
    begin
        Result := 'R30;R10;';
        for Day := 9 downto 1 do
            Result += 'N(-1)=-1:' + Format(Day) + ';R' + Format(Day) + ';';
        Result += 'N(-1)=0:1;';
    end;

    // GoToRecord, kept apart so an error it raises is observed.
    [TryFunction]
    local procedure TryGoToRecord(var Host: TestPage "PAG OC Host"; HostRow: Record "LT SF Day Host"; var Moved: Boolean)
    begin
        Moved := Host.GoToRecord(HostRow);
    end;

    // Initialize deletes the host rows too; this keeps the table empty for the other files that use it.
    local procedure Cleanup()
    var
        HostRow: Record "LT SF Day Host";
    begin
        HostRow.DeleteAll();
    end;

    // Two host rows: GoToRecord to the second, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSecondRow_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|' + OpenReads());
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);' + ReadAgain(30) + 'U(G);' + ReadAgain(30));
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // Two host rows: GoToRecord to the row it stands on, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSameRow_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        HostRow.Get('A');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(A)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|' + OpenReads());
        Observer.Expect('GoToRecord(A)', 'Yes|A|30|U(G);' + ReadAgain(30));
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // Three host rows: GoToRecord to the second, the host's Next, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordThenNext_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(3);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|' + OpenReads());
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);' + ReadAgain(30) + 'U(G);' + ReadAgain(30));
        Observer.Expect('Next', 'Yes|C|30|U(G);' + ReadAgain(30));
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // Three host rows: the host's Next, GoToRecord back to the first, then Close.
    [Test]
    procedure OpenEdit_HostNextThenGoToRecord_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(3);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Next();
        Step('Next', Moved, Host);
        HostRow.Get('A');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(A)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|' + OpenReads());
        Observer.Expect('Next', 'Yes|B|30|U(G);' + ReadAgain(30));
        Observer.Expect('GoToRecord(A)', 'Yes|A|30|U(G);' + ReadAgain(30));
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // Three host rows: the host's Next twice, then Close.
    [Test]
    procedure OpenEdit_HostNextTwice_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(3);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|' + OpenReads());
        Observer.Expect('Next', 'Yes|B|30|U(G);' + ReadAgain(30));
        Observer.Expect('Next', 'Yes|C|30|U(G);' + ReadAgain(30));
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // Two host rows: the host's First on the first row, then Close.
    [Test]
    procedure OpenEdit_HostFirst_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.First();
        Step('First', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|' + OpenReads());
        Observer.Expect('First', 'Yes|A|30|U(G);' + ReadAgain(30));
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // Three host rows: the host's Last, then Close.
    [Test]
    procedure OpenEdit_HostLast_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(3);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Last();
        Step('Last', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|' + OpenReads());
        Observer.Expect('Last', 'Yes|C|30|U(G);' + ReadAgain(30));
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // Two host rows: the host's Previous on the first row, then Close.
    [Test]
    procedure OpenEdit_HostPrevious_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Previous();
        Step('Previous', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|' + OpenReads());
        Observer.Expect('Previous', 'No|A|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // The part's Next twice, then Close.
    [Test]
    procedure OpenEdit_PartNextTwice_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|' + OpenReads());
        Observer.Expect('Lines.Next', 'Yes|A|31|');
        Observer.Expect('Lines.Next', 'Yes|A|32|');
        Observer.Expect('close', 'R32;');
        Observer.Verify();
    end;

    // The part's Previous twice, then Close.
    [Test]
    procedure OpenEdit_PartPreviousTwice_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.Previous();
        Step('Lines.Previous', Moved, Host);
        Moved := Host.Lines.Previous();
        Step('Lines.Previous', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|' + OpenReads());
        Observer.Expect('Lines.Previous', 'Yes|A|29|');
        Observer.Expect('Lines.Previous', 'Yes|A|28|');
        Observer.Expect('close', 'R28;');
        Observer.Verify();
    end;

    // The part's Next, then its Previous, then Close.
    [Test]
    procedure OpenEdit_PartNextThenPrevious_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Moved := Host.Lines.Previous();
        Step('Lines.Previous', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|' + OpenReads());
        Observer.Expect('Lines.Next', 'Yes|A|31|');
        Observer.Expect('Lines.Previous', 'Yes|A|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // The part's First, then its Next, then Close.
    [Test]
    procedure OpenEdit_PartFirstThenNext_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.First();
        Step('Lines.First', Moved, Host);
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|' + OpenReads());
        Observer.Expect('Lines.First', 'Yes|A|1|' + StepUpToDayOne());
        Observer.Expect('Lines.Next', 'Yes|A|2|');
        Observer.Expect('close', 'R2;');
        Observer.Verify();
    end;

    // The part's GoToKey to day 35, then Close.
    [Test]
    procedure OpenEdit_PartGoToKey_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.GoToKey(Walker.DayOf(35));
        Step('Lines.GoToKey(35)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|' + OpenReads());
        Observer.Expect('Lines.GoToKey(35)', 'Yes|A|35|' + StepUpToDayOne());
        Observer.Expect('close', 'R35;');
        Observer.Verify();
    end;

    // Two host rows: the host's Next, then the part's Next, then Close.
    [Test]
    procedure OpenEdit_HostNextThenPartNext_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|' + OpenReads());
        Observer.Expect('Next', 'Yes|B|30|U(G);' + ReadAgain(30));
        Observer.Expect('Lines.Next', 'Yes|B|31|');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // Two host rows: the part's Next, then the host's Next, then Close.
    [Test]
    procedure OpenEdit_PartNextThenHostNext_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|' + OpenReads());
        Observer.Expect('Lines.Next', 'Yes|A|31|');
        Observer.Expect('Next', 'Yes|B|31|U(G);' + ReadAgain(31));
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // One host row: the host's Next on it, then Close.
    [Test]
    procedure OpenEdit_HostNextOnLastRow_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|' + OpenReads());
        Observer.Expect('Next', 'No|A|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // Two host rows: the host's Next to the second, Next again on it, then Close.
    [Test]
    procedure OpenEdit_HostNextPastLastRow_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.Next();
        Step('Next again', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|' + OpenReads());
        Observer.Expect('Next', 'Yes|B|30|U(G);' + ReadAgain(30));
        Observer.Expect('Next again', 'No|B|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // Two host rows: GoToRecord to a row the table does not hold, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordMissingRow_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        HostRow.Code := 'Z';
        if TryGoToRecord(Host, HostRow, Moved) then
            Step('GoToRecord(Z)', Moved, Host)
        else begin
            Observer.ObserveError('GoToRecord(Z)');
            Step('after', false, Host);
        end;
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|' + OpenReads());
        Observer.Expect('GoToRecord(Z)', 'No|A|30|U(G);' + ReadAgain(30) + 'U(G);' + ReadAgain(30) + 'U(G);' + ReadAgain(30));
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // Two host rows: the host's GoToKey to the second, then Close.
    [Test]
    procedure OpenEdit_HostGoToKey_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.GoToKey('B');
        Step('GoToKey(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|' + OpenReads());
        Observer.Expect('GoToKey(B)', 'Yes|B|30|U(G);' + ReadAgain(30) + 'U(G);' + ReadAgain(30));
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // Two host rows: the host's Next, then Previous back to the first, then Close.
    [Test]
    procedure OpenEdit_HostNextThenPrevious_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.Previous();
        Step('Previous', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|' + OpenReads());
        Observer.Expect('Next', 'Yes|B|30|U(G);' + ReadAgain(30));
        Observer.Expect('Previous', 'Yes|A|30|U(G);' + ReadAgain(30));
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // Three host rows: the host's Next, then First, then Close.
    [Test]
    procedure OpenEdit_HostNextThenFirst_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(3);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.First();
        Step('First', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|' + OpenReads());
        Observer.Expect('Next', 'Yes|B|30|U(G);' + ReadAgain(30));
        Observer.Expect('First', 'Yes|A|30|U(G);' + ReadAgain(30));
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // Three host rows: the host's Next, then Last, then Close.
    [Test]
    procedure OpenEdit_HostNextThenLast_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(3);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.Last();
        Step('Last', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|' + OpenReads());
        Observer.Expect('Next', 'Yes|B|30|U(G);' + ReadAgain(30));
        Observer.Expect('Last', 'Yes|C|30|U(G);' + ReadAgain(30));
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update; the host's Next, then Close.
    [Test]
    procedure OpenEdit_HostNext_AsksNoUpdate_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
#if BC29PLUS
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
#else
        Observer.Expect('Next', 'Yes|B|30|U(G);');
#endif
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks one Update(true); the host's Next, then Close.
    [Test]
    procedure OpenEdit_HostNext_AsksUpdateTrue_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(1, true, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks two Update(false); the host's Next, then Close.
    [Test]
    procedure OpenEdit_HostNext_AsksTwoUpdates_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, false, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks two Update(true); the host's Next, then Close.
    [Test]
    procedure OpenEdit_HostNext_AsksTwoUpdateTrue_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, true, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks three Update(false); the host's Next, then Close.
    [Test]
    procedure OpenEdit_HostNext_AsksThreeUpdates_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(3, false, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks three Update(true); the host's Next, then Close.
    [Test]
    procedure OpenEdit_HostNext_AsksThreeUpdateTrue_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(3, true, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 3 host rows: after the open the procedure asks no Update; the host's Next twice over three host rows, then Close.
    [Test]
    procedure OpenEdit_HostNextTwice_AsksNoUpdate_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(3);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.Next();
        Step('Next again', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
#if BC29PLUS
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
#else
        Observer.Expect('Next', 'Yes|B|30|U(G);');
#endif
#if BC29PLUS
        Observer.Expect('Next again', 'Yes|C|30|U(G);R30;F(=>)=Y:30;W30;');
#else
        Observer.Expect('Next again', 'Yes|C|30|U(G);');
#endif
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 3 host rows: after the open the procedure asks one Update(true); the host's Next twice over three host rows, then Close.
    [Test]
    procedure OpenEdit_HostNextTwice_AsksUpdateTrue_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(3);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(1, true, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.Next();
        Step('Next again', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next again', 'Yes|C|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 3 host rows: after the open the procedure asks two Update(false); the host's Next twice over three host rows, then Close.
    [Test]
    procedure OpenEdit_HostNextTwice_AsksTwoUpdates_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(3);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, false, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.Next();
        Step('Next again', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next again', 'Yes|C|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 3 host rows: after the open the procedure asks two Update(true); the host's Next twice over three host rows, then Close.
    [Test]
    procedure OpenEdit_HostNextTwice_AsksTwoUpdateTrue_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(3);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, true, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.Next();
        Step('Next again', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next again', 'Yes|C|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 3 host rows: after the open the procedure asks three Update(false); the host's Next twice over three host rows, then Close.
    [Test]
    procedure OpenEdit_HostNextTwice_AsksThreeUpdates_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(3);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(3, false, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.Next();
        Step('Next again', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next again', 'Yes|C|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 3 host rows: after the open the procedure asks three Update(true); the host's Next twice over three host rows, then Close.
    [Test]
    procedure OpenEdit_HostNextTwice_AsksThreeUpdateTrue_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(3);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(3, true, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.Next();
        Step('Next again', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next again', 'Yes|C|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update; the host's GoToRecord to the row it stands on, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSameRow_AsksNoUpdate_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, false);
        Walker.Take();
        HostRow.Get('A');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(A)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
#if BC29PLUS
        Observer.Expect('GoToRecord(A)', 'Yes|A|30|U(G);R30;F(=>)=Y:30;W30;');
#else
        Observer.Expect('GoToRecord(A)', 'Yes|A|30|U(G);');
#endif
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks one Update(true); the host's GoToRecord to the row it stands on, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSameRow_AsksUpdateTrue_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(1, true, false);
        Walker.Take();
        HostRow.Get('A');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(A)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(A)', 'Yes|A|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks two Update(false); the host's GoToRecord to the row it stands on, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSameRow_AsksTwoUpdates_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, false, false);
        Walker.Take();
        HostRow.Get('A');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(A)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(A)', 'Yes|A|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks two Update(true); the host's GoToRecord to the row it stands on, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSameRow_AsksTwoUpdateTrue_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, true, false);
        Walker.Take();
        HostRow.Get('A');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(A)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(A)', 'Yes|A|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks three Update(false); the host's GoToRecord to the row it stands on, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSameRow_AsksThreeUpdates_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(3, false, false);
        Walker.Take();
        HostRow.Get('A');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(A)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(A)', 'Yes|A|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks three Update(true); the host's GoToRecord to the row it stands on, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSameRow_AsksThreeUpdateTrue_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(3, true, false);
        Walker.Take();
        HostRow.Get('A');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(A)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(A)', 'Yes|A|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update; the host's GoToRecord to the second row, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSecondRow_AsksNoUpdate_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, false);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
#if BC29PLUS
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
#else
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);U(G);');
#endif
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks one Update(true); the host's GoToRecord to the second row, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSecondRow_AsksUpdateTrue_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(1, true, false);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks two Update(false); the host's GoToRecord to the second row, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSecondRow_AsksTwoUpdates_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, false, false);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks two Update(true); the host's GoToRecord to the second row, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSecondRow_AsksTwoUpdateTrue_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, true, false);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks three Update(false); the host's GoToRecord to the second row, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSecondRow_AsksThreeUpdates_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(3, false, false);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks three Update(true); the host's GoToRecord to the second row, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSecondRow_AsksThreeUpdateTrue_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(3, true, false);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update; the host's GoToRecord to a row the table does not hold, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordMissingRow_AsksNoUpdate_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, false);
        Walker.Take();
        HostRow.Code := 'Z';
        if TryGoToRecord(Host, HostRow, Moved) then
            Step('GoToRecord(Z)', Moved, Host)
        else begin
            Observer.ObserveError('GoToRecord(Z)');
            Step('after', false, Host);
        end;
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
#if BC29PLUS
        Observer.Expect('GoToRecord(Z)', 'No|A|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
#else
        Observer.Expect('GoToRecord(Z)', 'No|A|30|U(G);U(G);U(G);');
#endif
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks one Update(true); the host's GoToRecord to a row the table does not hold, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordMissingRow_AsksUpdateTrue_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(1, true, false);
        Walker.Take();
        HostRow.Code := 'Z';
        if TryGoToRecord(Host, HostRow, Moved) then
            Step('GoToRecord(Z)', Moved, Host)
        else begin
            Observer.ObserveError('GoToRecord(Z)');
            Step('after', false, Host);
        end;
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(Z)', 'No|A|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks two Update(false); the host's GoToRecord to a row the table does not hold, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordMissingRow_AsksTwoUpdates_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, false, false);
        Walker.Take();
        HostRow.Code := 'Z';
        if TryGoToRecord(Host, HostRow, Moved) then
            Step('GoToRecord(Z)', Moved, Host)
        else begin
            Observer.ObserveError('GoToRecord(Z)');
            Step('after', false, Host);
        end;
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(Z)', 'No|A|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks two Update(true); the host's GoToRecord to a row the table does not hold, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordMissingRow_AsksTwoUpdateTrue_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, true, false);
        Walker.Take();
        HostRow.Code := 'Z';
        if TryGoToRecord(Host, HostRow, Moved) then
            Step('GoToRecord(Z)', Moved, Host)
        else begin
            Observer.ObserveError('GoToRecord(Z)');
            Step('after', false, Host);
        end;
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(Z)', 'No|A|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks three Update(false); the host's GoToRecord to a row the table does not hold, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordMissingRow_AsksThreeUpdates_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(3, false, false);
        Walker.Take();
        HostRow.Code := 'Z';
        if TryGoToRecord(Host, HostRow, Moved) then
            Step('GoToRecord(Z)', Moved, Host)
        else begin
            Observer.ObserveError('GoToRecord(Z)');
            Step('after', false, Host);
        end;
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(Z)', 'No|A|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks three Update(true); the host's GoToRecord to a row the table does not hold, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordMissingRow_AsksThreeUpdateTrue_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(3, true, false);
        Walker.Take();
        HostRow.Code := 'Z';
        if TryGoToRecord(Host, HostRow, Moved) then
            Step('GoToRecord(Z)', Moved, Host)
        else begin
            Observer.ObserveError('GoToRecord(Z)');
            Step('after', false, Host);
        end;
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(Z)', 'No|A|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update; the host's GoToKey to the second row, then Close.
    [Test]
    procedure OpenEdit_HostGoToKey_AsksNoUpdate_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, false);
        Walker.Take();
        Moved := Host.GoToKey('B');
        Step('GoToKey(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
#if BC29PLUS
        Observer.Expect('GoToKey(B)', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
#else
        Observer.Expect('GoToKey(B)', 'Yes|B|30|U(G);U(G);');
#endif
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks one Update(true); the host's GoToKey to the second row, then Close.
    [Test]
    procedure OpenEdit_HostGoToKey_AsksUpdateTrue_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(1, true, false);
        Walker.Take();
        Moved := Host.GoToKey('B');
        Step('GoToKey(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToKey(B)', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks two Update(false); the host's GoToKey to the second row, then Close.
    [Test]
    procedure OpenEdit_HostGoToKey_AsksTwoUpdates_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, false, false);
        Walker.Take();
        Moved := Host.GoToKey('B');
        Step('GoToKey(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToKey(B)', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks two Update(true); the host's GoToKey to the second row, then Close.
    [Test]
    procedure OpenEdit_HostGoToKey_AsksTwoUpdateTrue_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, true, false);
        Walker.Take();
        Moved := Host.GoToKey('B');
        Step('GoToKey(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToKey(B)', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks three Update(false); the host's GoToKey to the second row, then Close.
    [Test]
    procedure OpenEdit_HostGoToKey_AsksThreeUpdates_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(3, false, false);
        Walker.Take();
        Moved := Host.GoToKey('B');
        Step('GoToKey(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToKey(B)', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks three Update(true); the host's GoToKey to the second row, then Close.
    [Test]
    procedure OpenEdit_HostGoToKey_AsksThreeUpdateTrue_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(3, true, false);
        Walker.Take();
        Moved := Host.GoToKey('B');
        Step('GoToKey(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToKey(B)', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update; the host's Next, then Previous, then Close.
    [Test]
    procedure OpenEdit_HostNextThenPrevious_AsksNoUpdate_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.Previous();
        Step('Previous', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
#if BC29PLUS
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
#else
        Observer.Expect('Next', 'Yes|B|30|U(G);');
#endif
#if BC29PLUS
        Observer.Expect('Previous', 'Yes|A|30|U(G);R30;F(=>)=Y:30;W30;');
#else
        Observer.Expect('Previous', 'Yes|A|30|U(G);');
#endif
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks one Update(true); the host's Next, then Previous, then Close.
    [Test]
    procedure OpenEdit_HostNextThenPrevious_AsksUpdateTrue_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(1, true, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.Previous();
        Step('Previous', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('Previous', 'Yes|A|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks two Update(false); the host's Next, then Previous, then Close.
    [Test]
    procedure OpenEdit_HostNextThenPrevious_AsksTwoUpdates_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, false, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.Previous();
        Step('Previous', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('Previous', 'Yes|A|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks two Update(true); the host's Next, then Previous, then Close.
    [Test]
    procedure OpenEdit_HostNextThenPrevious_AsksTwoUpdateTrue_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, true, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.Previous();
        Step('Previous', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('Previous', 'Yes|A|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks three Update(false); the host's Next, then Previous, then Close.
    [Test]
    procedure OpenEdit_HostNextThenPrevious_AsksThreeUpdates_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(3, false, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.Previous();
        Step('Previous', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('Previous', 'Yes|A|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks three Update(true); the host's Next, then Previous, then Close.
    [Test]
    procedure OpenEdit_HostNextThenPrevious_AsksThreeUpdateTrue_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(3, true, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.Previous();
        Step('Previous', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('Previous', 'Yes|A|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update; the host's Next, then First, then Close.
    [Test]
    procedure OpenEdit_HostNextThenFirst_AsksNoUpdate_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.First();
        Step('First', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
#if BC29PLUS
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
#else
        Observer.Expect('Next', 'Yes|B|30|U(G);');
#endif
#if BC29PLUS
        Observer.Expect('First', 'Yes|A|30|U(G);R30;F(=>)=Y:30;W30;');
#else
        Observer.Expect('First', 'Yes|A|30|U(G);');
#endif
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks one Update(true); the host's Next, then First, then Close.
    [Test]
    procedure OpenEdit_HostNextThenFirst_AsksUpdateTrue_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(1, true, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.First();
        Step('First', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('First', 'Yes|A|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks two Update(false); the host's Next, then First, then Close.
    [Test]
    procedure OpenEdit_HostNextThenFirst_AsksTwoUpdates_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, false, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.First();
        Step('First', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('First', 'Yes|A|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks two Update(true); the host's Next, then First, then Close.
    [Test]
    procedure OpenEdit_HostNextThenFirst_AsksTwoUpdateTrue_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, true, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.First();
        Step('First', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('First', 'Yes|A|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks three Update(false); the host's Next, then First, then Close.
    [Test]
    procedure OpenEdit_HostNextThenFirst_AsksThreeUpdates_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(3, false, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.First();
        Step('First', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('First', 'Yes|A|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks three Update(true); the host's Next, then First, then Close.
    [Test]
    procedure OpenEdit_HostNextThenFirst_AsksThreeUpdateTrue_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(3, true, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.First();
        Step('First', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('First', 'Yes|A|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update; the host's Last, then Close.
    [Test]
    procedure OpenEdit_HostLast_AsksNoUpdate_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, false);
        Walker.Take();
        Moved := Host.Last();
        Step('Last', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
#if BC29PLUS
        Observer.Expect('Last', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
#else
        Observer.Expect('Last', 'Yes|B|30|U(G);');
#endif
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks one Update(true); the host's Last, then Close.
    [Test]
    procedure OpenEdit_HostLast_AsksUpdateTrue_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(1, true, false);
        Walker.Take();
        Moved := Host.Last();
        Step('Last', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Last', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks two Update(false); the host's Last, then Close.
    [Test]
    procedure OpenEdit_HostLast_AsksTwoUpdates_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, false, false);
        Walker.Take();
        Moved := Host.Last();
        Step('Last', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Last', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks two Update(true); the host's Last, then Close.
    [Test]
    procedure OpenEdit_HostLast_AsksTwoUpdateTrue_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, true, false);
        Walker.Take();
        Moved := Host.Last();
        Step('Last', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Last', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks three Update(false); the host's Last, then Close.
    [Test]
    procedure OpenEdit_HostLast_AsksThreeUpdates_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(3, false, false);
        Walker.Take();
        Moved := Host.Last();
        Step('Last', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Last', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks three Update(true); the host's Last, then Close.
    [Test]
    procedure OpenEdit_HostLast_AsksThreeUpdateTrue_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(3, true, false);
        Walker.Take();
        Moved := Host.Last();
        Step('Last', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Last', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update; the host's First on the row it stands on, then Close.
    [Test]
    procedure OpenEdit_HostFirst_AsksNoUpdate_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, false);
        Walker.Take();
        Moved := Host.First();
        Step('First', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
#if BC29PLUS
        Observer.Expect('First', 'Yes|A|30|U(G);R30;F(=>)=Y:30;W30;');
#else
        Observer.Expect('First', 'Yes|A|30|U(G);');
#endif
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks one Update(true); the host's First on the row it stands on, then Close.
    [Test]
    procedure OpenEdit_HostFirst_AsksUpdateTrue_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(1, true, false);
        Walker.Take();
        Moved := Host.First();
        Step('First', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('First', 'Yes|A|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks two Update(false); the host's First on the row it stands on, then Close.
    [Test]
    procedure OpenEdit_HostFirst_AsksTwoUpdates_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, false, false);
        Walker.Take();
        Moved := Host.First();
        Step('First', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('First', 'Yes|A|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks two Update(true); the host's First on the row it stands on, then Close.
    [Test]
    procedure OpenEdit_HostFirst_AsksTwoUpdateTrue_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, true, false);
        Walker.Take();
        Moved := Host.First();
        Step('First', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('First', 'Yes|A|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks three Update(false); the host's First on the row it stands on, then Close.
    [Test]
    procedure OpenEdit_HostFirst_AsksThreeUpdates_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(3, false, false);
        Walker.Take();
        Moved := Host.First();
        Step('First', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('First', 'Yes|A|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks three Update(true); the host's First on the row it stands on, then Close.
    [Test]
    procedure OpenEdit_HostFirst_AsksThreeUpdateTrue_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(3, true, false);
        Walker.Take();
        Moved := Host.First();
        Step('First', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('First', 'Yes|A|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update; the host's Previous on its first row, then Close.
    [Test]
    procedure OpenEdit_HostPrevious_AsksNoUpdate_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, false);
        Walker.Take();
        Moved := Host.Previous();
        Step('Previous', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Previous', 'No|A|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks one Update(true); the host's Previous on its first row, then Close.
    [Test]
    procedure OpenEdit_HostPrevious_AsksUpdateTrue_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(1, true, false);
        Walker.Take();
        Moved := Host.Previous();
        Step('Previous', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Previous', 'No|A|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks two Update(false); the host's Previous on its first row, then Close.
    [Test]
    procedure OpenEdit_HostPrevious_AsksTwoUpdates_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, false, false);
        Walker.Take();
        Moved := Host.Previous();
        Step('Previous', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Previous', 'No|A|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks two Update(true); the host's Previous on its first row, then Close.
    [Test]
    procedure OpenEdit_HostPrevious_AsksTwoUpdateTrue_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, true, false);
        Walker.Take();
        Moved := Host.Previous();
        Step('Previous', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Previous', 'No|A|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks three Update(false); the host's Previous on its first row, then Close.
    [Test]
    procedure OpenEdit_HostPrevious_AsksThreeUpdates_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(3, false, false);
        Walker.Take();
        Moved := Host.Previous();
        Step('Previous', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Previous', 'No|A|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks three Update(true); the host's Previous on its first row, then Close.
    [Test]
    procedure OpenEdit_HostPrevious_AsksThreeUpdateTrue_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(3, true, false);
        Walker.Take();
        Moved := Host.Previous();
        Step('Previous', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Previous', 'No|A|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 1 host row: after the open the procedure asks no Update; the host's Next on its only row, then Close.
    [Test]
    procedure OpenEdit_HostNextOnLastRow_AsksNoUpdate_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'No|A|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 1 host row: after the open the procedure asks one Update(true); the host's Next on its only row, then Close.
    [Test]
    procedure OpenEdit_HostNextOnLastRow_AsksUpdateTrue_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(1, true, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'No|A|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 1 host row: after the open the procedure asks two Update(false); the host's Next on its only row, then Close.
    [Test]
    procedure OpenEdit_HostNextOnLastRow_AsksTwoUpdates_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, false, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'No|A|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 1 host row: after the open the procedure asks two Update(true); the host's Next on its only row, then Close.
    [Test]
    procedure OpenEdit_HostNextOnLastRow_AsksTwoUpdateTrue_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, true, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'No|A|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 1 host row: after the open the procedure asks three Update(false); the host's Next on its only row, then Close.
    [Test]
    procedure OpenEdit_HostNextOnLastRow_AsksThreeUpdates_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(3, false, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'No|A|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 1 host row: after the open the procedure asks three Update(true); the host's Next on its only row, then Close.
    [Test]
    procedure OpenEdit_HostNextOnLastRow_AsksThreeUpdateTrue_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(3, true, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'No|A|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and keeps its rows; the host's Next, then Close.
    [Test]
    procedure OpenEdit_HostNext_AsksNoUpdate_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, true);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks one Update(true) and keeps its rows; the host's Next, then Close.
    [Test]
    procedure OpenEdit_HostNext_AsksUpdateTrue_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(1, true, true);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks two Update(false) and keeps its rows; the host's Next, then Close.
    [Test]
    procedure OpenEdit_HostNext_AsksTwoUpdates_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, false, true);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks two Update(true) and keeps its rows; the host's Next, then Close.
    [Test]
    procedure OpenEdit_HostNext_AsksTwoUpdateTrue_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, true, true);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks three Update(false) and keeps its rows; the host's Next, then Close.
    [Test]
    procedure OpenEdit_HostNext_AsksThreeUpdates_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(3, false, true);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks three Update(true) and keeps its rows; the host's Next, then Close.
    [Test]
    procedure OpenEdit_HostNext_AsksThreeUpdateTrue_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(3, true, true);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks one Update(false) and keeps its rows; the host's GoToRecord to the second row, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSecondRow_AsksOneUpdate_KeepsRows_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(1, false, true);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and keeps its rows; the host's GoToRecord to the second row, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSecondRow_AsksNoUpdate_KeepsRows_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, true);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);U(G);');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks one Update(true) and keeps its rows; the host's GoToRecord to the second row, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSecondRow_AsksUpdateTrue_KeepsRows_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(1, true, true);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks two Update(false) and keeps its rows; the host's GoToRecord to the second row, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSecondRow_AsksTwoUpdates_KeepsRows_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, false, true);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks two Update(true) and keeps its rows; the host's GoToRecord to the second row, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSecondRow_AsksTwoUpdateTrue_KeepsRows_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, true, true);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks three Update(false) and keeps its rows; the host's GoToRecord to the second row, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSecondRow_AsksThreeUpdates_KeepsRows_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(3, false, true);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks three Update(true) and keeps its rows; the host's GoToRecord to the second row, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSecondRow_AsksThreeUpdateTrue_KeepsRows_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(3, true, true);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: the part's Next to day 31; then the procedure asks no Update; the host's Next, then Close.
    [Test]
    procedure OpenEdit_PartNextThenHostNext_AsksNoUpdate_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Walker.SetAsk(0, false, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|A|31|');
#if BC29PLUS
        Observer.Expect('Next', 'Yes|B|31|U(G);R31;F(=>)=Y:31;W31;');
#else
        Observer.Expect('Next', 'Yes|B|31|U(G);');
#endif
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // 2 host rows: the part's Next to day 31; then the procedure asks one Update(true); the host's Next, then Close.
    [Test]
    procedure OpenEdit_PartNextThenHostNext_AsksUpdateTrue_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Walker.SetAsk(1, true, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|A|31|');
        Observer.Expect('Next', 'Yes|B|31|U(G);R31;F(=>)=Y:31;W31;');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // 2 host rows: the part's Next to day 31; then the procedure asks two Update(false); the host's Next, then Close.
    [Test]
    procedure OpenEdit_PartNextThenHostNext_AsksTwoUpdates_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Walker.SetAsk(2, false, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|A|31|');
        Observer.Expect('Next', 'Yes|B|31|U(G);R31;F(=>)=Y:31;W31;');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // 2 host rows: the part's Next to day 31; then the procedure asks two Update(true); the host's Next, then Close.
    [Test]
    procedure OpenEdit_PartNextThenHostNext_AsksTwoUpdateTrue_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Walker.SetAsk(2, true, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|A|31|');
        Observer.Expect('Next', 'Yes|B|31|U(G);R31;F(=>)=Y:31;W31;');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // 2 host rows: the part's Next to day 31; then the procedure asks three Update(false); the host's Next, then Close.
    [Test]
    procedure OpenEdit_PartNextThenHostNext_AsksThreeUpdates_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Walker.SetAsk(3, false, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|A|31|');
        Observer.Expect('Next', 'Yes|B|31|U(G);R31;F(=>)=Y:31;W31;');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // 2 host rows: the part's Next to day 31; then the procedure asks three Update(true); the host's Next, then Close.
    [Test]
    procedure OpenEdit_PartNextThenHostNext_AsksThreeUpdateTrue_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Walker.SetAsk(3, true, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|A|31|');
        Observer.Expect('Next', 'Yes|B|31|U(G);R31;F(=>)=Y:31;W31;');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // 2 host rows: the part's Next to day 31; then the procedure asks one Update(false) and keeps its rows; the host's Next, then Close.
    [Test]
    procedure OpenEdit_PartNextThenHostNext_AsksOneUpdate_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Walker.SetAsk(1, false, true);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|A|31|');
        Observer.Expect('Next', 'Yes|B|31|U(G);R31;F(=>)=Y:31;W31;');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // 2 host rows: the part's Next to day 31; then the procedure asks no Update and keeps its rows; the host's Next, then Close.
    [Test]
    procedure OpenEdit_PartNextThenHostNext_AsksNoUpdate_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Walker.SetAsk(0, false, true);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|A|31|');
        Observer.Expect('Next', 'Yes|B|31|U(G);');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // 2 host rows: the part's Next to day 31; then the procedure asks one Update(true) and keeps its rows; the host's Next, then Close.
    [Test]
    procedure OpenEdit_PartNextThenHostNext_AsksUpdateTrue_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Walker.SetAsk(1, true, true);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|A|31|');
        Observer.Expect('Next', 'Yes|B|31|U(G);R31;F(=>)=Y:31;W31;');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // 2 host rows: the part's Next to day 31; then the procedure asks two Update(false) and keeps its rows; the host's Next, then Close.
    [Test]
    procedure OpenEdit_PartNextThenHostNext_AsksTwoUpdates_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Walker.SetAsk(2, false, true);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|A|31|');
        Observer.Expect('Next', 'Yes|B|31|U(G);R31;F(=>)=Y:31;W31;');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // 2 host rows: the part's Next to day 31; then the procedure asks two Update(true) and keeps its rows; the host's Next, then Close.
    [Test]
    procedure OpenEdit_PartNextThenHostNext_AsksTwoUpdateTrue_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Walker.SetAsk(2, true, true);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|A|31|');
        Observer.Expect('Next', 'Yes|B|31|U(G);R31;F(=>)=Y:31;W31;');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // 2 host rows: the part's Next to day 31; then the procedure asks three Update(false) and keeps its rows; the host's Next, then Close.
    [Test]
    procedure OpenEdit_PartNextThenHostNext_AsksThreeUpdates_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Walker.SetAsk(3, false, true);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|A|31|');
        Observer.Expect('Next', 'Yes|B|31|U(G);R31;F(=>)=Y:31;W31;');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // 2 host rows: the part's Next to day 31; then the procedure asks three Update(true) and keeps its rows; the host's Next, then Close.
    [Test]
    procedure OpenEdit_PartNextThenHostNext_AsksThreeUpdateTrue_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Walker.SetAsk(3, true, true);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|A|31|');
        Observer.Expect('Next', 'Yes|B|31|U(G);R31;F(=>)=Y:31;W31;');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // 2 host rows: the part's Next to day 31; then the procedure asks one Update(false); the host's GoToRecord to the second row, then Close.
    [Test]
    procedure OpenEdit_PartNextThenHostGoToRecordSecondRow_AsksOneUpdate_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Walker.SetAsk(1, false, false);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|A|31|');
        Observer.Expect('GoToRecord(B)', 'Yes|B|31|U(G);R31;F(=>)=Y:31;W31;U(G);R31;F(=>)=Y:31;W31;');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // 2 host rows: the part's Next to day 31; then the procedure asks no Update; the host's GoToRecord to the second row, then Close.
    [Test]
    procedure OpenEdit_PartNextThenHostGoToRecordSecondRow_AsksNoUpdate_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Walker.SetAsk(0, false, false);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|A|31|');
#if BC29PLUS
        Observer.Expect('GoToRecord(B)', 'Yes|B|31|U(G);R31;F(=>)=Y:31;W31;U(G);R31;F(=>)=Y:31;W31;');
#else
        Observer.Expect('GoToRecord(B)', 'Yes|B|31|U(G);U(G);');
#endif
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // 2 host rows: the part's Next to day 31; then the procedure asks one Update(true); the host's GoToRecord to the second row, then Close.
    [Test]
    procedure OpenEdit_PartNextThenHostGoToRecordSecondRow_AsksUpdateTrue_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Walker.SetAsk(1, true, false);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|A|31|');
        Observer.Expect('GoToRecord(B)', 'Yes|B|31|U(G);R31;F(=>)=Y:31;W31;U(G);R31;F(=>)=Y:31;W31;');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // 2 host rows: the part's Next to day 31; then the procedure asks two Update(false); the host's GoToRecord to the second row, then Close.
    [Test]
    procedure OpenEdit_PartNextThenHostGoToRecordSecondRow_AsksTwoUpdates_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Walker.SetAsk(2, false, false);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|A|31|');
        Observer.Expect('GoToRecord(B)', 'Yes|B|31|U(G);R31;F(=>)=Y:31;W31;U(G);R31;F(=>)=Y:31;W31;');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // 2 host rows: the part's Next to day 31; then the procedure asks two Update(true); the host's GoToRecord to the second row, then Close.
    [Test]
    procedure OpenEdit_PartNextThenHostGoToRecordSecondRow_AsksTwoUpdateTrue_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Walker.SetAsk(2, true, false);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|A|31|');
        Observer.Expect('GoToRecord(B)', 'Yes|B|31|U(G);R31;F(=>)=Y:31;W31;U(G);R31;F(=>)=Y:31;W31;');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // 2 host rows: the part's Next to day 31; then the procedure asks three Update(false); the host's GoToRecord to the second row, then Close.
    [Test]
    procedure OpenEdit_PartNextThenHostGoToRecordSecondRow_AsksThreeUpdates_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Walker.SetAsk(3, false, false);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|A|31|');
        Observer.Expect('GoToRecord(B)', 'Yes|B|31|U(G);R31;F(=>)=Y:31;W31;U(G);R31;F(=>)=Y:31;W31;');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // 2 host rows: the part's Next to day 31; then the procedure asks three Update(true); the host's GoToRecord to the second row, then Close.
    [Test]
    procedure OpenEdit_PartNextThenHostGoToRecordSecondRow_AsksThreeUpdateTrue_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Walker.SetAsk(3, true, false);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|A|31|');
        Observer.Expect('GoToRecord(B)', 'Yes|B|31|U(G);R31;F(=>)=Y:31;W31;U(G);R31;F(=>)=Y:31;W31;');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // 2 host rows: the part's Next to day 31; then the procedure asks one Update(false) and keeps its rows; the host's GoToRecord to the second row, then Close.
    [Test]
    procedure OpenEdit_PartNextThenHostGoToRecordSecondRow_AsksOneUpdate_KeepsRows_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Walker.SetAsk(1, false, true);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|A|31|');
        Observer.Expect('GoToRecord(B)', 'Yes|B|31|U(G);R31;F(=>)=Y:31;W31;U(G);R31;F(=>)=Y:31;W31;');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // 2 host rows: the part's Next to day 31; then the procedure asks no Update and keeps its rows; the host's GoToRecord to the second row, then Close.
    [Test]
    procedure OpenEdit_PartNextThenHostGoToRecordSecondRow_AsksNoUpdate_KeepsRows_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Walker.SetAsk(0, false, true);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|A|31|');
        Observer.Expect('GoToRecord(B)', 'Yes|B|31|U(G);U(G);');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // 2 host rows: the part's Next to day 31; then the procedure asks one Update(true) and keeps its rows; the host's GoToRecord to the second row, then Close.
    [Test]
    procedure OpenEdit_PartNextThenHostGoToRecordSecondRow_AsksUpdateTrue_KeepsRows_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Walker.SetAsk(1, true, true);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|A|31|');
        Observer.Expect('GoToRecord(B)', 'Yes|B|31|U(G);R31;F(=>)=Y:31;W31;U(G);R31;F(=>)=Y:31;W31;');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // 2 host rows: the part's Next to day 31; then the procedure asks two Update(false) and keeps its rows; the host's GoToRecord to the second row, then Close.
    [Test]
    procedure OpenEdit_PartNextThenHostGoToRecordSecondRow_AsksTwoUpdates_KeepsRows_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Walker.SetAsk(2, false, true);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|A|31|');
        Observer.Expect('GoToRecord(B)', 'Yes|B|31|U(G);R31;F(=>)=Y:31;W31;U(G);R31;F(=>)=Y:31;W31;');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // 2 host rows: the part's Next to day 31; then the procedure asks two Update(true) and keeps its rows; the host's GoToRecord to the second row, then Close.
    [Test]
    procedure OpenEdit_PartNextThenHostGoToRecordSecondRow_AsksTwoUpdateTrue_KeepsRows_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Walker.SetAsk(2, true, true);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|A|31|');
        Observer.Expect('GoToRecord(B)', 'Yes|B|31|U(G);R31;F(=>)=Y:31;W31;U(G);R31;F(=>)=Y:31;W31;');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // 2 host rows: the part's Next to day 31; then the procedure asks three Update(false) and keeps its rows; the host's GoToRecord to the second row, then Close.
    [Test]
    procedure OpenEdit_PartNextThenHostGoToRecordSecondRow_AsksThreeUpdates_KeepsRows_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Walker.SetAsk(3, false, true);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|A|31|');
        Observer.Expect('GoToRecord(B)', 'Yes|B|31|U(G);R31;F(=>)=Y:31;W31;U(G);R31;F(=>)=Y:31;W31;');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // 2 host rows: the part's Next to day 31; then the procedure asks three Update(true) and keeps its rows; the host's GoToRecord to the second row, then Close.
    [Test]
    procedure OpenEdit_PartNextThenHostGoToRecordSecondRow_AsksThreeUpdateTrue_KeepsRows_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Step('Lines.Next', Moved, Host);
        Walker.SetAsk(3, true, true);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next', 'Yes|A|31|');
        Observer.Expect('GoToRecord(B)', 'Yes|B|31|U(G);R31;F(=>)=Y:31;W31;U(G);R31;F(=>)=Y:31;W31;');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit (one host row): the part's Next 18 times, then Close.
    [Test]
    procedure OpenEdit_PartNext18Times_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        for i := 1 to 18 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x18', Format(Landed) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next x18', '18|A|48|');
        Observer.Expect('close', 'R48;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit (one host row): the part's Next 19 times, then Close.
    [Test]
    procedure OpenEdit_PartNext19Times_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        for i := 1 to 19 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x19', Format(Landed) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next x19', '19|A|49|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R49;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit (one host row): the part's Next 20 times, then Close.
    [Test]
    procedure OpenEdit_PartNext20Times_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        for i := 1 to 20 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x20', Format(Landed) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next x20', '20|A|50|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R50;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit (one host row): the part's Next 21 times, then Close.
    [Test]
    procedure OpenEdit_PartNext21Times_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        for i := 1 to 21 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x21', Format(Landed) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Next x21', '21|A|51|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R51;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit (one host row): the part's Previous 19 times, then Close.
    [Test]
    procedure OpenEdit_PartPrevious19Times_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        for i := 1 to 19 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x19', Format(Landed) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous x19', '19|A|11|');
        Observer.Expect('close', 'R11;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit (one host row): the part's Previous 20 times, then Close.
    [Test]
    procedure OpenEdit_PartPrevious20Times_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        for i := 1 to 20 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x20', Format(Landed) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous x20', '20|A|10|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit (one host row): the part's Previous 21 times, then Close.
    [Test]
    procedure OpenEdit_PartPrevious21Times_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        for i := 1 to 21 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x21', Format(Landed) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous x21', '20|A|10|' + StepUpPastDayTen());
        Observer.Expect('close', 'R10;');
        Observer.Verify();
    end;

    // After the second read on the ListPlus host by OpenEdit (one host row): the part's Previous 22 times, then Close.
    [Test]
    procedure OpenEdit_PartPrevious22Times_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Landed: Integer;
        i: Integer;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        for i := 1 to 22 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x22', Format(Landed) + '|' + Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Lines.Previous x22', '21|A|9|' + StepUpPastDayTen());
        Observer.Expect('close', 'R9;');
        Observer.Verify();
    end;

    // 3 host rows: after the open the procedure asks no Update and keeps its rows; the host's Next twice over three host rows, then Close.
    [Test]
    procedure OpenEdit_HostNextTwice_AsksNoUpdate_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(3);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, true);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.Next();
        Step('Next again', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);');
        Observer.Expect('Next again', 'Yes|C|30|U(G);');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 3 host rows: after the open the procedure asks one Update(true) and keeps its rows; the host's Next twice over three host rows, then Close.
    [Test]
    procedure OpenEdit_HostNextTwice_AsksUpdateTrue_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(3);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(1, true, true);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.Next();
        Step('Next again', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next again', 'Yes|C|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 3 host rows: after the open the procedure asks two Update(false) and keeps its rows; the host's Next twice over three host rows, then Close.
    [Test]
    procedure OpenEdit_HostNextTwice_AsksTwoUpdates_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(3);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, false, true);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.Next();
        Step('Next again', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next again', 'Yes|C|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and keeps its rows; the host's GoToRecord to the row it stands on, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSameRow_AsksNoUpdate_KeepsRows_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, true);
        Walker.Take();
        HostRow.Get('A');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(A)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(A)', 'Yes|A|30|U(G);');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks one Update(true) and keeps its rows; the host's GoToRecord to the row it stands on, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSameRow_AsksUpdateTrue_KeepsRows_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(1, true, true);
        Walker.Take();
        HostRow.Get('A');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(A)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(A)', 'Yes|A|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks two Update(false) and keeps its rows; the host's GoToRecord to the row it stands on, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSameRow_AsksTwoUpdates_KeepsRows_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, false, true);
        Walker.Take();
        HostRow.Get('A');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(A)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(A)', 'Yes|A|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and keeps its rows; the host's GoToRecord to a row the table does not hold, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordMissingRow_AsksNoUpdate_KeepsRows_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, true);
        Walker.Take();
        HostRow.Code := 'Z';
        if TryGoToRecord(Host, HostRow, Moved) then
            Step('GoToRecord(Z)', Moved, Host)
        else begin
            Observer.ObserveError('GoToRecord(Z)');
            Step('after', false, Host);
        end;
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(Z)', 'No|A|30|U(G);U(G);U(G);');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks one Update(true) and keeps its rows; the host's GoToRecord to a row the table does not hold, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordMissingRow_AsksUpdateTrue_KeepsRows_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(1, true, true);
        Walker.Take();
        HostRow.Code := 'Z';
        if TryGoToRecord(Host, HostRow, Moved) then
            Step('GoToRecord(Z)', Moved, Host)
        else begin
            Observer.ObserveError('GoToRecord(Z)');
            Step('after', false, Host);
        end;
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(Z)', 'No|A|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks two Update(false) and keeps its rows; the host's GoToRecord to a row the table does not hold, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordMissingRow_AsksTwoUpdates_KeepsRows_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, false, true);
        Walker.Take();
        HostRow.Code := 'Z';
        if TryGoToRecord(Host, HostRow, Moved) then
            Step('GoToRecord(Z)', Moved, Host)
        else begin
            Observer.ObserveError('GoToRecord(Z)');
            Step('after', false, Host);
        end;
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(Z)', 'No|A|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and keeps its rows; the host's GoToKey to the second row, then Close.
    [Test]
    procedure OpenEdit_HostGoToKey_AsksNoUpdate_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, true);
        Walker.Take();
        Moved := Host.GoToKey('B');
        Step('GoToKey(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToKey(B)', 'Yes|B|30|U(G);U(G);');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks one Update(true) and keeps its rows; the host's GoToKey to the second row, then Close.
    [Test]
    procedure OpenEdit_HostGoToKey_AsksUpdateTrue_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(1, true, true);
        Walker.Take();
        Moved := Host.GoToKey('B');
        Step('GoToKey(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToKey(B)', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks two Update(false) and keeps its rows; the host's GoToKey to the second row, then Close.
    [Test]
    procedure OpenEdit_HostGoToKey_AsksTwoUpdates_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, false, true);
        Walker.Take();
        Moved := Host.GoToKey('B');
        Step('GoToKey(B)', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToKey(B)', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and keeps its rows; the host's Next, then Previous, then Close.
    [Test]
    procedure OpenEdit_HostNextThenPrevious_AsksNoUpdate_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, true);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.Previous();
        Step('Previous', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);');
        Observer.Expect('Previous', 'Yes|A|30|U(G);');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks one Update(true) and keeps its rows; the host's Next, then Previous, then Close.
    [Test]
    procedure OpenEdit_HostNextThenPrevious_AsksUpdateTrue_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(1, true, true);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.Previous();
        Step('Previous', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('Previous', 'Yes|A|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks two Update(false) and keeps its rows; the host's Next, then Previous, then Close.
    [Test]
    procedure OpenEdit_HostNextThenPrevious_AsksTwoUpdates_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, false, true);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.Previous();
        Step('Previous', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('Previous', 'Yes|A|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and keeps its rows; the host's Next, then First, then Close.
    [Test]
    procedure OpenEdit_HostNextThenFirst_AsksNoUpdate_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, true);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.First();
        Step('First', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);');
        Observer.Expect('First', 'Yes|A|30|U(G);');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks one Update(true) and keeps its rows; the host's Next, then First, then Close.
    [Test]
    procedure OpenEdit_HostNextThenFirst_AsksUpdateTrue_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(1, true, true);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.First();
        Step('First', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('First', 'Yes|A|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks two Update(false) and keeps its rows; the host's Next, then First, then Close.
    [Test]
    procedure OpenEdit_HostNextThenFirst_AsksTwoUpdates_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, false, true);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Moved := Host.First();
        Step('First', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('First', 'Yes|A|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and keeps its rows; the host's Last, then Close.
    [Test]
    procedure OpenEdit_HostLast_AsksNoUpdate_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, true);
        Walker.Take();
        Moved := Host.Last();
        Step('Last', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Last', 'Yes|B|30|U(G);');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks one Update(true) and keeps its rows; the host's Last, then Close.
    [Test]
    procedure OpenEdit_HostLast_AsksUpdateTrue_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(1, true, true);
        Walker.Take();
        Moved := Host.Last();
        Step('Last', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Last', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks two Update(false) and keeps its rows; the host's Last, then Close.
    [Test]
    procedure OpenEdit_HostLast_AsksTwoUpdates_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, false, true);
        Walker.Take();
        Moved := Host.Last();
        Step('Last', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Last', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and keeps its rows; the host's First on the row it stands on, then Close.
    [Test]
    procedure OpenEdit_HostFirst_AsksNoUpdate_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, true);
        Walker.Take();
        Moved := Host.First();
        Step('First', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('First', 'Yes|A|30|U(G);');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks one Update(true) and keeps its rows; the host's First on the row it stands on, then Close.
    [Test]
    procedure OpenEdit_HostFirst_AsksUpdateTrue_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(1, true, true);
        Walker.Take();
        Moved := Host.First();
        Step('First', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('First', 'Yes|A|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks two Update(false) and keeps its rows; the host's First on the row it stands on, then Close.
    [Test]
    procedure OpenEdit_HostFirst_AsksTwoUpdates_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, false, true);
        Walker.Take();
        Moved := Host.First();
        Step('First', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('First', 'Yes|A|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and keeps its rows; the host's Previous on its first row, then Close.
    [Test]
    procedure OpenEdit_HostPrevious_AsksNoUpdate_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, true);
        Walker.Take();
        Moved := Host.Previous();
        Step('Previous', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Previous', 'No|A|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks one Update(true) and keeps its rows; the host's Previous on its first row, then Close.
    [Test]
    procedure OpenEdit_HostPrevious_AsksUpdateTrue_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(1, true, true);
        Walker.Take();
        Moved := Host.Previous();
        Step('Previous', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Previous', 'No|A|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks two Update(false) and keeps its rows; the host's Previous on its first row, then Close.
    [Test]
    procedure OpenEdit_HostPrevious_AsksTwoUpdates_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, false, true);
        Walker.Take();
        Moved := Host.Previous();
        Step('Previous', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Previous', 'No|A|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 1 host row: after the open the procedure asks no Update and keeps its rows; the host's Next on its only row, then Close.
    [Test]
    procedure OpenEdit_HostNextOnLastRow_AsksNoUpdate_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, true);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'No|A|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 1 host row: after the open the procedure asks one Update(true) and keeps its rows; the host's Next on its only row, then Close.
    [Test]
    procedure OpenEdit_HostNextOnLastRow_AsksUpdateTrue_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(1, true, true);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'No|A|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 1 host row: after the open the procedure asks two Update(false) and keeps its rows; the host's Next on its only row, then Close.
    [Test]
    procedure OpenEdit_HostNextOnLastRow_AsksTwoUpdates_KeepsRows_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
    begin
        Initialize(1);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(2, false, true);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'No|A|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and empties its rows; the host's Next; then the part's Next once, then Close.
    [Test]
    procedure OpenEdit_HostNext_AsksNoUpdate_ThenPartNext_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
        Landed: Integer;
        i: Integer;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        for i := 1 to 1 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
#if BC29PLUS
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
#else
        Observer.Expect('Next', 'Yes|B|30|U(G);');
#endif
        Observer.Expect('Lines.Next', '1|31|');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and empties its rows; the host's Next; then the part's Previous once, then Close.
    [Test]
    procedure OpenEdit_HostNext_AsksNoUpdate_ThenPartPrevious_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
        Landed: Integer;
        i: Integer;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        for i := 1 to 1 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
#if BC29PLUS
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
#else
        Observer.Expect('Next', 'Yes|B|30|U(G);');
#endif
        Observer.Expect('Lines.Previous', '1|29|');
        Observer.Expect('close', 'R29;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and empties its rows; the host's Next; then the part's First once, then Close.
    [Test]
    procedure OpenEdit_HostNext_AsksNoUpdate_ThenPartFirst_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
        Landed: Integer;
        i: Integer;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        for i := 1 to 1 do
            if Host.Lines.First() then
                Landed += 1;
        Observer.Observe('Lines.First', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
#if BC29PLUS
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
#else
        Observer.Expect('Next', 'Yes|B|30|U(G);');
#endif
        Observer.Expect('Lines.First', '1|1|R30;R10;' + StepUpPastDayTen());
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and empties its rows; the host's Next; then the part's Last once, then Close.
    [Test]
    procedure OpenEdit_HostNext_AsksNoUpdate_ThenPartLast_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
        Landed: Integer;
        i: Integer;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        for i := 1 to 1 do
            if Host.Lines.Last() then
                Landed += 1;
        Observer.Observe('Lines.Last', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
#if BC29PLUS
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
#else
        Observer.Expect('Next', 'Yes|B|30|U(G);');
#endif
        Observer.Expect('Lines.Last', '1|60|R30;' + ReadFromDayFortyNineToSixty());
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and empties its rows; the host's Next; then the part's Next 19 times, then Close.
    [Test]
    procedure OpenEdit_HostNext_AsksNoUpdate_ThenPartNext19Times_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
        Landed: Integer;
        i: Integer;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        for i := 1 to 19 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x19', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
#if BC29PLUS
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
#else
        Observer.Expect('Next', 'Yes|B|30|U(G);');
#endif
        Observer.Expect('Lines.Next x19', '19|49|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R49;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and empties its rows; the host's Next; then the part's Previous 21 times, then Close.
    [Test]
    procedure OpenEdit_HostNext_AsksNoUpdate_ThenPartPrevious21Times_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
        Landed: Integer;
        i: Integer;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, false);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        for i := 1 to 21 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x21', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
#if BC29PLUS
        Observer.Expect('Next', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;');
#else
        Observer.Expect('Next', 'Yes|B|30|U(G);');
#endif
        Observer.Expect('Lines.Previous x21', '20|10|' + StepUpPastDayTen());
        Observer.Expect('close', 'R10;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and keeps its rows; the host's Next; then the part's Next once, then Close.
    [Test]
    procedure OpenEdit_HostNext_AsksNoUpdate_KeepsRows_ThenPartNext_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
        Landed: Integer;
        i: Integer;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, true);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        for i := 1 to 1 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);');
        Observer.Expect('Lines.Next', '1|31|');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and keeps its rows; the host's Next; then the part's Previous once, then Close.
    [Test]
    procedure OpenEdit_HostNext_AsksNoUpdate_KeepsRows_ThenPartPrevious_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
        Landed: Integer;
        i: Integer;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, true);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        for i := 1 to 1 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);');
        Observer.Expect('Lines.Previous', '1|29|');
        Observer.Expect('close', 'R29;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and keeps its rows; the host's Next; then the part's First once, then Close.
    [Test]
    procedure OpenEdit_HostNext_AsksNoUpdate_KeepsRows_ThenPartFirst_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
        Landed: Integer;
        i: Integer;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, true);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        for i := 1 to 1 do
            if Host.Lines.First() then
                Landed += 1;
        Observer.Observe('Lines.First', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);');
        Observer.Expect('Lines.First', '1|1|R30;R10;' + StepUpPastDayTen());
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and keeps its rows; the host's Next; then the part's Last once, then Close.
    [Test]
    procedure OpenEdit_HostNext_AsksNoUpdate_KeepsRows_ThenPartLast_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
        Landed: Integer;
        i: Integer;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, true);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        for i := 1 to 1 do
            if Host.Lines.Last() then
                Landed += 1;
        Observer.Observe('Lines.Last', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);');
        Observer.Expect('Lines.Last', '1|60|R30;' + ReadFromDayFortyNineToSixty());
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and keeps its rows; the host's Next; then the part's Next 19 times, then Close.
    [Test]
    procedure OpenEdit_HostNext_AsksNoUpdate_KeepsRows_ThenPartNext19Times_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
        Landed: Integer;
        i: Integer;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, true);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        for i := 1 to 19 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x19', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);');
        Observer.Expect('Lines.Next x19', '19|49|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R49;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and keeps its rows; the host's Next; then the part's Previous 21 times, then Close.
    [Test]
    procedure OpenEdit_HostNext_AsksNoUpdate_KeepsRows_ThenPartPrevious21Times_ThenClose()
    var
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
        Landed: Integer;
        i: Integer;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, true);
        Walker.Take();
        Moved := Host.Next();
        Step('Next', Moved, Host);
        for i := 1 to 21 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x21', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|B|30|U(G);');
        Observer.Expect('Lines.Previous x21', '20|10|' + StepUpPastDayTen());
        Observer.Expect('close', 'R10;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and empties its rows; the host's GoToRecord to the second row; then the part's Next once, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSecondRow_AsksNoUpdate_ThenPartNext_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
        Landed: Integer;
        i: Integer;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, false);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        for i := 1 to 1 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
#if BC29PLUS
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
#else
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);U(G);');
#endif
        Observer.Expect('Lines.Next', '1|31|');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and empties its rows; the host's GoToRecord to the second row; then the part's Previous once, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSecondRow_AsksNoUpdate_ThenPartPrevious_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
        Landed: Integer;
        i: Integer;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, false);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        for i := 1 to 1 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
#if BC29PLUS
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
#else
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);U(G);');
#endif
        Observer.Expect('Lines.Previous', '1|29|');
        Observer.Expect('close', 'R29;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and empties its rows; the host's GoToRecord to the second row; then the part's First once, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSecondRow_AsksNoUpdate_ThenPartFirst_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
        Landed: Integer;
        i: Integer;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, false);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        for i := 1 to 1 do
            if Host.Lines.First() then
                Landed += 1;
        Observer.Observe('Lines.First', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
#if BC29PLUS
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
#else
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);U(G);');
#endif
        Observer.Expect('Lines.First', '1|1|R30;R10;' + StepUpPastDayTen());
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and empties its rows; the host's GoToRecord to the second row; then the part's Last once, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSecondRow_AsksNoUpdate_ThenPartLast_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
        Landed: Integer;
        i: Integer;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, false);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        for i := 1 to 1 do
            if Host.Lines.Last() then
                Landed += 1;
        Observer.Observe('Lines.Last', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
#if BC29PLUS
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
#else
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);U(G);');
#endif
        Observer.Expect('Lines.Last', '1|60|R30;' + ReadFromDayFortyNineToSixty());
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and empties its rows; the host's GoToRecord to the second row; then the part's Next 19 times, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSecondRow_AsksNoUpdate_ThenPartNext19Times_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
        Landed: Integer;
        i: Integer;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, false);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        for i := 1 to 19 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x19', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
#if BC29PLUS
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
#else
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);U(G);');
#endif
        Observer.Expect('Lines.Next x19', '19|49|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R49;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and empties its rows; the host's GoToRecord to the second row; then the part's Previous 21 times, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSecondRow_AsksNoUpdate_ThenPartPrevious21Times_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
        Landed: Integer;
        i: Integer;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, false);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        for i := 1 to 21 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x21', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
#if BC29PLUS
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);R30;F(=>)=Y:30;W30;U(G);R30;F(=>)=Y:30;W30;');
#else
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);U(G);');
#endif
        Observer.Expect('Lines.Previous x21', '20|10|' + StepUpPastDayTen());
        Observer.Expect('close', 'R10;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and keeps its rows; the host's GoToRecord to the second row; then the part's Next once, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSecondRow_AsksNoUpdate_KeepsRows_ThenPartNext_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
        Landed: Integer;
        i: Integer;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, true);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        for i := 1 to 1 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);U(G);');
        Observer.Expect('Lines.Next', '1|31|');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and keeps its rows; the host's GoToRecord to the second row; then the part's Previous once, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSecondRow_AsksNoUpdate_KeepsRows_ThenPartPrevious_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
        Landed: Integer;
        i: Integer;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, true);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        for i := 1 to 1 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);U(G);');
        Observer.Expect('Lines.Previous', '1|29|');
        Observer.Expect('close', 'R29;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and keeps its rows; the host's GoToRecord to the second row; then the part's First once, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSecondRow_AsksNoUpdate_KeepsRows_ThenPartFirst_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
        Landed: Integer;
        i: Integer;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, true);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        for i := 1 to 1 do
            if Host.Lines.First() then
                Landed += 1;
        Observer.Observe('Lines.First', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);U(G);');
        Observer.Expect('Lines.First', '1|1|R30;R10;' + StepUpPastDayTen());
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and keeps its rows; the host's GoToRecord to the second row; then the part's Last once, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSecondRow_AsksNoUpdate_KeepsRows_ThenPartLast_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
        Landed: Integer;
        i: Integer;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, true);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        for i := 1 to 1 do
            if Host.Lines.Last() then
                Landed += 1;
        Observer.Observe('Lines.Last', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);U(G);');
        Observer.Expect('Lines.Last', '1|60|R30;' + ReadFromDayFortyNineToSixty());
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and keeps its rows; the host's GoToRecord to the second row; then the part's Next 19 times, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSecondRow_AsksNoUpdate_KeepsRows_ThenPartNext19Times_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
        Landed: Integer;
        i: Integer;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, true);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        for i := 1 to 19 do
            if Host.Lines.Next() then
                Landed += 1;
        Observer.Observe('Lines.Next x19', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);U(G);');
        Observer.Expect('Lines.Next x19', '19|49|' + ReadOnToDaySixty());
        Observer.Expect('close', 'R49;');
        Observer.Verify();
    end;

    // 2 host rows: after the open the procedure asks no Update and keeps its rows; the host's GoToRecord to the second row; then the part's Previous 21 times, then Close.
    [Test]
    procedure OpenEdit_HostGoToRecordSecondRow_AsksNoUpdate_KeepsRows_ThenPartPrevious21Times_ThenClose()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG OC Walker";
        Host: TestPage "PAG OC Host";
        Moved: Boolean;
        Landed: Integer;
        i: Integer;
    begin
        Initialize(2);
        Host.OpenEdit();
        Observer.Observe('open', Host.Code.Value() + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Walker.SetAsk(0, false, true);
        Walker.Take();
        HostRow.Get('B');
        Moved := Host.GoToRecord(HostRow);
        Step('GoToRecord(B)', Moved, Host);
        for i := 1 to 21 do
            if Host.Lines.Previous() then
                Landed += 1;
        Observer.Observe('Lines.Previous x21', Format(Landed) + '|' + Host.Lines."Day No.".Value() + '|' + Squeeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', Squeeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', 'A|30|U(G);F(=><)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToRecord(B)', 'Yes|B|30|U(G);U(G);');
        Observer.Expect('Lines.Previous x21', '20|10|' + StepUpPastDayTen());
        Observer.Expect('close', 'R10;');
        Observer.Verify();
    end;

}
