// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); the tables and pages of PageRunRecordFixtures.al
// Probe: written against a BC service tier (al-runner pull request 11056); every literal asserted below is what that tier produced.
// Companion of NoSourceListLookupRecord.al, which pins a database Record variable handed to a List page without a SourceTable by an
// explicit page id. This file measures the neighbors: a temporary record, a field argument, a Variant that holds a RecordRef or a
// Record (with and without a row, database and temporary), a Variant that holds nothing, the page types Card, Worksheet and List with
// Editable = true, a List page WITH a SourceTable, and page id 0 resolved from the LookupPageId of the record's table.
// The four call forms (RunModal with the result used, as a statement and in an if, and Page.Run) fail the same everywhere, so one carrier
// (a Record variable, a temporary Record where the file has no database Record cell) carries all four forms and every other carrier one (RunModal with the result used). Cells that open a page and page id 0 keep all forms.
// Cells in this file: page id 0 with a table whose LookupPageId is a List WITH SourceTable of another table (TableIdMismatch), with a
// table whose LookupPageId is the List of its own table (opens), and with a table that has no LookupPageId (the call fails with
// AL:MetadataNotFound, the page object with id 0 does not exist).
// BC versions: 27 to 29 (CI matrix)

codeunit 92674 "LT PRR Id0 Other"
{
    Subtype = Test;

    var
        Lines: Text;

    [ModalPageHandler]
    procedure HandleSrcModal(var P: TestPage "LT PRR List Src")
    begin
        Lines += 'handler modal;';
    end;

    [PageHandler]
    procedure HandleSrcPage(var P: TestPage "LT PRR List Src")
    begin
        Lines += 'handler page;';
    end;

    local procedure Initialize()
    var
        Row: Record "LT PRR Row";
    begin
        Row.DeleteAll();
        Commit();
        Lines := '';
    end;

    [Test]
    procedure Id0OtherSource_Rec_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Other Source";
        Act: Action;
    begin
        Initialize();
        asserterror Act := Page.RunModal(0, Rec);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Id0OtherSource_Rec_RunModalStatement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Other Source";
    begin
        Initialize();
        asserterror Page.RunModal(0, Rec);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Id0OtherSource_Rec_RunModalInIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Other Source";
    begin
        Initialize();
        asserterror if Page.RunModal(0, Rec) = Action::LookupOK then
            Lines += 'if true;'
        else
            Lines += 'if false;';
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Id0OtherSource_Rec_Run_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Other Source";
    begin
        Initialize();
        asserterror Page.Run(0, Rec);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Id0OtherSource_VariantRecord_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Other Source";
        V: Variant;
        Act: Action;
    begin
        Initialize();
        V := Rec;
        asserterror Act := Page.RunModal(0, V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Id0OtherSource_VariantRecord_RunModalStatement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Other Source";
        V: Variant;
    begin
        Initialize();
        V := Rec;
        asserterror Page.RunModal(0, V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Id0OtherSource_VariantRecord_RunModalInIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Other Source";
        V: Variant;
    begin
        Initialize();
        V := Rec;
        asserterror if Page.RunModal(0, V) = Action::LookupOK then
            Lines += 'if true;'
        else
            Lines += 'if false;';
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Id0OtherSource_VariantRecord_Run_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Other Source";
        V: Variant;
    begin
        Initialize();
        V := Rec;
        asserterror Page.Run(0, V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Id0OtherSource_VariantRecordRef_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        RRef: RecordRef;
        V: Variant;
        Act: Action;
    begin
        Initialize();
        RRef.Open(Database::"LT PRR Other Source");
        V := RRef;
        asserterror Act := Page.RunModal(0, V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Id0OtherSource_VariantRecordRef_RunModalStatement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        RRef: RecordRef;
        V: Variant;
    begin
        Initialize();
        RRef.Open(Database::"LT PRR Other Source");
        V := RRef;
        asserterror Page.RunModal(0, V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Id0OtherSource_VariantRecordRef_RunModalInIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        RRef: RecordRef;
        V: Variant;
    begin
        Initialize();
        RRef.Open(Database::"LT PRR Other Source");
        V := RRef;
        asserterror if Page.RunModal(0, V) = Action::LookupOK then
            Lines += 'if true;'
        else
            Lines += 'if false;';
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Id0OtherSource_VariantRecordRef_Run_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        RRef: RecordRef;
        V: Variant;
    begin
        Initialize();
        RRef.Open(Database::"LT PRR Other Source");
        V := RRef;
        asserterror Page.Run(0, V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleSrcModal')]
    procedure Id0Source_Rec_RunModalResultUsed_Opens()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Source";
        Act: Action;
    begin
        Initialize();
        Act := Page.RunModal(0, Rec);
        Observer.Observe('action', Format(Act));
        Observer.Observe('lines', Lines);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('lines', 'handler modal;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleSrcModal')]
    procedure Id0Source_Rec_RunModalStatement_Opens()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Source";
    begin
        Initialize();
        Page.RunModal(0, Rec);
        Observer.Observe('lines', Lines);
        Observer.Expect('lines', 'handler modal;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleSrcModal')]
    procedure Id0Source_Rec_RunModalInIf_Opens()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Source";
    begin
        Initialize();
        if Page.RunModal(0, Rec) = Action::LookupOK then
            Lines += 'if true;'
        else
            Lines += 'if false;';
        Observer.Observe('lines', Lines);
        Observer.Expect('lines', 'handler modal;if false;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleSrcPage')]
    procedure Id0Source_Rec_Run_Opens()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Source";
    begin
        Initialize();
        Page.Run(0, Rec);
        Observer.Observe('lines', Lines);
        Observer.Expect('lines', 'handler page;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleSrcModal')]
    procedure Id0Source_VariantRecord_RunModalResultUsed_Opens()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Source";
        V: Variant;
        Act: Action;
    begin
        Initialize();
        V := Rec;
        Act := Page.RunModal(0, V);
        Observer.Observe('action', Format(Act));
        Observer.Observe('lines', Lines);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('lines', 'handler modal;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleSrcModal')]
    procedure Id0Source_VariantRecord_RunModalStatement_Opens()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Source";
        V: Variant;
    begin
        Initialize();
        V := Rec;
        Page.RunModal(0, V);
        Observer.Observe('lines', Lines);
        Observer.Expect('lines', 'handler modal;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleSrcModal')]
    procedure Id0Source_VariantRecord_RunModalInIf_Opens()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Source";
        V: Variant;
    begin
        Initialize();
        V := Rec;
        if Page.RunModal(0, V) = Action::LookupOK then
            Lines += 'if true;'
        else
            Lines += 'if false;';
        Observer.Observe('lines', Lines);
        Observer.Expect('lines', 'handler modal;if false;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleSrcPage')]
    procedure Id0Source_VariantRecord_Run_Opens()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Source";
        V: Variant;
    begin
        Initialize();
        V := Rec;
        Page.Run(0, V);
        Observer.Observe('lines', Lines);
        Observer.Expect('lines', 'handler page;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleSrcModal')]
    procedure Id0Source_VariantRecordRef_RunModalResultUsed_Opens()
    var
        Observer: Codeunit "Probe Observer";
        RRef: RecordRef;
        V: Variant;
        Act: Action;
    begin
        Initialize();
        RRef.Open(Database::"LT PRR Source");
        V := RRef;
        Act := Page.RunModal(0, V);
        Observer.Observe('action', Format(Act));
        Observer.Observe('lines', Lines);
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('lines', 'handler modal;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleSrcModal')]
    procedure Id0Source_VariantRecordRef_RunModalStatement_Opens()
    var
        Observer: Codeunit "Probe Observer";
        RRef: RecordRef;
        V: Variant;
    begin
        Initialize();
        RRef.Open(Database::"LT PRR Source");
        V := RRef;
        Page.RunModal(0, V);
        Observer.Observe('lines', Lines);
        Observer.Expect('lines', 'handler modal;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleSrcModal')]
    procedure Id0Source_VariantRecordRef_RunModalInIf_Opens()
    var
        Observer: Codeunit "Probe Observer";
        RRef: RecordRef;
        V: Variant;
    begin
        Initialize();
        RRef.Open(Database::"LT PRR Source");
        V := RRef;
        if Page.RunModal(0, V) = Action::LookupOK then
            Lines += 'if true;'
        else
            Lines += 'if false;';
        Observer.Observe('lines', Lines);
        Observer.Expect('lines', 'handler modal;if false;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleSrcPage')]
    procedure Id0Source_VariantRecordRef_Run_Opens()
    var
        Observer: Codeunit "Probe Observer";
        RRef: RecordRef;
        V: Variant;
    begin
        Initialize();
        RRef.Open(Database::"LT PRR Source");
        V := RRef;
        Page.Run(0, V);
        Observer.Observe('lines', Lines);
        Observer.Expect('lines', 'handler page;');
        Observer.Verify();
    end;

    [Test]
    procedure Id0Plain_Rec_RunModalResultUsed_PageIdNotFound()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        Act: Action;
    begin
        Initialize();
        asserterror Act := Page.RunModal(0, Rec);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Ignore('error|text'); // names the calling object (the test runner), not asserted
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Id0Plain_Rec_RunModalStatement_PageIdNotFound()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
    begin
        Initialize();
        asserterror Page.RunModal(0, Rec);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Ignore('error|text'); // names the calling object (the test runner), not asserted
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Id0Plain_Rec_RunModalInIf_PageIdNotFound()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
    begin
        Initialize();
        asserterror if Page.RunModal(0, Rec) = Action::LookupOK then
            Lines += 'if true;'
        else
            Lines += 'if false;';
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Ignore('error|text'); // names the calling object (the test runner), not asserted
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Id0Plain_Rec_Run_PageIdNotFound()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
    begin
        Initialize();
        asserterror Page.Run(0, Rec);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Ignore('error|text'); // names the calling object (the test runner), not asserted
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Id0Plain_VariantRecord_RunModalResultUsed_PageIdNotFound()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        V: Variant;
        Act: Action;
    begin
        Initialize();
        V := Rec;
        asserterror Act := Page.RunModal(0, V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Ignore('error|text'); // names the calling object (the test runner), not asserted
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Id0Plain_VariantRecord_RunModalStatement_PageIdNotFound()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        V: Variant;
    begin
        Initialize();
        V := Rec;
        asserterror Page.RunModal(0, V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Ignore('error|text'); // names the calling object (the test runner), not asserted
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Id0Plain_VariantRecord_RunModalInIf_PageIdNotFound()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        V: Variant;
    begin
        Initialize();
        V := Rec;
        asserterror if Page.RunModal(0, V) = Action::LookupOK then
            Lines += 'if true;'
        else
            Lines += 'if false;';
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Ignore('error|text'); // names the calling object (the test runner), not asserted
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Id0Plain_VariantRecord_Run_PageIdNotFound()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        V: Variant;
    begin
        Initialize();
        V := Rec;
        asserterror Page.Run(0, V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Ignore('error|text'); // names the calling object (the test runner), not asserted
        Observer.Expect('error|code', 'AL:MetadataNotFound');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;
}
