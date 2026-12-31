// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-sourcetabletemporary-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects 88266 - 88269 (writer RM); SH Trace (codeunit 53001)
// Probe: observed on the corpus CI matrix; every literal asserted below is what the BC service tier produced.
// Facts: a Worksheet over a temporary source (Insert/Modify/DeleteAllowed false, the shape of page 5530 "Item Availability by Event") that
//   empties and refills Rec (Reset, DeleteAll, insert numbered from 1, FindFirst) from a filter field's OnValidate and from an action, with
//   and without CurrPage.Update(false). It holds 27 rows (A1..A25 B1 B2), more than the client reads at once; the filter B leaves two rows.
//   What the page shows afterwards (the current row, the rows First/Next read, where Next/Previous go from the row the client stood on),
//   and which triggers ran (log: R:<name> = OnAfterGetRecord, C:<name> = OnAfterGetCurrRecord).
// Result (BC 27.5, 28.5, 29.0 alike): after a filter OnValidate or an action that refills Rec (no CurrPage.Update needed) the page shows the
//   row the refill left Rec on (B1, A1) and lists exactly the new rows (B1 B2, or all 27), wherever the client stood (row 2 or row 23).
//   An action first reads the row the client stood on (R:A23), then reads from Rec's row; a filter OnValidate does not. The next Next/Previous
//   moves from the new current row (A1 -> A2; Previous from A1 answers No).
//   An action that refills a Page.Run page without OnAfterGetCurrRecord from 5, 10 or 25 rows to 4, 9, 10, 19 or 20, after First, reads
//   R1 (the row stood on), R1, then every new row once from R1, then R1 again, and the walk after it runs no trigger.
// Source: al-runner issues 5779 (filter OnValidate refill) and 5780 (action refill after the client stood past row 20).
// BC versions: 27, 28, 29

table 88266 "LT RM Refill Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; "Group Code"; Code[10]) { }
        field(3; Name; Text[50]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

page 88267 "LT RM Refill Worksheet"
{
    PageType = Worksheet;
    SourceTable = "LT RM Refill Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(GroupFilter; GroupFilter)
                {
                    Caption = 'Group Filter';

                    trigger OnValidate()
                    begin
                        Refill();
                    end;
                }
            }
            repeater(Lines)
            {
                Editable = false;
                field(Name; NameText) { Caption = 'Name'; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Recalculate)
            {
                Caption = 'Recalculate';

                trigger OnAction()
                begin
                    Refill();
                end;
            }
            action(RecalculateAndUpdate)
            {
                Caption = 'Recalculate and Update';

                trigger OnAction()
                begin
                    Refill();
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Refill();
    end;

    trigger OnAfterGetRecord()
    begin
        NameText := Rec.Name;
        Log.Add('R:' + Rec.Name);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        IsGroupA := Rec."Group Code" = 'A';
        Log.Add('C:' + Rec.Name);
    end;

    var
        Log: Codeunit "SH Trace";
        GroupFilter: Text;
        NameText: Text;
        IsGroupA: Boolean;

    local procedure Refill()
    var
        EntryNo: Integer;
        RowNo: Integer;
    begin
        Rec.Reset();
        Rec.DeleteAll();
        for RowNo := 1 to 25 do
            AddRow(EntryNo, 'A', StrSubstNo('A%1', RowNo));
        AddRow(EntryNo, 'B', 'B1');
        AddRow(EntryNo, 'B', 'B2');
        if Rec.FindFirst() then;
    end;

    local procedure AddRow(var EntryNo: Integer; GroupCode: Code[10]; NewName: Text[50])
    begin
        if (GroupFilter <> '') and (GroupFilter <> GroupCode) then
            exit;
        EntryNo += 1;
        Rec.Init();
        Rec."Entry No." := EntryNo;
        Rec."Group Code" := GroupCode;
        Rec.Name := NewName;
        Rec.Insert();
    end;
}

codeunit 88269 "LT RM Refill Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "SH Trace";
        TdShortLog: Boolean;

    local procedure OpenByRun(var Ws: TestPage "LT RM Refill Worksheet")
    var
        WsPage: Page "LT RM Refill Worksheet";
    begin
        Log.Reset();
        Ws.Trap();
        WsPage.Run();
    end;

    local procedure GoToRow(var Ws: TestPage "LT RM Refill Worksheet"; RowNo: Integer)
    var
        I: Integer;
    begin
        Ws.First();
        for I := 2 to RowNo do
            Ws.Next();
    end;

    local procedure ReadRows(var Ws: TestPage "LT RM Refill Worksheet") Rows: Text
    begin
        if Ws.First() then
            repeat
                if Rows <> '' then
                    Rows += ' ';
                Rows += Ws.Name.Value();
            until not Ws.Next();
    end;

    local procedure CountRows(var Ws: TestPage "LT RM Refill Worksheet") RowCount: Integer
    begin
        if Ws.First() then
            repeat
                RowCount += 1;
            until not Ws.Next();
    end;

    [Test]
    procedure RM_Filter_B_FromOpen()
    var
        Ws: TestPage "LT RM Refill Worksheet";
    begin
        Log.Reset();
        OpenByRun(Ws);
        Observer.Observe('open shown', Ws.Name.Value());
        Log.Take();
        Ws.GroupFilter.SetValue('B');
        Observer.Observe('validate log', Log.Take());
        Observer.Observe('shown after filter', Ws.Name.Value());
        Observer.Observe('rows', ReadRows(Ws));
        Ws.Close();
        Observer.Expect('open shown', 'A1');
        Observer.Expect('validate log', 'R:B1;R:B2;R:B1;R:B1;C:B1;');
        Observer.Expect('shown after filter', 'B1');
        Observer.Expect('rows', 'B1 B2');
        Observer.Verify();
    end;

    [Test]
    procedure RM_Filter_B_OpenEdit()
    var
        Ws: TestPage "LT RM Refill Worksheet";
    begin
        Log.Reset();
        Log.Reset();
        Ws.OpenEdit();
        Log.Take();
        Ws.GroupFilter.SetValue('B');
        Observer.Observe('validate log', Log.Take());
        Observer.Observe('shown after filter', Ws.Name.Value());
        Observer.Observe('rows', ReadRows(Ws));
        Ws.Close();
        Observer.Expect('validate log', 'R:B1;R:B2;R:B1;R:B1;C:B1;');
        Observer.Expect('shown after filter', 'B1');
        Observer.Expect('rows', 'B1 B2');
        Observer.Verify();
    end;

    [Test]
    procedure RM_Filter_B_FromRow23()
    var
        Ws: TestPage "LT RM Refill Worksheet";
    begin
        Log.Reset();
        OpenByRun(Ws);
        GoToRow(Ws, 23);
        Observer.Observe('before', Ws.Name.Value());
        Log.Take();
        Ws.GroupFilter.SetValue('B');
        Observer.Observe('validate log', Log.Take());
        Observer.Observe('shown after filter', Ws.Name.Value());
        Observer.Observe('next', Format(Ws.Next()) + '|' + Ws.Name.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('rows', ReadRows(Ws));
        Ws.Close();
        Observer.Expect('before', 'A23');
        Observer.Expect('validate log', 'R:B1;R:B2;R:B1;R:B1;C:B1;');
        Observer.Expect('shown after filter', 'B1');
        Observer.Expect('next', 'Yes|B2');
        Observer.Expect('next log', 'R:B2;R:B2;C:B2;');
        Observer.Expect('rows', 'B1 B2');
        Observer.Verify();
    end;

    [Test]
    procedure RM_Filter_B_FromRow2_Previous()
    var
        Ws: TestPage "LT RM Refill Worksheet";
    begin
        Log.Reset();
        OpenByRun(Ws);
        GoToRow(Ws, 2);
        Log.Take();
        Ws.GroupFilter.SetValue('B');
        Observer.Observe('shown after filter', Ws.Name.Value());
        Observer.Observe('previous', Format(Ws.Previous()) + '|' + Ws.Name.Value());
        Observer.Observe('next', Format(Ws.Next()) + '|' + Ws.Name.Value());
        Observer.Observe('next2', Format(Ws.Next()) + '|' + Ws.Name.Value());
        Observer.Observe('moves log', Log.Take());
        Ws.Close();
        Observer.Expect('shown after filter', 'B2');
        Observer.Expect('previous', 'Yes|B1');
        Observer.Expect('next', 'Yes|B2');
        Observer.Expect('next2', 'No|B2');
        Observer.Expect('moves log', 'R:B2;R:B2;R:B1;R:B2;R:B2;C:B2;R:B1;R:B1;C:B1;R:B2;R:B2;C:B2;');
        Observer.Verify();
    end;

    [Test]
    procedure RM_Filter_BThenCleared()
    var
        Ws: TestPage "LT RM Refill Worksheet";
    begin
        Log.Reset();
        OpenByRun(Ws);
        Ws.GroupFilter.SetValue('B');
        Log.Take();
        Ws.GroupFilter.SetValue('');
        Observer.Observe('validate log', Log.Take());
        Observer.Observe('shown after clear', Ws.Name.Value());
        Observer.Observe('row count', Format(CountRows(Ws)));
        Observer.Observe('last', Format(Ws.Last()) + '|' + Ws.Name.Value());
        Ws.Close();
        Observer.Expect('validate log', 'R:A1;R:A2;R:A3;R:A4;R:A5;R:A6;R:A7;R:A8;R:A9;R:A10;R:A11;R:A12;R:A13;R:A14;R:A15;R:A16;R:A17;R:A18;R:A19;R:A20;R:A1;R:A1;C:A1;');
        Observer.Expect('shown after clear', 'A1');
        Observer.Expect('row count', '27');
        Observer.Expect('last', 'Yes|B2');
        Observer.Verify();
    end;

    [Test]
    procedure RM_Action_Recalculate_FromRow23()
    var
        Ws: TestPage "LT RM Refill Worksheet";
    begin
        Log.Reset();
        OpenByRun(Ws);
        GoToRow(Ws, 23);
        Observer.Observe('before', Ws.Name.Value());
        Log.Take();
        Ws.Recalculate.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown after action', Ws.Name.Value());
        Observer.Observe('rows', ReadRows(Ws));
        Ws.Close();
        Observer.Expect('before', 'A23');
        Observer.Expect('action log', 'R:A23;R:A1;R:A1;R:A2;R:A3;R:A4;R:A5;R:A6;R:A7;R:A8;R:A9;R:A10;R:A11;R:A12;R:A13;R:A14;R:A15;R:A16;R:A17;R:A18;R:A19;R:A20;R:A1;R:A1;C:A1;');
        Observer.Expect('shown after action', 'A1');
        Observer.Expect('rows', 'A1 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A21 A22 A23 A24 A25 B1 B2');
        Observer.Verify();
    end;

    [Test]
    procedure RM_Action_Recalculate_FromRow23_Next()
    var
        Ws: TestPage "LT RM Refill Worksheet";
    begin
        Log.Reset();
        OpenByRun(Ws);
        GoToRow(Ws, 23);
        Ws.Recalculate.Invoke();
        Log.Take();
        Observer.Observe('next', Format(Ws.Next()) + '|' + Ws.Name.Value());
        Observer.Observe('next log', Log.Take());
        Observer.Observe('previous', Format(Ws.Previous()) + '|' + Ws.Name.Value());
        Observer.Observe('previous2', Format(Ws.Previous()) + '|' + Ws.Name.Value());
        Observer.Observe('previous log', Log.Take());
        Ws.Close();
        Observer.Expect('next', 'Yes|A2');
        Observer.Expect('next log', 'R:A2;R:A2;C:A2;');
        Observer.Expect('previous', 'Yes|A1');
        Observer.Expect('previous2', 'No|A1');
        Observer.Expect('previous log', 'R:A1;R:A1;C:A1;');
        Observer.Verify();
    end;

    [Test]
    procedure RM_Action_RecalculateAndUpdate_FromRow23()
    var
        Ws: TestPage "LT RM Refill Worksheet";
    begin
        Log.Reset();
        OpenByRun(Ws);
        GoToRow(Ws, 23);
        Log.Take();
        Ws.RecalculateAndUpdate.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown after action', Ws.Name.Value());
        Observer.Observe('next', Format(Ws.Next()) + '|' + Ws.Name.Value());
        Observer.Observe('rows', ReadRows(Ws));
        Ws.Close();
        Observer.Expect('action log', 'R:A23;R:A1;R:A1;R:A2;R:A3;R:A4;R:A5;R:A6;R:A7;R:A8;R:A9;R:A10;R:A11;R:A12;R:A13;R:A14;R:A15;R:A16;R:A17;R:A18;R:A19;R:A20;R:A1;R:A1;C:A1;');
        Observer.Expect('shown after action', 'A1');
        Observer.Expect('next', 'Yes|A2');
        Observer.Expect('rows', 'A1 A2 A3 A4 A5 A6 A7 A8 A9 A10 A11 A12 A13 A14 A15 A16 A17 A18 A19 A20 A21 A22 A23 A24 A25 B1 B2');
        Observer.Verify();
    end;

    [Test]
    procedure RM_Action_Recalculate_FromRow2()
    var
        Ws: TestPage "LT RM Refill Worksheet";
    begin
        Log.Reset();
        OpenByRun(Ws);
        GoToRow(Ws, 2);
        Log.Take();
        Ws.Recalculate.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown after action', Ws.Name.Value());
        Observer.Observe('next', Format(Ws.Next()) + '|' + Ws.Name.Value());
        Ws.Close();
        Observer.Expect('action log', 'R:A2;R:A1;R:A1;R:A2;R:A3;R:A4;R:A5;R:A6;R:A7;R:A8;R:A9;R:A10;R:A11;R:A12;R:A13;R:A14;R:A15;R:A16;R:A17;R:A18;R:A19;R:A20;R:A1;R:A1;C:A1;');
        Observer.Expect('shown after action', 'A1');
        Observer.Expect('next', 'Yes|A2');
        Observer.Verify();
    end;

    [Test]
    procedure RM_Action_Recalculate_AfterFilterB()
    var
        Ws: TestPage "LT RM Refill Worksheet";
    begin
        Log.Reset();
        OpenByRun(Ws);
        Ws.GroupFilter.SetValue('B');
        GoToRow(Ws, 2);
        Log.Take();
        Ws.Recalculate.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown after action', Ws.Name.Value());
        Observer.Observe('rows', ReadRows(Ws));
        Ws.Close();
        Observer.Expect('action log', 'R:B2;R:B1;R:B1;R:B2;R:B1;R:B1;C:B1;');
        Observer.Expect('shown after action', 'B1');
        Observer.Expect('rows', 'B1 B2');
        Observer.Verify();
    end;

    // ---- Writer SH, al-runner issue 5952: an action refills the temporary Rec with FEWER rows (one row, R1) and no CurrPage.Update, on a
    // Worksheet with and without OnAfterGetCurrRecord, opened with 3 or 25 rows (more than the client reads at once). Pages at the end of
    // this file.

    local procedure ShRunCur(RowsAtOpen: Integer; StandOn: Integer)
    var
        Ws: TestPage "LT SH Refill Fewer Cur";
        WsPage: Page "LT SH Refill Fewer Cur";
        Rows: Text;
        I: Integer;
    begin
        Log.Reset();
        Ws.Trap();
        WsPage.SetRowsAtOpen(RowsAtOpen);
        WsPage.Run();
        Ws.First();
        for I := 2 to StandOn do
            Ws.Next();
        Observer.Observe('before', Ws.Name.Value());
        Log.Take();
        Ws.RefillToOne.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown after action', Ws.Name.Value());
        if Ws.First() then
            repeat
                if Rows <> '' then
                    Rows += ' ';
                Rows += Ws.Name.Value();
            until not Ws.Next();
        Observer.Observe('rows', Rows);
        Ws.Close();
    end;

    local procedure ShRunNoCur(RowsAtOpen: Integer; StandOn: Integer)
    var
        Ws: TestPage "LT SH Refill Fewer NoCur";
        WsPage: Page "LT SH Refill Fewer NoCur";
        Rows: Text;
        I: Integer;
    begin
        Log.Reset();
        Ws.Trap();
        WsPage.SetRowsAtOpen(RowsAtOpen);
        WsPage.Run();
        Ws.First();
        for I := 2 to StandOn do
            Ws.Next();
        Observer.Observe('before', Ws.Name.Value());
        Log.Take();
        Ws.RefillToOne.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown after action', Ws.Name.Value());
        if Ws.First() then
            repeat
                if Rows <> '' then
                    Rows += ' ';
                Rows += Ws.Name.Value();
            until not Ws.Next();
        Observer.Observe('rows', Rows);
        Ws.Close();
    end;

    [Test]
    procedure SH_RefillFewer_WithCurrRecord_3To1()
    begin
        Log.Reset();
        ShRunCur(3, 1);
        Observer.Expect('before', 'R1');
        Observer.Expect('action log', 'R:R1;R:R1;R:R1;R:R1;C:R1;');
        Observer.Expect('shown after action', 'R1');
        Observer.Expect('rows', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure SH_RefillFewer_WithCurrRecord_25To1()
    begin
        Log.Reset();
        ShRunCur(25, 1);
        Observer.Expect('before', 'R1');
        Observer.Expect('action log', 'R:R1;R:R1;R:R1;R:R1;C:R1;');
        Observer.Expect('shown after action', 'R1');
        Observer.Expect('rows', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure SH_RefillFewer_WithCurrRecord_25To1_FromRow23()
    begin
        Log.Reset();
        ShRunCur(25, 23);
        Observer.Expect('before', 'R23');
        Observer.Expect('action log', 'R:R23;R:R1;R:R1;R:R1;C:R1;');
        Observer.Expect('shown after action', 'R1');
        Observer.Expect('rows', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure SH_RefillFewer_NoCurrRecord_3To1()
    begin
        Log.Reset();
        ShRunNoCur(3, 1);
        Observer.Expect('before', 'R1');
        Observer.Expect('action log', 'R:R1;R:R1;R:R1;');
        Observer.Expect('shown after action', 'R1');
        Observer.Expect('rows', 'R1');
        Observer.Verify();
    end;

    [Test]
    procedure SH_RefillFewer_NoCurrRecord_25To1()
    begin
        Log.Reset();
        ShRunNoCur(25, 1);
        Observer.Expect('before', 'R1');
        Observer.Expect('action log', 'R:R1;R:R1;R:R1;');
        Observer.Expect('shown after action', 'R1');
        Observer.Expect('rows', 'R1');
        Observer.Verify();
    end;

    // ---- Writer TD, al-runner issue 6029 (follow-up to 5952): an action refills the temporary Rec with TWO rows, three rows or none (no
    // CurrPage.Update), on a Worksheet with and without OnAfterGetCurrRecord, opened with 3 or 25 rows. Pages at the end of this file.

    local procedure TdRunCur(RowsAtOpen: Integer; StandOn: Integer; RefillTo: Integer)
    var
        Ws: TestPage "LT TD Refill Cur";
        WsPage: Page "LT TD Refill Cur";
        Rows: Text;
        I: Integer;
    begin
        Log.Reset();
        Ws.Trap();
        WsPage.SetRows(RowsAtOpen, RefillTo);
        WsPage.Run();
        Ws.First();
        for I := 2 to StandOn do
            Ws.Next();
        Observer.Observe('before', Ws.Name.Value());
        Log.Take();
        Ws.RefillTo.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown after action', Ws.Name.Value());
        if Ws.First() then
            repeat
                if Rows <> '' then
                    Rows += ' ';
                Rows += Ws.Name.Value();
            until not Ws.Next();
        Observer.Observe('rows', Rows);
        if TdShortLog then
            Observer.Observe('walk log length', Format(StrLen(Log.Take())))
        else
            Observer.Observe('walk log', Log.Take());
        Observer.Observe('shown after walk', Ws.Name.Value());
        Ws.Close();
    end;

    local procedure TdRunNoCur(RowsAtOpen: Integer; StandOn: Integer; RefillTo: Integer)
    var
        Ws: TestPage "LT TD Refill NoCur";
        WsPage: Page "LT TD Refill NoCur";
        Rows: Text;
        I: Integer;
    begin
        Log.Reset();
        Ws.Trap();
        WsPage.SetRows(RowsAtOpen, RefillTo);
        WsPage.Run();
        Ws.First();
        for I := 2 to StandOn do
            Ws.Next();
        Observer.Observe('before', Ws.Name.Value());
        Log.Take();
        Ws.RefillTo.Invoke();
        Observer.Observe('action log', Log.Take());
        Observer.Observe('shown after action', Ws.Name.Value());
        if Ws.First() then
            repeat
                if Rows <> '' then
                    Rows += ' ';
                Rows += Ws.Name.Value();
            until not Ws.Next();
        Observer.Observe('rows', Rows);
        if TdShortLog then
            Observer.Observe('walk log length', Format(StrLen(Log.Take())))
        else
            Observer.Observe('walk log', Log.Take());
        Observer.Observe('shown after walk', Ws.Name.Value());
        Ws.Close();
    end;

    [Test]
    procedure TD_RefillFewer_WithCurrRecord_3To2()
    begin
        Log.Reset();
        TdRunCur(3, 1, 2);
        Observer.Expect('before', 'R1');
        Observer.Expect('action log', 'R:R1;R:R1;R:R1;R:R2;R:R1;R:R1;C:R1;');
        Observer.Expect('shown after action', 'R1');
        Observer.Expect('rows', 'R1 R2');
        Observer.Expect('walk log', 'R:R2;R:R2;C:R2;');
        Observer.Expect('shown after walk', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure TD_RefillFewer_WithCurrRecord_25To2()
    begin
        Log.Reset();
        TdRunCur(25, 1, 2);
        Observer.Expect('before', 'R1');
        Observer.Expect('action log', 'R:R1;R:R1;R:R1;R:R2;R:R1;R:R1;C:R1;');
        Observer.Expect('shown after action', 'R1');
        Observer.Expect('rows', 'R1 R2');
        Observer.Expect('walk log', 'R:R2;R:R2;C:R2;');
        Observer.Expect('shown after walk', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure TD_RefillFewer_WithCurrRecord_25To3()
    begin
        Log.Reset();
        TdRunCur(25, 1, 3);
        Observer.Expect('before', 'R1');
        Observer.Expect('action log', 'R:R1;R:R1;R:R1;R:R2;R:R3;R:R1;R:R1;C:R1;');
        Observer.Expect('shown after action', 'R1');
        Observer.Expect('rows', 'R1 R2 R3');
        Observer.Expect('walk log', 'R:R2;R:R2;C:R2;R:R3;R:R3;C:R3;');
        Observer.Expect('shown after walk', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure TD_RefillFewer_WithCurrRecord_3To0()
    begin
        Log.Reset();
        TdRunCur(3, 1, 0);
        Observer.Expect('before', 'R1');
        Observer.Expect('action log', 'R:R1;C:;');
        Observer.Expect('shown after action', '');
        Observer.Expect('rows', '');
        Observer.Expect('walk log', '');
        Observer.Expect('shown after walk', '');
        Observer.Verify();
    end;

    [Test]
    procedure TD_RefillFewer_WithCurrRecord_25To0()
    begin
        Log.Reset();
        TdRunCur(25, 1, 0);
        Observer.Expect('before', 'R1');
        Observer.Expect('action log', 'R:R1;C:;');
        Observer.Expect('shown after action', '');
        Observer.Expect('rows', '');
        Observer.Expect('walk log', '');
        Observer.Expect('shown after walk', '');
        Observer.Verify();
    end;

    [Test]
    procedure TD_RefillFewer_WithCurrRecord_25To2_FromRow23()
    begin
        Log.Reset();
        TdRunCur(25, 23, 2);
        Observer.Expect('before', 'R23');
        Observer.Expect('action log', 'R:R23;R:R1;R:R1;R:R2;R:R1;R:R1;C:R1;');
        Observer.Expect('shown after action', 'R1');
        Observer.Expect('rows', 'R1 R2');
        Observer.Expect('walk log', 'R:R2;R:R2;C:R2;');
        Observer.Expect('shown after walk', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure TD_RefillFewer_WithCurrRecord_3To2_FromRow3()
    begin
        Log.Reset();
        TdRunCur(3, 3, 2);
        Observer.Expect('before', 'R3');
        Observer.Expect('action log', 'R:R3;R:R1;R:R1;R:R2;R:R1;R:R1;C:R1;');
        Observer.Expect('shown after action', 'R1');
        Observer.Expect('rows', 'R1 R2');
        Observer.Expect('walk log', 'R:R2;R:R2;C:R2;');
        Observer.Expect('shown after walk', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure TD_RefillFewer_NoCurrRecord_3To2()
    begin
        Log.Reset();
        TdRunNoCur(3, 1, 2);
        Observer.Expect('before', 'R1');
        Observer.Expect('action log', 'R:R1;R:R1;R:R1;R:R2;R:R1;');
        Observer.Expect('shown after action', 'R1');
        Observer.Expect('rows', 'R1 R2');
        Observer.Expect('walk log', '');
        Observer.Expect('shown after walk', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure TD_RefillFewer_NoCurrRecord_25To2()
    begin
        Log.Reset();
        TdRunNoCur(25, 1, 2);
        Observer.Expect('before', 'R1');
        Observer.Expect('action log', 'R:R1;R:R1;R:R1;R:R2;R:R1;');
        Observer.Expect('shown after action', 'R1');
        Observer.Expect('rows', 'R1 R2');
        Observer.Expect('walk log', '');
        Observer.Expect('shown after walk', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure TD_RefillFewer_NoCurrRecord_25To3()
    begin
        Log.Reset();
        TdRunNoCur(25, 1, 3);
        Observer.Expect('before', 'R1');
        Observer.Expect('action log', 'R:R1;R:R1;R:R1;R:R2;R:R3;R:R1;');
        Observer.Expect('shown after action', 'R1');
        Observer.Expect('rows', 'R1 R2 R3');
        Observer.Expect('walk log', '');
        Observer.Expect('shown after walk', 'R3');
        Observer.Verify();
    end;

    [Test]
    procedure TD_RefillFewer_NoCurrRecord_3To0()
    begin
        Log.Reset();
        TdRunNoCur(3, 1, 0);
        Observer.Expect('before', 'R1');
        Observer.Expect('action log', 'R:R1;');
        Observer.Expect('shown after action', '');
        Observer.Expect('rows', '');
        Observer.Expect('walk log', '');
        Observer.Expect('shown after walk', '');
        Observer.Verify();
    end;

    [Test]
    procedure TD_RefillFewer_NoCurrRecord_25To0()
    begin
        Log.Reset();
        TdRunNoCur(25, 1, 0);
        Observer.Expect('before', 'R1');
        Observer.Expect('action log', 'R:R1;');
        Observer.Expect('shown after action', '');
        Observer.Expect('rows', '');
        Observer.Expect('walk log', '');
        Observer.Expect('shown after walk', '');
        Observer.Verify();
    end;

    [Test]
    procedure TD_RefillFewer_NoCurrRecord_25To2_FromRow23()
    begin
        Log.Reset();
        TdRunNoCur(25, 23, 2);
        Observer.Expect('before', 'R23');
        Observer.Expect('action log', 'R:R23;R:R23;R:R1;R:R1;R:R2;R:R1;');
        Observer.Expect('shown after action', 'R1');
        Observer.Expect('rows', 'R1 R2');
        Observer.Expect('walk log', '');
        Observer.Expect('shown after walk', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure TD_RefillFewer_NoCurrRecord_3To2_FromRow3()
    begin
        Log.Reset();
        TdRunNoCur(3, 3, 2);
        Observer.Expect('before', 'R3');
        Observer.Expect('action log', 'R:R3;R:R3;R:R1;R:R1;R:R2;R:R1;');
        Observer.Expect('shown after action', 'R1');
        Observer.Expect('rows', 'R1 R2');
        Observer.Expect('walk log', '');
        Observer.Expect('shown after walk', 'R2');
        Observer.Verify();
    end;

    [Test]
    procedure TD_RefillMany_WithCurrRecord_3To25()
    begin
        Log.Reset();
        TdShortLog := true;
        TdRunCur(3, 1, 25);
        Observer.Expect('before', 'R1');
        Observer.Expect('action log', 'R:R1;R:R1;R:R1;R:R2;R:R3;R:R4;R:R5;R:R6;R:R7;R:R8;R:R9;R:R10;R:R11;R:R12;R:R13;R:R14;R:R15;R:R16;R:R17;R:R18;R:R19;R:R20;R:R1;R:R1;C:R1;');
        Observer.Expect('shown after action', 'R1');
        Observer.Expect('rows', 'R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R21 R22 R23 R24 R25');
        Observer.Expect('walk log length', '444');
        Observer.Expect('shown after walk', 'R25');
        Observer.Verify();
    end;

    [Test]
    procedure TD_RefillMany_WithCurrRecord_25To22()
    begin
        Log.Reset();
        TdShortLog := true;
        TdRunCur(25, 1, 22);
        Observer.Expect('before', 'R1');
        Observer.Expect('action log', 'R:R1;R:R1;R:R1;R:R2;R:R3;R:R4;R:R5;R:R6;R:R7;R:R8;R:R9;R:R10;R:R11;R:R12;R:R13;R:R14;R:R15;R:R16;R:R17;R:R18;R:R19;R:R20;R:R1;R:R1;C:R1;');
        Observer.Expect('shown after action', 'R1');
        Observer.Expect('rows', 'R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R21 R22');
        Observer.Expect('walk log length', '372');
        Observer.Expect('shown after walk', 'R22');
        Observer.Verify();
    end;

    [Test]
    procedure TD_RefillMany_WithCurrRecord_30To21_FromRow25()
    begin
        Log.Reset();
        TdShortLog := true;
        TdRunCur(30, 25, 21);
        Observer.Expect('before', 'R25');
        Observer.Expect('action log', 'R:R25;R:R1;R:R1;R:R2;R:R3;R:R4;R:R5;R:R6;R:R7;R:R8;R:R9;R:R10;R:R11;R:R12;R:R13;R:R14;R:R15;R:R16;R:R17;R:R18;R:R19;R:R20;R:R1;R:R1;C:R1;');
        Observer.Expect('shown after action', 'R1');
        Observer.Expect('rows', 'R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R21');
        Observer.Expect('walk log length', '348');
        Observer.Expect('shown after walk', 'R21');
        Observer.Verify();
    end;

    [Test]
    procedure TD_RefillMany_NoCurrRecord_3To25()
    begin
        Log.Reset();
        TdShortLog := true;
        TdRunNoCur(3, 1, 25);
        Observer.Expect('before', 'R1');
        Observer.Expect('action log', 'R:R1;R:R1;R:R1;R:R2;R:R3;R:R4;R:R5;R:R6;R:R7;R:R8;R:R9;R:R10;R:R11;R:R12;R:R13;R:R14;R:R15;R:R16;R:R17;R:R18;R:R19;R:R20;R:R1;');
        Observer.Expect('shown after action', 'R1');
        Observer.Expect('rows', 'R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R21 R22 R23 R24 R25');
        Observer.Expect('walk log length', '42');
        Observer.Expect('shown after walk', 'R25');
        Observer.Verify();
    end;

    [Test]
    procedure TD_RefillMany_NoCurrRecord_25To22()
    begin
        Log.Reset();
        TdShortLog := true;
        TdRunNoCur(25, 1, 22);
        Observer.Expect('before', 'R1');
        Observer.Expect('action log', 'R:R1;R:R1;R:R1;R:R2;R:R3;R:R4;R:R5;R:R6;R:R7;R:R8;R:R9;R:R10;R:R11;R:R12;R:R13;R:R14;R:R15;R:R16;R:R17;R:R18;R:R19;R:R20;R:R1;');
        Observer.Expect('shown after action', 'R1');
        Observer.Expect('rows', 'R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R21 R22');
        Observer.Expect('walk log length', '24');
        Observer.Expect('shown after walk', 'R22');
        Observer.Verify();
    end;

    [Test]
    procedure TD_RefillMany_NoCurrRecord_30To21_FromRow25()
    begin
        Log.Reset();
        TdShortLog := true;
        TdRunNoCur(30, 25, 21);
        Observer.Expect('before', 'R25');
        Observer.Expect('action log', 'R:R25;R:R25;R:R1;R:R1;R:R2;R:R3;R:R4;R:R5;R:R6;R:R7;R:R8;R:R9;R:R10;R:R11;R:R12;R:R13;R:R14;R:R15;R:R16;R:R17;R:R18;R:R19;R:R20;R:R1;');
        Observer.Expect('shown after action', 'R1');
        Observer.Expect('rows', 'R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R21');
        Observer.Expect('walk log length', '18');
        Observer.Expect('shown after walk', 'R21');
        Observer.Verify();
    end;

    // CLAIM: 5 rows refilled to 4 read R1 three times, then each other new row once, then R1 again; the walk after it runs no trigger.
    [Test]
    procedure TD_RefillShrink_NoCurrRecord_5To4_ReadsEachNewRowThenTheFirst()
    begin
        Log.Reset();
        TdShortLog := true;
        TdRunNoCur(5, 1, 4);
        Observer.Expect('before', 'R1');
        Observer.Expect('action log', 'R:R1;R:R1;R:R1;R:R2;R:R3;R:R4;R:R1;');
        Observer.Expect('shown after action', 'R1');
        Observer.Expect('rows', 'R1 R2 R3 R4');
        Observer.Expect('walk log length', '0');
        Observer.Expect('shown after walk', 'R4');
        Observer.Verify();
    end;

    // CLAIM: 10 rows refilled to 4 read R1 three times, then each other new row once, then R1 again; the walk after it runs no trigger.
    [Test]
    procedure TD_RefillShrink_NoCurrRecord_10To4_ReadsEachNewRowThenTheFirst()
    begin
        Log.Reset();
        TdShortLog := true;
        TdRunNoCur(10, 1, 4);
        Observer.Expect('before', 'R1');
        Observer.Expect('action log', 'R:R1;R:R1;R:R1;R:R2;R:R3;R:R4;R:R1;');
        Observer.Expect('shown after action', 'R1');
        Observer.Expect('rows', 'R1 R2 R3 R4');
        Observer.Expect('walk log length', '0');
        Observer.Expect('shown after walk', 'R4');
        Observer.Verify();
    end;

    // CLAIM: 10 rows refilled to 9 read R1 three times, then each other new row once, then R1 again; the walk after it runs no trigger.
    [Test]
    procedure TD_RefillShrink_NoCurrRecord_10To9_ReadsEachNewRowThenTheFirst()
    begin
        Log.Reset();
        TdShortLog := true;
        TdRunNoCur(10, 1, 9);
        Observer.Expect('before', 'R1');
        Observer.Expect('action log', 'R:R1;R:R1;R:R1;R:R2;R:R3;R:R4;R:R5;R:R6;R:R7;R:R8;R:R9;R:R1;');
        Observer.Expect('shown after action', 'R1');
        Observer.Expect('rows', 'R1 R2 R3 R4 R5 R6 R7 R8 R9');
        Observer.Expect('walk log length', '0');
        Observer.Expect('shown after walk', 'R9');
        Observer.Verify();
    end;

    // CLAIM: 25 rows refilled to 4 read R1 three times, then each other new row once, then R1 again; the walk after it runs no trigger.
    [Test]
    procedure TD_RefillShrink_NoCurrRecord_25To4_ReadsEachNewRowThenTheFirst()
    begin
        Log.Reset();
        TdShortLog := true;
        TdRunNoCur(25, 1, 4);
        Observer.Expect('before', 'R1');
        Observer.Expect('action log', 'R:R1;R:R1;R:R1;R:R2;R:R3;R:R4;R:R1;');
        Observer.Expect('shown after action', 'R1');
        Observer.Expect('rows', 'R1 R2 R3 R4');
        Observer.Expect('walk log length', '0');
        Observer.Expect('shown after walk', 'R4');
        Observer.Verify();
    end;

    // CLAIM: 25 rows refilled to 10 read R1 three times, then each other new row once, then R1 again; the walk after it runs no trigger.
    [Test]
    procedure TD_RefillShrink_NoCurrRecord_25To10_ReadsEachNewRowThenTheFirst()
    begin
        Log.Reset();
        TdShortLog := true;
        TdRunNoCur(25, 1, 10);
        Observer.Expect('before', 'R1');
        Observer.Expect('action log', 'R:R1;R:R1;R:R1;R:R2;R:R3;R:R4;R:R5;R:R6;R:R7;R:R8;R:R9;R:R10;R:R1;');
        Observer.Expect('shown after action', 'R1');
        Observer.Expect('rows', 'R1 R2 R3 R4 R5 R6 R7 R8 R9 R10');
        Observer.Expect('walk log length', '0');
        Observer.Expect('shown after walk', 'R10');
        Observer.Verify();
    end;

    // CLAIM: 25 rows refilled to 19 read R1 three times, then each other new row once, then R1 again; the walk after it runs no trigger.
    [Test]
    procedure TD_RefillShrink_NoCurrRecord_25To19_ReadsEachNewRowThenTheFirst()
    begin
        Log.Reset();
        TdShortLog := true;
        TdRunNoCur(25, 1, 19);
        Observer.Expect('before', 'R1');
        Observer.Expect('action log', 'R:R1;R:R1;R:R1;R:R2;R:R3;R:R4;R:R5;R:R6;R:R7;R:R8;R:R9;R:R10;R:R11;R:R12;R:R13;R:R14;R:R15;R:R16;R:R17;R:R18;R:R19;R:R1;');
        Observer.Expect('shown after action', 'R1');
        Observer.Expect('rows', 'R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19');
        Observer.Expect('walk log length', '0');
        Observer.Expect('shown after walk', 'R19');
        Observer.Verify();
    end;

    // CLAIM: 25 rows refilled to 20 read R1 three times, then each other new row once, then R1 again; the walk after it runs no trigger.
    [Test]
    procedure TD_RefillShrink_NoCurrRecord_25To20_ReadsEachNewRowThenTheFirst()
    begin
        Log.Reset();
        TdShortLog := true;
        TdRunNoCur(25, 1, 20);
        Observer.Expect('before', 'R1');
        Observer.Expect('action log', 'R:R1;R:R1;R:R1;R:R2;R:R3;R:R4;R:R5;R:R6;R:R7;R:R8;R:R9;R:R10;R:R11;R:R12;R:R13;R:R14;R:R15;R:R16;R:R17;R:R18;R:R19;R:R20;R:R1;');
        Observer.Expect('shown after action', 'R1');
        Observer.Expect('rows', 'R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20');
        Observer.Expect('walk log length', '0');
        Observer.Expect('shown after walk', 'R20');
        Observer.Verify();
    end;

    // ---- Writer Y34, al-runner issue 6550 (follow-up to 5779): the same filter OnValidate refill (Reset, DeleteAll, insert numbered from 1,
    // FindFirst) on a collapsed tree Worksheet (ShowAsTree, TreeInitialState = CollapseAll, IndentationColumn Rec.Indent). Group letters:
    // upper case = a root row X with children X-1 and X-2, lower case = a root row without children, '*' = a child row *-1 with no root
    // before it. The Name control shows a page variable set in OnAfterGetRecord; Rec Name shows the field. Log: R:<name> = OnAfterGetRecord,
    // C:<name> = OnAfterGetCurrRecord. Pages at the end of this file.

    local procedure Y34Open(var Ws: TestPage "LT Y34 Refill Tree"; Groups: Text[10]; EndOnLast: Boolean)
    var
        WsPage: Page "LT Y34 Refill Tree";
    begin
        Log.Reset();
        Ws.Trap();
        WsPage.SetGroups(Groups, EndOnLast);
        WsPage.Run();
    end;

    // The rows First and Next reach: the Name control (page variable), with the Rec Name control in brackets when it differs.
    local procedure Y34Walk(var Ws: TestPage "LT Y34 Refill Tree") Rows: Text
    begin
        if Ws.First() then
            repeat
                if Rows <> '' then
                    Rows += ' ';
                Rows += Y34Row(Ws);
            until not Ws.Next();
    end;

    local procedure Y34Row(var Ws: TestPage "LT Y34 Refill Tree"): Text
    begin
        if Ws.RowName.Value() = Ws.RecName.Value() then
            exit(Ws.RowName.Value());
        exit(Ws.RowName.Value() + '(' + Ws.RecName.Value() + ')');
    end;

    // Refills with NewGroups and observes the log and current row of the validate, then the walk.
    local procedure Y34Refill(var Ws: TestPage "LT Y34 Refill Tree"; NewGroups: Text[10])
    begin
        Observer.Observe('before', Y34Row(Ws));
        Log.Take();
        Ws.GroupFilterField.SetValue(NewGroups);
        Observer.Observe('validate log', Log.Take());
        Observer.Observe('shown after validate', Y34Row(Ws));
        if Ws.RecName.Value() <> '' then
            Observer.Observe('expanded after validate', Format(Ws.IsExpanded()));
        Observer.Observe('rows', Y34Walk(Ws));
        Observer.Observe('walk log', Log.Take());
        Observer.Observe('shown after walk', Y34Row(Ws));
    end;

    [Test]
    procedure Y34_Tree_Fewer_AB_To_B()
    var
        Ws: TestPage "LT Y34 Refill Tree";
    begin
        Log.Reset();
        Y34Open(Ws, 'AB', false);
        Observer.Observe('open log', Log.Take());
        Y34Refill(Ws, 'B');
        Ws.Close();
        Observer.Expect('open log', 'R:A;R:A-1;R:A-2;R:B;R:B-1;R:B-2;R:A;R:A;C:A;');
        Observer.Expect('before', 'A');
        Observer.Expect('validate log', 'R:B;R:B-1;R:B-2;R:B;R:B;C:B;');
        Observer.Expect('shown after validate', 'B');
        Observer.Expect('expanded after validate', 'No');
        Observer.Expect('rows', 'B');
        Observer.Expect('walk log', '');
        Observer.Expect('shown after walk', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure Y34_Tree_Fewer_FromSecondRoot_AB_To_A()
    var
        Ws: TestPage "LT Y34 Refill Tree";
    begin
        Log.Reset();
        Y34Open(Ws, 'AB', false);
        Ws.First();
        Ws.Next();
        Y34Refill(Ws, 'A');
        Ws.Close();
        Observer.Expect('before', 'B');
        Observer.Expect('validate log', 'R:A;R:A-1;R:A-2;R:A;R:A;C:A;');
        Observer.Expect('shown after validate', 'A');
        Observer.Expect('expanded after validate', 'No');
        Observer.Expect('rows', 'A');
        Observer.Expect('walk log', '');
        Observer.Expect('shown after walk', 'A');
        Observer.Verify();
    end;

    [Test]
    procedure Y34_Tree_SameKeys_D_To_AB()
    var
        Ws: TestPage "LT Y34 Refill Tree";
    begin
        Log.Reset();
        Y34Open(Ws, 'D', false);
        Y34Refill(Ws, 'AB');
        Ws.Close();
        Observer.Expect('before', 'D');
        Observer.Expect('validate log', 'R:A;R:A-1;R:A-2;R:B;R:B-1;R:B-2;R:A;R:A;C:A;');
        Observer.Expect('shown after validate', 'A');
        Observer.Expect('expanded after validate', 'No');
        Observer.Expect('rows', 'A B');
        Observer.Expect('walk log', 'R:B;R:B;C:B;');
        Observer.Expect('shown after walk', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure Y34_Tree_SameKeys_AB_To_CD_FromSecondRoot()
    var
        Ws: TestPage "LT Y34 Refill Tree";
    begin
        Log.Reset();
        Y34Open(Ws, 'AB', false);
        Ws.First();
        Ws.Next();
        Y34Refill(Ws, 'CD');
        Ws.Close();
        Observer.Expect('before', 'B');
        Observer.Expect('validate log', 'R:D;R:D;R:D-1;R:D-2;R:D;R:C-2;R:C-1;R:C;R:D;R:D;C:D;');
        Observer.Expect('shown after validate', 'D');
        Observer.Expect('expanded after validate', 'No');
        Observer.Expect('rows', 'C D');
        Observer.Expect('walk log', 'R:C;R:C;C:C;R:D;R:D;C:D;');
        Observer.Expect('shown after walk', 'D');
        Observer.Verify();
    end;

    [Test]
    procedure Y34_Tree_More_A_To_ABC()
    var
        Ws: TestPage "LT Y34 Refill Tree";
    begin
        Log.Reset();
        Y34Open(Ws, 'A', false);
        Y34Refill(Ws, 'ABC');
        Ws.Close();
        Observer.Expect('before', 'A');
        Observer.Expect('validate log', 'R:A;R:A-1;R:A-2;R:B;R:B-1;R:B-2;R:C;R:C-1;R:C-2;R:A;R:A;C:A;');
        Observer.Expect('shown after validate', 'A');
        Observer.Expect('expanded after validate', 'No');
        Observer.Expect('rows', 'A B C');
        Observer.Expect('walk log', 'R:B;R:B;C:B;R:C;R:C;C:C;');
        Observer.Expect('shown after walk', 'C');
        Observer.Verify();
    end;

    [Test]
    procedure Y34_Tree_ChildrenUnderOneRoot_AB_To_aBc()
    var
        Ws: TestPage "LT Y34 Refill Tree";
    begin
        Log.Reset();
        Y34Open(Ws, 'AB', false);
        Y34Refill(Ws, 'aBc');
        Ws.Close();
        Observer.Expect('before', 'A');
        Observer.Expect('validate log', 'R:a;R:B;R:B-1;R:B-2;R:c;R:a;R:a;C:a;');
        Observer.Expect('shown after validate', 'a');
        Observer.Expect('expanded after validate', 'No');
        Observer.Expect('rows', 'a B c');
        Observer.Expect('walk log', 'R:B;R:B;C:B;R:c;R:c;C:c;');
        Observer.Expect('shown after walk', 'c');
        Observer.Verify();
    end;

    [Test]
    procedure Y34_Tree_ChildWithoutRoot_A_To_StarB()
    var
        Ws: TestPage "LT Y34 Refill Tree";
    begin
        Log.Reset();
        Y34Open(Ws, 'A', false);
        Y34Refill(Ws, '*B');
        Ws.Close();
        Observer.Expect('before', 'A');
        Observer.Expect('validate log', 'R:*-1;R:B;R:B-1;R:B-2;R:*-1;R:*-1;C:*-1;');
        Observer.Expect('shown after validate', '*-1');
        Observer.Expect('expanded after validate', 'No');
        Observer.Expect('rows', '*-1 B');
        Observer.Expect('walk log', 'R:B;R:B;C:B;');
        Observer.Expect('shown after walk', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure Y34_Tree_ExpandedBefore_AB_To_B()
    var
        Ws: TestPage "LT Y34 Refill Tree";
    begin
        Log.Reset();
        Y34Open(Ws, 'AB', false);
        Ws.First();
        Ws.Expand(true);
        Observer.Observe('rows before', Y34Walk(Ws));
        Ws.First();
        Y34Refill(Ws, 'B');
        Ws.Close();
        Observer.Expect('rows before', 'A A-1 A-2 B');
        Observer.Expect('before', 'A');
        Observer.Expect('validate log', 'R:B;R:B-1;R:B-2;R:B;R:B;C:B;');
        Observer.Expect('shown after validate', 'B');
        Observer.Expect('expanded after validate', 'Yes');
        Observer.Expect('rows', 'B B-1 B-2');
        Observer.Expect('walk log', 'R:B-1;R:B-1;C:B-1;R:B-2;R:B-2;C:B-2;');
        Observer.Expect('shown after walk', 'B-2');
        Observer.Verify();
    end;

    [Test]
    procedure Y34_Tree_ExpandedBefore_AB_To_CD()
    var
        Ws: TestPage "LT Y34 Refill Tree";
    begin
        Log.Reset();
        Y34Open(Ws, 'AB', false);
        Ws.First();
        Ws.Next();
        Ws.Expand(true);
        Observer.Observe('rows before', Y34Walk(Ws));
        Ws.Last();
        Y34Refill(Ws, 'CD');
        Ws.Close();
        Observer.Expect('rows before', 'A B B-1 B-2');
        Observer.Expect('before', 'B-2');
        Observer.Expect('validate log', 'R:D-2;R:D-2;R:D-1;R:D;R:C-2;R:C-1;R:C;R:D-2;R:D-2;C:D-2;');
        Observer.Expect('shown after validate', 'D-2');
        Observer.Expect('expanded after validate', 'No');
        Observer.Expect('rows', 'C D D-1 D-2');
        Observer.Expect('walk log', 'R:C;R:C;C:C;R:D;R:D;C:D;R:D-1;R:D-1;C:D-1;R:D-2;R:D-2;C:D-2;');
        Observer.Expect('shown after walk', 'D-2');
        Observer.Verify();
    end;

    [Test]
    procedure Y34_Tree_EndOnLastRow_A_To_AB()
    var
        Ws: TestPage "LT Y34 Refill Tree";
    begin
        Log.Reset();
        Y34Open(Ws, 'A', true);
        Observer.Observe('open log', Log.Take());
        Y34Refill(Ws, 'AB');
        Ws.Close();
        Observer.Expect('open log', 'R:A-2;R:A-1;R:A;R:A-2;R:A-2;C:A-2;');
        Observer.Expect('before', 'A-2');
        Observer.Expect('validate log', 'R:A-2;R:A-2;R:B;R:B-1;R:B-2;R:A-2;R:A-1;R:A;R:A-2;R:A-2;C:A-2;');
        Observer.Expect('shown after validate', 'A-2');
        Observer.Expect('expanded after validate', 'No');
        Observer.Expect('rows', 'A A-1 A-2 B');
        Observer.Expect('walk log', 'R:A;R:A;C:A;R:A-1;R:A-1;C:A-1;R:A-2;R:A-2;C:A-2;R:B;R:B;C:B;');
        Observer.Expect('shown after walk', 'B');
        Observer.Verify();
    end;

    [Test]
    procedure Y34_Tree_ToEmpty_AB()
    var
        Ws: TestPage "LT Y34 Refill Tree";
    begin
        Log.Reset();
        Y34Open(Ws, 'AB', false);
        Y34Refill(Ws, '');
        Ws.Close();
        Observer.Expect('before', 'A');
        Observer.Expect('validate log', 'C:;');
        Observer.Expect('shown after validate', '');
        Observer.Expect('rows', '');
        Observer.Expect('walk log', '');
        Observer.Expect('shown after walk', '');
        Observer.Verify();
    end;

    [Test]
    procedure Y34_Tree_ExpandAfterRefill_D_To_AB()
    var
        Ws: TestPage "LT Y34 Refill Tree";
    begin
        Log.Reset();
        Y34Open(Ws, 'D', false);
        Ws.GroupFilterField.SetValue('AB');
        Ws.First();
        Log.Take();
        Ws.Expand(true);
        Observer.Observe('expand log', Log.Take());
        Observer.Observe('expanded', Format(Ws.IsExpanded()));
        Observer.Observe('rows', Y34Walk(Ws));
        Ws.Close();
        Observer.Expect('expand log', '');
        Observer.Expect('expanded', 'Yes');
        Observer.Expect('rows', 'A A-1 A-2 B');
        Observer.Verify();
    end;

    [Test]
    procedure Y34_Tree_KeptKeyIsChild_AB_To_aBc_FromSecondRoot()
    var
        Ws: TestPage "LT Y34 Refill Tree";
    begin
        Log.Reset();
        // The client stands on key 4 (root B); after the refill key 4 is the child row B-2.
        Y34Open(Ws, 'AB', false);
        Ws.First();
        Ws.Next();
        Y34Refill(Ws, 'aBc');
        Ws.Close();
        Observer.Expect('before', 'B');
        Observer.Expect('validate log', 'R:B-2;R:B-2;R:c;R:B-2;R:B-1;R:B;R:a;R:B-2;R:B-2;C:B-2;');
        Observer.Expect('shown after validate', 'B-2');
        Observer.Expect('expanded after validate', 'No');
        Observer.Expect('rows', 'a B B-1 B-2 c');
        Observer.Expect('walk log', 'R:a;R:a;C:a;R:B;R:B;C:B;R:B-1;R:B-1;C:B-1;R:B-2;R:B-2;C:B-2;R:c;R:c;C:c;');
        Observer.Expect('shown after walk', 'c');
        Observer.Verify();
    end;

    [Test]
    procedure Y34_Tree_ExpandedKeyIsLeaf_AB_To_aB()
    var
        Ws: TestPage "LT Y34 Refill Tree";
    begin
        Log.Reset();
        // Root A (key 1) is expanded; after the refill key 1 is the root a without children.
        Y34Open(Ws, 'AB', false);
        Ws.First();
        Ws.Expand(true);
        Ws.First();
        Y34Refill(Ws, 'aB');
        Ws.Close();
        Observer.Expect('before', 'A');
        Observer.Expect('validate log', 'R:a;R:B;R:B-1;R:B-2;R:a;R:a;C:a;');
        Observer.Expect('shown after validate', 'a');
        Observer.Expect('expanded after validate', 'Yes');
        Observer.Expect('rows', 'a B');
        Observer.Expect('walk log', 'R:B;R:B;C:B;');
        Observer.Expect('shown after walk', 'B');
        Observer.Verify();
    end;
}

page 89437 "LT SH Refill Fewer Cur"
{
    PageType = Worksheet;
    SourceTable = "LT RM Refill Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                Editable = false;
                field(Name; Rec.Name) { Caption = 'Name'; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefillToOne)
            {
                Caption = 'Refill To One Row';

                trigger OnAction()
                begin
                    Fill(1);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Fill(RowsAtOpen);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec.Name);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec.Name);
    end;

    var
        Log: Codeunit "SH Trace";
        RowsAtOpen: Integer;

    procedure SetRowsAtOpen(NewRows: Integer)
    begin
        RowsAtOpen := NewRows;
    end;

    local procedure Fill(RowCount: Integer)
    var
        RowNo: Integer;
    begin
        Rec.Reset();
        Rec.DeleteAll();
        for RowNo := 1 to RowCount do begin
            Rec.Init();
            Rec."Entry No." := RowNo;
            Rec."Group Code" := 'R';
            Rec.Name := StrSubstNo('R%1', RowNo);
            Rec.Insert();
        end;
        if Rec.FindFirst() then;
    end;
}

page 89438 "LT SH Refill Fewer NoCur"
{
    PageType = Worksheet;
    SourceTable = "LT RM Refill Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                Editable = false;
                field(Name; Rec.Name) { Caption = 'Name'; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefillToOne)
            {
                Caption = 'Refill To One Row';

                trigger OnAction()
                begin
                    Fill(1);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Fill(RowsAtOpen);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec.Name);
    end;

    var
        Log: Codeunit "SH Trace";
        RowsAtOpen: Integer;

    procedure SetRowsAtOpen(NewRows: Integer)
    begin
        RowsAtOpen := NewRows;
    end;

    local procedure Fill(RowCount: Integer)
    var
        RowNo: Integer;
    begin
        Rec.Reset();
        Rec.DeleteAll();
        for RowNo := 1 to RowCount do begin
            Rec.Init();
            Rec."Entry No." := RowNo;
            Rec."Group Code" := 'R';
            Rec.Name := StrSubstNo('R%1', RowNo);
            Rec.Insert();
        end;
        if Rec.FindFirst() then;
    end;
}

page 89810 "LT TD Refill Cur"
{
    PageType = Worksheet;
    SourceTable = "LT RM Refill Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                Editable = false;
                field(Name; Rec.Name) { Caption = 'Name'; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefillTo)
            {
                Caption = 'Refill';

                trigger OnAction()
                begin
                    Fill(RefillCount);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Fill(RowsAtOpen);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec.Name);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec.Name);
    end;

    var
        Log: Codeunit "SH Trace";
        RowsAtOpen: Integer;
        RefillCount: Integer;

    procedure SetRows(NewRows: Integer; NewRefillTo: Integer)
    begin
        RowsAtOpen := NewRows;
        RefillCount := NewRefillTo;
    end;

    local procedure Fill(RowCount: Integer)
    var
        RowNo: Integer;
    begin
        Rec.Reset();
        Rec.DeleteAll();
        for RowNo := 1 to RowCount do begin
            Rec.Init();
            Rec."Entry No." := RowNo;
            Rec."Group Code" := 'R';
            Rec.Name := StrSubstNo('R%1', RowNo);
            Rec.Insert();
        end;
        if Rec.FindFirst() then;
    end;
}

page 89811 "LT TD Refill NoCur"
{
    PageType = Worksheet;
    SourceTable = "LT RM Refill Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                Editable = false;
                field(Name; Rec.Name) { Caption = 'Name'; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RefillTo)
            {
                Caption = 'Refill';

                trigger OnAction()
                begin
                    Fill(RefillCount);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Fill(RowsAtOpen);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec.Name);
    end;

    var
        Log: Codeunit "SH Trace";
        RowsAtOpen: Integer;
        RefillCount: Integer;

    procedure SetRows(NewRows: Integer; NewRefillTo: Integer)
    begin
        RowsAtOpen := NewRows;
        RefillCount := NewRefillTo;
    end;

    local procedure Fill(RowCount: Integer)
    var
        RowNo: Integer;
    begin
        Rec.Reset();
        Rec.DeleteAll();
        for RowNo := 1 to RowCount do begin
            Rec.Init();
            Rec."Entry No." := RowNo;
            Rec."Group Code" := 'R';
            Rec.Name := StrSubstNo('R%1', RowNo);
            Rec.Insert();
        end;
        if Rec.FindFirst() then;
    end;
}

// ---- Writer Y34 objects (al-runner issue 6550): a collapsed tree Worksheet over a temporary source that a filter field refills.

page 92561 "LT Y34 Refill Tree"
{
    PageType = Worksheet;
    SourceTable = "LT Y28 Tree Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                field(GroupFilterField; GroupFilter)
                {
                    Caption = 'Group Filter';

                    trigger OnValidate()
                    begin
                        Fill();
                    end;
                }
            }
            repeater(Rows)
            {
                Editable = false;
                IndentationColumn = Rec.Indent;
                IndentationControls = RowName;
                ShowAsTree = true;
                TreeInitialState = CollapseAll;
                field(RowName; NameText) { Caption = 'Name'; }
                field(RecName; Rec.Name) { Caption = 'Rec Name'; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Fill();
    end;

    trigger OnAfterGetRecord()
    begin
        NameText := Rec.Name;
        Log.Add('R:' + Rec.Name);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        IsChild := Rec.Indent > 0;
        Log.Add('C:' + Rec.Name);
    end;

    var
        Log: Codeunit "SH Trace";
        GroupFilter: Text[10];
        NameText: Text;
        IsChild: Boolean;
        EndOnLast: Boolean;

    procedure SetGroups(NewGroups: Text[10]; NewEndOnLast: Boolean)
    begin
        GroupFilter := NewGroups;
        EndOnLast := NewEndOnLast;
    end;

    // Empties Rec and fills it again from GroupFilter, numbered from 1 (letters: see the Y34 tests).
    local procedure Fill()
    var
        Letter: Text[1];
        i: Integer;
        NextId: Integer;
    begin
        Rec.Reset();
        Rec.DeleteAll();
        for i := 1 to StrLen(GroupFilter) do begin
            Letter := CopyStr(GroupFilter, i, 1);
            case true of
                Letter = '*':
                    InsertRow(NextId, '*-1', 1);
                Letter = UpperCase(Letter):
                    begin
                        InsertRow(NextId, Letter, 0);
                        InsertRow(NextId, Letter + '-1', 1);
                        InsertRow(NextId, Letter + '-2', 1);
                    end;
                else
                    InsertRow(NextId, Letter, 0);
            end;
        end;
        if EndOnLast then begin
            if Rec.FindLast() then;
        end else
            if Rec.FindFirst() then;
    end;

    local procedure InsertRow(var NextId: Integer; NewName: Text[30]; NewIndent: Integer)
    begin
        NextId += 1;
        Rec.Init();
        Rec.Id := NextId;
        Rec.Name := NewName;
        Rec.Indent := NewIndent;
        Rec.Insert();
    end;
}
