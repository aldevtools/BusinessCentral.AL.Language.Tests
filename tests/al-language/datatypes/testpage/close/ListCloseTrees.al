// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-close-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160), the tables 89310 and 89311 of PnF06FindListMoves.al
// BC versions: 27.5+
//
// Area: the Close read after Previous on the top row held, in the page trees and after the opens PnF06FindListMoves.al leaves out: a list
// opened for edit and switched with View, a list with a FactBox, and a host with a second part or with
// Editable = false. Each by Close and by OK.
// Result: the page closes as in the trees PnF06FindListMoves.al has: one read of the row it stands on, then OnQueryClosePage and OnClosePage.
// local object: the log is a SingleInstance codeunit, which one test codeunit must own, and the walker writes to it
codeunit 70191 "TP Close Tree Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}

// Rows on day 1 (2030-01-01) to day 60; a page that holds no position yet starts on day 30.
// local object: see the log
codeunit 70192 "TP Close Tree Walker"
{
    var
        Log: Codeunit "TP Close Tree Log";

    procedure Find(var Row: Record "LT SF Day Row" temporary; var Pos: Date; Which: Text): Boolean
    var
        i: Integer;
        Found: Boolean;
    begin
        if Pos = 0D then
            Pos := 20300130D;
        for i := 1 to StrLen(Which) do
            if not Found then
                case Which[i] of
                    '=':
                        Found := (Pos >= FirstDay()) and (Pos <= LastDay());
                    '>':
                        if Pos < LastDay() then begin
                            Pos := Pos + 1;
                            Found := true;
                        end;
                    '<':
                        if Pos > FirstDay() then begin
                            Pos := Pos - 1;
                            Found := true;
                        end;
                    '-':
                        begin
                            Pos := FirstDay();
                            Found := true;
                        end;
                    '+':
                        begin
                            Pos := LastDay();
                            Found := true;
                        end;
                end;
        if Found then
            Fill(Row, Pos);
        Log.Add('F(' + Which + '):' + Format(DayNo(Pos)));
        exit(Found);
    end;

    procedure Next(var Row: Record "LT SF Day Row" temporary; var Pos: Date; Steps: Integer): Integer
    var
        Target: Date;
        Result: Integer;
    begin
        if Row.Day <> Pos then
            Pos := Row.Day;
        Target := Pos + Steps;
        if Target < FirstDay() then
            Target := FirstDay();
        if Target > LastDay() then
            Target := LastDay();
        Result := Target - Pos;
        if Result <> 0 then begin
            Pos := Target;
            Fill(Row, Pos);
        end;
        Log.Add('N(' + Format(Steps) + ')=' + Format(Result) + ':' + Format(DayNo(Pos)));
        exit(Result);
    end;

    procedure Read(var Row: Record "LT SF Day Row" temporary; var Pos: Date)
    begin
        Pos := Row.Day;
        Log.Add('R' + Format(DayNo(Row.Day)));
    end;

    procedure LogRefill(HostCode: Code[10]; Pos: Date)
    begin
        Log.Add('U(' + HostCode + '):' + Format(DayNo(Pos)));
    end;

    local procedure DayNo(Day: Date): Integer
    begin
        if Day = 0D then
            exit(0);
        exit(Day - 20291231D);
    end;

    local procedure FirstDay(): Date
    begin
        exit(20300101D);
    end;

    local procedure LastDay(): Date
    begin
        exit(20300301D);
    end;

    local procedure Fill(var Row: Record "LT SF Day Row" temporary; Day: Date)
    begin
        if Row.Get(Day) then
            exit;
        Row.Init();
        Row.Day := Day;
        Row."Day No." := DayNo(Day);
        Row.Insert();
    end;
}

// local object: the parts of the pages and their triggers are what is under test
page 70190 "TP Close Tree Fact"
{
    PageType = CardPart;
    SourceTable = "LT SF Day Host";

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('FB' + Rec.Code);
    end;

    var
        Log: Codeunit "TP Close Tree Log";
}

page 70191 "TP Close Tree List"
{
    PageType = List;
    SourceTable = "LT SF Day Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Day No."; Rec."Day No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Fact; "TP Close Tree Fact") { ApplicationArea = All; }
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
        Walker.Read(Rec, Pos);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('C');
    end;

    var
        Walker: Codeunit "TP Close Tree Walker";
        Log: Codeunit "TP Close Tree Log";
        Pos: Date;
}

page 70193 "TP Close Tree Edit List"
{
    PageType = List;
    SourceTable = "LT SF Day Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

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
        Walker.Read(Rec, Pos);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('C');
    end;

    var
        Walker: Codeunit "TP Close Tree Walker";
        Log: Codeunit "TP Close Tree Log";
        Pos: Date;
}

page 70195 "TP Close Tree Day Part"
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
        Walker.Read(Rec, Pos);
    end;

    var
        Walker: Codeunit "TP Close Tree Walker";
        Pos: Date;

    procedure Refill(HostCode: Code[10])
    begin
        Walker.LogRefill(HostCode, Pos);
        Rec.DeleteAll();
        CurrPage.Update(false);
    end;
}

page 70192 "TP Close Tree Host"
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
            part(Lines; "TP Close Tree Day Part") { ApplicationArea = All; }
            part(Fact; "TP Close Tree Fact") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('HQ');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('HC');
    end;

    var
        Log: Codeunit "TP Close Tree Log";
}

page 70194 "TP Close Tree Locked Host"
{
    PageType = ListPlus;
    SourceTable = "LT SF Day Host";
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(Lines; "TP Close Tree Day Part") { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Refill(Rec.Code);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('HQ');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('HC');
    end;

    var
        Log: Codeunit "TP Close Tree Log";
}

codeunit 70190 "TP Close Tree Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "TP Close Tree Log";

    local procedure Initialize()
    var
        HostRow: Record "LT SF Day Host";
    begin
        Observer.Discard();
        HostRow.DeleteAll();
        HostRow.Code := 'A';
        HostRow.Insert();
        Log.Take();
    end;

    // Rows on days 1 to 60, opened on day 30: 20 times Previous reaches the top row held (day 10), Previous on it steps up to day 1.
    local procedure UpFromTheTopRowHeld(): Text
    begin
        exit(PadStr('', 21, 'P'));
    end;

    [Test]
    procedure EditList_OpenEditThenView_StepUp_Close()
    var
        P: TestPage "TP Close Tree Edit List";
    begin
        Initialize();
        P.OpenEdit();
        P.View().Invoke();
        WalkEditList(P, UpFromTheTopRowHeld(), true);
        Observer.Observe('close', Log.Take());
        Observer.Expect('day', '10');
        Observer.Expect('close', 'R10;Q;C;');
        Observer.Verify();
    end;

    [Test]
    procedure EditList_OpenEditThenView_StepUp_Ok()
    var
        P: TestPage "TP Close Tree Edit List";
    begin
        Initialize();
        P.OpenEdit();
        P.View().Invoke();
        WalkEditList(P, UpFromTheTopRowHeld(), false);
        Observer.Observe('close', Log.Take());
        Observer.Expect('day', '10');
        Observer.Expect('close', 'R10;Q;C;');
        Observer.Verify();
    end;

    [Test]
    procedure EditList_OpenView_StepUp_Close()
    var
        P: TestPage "TP Close Tree Edit List";
    begin
        Initialize();
        P.OpenView();
        WalkEditList(P, UpFromTheTopRowHeld(), true);
        Observer.Observe('close', Log.Take());
        Observer.Expect('day', '10');
        Observer.Expect('close', 'R10;Q;C;');
        Observer.Verify();
    end;

    [Test]
    procedure EditList_OpenView_StepUp_Ok()
    var
        P: TestPage "TP Close Tree Edit List";
    begin
        Initialize();
        P.OpenView();
        WalkEditList(P, UpFromTheTopRowHeld(), false);
        Observer.Observe('close', Log.Take());
        Observer.Expect('day', '10');
        Observer.Expect('close', 'R10;Q;C;');
        Observer.Verify();
    end;

    [Test]
    procedure EditList_OpenViewEditView_StepUp_Close()
    var
        P: TestPage "TP Close Tree Edit List";
    begin
        Initialize();
        P.OpenView();
        P.Edit().Invoke();
        P.View().Invoke();
        WalkEditList(P, UpFromTheTopRowHeld(), true);
        Observer.Observe('close', Log.Take());
        Observer.Expect('day', '10');
        Observer.Expect('close', 'R10;Q;C;');
        Observer.Verify();
    end;

    [Test]
    procedure EditList_OpenViewEditView_StepUp_Ok()
    var
        P: TestPage "TP Close Tree Edit List";
    begin
        Initialize();
        P.OpenView();
        P.Edit().Invoke();
        P.View().Invoke();
        WalkEditList(P, UpFromTheTopRowHeld(), false);
        Observer.Observe('close', Log.Take());
        Observer.Expect('day', '10');
        Observer.Expect('close', 'R10;Q;C;');
        Observer.Verify();
    end;

    [Test]
    procedure EditList_OpenEdit_StepUp_Close()
    var
        P: TestPage "TP Close Tree Edit List";
    begin
        Initialize();
        P.OpenEdit();
        WalkEditList(P, UpFromTheTopRowHeld(), true);
        Observer.Observe('close', Log.Take());
        Observer.Expect('day', '10');
        Observer.Expect('close', 'R10;Q;C;');
        Observer.Verify();
    end;

    [Test]
    procedure EditList_OpenEdit_StepUp_Ok()
    var
        P: TestPage "TP Close Tree Edit List";
    begin
        Initialize();
        P.OpenEdit();
        WalkEditList(P, UpFromTheTopRowHeld(), false);
        Observer.Observe('close', Log.Take());
        Observer.Expect('day', '10');
        Observer.Expect('close', 'R10;Q;C;');
        Observer.Verify();
    end;

    [Test]
    procedure EditList_TwentyPreviousThenView_StepUp_Close()
    var
        P: TestPage "TP Close Tree Edit List";
        I: Integer;
    begin
        Initialize();
        P.OpenEdit();
        for I := 1 to 20 do
            P.Previous();
        P.View().Invoke();
        WalkEditList(P, 'P', true);
        Observer.Observe('close', Log.Take());
        Observer.Expect('day', '10');
        Observer.Expect('close', 'R10;Q;C;');
        Observer.Verify();
    end;

    [Test]
    procedure EditList_TwentyPreviousThenView_StepUp_Ok()
    var
        P: TestPage "TP Close Tree Edit List";
        I: Integer;
    begin
        Initialize();
        P.OpenEdit();
        for I := 1 to 20 do
            P.Previous();
        P.View().Invoke();
        WalkEditList(P, 'P', false);
        Observer.Observe('close', Log.Take());
        Observer.Expect('day', '10');
        Observer.Expect('close', 'R10;Q;C;');
        Observer.Verify();
    end;

    [Test]
    procedure ListWithFactBox_OpenView_StepUp_Close()
    var
        P: TestPage "TP Close Tree List";
    begin
        Initialize();
        P.OpenView();
        WalkFactList(P, UpFromTheTopRowHeld(), true);
        Observer.Observe('close', Log.Take());
        Observer.Expect('day', '10');
        Observer.Expect('close', 'R10;Q;C;');
        Observer.Verify();
    end;

    [Test]
    procedure ListWithFactBox_OpenView_StepUp_Ok()
    var
        P: TestPage "TP Close Tree List";
    begin
        Initialize();
        P.OpenView();
        WalkFactList(P, UpFromTheTopRowHeld(), false);
        Observer.Observe('close', Log.Take());
        Observer.Expect('day', '10');
        Observer.Expect('close', 'R10;Q;C;');
        Observer.Verify();
    end;

    [Test]
    procedure HostWithTwoParts_Trap_StepUp_Close()
    var
        P: TestPage "TP Close Tree Host";
    begin
        Initialize();
        P.Trap();
        Page.Run(Page::"TP Close Tree Host", HostA());
        WalkTwoPartHost(P, UpFromTheTopRowHeld(), true);
        Observer.Observe('close', Log.Take());
        Observer.Expect('day', '10');
        Observer.Expect('close', 'R10;HQ;HC;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TwoPartHostHandler')]
    procedure HostWithTwoParts_RunModal_StepUp_Ok()
    begin
        Initialize();
        Page.RunModal(Page::"TP Close Tree Host", HostA());
        Observer.Observe('close', Log.Take());
        Observer.Expect('day', '10');
        Observer.Expect('close', 'R10;HQ;HC;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure TwoPartHostHandler(var P: TestPage "TP Close Tree Host")
    begin
        WalkTwoPartHost(P, UpFromTheTopRowHeld(), false);
    end;

    [Test]
    procedure LockedHost_Trap_StepUp_Close()
    var
        P: TestPage "TP Close Tree Locked Host";
    begin
        Initialize();
        P.Trap();
        Page.Run(Page::"TP Close Tree Locked Host", HostA());
        WalkLockedHost(P, UpFromTheTopRowHeld(), true);
        Observer.Observe('close', Log.Take());
        Observer.Expect('day', '10');
        Observer.Expect('close', 'R10;HQ;HC;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LockedHostHandler')]
    procedure LockedHost_RunModal_StepUp_Ok()
    begin
        Initialize();
        Page.RunModal(Page::"TP Close Tree Locked Host", HostA());
        Observer.Observe('close', Log.Take());
        Observer.Expect('day', '10');
        Observer.Expect('close', 'R10;HQ;HC;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure LockedHostHandler(var P: TestPage "TP Close Tree Locked Host")
    begin
        WalkLockedHost(P, UpFromTheTopRowHeld(), false);
    end;

    local procedure HostA() HostRow: Record "LT SF Day Host"
    begin
        HostRow.SetRange(Code, 'A');
    end;

    local procedure WalkEditList(var P: TestPage "TP Close Tree Edit List"; Moves: Text; ByClose: Boolean)
    var
        I: Integer;
    begin
        for I := 1 to StrLen(Moves) do
            case Moves[I] of
                'N':
                    P.Next();
                'P':
                    P.Previous();
            end;
        Observer.Observe('day', P."Day No.".Value());
        Log.Take();
        if ByClose then
            P.Close()
        else
            P.OK().Invoke();
    end;

    local procedure WalkFactList(var P: TestPage "TP Close Tree List"; Moves: Text; ByClose: Boolean)
    var
        I: Integer;
    begin
        for I := 1 to StrLen(Moves) do
            case Moves[I] of
                'N':
                    P.Next();
                'P':
                    P.Previous();
            end;
        Observer.Observe('day', P."Day No.".Value());
        Log.Take();
        if ByClose then
            P.Close()
        else
            P.OK().Invoke();
    end;

    local procedure WalkTwoPartHost(var P: TestPage "TP Close Tree Host"; Moves: Text; ByClose: Boolean)
    var
        I: Integer;
    begin
        for I := 1 to StrLen(Moves) do
            case Moves[I] of
                'N':
                    P.Lines.Next();
                'P':
                    P.Lines.Previous();
            end;
        Observer.Observe('day', P.Lines."Day No.".Value());
        Log.Take();
        if ByClose then
            P.Close()
        else
            P.OK().Invoke();
    end;

    local procedure WalkLockedHost(var P: TestPage "TP Close Tree Locked Host"; Moves: Text; ByClose: Boolean)
    var
        I: Integer;
    begin
        for I := 1 to StrLen(Moves) do
            case Moves[I] of
                'N':
                    P.Lines.Next();
                'P':
                    P.Lines.Previous();
            end;
        Observer.Observe('day', P.Lines."Day No.".Value());
        Log.Take();
        if ByClose then
            P.Close()
        else
            P.OK().Invoke();
    end;
}
