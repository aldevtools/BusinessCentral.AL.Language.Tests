// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-findfirstfield-method
// Scope: in-scope (Cloud). TestPage.
// local object: the calls a list page makes for a field search that finds a row, or searches for a blank value, when the client holds the whole view
// Fixtures used: Probe Observer (codeunit 69160); table, log codeunit and log shape codeunit of the LAL after-last matrix files of this folder; own pages
// Probe (al-runtime-rs issue 6924): cells picked from two tables. A test name is page, column, rows, how the client got the rows, step.
//   Page: GC = OnAfterGetRecord and OnAfterGetCurrRecord; Pl/Fn/Va = plain, function or variable column; View, Edit (opened for editing)
//   or Find (OnFindRecord and OnNextRecord). Column: N = field, K = function, W = page variable.
//   How: Lst = after Last(), St = right after the open, Bl = on the blank line, Two = two steps. Step: Ff/Fn/Fp = FindFirstField,
//   FindNextField, FindPreviousField; R1/Cur/Bef/M = the searched row; BlankValue = the search value is ''.
//   LX<step>_Last = Last() after that step.
//   The observation is the step's answer, the current row (@) and the log of the calls of that step only, with the entry count in front.
// BC versions: 27, 28, 29

page 53800 "LAL Held Search GCPl View"
{
    PageType = List;
    SourceTable = "LAL Row";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LAL Log";
}

codeunit 53801 "LAL Held Search GCPl View N Hit"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LAL Log";
        Observer: Codeunit "Probe Observer";
        Shape: Codeunit "LAL Log Shape";

    [Test]
    procedure GCPl_View_N3R_Lst_FfR1()
    begin
        Run(3, 'Last', 'Ff:1', 'Ff:1 Yes @1 3:R1;R1;C1');
    end;

    [Test]
    procedure GCPl_View_N3R_Lst_FfCur()
    begin
        Run(3, 'Last', 'Ff:3', 'Ff:3 Yes @3 9:{R1;R1;C1}x3');
    end;

    [Test]
    procedure GCPl_View_N3R_Lst_FnCur()
    begin
        Run(3, 'Last', 'Fn:3', 'Fn:3 No @3 0:');
    end;

    [Test]
    procedure GCPl_View_N3R_Lst_FpBef()
    begin
        Run(3, 'Last', 'Fp:2', 'Fp:2 Yes @2 3:R2;R2;C2');
    end;

    [Test]
    procedure GCPl_View_N3R_Two_FfFnFn()
    begin
        Run(3, 'Ff:1,Fn:2', 'Fn:3', 'Fn:3 Yes @3 3:R3;R3;C3');
    end;

    [Test]
    procedure GCPl_View_N3R_Two_HitPrev()
    begin
        Run(3, 'Ff:3', 'Prev', 'Prev Yes @2 3:R2;R2;C2');
    end;

    [Test]
    procedure GCPl_View_N20R_Lst_FnCur()
    begin
        Run(20, 'Last', 'Fn:20', 'Fn:20 No @20 0:');
    end;

    local procedure Run(Count: Integer; Pre: Text; Step: Text; Expected: Text)
    var
        Row: Record "LAL Row";
        P: TestPage "LAL Held Search GCPl View";
        Op: Text;
        Cell: Text;
        i: Integer;
    begin
        Observer.Discard();
        Row.DeleteAll();
        for i := 1 to Count do begin
            Row.Init();
            Row.Id := i;
            Row.Name := 'N' + Format(i);
            Row.Insert();
        end;
        Log.Take();
        P.OpenView();
        if Pre <> '' then
            foreach Op in Pre.Split(',') do
                Act(P, Op);
        Log.Take();
        Cell := Step + ' ' + Act(P, Step);
        Cell += ' @' + P.Id.Value() + ' ' + Shape.Shrink(Log.Take());
        Observer.Observe('cell', Cell);
        P.Close();
        Observer.Expect('cell', Expected);
        Observer.Verify();
    end;

    local procedure Act(var P: TestPage "LAL Held Search GCPl View"; Op: Text): Text
    var
        Row: Record "LAL Row";
        Parts: List of [Text];
        Target: Integer;
        Moves: Integer;
    begin
        Parts := Op.Split(':');
        if Parts.Count() > 1 then
            Evaluate(Target, Parts.Get(2));
        case Parts.Get(1) of
            'Last':
                exit(Format(P.Last()));
            'First':
                exit(Format(P.First()));
            'Prev':
                exit(Format(P.Previous()));
            'Next':
                exit(Format(P.Next()));
            'ToEnd':
                begin
                    while P.Next() and (Moves < 100) do
                        Moves += 1;
                    exit(Format(Moves));
                end;
            'Gk':
                exit(Format(P.GoToKey(Target)));
            'Gr':
                begin
                    Row.Get(Target);
                    exit(Format(P.GoToRecord(Row)));
                end;
            'Ff':
                exit(Format(P.FindFirstField(P.Name, 'N' + Format(Target))));
            'Fn':
                exit(Format(P.FindNextField(P.Name, 'N' + Format(Target))));
            'Fp':
                exit(Format(P.FindPreviousField(P.Name, 'N' + Format(Target))));
        end;
    end;
}

page 53802 "LAL Held Search GCFn View"
{
    PageType = List;
    SourceTable = "LAL Row";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(CalcCol; Calc()) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    local procedure Calc(): Text
    begin
        Log.Add('F' + Format(Rec.Id));
        exit('v' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LAL Log";
}

codeunit 53803 "LAL Held Search GCFn View K Hit"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LAL Log";
        Observer: Codeunit "Probe Observer";
        Shape: Codeunit "LAL Log Shape";

    [Test]
    procedure GCFn_View_K3R_Lst_FfCur()
    begin
        Run(3, 'Last', 'Ff:3', 'Ff:3 Yes @3 15:{R1;R1;F1;C1;F1}x3');
    end;

    [Test]
    procedure GCFn_View_K3R_Lst_FnCur()
    begin
        Run(3, 'Last', 'Fn:3', 'Fn:3 No @3 0:');
    end;

    local procedure Run(Count: Integer; Pre: Text; Step: Text; Expected: Text)
    var
        Row: Record "LAL Row";
        P: TestPage "LAL Held Search GCFn View";
        Op: Text;
        Cell: Text;
        i: Integer;
    begin
        Observer.Discard();
        Row.DeleteAll();
        for i := 1 to Count do begin
            Row.Init();
            Row.Id := i;
            Row.Name := 'N' + Format(i);
            Row.Insert();
        end;
        Log.Take();
        P.OpenView();
        if Pre <> '' then
            foreach Op in Pre.Split(',') do
                Act(P, Op);
        Log.Take();
        Cell := Step + ' ' + Act(P, Step);
        Cell += ' @' + P.Id.Value() + ' ' + Shape.Shrink(Log.Take());
        Observer.Observe('cell', Cell);
        P.Close();
        Observer.Expect('cell', Expected);
        Observer.Verify();
    end;

    local procedure Act(var P: TestPage "LAL Held Search GCFn View"; Op: Text): Text
    var
        Row: Record "LAL Row";
        Parts: List of [Text];
        Target: Integer;
        Moves: Integer;
    begin
        Parts := Op.Split(':');
        if Parts.Count() > 1 then
            Evaluate(Target, Parts.Get(2));
        case Parts.Get(1) of
            'Last':
                exit(Format(P.Last()));
            'First':
                exit(Format(P.First()));
            'Prev':
                exit(Format(P.Previous()));
            'Next':
                exit(Format(P.Next()));
            'ToEnd':
                begin
                    while P.Next() and (Moves < 100) do
                        Moves += 1;
                    exit(Format(Moves));
                end;
            'Gk':
                exit(Format(P.GoToKey(Target)));
            'Gr':
                begin
                    Row.Get(Target);
                    exit(Format(P.GoToRecord(Row)));
                end;
            'Ff':
                exit(Format(P.FindFirstField(P.CalcCol, 'v' + Format(Target))));
            'Fn':
                exit(Format(P.FindNextField(P.CalcCol, 'v' + Format(Target))));
            'Fp':
                exit(Format(P.FindPreviousField(P.CalcCol, 'v' + Format(Target))));
        end;
    end;
}

page 53804 "LAL Held Search GCFn Edit"
{
    PageType = List;
    SourceTable = "LAL Row";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(CalcCol; Calc()) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    local procedure Calc(): Text
    begin
        Log.Add('F' + Format(Rec.Id));
        exit('v' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LAL Log";
}

codeunit 53805 "LAL Held Search GCFn Edit K Hit"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LAL Log";
        Observer: Codeunit "Probe Observer";
        Shape: Codeunit "LAL Log Shape";

    [Test]
    procedure GCFn_Edit_K3R_Lst_FpCur()
    begin
        Run(3, 'Last', 'Fp:3', 'Fp:3 No @3 15:R2;R2;F2;C2;F2;R1;R1;F1;C1;F1;R3;R3;F3;C3;F3');
    end;

    local procedure Run(Count: Integer; Pre: Text; Step: Text; Expected: Text)
    var
        Row: Record "LAL Row";
        P: TestPage "LAL Held Search GCFn Edit";
        Op: Text;
        Cell: Text;
        i: Integer;
    begin
        Observer.Discard();
        Row.DeleteAll();
        for i := 1 to Count do begin
            Row.Init();
            Row.Id := i;
            Row.Name := 'N' + Format(i);
            Row.Insert();
        end;
        Log.Take();
        P.OpenEdit();
        if Pre <> '' then
            foreach Op in Pre.Split(',') do
                Act(P, Op);
        Log.Take();
        Cell := Step + ' ' + Act(P, Step);
        Cell += ' @' + P.Id.Value() + ' ' + Shape.Shrink(Log.Take());
        Observer.Observe('cell', Cell);
        P.Close();
        Observer.Expect('cell', Expected);
        Observer.Verify();
    end;

    local procedure Act(var P: TestPage "LAL Held Search GCFn Edit"; Op: Text): Text
    var
        Row: Record "LAL Row";
        Parts: List of [Text];
        Target: Integer;
        Moves: Integer;
    begin
        Parts := Op.Split(':');
        if Parts.Count() > 1 then
            Evaluate(Target, Parts.Get(2));
        case Parts.Get(1) of
            'Last':
                exit(Format(P.Last()));
            'First':
                exit(Format(P.First()));
            'Prev':
                exit(Format(P.Previous()));
            'Next':
                exit(Format(P.Next()));
            'ToEnd':
                begin
                    while P.Next() and (Moves < 100) do
                        Moves += 1;
                    exit(Format(Moves));
                end;
            'Gk':
                exit(Format(P.GoToKey(Target)));
            'Gr':
                begin
                    Row.Get(Target);
                    exit(Format(P.GoToRecord(Row)));
                end;
            'Ff':
                exit(Format(P.FindFirstField(P.CalcCol, 'v' + Format(Target))));
            'Fn':
                exit(Format(P.FindNextField(P.CalcCol, 'v' + Format(Target))));
            'Fp':
                exit(Format(P.FindPreviousField(P.CalcCol, 'v' + Format(Target))));
        end;
    end;
}

page 53806 "LAL Held Search GCVa Edit"
{
    PageType = List;
    SourceTable = "LAL Row";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(VarCol; Shown) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
        Shown := 'w' + Format(Rec.Id);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
        Shown := 'w' + Format(Rec.Id);
    end;

    var
        Log: Codeunit "LAL Log";
        Shown: Text;
}

codeunit 53807 "LAL Held Search GCVa Edit W Hit"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LAL Log";
        Observer: Codeunit "Probe Observer";
        Shape: Codeunit "LAL Log Shape";

    [Test]
    procedure GCVa_Edit_W3R_Lst_FnCur()
    begin
        Run(3, 'Last', 'Fn:3', 'Fn:3 No @3 4:C0;R3;R3;C3');
    end;

    [Test]
    procedure GCVa_Edit_W3R_Lst_FpR1()
    begin
        Run(3, 'Last', 'Fp:1', 'Fp:1 Yes @1 6:R2;R2;C2;R1;R1;C1');
    end;

    local procedure Run(Count: Integer; Pre: Text; Step: Text; Expected: Text)
    var
        Row: Record "LAL Row";
        P: TestPage "LAL Held Search GCVa Edit";
        Op: Text;
        Cell: Text;
        i: Integer;
    begin
        Observer.Discard();
        Row.DeleteAll();
        for i := 1 to Count do begin
            Row.Init();
            Row.Id := i;
            Row.Name := 'N' + Format(i);
            Row.Insert();
        end;
        Log.Take();
        P.OpenEdit();
        if Pre <> '' then
            foreach Op in Pre.Split(',') do
                Act(P, Op);
        Log.Take();
        Cell := Step + ' ' + Act(P, Step);
        Cell += ' @' + P.Id.Value() + ' ' + Shape.Shrink(Log.Take());
        Observer.Observe('cell', Cell);
        P.Close();
        Observer.Expect('cell', Expected);
        Observer.Verify();
    end;

    local procedure Act(var P: TestPage "LAL Held Search GCVa Edit"; Op: Text): Text
    var
        Row: Record "LAL Row";
        Parts: List of [Text];
        Target: Integer;
        Moves: Integer;
    begin
        Parts := Op.Split(':');
        if Parts.Count() > 1 then
            Evaluate(Target, Parts.Get(2));
        case Parts.Get(1) of
            'Last':
                exit(Format(P.Last()));
            'First':
                exit(Format(P.First()));
            'Prev':
                exit(Format(P.Previous()));
            'Next':
                exit(Format(P.Next()));
            'ToEnd':
                begin
                    while P.Next() and (Moves < 100) do
                        Moves += 1;
                    exit(Format(Moves));
                end;
            'Gk':
                exit(Format(P.GoToKey(Target)));
            'Gr':
                begin
                    Row.Get(Target);
                    exit(Format(P.GoToRecord(Row)));
                end;
            'Ff':
                exit(Format(P.FindFirstField(P.VarCol, 'w' + Format(Target))));
            'Fn':
                exit(Format(P.FindNextField(P.VarCol, 'w' + Format(Target))));
            'Fp':
                exit(Format(P.FindPreviousField(P.VarCol, 'w' + Format(Target))));
        end;
    end;
}

page 53808 "LAL Held Search GCPl Find"
{
    PageType = List;
    SourceTable = "LAL Row";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('F(' + Which + ')=' + Format(Found));
        exit(Found);
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    var
        Moved: Integer;
    begin
        Moved := Rec.Next(Steps);
        Log.Add('N(' + Format(Steps) + ')=' + Format(Moved));
        exit(Moved);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LAL Log";
}

codeunit 53809 "LAL Held Search GCPl Find N Hit"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LAL Log";
        Observer: Codeunit "Probe Observer";
        Shape: Codeunit "LAL Log Shape";

    [Test]
    procedure GCPl_Find_N3R_Lst_FfR1()
    begin
        Run(3, 'Last', 'Ff:1', 'Ff:1 Yes @1 4:R1;F(=)=Yes;R1;C1');
    end;

    local procedure Run(Count: Integer; Pre: Text; Step: Text; Expected: Text)
    var
        Row: Record "LAL Row";
        P: TestPage "LAL Held Search GCPl Find";
        Op: Text;
        Cell: Text;
        i: Integer;
    begin
        Observer.Discard();
        Row.DeleteAll();
        for i := 1 to Count do begin
            Row.Init();
            Row.Id := i;
            Row.Name := 'N' + Format(i);
            Row.Insert();
        end;
        Log.Take();
        P.OpenView();
        if Pre <> '' then
            foreach Op in Pre.Split(',') do
                Act(P, Op);
        Log.Take();
        Cell := Step + ' ' + Act(P, Step);
        Cell += ' @' + P.Id.Value() + ' ' + Shape.Shrink(Log.Take());
        Observer.Observe('cell', Cell);
        P.Close();
        Observer.Expect('cell', Expected);
        Observer.Verify();
    end;

    local procedure Act(var P: TestPage "LAL Held Search GCPl Find"; Op: Text): Text
    var
        Row: Record "LAL Row";
        Parts: List of [Text];
        Target: Integer;
        Moves: Integer;
    begin
        Parts := Op.Split(':');
        if Parts.Count() > 1 then
            Evaluate(Target, Parts.Get(2));
        case Parts.Get(1) of
            'Last':
                exit(Format(P.Last()));
            'First':
                exit(Format(P.First()));
            'Prev':
                exit(Format(P.Previous()));
            'Next':
                exit(Format(P.Next()));
            'ToEnd':
                begin
                    while P.Next() and (Moves < 100) do
                        Moves += 1;
                    exit(Format(Moves));
                end;
            'Gk':
                exit(Format(P.GoToKey(Target)));
            'Gr':
                begin
                    Row.Get(Target);
                    exit(Format(P.GoToRecord(Row)));
                end;
            'Ff':
                exit(Format(P.FindFirstField(P.Name, 'N' + Format(Target))));
            'Fn':
                exit(Format(P.FindNextField(P.Name, 'N' + Format(Target))));
            'Fp':
                exit(Format(P.FindPreviousField(P.Name, 'N' + Format(Target))));
        end;
    end;
}

page 53810 "LAL Held Search GCPl Edit"
{
    PageType = List;
    SourceTable = "LAL Row";
    ApplicationArea = All;
    UsageCategory = None;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec.Id));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LAL Log";
}

codeunit 53811 "LAL Held Search GCPl Edit N Blank"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LAL Log";
        Observer: Codeunit "Probe Observer";
        Shape: Codeunit "LAL Log Shape";

    [Test]
    procedure GCPl_Edit_N3R_Bl_FfBlankValue()
    begin
        Run(3, 'Last,Next', 'FfB', 'FfB Yes @0 10:{R1;R1;C1}x3;C0');
    end;

    [Test]
    procedure GCPl_Edit_N3R_Bl_FnBlankValue()
    begin
        Run(3, 'Last,Next', 'FnB', 'FnB No @0 0:');
    end;

    [Test]
    procedure GCPl_Edit_N3R_Bl_FpBlankValue()
    begin
        Run(3, 'Last,Next', 'FpB', 'FpB No @0 10:R3;R3;C3;R2;R2;C2;R1;R1;C1;C0');
    end;

    [Test]
    procedure GCPl_Edit_N3R_Lst_FpBlankValue()
    begin
        Run(3, 'Last', 'FpB', 'FpB No @3 9:R2;R2;C2;R1;R1;C1;R3;R3;C3');
    end;

    [Test]
    procedure GCPl_Edit_N3R_St_FfBlankValue()
    begin
        Run(3, '', 'FfB', 'FfB Yes @0 7:R2;R2;C2;R3;R3;C3;C0');
    end;

    [Test]
    procedure GCPl_Edit_N3R_Bl_FnM()
    begin
        Run(3, 'Last,Next', 'Fn:2', 'Fn:2 No @0 0:');
    end;

    [Test]
    procedure GCPl_Edit_N3R_LXPrev_Last()
    begin
        Run(3, 'Last,Prev', 'Last', 'Last Yes @3 5:C0;C0;R3;R3;C3');
    end;

    [Test]
    procedure GCPl_Edit_N3R_LXGkM_Last()
    begin
        Run(3, 'Last,Gk:2', 'Last', 'Last Yes @3 5:C0;C0;R3;R3;C3');
    end;

    [Test]
    procedure GCPl_Edit_N3R_LXFnMiss_Last()
    begin
        Run(3, 'Last,Fn:0', 'Last', 'Last Yes @3 5:C0;C0;R3;R3;C3');
    end;

    local procedure Run(Count: Integer; Pre: Text; Step: Text; Expected: Text)
    var
        Row: Record "LAL Row";
        P: TestPage "LAL Held Search GCPl Edit";
        Op: Text;
        Cell: Text;
        i: Integer;
    begin
        Observer.Discard();
        Row.DeleteAll();
        for i := 1 to Count do begin
            Row.Init();
            Row.Id := i;
            Row.Name := 'N' + Format(i);
            Row.Insert();
        end;
        Log.Take();
        P.OpenEdit();
        if Pre <> '' then
            foreach Op in Pre.Split(',') do
                Act(P, Op);
        Log.Take();
        Cell := Step + ' ' + Act(P, Step);
        Cell += ' @' + P.Id.Value() + ' ' + Shape.Shrink(Log.Take());
        Observer.Observe('cell', Cell);
        P.Close();
        Observer.Expect('cell', Expected);
        Observer.Verify();
    end;

    local procedure Act(var P: TestPage "LAL Held Search GCPl Edit"; Op: Text): Text
    var
        Row: Record "LAL Row";
        Parts: List of [Text];
        Target: Integer;
        Moves: Integer;
    begin
        Parts := Op.Split(':');
        if Parts.Count() > 1 then
            Evaluate(Target, Parts.Get(2));
        case Parts.Get(1) of
            'Last':
                exit(Format(P.Last()));
            'First':
                exit(Format(P.First()));
            'Prev':
                exit(Format(P.Previous()));
            'Next':
                exit(Format(P.Next()));
            'ToEnd':
                begin
                    while P.Next() and (Moves < 100) do
                        Moves += 1;
                    exit(Format(Moves));
                end;
            'Gk':
                exit(Format(P.GoToKey(Target)));
            'Gr':
                begin
                    Row.Get(Target);
                    exit(Format(P.GoToRecord(Row)));
                end;
            'FfB':
                exit(Format(P.FindFirstField(P.Name, '')));
            'Ff':
                exit(Format(P.FindFirstField(P.Name, 'N' + Format(Target))));
            'FnB':
                exit(Format(P.FindNextField(P.Name, '')));
            'Fn':
                exit(Format(P.FindNextField(P.Name, 'N' + Format(Target))));
            'FpB':
                exit(Format(P.FindPreviousField(P.Name, '')));
            'Fp':
                exit(Format(P.FindPreviousField(P.Name, 'N' + Format(Target))));
        end;
    end;
}

codeunit 53812 "LAL Held Search GCFn Edit K Blank"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LAL Log";
        Observer: Codeunit "Probe Observer";
        Shape: Codeunit "LAL Log Shape";

    [Test]
    procedure GCFn_Edit_K3R_Bl_FnM()
    begin
        Run(3, 'Last,Next', 'Fn:2', 'Fn:2 No @0 0:');
    end;

    [Test]
    procedure GCFn_Edit_K3R_Bl_FnBlankValue()
    begin
        Run(3, 'Last,Next', 'FnB', 'FnB No @0 0:');
    end;

    local procedure Run(Count: Integer; Pre: Text; Step: Text; Expected: Text)
    var
        Row: Record "LAL Row";
        P: TestPage "LAL Held Search GCFn Edit";
        Op: Text;
        Cell: Text;
        i: Integer;
    begin
        Observer.Discard();
        Row.DeleteAll();
        for i := 1 to Count do begin
            Row.Init();
            Row.Id := i;
            Row.Name := 'N' + Format(i);
            Row.Insert();
        end;
        Log.Take();
        P.OpenEdit();
        if Pre <> '' then
            foreach Op in Pre.Split(',') do
                Act(P, Op);
        Log.Take();
        Cell := Step + ' ' + Act(P, Step);
        Cell += ' @' + P.Id.Value() + ' ' + Shape.Shrink(Log.Take());
        Observer.Observe('cell', Cell);
        P.Close();
        Observer.Expect('cell', Expected);
        Observer.Verify();
    end;

    local procedure Act(var P: TestPage "LAL Held Search GCFn Edit"; Op: Text): Text
    var
        Row: Record "LAL Row";
        Parts: List of [Text];
        Target: Integer;
        Moves: Integer;
    begin
        Parts := Op.Split(':');
        if Parts.Count() > 1 then
            Evaluate(Target, Parts.Get(2));
        case Parts.Get(1) of
            'Last':
                exit(Format(P.Last()));
            'First':
                exit(Format(P.First()));
            'Prev':
                exit(Format(P.Previous()));
            'Next':
                exit(Format(P.Next()));
            'ToEnd':
                begin
                    while P.Next() and (Moves < 100) do
                        Moves += 1;
                    exit(Format(Moves));
                end;
            'Gk':
                exit(Format(P.GoToKey(Target)));
            'Gr':
                begin
                    Row.Get(Target);
                    exit(Format(P.GoToRecord(Row)));
                end;
            'FfB':
                exit(Format(P.FindFirstField(P.CalcCol, 'v0')));
            'Ff':
                exit(Format(P.FindFirstField(P.CalcCol, 'v' + Format(Target))));
            'FnB':
                exit(Format(P.FindNextField(P.CalcCol, 'v0')));
            'Fn':
                exit(Format(P.FindNextField(P.CalcCol, 'v' + Format(Target))));
            'FpB':
                exit(Format(P.FindPreviousField(P.CalcCol, 'v0')));
            'Fp':
                exit(Format(P.FindPreviousField(P.CalcCol, 'v' + Format(Target))));
        end;
    end;
}
