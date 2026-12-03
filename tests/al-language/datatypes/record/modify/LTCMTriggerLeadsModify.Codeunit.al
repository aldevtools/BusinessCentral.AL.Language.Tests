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

codeunit 56497 "LT CM Trigger Leads Modify"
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

    // Item 39: Rec and xRec in OnBeforeModify / OnAfterModify subscribers and the OnModify trigger.
    [Test]
    procedure Item39_ModifyEvents_RecAndXRec()
    var
        Row: Record "LT CM Row";
        Subs: Codeunit "LT CM Modify Subs";
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        SeedRow(1, 'stored', '');
        BindSubscription(Subs);
        // (a) Get, assign, Modify.
        Row.Get(1);
        Row.Name := 'a';
        Row.Modify(true);
        Observer.Observe('a get assign modify', Log.Take());
        // (b) a record never read: only the key and the new value set.
        Clear(Row);
        Row.Id := 1;
        Row.Name := 'b';
        Row.Modify(true);
        Observer.Observe('b never read', Log.Take());
        // (c) Get, Validate a field, Modify.
        Row.Get(1);
        Row.Validate(Amount, 5);
        Row.Name := 'c';
        Row.Modify(true);
        Observer.Observe('c validate then modify', Log.Take());
        UnbindSubscription(Subs);
        Observer.Expect('a get assign modify', 'S.BeforeModify rec=a x=a;T.OnModify rec=a x=a cur=0;T.OnModify after-assign xnote=;S.AfterModify rec=a x=a;');
        Observer.Expect('b never read', 'S.BeforeModify rec=b x=b;T.OnModify rec=b x=b cur=0;T.OnModify after-assign xnote=;S.AfterModify rec=b x=b;');
        Observer.Expect('c validate then modify', 'S.BeforeModify rec=c x=c;T.OnModify rec=c x=c cur=0;T.OnModify after-assign xnote=set-in-modify;S.AfterModify rec=c x=c;');
        Observer.Verify();
    end;

    // Item 39: the same events for an edit through a card TestPage.
    [Test]
    procedure Item39_ModifyEvents_PageEdit()
    var
        Card: TestPage "LT CM Card";
        Subs: Codeunit "LT CM Modify Subs";
        Row: Record "LT CM Row";
        Observer: Codeunit "Probe Observer";
    begin
        Reset();
        SeedRow(1, 'stored', '');
        BindSubscription(Subs);
        Row.Get(1);
        Card.OpenEdit();
        Card.GoToRecord(Row);
        Card.Name.SetValue('pg');
        Card.Close();
        UnbindSubscription(Subs);
        Observer.Observe('page edit', Log.Take());
        Observer.Expect('page edit', 'Name.OnValidate rec=pg x=stored xnote=;Name.after-assign xnote=;Note.OnValidate rec=nested x= xname=stored;Name.after-nested x=stored xnote= note=nested;S.BeforeModify rec=pg x=stored;T.OnModify rec=pg x=stored cur=0;T.OnModify after-assign xnote=;S.AfterModify rec=pg x=stored;');
        Observer.Verify();
    end;
}
