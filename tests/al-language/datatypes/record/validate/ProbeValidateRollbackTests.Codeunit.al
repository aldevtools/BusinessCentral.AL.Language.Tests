// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-validate-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-asserterror-statement
// Scope: in-scope
// Fixtures used: ALT Universal (60000), ALTFixtureCleanup (60019), shared Assert (60021);
//                self-contained table 68240, page 68242 and codeunit 68241
// Probe: written against a real BC 27.5 service tier; every literal below is what that tier
// produced. Other BC versions were not measured.
//
// Pins what a Validate that raises leaves on the record (the whole record goes back to its values
// from before the Validate, not just the validated field), how a chained Validate and a direct
// assignment inside a trigger behave, and how far an asserterror inside a modal page handler rolls
// the database back (to the last Commit: the writes made before the page opened and the handler's
// own writes are all lost).
// BC versions: 27.5

table 68240 "Probe Validate Rollback"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; A; Text[20])
        {
            trigger OnValidate()
            begin
                B := 'set-by-A-trigger';
                C := C + 1;
                if A = 'bad' then
                    Error('A rejected');
            end;
        }
        field(3; B; Text[20]) { }
        field(4; C; Integer) { }
        field(5; D; Text[20])
        {
            trigger OnValidate()
            begin
                A := 'set-A-direct';
                Validate(B, 'chained');
            end;
        }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

page 68242 "Probe AH Dialog"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    UsageCategory = None;
}

codeunit 68241 "Probe Validate Rollback Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    [Test]
    procedure Validate_ThatRaises_RestoresTheWholeRecord()
    // CLAIM: after the error A, B and C hold their values from before the Validate; the changes the trigger made to B and C are undone too.
    var
        Rec: Record "Probe Validate Rollback";
    begin
        Rec.Id := 1;
        Rec.A := 'old';
        Rec.B := 'orig-B';
        Rec.C := 10;

        asserterror Rec.Validate(A, 'bad');

        Assert.AreEqual('A rejected', GetLastErrorText(), 'text');
        Assert.AreEqual('Dialog', GetLastErrorCode(), 'code');
        Assert.AreEqual('old', Rec.A, 'the validated field');
        Assert.AreEqual('orig-B', Rec.B, 'a field the trigger set');
        Assert.AreEqual(10, Rec.C, 'a field the trigger incremented');
    end;

    [Test]
    procedure Validate_ThatSucceeds_KeepsWhatTheTriggerChanged_AndAssignmentInATriggerRunsNoTrigger()
    var
        Rec: Record "Probe Validate Rollback";
    begin
        Rec.Id := 1;
        Rec.A := 'old';
        Rec.B := 'orig-B';
        Rec.C := 10;

        Rec.Validate(A, 'good');
        Assert.AreEqual('good', Rec.A, 'A');
        Assert.AreEqual('set-by-A-trigger', Rec.B, 'B');
        Assert.AreEqual(11, Rec.C, 'C');

        Rec.A := 'old';
        Rec.B := 'orig-B';
        Rec.C := 10;
        Rec.Validate(D, 'dval');
        Assert.AreEqual('set-A-direct', Rec.A, 'D''s trigger assigned A directly: A''s trigger did not run');
        Assert.AreEqual('chained', Rec.B, 'D''s trigger validated B');
        Assert.AreEqual(10, Rec.C, 'so C was not incremented');
        Assert.AreEqual('dval', Rec.D, 'D');
    end;

    local procedure Cnt(EntryNo: Integer): Integer
    var
        ALTUniversal: Record "ALT Universal";
    begin
        ALTUniversal.SetRange("Entry No.", EntryNo);
        exit(ALTUniversal.Count());
    end;

    [Test]
    [HandlerFunctions('DialogWithAsserterror')]
    procedure Asserterror_InAModalHandler_RollsBackToTheLastCommit()
    var
        ALTUniversal: Record "ALT Universal";
        Result: Action;
    begin
        Cleanup.Initialize();
        ALTUniversal.Init();
        ALTUniversal."Entry No." := 1;
        ALTUniversal.Insert();
        Commit();
        ALTUniversal.Init();
        ALTUniversal."Entry No." := 2;
        ALTUniversal.Insert();

        Result := Page.RunModal(Page::"Probe AH Dialog");

        Assert.AreEqual(1, Cnt(1), 'the committed row stays');
        Assert.AreEqual(0, Cnt(2), 'the write pending before the page opened is lost');
        Assert.AreEqual(0, Cnt(3), 'the handler''s write before its asserterror is lost too');
        Assert.AreEqual(0, Cnt(4), 'and the one inside it');
        Assert.IsFalse(Database.IsInWriteTransaction(), 'no write transaction is left');
    end;

    [ModalPageHandler]
    procedure DialogWithAsserterror(var Dialog: TestPage "Probe AH Dialog")
    var
        ALTUniversal: Record "ALT Universal";
    begin
        ALTUniversal.Init();
        ALTUniversal."Entry No." := 3;
        ALTUniversal.Insert();
        asserterror begin
            ALTUniversal.Init();
            ALTUniversal."Entry No." := 4;
            ALTUniversal.Insert();
            Error('in handler');
        end;
    end;

    // Tests below (al-runner issue 6978): an error raised by the OnBeforeValidate or OnAfterValidate trigger a table extension adds to a
    // field (table 95780 and tableextension 95781 at the end of this file). Measured on BC 29.0 (corpus CI): the whole record goes back to its
    // values from before the Validate, as for an error in the field's own OnValidate (the validated field, the fields the triggers set,
    // and the changes the base field's OnValidate made before an extension OnAfterValidate raised).

    [Test]
    procedure ExtOnBeforeValidate_Raises_RecordAfterwards()
    var
        Rec: Record "REC ExtValidate Row";
        Observer: Codeunit "Probe Observer";
    begin
        Rec.Id := 1;
        Rec.Validate(Qty, 5);
        Observer.Observe('after ok', StateOf(Rec));
        Rec.Note := 'orig';
        Rec.Hits := 10;
        asserterror Rec.Validate(Qty, 4);
        Observer.ObserveError('err');
        Observer.Observe('after error', StateOf(Rec));
        Observer.Expect('after ok', 'qty=5 amount=0 code= note=set-by-before hits=1 mark=');
        Observer.Expect('err|text', 'Qty 4 is not a step of 5');
        Observer.Expect('err|code', 'Dialog');
        Observer.Expect('after error', 'qty=5 amount=0 code= note=orig hits=10 mark=');
        Observer.Verify();
    end;

    [Test]
    procedure ExtOnAfterValidate_Raises_RecordAfterwards()
    var
        Rec: Record "REC ExtValidate Row";
        Observer: Codeunit "Probe Observer";
    begin
        Rec.Id := 1;
        Rec.Validate(Amount, 50);
        Observer.Observe('after ok', StateOf(Rec));
        Rec.Note := 'orig';
        Rec.Hits := 10;
        asserterror Rec.Validate(Amount, 500);
        Observer.ObserveError('err');
        Observer.Observe('after error', StateOf(Rec));
        Observer.Expect('after ok', 'qty=0 amount=50 code= note=set-by-after hits=101 mark=base-ran');
        Observer.Expect('err|text', 'Amount 500 is too big');
        Observer.Expect('err|code', 'Dialog');
        Observer.Expect('after error', 'qty=0 amount=50 code= note=orig hits=10 mark=base-ran');
        Observer.Verify();
    end;

    [Test]
    procedure ExtFieldOnValidate_Raises_RecordAfterwards()
    var
        Rec: Record "REC ExtValidate Row";
        Observer: Codeunit "Probe Observer";
    begin
        Rec.Id := 1;
        Rec.Validate(ExtCode, 'GOOD');
        Observer.Observe('after ok', StateOf(Rec));
        Rec.Note := 'orig';
        Rec.Hits := 10;
        asserterror Rec.Validate(ExtCode, 'BAD');
        Observer.ObserveError('err');
        Observer.Observe('after error', StateOf(Rec));
        Observer.Expect('after ok', 'qty=0 amount=0 code=GOOD note=set-by-ext-field hits=1 mark=');
        Observer.Expect('err|text', 'ExtCode BAD rejected');
        Observer.Expect('err|code', 'Dialog');
        Observer.Expect('after error', 'qty=0 amount=0 code=GOOD note=orig hits=10 mark=');
        Observer.Verify();
    end;

    [Test]
    procedure ExtOnBeforeValidate_Raises_InsertedRow()
    var
        Rec: Record "REC ExtValidate Row";
        Observer: Codeunit "Probe Observer";
    begin
        Rec.DeleteAll();
        Rec.Id := 2;
        Rec.Validate(Qty, 10);
        Rec.Note := 'stored';
        Rec.Insert();
        Rec.Note := 'unsaved';
        asserterror Rec.Validate(Qty, 7);
        Observer.ObserveError('err');
        Observer.Observe('rec', StateOf(Rec));
        Observer.Observe('xrec qty', Format(Rec.GetXRecQty()));
        Observer.Expect('err|text', 'Qty 7 is not a step of 5');
        Observer.Expect('err|code', 'Dialog');
        Observer.Expect('rec', 'qty=10 amount=0 code= note=unsaved hits=1 mark=');
        Observer.Expect('xrec qty', '10');
        Observer.Verify();
    end;

    [Test]
    procedure ExtOnAfterValidate_Raises_FieldOnValidateChangesUndone()
    var
        Rec: Record "REC ExtValidate Row";
        Observer: Codeunit "Probe Observer";
    begin
        Rec.Id := 3;
        Rec.Note := 'orig';
        Rec.Hits := 1;
        asserterror Rec.Validate(Amount, 101);
        Observer.ObserveError('err');
        Observer.Observe('amount', Format(Rec.Amount, 0, 9));
        Observer.Observe('note', Rec.Note);
        Observer.Observe('hits', Format(Rec.Hits));
        Observer.Observe('base trigger mark', Rec.Mark);
        Observer.Expect('err|text', 'Amount 101 is too big');
        Observer.Expect('err|code', 'Dialog');
        Observer.Expect('amount', '0');
        Observer.Expect('note', 'orig');
        Observer.Expect('hits', '1');
        Observer.Expect('base trigger mark', '');
        Observer.Verify();
    end;

    local procedure StateOf(var Rec: Record "REC ExtValidate Row"): Text
    begin
        exit(StrSubstNo('qty=%1 amount=%2 code=%3 note=%4 hits=%5 mark=%6', Rec.Qty, Format(Rec.Amount, 0, 9), Rec.ExtCode, Rec.Note, Rec.Hits, Rec.Mark));
    end;

    local procedure Initialize()
    var
        LogRec: Record ALLanguage.Coverage.TxnShared."TXN Log";
    begin
        LogRec.DeleteAll();
    end;

    local procedure CountOf(TriggerName: Text): Integer
    var
        LogRec: Record ALLanguage.Coverage.TxnShared."TXN Log";
    begin
        LogRec.SetRange("Trigger Name", TriggerName);
        exit(LogRec.Count());
    end;

    // The OnValidate of an extension field runs for the table that has the field, and the one of the
    // other table's field of the same id does not.
    [Test]
    procedure ExtensionFieldValidateRunsOnlyForTheTableTheExtensionExtends()
    var
        LocalEntry: Record ALLanguage.Coverage.TxnLocal."Shipment Method";
        BaseEntry: Record Microsoft.Foundation.Shipping."Shipment Method";
    begin
        Initialize();

        LocalEntry.Validate("TXN Local Shared Id", 3);
        Assert.AreEqual(1, CountOf('local-validate'), 'the local extension field''s OnValidate must run once for the local table');
        Assert.AreEqual(0, CountOf('base-validate'), 'the base extension field''s OnValidate must not run for the local table');
        Assert.AreEqual(3, LocalEntry."TXN Local Shared Id", 'the local field must hold the validated value');

        BaseEntry.Validate("TXN Base Shared Id", 'abc');
        Assert.AreEqual(1, CountOf('base-validate'), 'the base extension field''s OnValidate must run once for Base Application''s table');
        Assert.AreEqual(1, CountOf('local-validate'), 'the local extension field''s OnValidate must not run again for Base Application''s table');
        Assert.AreEqual('abc', BaseEntry."TXN Base Shared Id", 'the base field must hold the validated value');
    end;
}

// local object: the test checks what an error in a table extension's field triggers leaves on the record (al-runner issue 6978).
table 95780 "REC ExtValidate Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Qty; Integer) { }
        field(3; Amount; Decimal)
        {
            trigger OnValidate()
            begin
                Mark := 'base-ran';
                Hits += 100;
            end;
        }
        field(4; Note; Text[30]) { }
        field(5; Hits; Integer) { }
        field(6; Mark; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    var
        XQty: Integer;

    procedure SetXRecQty(Value: Integer)
    begin
        XQty := Value;
    end;

    procedure GetXRecQty(): Integer
    begin
        exit(XQty);
    end;
}

// local object: the field triggers this extension adds are what the tests above check.
tableextension 95781 "REC ExtValidate Row Ext" extends "REC ExtValidate Row"
{
    fields
    {
        modify(Qty)
        {
            trigger OnBeforeValidate()
            begin
                Note := 'set-by-before';
                Hits += 1;
                SetXRecQty(xRec.Qty);
                if Qty mod 5 <> 0 then
                    Error('Qty %1 is not a step of 5', Qty);
            end;
        }
        modify(Amount)
        {
            trigger OnAfterValidate()
            begin
                Note := 'set-by-after';
                Hits += 1;
                if Amount > 100 then
                    Error('Amount %1 is too big', Amount);
            end;
        }
        field(95780; ExtCode; Code[10])
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            begin
                Note := 'set-by-ext-field';
                Hits += 1;
                if ExtCode = 'BAD' then
                    Error('ExtCode %1 rejected', ExtCode);
            end;
        }
    }
}
