// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-validate-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-al-variables
// Scope: in-scope
// Fixtures used: CmTriggerObjects.al in this folder (84820-84829, 84831-84833), Probe Observer (69160).
// Facts: corpus issue 669 (odd AL behavior leads, part D), items 31, 33 to 40.
//   31: CurrFieldNo := 10 in a table extension procedure, then Modify(true): the base OnModify reads 10 (Rec.CurrFieldNo: AL0161, case 1696).
//   33: a value missing from the related table fails before OnValidate runs (Rec.Validate, FieldRef.Validate(v), FieldRef.Validate());
//       the field keeps its old value. ValidateTableRelation = false: no error, OnValidate runs.
//   34: no property and = true both check (table and tableextension fields), = false does not.
//   35: Insert(true) runs the extension's OnBeforeInsert, OnInsert, OnAfterInsert; what OnAfterInsert sets is in the variable but not
//       stored until a later Modify. Insert(false) and Insert() run none of them.
//   36: in OnInsert the SystemId is set; a row inserted with it by Insert(false, true) is found by GetBySystemId in the same trigger;
//       TransferFields does not copy the SystemId.
//   37: triggers of a temporary record run and write to and delete from real tables; DeleteAll() on it leaves real rows alone.
//   38: xRec in OnValidate is the value before Validate and does not follow assignments to Rec or a nested Validate; the nested
//       Validate's xRec is the outer xRec. In OnModify called from code, xRec equals Rec.
//   39: in code, OnBeforeModify / OnAfterModify see xRec = Rec (Get+assign, never read, Validate); after a TestPage edit xRec is the stored row.
//   40: TestPage New on a list filtered Id 1..5 with key 7: TestValidation error "The view is filtered, and the entry is outside the
//       filter. Some actions may not work." after OnInsertRecord ran; the row is stored. No filter, or key 3: no error.
// BC versions: 27, 28, 29

codeunit 84830 "LT CM Trigger Leads"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT CM Log";

    local procedure Reset()
    var
        Row: Record "LT CM Row";
        Parent: Record "LT CM Parent";
        LogRow: Record "LT CM Log Row";
        TempRow: Record "LT CM Temp Row";
        Src: Record "LT CM Src";
        Backup: Record "LT CM Backup";
        InsRow: Record "LT CM Ins Row";
    begin
        Row.DeleteAll();
        Parent.DeleteAll();
        LogRow.DeleteAll();
        TempRow.DeleteAll();
        Src.DeleteAll();
        Backup.DeleteAll();
        InsRow.DeleteAll();
        Log.Take();
    end;

    // Item 33: Rec.Validate on a field with a TableRelation and an OnValidate trigger, value not in the related table.
    [Test]
    procedure Item33_Validate_BadRelation_TriggerRuns()
    var
        Row: Record "LT CM Row";
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Row.Id := 1;
        asserterror Row.Validate(Rel, 'NOPE');
        Observer.ObserveError('validate NOPE');
        Observer.Observe('log', Log.Take());
        Observer.Observe('value after', Row.Rel);
        Observer.Expect('validate NOPE|text', 'The field Rel of table LT CM Row contains a value (NOPE) that cannot be found in the related table (LT CM Parent).');
        Observer.Expect('validate NOPE|code', 'DB:PrimRecordNotFound');
        Observer.Expect('log', '');
        Observer.Expect('value after', '');
        Observer.Verify();
    end;

    // Item 33: the same through FieldRef.Validate(Value), and FieldRef.Validate() without a value on an assigned bad value.
    [Test]
    procedure Item33_FieldRefValidate_BadRelation()
    var
        Row: Record "LT CM Row";
        RecRef: RecordRef;
        Fld: FieldRef;
        Parent: Record "LT CM Parent";
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Row.Id := 1;
        RecRef.GetTable(Row);
        Fld := RecRef.Field(Row.FieldNo(Rel));
        asserterror Fld.Validate('NOPE');
        Observer.ObserveError('fieldref validate NOPE');
        Observer.Observe('log 1', Log.Take());
        Fld.Value := 'NOPE2';
        asserterror Fld.Validate();
        Observer.ObserveError('fieldref validate() on NOPE2');
        Observer.Observe('log 2', Log.Take());
        Parent.Code := 'P1';
        Parent.Insert();
        Fld.Validate('P1');
        Observer.Observe('log 3 good value', Log.Take());
        Observer.Observe('value 3', Format(Fld.Value));
        Fld := RecRef.Field(Row.FieldNo("Rel False"));
        Fld.Validate('NOPE3');
        Observer.Observe('log 4 relation false', Log.Take());
        Observer.Observe('value 4', Format(Fld.Value));
        Observer.Expect('fieldref validate NOPE|text', 'The field Rel of table LT CM Row contains a value (NOPE) that cannot be found in the related table (LT CM Parent).');
        Observer.Expect('fieldref validate NOPE|code', 'DB:PrimRecordNotFound');
        Observer.Expect('log 1', '');
        Observer.Expect('fieldref validate() on NOPE2|text', 'The field Rel of table LT CM Row contains a value (NOPE2) that cannot be found in the related table (LT CM Parent).');
        Observer.Expect('fieldref validate() on NOPE2|code', 'DB:PrimRecordNotFound');
        Observer.Expect('log 2', '');
        Observer.Expect('log 3 good value', 'Rel.OnValidate rec=P1;');
        Observer.Expect('value 3', 'P1');
        Observer.Expect('log 4 relation false', 'RelFalse.OnValidate rec=NOPE3;');
        Observer.Expect('value 4', 'NOPE3');
        Observer.Verify();
    end;
}
