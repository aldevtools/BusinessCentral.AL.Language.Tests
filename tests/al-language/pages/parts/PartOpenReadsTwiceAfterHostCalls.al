// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the tables LT SF Day Row and LT SF Day Host of testpage/PnF06FindListMoves.al; own
//   walker codeunit 67789, own pages 67790 to 67794 (copies of that file's parts and hosts), test codeunit 67790
// local object: what the calls after the open read are what the tests measure.
// Probe (al-runner issue 10741, review of runner PR 11654): the three cells of PartOpenReadsTwiceOpenPage.al whose OnOpenPage
//   ends with FindFirst or Get, after their second read: the host's First, Previous, GoToRecord, GoToKey, Next twice and a
//   value typed into its field; the part's GoToKey and its Last then Next; the part's Next then OK; the part's Next then
//   the host's Next; the host's Next then the part's Next. Each then Close, but the OK cells. The host table has one row `A`, so no host
//   call lands on another row; the typed value is `A` again.
//   The log is that of that file's walker: a whole window of 40 rows from day d is written W<d>;.
// BC versions: 27-29

codeunit 67789 "PAG HC Walker"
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

page 67790 "PAG HC First Part"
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
        Walker: Codeunit "PAG HC Walker";
        Pos: Date;

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

page 67791 "PAG HC Get Part"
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
        Walker: Codeunit "PAG HC Walker";
        Pos: Date;

    procedure Ask(Who: Text)
    begin
        Walker.Add('U(' + Who + ')');
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

page 67792 "PAG HC First Card Host"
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
            part(Lines; "PAG HC First Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

page 67793 "PAG HC Get Card Host"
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
            part(Lines; "PAG HC Get Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

page 67794 "PAG HC First Host"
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
            part(Lines; "PAG HC First Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Ask('G');
    end;
}

codeunit 67790 "PAG HC After Host Calls Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    var
        HostRow: Record "LT SF Day Host";
        Walker: Codeunit "PAG HC Walker";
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
        Walker: Codeunit "PAG HC Walker";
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

    local procedure MovesStepDown() Result: Text
    var
        Day: Integer;
    begin
        Result := 'R30;R49;';
        for Day := 50 to 60 do
            Result += 'N(1)=1:' + Format(Day) + ';R' + Format(Day) + ';';
        Result += 'N(1)=0:60;';
    end;

    local procedure MovesStepUp() Result: Text
    var
        Day: Integer;
    begin
        Result := 'R30;R10;';
        for Day := 9 downto 1 do
            Result += 'N(-1)=-1:' + Format(Day) + ';R' + Format(Day) + ';';
        Result += 'N(-1)=0:1;';
    end;

    [TryFunction]
    local procedure TryTypeCodeCardFirst(var Host: TestPage "PAG HC First Card Host")
    begin
        Host.Code.SetValue('A');
    end;

    [TryFunction]
    local procedure TryTypeCodeCardGet(var Host: TestPage "PAG HC Get Card Host")
    begin
        Host.Code.SetValue('A');
    end;

    [TryFunction]
    local procedure TryTypeCodePlus(var Host: TestPage "PAG HC First Host")
    begin
        Host.Code.SetValue('A');
    end;

    [Test]
    procedure OpenView_CardFindFirst_HostFirst_Close()
    var
        Walker: Codeunit "PAG HC Walker";
        Host: TestPage "PAG HC First Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.First();
        Observer.Observe('Host First', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Host First', 'Yes|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardFindFirst_HostPrevious_Close()
    var
        Walker: Codeunit "PAG HC Walker";
        Host: TestPage "PAG HC First Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Previous();
        Observer.Observe('Host Previous', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Host Previous', 'No|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardFindFirst_HostGoToRecord_Close()
    var
        Walker: Codeunit "PAG HC Walker";
        HostRow: Record "LT SF Day Host";
        Host: TestPage "PAG HC First Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        HostRow.Get('A');
        Moved := Host.GoToRecord(HostRow);
        Observer.Observe('Host GoToRecord', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Host GoToRecord', 'Yes|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardFindFirst_HostGoToKey_Close()
    var
        Walker: Codeunit "PAG HC Walker";
        Host: TestPage "PAG HC First Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.GoToKey('A');
        Observer.Observe('Host GoToKey', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Host GoToKey', 'Yes|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardFindFirst_HostNextTwice_Close()
    var
        Walker: Codeunit "PAG HC Walker";
        Host: TestPage "PAG HC First Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Next();
        Observer.Observe('Host Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Next();
        Observer.Observe('Host Next again', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Host Next', 'No|30|');
        Observer.Expect('Host Next again', 'No|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardFindFirst_HostTypeCode_Close()
    var
        Walker: Codeunit "PAG HC Walker";
        Host: TestPage "PAG HC First Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := TryTypeCodeCardFirst(Host);
        Observer.Observe('type Code', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('type Code', 'Yes|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardFindFirst_PartGoToKey_Close()
    var
        Walker: Codeunit "PAG HC Walker";
        Host: TestPage "PAG HC First Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.GoToKey(Walker.DayOf(31));
        Observer.Observe('GoToKey', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToKey', 'Yes|31|' + MovesStepUp());
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardFindFirst_PartLastThenNext_Close()
    var
        Walker: Codeunit "PAG HC Walker";
        Host: TestPage "PAG HC First Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Last();
        Observer.Observe('Last', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Last', 'Yes|60|' + MovesStepDown());
        Observer.Expect('Next', 'No|60|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardFindFirst_PartNextThenOK()
    var
        Walker: Codeunit "PAG HC Walker";
        Host: TestPage "PAG HC First Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.OK().Invoke();
        Observer.Observe('OK', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|31|');
        Observer.Expect('OK', 'R31;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardFindFirst_PartNextThenHostNext_Close()
    var
        Walker: Codeunit "PAG HC Walker";
        Host: TestPage "PAG HC First Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Next();
        Observer.Observe('Host Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|31|');
        Observer.Expect('Host Next', 'No|31|');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardFindFirst_HostNextThenPartNext_Close()
    var
        Walker: Codeunit "PAG HC Walker";
        Host: TestPage "PAG HC First Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Next();
        Observer.Observe('Host Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Host Next', 'No|30|');
        Observer.Expect('Next', 'Yes|31|');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardGetDay29_HostFirst_Close()
    var
        Walker: Codeunit "PAG HC Walker";
        Host: TestPage "PAG HC Get Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.First();
        Observer.Observe('Host First', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O29;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Host First', 'Yes|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardGetDay29_HostPrevious_Close()
    var
        Walker: Codeunit "PAG HC Walker";
        Host: TestPage "PAG HC Get Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Previous();
        Observer.Observe('Host Previous', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O29;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Host Previous', 'No|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardGetDay29_HostGoToRecord_Close()
    var
        Walker: Codeunit "PAG HC Walker";
        HostRow: Record "LT SF Day Host";
        Host: TestPage "PAG HC Get Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        HostRow.Get('A');
        Moved := Host.GoToRecord(HostRow);
        Observer.Observe('Host GoToRecord', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O29;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Host GoToRecord', 'Yes|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardGetDay29_HostGoToKey_Close()
    var
        Walker: Codeunit "PAG HC Walker";
        Host: TestPage "PAG HC Get Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.GoToKey('A');
        Observer.Observe('Host GoToKey', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O29;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Host GoToKey', 'Yes|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardGetDay29_HostNextTwice_Close()
    var
        Walker: Codeunit "PAG HC Walker";
        Host: TestPage "PAG HC Get Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Next();
        Observer.Observe('Host Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Next();
        Observer.Observe('Host Next again', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O29;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Host Next', 'No|30|');
        Observer.Expect('Host Next again', 'No|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardGetDay29_HostTypeCode_Close()
    var
        Walker: Codeunit "PAG HC Walker";
        Host: TestPage "PAG HC Get Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := TryTypeCodeCardGet(Host);
        Observer.Observe('type Code', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O29;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('type Code', 'Yes|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardGetDay29_PartGoToKey_Close()
    var
        Walker: Codeunit "PAG HC Walker";
        Host: TestPage "PAG HC Get Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.GoToKey(Walker.DayOf(31));
        Observer.Observe('GoToKey', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O29;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToKey', 'Yes|31|' + MovesStepUp());
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardGetDay29_PartLastThenNext_Close()
    var
        Walker: Codeunit "PAG HC Walker";
        Host: TestPage "PAG HC Get Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Last();
        Observer.Observe('Last', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O29;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Last', 'Yes|60|' + MovesStepDown());
        Observer.Expect('Next', 'No|60|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardGetDay29_PartNextThenOK()
    var
        Walker: Codeunit "PAG HC Walker";
        Host: TestPage "PAG HC Get Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.OK().Invoke();
        Observer.Observe('OK', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O29;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|31|');
        Observer.Expect('OK', 'R31;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardGetDay29_PartNextThenHostNext_Close()
    var
        Walker: Codeunit "PAG HC Walker";
        Host: TestPage "PAG HC Get Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Next();
        Observer.Observe('Host Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O29;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|31|');
        Observer.Expect('Host Next', 'No|31|');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenView_CardGetDay29_HostNextThenPartNext_Close()
    var
        Walker: Codeunit "PAG HC Walker";
        Host: TestPage "PAG HC Get Card Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenView();
        Host.Close();
        Warm();
        Host.OpenView();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Next();
        Observer.Observe('Host Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O29;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Host Next', 'No|30|');
        Observer.Expect('Next', 'Yes|31|');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_HostFirst_Close()
    var
        Walker: Codeunit "PAG HC Walker";
        Host: TestPage "PAG HC First Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.First();
        Observer.Observe('Host First', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Host First', 'Yes|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_HostPrevious_Close()
    var
        Walker: Codeunit "PAG HC Walker";
        Host: TestPage "PAG HC First Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Previous();
        Observer.Observe('Host Previous', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Host Previous', 'No|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_HostGoToRecord_Close()
    var
        Walker: Codeunit "PAG HC Walker";
        HostRow: Record "LT SF Day Host";
        Host: TestPage "PAG HC First Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        HostRow.Get('A');
        Moved := Host.GoToRecord(HostRow);
        Observer.Observe('Host GoToRecord', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Host GoToRecord', 'Yes|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_HostGoToKey_Close()
    var
        Walker: Codeunit "PAG HC Walker";
        Host: TestPage "PAG HC First Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.GoToKey('A');
        Observer.Observe('Host GoToKey', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Host GoToKey', 'Yes|30|U(G);R30;F(=>)=Y:30;W30;');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_HostNextTwice_Close()
    var
        Walker: Codeunit "PAG HC Walker";
        Host: TestPage "PAG HC First Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Next();
        Observer.Observe('Host Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Next();
        Observer.Observe('Host Next again', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Host Next', 'No|30|');
        Observer.Expect('Host Next again', 'No|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_HostTypeCode_Close()
    var
        Walker: Codeunit "PAG HC Walker";
        Host: TestPage "PAG HC First Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := TryTypeCodePlus(Host);
        Observer.Observe('type Code', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('type Code', 'Yes|30|');
        Observer.Expect('close', 'R30;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_PartGoToKey_Close()
    var
        Walker: Codeunit "PAG HC Walker";
        Host: TestPage "PAG HC First Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.GoToKey(Walker.DayOf(31));
        Observer.Observe('GoToKey', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('GoToKey', 'Yes|31|' + MovesStepUp());
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_PartLastThenNext_Close()
    var
        Walker: Codeunit "PAG HC Walker";
        Host: TestPage "PAG HC First Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Last();
        Observer.Observe('Last', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Last', 'Yes|60|' + MovesStepDown());
        Observer.Expect('Next', 'No|60|');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_PartNextThenOK()
    var
        Walker: Codeunit "PAG HC Walker";
        Host: TestPage "PAG HC First Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.OK().Invoke();
        Observer.Observe('OK', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|31|');
        Observer.Expect('OK', 'R31;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_PartNextThenHostNext_Close()
    var
        Walker: Codeunit "PAG HC Walker";
        Host: TestPage "PAG HC First Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Next();
        Observer.Observe('Host Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Next', 'Yes|31|');
        Observer.Expect('Host Next', 'No|31|');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_PlusFindFirst_HostNextThenPartNext_Close()
    var
        Walker: Codeunit "PAG HC Walker";
        Host: TestPage "PAG HC First Host";
        Moved: Boolean;
    begin
        Initialize();
        // A warm open first, as PartOpenReadsTwiceOpenPage.al's cells.
        Host.OpenEdit();
        Host.Close();
        Warm();
        Host.OpenEdit();
        Observer.Observe('open', Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Next();
        Observer.Observe('Host Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Moved := Host.Lines.Next();
        Observer.Observe('Next', Format(Moved) + '|' + Host.Lines."Day No.".Value() + '|' + MovesSqueeze(Walker.Take()));
        Host.Close();
        Observer.Observe('close', MovesSqueeze(Walker.Take()));
        Cleanup();
        Observer.Expect('open', '30|O28;U(G);F(=>)=Y:30;W30;R30;F(=>)=Y:30;W30;');
        Observer.Expect('Host Next', 'No|30|');
        Observer.Expect('Next', 'Yes|31|');
        Observer.Expect('close', 'R31;');
        Observer.Verify();
    end;
}
