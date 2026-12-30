// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-gotorecord-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-sourcetableview-property
// Scope: in-scope (Cloud). TestPage, no UI handlers.
// Fixtures used: Probe Observer (codeunit 69160), SH Trace (codeunit 53001); own table 68993, codeunits 68994 and 68995,
//   pages 68996 to 68999, test codeunit 68996
// Probe (al-runner issue 12431): TestPage.Filter.SetFilter, then TestPage.GoToRecord, on a list over a temporary table with
//   OnFindRecord and OnAfterGetRecord that also has a SourceTableView on the primary key, or whose OnAfterGetRecord passes Rec
//   by var to another codeunit, or both with a systempart and a codeunit call in OnFindRecord. Page 68999 logs OnFindRecord.
//   Cells leave no, one, two or 25 rows in the filter.
// Log: F:<row Rec stood on><which>=<answer>@<row after> for OnFindRecord, R:<row> for OnAfterGetRecord.
// Not measured: OnFindRecord's log for a page with the SourceTableView or the codeunit call alone; a SourceTableView with a filter, another key or descending, OpenEdit, OnNextRecord, OnAfterGetCurrRecord.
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

    procedure Setup(NewTotal: Integer; NewFirstMatch: Integer; NewLastMatch: Integer)
    begin
        Total := NewTotal;
        FirstMatch := NewFirstMatch;
        LastMatch := NewLastMatch;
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

    procedure IsBike(var Row: Record "LT GV Row" temporary): Boolean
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

codeunit 68996 "LT GV GoTo After Filter Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Setup: Codeunit "LT GV Setup";
        Trace: Codeunit "SH Trace";

    [Test]
    procedure View_TwoRows_SetFilterThenGoToRecord()
    // CLAIM: observe: on the list with a SourceTableView, SetFilter leaving the last two of 10 rows, then GoToRecord to the first and last of them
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
        Observer.Finish();
    end;

    [Test]
    procedure View_OneRow_SetFilterThenGoToRecord()
    // CLAIM: observe: on the list with a SourceTableView, SetFilter leaving one of 10 rows, then GoToRecord to the first and last of them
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
        Observer.Finish();
    end;

    [Test]
    procedure View_TwentyFiveRows_SetFilterThenGoToRecord()
    // CLAIM: observe: on the list with a SourceTableView, SetFilter leaving 25 of 30 rows, then GoToRecord to the first and last of them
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
        Observer.Finish();
    end;

    [Test]
    procedure View_NoRow_SetFilter()
    // CLAIM: observe: on the list with a SourceTableView, SetFilter leaving no row of 10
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
        Observer.Finish();
    end;

    [Test]
    procedure Call_TwoRows_SetFilterThenGoToRecord()
    // CLAIM: observe: on the list whose OnAfterGetRecord passes Rec to a codeunit, SetFilter leaving the last two of 10 rows, then GoToRecord to the first and last of them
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
        Observer.Finish();
    end;

    [Test]
    procedure Call_OneRow_SetFilterThenGoToRecord()
    // CLAIM: observe: on the list whose OnAfterGetRecord passes Rec to a codeunit, SetFilter leaving one of 10 rows, then GoToRecord to the first and last of them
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
        Observer.Finish();
    end;

    [Test]
    procedure Call_TwentyFiveRows_SetFilterThenGoToRecord()
    // CLAIM: observe: on the list whose OnAfterGetRecord passes Rec to a codeunit, SetFilter leaving 25 of 30 rows, then GoToRecord to the first and last of them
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
        Observer.Finish();
    end;

    [Test]
    procedure Call_NoRow_SetFilter()
    // CLAIM: observe: on the list whose OnAfterGetRecord passes Rec to a codeunit, SetFilter leaving no row of 10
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
        Observer.Finish();
    end;

    [Test]
    procedure Both_TwoRows_SetFilterThenGoToRecord()
    // CLAIM: observe: on the list with a SourceTableView, that codeunit call and a systempart, SetFilter leaving the last two of 10 rows, then GoToRecord to the first and last of them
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
        Observer.Finish();
    end;

    [Test]
    procedure Both_OneRow_SetFilterThenGoToRecord()
    // CLAIM: observe: on the list with a SourceTableView, that codeunit call and a systempart, SetFilter leaving one of 10 rows, then GoToRecord to the first and last of them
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
        Observer.Finish();
    end;

    [Test]
    procedure Both_TwentyFiveRows_SetFilterThenGoToRecord()
    // CLAIM: observe: on the list with a SourceTableView, that codeunit call and a systempart, SetFilter leaving 25 of 30 rows, then GoToRecord to the first and last of them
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
        Observer.Finish();
    end;

    [Test]
    procedure Both_NoRow_SetFilter()
    // CLAIM: observe: on the list with a SourceTableView, that codeunit call and a systempart, SetFilter leaving no row of 10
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
        Observer.Finish();
    end;

    [Test]
    procedure Log_TwoRows_SetFilterThenGoToRecord()
    // CLAIM: observe: on the list of the same kind that logs OnFindRecord, SetFilter leaving the last two of 10 rows, then GoToRecord to the first and last of them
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
        Observer.Finish();
    end;

    [Test]
    procedure Log_OneRow_SetFilterThenGoToRecord()
    // CLAIM: observe: on the list of the same kind that logs OnFindRecord, SetFilter leaving one of 10 rows, then GoToRecord to the first and last of them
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
        Observer.Finish();
    end;

    [Test]
    procedure Log_TwentyFiveRows_SetFilterThenGoToRecord()
    // CLAIM: observe: on the list of the same kind that logs OnFindRecord, SetFilter leaving 25 of 30 rows, then GoToRecord to the first and last of them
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
        Observer.Finish();
    end;

    [Test]
    procedure Log_NoRow_SetFilter()
    // CLAIM: observe: on the list of the same kind that logs OnFindRecord, SetFilter leaving no row of 10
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
        Observer.Finish();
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
