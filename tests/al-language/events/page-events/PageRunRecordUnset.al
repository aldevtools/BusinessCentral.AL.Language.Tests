// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); the tables and pages of PageRunRecordFixtures.al
// Probe: written against a BC service tier (al-runner pull request 11056); every literal asserted below is what that tier produced.
// Companion of NoSourceListLookupRecord.al, which pins a database Record variable handed to a List page without a SourceTable by an
// explicit page id. This file measures the neighbors: a temporary record, a field argument, a Variant that holds a RecordRef or a
// Record (with and without a row, database and temporary), a Variant that holds nothing, the page types Card, Worksheet and List with
// Editable = true, a List page WITH a SourceTable, and page id 0 resolved from the LookupPageId of the record's table.
// Each cell is run as Page.RunModal with the result used (Act := ...), as a statement and in an if, and as Page.Run.
// Cells in this file: List page without SourceTable and Editable unset, explicit page id. The result is the same as for
// Editable = false (PageRunRecordFalse.al): TableIdMismatch for every record carrier, NotInitialized for an empty Variant.
// BC versions: 27 to 29 (CI matrix)

codeunit 92671 "LT PRR Explicit Unset"
{
    Subtype = Test;

    var
        Lines: Text;

    local procedure Initialize()
    var
        Row: Record "LT PRR Row";
    begin
        Row.DeleteAll();
        Commit();
        Lines := '';
    end;

    [Test]
    procedure Unset_TempRec_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT PRR Row" temporary;
        Act: Action;
    begin
        Initialize();
        asserterror Act := Page.RunModal(Page::"LT PRR List Unset", Tmp);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_TempRec_RunModalStatement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT PRR Row" temporary;
    begin
        Initialize();
        asserterror Page.RunModal(Page::"LT PRR List Unset", Tmp);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_TempRec_RunModalInIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT PRR Row" temporary;
    begin
        Initialize();
        asserterror if Page.RunModal(Page::"LT PRR List Unset", Tmp) = Action::LookupOK then
            Lines += 'if true;'
        else
            Lines += 'if false;';
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_TempRec_Run_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT PRR Row" temporary;
    begin
        Initialize();
        asserterror Page.Run(Page::"LT PRR List Unset", Tmp);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_RecField_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        Act: Action;
    begin
        Initialize();
        asserterror Act := Page.RunModal(Page::"LT PRR List Unset", Rec, Rec.Id);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_RecField_RunModalStatement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
    begin
        Initialize();
        asserterror Page.RunModal(Page::"LT PRR List Unset", Rec, Rec.Id);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_RecField_RunModalInIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
    begin
        Initialize();
        asserterror if Page.RunModal(Page::"LT PRR List Unset", Rec, Rec.Id) = Action::LookupOK then
            Lines += 'if true;'
        else
            Lines += 'if false;';
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_RecField_Run_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
    begin
        Initialize();
        asserterror Page.Run(Page::"LT PRR List Unset", Rec, Rec.Id);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_TempRecField_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT PRR Row" temporary;
        Act: Action;
    begin
        Initialize();
        asserterror Act := Page.RunModal(Page::"LT PRR List Unset", Tmp, Tmp.Id);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_TempRecField_RunModalStatement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT PRR Row" temporary;
    begin
        Initialize();
        asserterror Page.RunModal(Page::"LT PRR List Unset", Tmp, Tmp.Id);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_TempRecField_RunModalInIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT PRR Row" temporary;
    begin
        Initialize();
        asserterror if Page.RunModal(Page::"LT PRR List Unset", Tmp, Tmp.Id) = Action::LookupOK then
            Lines += 'if true;'
        else
            Lines += 'if false;';
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_TempRecField_Run_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT PRR Row" temporary;
    begin
        Initialize();
        asserterror Page.Run(Page::"LT PRR List Unset", Tmp, Tmp.Id);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_VariantRecordRef_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        RRef: RecordRef;
        V: Variant;
        Act: Action;
    begin
        Initialize();
        RRef.Open(Database::"LT PRR Row");
        V := RRef;
        asserterror Act := Page.RunModal(Page::"LT PRR List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_VariantRecordRef_RunModalStatement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        RRef: RecordRef;
        V: Variant;
    begin
        Initialize();
        RRef.Open(Database::"LT PRR Row");
        V := RRef;
        asserterror Page.RunModal(Page::"LT PRR List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_VariantRecordRef_RunModalInIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        RRef: RecordRef;
        V: Variant;
    begin
        Initialize();
        RRef.Open(Database::"LT PRR Row");
        V := RRef;
        asserterror if Page.RunModal(Page::"LT PRR List Unset", V) = Action::LookupOK then
            Lines += 'if true;'
        else
            Lines += 'if false;';
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_VariantRecordRef_Run_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        RRef: RecordRef;
        V: Variant;
    begin
        Initialize();
        RRef.Open(Database::"LT PRR Row");
        V := RRef;
        asserterror Page.Run(Page::"LT PRR List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_VariantTempRecordRef_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        RRef: RecordRef;
        V: Variant;
        Act: Action;
    begin
        Initialize();
        RRef.Open(Database::"LT PRR Row", true);
        V := RRef;
        asserterror Act := Page.RunModal(Page::"LT PRR List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_VariantTempRecordRef_RunModalStatement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        RRef: RecordRef;
        V: Variant;
    begin
        Initialize();
        RRef.Open(Database::"LT PRR Row", true);
        V := RRef;
        asserterror Page.RunModal(Page::"LT PRR List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_VariantTempRecordRef_RunModalInIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        RRef: RecordRef;
        V: Variant;
    begin
        Initialize();
        RRef.Open(Database::"LT PRR Row", true);
        V := RRef;
        asserterror if Page.RunModal(Page::"LT PRR List Unset", V) = Action::LookupOK then
            Lines += 'if true;'
        else
            Lines += 'if false;';
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_VariantTempRecordRef_Run_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        RRef: RecordRef;
        V: Variant;
    begin
        Initialize();
        RRef.Open(Database::"LT PRR Row", true);
        V := RRef;
        asserterror Page.Run(Page::"LT PRR List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_VariantRecord_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        V: Variant;
        Act: Action;
    begin
        Initialize();
        V := Rec;
        asserterror Act := Page.RunModal(Page::"LT PRR List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_VariantRecord_RunModalStatement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        V: Variant;
    begin
        Initialize();
        V := Rec;
        asserterror Page.RunModal(Page::"LT PRR List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_VariantRecord_RunModalInIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        V: Variant;
    begin
        Initialize();
        V := Rec;
        asserterror if Page.RunModal(Page::"LT PRR List Unset", V) = Action::LookupOK then
            Lines += 'if true;'
        else
            Lines += 'if false;';
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_VariantRecord_Run_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        V: Variant;
    begin
        Initialize();
        V := Rec;
        asserterror Page.Run(Page::"LT PRR List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_VariantRecordWithRow_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        V: Variant;
        Act: Action;
    begin
        Initialize();
        Rec.Id := 1;
        Rec.Insert();
        Commit();
        V := Rec;
        asserterror Act := Page.RunModal(Page::"LT PRR List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_VariantRecordWithRow_RunModalStatement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        V: Variant;
    begin
        Initialize();
        Rec.Id := 1;
        Rec.Insert();
        Commit();
        V := Rec;
        asserterror Page.RunModal(Page::"LT PRR List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_VariantRecordWithRow_RunModalInIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        V: Variant;
    begin
        Initialize();
        Rec.Id := 1;
        Rec.Insert();
        Commit();
        V := Rec;
        asserterror if Page.RunModal(Page::"LT PRR List Unset", V) = Action::LookupOK then
            Lines += 'if true;'
        else
            Lines += 'if false;';
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_VariantRecordWithRow_Run_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRR Row";
        V: Variant;
    begin
        Initialize();
        Rec.Id := 1;
        Rec.Insert();
        Commit();
        V := Rec;
        asserterror Page.Run(Page::"LT PRR List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_VariantTempRecord_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT PRR Row" temporary;
        V: Variant;
        Act: Action;
    begin
        Initialize();
        V := Tmp;
        asserterror Act := Page.RunModal(Page::"LT PRR List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_VariantTempRecord_RunModalStatement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT PRR Row" temporary;
        V: Variant;
    begin
        Initialize();
        V := Tmp;
        asserterror Page.RunModal(Page::"LT PRR List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_VariantTempRecord_RunModalInIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT PRR Row" temporary;
        V: Variant;
    begin
        Initialize();
        V := Tmp;
        asserterror if Page.RunModal(Page::"LT PRR List Unset", V) = Action::LookupOK then
            Lines += 'if true;'
        else
            Lines += 'if false;';
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_VariantTempRecord_Run_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT PRR Row" temporary;
        V: Variant;
    begin
        Initialize();
        V := Tmp;
        asserterror Page.Run(Page::"LT PRR List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_VariantEmpty_RunModalResultUsed_VariantNotInitialized()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Act: Action;
    begin
        Initialize();
        asserterror Act := Page.RunModal(Page::"LT PRR List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_VariantEmpty_RunModalStatement_VariantNotInitialized()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
    begin
        Initialize();
        asserterror Page.RunModal(Page::"LT PRR List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_VariantEmpty_RunModalInIf_VariantNotInitialized()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
    begin
        Initialize();
        asserterror if Page.RunModal(Page::"LT PRR List Unset", V) = Action::LookupOK then
            Lines += 'if true;'
        else
            Lines += 'if false;';
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;

    [Test]
    procedure Unset_VariantEmpty_Run_VariantNotInitialized()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
    begin
        Initialize();
        asserterror Page.Run(Page::"LT PRR List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Finish();
    end;
}
