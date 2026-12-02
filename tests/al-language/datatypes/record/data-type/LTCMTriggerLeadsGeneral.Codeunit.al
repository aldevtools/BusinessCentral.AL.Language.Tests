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

codeunit 56496 "LT CM Trigger Leads General"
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

    local procedure SeedRow(Id: Integer; Name: Text[30]; Note: Text[30])
    var
        Row: Record "LT CM Row";
    begin
        Row.Init();
        Row.Id := Id;
        Row.Name := Name;
        Row.Note := Note;
        Row.Insert(false);
    end;

    local procedure LogRows() Result: Text
    var
        LogRow: Record "LT CM Log Row";
    begin
        if LogRow.FindSet() then
            repeat
                Result += LogRow.Txt + ';';
            until LogRow.Next() = 0;
    end;

    // Item 37: triggers of a temporary record write to a real table and delete a real related row.
    [Test]
    procedure Item37_TemporaryRecord_TriggersTouchRealTables()
    var
        TempRow: Record "LT CM Temp Row" temporary;
        RealRow: Record "LT CM Temp Row";
        Parent: Record "LT CM Parent";
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Parent.Code := '1';
        Parent.Insert();
        Parent.Code := '2';
        Parent.Insert();
        Parent.Code := '3';
        Parent.Insert();
        RealRow.Id := 9;
        RealRow.Insert(false);

        TempRow.Id := 1;
        TempRow.Insert(true);
        TempRow.Modify(true);
        TempRow.Delete(true);
        Observer.Observe('real log after insert, modify, delete (true)', LogRows());
        Observer.Observe('real parents after delete(true)', ParentCodes());

        TempRow.Id := 2;
        TempRow.Insert(false);
        TempRow.Id := 3;
        TempRow.Insert(false);
        TempRow.Get(2);
        TempRow.Delete(false);
        Observer.Observe('real parents after delete(false)', ParentCodes());
        TempRow.DeleteAll(true);
        Observer.Observe('real log after DeleteAll(true)', LogRows());
        Observer.Observe('real parents after DeleteAll(true)', ParentCodes());
        TempRow.Id := 4;
        TempRow.Insert(false);
        TempRow.DeleteAll();
        Observer.Observe('real rows after temp DeleteAll()', Format(RealRow.Count()));
        Observer.Observe('temp rows after DeleteAll()', Format(TempRow.Count()));
        Observer.Expect('real log after insert, modify, delete (true)', 'OnInsert 1 temp=Yes;OnModify 1;OnDelete 1;');
        Observer.Expect('real parents after delete(true)', '2,3,');
        Observer.Expect('real parents after delete(false)', '2,3,');
        Observer.Expect('real log after DeleteAll(true)', 'OnInsert 1 temp=Yes;OnModify 1;OnDelete 1;OnDelete 3;');
        Observer.Expect('real parents after DeleteAll(true)', '2,');
        Observer.Expect('real rows after temp DeleteAll()', '1');
        Observer.Expect('temp rows after DeleteAll()', '0');
        Observer.Verify();
    end;

    local procedure ParentCodes() Result: Text
    var
        Parent: Record "LT CM Parent";
    begin
        if Parent.FindSet() then
            repeat
                Result += Parent.Code + ',';
            until Parent.Next() = 0;
    end;

    // Item 38: xRec inside OnValidate: the value before Validate, unchanged by assignments to Rec and by a nested Validate.
    [Test]
    procedure Item38_XRecInsideOnValidateAndOnModify()
    var
        Row: Record "LT CM Row";
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        SeedRow(1, 'old', 'oldnote');
        Row.Get(1);
        Row.Validate(Name, 'new');
        Observer.Observe('validate log', Log.Take());
        Observer.Observe('after validate', Row.Name + '|' + Row.Note);
        Row.Modify(true);
        Observer.Observe('modify log', Log.Take());
        Observer.Observe('after modify', Row.Note);
        Row.Get(1);
        Observer.Observe('stored after modify', Row.Name + '|' + Row.Note);
        Observer.Expect('validate log', 'Name.OnValidate rec=new x=old xnote=oldnote;Name.after-assign xnote=oldnote;Note.OnValidate rec=nested x=oldnote xname=old;Name.after-nested x=old xnote=oldnote note=nested;');
        Observer.Expect('after validate', 'new|nested');
        Observer.Expect('modify log', 'T.OnModify rec=new x=new cur=0;T.OnModify after-assign xnote=nested;');
        Observer.Expect('after modify', 'set-in-modify');
        Observer.Expect('stored after modify', 'new|set-in-modify');
        Observer.Verify();
    end;
}
