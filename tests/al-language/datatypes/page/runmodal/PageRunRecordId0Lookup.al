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
// Cells in this file: page id 0, the page is taken from the LookupPageId of the record's table. Tables whose LookupPageId is a List
// without SourceTable (Editable = false and unset): a database Record, a temporary Record, a field argument and a Variant holding a
// RecordRef or a Record all fail with TableIdMismatch, in every call form.
// BC versions: 27 to 29 (CI matrix)

codeunit 92673 "LT PRP Id0 Lookup"
{
    Subtype = Test;

    var
        Lines: Text;

    local procedure Initialize()
    var
        Row: Record "LT PRP Row";
    begin
        Row.DeleteAll();
        Commit();
        Lines := '';
    end;

    [Test]
    procedure Id0LookupFalse_Rec_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRP Lookup False";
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
    procedure Id0LookupFalse_Rec_RunModalStatement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRP Lookup False";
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
    procedure Id0LookupFalse_Rec_RunModalInIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRP Lookup False";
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
    procedure Id0LookupFalse_Rec_Run_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRP Lookup False";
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
    procedure Id0LookupFalse_TempRec_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT PRP Lookup False" temporary;
        Act: Action;
    begin
        Initialize();
        asserterror Act := Page.RunModal(0, Tmp);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Id0LookupFalse_TempRec_RunModalStatement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT PRP Lookup False" temporary;
    begin
        Initialize();
        asserterror Page.RunModal(0, Tmp);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Id0LookupFalse_TempRec_RunModalInIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT PRP Lookup False" temporary;
    begin
        Initialize();
        asserterror if Page.RunModal(0, Tmp) = Action::LookupOK then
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
    procedure Id0LookupFalse_TempRec_Run_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT PRP Lookup False" temporary;
    begin
        Initialize();
        asserterror Page.Run(0, Tmp);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Id0LookupFalse_RecField_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRP Lookup False";
        Act: Action;
    begin
        Initialize();
        asserterror Act := Page.RunModal(0, Rec, Rec.Id);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Id0LookupFalse_RecField_RunModalStatement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRP Lookup False";
    begin
        Initialize();
        asserterror Page.RunModal(0, Rec, Rec.Id);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Id0LookupFalse_RecField_RunModalInIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRP Lookup False";
    begin
        Initialize();
        asserterror if Page.RunModal(0, Rec, Rec.Id) = Action::LookupOK then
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
    procedure Id0LookupFalse_RecField_Run_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRP Lookup False";
    begin
        Initialize();
        asserterror Page.Run(0, Rec, Rec.Id);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Id0LookupFalse_VariantRecordRef_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        RRef: RecordRef;
        V: Variant;
        Act: Action;
    begin
        Initialize();
        RRef.Open(Database::"LT PRP Lookup False");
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
    procedure Id0LookupFalse_VariantRecordRef_RunModalStatement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        RRef: RecordRef;
        V: Variant;
    begin
        Initialize();
        RRef.Open(Database::"LT PRP Lookup False");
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
    procedure Id0LookupFalse_VariantRecordRef_RunModalInIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        RRef: RecordRef;
        V: Variant;
    begin
        Initialize();
        RRef.Open(Database::"LT PRP Lookup False");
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
    procedure Id0LookupFalse_VariantRecordRef_Run_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        RRef: RecordRef;
        V: Variant;
    begin
        Initialize();
        RRef.Open(Database::"LT PRP Lookup False");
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
    procedure Id0LookupFalse_VariantRecord_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRP Lookup False";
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
    procedure Id0LookupFalse_VariantRecord_RunModalStatement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRP Lookup False";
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
    procedure Id0LookupFalse_VariantRecord_RunModalInIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRP Lookup False";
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
    procedure Id0LookupFalse_VariantRecord_Run_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRP Lookup False";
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
    procedure Id0LookupUnset_Rec_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRP Lookup Unset";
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
    procedure Id0LookupUnset_Rec_RunModalStatement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRP Lookup Unset";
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
    procedure Id0LookupUnset_Rec_RunModalInIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRP Lookup Unset";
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
    procedure Id0LookupUnset_Rec_Run_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRP Lookup Unset";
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
    procedure Id0LookupUnset_TempRec_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT PRP Lookup Unset" temporary;
        Act: Action;
    begin
        Initialize();
        asserterror Act := Page.RunModal(0, Tmp);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Id0LookupUnset_TempRec_RunModalStatement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT PRP Lookup Unset" temporary;
    begin
        Initialize();
        asserterror Page.RunModal(0, Tmp);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Id0LookupUnset_TempRec_RunModalInIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT PRP Lookup Unset" temporary;
    begin
        Initialize();
        asserterror if Page.RunModal(0, Tmp) = Action::LookupOK then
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
    procedure Id0LookupUnset_TempRec_Run_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT PRP Lookup Unset" temporary;
    begin
        Initialize();
        asserterror Page.Run(0, Tmp);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Id0LookupUnset_RecField_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRP Lookup Unset";
        Act: Action;
    begin
        Initialize();
        asserterror Act := Page.RunModal(0, Rec, Rec.Id);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Id0LookupUnset_RecField_RunModalStatement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRP Lookup Unset";
    begin
        Initialize();
        asserterror Page.RunModal(0, Rec, Rec.Id);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Id0LookupUnset_RecField_RunModalInIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRP Lookup Unset";
    begin
        Initialize();
        asserterror if Page.RunModal(0, Rec, Rec.Id) = Action::LookupOK then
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
    procedure Id0LookupUnset_RecField_Run_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRP Lookup Unset";
    begin
        Initialize();
        asserterror Page.Run(0, Rec, Rec.Id);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Id0LookupUnset_VariantRecordRef_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        RRef: RecordRef;
        V: Variant;
        Act: Action;
    begin
        Initialize();
        RRef.Open(Database::"LT PRP Lookup Unset");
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
    procedure Id0LookupUnset_VariantRecordRef_RunModalStatement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        RRef: RecordRef;
        V: Variant;
    begin
        Initialize();
        RRef.Open(Database::"LT PRP Lookup Unset");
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
    procedure Id0LookupUnset_VariantRecordRef_RunModalInIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        RRef: RecordRef;
        V: Variant;
    begin
        Initialize();
        RRef.Open(Database::"LT PRP Lookup Unset");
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
    procedure Id0LookupUnset_VariantRecordRef_Run_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        RRef: RecordRef;
        V: Variant;
    begin
        Initialize();
        RRef.Open(Database::"LT PRP Lookup Unset");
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
    procedure Id0LookupUnset_VariantRecord_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRP Lookup Unset";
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
    procedure Id0LookupUnset_VariantRecord_RunModalStatement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRP Lookup Unset";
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
    procedure Id0LookupUnset_VariantRecord_RunModalInIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRP Lookup Unset";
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
    procedure Id0LookupUnset_VariantRecord_Run_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRP Lookup Unset";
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
}
