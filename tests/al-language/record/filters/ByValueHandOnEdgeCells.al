// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-passing-parameters
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 89854..89868 (BVH Edge Row, BVH Edge Log, BVH Edge Reader, BVH Edge Helper,
//   BVH Edge Runner, BVH Edge Report, BVH Edge Card, BVH Edge List, BVH Edge Worksheet, BVH Edge Trigger List, BVH Edge New Card,
//   BVH Edge Delayed Card, BVH Edge NoInsert Card, BVH Edge NewRec Card, BVH Edge Tests)
// local object: edge cells of the by-value hand-on of a Record parameter in the OnValidate of a field, after the cells of
//   ByValueHandOnView.al and ByValueHandOnTableProcedure.al (al-runner issue 10500).
// Probe (al-runner issue 10500, runner pull request 10505): the OnValidate of the field Code of BVH Edge Row hands Rec on by value to a procedure of
//   its own table (Take), as in ByValueHandOnTableProcedure.al. Slots: 'page rec' is the page's Rec when its action starts, 'copy' the copy in Take,
//   'trigger rec' Rec in the trigger, 'caller after' the record that validated, afterwards.
//   - A_Validate_EdgeOneArg_* and *_EdgeTwoArgs_*: R.Code := 'X'; R.Validate(Code) and R.Validate(Code, 'X') after SetRange + FindFirst, Get and
//     FindLast; A_Validate_EdgeOneArgHelper_*: the one-argument Validate in a codeunit procedure.
//   - A_Validate_EdgeByValuePage_*: a page action calls Helper.Pass(Rec), a by-value parameter that validates (the reserved word Do cannot be a
//     procedure name): card OpenEdit, list after First(), worksheet page.
//   - A_Validate_EdgeListMove_*: a list from a trapped Page.Run (filtered, unfiltered) after GoToKey to a missing key and to a key outside the
//     filter; a list opened by OpenEdit after GoToKey to a missing key; OpenEdit lists with 0, 1, 2 and 3 rows after Next() and after Last();
//     the result of each move is recorded ('gotokey', 'next', 'last') and the page's action validates the row the page holds.
//   - A_Validate_EdgeTrigger_*: Rec.Validate(Code, 'X') directly in a trigger and through one codeunit helper procedure (BVH Edge Helper.ValidateIt)
//     called from that trigger: OnRun of a codeunit with TableNo (the caller filtered Status Open, FindLast), OnDelete (Delete(true)), OnRename
//     (Rename(10)), OnAfterGetRecord of a report data item (DataItemTableView sorting(Name) where(Status = const(Open))) and of a list page opened by
//     OpenView (the Validate runs for the first row only).
//   - A_Validate_EdgeOpenNewKeyTyped_*: a card without a SourceTableView, OpenNew, the key 7 typed, then the action: plain, DelayedInsert = true,
//     OnInsertRecord returning false, OnNewRecord assigning Name.
// Facts (observed on BC 29, two identical runs; see the Expect lines):
//   - In every cell the copy has no filter in any group, key Id ascending, group 0, the Count of the stored table, and the row of the record that
//     validated. Validate(Code) and Validate(Code, 'X') give the same copy and the same caller view. The copy and the helper see the current row only.
//   - A page's Rec passed by value: the parameter has the page's row, no filter, key Id; the page's Rec keeps its own Code (empty) afterwards.
//   - GoToKey to a missing key, and to a key outside the filter of a trapped Page.Run list, returns false and the page stays on its first row.
//     Next() on a list of 0 rows returns false and the page holds the empty row; with 1 row it returns true and the page holds the empty row
//     (Id 0); with 2 and 3 rows it lands on row 2. Last() on 0 rows returns false (empty row), on 1, 2 and 3 rows it lands on the last row.
//     The action runs in every one of these cells.
//   - A trigger that validates directly and through the helper gives the same slots. In OnRun, OnDelete and OnRename the record keeps the
//     caller's group-0 filter; after Delete(true) its Count under the filter is 1 and after Rename(10) the key is 10. The data item of the report
//     has the filter of its DataItemTableView in group 2 and key Name; the list page row has no filter.
//   - OpenNew with the key typed: plain, DelayedInsert and OnNewRecord store the row (stored Count 5, page Rec and copy Count 5; OnNewRecord's Name
//     NEWREC is in the copy). With OnInsertRecord returning false the row is not stored (Count 4 in the page Rec, the copy and the table) and the
//     page closes itself: Close() raises 'The TestPage is not open', so the test does not call it. Claim: the name of each test and its Observer.Expect lines are its claim; the tests carry no separate CLAIM line.
// BC versions: 27.5, 28.5, 29.0
table 89854 "BVH Edge Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[20]) { }
        field(3; Status; Option) { OptionMembers = Open,Posted; }
        field(4; Code; Code[10])
        {
            trigger OnValidate()
            var
                Reader: Codeunit "BVH Edge Reader";
            begin
                Take(Rec, 'copy');
                Reader.Record('trigger rec', Rec);
            end;
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByName; Name) { }
    }

    trigger OnDelete()
    var
        Log: Codeunit "BVH Edge Log";
        Helper: Codeunit "BVH Edge Helper";
        Reader: Codeunit "BVH Edge Reader";
    begin
        if Log.GetMode() = 0 then
            exit;
        if Log.GetMode() = 1 then
            Validate(Code, 'X')
        else
            Helper.ValidateIt(Rec);
        Reader.Record('caller after', Rec);
    end;

    trigger OnRename()
    var
        Log: Codeunit "BVH Edge Log";
        Helper: Codeunit "BVH Edge Helper";
        Reader: Codeunit "BVH Edge Reader";
    begin
        if Log.GetMode() = 0 then
            exit;
        if Log.GetMode() = 1 then
            Validate(Code, 'X')
        else
            Helper.ValidateIt(Rec);
        Reader.Record('caller after', Rec);
    end;

    procedure Take(R: Record "BVH Edge Row"; Tag: Text)
    var
        Reader: Codeunit "BVH Edge Reader";
    begin
        Reader.Record(Tag, R);
    end;
}

// What the cells record (slots) and the mode (0: the triggers do nothing, 1: the statement is in the trigger, 2: in BVH Edge Helper.ValidateIt).
codeunit 89855 "BVH Edge Log"
{
    SingleInstance = true;

    var
        Entries: Dictionary of [Text, Text];
        Mode: Integer;

    procedure Put(Slot: Text; Value: Text)
    var
        Old: Text;
    begin
        if Entries.Get(Slot, Old) then
            Entries.Set(Slot, Old + ' | ' + Value)
        else
            Entries.Add(Slot, Value);
    end;

    procedure Take(Slot: Text): Text
    var
        Value: Text;
    begin
        if not Entries.Get(Slot, Value) then
            exit('(not raised)');
        Entries.Remove(Slot);
        exit(Value);
    end;

    procedure SetMode(NewMode: Integer)
    begin
        Mode := NewMode;
    end;

    procedure GetMode(): Integer
    begin
        exit(Mode);
    end;

    procedure Reset()
    begin
        Clear(Entries);
        Mode := 0;
    end;
}

codeunit 89856 "BVH Edge Reader"
{
    procedure Describe(var R: Record "BVH Edge Row"): Text
    var
        Result: Text;
        Group: Integer;
        WasMarkedOnly: Boolean;
    begin
        Result := 'ld=' + Format(R.AreFieldsLoaded(Name), 0, 9);
        Group := R.FilterGroup();
        WasMarkedOnly := R.MarkedOnly();
        Result += ' temp=' + Format(R.IsTemporary(), 0, 9);
        Result += ' gs={' + Groups(R) + '}';
        R.FilterGroup(Group);
        Result += ' grp=' + Format(Group) + ' n=' + Format(R.Count()) + ' key=' + R.CurrentKey() + ' asc=' + Format(R.Ascending(), 0, 9);
        Result += ' mo=' + Format(WasMarkedOnly, 0, 9);
        Result += ' id=' + Format(R.Id) + ' name=' + R.Name + ' status=' + Format(R.Status, 0, 9) + ' code=' + R.Code + ' pos=' + R.GetPosition();
        exit(Result);
    end;

    local procedure Groups(var R: Record "BVH Edge Row"): Text
    var
        G: Integer;
        Result: Text;
    begin
        for G := -1 to 7 do begin
            R.FilterGroup(G);
            if R.GetFilters() <> '' then
                Result += Format(G) + ':' + R.GetFilters() + ';';
        end;
        R.FilterGroup(0);
        exit(Result);
    end;

    procedure Record(Slot: Text; var R: Record "BVH Edge Row")
    var
        Log: Codeunit "BVH Edge Log";
    begin
        Log.Put(Slot, Describe(R));
        Log.Put(Slot + ' view', R.GetView());
    end;
}

// Pass (Do is a reserved word): a by-value parameter validates (B). ValidateIt: a var parameter validates (D). OneArg: the one-argument Validate after a read (A).
codeunit 89857 "BVH Edge Helper"
{
    var
        Reader: Codeunit "BVH Edge Reader";

    procedure Pass(Row: Record "BVH Edge Row")
    begin
        Row.Validate(Code, 'X');
        Reader.Record('caller after', Row);
    end;

    procedure ValidateIt(var R: Record "BVH Edge Row")
    begin
        R.Validate(Code, 'X');
    end;

    // Shape 1: SetRange(Status, Open), FindFirst; 2: Get(2); 3: FindLast.
    procedure OneArg(Shape: Integer)
    var
        R: Record "BVH Edge Row";
    begin
        case Shape of
            1:
                begin
                    R.SetRange(Status, R.Status::Open);
                    R.FindFirst();
                end;
            2:
                R.Get(2);
            3:
                R.FindLast();
        end;
        R.Code := 'X';
        R.Validate(Code);
        Reader.Record('caller after', R);
    end;
}

// OnRun of a codeunit with TableNo: the statement in the trigger (mode 1) or in the helper (mode 2).
codeunit 89858 "BVH Edge Runner"
{
    TableNo = "BVH Edge Row";

    trigger OnRun()
    var
        Log: Codeunit "BVH Edge Log";
        Helper: Codeunit "BVH Edge Helper";
        Reader: Codeunit "BVH Edge Reader";
    begin
        if Log.GetMode() = 1 then
            Rec.Validate(Code, 'X')
        else
            Helper.ValidateIt(Rec);
        Reader.Record('caller after', Rec);
    end;
}

report 89859 "BVH Edge Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "BVH Edge Row")
        {
            DataItemTableView = sorting(Name) where(Status = const(Open));

            trigger OnAfterGetRecord()
            var
                Log: Codeunit "BVH Edge Log";
                Helper: Codeunit "BVH Edge Helper";
                Reader: Codeunit "BVH Edge Reader";
            begin
                if Log.GetMode() = 1 then
                    Row.Validate(Code, 'X')
                else
                    Helper.ValidateIt(Row);
                Reader.Record('caller after', Row);
            end;
        }
    }
}

page 89860 "BVH Edge Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVH Edge Row";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Reader.Record('page rec', Rec);
                    Rec.Validate(Rec.Code, 'X');
                    Reader.Record('caller after', Rec);
                end;
            }
            action(DoValidate)
            {
                trigger OnAction()
                var
                    Helper: Codeunit "BVH Edge Helper";
                begin
                    Reader.Record('page rec', Rec);
                    Helper.Pass(Rec);
                    Reader.Record('page after', Rec);
                end;
            }
        }
    }

    var
        Reader: Codeunit "BVH Edge Reader";
}

page 89861 "BVH Edge List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVH Edge Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Reader.Record('page rec', Rec);
                    Rec.Validate(Rec.Code, 'X');
                    Reader.Record('caller after', Rec);
                end;
            }
            action(DoValidate)
            {
                trigger OnAction()
                var
                    Helper: Codeunit "BVH Edge Helper";
                begin
                    Reader.Record('page rec', Rec);
                    Helper.Pass(Rec);
                    Reader.Record('page after', Rec);
                end;
            }
        }
    }

    var
        Reader: Codeunit "BVH Edge Reader";
}

page 89862 "BVH Edge Worksheet"
{
    PageType = Worksheet;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVH Edge Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Reader.Record('page rec', Rec);
                    Rec.Validate(Rec.Code, 'X');
                    Reader.Record('caller after', Rec);
                end;
            }
            action(DoValidate)
            {
                trigger OnAction()
                var
                    Helper: Codeunit "BVH Edge Helper";
                begin
                    Reader.Record('page rec', Rec);
                    Helper.Pass(Rec);
                    Reader.Record('page after', Rec);
                end;
            }
        }
    }

    var
        Reader: Codeunit "BVH Edge Reader";
}

page 89863 "BVH Edge Trigger List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVH Edge Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Reader.Record('page rec', Rec);
                    Rec.Validate(Rec.Code, 'X');
                    Reader.Record('caller after', Rec);
                end;
            }
            action(DoValidate)
            {
                trigger OnAction()
                var
                    Helper: Codeunit "BVH Edge Helper";
                begin
                    Reader.Record('page rec', Rec);
                    Helper.Pass(Rec);
                    Reader.Record('page after', Rec);
                end;
            }
        }
    }

    var
        Reader: Codeunit "BVH Edge Reader";

    // Validates for the first row only (mode 0 afterwards), whatever number of times the host raises the trigger.
    trigger OnAfterGetRecord()
    var
        Log: Codeunit "BVH Edge Log";
        Helper: Codeunit "BVH Edge Helper";
    begin
        if Log.GetMode() = 0 then
            exit;
        if Log.GetMode() = 1 then
            Rec.Validate(Code, 'X')
        else
            Helper.ValidateIt(Rec);
        Reader.Record('caller after', Rec);
        Log.SetMode(0);
    end;
}

page 89864 "BVH Edge New Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVH Edge Row";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Reader.Record('page rec', Rec);
                    Rec.Validate(Rec.Code, 'X');
                    Reader.Record('caller after', Rec);
                end;
            }
            action(DoValidate)
            {
                trigger OnAction()
                var
                    Helper: Codeunit "BVH Edge Helper";
                begin
                    Reader.Record('page rec', Rec);
                    Helper.Pass(Rec);
                    Reader.Record('page after', Rec);
                end;
            }
        }
    }

    var
        Reader: Codeunit "BVH Edge Reader";
}

page 89865 "BVH Edge Delayed Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVH Edge Row";
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Reader.Record('page rec', Rec);
                    Rec.Validate(Rec.Code, 'X');
                    Reader.Record('caller after', Rec);
                end;
            }
            action(DoValidate)
            {
                trigger OnAction()
                var
                    Helper: Codeunit "BVH Edge Helper";
                begin
                    Reader.Record('page rec', Rec);
                    Helper.Pass(Rec);
                    Reader.Record('page after', Rec);
                end;
            }
        }
    }

    var
        Reader: Codeunit "BVH Edge Reader";
}

page 89866 "BVH Edge NoInsert Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVH Edge Row";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Reader.Record('page rec', Rec);
                    Rec.Validate(Rec.Code, 'X');
                    Reader.Record('caller after', Rec);
                end;
            }
            action(DoValidate)
            {
                trigger OnAction()
                var
                    Helper: Codeunit "BVH Edge Helper";
                begin
                    Reader.Record('page rec', Rec);
                    Helper.Pass(Rec);
                    Reader.Record('page after', Rec);
                end;
            }
        }
    }

    var
        Reader: Codeunit "BVH Edge Reader";

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        exit(false);
    end;
}

page 89867 "BVH Edge NewRec Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "BVH Edge Row";

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ValidateCode)
            {
                trigger OnAction()
                begin
                    Reader.Record('page rec', Rec);
                    Rec.Validate(Rec.Code, 'X');
                    Reader.Record('caller after', Rec);
                end;
            }
            action(DoValidate)
            {
                trigger OnAction()
                var
                    Helper: Codeunit "BVH Edge Helper";
                begin
                    Reader.Record('page rec', Rec);
                    Helper.Pass(Rec);
                    Reader.Record('page after', Rec);
                end;
            }
        }
    }

    var
        Reader: Codeunit "BVH Edge Reader";

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Name := 'NEWREC';
    end;
}

// Cells of round 4 of corpus pull request 2060 (al-runner issue 10500, review of runner pull request 10505); the facts are in the header.
codeunit 89868 "BVH Edge Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "BVH Edge Log";
        Reader: Codeunit "BVH Edge Reader";

    // Rows 1 (C-NAME, Open), 2 (B-NAME, Posted), 3 (A-NAME, Open), 4 (D-NAME, Posted); the first Count of them.
    local procedure SeedEdit(Count: Integer)
    var
        Row: Record "BVH Edge Row";
    begin
        Row.DeleteAll();
        if Count >= 1 then
            AddEdit(1, 'C-NAME', 0);
        if Count >= 2 then
            AddEdit(2, 'B-NAME', 1);
        if Count >= 3 then
            AddEdit(3, 'A-NAME', 0);
        if Count >= 4 then
            AddEdit(4, 'D-NAME', 1);
        Log.Reset();
    end;

    local procedure AddEdit(Id: Integer; Name: Text[20]; Status: Option)
    var
        Row: Record "BVH Edge Row";
    begin
        Row.Init();
        Row.Id := Id;
        Row.Name := Name;
        Row.Status := Status;
        Row.Insert();
    end;

    local procedure ObserveSlots(var Observer: Codeunit "Probe Observer"; Slots: Text)
    var
        Slot: Text;
    begin
        foreach Slot in Slots.Split(',') do begin
            Observer.Observe(Slot, Log.Take(Slot));
            Observer.Observe(Slot + ' view', Log.Take(Slot + ' view'));
        end;
    end;

    [TryFunction]
    local procedure TryInvoke(var ListPage: TestPage "BVH Edge List")
    begin
        ListPage.ValidateCode.Invoke();
    end;

    [Test]
    procedure A_Validate_EdgeOneArg_SetRangeFindFirst()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BVH Edge Row";
    begin
        SeedEdit(4);
        R.SetRange(Status, R.Status::Open);
        R.FindFirst();
        R.Code := 'X';
        R.Validate(Code);
        Reader.Record('caller after', R);
        ObserveSlots(Observer, 'copy,trigger rec,caller after');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeTwoArgs_SetRangeFindFirst()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BVH Edge Row";
    begin
        SeedEdit(4);
        R.SetRange(Status, R.Status::Open);
        R.FindFirst();
        R.Validate(Code, 'X');
        Reader.Record('caller after', R);
        ObserveSlots(Observer, 'copy,trigger rec,caller after');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeOneArg_Get()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BVH Edge Row";
    begin
        SeedEdit(4);
        R.Get(2);
        R.Code := 'X';
        R.Validate(Code);
        Reader.Record('caller after', R);
        ObserveSlots(Observer, 'copy,trigger rec,caller after');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 code=X pos=Id=CONST(2)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 code=X pos=Id=CONST(2)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 code=X pos=Id=CONST(2)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeTwoArgs_Get()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BVH Edge Row";
    begin
        SeedEdit(4);
        R.Get(2);
        R.Validate(Code, 'X');
        Reader.Record('caller after', R);
        ObserveSlots(Observer, 'copy,trigger rec,caller after');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 code=X pos=Id=CONST(2)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 code=X pos=Id=CONST(2)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 code=X pos=Id=CONST(2)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeOneArg_FindLast()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BVH Edge Row";
    begin
        SeedEdit(4);
        R.FindLast();
        R.Code := 'X';
        R.Validate(Code);
        Reader.Record('caller after', R);
        ObserveSlots(Observer, 'copy,trigger rec,caller after');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 code=X pos=Id=CONST(4)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 code=X pos=Id=CONST(4)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 code=X pos=Id=CONST(4)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeTwoArgs_FindLast()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "BVH Edge Row";
    begin
        SeedEdit(4);
        R.FindLast();
        R.Validate(Code, 'X');
        Reader.Record('caller after', R);
        ObserveSlots(Observer, 'copy,trigger rec,caller after');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 code=X pos=Id=CONST(4)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 code=X pos=Id=CONST(4)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 code=X pos=Id=CONST(4)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeOneArgHelper_SetRangeFindFirst()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Edge Helper";
    begin
        SeedEdit(4);
        Helper.OneArg(1);
        ObserveSlots(Observer, 'copy,trigger rec,caller after');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeOneArgHelper_Get()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Edge Helper";
    begin
        SeedEdit(4);
        Helper.OneArg(2);
        ObserveSlots(Observer, 'copy,trigger rec,caller after');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 code=X pos=Id=CONST(2)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 code=X pos=Id=CONST(2)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=2 name=B-NAME status=1 code=X pos=Id=CONST(2)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeOneArgHelper_FindLast()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "BVH Edge Helper";
    begin
        SeedEdit(4);
        Helper.OneArg(3);
        ObserveSlots(Observer, 'copy,trigger rec,caller after');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 code=X pos=Id=CONST(4)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 code=X pos=Id=CONST(4)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=4 name=D-NAME status=1 code=X pos=Id=CONST(4)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeByValuePage_CardOpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        CardPage: TestPage "BVH Edge Card";
    begin
        SeedEdit(4);
        CardPage.OpenEdit();
        CardPage.DoValidate.Invoke();
        CardPage.Close();
        ObserveSlots(Observer, 'page rec,copy,trigger rec,caller after,page after');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('page after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code= pos=Id=CONST(1)');
        Observer.Expect('page after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeByValuePage_ListFirst()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Edge List";
    begin
        SeedEdit(4);
        ListPage.OpenEdit();
        Observer.Observe('first', Format(ListPage.First(), 0, 9));
        ListPage.DoValidate.Invoke();
        ListPage.Close();
        ObserveSlots(Observer, 'page rec,copy,trigger rec,caller after,page after');
        Observer.Expect('first', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('page after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code= pos=Id=CONST(1)');
        Observer.Expect('page after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeByValuePage_WorksheetOpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        WsPage: TestPage "BVH Edge Worksheet";
    begin
        SeedEdit(4);
        WsPage.OpenEdit();
        WsPage.DoValidate.Invoke();
        WsPage.Close();
        ObserveSlots(Observer, 'page rec,copy,trigger rec,caller after,page after');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('page after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code= pos=Id=CONST(1)');
        Observer.Expect('page after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeListMove_TrappedRunFilteredGoToKeyMissing()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Edge List";
        Row: Record "BVH Edge Row";
        Ok: Boolean;
    begin
        SeedEdit(4);
        Row.SetRange(Status, Row.Status::Open);
        ListPage.Trap();
        Page.Run(Page::"BVH Edge List", Row);
        Observer.Observe('gotokey', Format(ListPage.GoToKey(99), 0, 9));
        Ok := TryInvoke(ListPage);
        Observer.Observe('invoke', Format(Ok, 0, 9));
        if not Ok then
            Observer.Observe('invoke error code', GetLastErrorCode());
        ListPage.Close();
        ObserveSlots(Observer, 'page rec,copy,trigger rec,caller after');
        Observer.Expect('gotokey', 'false');
        Observer.Expect('invoke', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeListMove_TrappedRunUnfilteredGoToKeyMissing()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Edge List";
        Row: Record "BVH Edge Row";
        Ok: Boolean;
    begin
        SeedEdit(4);
        ListPage.Trap();
        Page.Run(Page::"BVH Edge List", Row);
        Observer.Observe('gotokey', Format(ListPage.GoToKey(99), 0, 9));
        Ok := TryInvoke(ListPage);
        Observer.Observe('invoke', Format(Ok, 0, 9));
        if not Ok then
            Observer.Observe('invoke error code', GetLastErrorCode());
        ListPage.Close();
        ObserveSlots(Observer, 'page rec,copy,trigger rec,caller after');
        Observer.Expect('gotokey', 'false');
        Observer.Expect('invoke', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeListMove_TrappedRunFilteredGoToKeyOutsideFilter()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Edge List";
        Row: Record "BVH Edge Row";
        Ok: Boolean;
    begin
        SeedEdit(4);
        Row.SetRange(Status, Row.Status::Open);
        ListPage.Trap();
        Page.Run(Page::"BVH Edge List", Row);
        Observer.Observe('gotokey', Format(ListPage.GoToKey(2), 0, 9));
        Ok := TryInvoke(ListPage);
        Observer.Observe('invoke', Format(Ok, 0, 9));
        if not Ok then
            Observer.Observe('invoke error code', GetLastErrorCode());
        ListPage.Close();
        ObserveSlots(Observer, 'page rec,copy,trigger rec,caller after');
        Observer.Expect('gotokey', 'false');
        Observer.Expect('invoke', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeListMove_OpenEditGoToKeyMissing()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Edge List";
        Row: Record "BVH Edge Row";
        Ok: Boolean;
    begin
        SeedEdit(4);
        ListPage.OpenEdit();
        Observer.Observe('gotokey', Format(ListPage.GoToKey(99), 0, 9));
        Ok := TryInvoke(ListPage);
        Observer.Observe('invoke', Format(Ok, 0, 9));
        if not Ok then
            Observer.Observe('invoke error code', GetLastErrorCode());
        ListPage.Close();
        ObserveSlots(Observer, 'page rec,copy,trigger rec,caller after');
        Observer.Expect('gotokey', 'false');
        Observer.Expect('invoke', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeListMove_OpenEdit0RowsNext()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Edge List";
        Row: Record "BVH Edge Row";
        Ok: Boolean;
    begin
        SeedEdit(0);
        ListPage.OpenEdit();
        Observer.Observe('next', Format(ListPage.Next(), 0, 9));
        Ok := TryInvoke(ListPage);
        Observer.Observe('invoke', Format(Ok, 0, 9));
        if not Ok then
            Observer.Observe('invoke error code', GetLastErrorCode());
        ListPage.Close();
        ObserveSlots(Observer, 'page rec,copy,trigger rec,caller after');
        Observer.Expect('next', 'false');
        Observer.Expect('invoke', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=0 key=Id asc=true mo=false id=0 name= status=0 code= pos=Id=CONST(0)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=0 key=Id asc=true mo=false id=0 name= status=0 code=X pos=Id=CONST(0)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=0 key=Id asc=true mo=false id=0 name= status=0 code=X pos=Id=CONST(0)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=0 key=Id asc=true mo=false id=0 name= status=0 code=X pos=Id=CONST(0)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeListMove_OpenEdit1RowsNext()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Edge List";
        Row: Record "BVH Edge Row";
        Ok: Boolean;
    begin
        SeedEdit(1);
        ListPage.OpenEdit();
        Observer.Observe('next', Format(ListPage.Next(), 0, 9));
        Ok := TryInvoke(ListPage);
        Observer.Observe('invoke', Format(Ok, 0, 9));
        if not Ok then
            Observer.Observe('invoke error code', GetLastErrorCode());
        ListPage.Close();
        ObserveSlots(Observer, 'page rec,copy,trigger rec,caller after');
        Observer.Expect('next', 'true');
        Observer.Expect('invoke', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=1 key=Id asc=true mo=false id=0 name= status=0 code= pos=Id=CONST(0)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=1 key=Id asc=true mo=false id=0 name= status=0 code=X pos=Id=CONST(0)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=1 key=Id asc=true mo=false id=0 name= status=0 code=X pos=Id=CONST(0)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=1 key=Id asc=true mo=false id=0 name= status=0 code=X pos=Id=CONST(0)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeListMove_OpenEdit2RowsNext()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Edge List";
        Row: Record "BVH Edge Row";
        Ok: Boolean;
    begin
        SeedEdit(2);
        ListPage.OpenEdit();
        Observer.Observe('next', Format(ListPage.Next(), 0, 9));
        Ok := TryInvoke(ListPage);
        Observer.Observe('invoke', Format(Ok, 0, 9));
        if not Ok then
            Observer.Observe('invoke error code', GetLastErrorCode());
        ListPage.Close();
        ObserveSlots(Observer, 'page rec,copy,trigger rec,caller after');
        Observer.Expect('next', 'true');
        Observer.Expect('invoke', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=2 key=Id asc=true mo=false id=2 name=B-NAME status=1 code= pos=Id=CONST(2)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=2 key=Id asc=true mo=false id=2 name=B-NAME status=1 code=X pos=Id=CONST(2)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=2 key=Id asc=true mo=false id=2 name=B-NAME status=1 code=X pos=Id=CONST(2)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=2 key=Id asc=true mo=false id=2 name=B-NAME status=1 code=X pos=Id=CONST(2)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeListMove_OpenEdit3RowsNext()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Edge List";
        Row: Record "BVH Edge Row";
        Ok: Boolean;
    begin
        SeedEdit(3);
        ListPage.OpenEdit();
        Observer.Observe('next', Format(ListPage.Next(), 0, 9));
        Ok := TryInvoke(ListPage);
        Observer.Observe('invoke', Format(Ok, 0, 9));
        if not Ok then
            Observer.Observe('invoke error code', GetLastErrorCode());
        ListPage.Close();
        ObserveSlots(Observer, 'page rec,copy,trigger rec,caller after');
        Observer.Expect('next', 'true');
        Observer.Expect('invoke', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=3 key=Id asc=true mo=false id=2 name=B-NAME status=1 code= pos=Id=CONST(2)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=3 key=Id asc=true mo=false id=2 name=B-NAME status=1 code=X pos=Id=CONST(2)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=3 key=Id asc=true mo=false id=2 name=B-NAME status=1 code=X pos=Id=CONST(2)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=3 key=Id asc=true mo=false id=2 name=B-NAME status=1 code=X pos=Id=CONST(2)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeListMove_OpenEdit0RowsLast()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Edge List";
        Row: Record "BVH Edge Row";
        Ok: Boolean;
    begin
        SeedEdit(0);
        ListPage.OpenEdit();
        Observer.Observe('last', Format(ListPage.Last(), 0, 9));
        Ok := TryInvoke(ListPage);
        Observer.Observe('invoke', Format(Ok, 0, 9));
        if not Ok then
            Observer.Observe('invoke error code', GetLastErrorCode());
        ListPage.Close();
        ObserveSlots(Observer, 'page rec,copy,trigger rec,caller after');
        Observer.Expect('last', 'false');
        Observer.Expect('invoke', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=0 key=Id asc=true mo=false id=0 name= status=0 code= pos=Id=CONST(0)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=0 key=Id asc=true mo=false id=0 name= status=0 code=X pos=Id=CONST(0)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=0 key=Id asc=true mo=false id=0 name= status=0 code=X pos=Id=CONST(0)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=0 key=Id asc=true mo=false id=0 name= status=0 code=X pos=Id=CONST(0)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeListMove_OpenEdit1RowsLast()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Edge List";
        Row: Record "BVH Edge Row";
        Ok: Boolean;
    begin
        SeedEdit(1);
        ListPage.OpenEdit();
        Observer.Observe('last', Format(ListPage.Last(), 0, 9));
        Ok := TryInvoke(ListPage);
        Observer.Observe('invoke', Format(Ok, 0, 9));
        if not Ok then
            Observer.Observe('invoke error code', GetLastErrorCode());
        ListPage.Close();
        ObserveSlots(Observer, 'page rec,copy,trigger rec,caller after');
        Observer.Expect('last', 'true');
        Observer.Expect('invoke', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=1 key=Id asc=true mo=false id=1 name=C-NAME status=0 code= pos=Id=CONST(1)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=1 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=1 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=1 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeListMove_OpenEdit2RowsLast()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Edge List";
        Row: Record "BVH Edge Row";
        Ok: Boolean;
    begin
        SeedEdit(2);
        ListPage.OpenEdit();
        Observer.Observe('last', Format(ListPage.Last(), 0, 9));
        Ok := TryInvoke(ListPage);
        Observer.Observe('invoke', Format(Ok, 0, 9));
        if not Ok then
            Observer.Observe('invoke error code', GetLastErrorCode());
        ListPage.Close();
        ObserveSlots(Observer, 'page rec,copy,trigger rec,caller after');
        Observer.Expect('last', 'true');
        Observer.Expect('invoke', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=2 key=Id asc=true mo=false id=2 name=B-NAME status=1 code= pos=Id=CONST(2)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=2 key=Id asc=true mo=false id=2 name=B-NAME status=1 code=X pos=Id=CONST(2)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=2 key=Id asc=true mo=false id=2 name=B-NAME status=1 code=X pos=Id=CONST(2)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=2 key=Id asc=true mo=false id=2 name=B-NAME status=1 code=X pos=Id=CONST(2)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeListMove_OpenEdit3RowsLast()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Edge List";
        Row: Record "BVH Edge Row";
        Ok: Boolean;
    begin
        SeedEdit(3);
        ListPage.OpenEdit();
        Observer.Observe('last', Format(ListPage.Last(), 0, 9));
        Ok := TryInvoke(ListPage);
        Observer.Observe('invoke', Format(Ok, 0, 9));
        if not Ok then
            Observer.Observe('invoke error code', GetLastErrorCode());
        ListPage.Close();
        ObserveSlots(Observer, 'page rec,copy,trigger rec,caller after');
        Observer.Expect('last', 'true');
        Observer.Expect('invoke', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=3 key=Id asc=true mo=false id=3 name=A-NAME status=0 code= pos=Id=CONST(3)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=3 key=Id asc=true mo=false id=3 name=A-NAME status=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=3 key=Id asc=true mo=false id=3 name=A-NAME status=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=3 key=Id asc=true mo=false id=3 name=A-NAME status=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeTrigger_CodeunitOnRun_Direct()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Edge Row";
    begin
        SeedEdit(4);
        Row.SetRange(Status, Row.Status::Open);
        Row.FindLast();
        Log.SetMode(1);
        Codeunit.Run(Codeunit::"BVH Edge Runner", Row);
        Observer.Observe('test after', Reader.Describe(Row));
        ObserveSlots(Observer, 'copy,trigger rec,caller after');
        Observer.Expect('test after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeTrigger_CodeunitOnRun_ThroughHelper()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Edge Row";
    begin
        SeedEdit(4);
        Row.SetRange(Status, Row.Status::Open);
        Row.FindLast();
        Log.SetMode(2);
        Codeunit.Run(Codeunit::"BVH Edge Runner", Row);
        Observer.Observe('test after', Reader.Describe(Row));
        ObserveSlots(Observer, 'copy,trigger rec,caller after');
        Observer.Expect('test after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeTrigger_TableOnDelete_Direct()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Edge Row";
    begin
        SeedEdit(4);
        Row.SetRange(Status, Row.Status::Open);
        Row.FindLast();
        Log.SetMode(1);
        Row.Delete(true);
        Observer.Observe('test after', Reader.Describe(Row));
        ObserveSlots(Observer, 'copy,trigger rec,caller after');
        Observer.Expect('test after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=1 key=Id asc=true mo=false id=3 name=A-NAME status=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeTrigger_TableOnDelete_ThroughHelper()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Edge Row";
    begin
        SeedEdit(4);
        Row.SetRange(Status, Row.Status::Open);
        Row.FindLast();
        Log.SetMode(2);
        Row.Delete(true);
        Observer.Observe('test after', Reader.Describe(Row));
        ObserveSlots(Observer, 'copy,trigger rec,caller after');
        Observer.Expect('test after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=1 key=Id asc=true mo=false id=3 name=A-NAME status=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 code=X pos=Id=CONST(3)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 code=X pos=Id=CONST(3)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=3 name=A-NAME status=0 code=X pos=Id=CONST(3)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeTrigger_TableOnRename_Direct()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Edge Row";
    begin
        SeedEdit(4);
        Row.SetRange(Status, Row.Status::Open);
        Row.FindLast();
        Log.SetMode(1);
        Row.Rename(10);
        Observer.Observe('test after', Reader.Describe(Row));
        ObserveSlots(Observer, 'copy,trigger rec,caller after');
        Observer.Expect('test after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=10 name=A-NAME status=0 code=X pos=Id=CONST(10)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=10 name=A-NAME status=0 code=X pos=Id=CONST(10)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=10 name=A-NAME status=0 code=X pos=Id=CONST(10)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=10 name=A-NAME status=0 code=X pos=Id=CONST(10)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeTrigger_TableOnRename_ThroughHelper()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "BVH Edge Row";
    begin
        SeedEdit(4);
        Row.SetRange(Status, Row.Status::Open);
        Row.FindLast();
        Log.SetMode(2);
        Row.Rename(10);
        Observer.Observe('test after', Reader.Describe(Row));
        ObserveSlots(Observer, 'copy,trigger rec,caller after');
        Observer.Expect('test after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=10 name=A-NAME status=0 code=X pos=Id=CONST(10)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=10 name=A-NAME status=0 code=X pos=Id=CONST(10)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=10 name=A-NAME status=0 code=X pos=Id=CONST(10)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Expect('caller after', 'ld=true temp=false gs={0:Status: Open;} grp=0 n=2 key=Id asc=true mo=false id=10 name=A-NAME status=0 code=X pos=Id=CONST(10)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id) WHERE(Status=FILTER(Open))');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeTrigger_ReportOnAfterGetRecord_Direct()
    var
        Observer: Codeunit "Probe Observer";
    begin
        SeedEdit(4);
        Log.SetMode(1);
        Report.RunModal(Report::"BVH Edge Report");
        ObserveSlots(Observer, 'copy,trigger rec,caller after');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 code=X pos=Id=CONST(3) | ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 code=X pos=Id=CONST(3) | ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name) | VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 code=X pos=Id=CONST(3) | ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name) | VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeTrigger_ReportOnAfterGetRecord_ThroughHelper()
    var
        Observer: Codeunit "Probe Observer";
    begin
        SeedEdit(4);
        Log.SetMode(2);
        Report.RunModal(Report::"BVH Edge Report");
        ObserveSlots(Observer, 'copy,trigger rec,caller after');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=3 name=A-NAME status=0 code=X pos=Id=CONST(3) | ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id) | VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 code=X pos=Id=CONST(3) | ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Name) | VERSION(1) SORTING(Name)');
        Observer.Expect('caller after', 'ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=3 name=A-NAME status=0 code=X pos=Id=CONST(3) | ld=true temp=false gs={2:Status: Open;} grp=0 n=2 key=Name asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Name) | VERSION(1) SORTING(Name)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeTrigger_PageOnAfterGetRecord_Direct()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Edge Trigger List";
    begin
        SeedEdit(4);
        Log.SetMode(1);
        ListPage.OpenView();
        ListPage.Close();
        ObserveSlots(Observer, 'copy,trigger rec,caller after');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeTrigger_PageOnAfterGetRecord_ThroughHelper()
    var
        Observer: Codeunit "Probe Observer";
        ListPage: TestPage "BVH Edge Trigger List";
    begin
        SeedEdit(4);
        Log.SetMode(2);
        ListPage.OpenView();
        ListPage.Close();
        ObserveSlots(Observer, 'copy,trigger rec,caller after');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=1 name=C-NAME status=0 code=X pos=Id=CONST(1)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeOpenNewKeyTyped_Plain()
    var
        Observer: Codeunit "Probe Observer";
        CardPage: TestPage "BVH Edge New Card";
        Row: Record "BVH Edge Row";
    begin
        SeedEdit(4);
        CardPage.OpenNew();
        CardPage.Id.SetValue(7);
        CardPage.ValidateCode.Invoke();
        CardPage.Close();
        Observer.Observe('stored count after', Format(Row.Count()));
        Observer.Observe('row 7 stored', Format(Row.Get(7), 0, 9));
        ObserveSlots(Observer, 'page rec,copy,trigger rec,caller after');
        Observer.Expect('stored count after', '5');
        Observer.Expect('row 7 stored', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 code= pos=Id=CONST(7)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 code=X pos=Id=CONST(7)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 code=X pos=Id=CONST(7)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 code=X pos=Id=CONST(7)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeOpenNewKeyTyped_DelayedInsert()
    var
        Observer: Codeunit "Probe Observer";
        CardPage: TestPage "BVH Edge Delayed Card";
        Row: Record "BVH Edge Row";
    begin
        SeedEdit(4);
        CardPage.OpenNew();
        CardPage.Id.SetValue(7);
        CardPage.ValidateCode.Invoke();
        CardPage.Close();
        Observer.Observe('stored count after', Format(Row.Count()));
        Observer.Observe('row 7 stored', Format(Row.Get(7), 0, 9));
        ObserveSlots(Observer, 'page rec,copy,trigger rec,caller after');
        Observer.Expect('stored count after', '5');
        Observer.Expect('row 7 stored', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 code= pos=Id=CONST(7)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 code=X pos=Id=CONST(7)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 code=X pos=Id=CONST(7)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name= status=0 code=X pos=Id=CONST(7)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeOpenNewKeyTyped_OnNewRecordAssigns()
    var
        Observer: Codeunit "Probe Observer";
        CardPage: TestPage "BVH Edge NewRec Card";
        Row: Record "BVH Edge Row";
    begin
        SeedEdit(4);
        CardPage.OpenNew();
        CardPage.Id.SetValue(7);
        CardPage.ValidateCode.Invoke();
        CardPage.Close();
        Observer.Observe('stored count after', Format(Row.Count()));
        Observer.Observe('row 7 stored', Format(Row.Get(7), 0, 9));
        ObserveSlots(Observer, 'page rec,copy,trigger rec,caller after');
        Observer.Expect('stored count after', '5');
        Observer.Expect('row 7 stored', 'true');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name=NEWREC status=0 code= pos=Id=CONST(7)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name=NEWREC status=0 code=X pos=Id=CONST(7)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name=NEWREC status=0 code=X pos=Id=CONST(7)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=5 key=Id asc=true mo=false id=7 name=NEWREC status=0 code=X pos=Id=CONST(7)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;

    [Test]
    procedure A_Validate_EdgeOpenNewKeyTyped_OnInsertRecordFalse()
    var
        Observer: Codeunit "Probe Observer";
        CardPage: TestPage "BVH Edge NoInsert Card";
        Row: Record "BVH Edge Row";
    begin
        SeedEdit(4);
        CardPage.OpenNew();
        CardPage.Id.SetValue(7);
        CardPage.ValidateCode.Invoke();
        Observer.Observe('stored count after', Format(Row.Count()));
        Observer.Observe('row 7 stored', Format(Row.Get(7), 0, 9));
        ObserveSlots(Observer, 'page rec,copy,trigger rec,caller after');
        Observer.Expect('stored count after', '4');
        Observer.Expect('row 7 stored', 'false');
        Observer.Expect('page rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=7 name= status=0 code= pos=Id=CONST(7)');
        Observer.Expect('page rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('copy', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=7 name= status=0 code=X pos=Id=CONST(7)');
        Observer.Expect('copy view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('trigger rec', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=7 name= status=0 code=X pos=Id=CONST(7)');
        Observer.Expect('trigger rec view', 'VERSION(1) SORTING(Id)');
        Observer.Expect('caller after', 'ld=true temp=false gs={} grp=0 n=4 key=Id asc=true mo=false id=7 name= status=0 code=X pos=Id=CONST(7)');
        Observer.Expect('caller after view', 'VERSION(1) SORTING(Id)');
        Observer.Verify();
    end;
}
