// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-gotorecord-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-sourcetableview-property
// Scope: in-scope (Cloud). TestPage, no UI handlers.
// Fixtures used: Probe Observer (codeunit 69160), SH Trace (codeunit 53001); own table 68993, codeunits 68994 and 68995,
//   pages 68996 to 68999 and 69008, test codeunit 68996
// Probe (al-runner issue 12431): TestPage.Filter.SetFilter, then TestPage.GoToRecord, on a list over a temporary table with
//   OnFindRecord and OnAfterGetRecord that also has a SourceTableView on the primary key, or whose OnAfterGetRecord passes Rec
//   by value to another codeunit, or both with a systempart and a codeunit call in OnFindRecord. Page 68999 logs OnFindRecord.
//   Cells leave no, one, two or 25 rows in the filter.
// Result (BC 27.5, 28.5, 29.0 alike): SetFilter asks OnFindRecord('-'), stands on the first match and reads the matches
//   forward, 20 at most; GoToRecord to a held match runs neither trigger, and to a match past them reads up to it.
// Log: F:<row Rec stood on><which>=<answer>@<row after> for OnFindRecord, R:<row> for OnAfterGetRecord.
// Not measured: OnFindRecord's log for a page with the SourceTableView or the codeunit call alone; a SourceTableView with a filter, another key or descending, OpenEdit, OnNextRecord, OnAfterGetCurrRecord.
// Not measured, round 2: row counts other than 45, Next() from row 45, OnFindRecord's log on these four lists.
// Probe (al-runner issue 12535, round 2): the same lists (and one handing Rec to a non-temporary Record parameter) with
//   OnOpenPage leaving Rec on row 1, 23 or 45 of 45: what the open and the moves past the rows held read.
// Result, round 2 (27.5, 28.5, 29.0 alike): the open stands on Rec's row and reads forward, 20 at most, and from a row past
//   the first it then reads up to 20 rows before it; from row 1 it reads row 1 again. A move to a row already held reads nothing, with one exception: Next() onto the bottom
//   row held, with rows below, reads from the row before it and up to 20 rows below. From rows 23 and 45, First() and Last()
//   past the held rows read the current row first; Last() from row 1 does not. Previous() on the top row held with only two
//   rows above reads both, answers false and stays; with 20 or more above it reads 20, answers true and moves one up.
//   Each cell pins its own rows.
// local object: the page's own trigger calls are what the test checks
// BC versions: 27, 28, 29

table 68993 "LT GV Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Item; Code[20]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 68994 "LT GV Setup"
{
    SingleInstance = true;

    var
        Total: Integer;
        FirstMatch: Integer;
        LastMatch: Integer;
        Stand: Integer;

    procedure StandOn(NewStand: Integer)
    begin
        Stand := NewStand;
    end;

    procedure Standing(): Integer
    begin
        exit(Stand);
    end;

    procedure Setup(NewTotal: Integer; NewFirstMatch: Integer; NewLastMatch: Integer)
    begin
        Total := NewTotal;
        FirstMatch := NewFirstMatch;
        LastMatch := NewLastMatch;
        Stand := 0;
    end;

    procedure Rows(): Integer
    begin
        exit(Total);
    end;

    procedure Matches(No: Integer): Boolean
    begin
        exit((No >= FirstMatch) and (No <= LastMatch));
    end;

    procedure Code(No: Integer): Code[20]
    begin
        exit('O' + Format(100 + No));
    end;
}

codeunit 68995 "LT GV Calc"
{
    var
        Trace: Codeunit "SH Trace";

    procedure Init()
    begin
    end;

    procedure IsBike(Row: Record "LT GV Row" temporary): Boolean
    begin
        Trace.Add('R:' + Row."No.");
        exit(Row.Item = 'BIKE');
    end;

    procedure IsBikeRow(Row: Record "LT GV Row"): Boolean
    begin
        Trace.Add('R:' + Row."No.");
        exit(Row.Item = 'BIKE');
    end;
}

page 68996 "LT GV View List"
{
    PageType = List;
    SourceTable = "LT GV Row";
    SourceTableTemporary = true;
    SourceTableView = sorting("No.");
    Editable = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("No."; Rec."No.") { }
                field(Item; Rec.Item) { }
                field(Bike; Bike) { }
            }
        }
    }

    trigger OnOpenPage()
    var
        No: Integer;
    begin
        for No := 1 to Setup.Rows() do begin
            Rec.Init();
            Rec."No." := Setup.Code(No);
            if Setup.Matches(No) then
                Rec.Item := 'BIKE'
            else
                Rec.Item := 'CART';
            Rec.Insert();
        end;
        if Setup.Standing() <> 0 then
            Rec.Get(Setup.Code(Setup.Standing()));
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    begin
        Trace.Add('R:' + Rec."No.");
        Bike := Rec.Item = 'BIKE';
    end;

    var
        Setup: Codeunit "LT GV Setup";
        Calc: Codeunit "LT GV Calc";
        Trace: Codeunit "SH Trace";
        Bike: Boolean;
}

page 68997 "LT GV Call List"
{
    PageType = List;
    SourceTable = "LT GV Row";
    SourceTableTemporary = true;
    Editable = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("No."; Rec."No.") { }
                field(Item; Rec.Item) { }
                field(Bike; Bike) { }
            }
        }
    }

    trigger OnOpenPage()
    var
        No: Integer;
    begin
        for No := 1 to Setup.Rows() do begin
            Rec.Init();
            Rec."No." := Setup.Code(No);
            if Setup.Matches(No) then
                Rec.Item := 'BIKE'
            else
                Rec.Item := 'CART';
            Rec.Insert();
        end;
        if Setup.Standing() <> 0 then
            Rec.Get(Setup.Code(Setup.Standing()));
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    begin
        Bike := Calc.IsBike(Rec);
    end;

    var
        Setup: Codeunit "LT GV Setup";
        Calc: Codeunit "LT GV Calc";
        Trace: Codeunit "SH Trace";
        Bike: Boolean;
}

page 68998 "LT GV Both List"
{
    PageType = List;
    SourceTable = "LT GV Row";
    SourceTableTemporary = true;
    SourceTableView = sorting("No.");
    Editable = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("No."; Rec."No.") { }
                field(Item; Rec.Item) { }
                field(Bike; Bike) { }
            }
        }
        area(FactBoxes)
        {
            systempart(Notes; Notes) { }
        }
    }

    trigger OnOpenPage()
    var
        No: Integer;
    begin
        for No := 1 to Setup.Rows() do begin
            Rec.Init();
            Rec."No." := Setup.Code(No);
            if Setup.Matches(No) then
                Rec.Item := 'BIKE'
            else
                Rec.Item := 'CART';
            Rec.Insert();
        end;
        if Setup.Standing() <> 0 then
            Rec.Get(Setup.Code(Setup.Standing()));
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Calc.Init();
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    begin
        Bike := Calc.IsBike(Rec);
    end;

    var
        Setup: Codeunit "LT GV Setup";
        Calc: Codeunit "LT GV Calc";
        Trace: Codeunit "SH Trace";
        Bike: Boolean;
}

page 68999 "LT GV Log List"
{
    PageType = List;
    SourceTable = "LT GV Row";
    SourceTableTemporary = true;
    SourceTableView = sorting("No.");
    Editable = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("No."; Rec."No.") { }
                field(Item; Rec.Item) { }
                field(Bike; Bike) { }
            }
        }
        area(FactBoxes)
        {
            systempart(Notes; Notes) { }
        }
    }

    trigger OnOpenPage()
    var
        No: Integer;
    begin
        for No := 1 to Setup.Rows() do begin
            Rec.Init();
            Rec."No." := Setup.Code(No);
            if Setup.Matches(No) then
                Rec.Item := 'BIKE'
            else
                Rec.Item := 'CART';
            Rec.Insert();
        end;
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Before: Code[20];
        Found: Boolean;
    begin
        Calc.Init();
        Before := Rec."No.";
        Found := Rec.Find(Which);
        Trace.Add('F:' + Before + Which + '=' + Format(Found) + '@' + Rec."No.");
        exit(Found);
    end;

    trigger OnAfterGetRecord()
    begin
        Bike := Calc.IsBike(Rec);
    end;

    var
        Setup: Codeunit "LT GV Setup";
        Calc: Codeunit "LT GV Calc";
        Trace: Codeunit "SH Trace";
        Bike: Boolean;
}

page 69008 "LT GV Row Param List"
{
    PageType = List;
    SourceTable = "LT GV Row";
    SourceTableTemporary = true;
    Editable = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("No."; Rec."No.") { }
                field(Item; Rec.Item) { }
                field(Bike; Bike) { }
            }
        }
    }

    trigger OnOpenPage()
    var
        No: Integer;
    begin
        for No := 1 to Setup.Rows() do begin
            Rec.Init();
            Rec."No." := Setup.Code(No);
            if Setup.Matches(No) then
                Rec.Item := 'BIKE'
            else
                Rec.Item := 'CART';
            Rec.Insert();
        end;
        if Setup.Standing() <> 0 then
            Rec.Get(Setup.Code(Setup.Standing()));
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    begin
        Bike := Calc.IsBikeRow(Rec);
    end;

    var
        Setup: Codeunit "LT GV Setup";
        Calc: Codeunit "LT GV Calc";
        Trace: Codeunit "SH Trace";
        Bike: Boolean;
}

codeunit 68996 "LT GV GoTo After Filter Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Setup: Codeunit "LT GV Setup";
        Trace: Codeunit "SH Trace";

    [Test]
    procedure View_TwoRows_SetFilterThenGoToRecord()
    // CLAIM: on the list with a SourceTableView, SetFilter leaving the last two of 10 rows stands on the first of them and reads them forward, and GoToRecord finds the first and the last
    var
        P: TestPage "LT GV View List";
    begin
        Initialize(10, 9, 10);
        P.OpenView();
        Observer.Observe('open-shown', P."No.".Value());
        Observer.Observe('open-log', Trace.Take());
        if TryFilterView(P) then
            Observer.Observe('filter-shown', P."No.".Value())
        else
            Observer.ObserveError('filter');
        Observer.Observe('filter-log', Trace.Take());
        GoToView(P, Setup.Code(9), 'first');
        GoToView(P, Setup.Code(10), 'last');
        P.Close();
        Observer.Expect('open-shown', 'O110');
        Observer.Expect('open-log', 'R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('filter-shown', 'O109');
        Observer.Expect('filter-log', 'R:O109;R:O110;');
        Observer.Expect('first-goto', 'Yes');
        Observer.Expect('first-shown', 'O109|Yes');
        Observer.Expect('first-log', '');
        Observer.Expect('last-goto', 'Yes');
        Observer.Expect('last-shown', 'O110|Yes');
        Observer.Expect('last-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure View_OneRow_SetFilterThenGoToRecord()
    // CLAIM: on the list with a SourceTableView, SetFilter leaving one of 10 rows stands on the first of them and reads them forward, and GoToRecord finds the first and the last
    var
        P: TestPage "LT GV View List";
    begin
        Initialize(10, 5, 5);
        P.OpenView();
        Observer.Observe('open-shown', P."No.".Value());
        Observer.Observe('open-log', Trace.Take());
        if TryFilterView(P) then
            Observer.Observe('filter-shown', P."No.".Value())
        else
            Observer.ObserveError('filter');
        Observer.Observe('filter-log', Trace.Take());
        GoToView(P, Setup.Code(5), 'first');
        GoToView(P, Setup.Code(5), 'last');
        P.Close();
        Observer.Expect('open-shown', 'O110');
        Observer.Expect('open-log', 'R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('filter-shown', 'O105');
        Observer.Expect('filter-log', 'R:O105;');
        Observer.Expect('first-goto', 'Yes');
        Observer.Expect('first-shown', 'O105|Yes');
        Observer.Expect('first-log', '');
        Observer.Expect('last-goto', 'Yes');
        Observer.Expect('last-shown', 'O105|Yes');
        Observer.Expect('last-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure View_TwentyFiveRows_SetFilterThenGoToRecord()
    // CLAIM: on the list with a SourceTableView, SetFilter leaving 25 of 30 rows stands on the first of them and reads them forward, 20 at most, and GoToRecord finds the first and the last, reading rows O119 to O125 for the last
    var
        P: TestPage "LT GV View List";
    begin
        Initialize(30, 1, 25);
        P.OpenView();
        Observer.Observe('open-shown', P."No.".Value());
        Observer.Observe('open-log', Trace.Take());
        if TryFilterView(P) then
            Observer.Observe('filter-shown', P."No.".Value())
        else
            Observer.ObserveError('filter');
        Observer.Observe('filter-log', Trace.Take());
        GoToView(P, Setup.Code(1), 'first');
        GoToView(P, Setup.Code(25), 'last');
        P.Close();
        Observer.Expect('open-shown', 'O130');
        Observer.Expect('open-log', 'R:O130;R:O129;R:O128;R:O127;R:O126;R:O125;R:O124;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;');
        Observer.Expect('filter-shown', 'O101');
        Observer.Expect('filter-log', 'R:O101;R:O102;R:O103;R:O104;R:O105;R:O106;R:O107;R:O108;R:O109;R:O110;R:O111;R:O112;R:O113;R:O114;R:O115;R:O116;R:O117;R:O118;R:O119;R:O120;');
        Observer.Expect('first-goto', 'Yes');
        Observer.Expect('first-shown', 'O101|Yes');
        Observer.Expect('first-log', '');
        Observer.Expect('last-goto', 'Yes');
        Observer.Expect('last-shown', 'O125|Yes');
        Observer.Expect('last-log', 'R:O119;R:O120;R:O121;R:O122;R:O123;R:O124;R:O125;');
        Observer.Verify();
    end;

    [Test]
    procedure View_NoRow_SetFilter()
    // CLAIM: on the list with a SourceTableView, SetFilter leaving no row of 10 shows no row and runs no OnAfterGetRecord
    var
        P: TestPage "LT GV View List";
    begin
        Initialize(10, 0, 0);
        P.OpenView();
        Observer.Observe('open-shown', P."No.".Value());
        Observer.Observe('open-log', Trace.Take());
        if TryFilterView(P) then
            Observer.Observe('filter-shown', P."No.".Value())
        else
            Observer.ObserveError('filter');
        Observer.Observe('filter-log', Trace.Take());
        P.Close();
        Observer.Expect('open-shown', 'O110');
        Observer.Expect('open-log', 'R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('filter-shown', '');
        Observer.Expect('filter-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Call_TwoRows_SetFilterThenGoToRecord()
    // CLAIM: on the list whose OnAfterGetRecord passes Rec to a codeunit, SetFilter leaving the last two of 10 rows stands on the first of them and reads them forward, and GoToRecord finds the first and the last
    var
        P: TestPage "LT GV Call List";
    begin
        Initialize(10, 9, 10);
        P.OpenView();
        Observer.Observe('open-shown', P."No.".Value());
        Observer.Observe('open-log', Trace.Take());
        if TryFilterCall(P) then
            Observer.Observe('filter-shown', P."No.".Value())
        else
            Observer.ObserveError('filter');
        Observer.Observe('filter-log', Trace.Take());
        GoToCall(P, Setup.Code(9), 'first');
        GoToCall(P, Setup.Code(10), 'last');
        P.Close();
        Observer.Expect('open-shown', 'O110');
        Observer.Expect('open-log', 'R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('filter-shown', 'O109');
        Observer.Expect('filter-log', 'R:O109;R:O110;');
        Observer.Expect('first-goto', 'Yes');
        Observer.Expect('first-shown', 'O109|Yes');
        Observer.Expect('first-log', '');
        Observer.Expect('last-goto', 'Yes');
        Observer.Expect('last-shown', 'O110|Yes');
        Observer.Expect('last-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Call_OneRow_SetFilterThenGoToRecord()
    // CLAIM: on the list whose OnAfterGetRecord passes Rec to a codeunit, SetFilter leaving one of 10 rows stands on the first of them and reads them forward, and GoToRecord finds the first and the last
    var
        P: TestPage "LT GV Call List";
    begin
        Initialize(10, 5, 5);
        P.OpenView();
        Observer.Observe('open-shown', P."No.".Value());
        Observer.Observe('open-log', Trace.Take());
        if TryFilterCall(P) then
            Observer.Observe('filter-shown', P."No.".Value())
        else
            Observer.ObserveError('filter');
        Observer.Observe('filter-log', Trace.Take());
        GoToCall(P, Setup.Code(5), 'first');
        GoToCall(P, Setup.Code(5), 'last');
        P.Close();
        Observer.Expect('open-shown', 'O110');
        Observer.Expect('open-log', 'R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('filter-shown', 'O105');
        Observer.Expect('filter-log', 'R:O105;');
        Observer.Expect('first-goto', 'Yes');
        Observer.Expect('first-shown', 'O105|Yes');
        Observer.Expect('first-log', '');
        Observer.Expect('last-goto', 'Yes');
        Observer.Expect('last-shown', 'O105|Yes');
        Observer.Expect('last-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Call_TwentyFiveRows_SetFilterThenGoToRecord()
    // CLAIM: on the list whose OnAfterGetRecord passes Rec to a codeunit, SetFilter leaving 25 of 30 rows stands on the first of them and reads them forward, 20 at most, and GoToRecord finds the first and the last, reading rows O119 to O125 for the last
    var
        P: TestPage "LT GV Call List";
    begin
        Initialize(30, 1, 25);
        P.OpenView();
        Observer.Observe('open-shown', P."No.".Value());
        Observer.Observe('open-log', Trace.Take());
        if TryFilterCall(P) then
            Observer.Observe('filter-shown', P."No.".Value())
        else
            Observer.ObserveError('filter');
        Observer.Observe('filter-log', Trace.Take());
        GoToCall(P, Setup.Code(1), 'first');
        GoToCall(P, Setup.Code(25), 'last');
        P.Close();
        Observer.Expect('open-shown', 'O130');
        Observer.Expect('open-log', 'R:O130;R:O129;R:O128;R:O127;R:O126;R:O125;R:O124;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;');
        Observer.Expect('filter-shown', 'O101');
        Observer.Expect('filter-log', 'R:O101;R:O102;R:O103;R:O104;R:O105;R:O106;R:O107;R:O108;R:O109;R:O110;R:O111;R:O112;R:O113;R:O114;R:O115;R:O116;R:O117;R:O118;R:O119;R:O120;');
        Observer.Expect('first-goto', 'Yes');
        Observer.Expect('first-shown', 'O101|Yes');
        Observer.Expect('first-log', '');
        Observer.Expect('last-goto', 'Yes');
        Observer.Expect('last-shown', 'O125|Yes');
        Observer.Expect('last-log', 'R:O119;R:O120;R:O121;R:O122;R:O123;R:O124;R:O125;');
        Observer.Verify();
    end;

    [Test]
    procedure Call_NoRow_SetFilter()
    // CLAIM: on the list whose OnAfterGetRecord passes Rec to a codeunit, SetFilter leaving no row of 10 shows no row and runs no OnAfterGetRecord
    var
        P: TestPage "LT GV Call List";
    begin
        Initialize(10, 0, 0);
        P.OpenView();
        Observer.Observe('open-shown', P."No.".Value());
        Observer.Observe('open-log', Trace.Take());
        if TryFilterCall(P) then
            Observer.Observe('filter-shown', P."No.".Value())
        else
            Observer.ObserveError('filter');
        Observer.Observe('filter-log', Trace.Take());
        P.Close();
        Observer.Expect('open-shown', 'O110');
        Observer.Expect('open-log', 'R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('filter-shown', '');
        Observer.Expect('filter-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_TwoRows_SetFilterThenGoToRecord()
    // CLAIM: on the list with a SourceTableView, that codeunit call and a systempart, SetFilter leaving the last two of 10 rows stands on the first of them and reads them forward, and GoToRecord finds the first and the last
    var
        P: TestPage "LT GV Both List";
    begin
        Initialize(10, 9, 10);
        P.OpenView();
        Observer.Observe('open-shown', P."No.".Value());
        Observer.Observe('open-log', Trace.Take());
        if TryFilterBoth(P) then
            Observer.Observe('filter-shown', P."No.".Value())
        else
            Observer.ObserveError('filter');
        Observer.Observe('filter-log', Trace.Take());
        GoToBoth(P, Setup.Code(9), 'first');
        GoToBoth(P, Setup.Code(10), 'last');
        P.Close();
        Observer.Expect('open-shown', 'O110');
        Observer.Expect('open-log', 'R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('filter-shown', 'O109');
        Observer.Expect('filter-log', 'R:O109;R:O110;');
        Observer.Expect('first-goto', 'Yes');
        Observer.Expect('first-shown', 'O109|Yes');
        Observer.Expect('first-log', '');
        Observer.Expect('last-goto', 'Yes');
        Observer.Expect('last-shown', 'O110|Yes');
        Observer.Expect('last-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_OneRow_SetFilterThenGoToRecord()
    // CLAIM: on the list with a SourceTableView, that codeunit call and a systempart, SetFilter leaving one of 10 rows stands on the first of them and reads them forward, and GoToRecord finds the first and the last
    var
        P: TestPage "LT GV Both List";
    begin
        Initialize(10, 5, 5);
        P.OpenView();
        Observer.Observe('open-shown', P."No.".Value());
        Observer.Observe('open-log', Trace.Take());
        if TryFilterBoth(P) then
            Observer.Observe('filter-shown', P."No.".Value())
        else
            Observer.ObserveError('filter');
        Observer.Observe('filter-log', Trace.Take());
        GoToBoth(P, Setup.Code(5), 'first');
        GoToBoth(P, Setup.Code(5), 'last');
        P.Close();
        Observer.Expect('open-shown', 'O110');
        Observer.Expect('open-log', 'R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('filter-shown', 'O105');
        Observer.Expect('filter-log', 'R:O105;');
        Observer.Expect('first-goto', 'Yes');
        Observer.Expect('first-shown', 'O105|Yes');
        Observer.Expect('first-log', '');
        Observer.Expect('last-goto', 'Yes');
        Observer.Expect('last-shown', 'O105|Yes');
        Observer.Expect('last-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Both_TwentyFiveRows_SetFilterThenGoToRecord()
    // CLAIM: on the list with a SourceTableView, that codeunit call and a systempart, SetFilter leaving 25 of 30 rows stands on the first of them and reads them forward, 20 at most, and GoToRecord finds the first and the last, reading rows O119 to O125 for the last
    var
        P: TestPage "LT GV Both List";
    begin
        Initialize(30, 1, 25);
        P.OpenView();
        Observer.Observe('open-shown', P."No.".Value());
        Observer.Observe('open-log', Trace.Take());
        if TryFilterBoth(P) then
            Observer.Observe('filter-shown', P."No.".Value())
        else
            Observer.ObserveError('filter');
        Observer.Observe('filter-log', Trace.Take());
        GoToBoth(P, Setup.Code(1), 'first');
        GoToBoth(P, Setup.Code(25), 'last');
        P.Close();
        Observer.Expect('open-shown', 'O130');
        Observer.Expect('open-log', 'R:O130;R:O129;R:O128;R:O127;R:O126;R:O125;R:O124;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;');
        Observer.Expect('filter-shown', 'O101');
        Observer.Expect('filter-log', 'R:O101;R:O102;R:O103;R:O104;R:O105;R:O106;R:O107;R:O108;R:O109;R:O110;R:O111;R:O112;R:O113;R:O114;R:O115;R:O116;R:O117;R:O118;R:O119;R:O120;');
        Observer.Expect('first-goto', 'Yes');
        Observer.Expect('first-shown', 'O101|Yes');
        Observer.Expect('first-log', '');
        Observer.Expect('last-goto', 'Yes');
        Observer.Expect('last-shown', 'O125|Yes');
        Observer.Expect('last-log', 'R:O119;R:O120;R:O121;R:O122;R:O123;R:O124;R:O125;');
        Observer.Verify();
    end;

    [Test]
    procedure Both_NoRow_SetFilter()
    // CLAIM: on the list with a SourceTableView, that codeunit call and a systempart, SetFilter leaving no row of 10 shows no row and runs no OnAfterGetRecord
    var
        P: TestPage "LT GV Both List";
    begin
        Initialize(10, 0, 0);
        P.OpenView();
        Observer.Observe('open-shown', P."No.".Value());
        Observer.Observe('open-log', Trace.Take());
        if TryFilterBoth(P) then
            Observer.Observe('filter-shown', P."No.".Value())
        else
            Observer.ObserveError('filter');
        Observer.Observe('filter-log', Trace.Take());
        P.Close();
        Observer.Expect('open-shown', 'O110');
        Observer.Expect('open-log', 'R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('filter-shown', '');
        Observer.Expect('filter-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Log_TwoRows_SetFilterThenGoToRecord()
    // CLAIM: on the list of the same kind that logs OnFindRecord, SetFilter leaving the last two of 10 rows stands on the first of them and reads them forward, and GoToRecord finds the first and the last
    var
        P: TestPage "LT GV Log List";
    begin
        Initialize(10, 9, 10);
        P.OpenView();
        Observer.Observe('open-shown', P."No.".Value());
        Observer.Observe('open-log', Trace.Take());
        if TryFilterLog(P) then
            Observer.Observe('filter-shown', P."No.".Value())
        else
            Observer.ObserveError('filter');
        Observer.Observe('filter-log', Trace.Take());
        GoToLog(P, Setup.Code(9), 'first');
        GoToLog(P, Setup.Code(10), 'last');
        P.Close();
        Observer.Expect('open-shown', 'O110');
        Observer.Expect('open-log', 'F:O110=>=Yes@O110;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('filter-shown', 'O109');
        Observer.Expect('filter-log', 'F:O101-=Yes@O109;R:O109;R:O110;');
        Observer.Expect('first-goto', 'Yes');
        Observer.Expect('first-shown', 'O109|Yes');
        Observer.Expect('first-log', '');
        Observer.Expect('last-goto', 'Yes');
        Observer.Expect('last-shown', 'O110|Yes');
        Observer.Expect('last-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Log_OneRow_SetFilterThenGoToRecord()
    // CLAIM: on the list of the same kind that logs OnFindRecord, SetFilter leaving one of 10 rows stands on the first of them and reads them forward, and GoToRecord finds the first and the last
    var
        P: TestPage "LT GV Log List";
    begin
        Initialize(10, 5, 5);
        P.OpenView();
        Observer.Observe('open-shown', P."No.".Value());
        Observer.Observe('open-log', Trace.Take());
        if TryFilterLog(P) then
            Observer.Observe('filter-shown', P."No.".Value())
        else
            Observer.ObserveError('filter');
        Observer.Observe('filter-log', Trace.Take());
        GoToLog(P, Setup.Code(5), 'first');
        GoToLog(P, Setup.Code(5), 'last');
        P.Close();
        Observer.Expect('open-shown', 'O110');
        Observer.Expect('open-log', 'F:O110=>=Yes@O110;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('filter-shown', 'O105');
        Observer.Expect('filter-log', 'F:O101-=Yes@O105;R:O105;');
        Observer.Expect('first-goto', 'Yes');
        Observer.Expect('first-shown', 'O105|Yes');
        Observer.Expect('first-log', '');
        Observer.Expect('last-goto', 'Yes');
        Observer.Expect('last-shown', 'O105|Yes');
        Observer.Expect('last-log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Log_TwentyFiveRows_SetFilterThenGoToRecord()
    // CLAIM: on the list of the same kind that logs OnFindRecord, SetFilter leaving 25 of 30 rows stands on the first of them and reads them forward, 20 at most, and GoToRecord finds the first and the last, reading rows O119 to O125 for the last
    var
        P: TestPage "LT GV Log List";
    begin
        Initialize(30, 1, 25);
        P.OpenView();
        Observer.Observe('open-shown', P."No.".Value());
        Observer.Observe('open-log', Trace.Take());
        if TryFilterLog(P) then
            Observer.Observe('filter-shown', P."No.".Value())
        else
            Observer.ObserveError('filter');
        Observer.Observe('filter-log', Trace.Take());
        GoToLog(P, Setup.Code(1), 'first');
        GoToLog(P, Setup.Code(25), 'last');
        P.Close();
        Observer.Expect('open-shown', 'O130');
        Observer.Expect('open-log', 'F:O130=>=Yes@O130;R:O130;R:O129;R:O128;R:O127;R:O126;R:O125;R:O124;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;');
        Observer.Expect('filter-shown', 'O101');
        Observer.Expect('filter-log', 'F:O110-=Yes@O101;R:O101;R:O102;R:O103;R:O104;R:O105;R:O106;R:O107;R:O108;R:O109;R:O110;R:O111;R:O112;R:O113;R:O114;R:O115;R:O116;R:O117;R:O118;R:O119;R:O120;');
        Observer.Expect('first-goto', 'Yes');
        Observer.Expect('first-shown', 'O101|Yes');
        Observer.Expect('first-log', '');
        Observer.Expect('last-goto', 'Yes');
        Observer.Expect('last-shown', 'O125|Yes');
        Observer.Expect('last-log', 'R:O119;R:O120;R:O121;R:O122;R:O123;R:O124;R:O125;');
        Observer.Verify();
    end;

    [Test]
    procedure Log_NoRow_SetFilter()
    // CLAIM: on the list of the same kind that logs OnFindRecord, SetFilter leaving no row of 10 shows no row and runs no OnAfterGetRecord
    var
        P: TestPage "LT GV Log List";
    begin
        Initialize(10, 0, 0);
        P.OpenView();
        Observer.Observe('open-shown', P."No.".Value());
        Observer.Observe('open-log', Trace.Take());
        if TryFilterLog(P) then
            Observer.Observe('filter-shown', P."No.".Value())
        else
            Observer.ObserveError('filter');
        Observer.Observe('filter-log', Trace.Take());
        P.Close();
        Observer.Expect('open-shown', 'O110');
        Observer.Expect('open-log', 'F:O110=>=Yes@O110;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('filter-shown', '');
        Observer.Expect('filter-log', 'F:O101-=No@O101;');
        Observer.Verify();
    end;

    [Test]
    procedure View_45Rows_RecOnRow1_LastThenPrevious()
    // CLAIM: on the list with a SourceTableView, 45 rows and Rec left on row 1, Last() then Previous(): the open stands on O101 and reads O101..O120, O101; Last() shows O145 and reads O120..O145; Previous() shows O144 and reads nothing
    var
        P: TestPage "LT GV View List";
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('1last', Format(P.Last(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2prev', Format(P.Previous(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O101|R:O101;R:O102;R:O103;R:O104;R:O105;R:O106;R:O107;R:O108;R:O109;R:O110;R:O111;R:O112;R:O113;R:O114;R:O115;R:O116;R:O117;R:O118;R:O119;R:O120;R:O101;');
        Observer.Expect('1last', '1|O145|R:O120;R:O121;R:O122;R:O123;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;R:O131;R:O132;R:O133;R:O134;R:O135;R:O136;R:O137;R:O138;R:O139;R:O140;R:O141;R:O142;R:O143;R:O144;R:O145;');
        Observer.Expect('2prev', '1|O144|');
        Observer.Verify();
    end;

    [Test]
    procedure View_45Rows_RecOnRow1_FirstThenNext()
    // CLAIM: on the list with a SourceTableView, 45 rows and Rec left on row 1, First() then Next(): the open stands on O101 and reads O101..O120, O101; First() shows O101 and reads nothing; Next() shows O102 and reads nothing
    var
        P: TestPage "LT GV View List";
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('1first', Format(P.First(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2next', Format(P.Next(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O101|R:O101;R:O102;R:O103;R:O104;R:O105;R:O106;R:O107;R:O108;R:O109;R:O110;R:O111;R:O112;R:O113;R:O114;R:O115;R:O116;R:O117;R:O118;R:O119;R:O120;R:O101;');
        Observer.Expect('1first', '1|O101|');
        Observer.Expect('2next', '1|O102|');
        Observer.Verify();
    end;

    [Test]
    procedure View_45Rows_RecOnRow1_NextPastTheHeldRows()
    // CLAIM: on the list with a SourceTableView, 45 rows and Rec left on row 1, Next() 19 times, then twice more: the open stands on O101 and reads O101..O120, O101; the walk shows O120 and reads O119..O140; the next move shows O121 and reads nothing; the one after shows O122 and reads nothing
    var
        P: TestPage "LT GV View List";
        I: Integer;
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        for I := 1 to 19 do
            P.Next();
        Observer.Observe('1walk', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2past', Format(P.Next(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('3past', Format(P.Next(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O101|R:O101;R:O102;R:O103;R:O104;R:O105;R:O106;R:O107;R:O108;R:O109;R:O110;R:O111;R:O112;R:O113;R:O114;R:O115;R:O116;R:O117;R:O118;R:O119;R:O120;R:O101;');
        Observer.Expect('1walk', 'O120|R:O119;R:O120;R:O121;R:O122;R:O123;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;R:O131;R:O132;R:O133;R:O134;R:O135;R:O136;R:O137;R:O138;R:O139;R:O140;');
        Observer.Expect('2past', '1|O121|');
        Observer.Expect('3past', '1|O122|');
        Observer.Verify();
    end;

    [Test]
    procedure View_45Rows_RecOnRow23_LastThenPrevious()
    // CLAIM: on the list with a SourceTableView, 45 rows and Rec left on row 23, Last() then Previous(): the open stands on O123 and reads O123..O142, O123..O103; Last() shows O145 and reads O123, O142..O145; Previous() shows O144 and reads nothing
    var
        P: TestPage "LT GV View List";
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(23);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('1last', Format(P.Last(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2prev', Format(P.Previous(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O123|R:O123;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;R:O131;R:O132;R:O133;R:O134;R:O135;R:O136;R:O137;R:O138;R:O139;R:O140;R:O141;R:O142;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;');
        Observer.Expect('1last', '1|O145|R:O123;R:O142;R:O143;R:O144;R:O145;');
        Observer.Expect('2prev', '1|O144|');
        Observer.Verify();
    end;

    [Test]
    procedure View_45Rows_RecOnRow23_FirstThenNext()
    // CLAIM: on the list with a SourceTableView, 45 rows and Rec left on row 23, First() then Next(): the open stands on O123 and reads O123..O142, O123..O103; First() shows O101 and reads O123, O103..O101; Next() shows O102 and reads nothing
    var
        P: TestPage "LT GV View List";
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(23);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('1first', Format(P.First(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2next', Format(P.Next(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O123|R:O123;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;R:O131;R:O132;R:O133;R:O134;R:O135;R:O136;R:O137;R:O138;R:O139;R:O140;R:O141;R:O142;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;');
        Observer.Expect('1first', '1|O101|R:O123;R:O103;R:O102;R:O101;');
        Observer.Expect('2next', '1|O102|');
        Observer.Verify();
    end;

    [Test]
    procedure View_45Rows_RecOnRow23_NextPastTheHeldRows()
    // CLAIM: on the list with a SourceTableView, 45 rows and Rec left on row 23, Next() 19 times, then twice more: the open stands on O123 and reads O123..O142, O123..O103; the walk shows O142 and reads O141..O145; the next move shows O143 and reads nothing; the one after shows O144 and reads nothing
    var
        P: TestPage "LT GV View List";
        I: Integer;
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(23);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        for I := 1 to 19 do
            P.Next();
        Observer.Observe('1walk', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2past', Format(P.Next(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('3past', Format(P.Next(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O123|R:O123;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;R:O131;R:O132;R:O133;R:O134;R:O135;R:O136;R:O137;R:O138;R:O139;R:O140;R:O141;R:O142;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;');
        Observer.Expect('1walk', 'O142|R:O141;R:O142;R:O143;R:O144;R:O145;');
        Observer.Expect('2past', '1|O143|');
        Observer.Expect('3past', '1|O144|');
        Observer.Verify();
    end;

    [Test]
    procedure View_45Rows_RecOnRow45_LastThenPrevious()
    // CLAIM: on the list with a SourceTableView, 45 rows and Rec left on row 45, Last() then Previous(): the open stands on O145 and reads O145..O125; Last() shows O145 and reads nothing; Previous() shows O144 and reads nothing
    var
        P: TestPage "LT GV View List";
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('1last', Format(P.Last(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2prev', Format(P.Previous(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O145|R:O145;R:O144;R:O143;R:O142;R:O141;R:O140;R:O139;R:O138;R:O137;R:O136;R:O135;R:O134;R:O133;R:O132;R:O131;R:O130;R:O129;R:O128;R:O127;R:O126;R:O125;');
        Observer.Expect('1last', '1|O145|');
        Observer.Expect('2prev', '1|O144|');
        Observer.Verify();
    end;

    [Test]
    procedure View_45Rows_RecOnRow45_FirstThenNext()
    // CLAIM: on the list with a SourceTableView, 45 rows and Rec left on row 45, First() then Next(): the open stands on O145 and reads O145..O125; First() shows O101 and reads O145, O125..O101; Next() shows O102 and reads nothing
    var
        P: TestPage "LT GV View List";
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('1first', Format(P.First(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2next', Format(P.Next(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O145|R:O145;R:O144;R:O143;R:O142;R:O141;R:O140;R:O139;R:O138;R:O137;R:O136;R:O135;R:O134;R:O133;R:O132;R:O131;R:O130;R:O129;R:O128;R:O127;R:O126;R:O125;');
        Observer.Expect('1first', '1|O101|R:O145;R:O125;R:O124;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('2next', '1|O102|');
        Observer.Verify();
    end;

    [Test]
    procedure View_45Rows_RecOnRow45_PreviousPastTheHeldRows()
    // CLAIM: on the list with a SourceTableView, 45 rows and Rec left on row 45, Previous() 20 times, then twice more: the open stands on O145 and reads O145..O125; the walk shows O125 and reads nothing; the next move shows O124 and reads O124..O105; the one after shows O123 and reads nothing
    var
        P: TestPage "LT GV View List";
        I: Integer;
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        for I := 1 to 20 do
            P.Previous();
        Observer.Observe('1walk', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2past', Format(P.Previous(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('3past', Format(P.Previous(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O145|R:O145;R:O144;R:O143;R:O142;R:O141;R:O140;R:O139;R:O138;R:O137;R:O136;R:O135;R:O134;R:O133;R:O132;R:O131;R:O130;R:O129;R:O128;R:O127;R:O126;R:O125;');
        Observer.Expect('1walk', 'O125|');
        Observer.Expect('2past', '1|O124|R:O124;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;');
        Observer.Expect('3past', '1|O123|');
        Observer.Verify();
    end;

    [Test]
    procedure View_45Rows_RecOnRow23_PreviousPastTheHeldRows()
    // CLAIM: on the list with a SourceTableView, 45 rows and Rec left on row 23, Previous() 20 times, then twice more: the open stands on O123 and reads O123..O142, O123..O103; the walk shows O103 and reads nothing; the next move answers false, shows O103 and reads O102..O101; the one after shows O102 and reads nothing
    var
        P: TestPage "LT GV View List";
        I: Integer;
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(23);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        for I := 1 to 20 do
            P.Previous();
        Observer.Observe('1walk', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2past', Format(P.Previous(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('3past', Format(P.Previous(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O123|R:O123;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;R:O131;R:O132;R:O133;R:O134;R:O135;R:O136;R:O137;R:O138;R:O139;R:O140;R:O141;R:O142;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;');
        Observer.Expect('1walk', 'O103|');
        Observer.Expect('2past', '0|O103|R:O102;R:O101;');
        Observer.Expect('3past', '1|O102|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_45Rows_RecOnRow1_LastThenPrevious()
    // CLAIM: on the list whose OnAfterGetRecord passes Rec to a codeunit, 45 rows and Rec left on row 1, Last() then Previous(): the open stands on O101 and reads O101..O120, O101; Last() shows O145 and reads O120..O145; Previous() shows O144 and reads nothing
    var
        P: TestPage "LT GV Call List";
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('1last', Format(P.Last(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2prev', Format(P.Previous(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O101|R:O101;R:O102;R:O103;R:O104;R:O105;R:O106;R:O107;R:O108;R:O109;R:O110;R:O111;R:O112;R:O113;R:O114;R:O115;R:O116;R:O117;R:O118;R:O119;R:O120;R:O101;');
        Observer.Expect('1last', '1|O145|R:O120;R:O121;R:O122;R:O123;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;R:O131;R:O132;R:O133;R:O134;R:O135;R:O136;R:O137;R:O138;R:O139;R:O140;R:O141;R:O142;R:O143;R:O144;R:O145;');
        Observer.Expect('2prev', '1|O144|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_45Rows_RecOnRow1_FirstThenNext()
    // CLAIM: on the list whose OnAfterGetRecord passes Rec to a codeunit, 45 rows and Rec left on row 1, First() then Next(): the open stands on O101 and reads O101..O120, O101; First() shows O101 and reads nothing; Next() shows O102 and reads nothing
    var
        P: TestPage "LT GV Call List";
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('1first', Format(P.First(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2next', Format(P.Next(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O101|R:O101;R:O102;R:O103;R:O104;R:O105;R:O106;R:O107;R:O108;R:O109;R:O110;R:O111;R:O112;R:O113;R:O114;R:O115;R:O116;R:O117;R:O118;R:O119;R:O120;R:O101;');
        Observer.Expect('1first', '1|O101|');
        Observer.Expect('2next', '1|O102|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_45Rows_RecOnRow1_NextPastTheHeldRows()
    // CLAIM: on the list whose OnAfterGetRecord passes Rec to a codeunit, 45 rows and Rec left on row 1, Next() 19 times, then twice more: the open stands on O101 and reads O101..O120, O101; the walk shows O120 and reads O119..O140; the next move shows O121 and reads nothing; the one after shows O122 and reads nothing
    var
        P: TestPage "LT GV Call List";
        I: Integer;
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        for I := 1 to 19 do
            P.Next();
        Observer.Observe('1walk', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2past', Format(P.Next(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('3past', Format(P.Next(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O101|R:O101;R:O102;R:O103;R:O104;R:O105;R:O106;R:O107;R:O108;R:O109;R:O110;R:O111;R:O112;R:O113;R:O114;R:O115;R:O116;R:O117;R:O118;R:O119;R:O120;R:O101;');
        Observer.Expect('1walk', 'O120|R:O119;R:O120;R:O121;R:O122;R:O123;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;R:O131;R:O132;R:O133;R:O134;R:O135;R:O136;R:O137;R:O138;R:O139;R:O140;');
        Observer.Expect('2past', '1|O121|');
        Observer.Expect('3past', '1|O122|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_45Rows_RecOnRow23_LastThenPrevious()
    // CLAIM: on the list whose OnAfterGetRecord passes Rec to a codeunit, 45 rows and Rec left on row 23, Last() then Previous(): the open stands on O123 and reads O123..O142, O123..O103; Last() shows O145 and reads O123, O142..O145; Previous() shows O144 and reads nothing
    var
        P: TestPage "LT GV Call List";
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(23);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('1last', Format(P.Last(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2prev', Format(P.Previous(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O123|R:O123;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;R:O131;R:O132;R:O133;R:O134;R:O135;R:O136;R:O137;R:O138;R:O139;R:O140;R:O141;R:O142;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;');
        Observer.Expect('1last', '1|O145|R:O123;R:O142;R:O143;R:O144;R:O145;');
        Observer.Expect('2prev', '1|O144|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_45Rows_RecOnRow23_FirstThenNext()
    // CLAIM: on the list whose OnAfterGetRecord passes Rec to a codeunit, 45 rows and Rec left on row 23, First() then Next(): the open stands on O123 and reads O123..O142, O123..O103; First() shows O101 and reads O123, O103..O101; Next() shows O102 and reads nothing
    var
        P: TestPage "LT GV Call List";
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(23);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('1first', Format(P.First(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2next', Format(P.Next(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O123|R:O123;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;R:O131;R:O132;R:O133;R:O134;R:O135;R:O136;R:O137;R:O138;R:O139;R:O140;R:O141;R:O142;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;');
        Observer.Expect('1first', '1|O101|R:O123;R:O103;R:O102;R:O101;');
        Observer.Expect('2next', '1|O102|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_45Rows_RecOnRow23_NextPastTheHeldRows()
    // CLAIM: on the list whose OnAfterGetRecord passes Rec to a codeunit, 45 rows and Rec left on row 23, Next() 19 times, then twice more: the open stands on O123 and reads O123..O142, O123..O103; the walk shows O142 and reads O141..O145; the next move shows O143 and reads nothing; the one after shows O144 and reads nothing
    var
        P: TestPage "LT GV Call List";
        I: Integer;
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(23);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        for I := 1 to 19 do
            P.Next();
        Observer.Observe('1walk', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2past', Format(P.Next(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('3past', Format(P.Next(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O123|R:O123;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;R:O131;R:O132;R:O133;R:O134;R:O135;R:O136;R:O137;R:O138;R:O139;R:O140;R:O141;R:O142;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;');
        Observer.Expect('1walk', 'O142|R:O141;R:O142;R:O143;R:O144;R:O145;');
        Observer.Expect('2past', '1|O143|');
        Observer.Expect('3past', '1|O144|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_45Rows_RecOnRow45_LastThenPrevious()
    // CLAIM: on the list whose OnAfterGetRecord passes Rec to a codeunit, 45 rows and Rec left on row 45, Last() then Previous(): the open stands on O145 and reads O145..O125; Last() shows O145 and reads nothing; Previous() shows O144 and reads nothing
    var
        P: TestPage "LT GV Call List";
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('1last', Format(P.Last(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2prev', Format(P.Previous(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O145|R:O145;R:O144;R:O143;R:O142;R:O141;R:O140;R:O139;R:O138;R:O137;R:O136;R:O135;R:O134;R:O133;R:O132;R:O131;R:O130;R:O129;R:O128;R:O127;R:O126;R:O125;');
        Observer.Expect('1last', '1|O145|');
        Observer.Expect('2prev', '1|O144|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_45Rows_RecOnRow45_FirstThenNext()
    // CLAIM: on the list whose OnAfterGetRecord passes Rec to a codeunit, 45 rows and Rec left on row 45, First() then Next(): the open stands on O145 and reads O145..O125; First() shows O101 and reads O145, O125..O101; Next() shows O102 and reads nothing
    var
        P: TestPage "LT GV Call List";
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('1first', Format(P.First(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2next', Format(P.Next(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O145|R:O145;R:O144;R:O143;R:O142;R:O141;R:O140;R:O139;R:O138;R:O137;R:O136;R:O135;R:O134;R:O133;R:O132;R:O131;R:O130;R:O129;R:O128;R:O127;R:O126;R:O125;');
        Observer.Expect('1first', '1|O101|R:O145;R:O125;R:O124;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('2next', '1|O102|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_45Rows_RecOnRow45_PreviousPastTheHeldRows()
    // CLAIM: on the list whose OnAfterGetRecord passes Rec to a codeunit, 45 rows and Rec left on row 45, Previous() 20 times, then twice more: the open stands on O145 and reads O145..O125; the walk shows O125 and reads nothing; the next move shows O124 and reads O124..O105; the one after shows O123 and reads nothing
    var
        P: TestPage "LT GV Call List";
        I: Integer;
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        for I := 1 to 20 do
            P.Previous();
        Observer.Observe('1walk', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2past', Format(P.Previous(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('3past', Format(P.Previous(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O145|R:O145;R:O144;R:O143;R:O142;R:O141;R:O140;R:O139;R:O138;R:O137;R:O136;R:O135;R:O134;R:O133;R:O132;R:O131;R:O130;R:O129;R:O128;R:O127;R:O126;R:O125;');
        Observer.Expect('1walk', 'O125|');
        Observer.Expect('2past', '1|O124|R:O124;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;');
        Observer.Expect('3past', '1|O123|');
        Observer.Verify();
    end;

    [Test]
    procedure Call_45Rows_RecOnRow23_PreviousPastTheHeldRows()
    // CLAIM: on the list whose OnAfterGetRecord passes Rec to a codeunit, 45 rows and Rec left on row 23, Previous() 20 times, then twice more: the open stands on O123 and reads O123..O142, O123..O103; the walk shows O103 and reads nothing; the next move answers false, shows O103 and reads O102..O101; the one after shows O102 and reads nothing
    var
        P: TestPage "LT GV Call List";
        I: Integer;
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(23);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        for I := 1 to 20 do
            P.Previous();
        Observer.Observe('1walk', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2past', Format(P.Previous(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('3past', Format(P.Previous(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O123|R:O123;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;R:O131;R:O132;R:O133;R:O134;R:O135;R:O136;R:O137;R:O138;R:O139;R:O140;R:O141;R:O142;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;');
        Observer.Expect('1walk', 'O103|');
        Observer.Expect('2past', '0|O103|R:O102;R:O101;');
        Observer.Expect('3past', '1|O102|');
        Observer.Verify();
    end;

    [Test]
    procedure Both_45Rows_RecOnRow1_LastThenPrevious()
    // CLAIM: on the list with both, 45 rows and Rec left on row 1, Last() then Previous(): the open stands on O101 and reads O101..O120, O101; Last() shows O145 and reads O120..O145; Previous() shows O144 and reads nothing
    var
        P: TestPage "LT GV Both List";
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('1last', Format(P.Last(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2prev', Format(P.Previous(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O101|R:O101;R:O102;R:O103;R:O104;R:O105;R:O106;R:O107;R:O108;R:O109;R:O110;R:O111;R:O112;R:O113;R:O114;R:O115;R:O116;R:O117;R:O118;R:O119;R:O120;R:O101;');
        Observer.Expect('1last', '1|O145|R:O120;R:O121;R:O122;R:O123;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;R:O131;R:O132;R:O133;R:O134;R:O135;R:O136;R:O137;R:O138;R:O139;R:O140;R:O141;R:O142;R:O143;R:O144;R:O145;');
        Observer.Expect('2prev', '1|O144|');
        Observer.Verify();
    end;

    [Test]
    procedure Both_45Rows_RecOnRow1_FirstThenNext()
    // CLAIM: on the list with both, 45 rows and Rec left on row 1, First() then Next(): the open stands on O101 and reads O101..O120, O101; First() shows O101 and reads nothing; Next() shows O102 and reads nothing
    var
        P: TestPage "LT GV Both List";
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('1first', Format(P.First(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2next', Format(P.Next(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O101|R:O101;R:O102;R:O103;R:O104;R:O105;R:O106;R:O107;R:O108;R:O109;R:O110;R:O111;R:O112;R:O113;R:O114;R:O115;R:O116;R:O117;R:O118;R:O119;R:O120;R:O101;');
        Observer.Expect('1first', '1|O101|');
        Observer.Expect('2next', '1|O102|');
        Observer.Verify();
    end;

    [Test]
    procedure Both_45Rows_RecOnRow1_NextPastTheHeldRows()
    // CLAIM: on the list with both, 45 rows and Rec left on row 1, Next() 19 times, then twice more: the open stands on O101 and reads O101..O120, O101; the walk shows O120 and reads O119..O140; the next move shows O121 and reads nothing; the one after shows O122 and reads nothing
    var
        P: TestPage "LT GV Both List";
        I: Integer;
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        for I := 1 to 19 do
            P.Next();
        Observer.Observe('1walk', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2past', Format(P.Next(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('3past', Format(P.Next(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O101|R:O101;R:O102;R:O103;R:O104;R:O105;R:O106;R:O107;R:O108;R:O109;R:O110;R:O111;R:O112;R:O113;R:O114;R:O115;R:O116;R:O117;R:O118;R:O119;R:O120;R:O101;');
        Observer.Expect('1walk', 'O120|R:O119;R:O120;R:O121;R:O122;R:O123;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;R:O131;R:O132;R:O133;R:O134;R:O135;R:O136;R:O137;R:O138;R:O139;R:O140;');
        Observer.Expect('2past', '1|O121|');
        Observer.Expect('3past', '1|O122|');
        Observer.Verify();
    end;

    [Test]
    procedure Both_45Rows_RecOnRow23_LastThenPrevious()
    // CLAIM: on the list with both, 45 rows and Rec left on row 23, Last() then Previous(): the open stands on O123 and reads O123..O142, O123..O103; Last() shows O145 and reads O123, O142..O145; Previous() shows O144 and reads nothing
    var
        P: TestPage "LT GV Both List";
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(23);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('1last', Format(P.Last(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2prev', Format(P.Previous(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O123|R:O123;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;R:O131;R:O132;R:O133;R:O134;R:O135;R:O136;R:O137;R:O138;R:O139;R:O140;R:O141;R:O142;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;');
        Observer.Expect('1last', '1|O145|R:O123;R:O142;R:O143;R:O144;R:O145;');
        Observer.Expect('2prev', '1|O144|');
        Observer.Verify();
    end;

    [Test]
    procedure Both_45Rows_RecOnRow23_FirstThenNext()
    // CLAIM: on the list with both, 45 rows and Rec left on row 23, First() then Next(): the open stands on O123 and reads O123..O142, O123..O103; First() shows O101 and reads O123, O103..O101; Next() shows O102 and reads nothing
    var
        P: TestPage "LT GV Both List";
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(23);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('1first', Format(P.First(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2next', Format(P.Next(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O123|R:O123;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;R:O131;R:O132;R:O133;R:O134;R:O135;R:O136;R:O137;R:O138;R:O139;R:O140;R:O141;R:O142;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;');
        Observer.Expect('1first', '1|O101|R:O123;R:O103;R:O102;R:O101;');
        Observer.Expect('2next', '1|O102|');
        Observer.Verify();
    end;

    [Test]
    procedure Both_45Rows_RecOnRow23_NextPastTheHeldRows()
    // CLAIM: on the list with both, 45 rows and Rec left on row 23, Next() 19 times, then twice more: the open stands on O123 and reads O123..O142, O123..O103; the walk shows O142 and reads O141..O145; the next move shows O143 and reads nothing; the one after shows O144 and reads nothing
    var
        P: TestPage "LT GV Both List";
        I: Integer;
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(23);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        for I := 1 to 19 do
            P.Next();
        Observer.Observe('1walk', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2past', Format(P.Next(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('3past', Format(P.Next(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O123|R:O123;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;R:O131;R:O132;R:O133;R:O134;R:O135;R:O136;R:O137;R:O138;R:O139;R:O140;R:O141;R:O142;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;');
        Observer.Expect('1walk', 'O142|R:O141;R:O142;R:O143;R:O144;R:O145;');
        Observer.Expect('2past', '1|O143|');
        Observer.Expect('3past', '1|O144|');
        Observer.Verify();
    end;

    [Test]
    procedure Both_45Rows_RecOnRow45_LastThenPrevious()
    // CLAIM: on the list with both, 45 rows and Rec left on row 45, Last() then Previous(): the open stands on O145 and reads O145..O125; Last() shows O145 and reads nothing; Previous() shows O144 and reads nothing
    var
        P: TestPage "LT GV Both List";
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('1last', Format(P.Last(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2prev', Format(P.Previous(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O145|R:O145;R:O144;R:O143;R:O142;R:O141;R:O140;R:O139;R:O138;R:O137;R:O136;R:O135;R:O134;R:O133;R:O132;R:O131;R:O130;R:O129;R:O128;R:O127;R:O126;R:O125;');
        Observer.Expect('1last', '1|O145|');
        Observer.Expect('2prev', '1|O144|');
        Observer.Verify();
    end;

    [Test]
    procedure Both_45Rows_RecOnRow45_FirstThenNext()
    // CLAIM: on the list with both, 45 rows and Rec left on row 45, First() then Next(): the open stands on O145 and reads O145..O125; First() shows O101 and reads O145, O125..O101; Next() shows O102 and reads nothing
    var
        P: TestPage "LT GV Both List";
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('1first', Format(P.First(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2next', Format(P.Next(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O145|R:O145;R:O144;R:O143;R:O142;R:O141;R:O140;R:O139;R:O138;R:O137;R:O136;R:O135;R:O134;R:O133;R:O132;R:O131;R:O130;R:O129;R:O128;R:O127;R:O126;R:O125;');
        Observer.Expect('1first', '1|O101|R:O145;R:O125;R:O124;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('2next', '1|O102|');
        Observer.Verify();
    end;

    [Test]
    procedure Both_45Rows_RecOnRow45_PreviousPastTheHeldRows()
    // CLAIM: on the list with both, 45 rows and Rec left on row 45, Previous() 20 times, then twice more: the open stands on O145 and reads O145..O125; the walk shows O125 and reads nothing; the next move shows O124 and reads O124..O105; the one after shows O123 and reads nothing
    var
        P: TestPage "LT GV Both List";
        I: Integer;
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        for I := 1 to 20 do
            P.Previous();
        Observer.Observe('1walk', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2past', Format(P.Previous(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('3past', Format(P.Previous(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O145|R:O145;R:O144;R:O143;R:O142;R:O141;R:O140;R:O139;R:O138;R:O137;R:O136;R:O135;R:O134;R:O133;R:O132;R:O131;R:O130;R:O129;R:O128;R:O127;R:O126;R:O125;');
        Observer.Expect('1walk', 'O125|');
        Observer.Expect('2past', '1|O124|R:O124;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;');
        Observer.Expect('3past', '1|O123|');
        Observer.Verify();
    end;

    [Test]
    procedure Both_45Rows_RecOnRow23_PreviousPastTheHeldRows()
    // CLAIM: on the list with both, 45 rows and Rec left on row 23, Previous() 20 times, then twice more: the open stands on O123 and reads O123..O142, O123..O103; the walk shows O103 and reads nothing; the next move answers false, shows O103 and reads O102..O101; the one after shows O102 and reads nothing
    var
        P: TestPage "LT GV Both List";
        I: Integer;
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(23);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        for I := 1 to 20 do
            P.Previous();
        Observer.Observe('1walk', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2past', Format(P.Previous(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('3past', Format(P.Previous(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O123|R:O123;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;R:O131;R:O132;R:O133;R:O134;R:O135;R:O136;R:O137;R:O138;R:O139;R:O140;R:O141;R:O142;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;');
        Observer.Expect('1walk', 'O103|');
        Observer.Expect('2past', '0|O103|R:O102;R:O101;');
        Observer.Expect('3past', '1|O102|');
        Observer.Verify();
    end;

    [Test]
    procedure Param_45Rows_RecOnRow1_LastThenPrevious()
    // CLAIM: on the list whose OnAfterGetRecord passes Rec to a non-temporary Record parameter, 45 rows and Rec left on row 1, Last() then Previous(): the open stands on O101 and reads O101..O120, O101; Last() shows O145 and reads O120..O145; Previous() shows O144 and reads nothing
    var
        P: TestPage "LT GV Row Param List";
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('1last', Format(P.Last(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2prev', Format(P.Previous(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O101|R:O101;R:O102;R:O103;R:O104;R:O105;R:O106;R:O107;R:O108;R:O109;R:O110;R:O111;R:O112;R:O113;R:O114;R:O115;R:O116;R:O117;R:O118;R:O119;R:O120;R:O101;');
        Observer.Expect('1last', '1|O145|R:O120;R:O121;R:O122;R:O123;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;R:O131;R:O132;R:O133;R:O134;R:O135;R:O136;R:O137;R:O138;R:O139;R:O140;R:O141;R:O142;R:O143;R:O144;R:O145;');
        Observer.Expect('2prev', '1|O144|');
        Observer.Verify();
    end;

    [Test]
    procedure Param_45Rows_RecOnRow1_FirstThenNext()
    // CLAIM: on the list whose OnAfterGetRecord passes Rec to a non-temporary Record parameter, 45 rows and Rec left on row 1, First() then Next(): the open stands on O101 and reads O101..O120, O101; First() shows O101 and reads nothing; Next() shows O102 and reads nothing
    var
        P: TestPage "LT GV Row Param List";
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('1first', Format(P.First(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2next', Format(P.Next(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O101|R:O101;R:O102;R:O103;R:O104;R:O105;R:O106;R:O107;R:O108;R:O109;R:O110;R:O111;R:O112;R:O113;R:O114;R:O115;R:O116;R:O117;R:O118;R:O119;R:O120;R:O101;');
        Observer.Expect('1first', '1|O101|');
        Observer.Expect('2next', '1|O102|');
        Observer.Verify();
    end;

    [Test]
    procedure Param_45Rows_RecOnRow1_NextPastTheHeldRows()
    // CLAIM: on the list whose OnAfterGetRecord passes Rec to a non-temporary Record parameter, 45 rows and Rec left on row 1, Next() 19 times, then twice more: the open stands on O101 and reads O101..O120, O101; the walk shows O120 and reads O119..O140; the next move shows O121 and reads nothing; the one after shows O122 and reads nothing
    var
        P: TestPage "LT GV Row Param List";
        I: Integer;
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(1);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        for I := 1 to 19 do
            P.Next();
        Observer.Observe('1walk', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2past', Format(P.Next(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('3past', Format(P.Next(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O101|R:O101;R:O102;R:O103;R:O104;R:O105;R:O106;R:O107;R:O108;R:O109;R:O110;R:O111;R:O112;R:O113;R:O114;R:O115;R:O116;R:O117;R:O118;R:O119;R:O120;R:O101;');
        Observer.Expect('1walk', 'O120|R:O119;R:O120;R:O121;R:O122;R:O123;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;R:O131;R:O132;R:O133;R:O134;R:O135;R:O136;R:O137;R:O138;R:O139;R:O140;');
        Observer.Expect('2past', '1|O121|');
        Observer.Expect('3past', '1|O122|');
        Observer.Verify();
    end;

    [Test]
    procedure Param_45Rows_RecOnRow23_LastThenPrevious()
    // CLAIM: on the list whose OnAfterGetRecord passes Rec to a non-temporary Record parameter, 45 rows and Rec left on row 23, Last() then Previous(): the open stands on O123 and reads O123..O142, O123..O103; Last() shows O145 and reads O123, O142..O145; Previous() shows O144 and reads nothing
    var
        P: TestPage "LT GV Row Param List";
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(23);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('1last', Format(P.Last(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2prev', Format(P.Previous(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O123|R:O123;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;R:O131;R:O132;R:O133;R:O134;R:O135;R:O136;R:O137;R:O138;R:O139;R:O140;R:O141;R:O142;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;');
        Observer.Expect('1last', '1|O145|R:O123;R:O142;R:O143;R:O144;R:O145;');
        Observer.Expect('2prev', '1|O144|');
        Observer.Verify();
    end;

    [Test]
    procedure Param_45Rows_RecOnRow23_FirstThenNext()
    // CLAIM: on the list whose OnAfterGetRecord passes Rec to a non-temporary Record parameter, 45 rows and Rec left on row 23, First() then Next(): the open stands on O123 and reads O123..O142, O123..O103; First() shows O101 and reads O123, O103..O101; Next() shows O102 and reads nothing
    var
        P: TestPage "LT GV Row Param List";
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(23);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('1first', Format(P.First(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2next', Format(P.Next(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O123|R:O123;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;R:O131;R:O132;R:O133;R:O134;R:O135;R:O136;R:O137;R:O138;R:O139;R:O140;R:O141;R:O142;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;');
        Observer.Expect('1first', '1|O101|R:O123;R:O103;R:O102;R:O101;');
        Observer.Expect('2next', '1|O102|');
        Observer.Verify();
    end;

    [Test]
    procedure Param_45Rows_RecOnRow23_NextPastTheHeldRows()
    // CLAIM: on the list whose OnAfterGetRecord passes Rec to a non-temporary Record parameter, 45 rows and Rec left on row 23, Next() 19 times, then twice more: the open stands on O123 and reads O123..O142, O123..O103; the walk shows O142 and reads O141..O145; the next move shows O143 and reads nothing; the one after shows O144 and reads nothing
    var
        P: TestPage "LT GV Row Param List";
        I: Integer;
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(23);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        for I := 1 to 19 do
            P.Next();
        Observer.Observe('1walk', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2past', Format(P.Next(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('3past', Format(P.Next(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O123|R:O123;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;R:O131;R:O132;R:O133;R:O134;R:O135;R:O136;R:O137;R:O138;R:O139;R:O140;R:O141;R:O142;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;');
        Observer.Expect('1walk', 'O142|R:O141;R:O142;R:O143;R:O144;R:O145;');
        Observer.Expect('2past', '1|O143|');
        Observer.Expect('3past', '1|O144|');
        Observer.Verify();
    end;

    [Test]
    procedure Param_45Rows_RecOnRow45_LastThenPrevious()
    // CLAIM: on the list whose OnAfterGetRecord passes Rec to a non-temporary Record parameter, 45 rows and Rec left on row 45, Last() then Previous(): the open stands on O145 and reads O145..O125; Last() shows O145 and reads nothing; Previous() shows O144 and reads nothing
    var
        P: TestPage "LT GV Row Param List";
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('1last', Format(P.Last(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2prev', Format(P.Previous(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O145|R:O145;R:O144;R:O143;R:O142;R:O141;R:O140;R:O139;R:O138;R:O137;R:O136;R:O135;R:O134;R:O133;R:O132;R:O131;R:O130;R:O129;R:O128;R:O127;R:O126;R:O125;');
        Observer.Expect('1last', '1|O145|');
        Observer.Expect('2prev', '1|O144|');
        Observer.Verify();
    end;

    [Test]
    procedure Param_45Rows_RecOnRow45_FirstThenNext()
    // CLAIM: on the list whose OnAfterGetRecord passes Rec to a non-temporary Record parameter, 45 rows and Rec left on row 45, First() then Next(): the open stands on O145 and reads O145..O125; First() shows O101 and reads O145, O125..O101; Next() shows O102 and reads nothing
    var
        P: TestPage "LT GV Row Param List";
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('1first', Format(P.First(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2next', Format(P.Next(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O145|R:O145;R:O144;R:O143;R:O142;R:O141;R:O140;R:O139;R:O138;R:O137;R:O136;R:O135;R:O134;R:O133;R:O132;R:O131;R:O130;R:O129;R:O128;R:O127;R:O126;R:O125;');
        Observer.Expect('1first', '1|O101|R:O145;R:O125;R:O124;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;R:O102;R:O101;');
        Observer.Expect('2next', '1|O102|');
        Observer.Verify();
    end;

    [Test]
    procedure Param_45Rows_RecOnRow45_PreviousPastTheHeldRows()
    // CLAIM: on the list whose OnAfterGetRecord passes Rec to a non-temporary Record parameter, 45 rows and Rec left on row 45, Previous() 20 times, then twice more: the open stands on O145 and reads O145..O125; the walk shows O125 and reads nothing; the next move shows O124 and reads O124..O105; the one after shows O123 and reads nothing
    var
        P: TestPage "LT GV Row Param List";
        I: Integer;
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(45);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        for I := 1 to 20 do
            P.Previous();
        Observer.Observe('1walk', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2past', Format(P.Previous(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('3past', Format(P.Previous(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O145|R:O145;R:O144;R:O143;R:O142;R:O141;R:O140;R:O139;R:O138;R:O137;R:O136;R:O135;R:O134;R:O133;R:O132;R:O131;R:O130;R:O129;R:O128;R:O127;R:O126;R:O125;');
        Observer.Expect('1walk', 'O125|');
        Observer.Expect('2past', '1|O124|R:O124;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;');
        Observer.Expect('3past', '1|O123|');
        Observer.Verify();
    end;

    [Test]
    procedure Param_45Rows_RecOnRow23_PreviousPastTheHeldRows()
    // CLAIM: on the list whose OnAfterGetRecord passes Rec to a non-temporary Record parameter, 45 rows and Rec left on row 23, Previous() 20 times, then twice more: the open stands on O123 and reads O123..O142, O123..O103; the walk shows O103 and reads nothing; the next move answers false, shows O103 and reads O102..O101; the one after shows O102 and reads nothing
    var
        P: TestPage "LT GV Row Param List";
        I: Integer;
    begin
        Initialize(45, 1, 45);
        Setup.StandOn(23);
        P.OpenView();
        Observer.Observe('open', P."No.".Value() + '|' + Trace.Take());
        for I := 1 to 20 do
            P.Previous();
        Observer.Observe('1walk', P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('2past', Format(P.Previous(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        Observer.Observe('3past', Format(P.Previous(), 0, 2) + '|' + P."No.".Value() + '|' + Trace.Take());
        P.Close();
        Observer.Expect('open', 'O123|R:O123;R:O124;R:O125;R:O126;R:O127;R:O128;R:O129;R:O130;R:O131;R:O132;R:O133;R:O134;R:O135;R:O136;R:O137;R:O138;R:O139;R:O140;R:O141;R:O142;R:O123;R:O122;R:O121;R:O120;R:O119;R:O118;R:O117;R:O116;R:O115;R:O114;R:O113;R:O112;R:O111;R:O110;R:O109;R:O108;R:O107;R:O106;R:O105;R:O104;R:O103;');
        Observer.Expect('1walk', 'O103|');
        Observer.Expect('2past', '0|O103|R:O102;R:O101;');
        Observer.Expect('3past', '1|O102|');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryFilterView(var P: TestPage "LT GV View List")
    begin
        P.Filter.SetFilter(Item, 'BIKE');
    end;

    [TryFunction]
    local procedure TryGoToView(var P: TestPage "LT GV View List"; No: Code[20]; var Found: Boolean)
    var
        Row: Record "LT GV Row" temporary;
    begin
        Row."No." := No;
        Found := P.GoToRecord(Row);
    end;

    local procedure GoToView(var P: TestPage "LT GV View List"; No: Code[20]; Cell: Text)
    var
        Found: Boolean;
    begin
        if TryGoToView(P, No, Found) then begin
            Observer.Observe(Cell + '-goto', Format(Found));
            Observer.Observe(Cell + '-shown', P."No.".Value() + '|' + P.Bike.Value());
        end else
            Observer.ObserveError(Cell + '-goto');
        Observer.Observe(Cell + '-log', Trace.Take());
    end;

    [TryFunction]
    local procedure TryFilterCall(var P: TestPage "LT GV Call List")
    begin
        P.Filter.SetFilter(Item, 'BIKE');
    end;

    [TryFunction]
    local procedure TryGoToCall(var P: TestPage "LT GV Call List"; No: Code[20]; var Found: Boolean)
    var
        Row: Record "LT GV Row" temporary;
    begin
        Row."No." := No;
        Found := P.GoToRecord(Row);
    end;

    local procedure GoToCall(var P: TestPage "LT GV Call List"; No: Code[20]; Cell: Text)
    var
        Found: Boolean;
    begin
        if TryGoToCall(P, No, Found) then begin
            Observer.Observe(Cell + '-goto', Format(Found));
            Observer.Observe(Cell + '-shown', P."No.".Value() + '|' + P.Bike.Value());
        end else
            Observer.ObserveError(Cell + '-goto');
        Observer.Observe(Cell + '-log', Trace.Take());
    end;

    [TryFunction]
    local procedure TryFilterBoth(var P: TestPage "LT GV Both List")
    begin
        P.Filter.SetFilter(Item, 'BIKE');
    end;

    [TryFunction]
    local procedure TryGoToBoth(var P: TestPage "LT GV Both List"; No: Code[20]; var Found: Boolean)
    var
        Row: Record "LT GV Row" temporary;
    begin
        Row."No." := No;
        Found := P.GoToRecord(Row);
    end;

    local procedure GoToBoth(var P: TestPage "LT GV Both List"; No: Code[20]; Cell: Text)
    var
        Found: Boolean;
    begin
        if TryGoToBoth(P, No, Found) then begin
            Observer.Observe(Cell + '-goto', Format(Found));
            Observer.Observe(Cell + '-shown', P."No.".Value() + '|' + P.Bike.Value());
        end else
            Observer.ObserveError(Cell + '-goto');
        Observer.Observe(Cell + '-log', Trace.Take());
    end;

    [TryFunction]
    local procedure TryFilterLog(var P: TestPage "LT GV Log List")
    begin
        P.Filter.SetFilter(Item, 'BIKE');
    end;

    [TryFunction]
    local procedure TryGoToLog(var P: TestPage "LT GV Log List"; No: Code[20]; var Found: Boolean)
    var
        Row: Record "LT GV Row" temporary;
    begin
        Row."No." := No;
        Found := P.GoToRecord(Row);
    end;

    local procedure GoToLog(var P: TestPage "LT GV Log List"; No: Code[20]; Cell: Text)
    var
        Found: Boolean;
    begin
        if TryGoToLog(P, No, Found) then begin
            Observer.Observe(Cell + '-goto', Format(Found));
            Observer.Observe(Cell + '-shown', P."No.".Value() + '|' + P.Bike.Value());
        end else
            Observer.ObserveError(Cell + '-goto');
        Observer.Observe(Cell + '-log', Trace.Take());
    end;

    local procedure Initialize(Total: Integer; FirstMatch: Integer; LastMatch: Integer)
    begin
        Observer.Discard();
        Trace.Reset();
        Setup.Setup(Total, FirstMatch, LastMatch);
    end;
}
