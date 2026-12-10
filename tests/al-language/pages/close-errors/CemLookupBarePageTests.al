// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-triggers
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); the CEM fixtures of CemFixtures.al and CemLookupPageCodeFixtures.al
// Area: errors and unhandled UI when a page closes, the lookup of a TableRelation field from the repeater of a List page when the lookup
//   page is a bare list: "CEM Codes N" has no trigger at all, no action and no variable (the shape of the Base App "Customer Lookup"), is
//   Editable = false and has a CardPageID. Its origin is a List ("CEM List Y", opened with OpenEdit) over a table with one row, Y1; the field
//   is blank, holds the middle of three related rows or holds a value that is no row; the related table has 0 to 4 rows. Handler modes:
//   0 returns, 1 OK.Invoke on the first row, 2 Cancel.Invoke, 3 Close(), 7 raises an Error, 11 picks the second row then OK, 12 picks the
//   second row then returns, 13 picks the second row then Close(), 14, 15 and 16 raise an Error after OK, Cancel and Close(), 21 picks the
//   first row then OK. Each test states its cell in the CLAIM line and asserts: 'returned' (written only when the call came back: the field
//   value, the log so far, the rows), 'closed' (the log and the rows after the List page was closed with Close() and the call came back),
//   'end|text' and 'end|code' (CEM_NO_ERROR when the call came back), 'log' (the triggers that ran in order; the bare page has none, so
//   only the triggers of the List page, 'M-listy' OnModifyRecord, 'I-listy' OnInsertRecord, 'Q-listy' OnQueryClosePage and 'C-listy'
//   OnClosePage, show) and 'rows' (read after the asserterror, so the last Commit() state). The cells of "CEM Codes D" (OnOpenPage,
//   OnAfterGetRecord, OnAfterGetCurrRecord, origin "CEM List X") are the held value with Cancel, Close() and a picked row.
// Facts: With no trigger on the lookup page nothing of it shows in the log; what BC did is told by the field and by the List page. Blank field:
//   OK on the first row (or GoToKey to the second row, then OK) puts that row's code in the field of the List page; the stored row stays as it was
//   until the List page is closed with Close(), then OnModifyRecord ('M-listy') runs once and the row stores the value. A handler that returns,
//   Cancel.Invoke or Close() leave the field blank and no 'M-listy' follows. The same for 2, 3 and 4 related rows. With no related row the handler
//   finds no OK action (TestActionNotFound), with one related row GoToKey to the second row raises TestRowNotFound. The field holds the middle
//   row: the page opens on it, so OK.Invoke keeps it and only a picked row then OK changes it; the field holds a value that is no row: OK on the
//   first row writes the first row, a return, Cancel.Invoke and Close() keep the value. OnQueryClosePage of the List page sees OK when the List
//   page itself is closed afterwards. A handler error, before any close or after OK.Invoke, Cancel.Invoke or Close(), ends the call with the
//   error text of the handler and the code TestWrapped:Dialog; the field then holds what OK.Invoke wrote (N1) or what it held. On a new row the
//   field gets the picked code (OK) and the row is stored (OnInsertRecord, 'I-listy') only when the List page closes; Cancel.Invoke runs
//   OnInsertRecord already before the call returns. Page D with the field holding D2: Cancel.Invoke adds 'R:D2; C:D2' before OnQueryClosePage,
//   Close() and a picked row then OK or Close() keep D2.
// local object: the bare lookup page must not carry any trigger (the shared "CEM Codes" logs OnQueryClosePage and OnClosePage)
// BC versions: 27, 28, 29
// File: Lookup of a TableRelation field from a List whose lookup page has no trigger (al-runner issue 10499).

table 99730 "CEM Row Y"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Ref; Code[10]) { TableRelation = "CEM Code N"; }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 99731 "CEM Code N"
{
    DataClassification = SystemMetadata;
    LookupPageId = "CEM Codes N";
    DrillDownPageId = "CEM Codes N";

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Description; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

page 99732 "CEM List Y"
{
    PageType = List;
    SourceTable = "CEM Row Y";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Ref; Rec.Ref) { ApplicationArea = All; }
            }
        }
    }

    var
        Cfg: Codeunit "CEM Cfg";

    trigger OnModifyRecord(): Boolean
    begin
        Cfg.ModRec('listy', Rec.Name + ' ' + Rec.Ref);
        exit(true);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Cfg.InsRec('listy', Rec.Name + ' ' + Rec.Ref);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Query('listy', CloseAction));
    end;

    trigger OnClosePage()
    begin
        Cfg.Closed('listy');
    end;
}

page 99733 "CEM Codes N"
{
    PageType = List;
    SourceTable = "CEM Code N";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;
    CardPageID = "CEM Code Card N";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Description; Rec.Description) { ApplicationArea = All; }
            }
        }
    }
}

page 99734 "CEM Code Card N"
{
    PageType = Card;
    SourceTable = "CEM Code N";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Description; Rec.Description) { ApplicationArea = All; }
        }
    }
}

codeunit 99735 "CEM Lookup Bare Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";

    // Rows: how many related rows N1.. exist; Held: the value the field holds before the lookup.
    local procedure SeedY(Rows: Integer; Held: Text; Mode: Integer)
    var
        RowY: Record "CEM Row Y";
        CodeN: Record "CEM Code N";
        i: Integer;
    begin
        Help.Setup('none', 'codesN', Mode);
        RowY.DeleteAll();
        CodeN.DeleteAll();
        RowY."Code" := 'Y1';
        RowY.Name := 'start';
        RowY.Ref := CopyStr(Held, 1, 10);
        RowY.Insert();
        for i := 1 to Rows do begin
            CodeN."Code" := 'N' + Format(i);
            CodeN.Insert();
        end;
        Commit();
    end;

    local procedure NamesY() Result: Text
    var
        RowY: Record "CEM Row Y";
    begin
        if RowY.FindSet() then
            repeat
                Result += RowY."Code" + '=' + RowY.Name;
                if RowY.Ref <> '' then
                    Result += ' Ref=' + RowY.Ref;
                Result += ' ';
            until RowY.Next() = 0;
        Result += '(' + Format(RowY.Count()) + ' rows)';
    end;

    [TryFunction]
    local procedure TryReadRef(var List: TestPage "CEM List Y"; var Result: Text)
    begin
        Result := List.Ref.Value();
    end;

    local procedure ObserveFieldAfter(var O: Codeunit "Probe Observer"; var List: TestPage "CEM List Y")
    var
        Value: Text;
    begin
        if TryReadRef(List, Value) then
            O.Observe('fieldAfter', Value)
        else
            O.ObserveError('fieldAfter');
    end;

    local procedure LookupBare(var O: Codeunit "Probe Observer"; Rows: Integer; Held: Text; Mode: Integer)
    var
        Row: Record "CEM Row Y";
        List: TestPage "CEM List Y";
    begin
        SeedY(Rows, Held, Mode);
        Row.Get('Y1');
        List.OpenEdit();
        List.GoToRecord(Row);
        asserterror begin
            List.Ref.Lookup();
            O.Observe('returned', 'value=' + List.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + NamesY());
            List.Close();
            O.Observe('closed', Cfg.Peek() + '| ' + NamesY());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', NamesY());
        Cfg.Quiet();
    end;

    local procedure LookupBareError(var O: Codeunit "Probe Observer"; Rows: Integer; Held: Text; Mode: Integer)
    var
        Row: Record "CEM Row Y";
        List: TestPage "CEM List Y";
    begin
        SeedY(Rows, Held, Mode);
        Row.Get('Y1');
        List.OpenEdit();
        List.GoToRecord(Row);
        asserterror begin
            List.Ref.Lookup();
            O.Observe('returned', 'value=' + List.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + NamesY());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', NamesY());
        ObserveFieldAfter(O, List);
        Cfg.Quiet();
    end;

    local procedure LookupDraft(var O: Codeunit "Probe Observer"; Rows: Integer; Mode: Integer)
    var
        List: TestPage "CEM List Y";
    begin
        SeedY(Rows, '', Mode);
        List.OpenEdit();
        List.New();
        List."Code".SetValue('Y9');
        asserterror begin
            List.Ref.Lookup();
            O.Observe('returned', 'value=' + List.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + NamesY());
            List.Close();
            O.Observe('closed', Cfg.Peek() + '| ' + NamesY());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', NamesY());
        Cfg.Quiet();
    end;

    local procedure SeedX(Mode: Integer; Held: Text)
    var
        RowX: Record "CEM Row X";
        CodeD: Record "CEM Code D";
        i: Integer;
    begin
        Help.Setup('none', 'codesD', Mode);
        RowX.DeleteAll();
        CodeD.DeleteAll();
        RowX."Code" := 'X1';
        RowX.Name := 'start';
        RowX.RefD := CopyStr(Held, 1, 10);
        RowX.Insert();
        for i := 1 to 3 do begin
            CodeD."Code" := 'D' + Format(i);
            CodeD.Insert();
        end;
        Commit();
    end;

    local procedure NamesX() Result: Text
    var
        RowX: Record "CEM Row X";
    begin
        if RowX.FindSet() then
            repeat
                Result += RowX."Code" + '=' + RowX.Name;
                if RowX.RefD <> '' then
                    Result += ' RefD=' + RowX.RefD;
                Result += ' ';
            until RowX.Next() = 0;
        Result += '(' + Format(RowX.Count()) + ' rows)';
    end;

    local procedure LookupPageD(var O: Codeunit "Probe Observer"; Mode: Integer; Held: Text)
    var
        Row: Record "CEM Row X";
        List: TestPage "CEM List X";
    begin
        SeedX(Mode, Held);
        Row.Get('X1');
        List.OpenEdit();
        List.GoToRecord(Row);
        asserterror begin
            List.RefD.Lookup();
            O.Observe('returned', 'value=' + List.RefD.Value() + ' | ' + Cfg.Peek() + '| ' + NamesX());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', NamesX());
        Cfg.Quiet();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 0 related rows, the field is blank, lookup handler returns without closing, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_Rows0HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 0, '', 0);
        O.Expect('returned', 'value= | | Y1=start (1 rows)');
        O.Expect('closed', 'Q-listy OK; C-listy; | Y1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 0 related rows, the field is blank, lookup handler OK.Invoke on the first row, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_Rows0HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 0, '', 1);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestActionNotFound');
        O.Expect('log', '');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 0 related rows, the field is blank, lookup handler picks the second row then OK, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_Rows0HandlerPicksSecondOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 0, '', 11);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestRowNotFound');
        O.Expect('log', '');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 0 related rows, the field is blank, lookup handler Cancel.Invoke, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_Rows0HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 0, '', 2);
        O.Expect('returned', 'value= | | Y1=start (1 rows)');
        O.Expect('closed', 'Q-listy OK; C-listy; | Y1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 0 related rows, the field is blank, lookup handler Close(), no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_Rows0HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 0, '', 3);
        O.Expect('returned', 'value= | | Y1=start (1 rows)');
        O.Expect('closed', 'Q-listy OK; C-listy; | Y1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 1 related rows, the field is blank, lookup handler returns without closing, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_Rows1HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 1, '', 0);
        O.Expect('returned', 'value= | | Y1=start (1 rows)');
        O.Expect('closed', 'Q-listy OK; C-listy; | Y1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 1 related rows, the field is blank, lookup handler OK.Invoke on the first row, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_Rows1HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 1, '', 1);
        O.Expect('returned', 'value=N1 | | Y1=start (1 rows)');
        O.Expect('closed', 'M-listy start N1; Q-listy OK; C-listy; | Y1=start Ref=N1 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'M-listy start N1; Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 1 related rows, the field is blank, lookup handler picks the second row then OK, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_Rows1HandlerPicksSecondOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 1, '', 11);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestRowNotFound');
        O.Expect('log', '');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 1 related rows, the field is blank, lookup handler Cancel.Invoke, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_Rows1HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 1, '', 2);
        O.Expect('returned', 'value= | | Y1=start (1 rows)');
        O.Expect('closed', 'Q-listy OK; C-listy; | Y1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 1 related rows, the field is blank, lookup handler Close(), no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_Rows1HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 1, '', 3);
        O.Expect('returned', 'value= | | Y1=start (1 rows)');
        O.Expect('closed', 'Q-listy OK; C-listy; | Y1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 2 related rows, the field is blank, lookup handler returns without closing, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_Rows2HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 2, '', 0);
        O.Expect('returned', 'value= | | Y1=start (1 rows)');
        O.Expect('closed', 'Q-listy OK; C-listy; | Y1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 2 related rows, the field is blank, lookup handler OK.Invoke on the first row, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_Rows2HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 2, '', 1);
        O.Expect('returned', 'value=N1 | | Y1=start (1 rows)');
        O.Expect('closed', 'M-listy start N1; Q-listy OK; C-listy; | Y1=start Ref=N1 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'M-listy start N1; Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 2 related rows, the field is blank, lookup handler picks the second row then OK, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_Rows2HandlerPicksSecondOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 2, '', 11);
        O.Expect('returned', 'value=N2 | | Y1=start (1 rows)');
        O.Expect('closed', 'M-listy start N2; Q-listy OK; C-listy; | Y1=start Ref=N2 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'M-listy start N2; Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 2 related rows, the field is blank, lookup handler Cancel.Invoke, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_Rows2HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 2, '', 2);
        O.Expect('returned', 'value= | | Y1=start (1 rows)');
        O.Expect('closed', 'Q-listy OK; C-listy; | Y1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 2 related rows, the field is blank, lookup handler Close(), no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_Rows2HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 2, '', 3);
        O.Expect('returned', 'value= | | Y1=start (1 rows)');
        O.Expect('closed', 'Q-listy OK; C-listy; | Y1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 3 related rows, the field is blank, lookup handler returns without closing, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_Rows3HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 3, '', 0);
        O.Expect('returned', 'value= | | Y1=start (1 rows)');
        O.Expect('closed', 'Q-listy OK; C-listy; | Y1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 3 related rows, the field is blank, lookup handler OK.Invoke on the first row, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_Rows3HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 3, '', 1);
        O.Expect('returned', 'value=N1 | | Y1=start (1 rows)');
        O.Expect('closed', 'M-listy start N1; Q-listy OK; C-listy; | Y1=start Ref=N1 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'M-listy start N1; Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 3 related rows, the field is blank, lookup handler picks the second row then OK, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_Rows3HandlerPicksSecondOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 3, '', 11);
        O.Expect('returned', 'value=N2 | | Y1=start (1 rows)');
        O.Expect('closed', 'M-listy start N2; Q-listy OK; C-listy; | Y1=start Ref=N2 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'M-listy start N2; Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 3 related rows, the field is blank, lookup handler Cancel.Invoke, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_Rows3HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 3, '', 2);
        O.Expect('returned', 'value= | | Y1=start (1 rows)');
        O.Expect('closed', 'Q-listy OK; C-listy; | Y1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 3 related rows, the field is blank, lookup handler Close(), no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_Rows3HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 3, '', 3);
        O.Expect('returned', 'value= | | Y1=start (1 rows)');
        O.Expect('closed', 'Q-listy OK; C-listy; | Y1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 4 related rows, the field is blank, lookup handler returns without closing, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_Rows4HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 4, '', 0);
        O.Expect('returned', 'value= | | Y1=start (1 rows)');
        O.Expect('closed', 'Q-listy OK; C-listy; | Y1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 4 related rows, the field is blank, lookup handler OK.Invoke on the first row, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_Rows4HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 4, '', 1);
        O.Expect('returned', 'value=N1 | | Y1=start (1 rows)');
        O.Expect('closed', 'M-listy start N1; Q-listy OK; C-listy; | Y1=start Ref=N1 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'M-listy start N1; Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 4 related rows, the field is blank, lookup handler picks the second row then OK, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_Rows4HandlerPicksSecondOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 4, '', 11);
        O.Expect('returned', 'value=N2 | | Y1=start (1 rows)');
        O.Expect('closed', 'M-listy start N2; Q-listy OK; C-listy; | Y1=start Ref=N2 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'M-listy start N2; Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 4 related rows, the field is blank, lookup handler Cancel.Invoke, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_Rows4HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 4, '', 2);
        O.Expect('returned', 'value= | | Y1=start (1 rows)');
        O.Expect('closed', 'Q-listy OK; C-listy; | Y1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 4 related rows, the field is blank, lookup handler Close(), no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_Rows4HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 4, '', 3);
        O.Expect('returned', 'value= | | Y1=start (1 rows)');
        O.Expect('closed', 'Q-listy OK; C-listy; | Y1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 3 related rows, the field is blank, lookup handler picks the second row then returns, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_Rows3HandlerPicksSecondReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 3, '', 12);
        O.Expect('returned', 'value= | | Y1=start (1 rows)');
        O.Expect('closed', 'Q-listy OK; C-listy; | Y1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 3 related rows, the field is blank, lookup handler picks the second row then Close(), no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_Rows3HandlerPicksSecondClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 3, '', 13);
        O.Expect('returned', 'value= | | Y1=start (1 rows)');
        O.Expect('closed', 'Q-listy OK; C-listy; | Y1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 3 related rows, the field is blank, lookup handler picks the first row then OK, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_Rows3HandlerPicksFirstOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 3, '', 21);
        O.Expect('returned', 'value=N1 | | Y1=start (1 rows)');
        O.Expect('closed', 'M-listy start N1; Q-listy OK; C-listy; | Y1=start Ref=N1 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'M-listy start N1; Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 3 related rows, the field holds the middle row, lookup handler returns without closing, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_HoldsMiddleRows3HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 3, 'N2', 0);
        O.Expect('returned', 'value=N2 | | Y1=start Ref=N2 (1 rows)');
        O.Expect('closed', 'Q-listy OK; C-listy; | Y1=start Ref=N2 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start Ref=N2 (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 3 related rows, the field holds the middle row, lookup handler OK.Invoke on the first row, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_HoldsMiddleRows3HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 3, 'N2', 1);
        O.Expect('returned', 'value=N2 | | Y1=start Ref=N2 (1 rows)');
        O.Expect('closed', 'Q-listy OK; C-listy; | Y1=start Ref=N2 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start Ref=N2 (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 3 related rows, the field holds the middle row, lookup handler Cancel.Invoke, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_HoldsMiddleRows3HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 3, 'N2', 2);
        O.Expect('returned', 'value=N2 | | Y1=start Ref=N2 (1 rows)');
        O.Expect('closed', 'Q-listy OK; C-listy; | Y1=start Ref=N2 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start Ref=N2 (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 3 related rows, the field holds the middle row, lookup handler Close(), no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_HoldsMiddleRows3HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 3, 'N2', 3);
        O.Expect('returned', 'value=N2 | | Y1=start Ref=N2 (1 rows)');
        O.Expect('closed', 'Q-listy OK; C-listy; | Y1=start Ref=N2 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start Ref=N2 (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 3 related rows, the field holds the middle row, lookup handler picks the second row then OK, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_HoldsMiddleRows3HandlerPicksSecondOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 3, 'N2', 11);
        O.Expect('returned', 'value=N2 | | Y1=start Ref=N2 (1 rows)');
        O.Expect('closed', 'Q-listy OK; C-listy; | Y1=start Ref=N2 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start Ref=N2 (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 3 related rows, the field holds a value that is no row, lookup handler returns without closing, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_HoldsNoRowRows3HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 3, 'N9', 0);
        O.Expect('returned', 'value=N9 | | Y1=start Ref=N9 (1 rows)');
        O.Expect('closed', 'Q-listy OK; C-listy; | Y1=start Ref=N9 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start Ref=N9 (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 3 related rows, the field holds a value that is no row, lookup handler OK.Invoke on the first row, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_HoldsNoRowRows3HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 3, 'N9', 1);
        O.Expect('returned', 'value=N1 | | Y1=start Ref=N9 (1 rows)');
        O.Expect('closed', 'M-listy start N1; Q-listy OK; C-listy; | Y1=start Ref=N1 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'M-listy start N1; Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start Ref=N9 (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 3 related rows, the field holds a value that is no row, lookup handler Cancel.Invoke, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_HoldsNoRowRows3HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 3, 'N9', 2);
        O.Expect('returned', 'value=N9 | | Y1=start Ref=N9 (1 rows)');
        O.Expect('closed', 'Q-listy OK; C-listy; | Y1=start Ref=N9 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start Ref=N9 (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 3 related rows, the field holds a value that is no row, lookup handler Close(), no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_HoldsNoRowRows3HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 3, 'N9', 3);
        O.Expect('returned', 'value=N9 | | Y1=start Ref=N9 (1 rows)');
        O.Expect('closed', 'Q-listy OK; C-listy; | Y1=start Ref=N9 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start Ref=N9 (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 3 related rows, the field holds a value that is no row, lookup handler picks the second row then OK, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_HoldsNoRowRows3HandlerPicksSecondOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 3, 'N9', 11);
        O.Expect('returned', 'value=N2 | | Y1=start Ref=N9 (1 rows)');
        O.Expect('closed', 'M-listy start N2; Q-listy OK; C-listy; | Y1=start Ref=N2 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'M-listy start N2; Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start Ref=N9 (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 3 related rows, the field holds the middle row, lookup handler picks the first row then OK, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_HoldsMiddleRows3HandlerPicksFirstOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBare(O, 3, 'N2', 21);
        O.Expect('returned', 'value=N1 | | Y1=start Ref=N2 (1 rows)');
        O.Expect('closed', 'M-listy start N1; Q-listy OK; C-listy; | Y1=start Ref=N1 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'M-listy start N1; Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start Ref=N2 (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 3 related rows, the field is blank, lookup handler raises Error before any close.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_Rows3HandlerError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBareError(O, 3, '', 7);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', '');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 3 related rows, the field is blank, lookup handler OK.Invoke then raises Error.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_Rows3HandlerOkThenError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBareError(O, 3, '', 14);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', '');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Expect('fieldAfter', 'N1');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 3 related rows, the field is blank, lookup handler Cancel.Invoke then raises Error.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_Rows3HandlerCancelThenError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBareError(O, 3, '', 15);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', '');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 3 related rows, the field is blank, lookup handler Close() then raises Error.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_Rows3HandlerCloseThenError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBareError(O, 3, '', 16);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', '');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 3 related rows, the field holds the middle row, lookup handler raises Error before any close.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_HoldsMiddleRows3HandlerError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBareError(O, 3, 'N2', 7);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', '');
        O.Expect('rows', 'Y1=start Ref=N2 (1 rows)');
        O.Expect('fieldAfter', 'N2');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 3 related rows, the field holds the middle row, lookup handler OK.Invoke then raises Error.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_HoldsMiddleRows3HandlerOkThenError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBareError(O, 3, 'N2', 14);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', '');
        O.Expect('rows', 'Y1=start Ref=N2 (1 rows)');
        O.Expect('fieldAfter', 'N2');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 3 related rows, the field holds the middle row, lookup handler Cancel.Invoke then raises Error.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_HoldsMiddleRows3HandlerCancelThenError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBareError(O, 3, 'N2', 15);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', '');
        O.Expect('rows', 'Y1=start Ref=N2 (1 rows)');
        O.Expect('fieldAfter', 'N2');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from the repeater of a List page opened with OpenEdit, 3 related rows, the field holds the middle row, lookup handler Close() then raises Error.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBare_Lookup_HoldsMiddleRows3HandlerCloseThenError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBareError(O, 3, 'N2', 16);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', '');
        O.Expect('rows', 'Y1=start Ref=N2 (1 rows)');
        O.Expect('fieldAfter', 'N2');
        O.Verify();
    end;

    // CLAIM: ListFieldGetRecord: lookup page with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, from the repeater of a List page opened with OpenEdit, the field holds the middle row, lookup handler Cancel.Invoke, no error anywhere.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldGetRecord_Lookup_HoldsMiddleHandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPageD(O, 2, 'D2');
        O.Expect('returned', 'value=D2 | O-codesD; R:D2; R:D2; R:D3; R:D2; R:D1; R:D2; R:D2; C:D2; Q-codesD LookupOK; C-codesD; | X1=start RefD=D2 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D2; R:D2; R:D3; R:D2; R:D1; R:D2; R:D2; C:D2; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start RefD=D2 (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldGetRecord: lookup page with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, from the repeater of a List page opened with OpenEdit, the field holds the middle row, lookup handler Close(), no error anywhere.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldGetRecord_Lookup_HoldsMiddleHandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPageD(O, 3, 'D2');
        O.Expect('returned', 'value=D2 | O-codesD; R:D2; R:D2; R:D3; R:D2; R:D1; R:D2; Q-codesD LookupOK; C-codesD; | X1=start RefD=D2 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D2; R:D2; R:D3; R:D2; R:D1; R:D2; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start RefD=D2 (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldGetRecord: lookup page with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, from the repeater of a List page opened with OpenEdit, the field holds the middle row, lookup handler picks the second row then OK, no error anywhere.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldGetRecord_Lookup_HoldsMiddleHandlerPicksSecondOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPageD(O, 11, 'D2');
        O.Expect('returned', 'value=D2 | O-codesD; R:D2; R:D2; R:D3; R:D2; R:D1; R:D2; Q-codesD LookupOK; C-codesD; | X1=start RefD=D2 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D2; R:D2; R:D3; R:D2; R:D1; R:D2; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start RefD=D2 (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldGetRecord: lookup page with OnOpenPage, OnAfterGetRecord and OnAfterGetCurrRecord, from the repeater of a List page opened with OpenEdit, the field holds the middle row, lookup handler picks the second row then Close(), no error anywhere.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldGetRecord_Lookup_HoldsMiddleHandlerPicksSecondClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPageD(O, 13, 'D2');
        O.Expect('returned', 'value=D2 | O-codesD; R:D2; R:D2; R:D3; R:D2; R:D1; R:D2; Q-codesD LookupOK; C-codesD; | X1=start RefD=D2 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D2; R:D2; R:D3; R:D2; R:D1; R:D2; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start RefD=D2 (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare on a new row: a lookup page with no trigger and a CardPageID, from the repeater of a new row of a List page opened with OpenEdit, 3 related rows, lookup handler returns without closing, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRow_Lookup_Rows3HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraft(O, 3, 0);
        O.Expect('returned', 'value= | | Y1=start (1 rows)');
        O.Expect('closed', 'I-listy  ; Q-listy OK; C-listy; | Y1=start Y9= (2 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'I-listy  ; Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare on a new row: a lookup page with no trigger and a CardPageID, from the repeater of a new row of a List page opened with OpenEdit, 3 related rows, lookup handler OK.Invoke on the first row, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRow_Lookup_Rows3HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraft(O, 3, 1);
        O.Expect('returned', 'value=N1 | | Y1=start (1 rows)');
        O.Expect('closed', 'I-listy  N1; Q-listy OK; C-listy; | Y1=start Y9= Ref=N1 (2 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'I-listy  N1; Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare on a new row: a lookup page with no trigger and a CardPageID, from the repeater of a new row of a List page opened with OpenEdit, 3 related rows, lookup handler Cancel.Invoke, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRow_Lookup_Rows3HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraft(O, 3, 2);
        O.Expect('returned', 'value= | I-listy  ; | Y1=start Y9= (2 rows)');
        O.Expect('closed', 'I-listy  ; Q-listy OK; C-listy; | Y1=start Y9= (2 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'I-listy  ; Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare on a new row: a lookup page with no trigger and a CardPageID, from the repeater of a new row of a List page opened with OpenEdit, 3 related rows, lookup handler Close(), no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRow_Lookup_Rows3HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraft(O, 3, 3);
        O.Expect('returned', 'value= | | Y1=start (1 rows)');
        O.Expect('closed', 'I-listy  ; Q-listy OK; C-listy; | Y1=start Y9= (2 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'I-listy  ; Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare on a new row: a lookup page with no trigger and a CardPageID, from the repeater of a new row of a List page opened with OpenEdit, 3 related rows, lookup handler picks the second row then OK, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRow_Lookup_Rows3HandlerPicksSecondOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraft(O, 3, 11);
        O.Expect('returned', 'value=N2 | | Y1=start (1 rows)');
        O.Expect('closed', 'I-listy  N2; Q-listy OK; C-listy; | Y1=start Y9= Ref=N2 (2 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'I-listy  N2; Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare on a new row: a lookup page with no trigger and a CardPageID, from the repeater of a new row of a List page opened with OpenEdit, 0 related rows, lookup handler OK.Invoke on the first row, no error anywhere else.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRow_Lookup_Rows0HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraft(O, 0, 1);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestActionNotFound');
        O.Expect('log', '');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    [ModalPageHandler]
    procedure CodesNModal(var P: TestPage "CEM Codes N")
    begin
        case Cfg.Mode() of
            0:
                ;
            1:
                P.OK().Invoke();
            2:
                P.Cancel().Invoke();
            3:
                P.Close();
            7:
                Error('CEM handler error');
            11:
                begin
                    P.GoToKey('N2');
                    P.OK().Invoke();
                end;
            12:
                P.GoToKey('N2');
            13:
                begin
                    P.GoToKey('N2');
                    P.Close();
                end;
            14:
                begin
                    P.OK().Invoke();
                    Error('CEM handler error');
                end;
            15:
                begin
                    P.Cancel().Invoke();
                    Error('CEM handler error');
                end;
            16:
                begin
                    P.Close();
                    Error('CEM handler error');
                end;
            21:
                begin
                    P.GoToKey('N1');
                    P.OK().Invoke();
                end;
        end;
    end;

    [ModalPageHandler]
    procedure CodesDModal(var P: TestPage "CEM Codes D")
    begin
        case Cfg.Mode() of
            2:
                P.Cancel().Invoke();
            3:
                P.Close();
            11:
                begin
                    P.GoToKey('D2');
                    P.OK().Invoke();
                end;
            13:
                begin
                    P.GoToKey('D2');
                    P.Close();
                end;
        end;
    end;
}
