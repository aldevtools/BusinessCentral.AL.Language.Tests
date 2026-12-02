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

codeunit 56495 "LT CM Trigger Leads Insert"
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

    // Item 35: fields set by a table extension's OnBeforeInsert, OnInsert and OnAfterInsert; in memory and in the database.
    [Test]
    procedure Item35_TableExtensionInsertTriggers_WhatIsStored()
    var
        InsRow: Record "LT CM Ins Row";
        Stored: Record "LT CM Ins Row";
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        InsRow.Id := 1;
        InsRow.Insert(true);
        Observer.Observe('true memory', InsRow."Set By Before" + '|' + InsRow."Set By Insert" + '|' + InsRow."Set By After");
        Stored.Get(1);
        Observer.Observe('true stored', Stored."Set By Before" + '|' + Stored."Set By Insert" + '|' + Stored."Set By After");
        Clear(InsRow);
        InsRow.Id := 2;
        InsRow.Insert(false);
        Observer.Observe('false memory', InsRow."Set By Before" + '|' + InsRow."Set By Insert" + '|' + InsRow."Set By After");
        Stored.Get(2);
        Observer.Observe('false stored', Stored."Set By Before" + '|' + Stored."Set By Insert" + '|' + Stored."Set By After");
        Clear(InsRow);
        InsRow.Id := 3;
        InsRow.Insert();
        Stored.Get(3);
        Observer.Observe('no argument stored', Stored."Set By Before" + '|' + Stored."Set By Insert" + '|' + Stored."Set By After");
        Finish35(Observer);
    end;

    local procedure Finish35(var Observer: Codeunit "Probe Observer")
    var
        InsRow: Record "LT CM Ins Row";
        Stored: Record "LT CM Ins Row";
    begin
        // A Modify after Insert(true) stores what OnAfterInsert left in the variable.
        InsRow.Id := 4;
        InsRow.Insert(true);
        InsRow.Modify();
        Stored.Get(4);
        Observer.Observe('true then modify stored', Stored."Set By Before" + '|' + Stored."Set By Insert" + '|' + Stored."Set By After");
        Observer.Expect('true memory', 'before|insert|after');
        Observer.Expect('true stored', 'before|insert|');
        Observer.Expect('false memory', '||');
        Observer.Expect('false stored', '||');
        Observer.Expect('no argument stored', '||');
        Observer.Expect('true then modify stored', 'before|insert|after');
        Observer.Verify();
    end;

    // Item 40: a new row through a list TestPage, without a filter, with a filter the new key is outside, and inside.
    [Test]
    procedure Item40_PageInsert_FilteredView()
    var
        Row: Record "LT CM Row";
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        Observer.Observe('no filter', Format(TryNewRow('', 9)));
        Observer.ObserveError('no filter');
        Observer.Observe('no filter log', Log.Take());
        Observer.Observe('no filter stored', Format(Row.Get(9)));
        Observer.Observe('filter 1..5, key 7', Format(TryNewRow('1..5', 7)));
        Observer.ObserveError('filter 1..5, key 7');
        Observer.Observe('filter 1..5, key 7 log', Log.Take());
        Observer.Observe('filter 1..5, key 7 stored', Format(Row.Get(7)));
        Observer.Observe('filter 1..5, key 3', Format(TryNewRow('1..5', 3)));
        Observer.ObserveError('filter 1..5, key 3');
        Observer.Observe('filter 1..5, key 3 log', Log.Take());
        Observer.Observe('filter 1..5, key 3 stored', Format(Row.Get(3)));
        Observer.Expect('no filter', 'Yes');
        Observer.Expect('no filter|text', '');
        Observer.Expect('no filter|code', '');
        Observer.Expect('no filter log', 'P.OnInsertRecord id=9 filters=;P.OnModifyRecord id=9;T.OnModify rec= x= cur=0;T.OnModify after-assign xnote=;');
        Observer.Expect('no filter stored', 'Yes');
        Observer.Expect('filter 1..5, key 7', 'No');
        Observer.Expect('filter 1..5, key 7|text', 'Validation error for Field: ,  Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.''');
        Observer.Expect('filter 1..5, key 7|code', 'TestValidation');
        Observer.Expect('filter 1..5, key 7 log', 'P.OnInsertRecord id=7 filters=Id: 1..5;P.OnModifyRecord id=7;T.OnModify rec= x= cur=0;T.OnModify after-assign xnote=;');
        Observer.Expect('filter 1..5, key 7 stored', 'Yes');
        Observer.Expect('filter 1..5, key 3', 'Yes');
        Observer.Expect('filter 1..5, key 3|text', '');
        Observer.Expect('filter 1..5, key 3|code', '');
        Observer.Expect('filter 1..5, key 3 log', 'P.OnInsertRecord id=3 filters=Id: 1..5;P.OnModifyRecord id=3;T.OnModify rec= x= cur=0;T.OnModify after-assign xnote=;');
        Observer.Expect('filter 1..5, key 3 stored', 'Yes');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryNewRow(Filter: Text; Id: Integer)
    var
        List: TestPage "LT CM List";
    begin
        List.OpenEdit();
        if Filter <> '' then
            List.Filter.SetFilter(Id, Filter);
        List.New();
        List.Id.SetValue(Id);
        List.Amount.SetValue(1);
        List.Close();
    end;
}
