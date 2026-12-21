// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); the tables and pages of PageRunRecordFixtures.al
// Probe: written against a BC service tier (al-runner pull request 11056); every literal asserted below is what that tier produced.
// Companion of NoSourceListLookupRecord.al, which pins a database Record variable handed to a List page without a SourceTable by an
// explicit page id. This file measures the neighbors: a temporary record, a field argument, a Variant that holds a RecordRef or a
// Record (with and without a row, database and temporary), a Variant that holds nothing, the page types Card, Worksheet and List with
// Editable = true, a List page WITH a SourceTable, and page id 0 resolved from the LookupPageId of the record's table.
// Each cell is run as Page.RunModal with the result used (Act := ...), as a statement and in an if, and as Page.Run.
// Cells in this file: explicit page id on a List with Editable = true, a Card and a Worksheet (all without SourceTable) handed a
// Record variable or a Variant holding a Record of a table; and on a List page WITH SourceTable "LT PRR Source": a record of another
// table fails with TableIdMismatch (Record variable, Variant holding a Record, Variant holding a RecordRef), a record of the page's own
// table opens the page (handler runs, no error).
// BC versions: 27 to 29 (CI matrix)

codeunit 92672 "LT PRR Explicit Other"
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
    procedure True_Rec_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        Act: Action;
    begin
        Initialize();
        asserterror Act := Page.RunModal(Page::"LT PRR List True", Rec);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure True_Rec_RunModalStatement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
    begin
        Initialize();
        asserterror Page.RunModal(Page::"LT PRR List True", Rec);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure True_Rec_RunModalInIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
    begin
        Initialize();
        asserterror if Page.RunModal(Page::"LT PRR List True", Rec) = Action::LookupOK then
            Lines += 'if true;'
        else
            Lines += 'if false;';
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure True_Rec_Run_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
    begin
        Initialize();
        asserterror Page.Run(Page::"LT PRR List True", Rec);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure True_VariantRecord_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        V: Variant;
        Act: Action;
    begin
        Initialize();
        V := Rec;
        asserterror Act := Page.RunModal(Page::"LT PRR List True", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure True_VariantRecord_RunModalStatement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        V: Variant;
    begin
        Initialize();
        V := Rec;
        asserterror Page.RunModal(Page::"LT PRR List True", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure True_VariantRecord_RunModalInIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        V: Variant;
    begin
        Initialize();
        V := Rec;
        asserterror if Page.RunModal(Page::"LT PRR List True", V) = Action::LookupOK then
            Lines += 'if true;'
        else
            Lines += 'if false;';
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure True_VariantRecord_Run_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        V: Variant;
    begin
        Initialize();
        V := Rec;
        asserterror Page.Run(Page::"LT PRR List True", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Card_Rec_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        Act: Action;
    begin
        Initialize();
        asserterror Act := Page.RunModal(Page::"LT PRR Card", Rec);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Card_Rec_RunModalStatement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
    begin
        Initialize();
        asserterror Page.RunModal(Page::"LT PRR Card", Rec);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Card_Rec_RunModalInIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
    begin
        Initialize();
        asserterror if Page.RunModal(Page::"LT PRR Card", Rec) = Action::LookupOK then
            Lines += 'if true;'
        else
            Lines += 'if false;';
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Card_Rec_Run_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
    begin
        Initialize();
        asserterror Page.Run(Page::"LT PRR Card", Rec);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Card_VariantRecord_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        V: Variant;
        Act: Action;
    begin
        Initialize();
        V := Rec;
        asserterror Act := Page.RunModal(Page::"LT PRR Card", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Card_VariantRecord_RunModalStatement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        V: Variant;
    begin
        Initialize();
        V := Rec;
        asserterror Page.RunModal(Page::"LT PRR Card", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Card_VariantRecord_RunModalInIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        V: Variant;
    begin
        Initialize();
        V := Rec;
        asserterror if Page.RunModal(Page::"LT PRR Card", V) = Action::LookupOK then
            Lines += 'if true;'
        else
            Lines += 'if false;';
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Card_VariantRecord_Run_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        V: Variant;
    begin
        Initialize();
        V := Rec;
        asserterror Page.Run(Page::"LT PRR Card", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Worksheet_Rec_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        Act: Action;
    begin
        Initialize();
        asserterror Act := Page.RunModal(Page::"LT PRR Worksheet", Rec);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Worksheet_Rec_RunModalStatement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
    begin
        Initialize();
        asserterror Page.RunModal(Page::"LT PRR Worksheet", Rec);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Worksheet_Rec_RunModalInIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
    begin
        Initialize();
        asserterror if Page.RunModal(Page::"LT PRR Worksheet", Rec) = Action::LookupOK then
            Lines += 'if true;'
        else
            Lines += 'if false;';
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Worksheet_Rec_Run_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
    begin
        Initialize();
        asserterror Page.Run(Page::"LT PRR Worksheet", Rec);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Worksheet_VariantRecord_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        V: Variant;
        Act: Action;
    begin
        Initialize();
        V := Rec;
        asserterror Act := Page.RunModal(Page::"LT PRR Worksheet", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Worksheet_VariantRecord_RunModalStatement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        V: Variant;
    begin
        Initialize();
        V := Rec;
        asserterror Page.RunModal(Page::"LT PRR Worksheet", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Worksheet_VariantRecord_RunModalInIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        V: Variant;
    begin
        Initialize();
        V := Rec;
        asserterror if Page.RunModal(Page::"LT PRR Worksheet", V) = Action::LookupOK then
            Lines += 'if true;'
        else
            Lines += 'if false;';
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Worksheet_VariantRecord_Run_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        V: Variant;
    begin
        Initialize();
        V := Rec;
        asserterror Page.Run(Page::"LT PRR Worksheet", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Src_Rec_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        Act: Action;
    begin
        Initialize();
        asserterror Act := Page.RunModal(Page::"LT PRR List Src", Rec);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Src_Rec_RunModalStatement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
    begin
        Initialize();
        asserterror Page.RunModal(Page::"LT PRR List Src", Rec);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Src_Rec_RunModalInIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
    begin
        Initialize();
        asserterror if Page.RunModal(Page::"LT PRR List Src", Rec) = Action::LookupOK then
            Lines += 'if true;'
        else
            Lines += 'if false;';
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Src_Rec_Run_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
    begin
        Initialize();
        asserterror Page.Run(Page::"LT PRR List Src", Rec);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Src_VariantRecord_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        V: Variant;
        Act: Action;
    begin
        Initialize();
        V := Rec;
        asserterror Act := Page.RunModal(Page::"LT PRR List Src", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Src_VariantRecord_RunModalStatement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        V: Variant;
    begin
        Initialize();
        V := Rec;
        asserterror Page.RunModal(Page::"LT PRR List Src", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Src_VariantRecord_RunModalInIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        V: Variant;
    begin
        Initialize();
        V := Rec;
        asserterror if Page.RunModal(Page::"LT PRR List Src", V) = Action::LookupOK then
            Lines += 'if true;'
        else
            Lines += 'if false;';
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Src_VariantRecord_Run_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        V: Variant;
    begin
        Initialize();
        V := Rec;
        asserterror Page.Run(Page::"LT PRR List Src", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Src_VariantRecordRef_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        RRef: RecordRef;
        V: Variant;
        Act: Action;
    begin
        Initialize();
        RRef.Open(Database::"LT PRR Row");
        V := RRef;
        asserterror Act := Page.RunModal(Page::"LT PRR List Src", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Src_VariantRecordRef_RunModalStatement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        RRef: RecordRef;
        V: Variant;
    begin
        Initialize();
        RRef.Open(Database::"LT PRR Row");
        V := RRef;
        asserterror Page.RunModal(Page::"LT PRR List Src", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Src_VariantRecordRef_RunModalInIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        RRef: RecordRef;
        V: Variant;
    begin
        Initialize();
        RRef.Open(Database::"LT PRR Row");
        V := RRef;
        asserterror if Page.RunModal(Page::"LT PRR List Src", V) = Action::LookupOK then
            Lines += 'if true;'
        else
            Lines += 'if false;';
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Src_VariantRecordRef_Run_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        RRef: RecordRef;
        V: Variant;
    begin
        Initialize();
        RRef.Open(Database::"LT PRR Row");
        V := RRef;
        asserterror Page.Run(Page::"LT PRR List Src", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Src_VariantEmpty_RunModalResultUsed_VariantNotInitialized()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Act: Action;
    begin
        Initialize();
        asserterror Act := Page.RunModal(Page::"LT PRR List Src", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Src_VariantEmpty_RunModalStatement_VariantNotInitialized()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
    begin
        Initialize();
        asserterror Page.RunModal(Page::"LT PRR List Src", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Src_VariantEmpty_RunModalInIf_VariantNotInitialized()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
    begin
        Initialize();
        asserterror if Page.RunModal(Page::"LT PRR List Src", V) = Action::LookupOK then
            Lines += 'if true;'
        else
            Lines += 'if false;';
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Src_VariantEmpty_Run_VariantNotInitialized()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
    begin
        Initialize();
        asserterror Page.Run(Page::"LT PRR List Src", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HandleSrcModal')]
    procedure SrcOwnTable_Rec_RunModalResultUsed_Opens()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Source";
        Act: Action;
    begin
        Initialize();
        Act := Page.RunModal(Page::"LT PRR List Src", Rec);
        Observer.Observe('action', Format(Act));
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HandleSrcModal')]
    procedure SrcOwnTable_Rec_RunModalStatement_Opens()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Source";
    begin
        Initialize();
        Page.RunModal(Page::"LT PRR List Src", Rec);
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HandleSrcModal')]
    procedure SrcOwnTable_Rec_RunModalInIf_Opens()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Source";
    begin
        Initialize();
        if Page.RunModal(Page::"LT PRR List Src", Rec) = Action::LookupOK then
            Lines += 'if true;'
        else
            Lines += 'if false;';
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HandleSrcPage')]
    procedure SrcOwnTable_Rec_Run_Opens()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Source";
    begin
        Initialize();
        Page.Run(Page::"LT PRR List Src", Rec);
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HandleSrcModal')]
    procedure SrcOwnTable_VariantRecord_RunModalResultUsed_Opens()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Source";
        V: Variant;
        Act: Action;
    begin
        Initialize();
        V := Rec;
        Act := Page.RunModal(Page::"LT PRR List Src", V);
        Observer.Observe('action', Format(Act));
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HandleSrcModal')]
    procedure SrcOwnTable_VariantRecord_RunModalStatement_Opens()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Source";
        V: Variant;
    begin
        Initialize();
        V := Rec;
        Page.RunModal(Page::"LT PRR List Src", V);
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HandleSrcModal')]
    procedure SrcOwnTable_VariantRecord_RunModalInIf_Opens()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Source";
        V: Variant;
    begin
        Initialize();
        V := Rec;
        if Page.RunModal(Page::"LT PRR List Src", V) = Action::LookupOK then
            Lines += 'if true;'
        else
            Lines += 'if false;';
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HandleSrcPage')]
    procedure SrcOwnTable_VariantRecord_Run_Opens()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Source";
        V: Variant;
    begin
        Initialize();
        V := Rec;
        Page.Run(Page::"LT PRR List Src", V);
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HandleSrcModal')]
    procedure SrcOwnTable_VariantRecordRef_RunModalResultUsed_Opens()
    var
        Observer: Codeunit "Probe Observer";
        RRef: RecordRef;
        V: Variant;
        Act: Action;
    begin
        Initialize();
        RRef.Open(Database::"LT PRR Source");
        V := RRef;
        Act := Page.RunModal(Page::"LT PRR List Src", V);
        Observer.Observe('action', Format(Act));
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HandleSrcModal')]
    procedure SrcOwnTable_VariantRecordRef_RunModalStatement_Opens()
    var
        Observer: Codeunit "Probe Observer";
        RRef: RecordRef;
        V: Variant;
    begin
        Initialize();
        RRef.Open(Database::"LT PRR Source");
        V := RRef;
        Page.RunModal(Page::"LT PRR List Src", V);
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HandleSrcModal')]
    procedure SrcOwnTable_VariantRecordRef_RunModalInIf_Opens()
    var
        Observer: Codeunit "Probe Observer";
        RRef: RecordRef;
        V: Variant;
    begin
        Initialize();
        RRef.Open(Database::"LT PRR Source");
        V := RRef;
        if Page.RunModal(Page::"LT PRR List Src", V) = Action::LookupOK then
            Lines += 'if true;'
        else
            Lines += 'if false;';
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('HandleSrcPage')]
    procedure SrcOwnTable_VariantRecordRef_Run_Opens()
    var
        Observer: Codeunit "Probe Observer";
        RRef: RecordRef;
        V: Variant;
    begin
        Initialize();
        RRef.Open(Database::"LT PRR Source");
        V := RRef;
        Page.Run(Page::"LT PRR List Src", V);
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;
}
