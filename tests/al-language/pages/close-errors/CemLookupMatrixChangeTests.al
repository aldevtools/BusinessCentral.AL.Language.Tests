// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-triggers
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); the CEM fixtures of CemFixtures.al and CemLookupPageCodeFixtures.al, CemLookupBarePageTests.al
// Area: errors and unhandled UI when a page closes, the lookup of a TableRelation field from a List page. This file: the lookup page D ("CEM List X",
//   OpenEdit, a blank field) when the handler changes the related table before or after GoToKey, and the lookup of a bare lookup page ("CEM Codes N",
//   no trigger) from a new row (key Y9 typed) of a List ("CEM List Y T") whose page or table has code of its own: OnInsertRecord raises an Error,
//   sets Name or exits false, the table's OnInsert raises an Error or sets Name, and the copy without any (the same facts as "CEM List Y"). Each
//   test states its cell in the CLAIM line and asserts the observations of CemLookupMatrixGotoTests.al ('returned', 'closed', 'end|text',
//   'end|code', 'log', 'rows', 'fieldAfter'); for page D 'returned' and 'closed' end with the code table; the draft cells assert 'I-listyT' (the
//   page's OnInsertRecord) and 'T-insyT' (the table's OnInsert).
// Facts: Page D, a changed code table, GoToKey and OK.Invoke: modifying a row changes nothing (the field holds the picked code, the List page stores it
//   at its close); deleting the picked row (before or after GoToKey) ends the call with TestValidation (the field value is no row) and nothing is
//   written; deleting the other row changes nothing. The same for the first and for the second row. A new row of a bare lookup: OK.Invoke, a
//   return and Close() store the row at the List page's close, Cancel.Invoke stores it inside the lookup call (OnInsertRecord then the table's
//   OnInsert run in the call). OnInsertRecord raising: a return, OK.Invoke and Close() end with TestWrapped at the List page's close, Cancel.Invoke
//   ends the lookup call with TestValidation. OnInsertRecord exiting false: nothing is stored and no error for a return, OK.Invoke and Close();
//   Cancel.Invoke ends with TestValidation. The table's OnInsert raising: as OnInsertRecord raising. OnInsertRecord or the table's OnInsert
//   setting Name: the row is stored with that Name; right after Cancel.Invoke the page shows it.
//   After a failed Cancel.Invoke on the bare lookup (the field read, then List.Close() and the test end with the List left open): with the origin page's OnInsertRecord raising or the
//   table's OnInsert raising, List.Close() comes back and runs no trigger (no OnQueryClosePage, no OnClosePage) and the test end runs none; with OnInsertRecord exiting false
//   List.Close() and the test end run OnQueryClosePage and OnClosePage ('Q-listyT OK; C-listyT;'). Nothing is stored in any of them.
// local object: the lookup pages need switchable code of their own (CemLookupPageCodeFixtures.al, CemLookupBarePageTests.al)
// BC versions: measured on 29.0 (two observe runs); 27.5 and 28.5 by CI
// File: Lookup of a TableRelation field: page D with a changed related table and the new row of a bare lookup (al-runner issue 10499).

table 99751 "CEM Row Y T"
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

    trigger OnInsert()
    var
        Cfg: Codeunit "CEM Cfg";
        Sw: Codeunit "CEM Draft Switch";
    begin
        Cfg.Add('T-insyT ' + Rec."Code" + ' ' + Rec.Name + ' ' + Rec.Ref);
        case Sw.Kind() of
            'err':
                Error('CEM table insert refused');
            'set':
                Rec.Name := 'set-by-table-insert';
        end;
    end;
}

page 99752 "CEM List Y T"
{
    PageType = List;
    SourceTable = "CEM Row Y T";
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
        Sw: Codeunit "CEM Draft Switch";

    trigger OnModifyRecord(): Boolean
    begin
        Cfg.ModRec('listyT', Rec.Name + ' ' + Rec.Ref);
        exit(true);
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Cfg.InsRec('listyT', Rec.Name + ' ' + Rec.Ref);
        case Sw.Kind() of
            'lset':
                Rec.Name := 'set-by-page-insert';
            'false':
                exit(false);
        end;
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Query('listyT', CloseAction));
    end;

    trigger OnClosePage()
    begin
        Cfg.Closed('listyT');
    end;
}

codeunit 99753 "CEM Draft Switch"
{
    SingleInstance = true;

    var
        KindOf: Text;

    procedure Set(NewKind: Text)
    begin
        KindOf := NewKind;
    end;

    procedure Kind(): Text
    begin
        exit(KindOf);
    end;
}


codeunit 99749 "CEM Lookup Matrix Change Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Mx: Codeunit "CEM Lookup Matrix Help";
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Sw: Codeunit "CEM Draft Switch";
        CodeOnly: Boolean;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler modifies the second code row before GoToKey to the second row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_DSecondModifiesBeforeGoToSecondOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'none', 51, true);
        O.Expect('returned', 'value=D2 | O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; | X1=start (1 rows) codes: D1= D2=changed D3=');
        O.Expect('closed', 'O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; | X1=start RefD=D2 (1 rows) codes: D1= D2=changed D3=');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler modifies the second code row after GoToKey to the second row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_DSecondModifiesAfterGoToSecondOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'none', 52, true);
        O.Expect('returned', 'value=D2 | O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; | X1=start (1 rows) codes: D1= D2=changed D3=');
        O.Expect('closed', 'O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; | X1=start RefD=D2 (1 rows) codes: D1= D2=changed D3=');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler deletes the second code row before GoToKey to the second row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_DSecondDeletesBeforeGoToSecondOk_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'none', 53, true);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestValidation');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler deletes the second code row after GoToKey to the second row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_DSecondDeletesAfterGoToSecondOk_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'none', 54, true);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestValidation');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler modifies the second code row before GoToKey to the first row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_DSecondModifiesBeforeGoToFirstOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'none', 61, true);
        O.Expect('returned', 'value=D1 | O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; | X1=start (1 rows) codes: D1= D2=changed D3=');
        O.Expect('closed', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; | X1=start RefD=D1 (1 rows) codes: D1= D2=changed D3=');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler modifies the second code row after GoToKey to the first row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_DSecondModifiesAfterGoToFirstOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'none', 62, true);
        O.Expect('returned', 'value=D1 | O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; | X1=start (1 rows) codes: D1= D2=changed D3=');
        O.Expect('closed', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; | X1=start RefD=D1 (1 rows) codes: D1= D2=changed D3=');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler deletes the second code row before GoToKey to the first row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_DSecondDeletesBeforeGoToFirstOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'none', 63, true);
        O.Expect('returned', 'value=D1 | O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; | X1=start (1 rows) codes: D1= D3=');
        O.Expect('closed', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; | X1=start RefD=D1 (1 rows) codes: D1= D3=');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler deletes the second code row after GoToKey to the first row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_DSecondDeletesAfterGoToFirstOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'none', 64, true);
        O.Expect('returned', 'value=D1 | O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; | X1=start (1 rows) codes: D1= D3=');
        O.Expect('closed', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; | X1=start RefD=D1 (1 rows) codes: D1= D3=');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler modifies the first code row before GoToKey to the second row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_DFirstModifiesBeforeGoToSecondOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'none', 71, true);
        O.Expect('returned', 'value=D2 | O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; | X1=start (1 rows) codes: D1=changed D2= D3=');
        O.Expect('closed', 'O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; | X1=start RefD=D2 (1 rows) codes: D1=changed D2= D3=');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler modifies the first code row after GoToKey to the second row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_DFirstModifiesAfterGoToSecondOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'none', 72, true);
        O.Expect('returned', 'value=D2 | O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; | X1=start (1 rows) codes: D1=changed D2= D3=');
        O.Expect('closed', 'O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; | X1=start RefD=D2 (1 rows) codes: D1=changed D2= D3=');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler deletes the first code row before GoToKey to the second row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_DFirstDeletesBeforeGoToSecondOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'none', 73, true);
        O.Expect('returned', 'value=D2 | O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; | X1=start (1 rows) codes: D2= D3=');
        O.Expect('closed', 'O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; | X1=start RefD=D2 (1 rows) codes: D2= D3=');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler deletes the first code row after GoToKey to the second row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_DFirstDeletesAfterGoToSecondOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'none', 74, true);
        O.Expect('returned', 'value=D2 | O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; | X1=start (1 rows) codes: D2= D3=');
        O.Expect('closed', 'O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; | X1=start RefD=D2 (1 rows) codes: D2= D3=');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D2; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler modifies the first code row before GoToKey to the first row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_DFirstModifiesBeforeGoToFirstOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'none', 81, true);
        O.Expect('returned', 'value=D1 | O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; | X1=start (1 rows) codes: D1=changed D2= D3=');
        O.Expect('closed', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; | X1=start RefD=D1 (1 rows) codes: D1=changed D2= D3=');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler modifies the first code row after GoToKey to the first row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_DFirstModifiesAfterGoToFirstOk_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'none', 82, true);
        O.Expect('returned', 'value=D1 | O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; | X1=start (1 rows) codes: D1=changed D2= D3=');
        O.Expect('closed', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; | X1=start RefD=D1 (1 rows) codes: D1=changed D2= D3=');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; R:D1; Q-codesD LookupOK; C-codesD; Q-listx OK; C-listx; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler deletes the first code row before GoToKey to the first row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_DFirstDeletesBeforeGoToFirstOk_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'none', 83, true);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestValidation');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    // CLAIM: ListFieldPageD: page D (OnOpenPage, OnAfterGetRecord, OnAfterGetCurrRecord), from the repeater of a List page opened with OpenEdit, the field is blank, lookup handler deletes the first code row after GoToKey to the first row, then OK.Invoke.
    [Test]
    [HandlerFunctions('CodesDModal')]
    procedure ListFieldMxD_Lookup_DFirstDeletesAfterGoToFirstOk_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        Mx.Lookup(O, 'D', 'none', 84, true);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestValidation');
        O.Expect('log', 'O-codesD; R:D1; R:D2; R:D3; Q-codesD LookupOK; C-codesD; ');
        O.Expect('rows', 'X1=start (1 rows)');
        O.Expect('fieldAfter', '');
        O.Verify();
    end;

    [TryFunction]
    local procedure TryReadT(var List: TestPage "CEM List Y T"; var Result: Text)
    begin
        Result := List.Ref.Value() + ' name=' + List.Name.Value();
    end;

    local procedure NamesT() Result: Text
    var
        RowT: Record "CEM Row Y T";
    begin
        if RowT.FindSet() then
            repeat
                Result += RowT."Code" + '=' + RowT.Name;
                if RowT.Ref <> '' then
                    Result += ' Ref=' + RowT.Ref;
                Result += ' ';
            until RowT.Next() = 0;
        Result += '(' + Format(RowT.Count()) + ' rows)';
    end;

    [TryFunction]
    local procedure TryCloseT(var List: TestPage "CEM List Y T")
    begin
        List.Close();
    end;

    local procedure SeedT(Kind: Text; Mode: Integer)
    var
        RowT: Record "CEM Row Y T";
        CodeN: Record "CEM Code N";
        Source: Text;
        i: Integer;
    begin
        Source := 'none';
        if Kind = 'insrec' then
            Source := 'insrec';
        Help.Setup(Source, 'listyT', Mode);
        RowT.DeleteAll();
        CodeN.DeleteAll();
        RowT."Code" := 'Y1';
        RowT.Name := 'start';
        RowT.Insert();
        for i := 1 to 3 do begin
            CodeN."Code" := 'N' + Format(i);
            CodeN.Insert();
        end;
        Commit();
        Cfg.Take();
        Sw.Set(Kind);
    end;

    // The lookup ends with an error; then the field is read, the List page is closed again, and the log and the rows are read after that close.
    local procedure LookupDraftTThenClose(var O: Codeunit "Probe Observer"; Kind: Text; Mode: Integer)
    var
        List: TestPage "CEM List Y T";
        Value: Text;
    begin
        SeedT(Kind, Mode);
        List.OpenEdit();
        List.New();
        List."Code".SetValue('Y9');
        asserterror begin
            List.Ref.Lookup();
            Error('CEM_NO_ERROR');
        end;
        O.Observe('end|code', GetLastErrorCode());
        ClearLastError();
        O.Observe('log', Cfg.Take());
        O.Observe('rows', NamesT());
        if TryReadT(List, Value) then
            O.Observe('fieldAfter', Value)
        else
            O.ObserveError('fieldAfter');
        if TryCloseT(List) then
            O.Observe('closeAfter', 'ok')
        else begin
            O.Observe('closeAfter|code', GetLastErrorCode());
            ClearLastError();
        end;
        O.Observe('logAfterClose', Cfg.Take());
        O.Observe('rowsAfterClose', NamesT());
        Sw.Set('none');
        Cfg.Quiet();
    end;

    // The List page is a local variable and is not closed by the test; the next test reads what ran when the test ended.
    local procedure LookupDraftTOpen(var O: Codeunit "Probe Observer"; Kind: Text; Mode: Integer)
    var
        List: TestPage "CEM List Y T";
    begin
        SeedT(Kind, Mode);
        List.OpenEdit();
        List.New();
        List."Code".SetValue('Y9');
        asserterror begin
            List.Ref.Lookup();
            Error('CEM_NO_ERROR');
        end;
        O.Observe('end|code', GetLastErrorCode());
        ClearLastError();
        O.Observe('log', Cfg.Peek());
        Cfg.Add('test ends');
    end;

    local procedure ReadAfterTestEndT(var O: Codeunit "Probe Observer")
    begin
        O.Observe('logAfterTestEnd', Cfg.Take());
        O.Observe('rowsAfterTestEnd', NamesT());
        Sw.Set('none');
        Cfg.Quiet();
    end;

    // Kind: none (no code of its own), insrec (the page's OnInsertRecord raises an Error), lset (it sets Name), false (it exits false), err (the table's OnInsert raises an Error), set (the table's OnInsert sets Name).
    local procedure LookupDraftT(var O: Codeunit "Probe Observer"; Kind: Text; Mode: Integer)
    var
        RowT: Record "CEM Row Y T";
        CodeN: Record "CEM Code N";
        List: TestPage "CEM List Y T";
        Closed: Boolean;
        Value: Text;
        Source: Text;
        i: Integer;
    begin
        Source := 'none';
        if Kind = 'insrec' then
            Source := 'insrec';
        Help.Setup(Source, 'listyT', Mode);
        RowT.DeleteAll();
        CodeN.DeleteAll();
        RowT."Code" := 'Y1';
        RowT.Name := 'start';
        RowT.Insert();
        for i := 1 to 3 do begin
            CodeN."Code" := 'N' + Format(i);
            CodeN.Insert();
        end;
        Commit();
        Cfg.Take();
        Sw.Set(Kind);
        List.OpenEdit();
        List.New();
        List."Code".SetValue('Y9');
        asserterror begin
            List.Ref.Lookup();
            O.Observe('returned', 'value=' + List.Ref.Value() + ' name=' + List.Name.Value() + ' | ' + Cfg.Peek() + '| ' + NamesT());
            Closed := true;
            List.Close();
            O.Observe('closed', Cfg.Peek() + '| ' + NamesT());
            Error('CEM_NO_ERROR');
        end;
        if CodeOnly then begin
            O.Observe('end|code', GetLastErrorCode());
            ClearLastError();
            CodeOnly := false;
        end else
            O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', NamesT());
        if not Closed then
            if TryReadT(List, Value) then
                O.Observe('fieldAfter', Value)
            else
                O.ObserveError('fieldAfter');
        Sw.Set('none');
        Cfg.Quiet();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the origin page and its table have no code of their own beyond logging, lookup handler returns without closing, then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowNone_Lookup_Rows3HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraftT(O, 'none', 0);
        O.Expect('returned', 'value= name= | | Y1=start (1 rows)');
        O.Expect('closed', 'I-listyT  ; T-insyT Y9  ; Q-listyT OK; C-listyT; | Y1=start Y9= (2 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'I-listyT  ; T-insyT Y9  ; Q-listyT OK; C-listyT; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the origin page and its table have no code of their own beyond logging, lookup handler OK.Invoke on the first row, then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowNone_Lookup_Rows3HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraftT(O, 'none', 1);
        O.Expect('returned', 'value=N1 name= | | Y1=start (1 rows)');
        O.Expect('closed', 'I-listyT  N1; T-insyT Y9  N1; Q-listyT OK; C-listyT; | Y1=start Y9= Ref=N1 (2 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'I-listyT  N1; T-insyT Y9  N1; Q-listyT OK; C-listyT; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the origin page and its table have no code of their own beyond logging, lookup handler Cancel.Invoke, then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowNone_Lookup_Rows3HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraftT(O, 'none', 2);
        O.Expect('returned', 'value= name= | I-listyT  ; T-insyT Y9  ; | Y1=start Y9= (2 rows)');
        O.Expect('closed', 'I-listyT  ; T-insyT Y9  ; Q-listyT OK; C-listyT; | Y1=start Y9= (2 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'I-listyT  ; T-insyT Y9  ; Q-listyT OK; C-listyT; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the origin page and its table have no code of their own beyond logging, lookup handler Close(), then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowNone_Lookup_Rows3HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraftT(O, 'none', 3);
        O.Expect('returned', 'value= name= | | Y1=start (1 rows)');
        O.Expect('closed', 'I-listyT  ; T-insyT Y9  ; Q-listyT OK; C-listyT; | Y1=start Y9= (2 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'I-listyT  ; T-insyT Y9  ; Q-listyT OK; C-listyT; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the origin page's OnInsertRecord raises an Error, lookup handler returns without closing, then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowPageInsertError_Lookup_Rows3HandlerReturns_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraftT(O, 'insrec', 0);
        O.Expect('returned', 'value= name= | | Y1=start (1 rows)');
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'I-listyT  ; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the origin page's OnInsertRecord raises an Error, lookup handler OK.Invoke on the first row, then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowPageInsertError_Lookup_Rows3HandlerOkFirstRow_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraftT(O, 'insrec', 1);
        O.Expect('returned', 'value=N1 name= | | Y1=start (1 rows)');
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'I-listyT  N1; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the origin page's OnInsertRecord raises an Error, lookup handler Cancel.Invoke, then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowPageInsertError_Lookup_Rows3HandlerCancel_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraftT(O, 'insrec', 2);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestValidation');
        O.Expect('log', 'I-listyT  ; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Expect('fieldAfter', ' name=');
        O.Verify();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the origin page's OnInsertRecord raises an Error, lookup handler Close(), then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowPageInsertError_Lookup_Rows3HandlerClose_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraftT(O, 'insrec', 3);
        O.Expect('returned', 'value= name= | | Y1=start (1 rows)');
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'I-listyT  ; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the origin page's OnInsertRecord sets the field Name, lookup handler returns without closing, then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowPageInsertSetsName_Lookup_Rows3HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraftT(O, 'lset', 0);
        O.Expect('returned', 'value= name= | | Y1=start (1 rows)');
        O.Expect('closed', 'I-listyT  ; T-insyT Y9 set-by-page-insert ; Q-listyT OK; C-listyT; | Y1=start Y9=set-by-page-insert (2 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'I-listyT  ; T-insyT Y9 set-by-page-insert ; Q-listyT OK; C-listyT; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the origin page's OnInsertRecord sets the field Name, lookup handler OK.Invoke on the first row, then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowPageInsertSetsName_Lookup_Rows3HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraftT(O, 'lset', 1);
        O.Expect('returned', 'value=N1 name= | | Y1=start (1 rows)');
        O.Expect('closed', 'I-listyT  N1; T-insyT Y9 set-by-page-insert N1; Q-listyT OK; C-listyT; | Y1=start Y9=set-by-page-insert Ref=N1 (2 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'I-listyT  N1; T-insyT Y9 set-by-page-insert N1; Q-listyT OK; C-listyT; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the origin page's OnInsertRecord sets the field Name, lookup handler Cancel.Invoke, then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowPageInsertSetsName_Lookup_Rows3HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraftT(O, 'lset', 2);
        O.Expect('returned', 'value= name=set-by-page-insert | I-listyT  ; T-insyT Y9 set-by-page-insert ; | Y1=start Y9=set-by-page-insert (2 rows)');
        O.Expect('closed', 'I-listyT  ; T-insyT Y9 set-by-page-insert ; Q-listyT OK; C-listyT; | Y1=start Y9=set-by-page-insert (2 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'I-listyT  ; T-insyT Y9 set-by-page-insert ; Q-listyT OK; C-listyT; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the origin page's OnInsertRecord sets the field Name, lookup handler Close(), then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowPageInsertSetsName_Lookup_Rows3HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraftT(O, 'lset', 3);
        O.Expect('returned', 'value= name= | | Y1=start (1 rows)');
        O.Expect('closed', 'I-listyT  ; T-insyT Y9 set-by-page-insert ; Q-listyT OK; C-listyT; | Y1=start Y9=set-by-page-insert (2 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'I-listyT  ; T-insyT Y9 set-by-page-insert ; Q-listyT OK; C-listyT; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the origin page's OnInsertRecord exits false, lookup handler returns without closing, then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowPageInsertFalse_Lookup_Rows3HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraftT(O, 'false', 0);
        O.Expect('returned', 'value= name= | | Y1=start (1 rows)');
        O.Expect('closed', 'I-listyT  ; Q-listyT OK; C-listyT; | Y1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'I-listyT  ; Q-listyT OK; C-listyT; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the origin page's OnInsertRecord exits false, lookup handler OK.Invoke on the first row, then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowPageInsertFalse_Lookup_Rows3HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraftT(O, 'false', 1);
        O.Expect('returned', 'value=N1 name= | | Y1=start (1 rows)');
        O.Expect('closed', 'I-listyT  N1; Q-listyT OK; C-listyT; | Y1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'I-listyT  N1; Q-listyT OK; C-listyT; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the origin page's OnInsertRecord exits false, lookup handler Cancel.Invoke, then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowPageInsertFalse_Lookup_Rows3HandlerCancel_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        CodeOnly := true;
        LookupDraftT(O, 'false', 2);
        O.Expect('end|code', 'TestValidation');
        O.Expect('log', 'I-listyT  ; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Expect('fieldAfter', ' name=');
        O.Verify();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the origin page's OnInsertRecord exits false, lookup handler Close(), then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowPageInsertFalse_Lookup_Rows3HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraftT(O, 'false', 3);
        O.Expect('returned', 'value= name= | | Y1=start (1 rows)');
        O.Expect('closed', 'I-listyT  ; Q-listyT OK; C-listyT; | Y1=start (1 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'I-listyT  ; Q-listyT OK; C-listyT; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the table's OnInsert raises an Error, lookup handler returns without closing, then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowTableInsertError_Lookup_Rows3HandlerReturns_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraftT(O, 'err', 0);
        O.Expect('returned', 'value= name= | | Y1=start (1 rows)');
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'I-listyT  ; T-insyT Y9  ; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the table's OnInsert raises an Error, lookup handler OK.Invoke on the first row, then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowTableInsertError_Lookup_Rows3HandlerOkFirstRow_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraftT(O, 'err', 1);
        O.Expect('returned', 'value=N1 name= | | Y1=start (1 rows)');
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'I-listyT  N1; T-insyT Y9  N1; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the table's OnInsert raises an Error, lookup handler Cancel.Invoke, then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowTableInsertError_Lookup_Rows3HandlerCancel_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraftT(O, 'err', 2);
        O.Ignore('end|text');
        O.Expect('end|code', 'TestValidation');
        O.Expect('log', 'I-listyT  ; T-insyT Y9  ; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Expect('fieldAfter', ' name=');
        O.Verify();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the table's OnInsert raises an Error, lookup handler Close(), then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowTableInsertError_Lookup_Rows3HandlerClose_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraftT(O, 'err', 3);
        O.Expect('returned', 'value= name= | | Y1=start (1 rows)');
        O.Ignore('end|text');
        O.Expect('end|code', 'TestWrapped');
        O.Expect('log', 'I-listyT  ; T-insyT Y9  ; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the table's OnInsert sets the field Name, lookup handler returns without closing, then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowTableInsertSetsName_Lookup_Rows3HandlerReturns_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraftT(O, 'set', 0);
        O.Expect('returned', 'value= name= | | Y1=start (1 rows)');
        O.Expect('closed', 'I-listyT  ; T-insyT Y9  ; Q-listyT OK; C-listyT; | Y1=start Y9=set-by-table-insert (2 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'I-listyT  ; T-insyT Y9  ; Q-listyT OK; C-listyT; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the table's OnInsert sets the field Name, lookup handler OK.Invoke on the first row, then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowTableInsertSetsName_Lookup_Rows3HandlerOkFirstRow_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraftT(O, 'set', 1);
        O.Expect('returned', 'value=N1 name= | | Y1=start (1 rows)');
        O.Expect('closed', 'I-listyT  N1; T-insyT Y9  N1; Q-listyT OK; C-listyT; | Y1=start Y9=set-by-table-insert Ref=N1 (2 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'I-listyT  N1; T-insyT Y9  N1; Q-listyT OK; C-listyT; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the table's OnInsert sets the field Name, lookup handler Cancel.Invoke, then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowTableInsertSetsName_Lookup_Rows3HandlerCancel_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraftT(O, 'set', 2);
        O.Expect('returned', 'value= name=set-by-table-insert | I-listyT  ; T-insyT Y9  ; | Y1=start Y9=set-by-table-insert (2 rows)');
        O.Expect('closed', 'I-listyT  ; T-insyT Y9  ; Q-listyT OK; C-listyT; | Y1=start Y9=set-by-table-insert (2 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'I-listyT  ; T-insyT Y9  ; Q-listyT OK; C-listyT; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the table's OnInsert sets the field Name, lookup handler Close(), then the list is closed with Close().
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowTableInsertSetsName_Lookup_Rows3HandlerClose_NoError()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraftT(O, 'set', 3);
        O.Expect('returned', 'value= name= | | Y1=start (1 rows)');
        O.Expect('closed', 'I-listyT  ; T-insyT Y9  ; Q-listyT OK; C-listyT; | Y1=start Y9=set-by-table-insert (2 rows)');
        O.Expect('end|text', 'CEM_NO_ERROR');
        O.Expect('end|code', 'Dialog');
        O.Expect('log', 'I-listyT  ; T-insyT Y9  ; Q-listyT OK; C-listyT; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the origin page's OnInsertRecord raises an Error, lookup handler Cancel.Invoke, then the field is read, the List page is closed with Close() and the log and rows are read.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowPageInsertError_Lookup_Rows3HandlerCancel_ThenClose_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraftTThenClose(O, 'insrec', 2);
        O.Expect('end|code', 'TestValidation');
        O.Expect('log', 'I-listyT  ; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Expect('fieldAfter', ' name=');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', '');
        O.Expect('rowsAfterClose', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the origin page's OnInsertRecord raises an Error, lookup handler Cancel.Invoke, the List page is not closed by the test (this test observes the call).
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowPageInsertErrorOpenAtTestEnd_Lookup_Rows3HandlerCancel_Write_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraftTOpen(O, 'insrec', 2);
        O.Expect('end|code', 'TestValidation');
        O.Expect('log', 'I-listyT  ; ');
        O.Verify();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the origin page's OnInsertRecord raises an Error, lookup handler Cancel.Invoke, the List page stayed open at the end of the previous test (this test observes what ran when that test ended).
    [Test]
    procedure ListFieldBareNewRowPageInsertErrorOpenAtTestEnd_Lookup_Rows3HandlerCancel_Read()
    var
        O: Codeunit "Probe Observer";
    begin
        ReadAfterTestEndT(O);
        O.Expect('logAfterTestEnd', 'I-listyT  ; test ends; ');
        O.Expect('rowsAfterTestEnd', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the origin page's OnInsertRecord exits false, lookup handler Cancel.Invoke, then the field is read, the List page is closed with Close() and the log and rows are read.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowPageInsertFalse_Lookup_Rows3HandlerCancel_ThenClose_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraftTThenClose(O, 'false', 2);
        O.Expect('end|code', 'TestValidation');
        O.Expect('log', 'I-listyT  ; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Expect('fieldAfter', ' name=');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', 'Q-listyT OK; C-listyT; ');
        O.Expect('rowsAfterClose', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the origin page's OnInsertRecord exits false, lookup handler Cancel.Invoke, the List page is not closed by the test (this test observes the call).
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowPageInsertFalseOpenAtTestEnd_Lookup_Rows3HandlerCancel_Write_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraftTOpen(O, 'false', 2);
        O.Expect('end|code', 'TestValidation');
        O.Expect('log', 'I-listyT  ; ');
        O.Verify();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the origin page's OnInsertRecord exits false, lookup handler Cancel.Invoke, the List page stayed open at the end of the previous test (this test observes what ran when that test ended).
    [Test]
    procedure ListFieldBareNewRowPageInsertFalseOpenAtTestEnd_Lookup_Rows3HandlerCancel_Read()
    var
        O: Codeunit "Probe Observer";
    begin
        ReadAfterTestEndT(O);
        O.Expect('logAfterTestEnd', 'I-listyT  ; test ends; Q-listyT OK; C-listyT; ');
        O.Expect('rowsAfterTestEnd', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the table's OnInsert raises an Error, lookup handler Cancel.Invoke, then the field is read, the List page is closed with Close() and the log and rows are read.
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowTableInsertError_Lookup_Rows3HandlerCancel_ThenClose_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraftTThenClose(O, 'err', 2);
        O.Expect('end|code', 'TestValidation');
        O.Expect('log', 'I-listyT  ; T-insyT Y9  ; ');
        O.Expect('rows', 'Y1=start (1 rows)');
        O.Expect('fieldAfter', ' name=');
        O.Expect('closeAfter', 'ok');
        O.Expect('logAfterClose', '');
        O.Expect('rowsAfterClose', 'Y1=start (1 rows)');
        O.Verify();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the table's OnInsert raises an Error, lookup handler Cancel.Invoke, the List page is not closed by the test (this test observes the call).
    [Test]
    [HandlerFunctions('CodesNModal')]
    procedure ListFieldBareNewRowTableInsertErrorOpenAtTestEnd_Lookup_Rows3HandlerCancel_Write_Error()
    var
        O: Codeunit "Probe Observer";
    begin
        LookupDraftTOpen(O, 'err', 2);
        O.Expect('end|code', 'TestValidation');
        O.Expect('log', 'I-listyT  ; T-insyT Y9  ; ');
        O.Verify();
    end;

    // CLAIM: ListFieldBareDraft: a lookup page with no trigger and a CardPageID, from a new row (key Y9 typed) of a List page opened with OpenEdit, 3 related rows, the table's OnInsert raises an Error, lookup handler Cancel.Invoke, the List page stayed open at the end of the previous test (this test observes what ran when that test ended).
    [Test]
    procedure ListFieldBareNewRowTableInsertErrorOpenAtTestEnd_Lookup_Rows3HandlerCancel_Read()
    var
        O: Codeunit "Probe Observer";
    begin
        ReadAfterTestEndT(O);
        O.Expect('logAfterTestEnd', 'I-listyT  ; T-insyT Y9  ; test ends; ');
        O.Expect('rowsAfterTestEnd', 'Y1=start (1 rows)');
        O.Verify();
    end;


    [ModalPageHandler]
    procedure CodesDModal(var P: TestPage "CEM Codes D")
    begin
        Mx.HandleD(P);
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
}
