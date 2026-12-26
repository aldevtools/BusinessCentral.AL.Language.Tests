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
// Cells in this file: List page without SourceTable and Editable unset, explicit page id. The result is the same as for
// Editable = false (PageRunRecordFalse.al): TableIdMismatch for every record carrier, NotInitialized for an empty Variant.
// BC versions: 27 to 29 (CI matrix)

codeunit 92671 "LT PRP Explicit Unset"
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
    procedure Unset_TempRec_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT PRP Row" temporary;
        Act: Action;
    begin
        Initialize();
        asserterror Act := Page.RunModal(Page::"LT PRP List Unset", Tmp);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_TempRec_RunModalStatement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT PRP Row" temporary;
    begin
        Initialize();
        asserterror Page.RunModal(Page::"LT PRP List Unset", Tmp);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_TempRec_RunModalInIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT PRP Row" temporary;
    begin
        Initialize();
        asserterror if Page.RunModal(Page::"LT PRP List Unset", Tmp) = Action::LookupOK then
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
    procedure Unset_TempRec_Run_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT PRP Row" temporary;
    begin
        Initialize();
        asserterror Page.Run(Page::"LT PRP List Unset", Tmp);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RecField_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRP Row";
        Act: Action;
    begin
        Initialize();
        asserterror Act := Page.RunModal(Page::"LT PRP List Unset", Rec, Rec.Id);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_TempRecField_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT PRP Row" temporary;
        Act: Action;
    begin
        Initialize();
        asserterror Act := Page.RunModal(Page::"LT PRP List Unset", Tmp, Tmp.Id);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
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
        RRef.Open(Database::"LT PRP Row");
        V := RRef;
        asserterror Act := Page.RunModal(Page::"LT PRP List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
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
        RRef.Open(Database::"LT PRP Row", true);
        V := RRef;
        asserterror Act := Page.RunModal(Page::"LT PRP List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_VariantRecord_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRP Row";
        V: Variant;
        Act: Action;
    begin
        Initialize();
        V := Rec;
        asserterror Act := Page.RunModal(Page::"LT PRP List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_VariantRecordWithRow_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Rec: Record "LT PRP Row";
        V: Variant;
        Act: Action;
    begin
        Initialize();
        Rec.Id := 1;
        Rec.Insert();
        Commit();
        V := Rec;
        asserterror Act := Page.RunModal(Page::"LT PRP List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_VariantTempRecord_RunModalResultUsed_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Tmp: Record "LT PRP Row" temporary;
        V: Variant;
        Act: Action;
    begin
        Initialize();
        V := Tmp;
        asserterror Act := Page.RunModal(Page::"LT PRP List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_VariantEmpty_RunModalResultUsed_VariantNotInitialized()
    var
        Observer: Codeunit "Probe Observer";
        V: Variant;
        Act: Action;
    begin
        Initialize();
        asserterror Act := Page.RunModal(Page::"LT PRP List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('lines', Lines);
        Observer.Expect('error|text', 'Microsoft.Dynamics.Nav.Runtime.NavVariant variable not initialized.');
        Observer.Expect('error|code', 'NotInitialized');
        Observer.Expect('lines', '');
        Observer.Verify();
    end;
}
