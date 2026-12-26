// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-last-method
// Scope: in-scope (Cloud). TestPage.
// local object: the calls a list page makes for a TestPage step when the client holds the whole view, however it came to hold it
// Fixtures used: Probe Observer (codeunit 69160); table, log codeunit and list pages of the LAL after-last matrix file of this folder;
//   log codeunit 53670 of the LastOnLongListSteps* files; own pages 53689 and 53690
// Probe (al-runtime-rs issue 6924): cells picked from a table of 6636. A test name is page, rows, how the client got the rows, step.
//   Page: GC/G/C/NT = OnAfterGetRecord and OnAfterGetCurrRecord, only the first, only the second, neither; Fn/Pl = with or without a
//   function column; View, Edit (opened for editing) or Find (OnFindRecord and OnNextRecord).
//   How: Lst = after Last(), Open = right after the open, Nxt = after Next() up to the end, Gk = after GoToKey to the last row but one
//   (to the last row for LastEnd). Step: MissFf/Fn/Fp = a field search that finds nothing, LastEnd/Last2 = Last() on the last row,
//   LastR1 = Last() from row 1, Prev1 = Previous() on row 1, GkUp/GkDn = GoToKey from the middle row, GrM = GoToRecord to the middle row.
//   The observation is the step's answer, the current row (@) and the log of the calls of that step only, with the entry count in front.
// BC versions: 27, 28, 29

page 53689 "LAL CurrOnly Pl"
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

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec.Id));
    end;

    var
        Log: Codeunit "LAL Log";
}
page 53690 "LAL9 NoCurr Find Pl"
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

    var
        Log: Codeunit "LAL Log";
}

codeunit 53668 "LAL Held View GCPl_View"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LAL Log";
        Observer: Codeunit "Probe Observer";
        Shape: Codeunit "LAL Log Shape";

    [Test]
    procedure GCPl_View_1R_Open_LastR1()
    begin
        Run(1, '', 'Last', 'Last Yes @1 0:');
    end;

    [Test]
    procedure GCPl_View_1R_Gk_GkSame()
    begin
        Run(1, 'Gk:1', 'Gk:1', 'Gk:1 Yes @1 0:');
    end;

    [Test]
    procedure GCPl_View_1R_Open_MissFf()
    begin
        Run(1, '', 'Ff', 'Ff No @1 0:');
    end;

    [Test]
    procedure GCPl_View_1R_Open_MissFn()
    begin
        Run(1, '', 'Fn', 'Fn No @1 0:');
    end;

    [Test]
    procedure GCPl_View_1R_Open_MissFp()
    begin
        Run(1, '', 'Fp', 'Fp No @1 0:');
    end;

    [Test]
    procedure GCPl_View_3R_Open_MissFf()
    begin
        Run(3, '', 'Ff', 'Ff No @1 9:R2;R2;C2;R3;R3;C3;R1;R1;C1');
    end;

    [Test]
    procedure GCPl_View_3R_Lst_MissFf()
    begin
        Run(3, 'Last', 'Ff', 'Ff No @3 9:{R1;R1;C1}x3');
    end;

    [Test]
    procedure GCPl_View_30R_Nxt_MissFf()
    begin
        Run(30, 'ToEnd', 'Ff', 'Ff No @30 90:{R1;R1;C1}x30');
    end;

    [Test]
    procedure GCPl_View_19R_Gk_MissFn()
    begin
        Run(19, 'Gk:18', 'Fn', 'Fn No @18 6:R19;R19;C19;R18;R18;C18');
    end;

    [Test]
    procedure GCPl_View_3R_Nxt_MissFp()
    begin
        Run(3, 'ToEnd', 'Fp', 'Fp No @3 9:R2;R2;C2;R1;R1;C1;R3;R3;C3');
    end;

    [Test]
    procedure GCPl_View_3R_Gk_GrM()
    begin
        Run(3, 'Gk:2', 'Gr:2', 'Gr:2 Yes @2 6:R1;R1;C1;R2;R2;C2');
    end;

    [Test]
    procedure GCPl_View_3R_Open_GrM()
    begin
        Run(3, '', 'Gr:2', 'Gr:2 Yes @2 3:R2;R2;C2');
    end;

    [Test]
    procedure GCPl_View_3R_Gk_GkDn()
    begin
        Run(3, 'Gk:2,Gk:2', 'Gk:3', 'Gk:3 Yes @3 9:{R1;R1;C1}x3');
    end;

    [Test]
    procedure GCPl_View_21R_Open_LastR1()
    begin
        Run(21, '', 'Last', 'Last Yes @21 4:R20;R21;R21;C21');
    end;

    [Test]
    procedure GCPl_View_40R_Gk_Next()
    begin
        Run(40, 'Gk:39', 'Next', 'Next Yes @40 4:R40;R40;R40;C40');
    end;

    local procedure Run(Count: Integer; Pre: Text; Step: Text; Expected: Text)
    var
        Row: Record "LAL Row";
        P: TestPage "LAL Base Pl";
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

    local procedure Act(var P: TestPage "LAL Base Pl"; Op: Text): Text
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
                exit(Format(P.FindFirstField(P.Name, 'zzz')));
            'Fn':
                exit(Format(P.FindNextField(P.Name, 'zzz')));
            'Fp':
                exit(Format(P.FindPreviousField(P.Name, 'zzz')));
        end;
    end;
}

codeunit 53669 "LAL Held View GCFn_View"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LAL Log";
        Observer: Codeunit "Probe Observer";
        Shape: Codeunit "LAL Log Shape";

    [Test]
    procedure GCFn_View_3R_Lst_MissFf()
    begin
        Run(3, 'Last', 'Ff', 'Ff No @3 15:{R1;R1;F1;C1;F1}x3');
    end;

    [Test]
    procedure GCFn_View_3R_Open_GrM()
    begin
        Run(3, '', 'Gr:2', 'Gr:2 Yes @2 5:R2;R2;F2;C2;F2');
    end;

    local procedure Run(Count: Integer; Pre: Text; Step: Text; Expected: Text)
    var
        Row: Record "LAL Row";
        P: TestPage "LAL Base Fn";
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

    local procedure Act(var P: TestPage "LAL Base Fn"; Op: Text): Text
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
                exit(Format(P.FindFirstField(P.Name, 'zzz')));
            'Fn':
                exit(Format(P.FindNextField(P.Name, 'zzz')));
            'Fp':
                exit(Format(P.FindPreviousField(P.Name, 'zzz')));
        end;
    end;
}

codeunit 53671 "LAL Held View GPl_View"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LAL Log";
        Observer: Codeunit "Probe Observer";
        Shape: Codeunit "LAL Log Shape";

    [Test]
    procedure GPl_View_3R_Lst_MissFf()
    begin
        Run(3, 'Last', 'Ff', 'Ff No @3 0:');
    end;

    [Test]
    procedure GPl_View_20R_Open_LastR1()
    begin
        Run(20, '', 'Last', 'Last Yes @20 0:');
    end;

    local procedure Run(Count: Integer; Pre: Text; Step: Text; Expected: Text)
    var
        Row: Record "LAL Row";
        P: TestPage "LAL NoCurr Pl";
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

    local procedure Act(var P: TestPage "LAL NoCurr Pl"; Op: Text): Text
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
                exit(Format(P.FindFirstField(P.Name, 'zzz')));
            'Fn':
                exit(Format(P.FindNextField(P.Name, 'zzz')));
            'Fp':
                exit(Format(P.FindPreviousField(P.Name, 'zzz')));
        end;
    end;
}

codeunit 53672 "LAL Held View GFn_View"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LAL Log";
        Observer: Codeunit "Probe Observer";
        Shape: Codeunit "LAL Log Shape";

    [Test]
    procedure GFn_View_30R_Lst_MissFf()
    begin
        Run(30, 'Last', 'Ff', 'Ff No @30 0:');
    end;

    local procedure Run(Count: Integer; Pre: Text; Step: Text; Expected: Text)
    var
        Row: Record "LAL Row";
        P: TestPage "LAL NoCurr Fn";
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

    local procedure Act(var P: TestPage "LAL NoCurr Fn"; Op: Text): Text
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
                exit(Format(P.FindFirstField(P.Name, 'zzz')));
            'Fn':
                exit(Format(P.FindNextField(P.Name, 'zzz')));
            'Fp':
                exit(Format(P.FindPreviousField(P.Name, 'zzz')));
        end;
    end;
}

codeunit 53673 "LAL Held View NTFn_View"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LAL Log";
        Observer: Codeunit "Probe Observer";
        Shape: Codeunit "LAL Log Shape";

    [Test]
    procedure NTFn_View_41R_Lst_GrM()
    begin
        Run(41, 'Last', 'Gr:20', 'Gr:20 Yes @20 0:');
    end;

    local procedure Run(Count: Integer; Pre: Text; Step: Text; Expected: Text)
    var
        Row: Record "LAL Row";
        P: TestPage "LAL NoTrig Fn";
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

    local procedure Act(var P: TestPage "LAL NoTrig Fn"; Op: Text): Text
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
                exit(Format(P.FindFirstField(P.Name, 'zzz')));
            'Fn':
                exit(Format(P.FindNextField(P.Name, 'zzz')));
            'Fp':
                exit(Format(P.FindPreviousField(P.Name, 'zzz')));
        end;
    end;
}

codeunit 53674 "LAL Held View CPl_View"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LAL Log";
        Observer: Codeunit "Probe Observer";
        Shape: Codeunit "LAL Log Shape";

    [Test]
    procedure CPl_View_3R_Lst_MissFf()
    begin
        Run(3, 'Last', 'Ff', 'Ff No @3 3:{C1}x3');
    end;

    [Test]
    procedure CPl_View_3R_Open_MissFn()
    begin
        Run(3, '', 'Fn', 'Fn No @1 3:C2;C3;C1');
    end;

    local procedure Run(Count: Integer; Pre: Text; Step: Text; Expected: Text)
    var
        Row: Record "LAL Row";
        P: TestPage "LAL CurrOnly Pl";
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

    local procedure Act(var P: TestPage "LAL CurrOnly Pl"; Op: Text): Text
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
                exit(Format(P.FindFirstField(P.Name, 'zzz')));
            'Fn':
                exit(Format(P.FindNextField(P.Name, 'zzz')));
            'Fp':
                exit(Format(P.FindPreviousField(P.Name, 'zzz')));
        end;
    end;
}

codeunit 53675 "LAL Held View GCPl_Edit"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LAL Log";
        Observer: Codeunit "Probe Observer";
        Shape: Codeunit "LAL Log Shape";

    [Test]
    procedure GCPl_Edit_1R_Open_LastR1()
    begin
        Run(1, '', 'Last', 'Last Yes @1 4:C0;R1;R1;C1');
    end;

    [Test]
    procedure GCPl_Edit_1R_Gk_GkSame()
    begin
        Run(1, 'Gk:1', 'Gk:1', 'Gk:1 Yes @1 0:');
    end;

    [Test]
    procedure GCPl_Edit_1R_Open_MissFf()
    begin
        Run(1, '', 'Ff', 'Ff No @1 4:C0;R1;R1;C1');
    end;

    [Test]
    procedure GCPl_Edit_1R_Open_MissFn()
    begin
        Run(1, '', 'Fn', 'Fn No @1 4:C0;R1;R1;C1');
    end;

    [Test]
    procedure GCPl_Edit_1R_Open_MissFp()
    begin
        Run(1, '', 'Fp', 'Fp No @1 0:');
    end;

    [Test]
    procedure GCPl_Edit_20R_Open_LastR1()
    begin
        Run(20, '', 'Last', 'Last Yes @20 4:C0;R20;R20;C20');
    end;

    [Test]
    procedure GCPl_Edit_3R_Lst_Next()
    begin
        Run(3, 'Last', 'Next', 'Next Yes @0 1:C0');
    end;

    [Test]
    procedure GCPl_Edit_3R_Open_MissFn()
    begin
        Run(3, '', 'Fn', 'Fn No @1 10:R2;R2;C2;R3;R3;C3;C0;R1;R1;C1');
    end;

    [Test]
    procedure GCPl_Edit_3R_Gk_LastEnd()
    begin
        Run(3, 'Gk:3', 'Last', 'Last Yes @3 4:C0;R3;R3;C3');
    end;

    [Test]
    procedure GCPl_Edit_3R_Lst_Last2()
    begin
        Run(3, 'Last', 'Last', 'Last Yes @3 5:C0;C0;R3;R3;C3');
    end;

    local procedure Run(Count: Integer; Pre: Text; Step: Text; Expected: Text)
    var
        Row: Record "LAL Row";
        P: TestPage "LAL Edit Pl";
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

    local procedure Act(var P: TestPage "LAL Edit Pl"; Op: Text): Text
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
                exit(Format(P.FindFirstField(P.Name, 'zzz')));
            'Fn':
                exit(Format(P.FindNextField(P.Name, 'zzz')));
            'Fp':
                exit(Format(P.FindPreviousField(P.Name, 'zzz')));
        end;
    end;
}

codeunit 53676 "LAL Held View GCFn_Edit"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LAL Log";
        Observer: Codeunit "Probe Observer";
        Shape: Codeunit "LAL Log Shape";

    [Test]
    procedure GCFn_Edit_3R_Gk_LastEnd()
    begin
        Run(3, 'Gk:3', 'Last', 'Last Yes @3 8:F0;C0;F0;R3;R3;F3;C3;F3');
    end;

    [Test]
    procedure GCFn_Edit_3R_Nxt_LastEnd()
    begin
        Run(3, 'ToEnd', 'Last', 'Last Yes @3 11:F0;C0;F0;F0;C0;F0;R3;R3;F3;C3;F3');
    end;

    local procedure Run(Count: Integer; Pre: Text; Step: Text; Expected: Text)
    var
        Row: Record "LAL Row";
        P: TestPage "LAL Edit Fn";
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

    local procedure Act(var P: TestPage "LAL Edit Fn"; Op: Text): Text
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
                exit(Format(P.FindFirstField(P.Name, 'zzz')));
            'Fn':
                exit(Format(P.FindNextField(P.Name, 'zzz')));
            'Fp':
                exit(Format(P.FindPreviousField(P.Name, 'zzz')));
        end;
    end;
}

codeunit 53677 "LAL Held View GCPl_Find"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LAL Log";
        Observer: Codeunit "Probe Observer";
        Shape: Codeunit "LAL Log Shape";

    [Test]
    procedure GCPl_Find_1R_Open_LastR1()
    begin
        Run(1, '', 'Last', 'Last Yes @1 0:');
    end;

    [Test]
    procedure GCPl_Find_1R_Gk_GkSame()
    begin
        Run(1, 'Gk:1', 'Gk:1', 'Gk:1 Yes @1 0:');
    end;

    [Test]
    procedure GCPl_Find_1R_Open_MissFf()
    begin
        Run(1, '', 'Ff', 'Ff No @1 0:');
    end;

    [Test]
    procedure GCPl_Find_1R_Open_MissFn()
    begin
        Run(1, '', 'Fn', 'Fn No @1 0:');
    end;

    [Test]
    procedure GCPl_Find_1R_Open_MissFp()
    begin
        Run(1, '', 'Fp', 'Fp No @1 0:');
    end;

    [Test]
    procedure GCPl_Find_3R_Open_Prev1()
    begin
        Run(3, '', 'Prev', 'Prev No @1 0:');
    end;

    [Test]
    procedure GCPl_Find_3R_Lst_MissFf()
    begin
        Run(3, 'Last', 'Ff', 'Ff No @3 12:{R1;F(=)=Yes;R1;C1}x3');
    end;

    [Test]
    procedure GCPl_Find_20R_Gk_Next()
    begin
        Run(20, 'Gk:19', 'Next', 'Next Yes @20 6:R20;N(1)=0;R20;F(=)=Yes;R20;C20');
    end;

    local procedure Run(Count: Integer; Pre: Text; Step: Text; Expected: Text)
    var
        Row: Record "LAL Row";
        P: TestPage "LAL Find Pl";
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

    local procedure Act(var P: TestPage "LAL Find Pl"; Op: Text): Text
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
                exit(Format(P.FindFirstField(P.Name, 'zzz')));
            'Fn':
                exit(Format(P.FindNextField(P.Name, 'zzz')));
            'Fp':
                exit(Format(P.FindPreviousField(P.Name, 'zzz')));
        end;
    end;
}

codeunit 53678 "LAL Held View GPl_Find"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LAL Log";
        Observer: Codeunit "Probe Observer";
        Shape: Codeunit "LAL Log Shape";

    [Test]
    procedure GPl_Find_40R_Lst_Prev1()
    begin
        Run(40, 'Last,First', 'Prev', 'Prev No @1 0:');
    end;

    local procedure Run(Count: Integer; Pre: Text; Step: Text; Expected: Text)
    var
        Row: Record "LAL Row";
        P: TestPage "LAL9 NoCurr Find Pl";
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

    local procedure Act(var P: TestPage "LAL9 NoCurr Find Pl"; Op: Text): Text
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
                exit(Format(P.FindFirstField(P.Name, 'zzz')));
            'Fn':
                exit(Format(P.FindNextField(P.Name, 'zzz')));
            'Fp':
                exit(Format(P.FindPreviousField(P.Name, 'zzz')));
        end;
    end;
}

codeunit 53679 "LAL Held View GCFn_Find"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LAL Log";
        Observer: Codeunit "Probe Observer";
        Shape: Codeunit "LAL Log Shape";

    [Test]
    procedure GCFn_Find_3R_Lst_GkUp()
    begin
        Run(3, 'Last,Gk:2', 'Gk:1', 'Gk:1 Yes @1 6:R1;F(=)=Yes;R1;F1;C1;F1');
    end;

    local procedure Run(Count: Integer; Pre: Text; Step: Text; Expected: Text)
    var
        Row: Record "LAL Row";
        P: TestPage "LAL Find Fn";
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

    local procedure Act(var P: TestPage "LAL Find Fn"; Op: Text): Text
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
                exit(Format(P.FindFirstField(P.Name, 'zzz')));
            'Fn':
                exit(Format(P.FindNextField(P.Name, 'zzz')));
            'Fp':
                exit(Format(P.FindPreviousField(P.Name, 'zzz')));
        end;
    end;
}
