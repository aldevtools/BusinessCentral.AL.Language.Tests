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
// BC versions: measured on 29.0 (two observe runs); 27.5 and 28.5 by CI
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

// ---- Second codeunit: the shapes the runner review of the List-field lookup asks for, on the pages of CemLookupPageTriggerTests.al and
// CemLookupPageCodeTests.al and the plain "CEM Codes": Cancel, Close() and a handler error on pages A, B, C, E, F, I and K from a List
// opened with OpenEdit; an OnQueryClosePage error on page D; OpenView with an OnQueryClosePage error, an OnClosePage error and a Confirm
// nobody handles, with and without a MessageHandler; a related row the handler changed, inserted or deleted before it picks the second
// row and presses OK (plain page); a veto from a Card over pages A and D; GoToKey to a key that is no row (page D). ----
// What BC 29 shows:
// - Pages A, B, C, E, F, I, K from a List opened with OpenEdit, the field blank: Cancel.Invoke and Close() write nothing; OnQueryClosePage
//   sees LookupOK, then OnClosePage runs (page B: the extension's OnClosePage after the page's, page C: the subscriber after the page's, page I:
//   the extensions in the order one, two, after the page's own). A handler error before any close ends the call with its text and the code
//   TestWrapped:Dialog, and the page has closed (OnQueryClosePage and OnClosePage ran).
// - Page D, OnQueryClosePage raises (handler returns): the call comes back without an error, the log ends with 'Q-codesD LookupOK;' and OnClosePage
//   does not run; with OK.Invoke the error shows as a message, so without a MessageHandler the call ends with TestWrapped:MissingUIHandler.
// - Plain page from an OpenView list, OnQueryClosePage raises: handler returns, no error, one 'Q-codes LookupOK;'; with a MessageHandler the
//   handler gets the error text of the trigger ('Msg ...'); OK.Invoke: asked twice with a MessageHandler (the call comes back, nothing written),
//   without one TestWrapped:MissingUIHandler. OnClosePage raises: handler returns, no error; OK.Invoke ends the call with TestWrapped and
//   the text of the error (a MessageHandler declared for it is not called: the test run reports it as not executed, so no such test is kept). A Confirm in OnClosePage nobody handles: handler returns, no error; OK.Invoke ends
//   the call with TestWrapped and the unhandled-UI text.
// - Plain page, the handler changes the code table before GoToKey('C2') and OK.Invoke: a modified C2, an inserted C15 and a deleted first
//   row change nothing (C2 is written); a deleted C2 with a blank field ends the call with TestValidation (the value is no row any more); with
//   the field holding C2 the value stays C2 and no error comes.
// - Card origin, a veto from OnQueryClosePage over pages A and D: a handler that returns is asked once with LookupCancel and nothing is written;
//   OK.Invoke asks LookupOK, then LookupCancel; always vetoing writes nothing and OnClosePage does not run, vetoing once writes the first row
//   (A1, D1) and OnClosePage runs.
// - Page D, handler GoToKey on a key that is no row (D9), with or without OK.Invoke after: TestRowNotFound; the page has closed (OnQueryClosePage
//   and OnClosePage ran, LookupOK).
codeunit 99736 "CEM Lookup Bare More Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";

    // Which: the letter of the lookup page (A, B, C, E, F, I or K); the code tables of A, B and C hold two rows, the others three.
    local procedure SeedPage(Source: Text; Mode: Integer; Which: Text)
    var
        RowX: Record "CEM Row X";
        CodeA: Record "CEM Code A";
        CodeB: Record "CEM Code B";
        CodeC: Record "CEM Code C";
        CodeD: Record "CEM Code D";
        CodeE: Record "CEM Code E";
        CodeF: Record "CEM Code F";
        CodeI: Record "CEM Code I";
        CodeK: Record "CEM Code K";
        i: Integer;
    begin
        Help.Setup(Source, 'codes' + Which, Mode);
        RowX.DeleteAll();
        CodeA.DeleteAll();
        CodeB.DeleteAll();
        CodeC.DeleteAll();
        CodeD.DeleteAll();
        CodeE.DeleteAll();
        CodeF.DeleteAll();
        CodeI.DeleteAll();
        CodeK.DeleteAll();
        RowX."Code" := 'X1';
        RowX.Name := 'start';
        RowX.Insert();
        for i := 1 to 3 do begin
            if i <= 2 then begin
                CodeA."Code" := 'A' + Format(i);
                CodeA.Insert();
                CodeB."Code" := 'B' + Format(i);
                CodeB.Insert();
                CodeC."Code" := 'C' + Format(i);
                CodeC.Insert();
            end;
            CodeD."Code" := 'D' + Format(i);
            CodeD.Insert();
            CodeE."Code" := 'E' + Format(i);
            CodeE.Insert();
            CodeF."Code" := 'F' + Format(i);
            CodeF.Insert();
            CodeI."Code" := 'I' + Format(i);
            CodeI.Insert();
            CodeK."Code" := 'K' + Format(i);
            CodeK.Insert();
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
                if RowX.RefA <> '' then
                    Result += ' RefA=' + RowX.RefA;
                if RowX.RefB <> '' then
                    Result += ' RefB=' + RowX.RefB;
                if RowX.RefC <> '' then
                    Result += ' RefC=' + RowX.RefC;
                if RowX.RefD <> '' then
                    Result += ' RefD=' + RowX.RefD;
                if RowX.RefE <> '' then
                    Result += ' RefE=' + RowX.RefE;
                if RowX.RefF <> '' then
                    Result += ' RefF=' + RowX.RefF;
                if RowX.RefI <> '' then
                    Result += ' RefI=' + RowX.RefI;
                if RowX.RefK <> '' then
                    Result += ' RefK=' + RowX.RefK;
                Result += ' ';
            until RowX.Next() = 0;
        Result += '(' + Format(RowX.Count()) + ' rows)';
    end;

    local procedure DoLookup(var List: TestPage "CEM List X"; Which: Text)
    begin
        case Which of
            'A':
                List.RefA.Lookup();
            'B':
                List.RefB.Lookup();
            'C':
                List.RefC.Lookup();
            'D':
                List.RefD.Lookup();
            'E':
                List.RefE.Lookup();
            'F':
                List.RefF.Lookup();
            'I':
                List.RefI.Lookup();
            'K':
                List.RefK.Lookup();
        end;
    end;

    local procedure ValueOfList(var List: TestPage "CEM List X"; Which: Text): Text
    begin
        case Which of
            'A':
                exit(List.RefA.Value());
            'B':
                exit(List.RefB.Value());
            'C':
                exit(List.RefC.Value());
            'D':
                exit(List.RefD.Value());
            'E':
                exit(List.RefE.Value());
            'F':
                exit(List.RefF.Value());
            'I':
                exit(List.RefI.Value());
            'K':
                exit(List.RefK.Value());
        end;
    end;

    local procedure LookupPage(var O: Codeunit "Probe Observer"; Which: Text; Source: Text; Mode: Integer)
    var
        Row: Record "CEM Row X";
        List: TestPage "CEM List X";
    begin
        SeedPage(Source, Mode, Which);
        Row.Get('X1');
        List.OpenEdit();
        List.GoToRecord(Row);
        asserterror begin
            DoLookup(List, Which);
            O.Observe('returned', 'value=' + ValueOfList(List, Which) + ' | ' + Cfg.Peek() + '| ' + NamesX());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', NamesX());
        Cfg.Quiet();
    end;

    local procedure LookupCardOrigin(var O: Codeunit "Probe Observer"; Which: Text; Source: Text; Mode: Integer)
    var
        Row: Record "CEM Row X";
        CardX: TestPage "CEM Card X";
    begin
        SeedPage(Source, Mode, Which);
        Row.Get('X1');
        CardX.OpenEdit();
        CardX.GoToRecord(Row);
        asserterror begin
            if Which = 'A' then
                CardX.RefA.Lookup()
            else
                CardX.RefD.Lookup();
            if Which = 'A' then
                O.Observe('returned', 'value=' + CardX.RefA.Value() + ' | ' + Cfg.Peek() + '| ' + NamesX())
            else
                O.Observe('returned', 'value=' + CardX.RefD.Value() + ' | ' + Cfg.Peek() + '| ' + NamesX());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', NamesX());
        Cfg.Quiet();
    end;

    // Held: the value of the field; Extra rows C3 (three rows as the held cells of CemLookupTests.al). View: OpenView instead of OpenEdit.
    local procedure LookupPlain(var O: Codeunit "Probe Observer"; Source: Text; Mode: Integer; Held: Text; View: Boolean)
    var
        Row: Record "CEM Row";
        CodeRec: Record "CEM Code";
        List: TestPage "CEM List";
    begin
        Help.Setup(Source, 'codes', Mode);
        CodeRec."Code" := 'C3';
        CodeRec.Description := 'third';
        CodeRec.Insert();
        Row.Get('R1');
        Row.Ref := CopyStr(Held, 1, 10);
        Row.Modify(false);
        Commit();
        if View then
            List.OpenView()
        else
            List.OpenEdit();
        List.GoToRecord(Row);
        asserterror begin
            List.Ref.Lookup();
            O.Observe('returned', 'value=' + List.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names() + CodesNow());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
    end;

    local procedure CodesNow() Result: Text
    var
        CodeRec: Record "CEM Code";
    begin
        Result := ' codes:';
        if CodeRec.FindSet() then
            repeat
                Result += ' ' + CodeRec."Code" + '=' + CodeRec.Description;
            until CodeRec.Next() = 0;
    end;

    // CLAIM: ListFieldPageA: lookup page A (an action and OnOpenPage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Cancel.Invoke, no error anywhere.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldPageA_Lookup_HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPage(O, 'A', 'none', 2);
        O.Expect('returned', 'value= | O-codesA; Q-codesA LookupOK; C-codesA; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageA: lookup page A (an action and OnOpenPage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Close(), no error anywhere.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldPageA_Lookup_HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPage(O, 'A', 'none', 3);
        O.Expect('returned', 'value= | O-codesA; Q-codesA LookupOK; C-codesA; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageA: lookup page A (an action and OnOpenPage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler raises Error before any close.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure ListFieldPageA_Lookup_HandlerError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPage(O, 'A', 'none', 7);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesA; Q-codesA LookupOK; C-codesA; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageB: lookup page B (OnOpenPage, a page extension with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Cancel.Invoke, no error anywhere.
    [Test]
    [HandlerFunctions('CodesBModal')]
    procedure ListFieldPageB_Lookup_HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPage(O, 'B', 'none', 2);
        O.Expect('returned', 'value= | O-extB; Q-codesB LookupOK; C-codesB; C-extB; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-extB; Q-codesB LookupOK; C-codesB; C-extB; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageB: lookup page B (OnOpenPage, a page extension with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Close(), no error anywhere.
    [Test]
    [HandlerFunctions('CodesBModal')]
    procedure ListFieldPageB_Lookup_HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPage(O, 'B', 'none', 3);
        O.Expect('returned', 'value= | O-extB; Q-codesB LookupOK; C-codesB; C-extB; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-extB; Q-codesB LookupOK; C-codesB; C-extB; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageB: lookup page B (OnOpenPage, a page extension with OnOpenPage and OnClosePage), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler raises Error before any close.
    [Test]
    [HandlerFunctions('CodesBModal')]
    procedure ListFieldPageB_Lookup_HandlerError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPage(O, 'B', 'none', 7);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-extB; Q-codesB LookupOK; C-codesB; C-extB; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageC: lookup page C (OnOpenPage and OnClosePage subscribers), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Cancel.Invoke, no error anywhere.
    [Test]
    [HandlerFunctions('CodesCModal')]
    procedure ListFieldPageC_Lookup_HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPage(O, 'C', 'none', 2);
        O.Expect('returned', 'value= | O-subC; Q-codesC LookupOK; C-codesC; C-subC; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-subC; Q-codesC LookupOK; C-codesC; C-subC; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageC: lookup page C (OnOpenPage and OnClosePage subscribers), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Close(), no error anywhere.
    [Test]
    [HandlerFunctions('CodesCModal')]
    procedure ListFieldPageC_Lookup_HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPage(O, 'C', 'none', 3);
        O.Expect('returned', 'value= | O-subC; Q-codesC LookupOK; C-codesC; C-subC; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-subC; Q-codesC LookupOK; C-codesC; C-subC; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageC: lookup page C (OnOpenPage and OnClosePage subscribers), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler raises Error before any close.
    [Test]
    [HandlerFunctions('CodesCModal')]
    procedure ListFieldPageC_Lookup_HandlerError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPage(O, 'C', 'none', 7);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-subC; Q-codesC LookupOK; C-codesC; C-subC; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageE: lookup page E (OnOpenPage sets a filter in filter group 2), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Cancel.Invoke, no error anywhere.
    [Test]
    [HandlerFunctions('CodesEModal')]
    procedure ListFieldPageE_Lookup_HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPage(O, 'E', 'none', 2);
        O.Expect('returned', 'value= | O-codesE; Q-codesE LookupOK; C-codesE; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesE; Q-codesE LookupOK; C-codesE; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageE: lookup page E (OnOpenPage sets a filter in filter group 2), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Close(), no error anywhere.
    [Test]
    [HandlerFunctions('CodesEModal')]
    procedure ListFieldPageE_Lookup_HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPage(O, 'E', 'none', 3);
        O.Expect('returned', 'value= | O-codesE; Q-codesE LookupOK; C-codesE; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesE; Q-codesE LookupOK; C-codesE; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageE: lookup page E (OnOpenPage sets a filter in filter group 2), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler raises Error before any close.
    [Test]
    [HandlerFunctions('CodesEModal')]
    procedure ListFieldPageE_Lookup_HandlerError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPage(O, 'E', 'none', 7);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesE; Q-codesE LookupOK; C-codesE; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageF: lookup page F (OnOpenPage calls FindLast), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Cancel.Invoke, no error anywhere.
    [Test]
    [HandlerFunctions('CodesFModal')]
    procedure ListFieldPageF_Lookup_HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPage(O, 'F', 'none', 2);
        O.Expect('returned', 'value= | O-codesF; Q-codesF LookupOK; C-codesF; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesF; Q-codesF LookupOK; C-codesF; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageF: lookup page F (OnOpenPage calls FindLast), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Close(), no error anywhere.
    [Test]
    [HandlerFunctions('CodesFModal')]
    procedure ListFieldPageF_Lookup_HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPage(O, 'F', 'none', 3);
        O.Expect('returned', 'value= | O-codesF; Q-codesF LookupOK; C-codesF; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesF; Q-codesF LookupOK; C-codesF; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageF: lookup page F (OnOpenPage calls FindLast), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler raises Error before any close.
    [Test]
    [HandlerFunctions('CodesFModal')]
    procedure ListFieldPageF_Lookup_HandlerError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPage(O, 'F', 'none', 7);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesF; Q-codesF LookupOK; C-codesF; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageI: lookup page I (OnOpenPage and OnClosePage, two page extensions), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Cancel.Invoke, no error anywhere.
    [Test]
    [HandlerFunctions('CodesIModal')]
    procedure ListFieldPageI_Lookup_HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPage(O, 'I', 'none', 2);
        O.Expect('returned', 'value= | O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageI: lookup page I (OnOpenPage and OnClosePage, two page extensions), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Close(), no error anywhere.
    [Test]
    [HandlerFunctions('CodesIModal')]
    procedure ListFieldPageI_Lookup_HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPage(O, 'I', 'none', 3);
        O.Expect('returned', 'value= | O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageI: lookup page I (OnOpenPage and OnClosePage, two page extensions), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler raises Error before any close.
    [Test]
    [HandlerFunctions('CodesIModal')]
    procedure ListFieldPageI_Lookup_HandlerError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPage(O, 'I', 'none', 7);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesI; O-extI1; O-extI2; Q-codesI LookupOK; C-codesI; C-extI1; C-extI2; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageK: lookup page K (OnOpenPage, a CardPageID), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Cancel.Invoke, no error anywhere.
    [Test]
    [HandlerFunctions('CodesKModal')]
    procedure ListFieldPageK_Lookup_HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPage(O, 'K', 'none', 2);
        O.Expect('returned', 'value= | O-codesK; Q-codesK LookupOK; C-codesK; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesK; Q-codesK LookupOK; C-codesK; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageK: lookup page K (OnOpenPage, a CardPageID), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler Close(), no error anywhere.
    [Test]
    [HandlerFunctions('CodesKModal')]
    procedure ListFieldPageK_Lookup_HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPage(O, 'K', 'none', 3);
        O.Expect('returned', 'value= | O-codesK; Q-codesK LookupOK; C-codesK; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesK; Q-codesK LookupOK; C-codesK; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageK: lookup page K (OnOpenPage, a CardPageID), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler raises Error before any close.
    [Test]
    [HandlerFunctions('CodesKModal')]
    procedure ListFieldPageK_Lookup_HandlerError_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPage(O, 'K', 'none', 7);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'O-codesK; Q-codesK LookupOK; C-codesK; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldGetRecord: lookup page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler returns without closing, OnQueryClosePage raises an error.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldGetRecord_Lookup_HandlerReturns_QueryCloseError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPage(O, 'D', 'query', 0);
        O.Expect('returned', 'value= | O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldGetRecord: lookup page D, from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler OK.Invoke on the first row, OnQueryClosePage raises an error.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldGetRecord_Lookup_HandlerOkFirstRow_QueryCloseError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPage(O, 'D', 'query', 1);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListField of a list opened with OpenView: lookup handler returns without closing, OnQueryClosePage raises an error, no MessageHandler.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_HandlerReturns_QueryCloseError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'query', 0, '', true);
        O.Expect('returned', 'value= | Q-codes LookupOK; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField of a list opened with OpenView: lookup handler returns without closing, OnQueryClosePage raises an error, with a MessageHandler.
    [Test]
    [HandlerFunctions('CodesPlainModal,CemMessage')]
    procedure ListFieldOpenView_Lookup_HandlerReturns_QueryCloseErrorMessageHandler()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'query', 0, '', true);
        O.Expect('returned', 'value= | Q-codes LookupOK; Msg CEM query close error; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; Msg CEM query close error; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField of a list opened with OpenView: lookup handler OK.Invoke on the first row, OnQueryClosePage raises an error, no MessageHandler.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_HandlerOkFirstRow_QueryCloseError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'query', 1, '', true);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField of a list opened with OpenView: lookup handler OK.Invoke on the first row, OnQueryClosePage raises an error, with a MessageHandler.
    [Test]
    [HandlerFunctions('CodesPlainModal,CemMessage')]
    procedure ListFieldOpenView_Lookup_HandlerOkFirstRow_QueryCloseErrorMessageHandler()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'query', 1, '', true);
        O.Expect('returned', 'value= | Q-codes LookupOK; Msg CEM query close error; Q-codes LookupOK; Msg CEM query close error; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; Msg CEM query close error; Q-codes LookupOK; Msg CEM query close error; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField of a list opened with OpenView: lookup handler returns without closing, OnClosePage raises an error, no MessageHandler.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_HandlerReturns_ClosePageError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'close', 0, '', true);
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField of a list opened with OpenView: lookup handler OK.Invoke on the first row, OnClosePage raises an error, no MessageHandler.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_HandlerOkFirstRow_ClosePageError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'close', 1, '', true);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField of a list opened with OpenView: lookup handler returns without closing, OnClosePage asks a Confirm nobody handles, no MessageHandler.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_HandlerReturns_ClosePageConfirmUnhandled()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'confirm', 0, '', true);
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField of a list opened with OpenView: lookup handler OK.Invoke on the first row, OnClosePage asks a Confirm nobody handles, no MessageHandler.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_HandlerOkFirstRow_ClosePageConfirmUnhandled()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'confirm', 1, '', true);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler: the handler modified C2 then picked it, GoToKey C2, then OK.Invoke; the field is blank.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_HandlerPicksC2Ok_RowChanged()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 31, '', false);
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler: the handler deleted C2 then picked it, GoToKey C2, then OK.Invoke; the field is blank.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_HandlerPicksC2Ok_RowDeleted()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 32, '', false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestValidation');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler: the handler inserted a row C15 then picked C2, GoToKey C2, then OK.Invoke; the field is blank.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_HandlerPicksC2Ok_RowInserted()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 33, '', false);
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C15=inserted C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler: the handler deleted C1 then picked C2, GoToKey C2, then OK.Invoke; the field is blank.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_HandlerPicksC2Ok_FirstRowDeleted()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 34, '', false);
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField, the field holds C2: lookup handler: the handler modified C2 then picked it, GoToKey C2, then OK.Invoke; the field holds C2.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldHolds_Lookup_HandlerPicksC2Ok_RowChanged()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 31, 'C2', false);
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=changed C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/C2 (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField, the field holds C2: lookup handler: the handler deleted C2 then picked it, GoToKey C2, then OK.Invoke; the field holds C2.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldHolds_Lookup_HandlerPicksC2Ok_RowDeleted()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 32, 'C2', false);
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/C2 (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField, the field holds C2: lookup handler: the handler inserted a row C15 then picked C2, GoToKey C2, then OK.Invoke; the field holds C2.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldHolds_Lookup_HandlerPicksC2Ok_RowInserted()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 33, 'C2', false);
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C15=inserted C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/C2 (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField, the field holds C2: lookup handler: the handler deleted C1 then picked C2, GoToKey C2, then OK.Invoke; the field holds C2.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldHolds_Lookup_HandlerPicksC2Ok_FirstRowDeleted()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlain(O, 'none', 34, 'C2', false);
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/C2 (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: CardFieldPageA: lookup page A from a Card, the field is blank, lookup handler returns without closing, OnQueryClosePage returns false always.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure CardFieldPageA_Lookup_HandlerReturns_VetoAlways()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupCardOrigin(O, 'A', 'veto', 0);
        O.Expect('returned', 'value= | O-codesA; O-codesA; Q-codesA LookupCancel; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; O-codesA; Q-codesA LookupCancel; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: CardFieldPageA: lookup page A from a Card, the field is blank, lookup handler OK.Invoke on the first row, OnQueryClosePage returns false always.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure CardFieldPageA_Lookup_HandlerOkFirstRow_VetoAlways()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupCardOrigin(O, 'A', 'veto', 1);
        O.Expect('returned', 'value= | O-codesA; O-codesA; Q-codesA LookupOK; Q-codesA LookupCancel; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; O-codesA; Q-codesA LookupOK; Q-codesA LookupCancel; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: CardFieldPageA: lookup page A from a Card, the field is blank, lookup handler returns without closing, OnQueryClosePage returns false the first time only.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure CardFieldPageA_Lookup_HandlerReturns_VetoOnce()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupCardOrigin(O, 'A', 'vetoonce', 0);
        O.Expect('returned', 'value= | O-codesA; O-codesA; Q-codesA LookupCancel; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; O-codesA; Q-codesA LookupCancel; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: CardFieldPageA: lookup page A from a Card, the field is blank, lookup handler OK.Invoke on the first row, OnQueryClosePage returns false the first time only.
    [Test]
    [HandlerFunctions('CodesAModal')]
    procedure CardFieldPageA_Lookup_HandlerOkFirstRow_VetoOnce()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupCardOrigin(O, 'A', 'vetoonce', 1);
        O.Expect('returned', 'value=A1 | O-codesA; O-codesA; Q-codesA LookupOK; Q-codesA LookupCancel; C-codesA; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesA; O-codesA; Q-codesA LookupOK; Q-codesA LookupCancel; C-codesA; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: CardFieldPageD: lookup page D from a Card, the field is blank, lookup handler returns without closing, OnQueryClosePage returns false always.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure CardFieldPageD_Lookup_HandlerReturns_VetoAlways()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupCardOrigin(O, 'D', 'veto', 0);
        O.Expect('returned', 'value= | O-codesD; O-codesD; R:D1; R:D2; R:D3; R:D1; R:D1; C:D1; Q-codesD LookupCancel; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; O-codesD; R:D1; R:D2; R:D3; R:D1; R:D1; C:D1; Q-codesD LookupCancel; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: CardFieldPageD: lookup page D from a Card, the field is blank, lookup handler OK.Invoke on the first row, OnQueryClosePage returns false always.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure CardFieldPageD_Lookup_HandlerOkFirstRow_VetoAlways()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupCardOrigin(O, 'D', 'veto', 1);
        O.Expect('returned', 'value= | O-codesD; O-codesD; R:D1; R:D2; R:D3; R:D1; R:D1; C:D1; Q-codesD LookupOK; Q-codesD LookupCancel; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; O-codesD; R:D1; R:D2; R:D3; R:D1; R:D1; C:D1; Q-codesD LookupOK; Q-codesD LookupCancel; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: CardFieldPageD: lookup page D from a Card, the field is blank, lookup handler returns without closing, OnQueryClosePage returns false the first time only.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure CardFieldPageD_Lookup_HandlerReturns_VetoOnce()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupCardOrigin(O, 'D', 'vetoonce', 0);
        O.Expect('returned', 'value= | O-codesD; O-codesD; R:D1; R:D2; R:D3; R:D1; R:D1; C:D1; Q-codesD LookupCancel; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; O-codesD; R:D1; R:D2; R:D3; R:D1; R:D1; C:D1; Q-codesD LookupCancel; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: CardFieldPageD: lookup page D from a Card, the field is blank, lookup handler OK.Invoke on the first row, OnQueryClosePage returns false the first time only.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure CardFieldPageD_Lookup_HandlerOkFirstRow_VetoOnce()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupCardOrigin(O, 'D', 'vetoonce', 1);
        O.Expect('returned', 'value=D1 | O-codesD; O-codesD; R:D1; R:D2; R:D3; R:D1; R:D1; C:D1; Q-codesD LookupOK; Q-codesD LookupCancel; C-codesD; | X1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; O-codesD; R:D1; R:D2; R:D3; R:D1; R:D1; C:D1; Q-codesD LookupOK; Q-codesD LookupCancel; C-codesD; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldGetRecord: lookup page D, from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey on a key that is no row (D9).
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldGetRecord_Lookup_HandlerGoToKeyMissing_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPage(O, 'D', 'none', 41);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestRowNotFound');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldGetRecord: lookup page D, from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler GoToKey on a key that is no row (D9), then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldGetRecord_Lookup_HandlerGoToKeyMissingOk_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPage(O, 'D', 'none', 42);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestRowNotFound');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    [ModalPageHandler]
    procedure CodesAModal(var P: TestPage "CEM Codes A")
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
        end;
    end;

    [ModalPageHandler]
    procedure CodesBModal(var P: TestPage "CEM Codes B")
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
        end;
    end;

    [ModalPageHandler]
    procedure CodesCModal(var P: TestPage "CEM Codes C")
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
        end;
    end;

    [ModalPageHandler]
    procedure CodesEModal(var P: TestPage "CEM Codes E")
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
        end;
    end;

    [ModalPageHandler]
    procedure CodesFModal(var P: TestPage "CEM Codes F")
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
        end;
    end;

    [ModalPageHandler]
    procedure CodesIModal(var P: TestPage "CEM Codes I")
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
        end;
    end;

    [ModalPageHandler]
    procedure CodesKModal(var P: TestPage "CEM Codes K")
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
        end;
    end;

    [ModalPageHandler]
    procedure CodesDModal(var P: TestPage "CEM Codes D")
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
            41:
                P.GoToKey('D9');
            42:
                begin
                    P.GoToKey('D9');
                    P.OK().Invoke();
                end;
        end;
    end;

    // Modes 31 to 34 change the code table before the handler picks the second row: 31 modifies C2, 32 deletes C2, 33 inserts C15,
    // 34 deletes C1; then GoToKey('C2') and OK.
    [ModalPageHandler]
    procedure CodesPlainModal(var P: TestPage "CEM Codes")
    var
        CodeRec: Record "CEM Code";
    begin
        case Cfg.Mode() of
            0:
                ;
            1:
                P.OK().Invoke();
            31:
                begin
                    CodeRec.Get('C2');
                    CodeRec.Description := 'changed';
                    CodeRec.Modify();
                    P.GoToKey('C2');
                    P.OK().Invoke();
                end;
            32:
                begin
                    CodeRec.Get('C2');
                    CodeRec.Delete();
                    P.GoToKey('C2');
                    P.OK().Invoke();
                end;
            33:
                begin
                    CodeRec."Code" := 'C15';
                    CodeRec.Description := 'inserted';
                    CodeRec.Insert();
                    P.GoToKey('C2');
                    P.OK().Invoke();
                end;
            34:
                begin
                    CodeRec.Get('C1');
                    CodeRec.Delete();
                    P.GoToKey('C2');
                    P.OK().Invoke();
                end;
        end;
    end;

    [MessageHandler]
    procedure CemMessage(Message: Text[1024])
    begin
        Cfg.Add('Msg ' + Message);
    end;
}

// ---- Third codeunit: the shapes the runner review of the relation lookup from a List lists as missing. ----
// What BC 29 shows:
// - Plain "CEM Codes" from a List with a stored row, the handler changes the code table, picks C2 with GoToKey and presses OK: over two codes
//   (OpenEdit and OpenView) and over three codes (OpenView) a modified C2, an inserted C15 and a deleted C1 change nothing (C2 is written, the
//   stored row gets it when the List page closes); a deleted C2 ends the call with TestValidation and nothing is written. The same as over three
//   codes from OpenEdit in the second codeunit.
// - Plain page from a new row (key R9 typed), errors: OK.Invoke then Error ends the call with the handler's text and TestWrapped:Dialog, the
//   field holds C1; Close() then Error and Error alone the same with a blank field. OnQueryClosePage raising after OK.Invoke: without a
//   MessageHandler TestWrapped:MissingUIHandler; with one the call comes back with a blank field, the trigger asked and the message shown twice.
//   OnClosePage raising after OK.Invoke or after Close(), and an unhandled Confirm there: TestWrapped, blank field. Handler returns, Cancel.Invoke or
//   Close() leave the field blank; OnInsertRecord and the table's OnInsert run inside the lookup call at Cancel.Invoke (row R9 stored at once), at the
//   List close for the others; OK.Invoke writes C1 into the row stored at the List close.
// - Bare page from a new row (key Y9 typed), the origin page's OnInsertRecord: raising an error with Cancel.Invoke ends the call with the error
//   (TestValidation) and stores nothing; with OK.Invoke the field holds N1, the List close ends with TestWrapped and nothing is stored. Setting Name
//   there: Cancel.Invoke stores the row inside the call with Name set and the field blank; OK.Invoke stores it at the List close with Name and N1.
// - Bare page from a new row, an empty table, a New() after Next() and a List opened with OpenNew behave as the new row of a one-row table: OK.Invoke
//   stores the row at the List close with the picked code, Cancel.Invoke stores it inside the call with a blank field.

page 99738 "CEM List Y E"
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
        Cfg.ModRec('listyE', Rec.Name + ' ' + Rec.Ref);
        exit(true);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Cfg.InsRec('listyE', Rec.Name + ' ' + Rec.Ref);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Query('listyE', CloseAction));
    end;

    trigger OnClosePage()
    begin
        Cfg.Closed('listyE');
    end;
}

page 99739 "CEM List Y S"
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
        Cfg.ModRec('listyS', Rec.Name + ' ' + Rec.Ref);
        exit(true);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Cfg.InsRec('listyS', Rec.Name + ' ' + Rec.Ref);
        Rec.Name := 'set-by-insert';
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Query('listyS', CloseAction));
    end;

    trigger OnClosePage()
    begin
        Cfg.Closed('listyS');
    end;
}

codeunit 99737 "CEM Lookup Bare Draft Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";

    local procedure CodesNow() Result: Text
    var
        CodeRec: Record "CEM Code";
    begin
        Result := ' codes:';
        if CodeRec.FindSet() then
            repeat
                Result += ' ' + CodeRec."Code" + '=' + CodeRec.Description;
            until CodeRec.Next() = 0;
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

    local procedure LookupPlainRows(var O: Codeunit "Probe Observer"; Mode: Integer; Rows: Integer; View: Boolean)
    var
        Row: Record "CEM Row";
        CodeRec: Record "CEM Code";
        List: TestPage "CEM List";
    begin
        Help.Setup('none', 'codes', Mode);
        if Rows = 3 then begin
            CodeRec."Code" := 'C3';
            CodeRec.Description := 'third';
            CodeRec.Insert();
            Commit();
        end;
        Row.Get('R1');
        if View then
            List.OpenView()
        else
            List.OpenEdit();
        List.GoToRecord(Row);
        asserterror begin
            List.Ref.Lookup();
            O.Observe('returned', 'value=' + List.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names() + CodesNow());
            List.Close();
            O.Observe('closed', Cfg.Peek() + '| ' + Help.Names() + CodesNow());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
    end;

    [TryFunction]
    local procedure TryReadRef(var List: TestPage "CEM List"; var Result: Text)
    begin
        Result := List.Ref.Value();
    end;

    local procedure LookupPlainNew(var O: Codeunit "Probe Observer"; Source: Text; Mode: Integer; CloseAfter: Boolean)
    var
        List: TestPage "CEM List";
        Value: Text;
    begin
        Help.Setup(Source, 'codes', Mode);
        List.OpenEdit();
        List.New();
        List."Code".SetValue('R9');
        asserterror begin
            List.Ref.Lookup();
            O.Observe('returned', 'value=' + List.Ref.Value() + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            if CloseAfter then begin
                List.Close();
                O.Observe('closed', Cfg.Peek() + '| ' + Help.Names());
            end;
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        if not CloseAfter then
            if TryReadRef(List, Value) then
                O.Observe('fieldAfter', Value)
            else
                O.ObserveError('fieldAfter');
        Cfg.Quiet();
    end;

    local procedure SeedY(Rows: Integer; Mode: Integer; Source: Text; Scope: Text)
    var
        RowY: Record "CEM Row Y";
        CodeN: Record "CEM Code N";
        i: Integer;
    begin
        Help.Setup(Source, Scope, Mode);
        RowY.DeleteAll();
        CodeN.DeleteAll();
        RowY."Code" := 'Y1';
        RowY.Name := 'start';
        RowY.Insert();
        for i := 1 to Rows do begin
            CodeN."Code" := 'N' + Format(i);
            CodeN.Insert();
        end;
        Commit();
    end;

    [TryFunction]
    local procedure TryReadRefY(var List: TestPage "CEM List Y"; var Result: Text)
    begin
        Result := List.Ref.Value();
    end;

    local procedure LookupBareNew(var O: Codeunit "Probe Observer"; Kind: Text; Mode: Integer)
    var
        RowY: Record "CEM Row Y";
        List: TestPage "CEM List Y";
        Value: Text;
    begin
        SeedY(3, Mode, 'none', 'codesN');
        if Kind = 'empty' then
            RowY.DeleteAll();
        if Kind = 'next' then begin
            RowY."Code" := 'Y2';
            RowY.Name := 'second';
            RowY.Insert();
        end;
        Commit();
        if Kind = 'opennew' then
            List.OpenNew()
        else
            List.OpenEdit();
        if Kind = 'next' then
            List.Next();
        if Kind <> 'opennew' then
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

    [TryFunction]
    local procedure TryReadE(var List: TestPage "CEM List Y E"; var Result: Text)
    begin
        Result := List.Ref.Value() + ' name=' + List.Name.Value();
    end;

    local procedure LookupBareNewE(var O: Codeunit "Probe Observer"; Mode: Integer)
    var
        List: TestPage "CEM List Y E";
        Closed: Boolean;
        Value: Text;
    begin
        SeedY(3, Mode, 'insrec', 'listyE');
        List.OpenEdit();
        List.New();
        List."Code".SetValue('Y9');
        asserterror begin
            List.Ref.Lookup();
            O.Observe('returned', 'value=' + List.Ref.Value() + ' name=' + List.Name.Value() + ' | ' + Cfg.Peek() + '| ' + NamesY());
            Closed := true;
            List.Close();
            O.Observe('closed', Cfg.Peek() + '| ' + NamesY());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', NamesY());
        if not Closed then
            if TryReadE(List, Value) then
                O.Observe('fieldAfter', Value)
            else
                O.ObserveError('fieldAfter');
        Cfg.Quiet();
    end;

    local procedure LookupBareNewS(var O: Codeunit "Probe Observer"; Mode: Integer)
    var
        List: TestPage "CEM List Y S";
    begin
        SeedY(3, Mode, 'none', 'listyS');
        List.OpenEdit();
        List.New();
        List."Code".SetValue('Y9');
        asserterror begin
            List.Ref.Lookup();
            O.Observe('returned', 'value=' + List.Ref.Value() + ' name=' + List.Name.Value() + ' | ' + Cfg.Peek() + '| ' + NamesY());
            List.Close();
            O.Observe('closed', Cfg.Peek() + '| ' + NamesY());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', NamesY());
        Cfg.Quiet();
    end;

    // CLAIM: ListField: lookup handler: the handler modified C2 then picked C2, GoToKey C2, then OK.Invoke; the field is blank; the list is opened with OpenEdit and the code table holds C1 and C2.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_Rows2HandlerPicksC2Ok_RowChanged()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlainRows(O, 31, 2, false);
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed');
        O.Expect('closed', 'Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=changed');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler: the handler deleted C2 then picked C2, GoToKey C2, then OK.Invoke; the field is blank; the list is opened with OpenEdit and the code table holds C1 and C2.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_Rows2HandlerPicksC2Ok_RowDeleted()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlainRows(O, 32, 2, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestValidation');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler: the handler inserted a row C15 then picked C2, GoToKey C2, then OK.Invoke; the field is blank; the list is opened with OpenEdit and the code table holds C1 and C2.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_Rows2HandlerPicksC2Ok_RowInserted()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlainRows(O, 33, 2, false);
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C15=inserted C2=second');
        O.Expect('closed', 'Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C15=inserted C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField: lookup handler: the handler deleted C1 then picked C2, GoToKey C2, then OK.Invoke; the field is blank; the list is opened with OpenEdit and the code table holds C1 and C2.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListField_Lookup_Rows2HandlerPicksC2Ok_RowFirstRowDeleted()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlainRows(O, 34, 2, false);
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C2=second');
        O.Expect('closed', 'Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField of a list opened with OpenView: lookup handler: the handler modified C2 then picked C2, GoToKey C2, then OK.Invoke; the field is blank; the code table holds C1 and C2.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerPicksC2Ok_RowChanged()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlainRows(O, 31, 2, true);
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed');
        O.Expect('closed', 'Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=changed');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField of a list opened with OpenView: lookup handler: the handler deleted C2 then picked C2, GoToKey C2, then OK.Invoke; the field is blank; the code table holds C1 and C2.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerPicksC2Ok_RowDeleted()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlainRows(O, 32, 2, true);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestValidation');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField of a list opened with OpenView: lookup handler: the handler inserted a row C15 then picked C2, GoToKey C2, then OK.Invoke; the field is blank; the code table holds C1 and C2.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerPicksC2Ok_RowInserted()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlainRows(O, 33, 2, true);
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C15=inserted C2=second');
        O.Expect('closed', 'Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C15=inserted C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField of a list opened with OpenView: lookup handler: the handler deleted C1 then picked C2, GoToKey C2, then OK.Invoke; the field is blank; the code table holds C1 and C2.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows2HandlerPicksC2Ok_RowFirstRowDeleted()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlainRows(O, 34, 2, true);
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C2=second');
        O.Expect('closed', 'Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C2=second');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField of a list opened with OpenView: lookup handler: the handler modified C2 then picked C2, GoToKey C2, then OK.Invoke; the field is blank; the code table holds C1, C2 and C3.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerPicksC2Ok_RowChanged()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlainRows(O, 31, 3, true);
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C2=changed C3=third');
        O.Expect('closed', 'Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C2=changed C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField of a list opened with OpenView: lookup handler: the handler deleted C2 then picked C2, GoToKey C2, then OK.Invoke; the field is blank; the code table holds C1, C2 and C3.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerPicksC2Ok_RowDeleted()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlainRows(O, 32, 3, true);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestValidation');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField of a list opened with OpenView: lookup handler: the handler inserted a row C15 then picked C2, GoToKey C2, then OK.Invoke; the field is blank; the code table holds C1, C2 and C3.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerPicksC2Ok_RowInserted()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlainRows(O, 33, 3, true);
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C1=first C15=inserted C2=second C3=third');
        O.Expect('closed', 'Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C1=first C15=inserted C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField of a list opened with OpenView: lookup handler: the handler deleted C1 then picked C2, GoToKey C2, then OK.Invoke; the field is blank; the code table holds C1, C2 and C3.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldOpenView_Lookup_Rows3HandlerPicksC2Ok_RowFirstRowDeleted()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlainRows(O, 34, 3, true);
        O.Expect('returned', 'value=C2 | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2 codes: C2=second C3=third');
        O.Expect('closed', 'Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; | R1=start/C2 (1 rows) L1=1 L2=2 codes: C2=second C3=third');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; M-list start; T-mod R1 start; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed: lookup handler OK.Invoke then raises Error.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowErr_HandlerOkThenError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlainNew(O, 'none', 14, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('fieldAfter', 'C1');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed: lookup handler Close() then raises Error.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowErr_HandlerCloseThenError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlainNew(O, 'none', 16, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed: lookup handler raises Error before any close.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowErr_HandlerError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlainNew(O, 'none', 7, false);
        O.Expect('end|text', 'CEM handler error');
        O.Expect('end|code', 'TestWrapped:Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed: lookup handler OK.Invoke on the first row, OnQueryClosePage raises an error, no MessageHandler.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowErr_HandlerOkFirstRow_QueryCloseError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlainNew(O, 'query', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped:MissingUIHandler');
        O.Expect('log', 'Q-codes LookupOK; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed: lookup handler OK.Invoke on the first row, OnQueryClosePage raises an error, with a MessageHandler.
    [Test]
    [HandlerFunctions('CodesPlainModal,CemMessage')]
    procedure ListFieldNewRowErr_HandlerOkFirstRow_QueryCloseErrorMessageHandler()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlainNew(O, 'query', 1, false);
        O.Expect('returned', 'value= | Q-codes LookupOK; Msg CEM query close error; Q-codes LookupOK; Msg CEM query close error; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; Msg CEM query close error; Q-codes LookupOK; Msg CEM query close error; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed: lookup handler OK.Invoke on the first row, OnClosePage raises an error.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowErr_HandlerOkFirstRow_ClosePageError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlainNew(O, 'close', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed: lookup handler Close(), OnClosePage raises an error.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowErr_HandlerClose_ClosePageError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlainNew(O, 'close', 3, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed: lookup handler OK.Invoke on the first row, OnClosePage asks a Confirm nobody handles.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowErr_HandlerOkFirstRow_ClosePageConfirmUnhandled()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlainNew(O, 'confirm', 1, false);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'Q-codes LookupOK; C-codes; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed: lookup handler returns without closing, no error anywhere; the list is closed with Close() after the lookup returned.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowEnd_Lookup_HandlerReturns_Closed()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlainNew(O, 'none', 0, true);
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('closed', 'Q-codes LookupOK; C-codes; I-list ; T-ins R9 ; Q-list OK; C-list; | R1=start/ R9=/ (2 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; I-list ; T-ins R9 ; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed: lookup handler Cancel.Invoke, no error anywhere; the list is closed with Close() after the lookup returned.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowEnd_Lookup_HandlerCancel_Closed()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlainNew(O, 'none', 2, true);
        O.Expect('returned', 'value= | I-list ; T-ins R9 ; Q-codes LookupOK; C-codes; | R1=start/ R9=/ (2 rows) L1=1 L2=2');
        O.Expect('closed', 'I-list ; T-ins R9 ; Q-codes LookupOK; C-codes; Q-list OK; C-list; | R1=start/ R9=/ (2 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'I-list ; T-ins R9 ; Q-codes LookupOK; C-codes; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed: lookup handler OK.Invoke on the first row, no error anywhere; the list is closed with Close() after the lookup returned.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowEnd_Lookup_HandlerOkFirstRow_Closed()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlainNew(O, 'none', 1, true);
        O.Expect('returned', 'value=C1 | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('closed', 'Q-codes LookupOK; C-codes; I-list ; T-ins R9 ; Q-list OK; C-list; | R1=start/ R9=/C1 (2 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; I-list ; T-ins R9 ; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListField on a new row of a list opened with OpenEdit, key R9 typed: lookup handler Close(), no error anywhere; the list is closed with Close() after the lookup returned.
    [Test]
    [HandlerFunctions('CodesPlainModal')]
    procedure ListFieldNewRowEnd_Lookup_HandlerClose_Closed()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupPlainNew(O, 'none', 3, true);
        O.Expect('returned', 'value= | Q-codes LookupOK; C-codes; | R1=start/ (1 rows) L1=1 L2=2');
        O.Expect('closed', 'Q-codes LookupOK; C-codes; I-list ; T-ins R9 ; Q-list OK; C-list; | R1=start/ R9=/ (2 rows) L1=1 L2=2');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'Q-codes LookupOK; C-codes; I-list ; T-ins R9 ; Q-list OK; C-list; ');
        O.Expect('rows', 'R1=start/ (1 rows) L1=1 L2=2');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit whose origin page has an OnInsertRecord that raises an error, 3 related rows, lookup handler Cancel.Invoke, then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowInsErr_Lookup_Rows3HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBareNewE(O, 2);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestValidation');
        O.Expect('log', 'I-listyE  ; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Expect('fieldAfter', ' name=');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit whose origin page has an OnInsertRecord that raises an error, 3 related rows, lookup handler OK.Invoke on the first row, then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowInsErr_Lookup_Rows3HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBareNewE(O, 1);
        O.Expect('returned', 'value=N1 name= | | Y1=start (1 rows)');
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'I-listyE  N1; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit whose origin page has an OnInsertRecord that sets the field Name, 3 related rows, lookup handler Cancel.Invoke, then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowInsSet_Lookup_Rows3HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBareNewS(O, 2);
        O.Expect('returned', 'value= name=set-by-insert | I-listyS  ; | Y1=start Y9=set-by-insert (2 rows)');
        O.Expect('closed', 'I-listyS  ; Q-listyS OK; C-listyS; | Y1=start Y9=set-by-insert (2 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'I-listyS  ; Q-listyS OK; C-listyS; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit whose origin page has an OnInsertRecord that sets the field Name, 3 related rows, lookup handler OK.Invoke on the first row, then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowInsSet_Lookup_Rows3HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBareNewS(O, 1);
        O.Expect('returned', 'value=N1 name= | | Y1=start (1 rows)');
        O.Expect('closed', 'I-listyS  N1; Q-listyS OK; C-listyS; | Y1=start Y9=set-by-insert Ref=N1 (2 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'I-listyS  N1; Q-listyS OK; C-listyS; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit over an empty table, New() called, 3 related rows, lookup handler OK.Invoke on the first row, then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowEmpty_Lookup_Rows3HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBareNew(O, 'empty', 1);
        O.Expect('returned', 'value=N1 | | (0 rows)');
        O.Expect('closed', 'I-listy  N1; Q-listy OK; C-listy; | Y9= Ref=N1 (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'I-listy  N1; Q-listy OK; C-listy; ');
        O.Expect('rows', '(0 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit over an empty table, New() called, 3 related rows, lookup handler Cancel.Invoke, then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowEmpty_Lookup_Rows3HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBareNew(O, 'empty', 2);
        O.Expect('returned', 'value= | I-listy  ; | Y9= (1 rows)');
        O.Expect('closed', 'I-listy  ; Q-listy OK; C-listy; | Y9= (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'I-listy  ; Q-listy OK; C-listy; ');
        O.Expect('rows', '(0 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit over two stored rows, Next() then New() called, 3 related rows, lookup handler OK.Invoke on the first row, then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowAfterNext_Lookup_Rows3HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBareNew(O, 'next', 1);
        O.Expect('returned', 'value=N1 | | Y1=start Y2=second (2 rows)');
        O.Expect('closed', 'I-listy  N1; Q-listy OK; C-listy; | Y1=start Y2=second Y9= Ref=N1 (3 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'I-listy  N1; Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start Y2=second (2 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit over two stored rows, Next() then New() called, 3 related rows, lookup handler Cancel.Invoke, then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowAfterNext_Lookup_Rows3HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBareNew(O, 'next', 2);
        O.Expect('returned', 'value= | I-listy  ; | Y1=start Y2=second Y9= (3 rows)');
        O.Expect('closed', 'I-listy  ; Q-listy OK; C-listy; | Y1=start Y2=second Y9= (3 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'I-listy  ; Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start Y2=second (2 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenNew over one stored row, 3 related rows, lookup handler OK.Invoke on the first row, then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowOpenNew_Lookup_Rows3HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBareNew(O, 'opennew', 1);
        O.Expect('returned', 'value=N1 | | Y1=start (1 rows)');
        O.Expect('closed', 'I-listy  N1; Q-listy OK; C-listy; | Y1=start Y9= Ref=N1 (2 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'I-listy  N1; Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBare: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenNew over one stored row, 3 related rows, lookup handler Cancel.Invoke, then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowOpenNew_Lookup_Rows3HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupBareNew(O, 'opennew', 2);
        O.Expect('returned', 'value= | I-listy  ; | Y1=start Y9= (2 rows)');
        O.Expect('closed', 'I-listy  ; Q-listy OK; C-listy; | Y1=start Y9= (2 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'I-listy  ; Q-listy OK; C-listy; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    [ModalPageHandler]
    procedure CodesPlainModal(var P: TestPage "CEM Codes")
    var
        CodeRec: Record "CEM Code";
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
            14:
                begin
                    P.OK().Invoke();
                    Error('CEM handler error');
                end;
            16:
                begin
                    P.Close();
                    Error('CEM handler error');
                end;
            31:
                begin
                    CodeRec.Get('C2');
                    CodeRec.Description := 'changed';
                    CodeRec.Modify();
                    P.GoToKey('C2');
                    P.OK().Invoke();
                end;
            32:
                begin
                    CodeRec.Get('C2');
                    CodeRec.Delete();
                    P.GoToKey('C2');
                    P.OK().Invoke();
                end;
            33:
                begin
                    CodeRec."Code" := 'C15';
                    CodeRec.Description := 'inserted';
                    CodeRec.Insert();
                    P.GoToKey('C2');
                    P.OK().Invoke();
                end;
            34:
                begin
                    CodeRec.Get('C1');
                    CodeRec.Delete();
                    P.GoToKey('C2');
                    P.OK().Invoke();
                end;
        end;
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
        end;
    end;

    [MessageHandler]
    procedure CemMessage(Message: Text[1024])
    begin
        Cfg.Add('Msg ' + Message);
    end;
}
