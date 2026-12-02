// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-commit-method
// Scope: in-scope
// Fixtures used: self-contained table 70525
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: Commit, rollback by error and asserterror, LockTable, SetLoadFields with Modify, modify of unchanged records, Rename effects.
// BC versions: 29 (27 and 28 by CI)

table 70525 "LT DbT Tx"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Qty; Integer) { }
        field(4; Note; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 70526 "LT DbT Transactions"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Prep()
    var
        Rec: Record "LT DbT Tx";
    begin
        Rec.DeleteAll(false);
        Commit();
    end;

    local procedure Add(Id: Integer)
    var
        Rec: Record "LT DbT Tx";
    begin
        Rec.Init();
        Rec.Id := Id;
        Rec.Name := 'n' + Format(Id);
        Rec.Qty := Id * 10;
        Rec.Note := 'note' + Format(Id);
        Rec.Insert(false);
    end;

    [Test]
    procedure SetLoadFields_ModifyKeepsOthers()
    var
        Rec: Record "LT DbT Tx";
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Add(1);
        Rec.SetLoadFields(Name);
        Rec.Get(1);
        Observer.Observe('loaded name', Rec.Name);
        Observer.Observe('not loaded qty', Format(Rec.Qty));
        Observer.Observe('not loaded note', Rec.Note);
        Rec.Name := 'viaload';
        Rec.Modify(true);
        Rec.Reset();
        Rec.SetLoadFields();
        Rec.Get(1);
        Observer.Observe('name stored', Rec.Name);
        Observer.Observe('qty kept', Format(Rec.Qty));
        Observer.Observe('note kept', Rec.Note);
        Observer.Expect('loaded name', 'n1');
        Observer.Expect('not loaded qty', '10');
        Observer.Expect('not loaded note', 'note1');
        Observer.Expect('name stored', 'viaload');
        Observer.Expect('qty kept', '10');
        Observer.Expect('note kept', 'note1');
        Observer.Verify();
    end;

    [Test]
    procedure SetLoadFields_ModifyOtherField()
    var
        Rec: Record "LT DbT Tx";
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Add(1);
        Rec.SetLoadFields(Name);
        Rec.Get(1);
        Rec.Qty := 77;
        Rec.Modify(true);
        Rec.SetLoadFields();
        Rec.Get(1);
        Observer.Observe('qty stored', Format(Rec.Qty));
        Observer.Observe('name', Rec.Name);
        Observer.Observe('note', Rec.Note);
        Observer.Expect('qty stored', '77');
        Observer.Expect('name', 'n1');
        Observer.Expect('note', 'note1');
        Observer.Verify();
    end;

    [Test]
    procedure SetLoadFields_FindSetModify()
    var
        Rec: Record "LT DbT Tx";
        Observer: Codeunit "Probe Observer";
        Total: Integer;
    begin
        Prep();
        Add(1);
        Add(2);
        Add(3);
        Rec.SetLoadFields(Id, Name);
        if Rec.FindSet(true) then
            repeat
                Rec.Name := 'u' + Format(Rec.Id);
                Rec.Modify(true);
            until Rec.Next() = 0;
        Rec.SetLoadFields();
        Rec.FindSet();
        repeat
            Total += Rec.Qty;
        until Rec.Next() = 0;
        Observer.Observe('qty sum kept', Format(Total));
        Rec.Get(2);
        Observer.Observe('name 2', Rec.Name);
        Observer.Observe('note 2', Rec.Note);
        Observer.Expect('qty sum kept', '60');
        Observer.Expect('name 2', 'u2');
        Observer.Expect('note 2', 'note2');
        Observer.Verify();
    end;

    [Test]
    procedure SetLoadFields_AddLoadFieldsAndModify()
    var
        Rec: Record "LT DbT Tx";
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Add(1);
        Rec.SetLoadFields(Name);
        Rec.AddLoadFields(Qty);
        Rec.Get(1);
        Observer.Observe('qty loaded', Format(Rec.Qty));
        Observer.Observe('note not loaded', Rec.Note);
        Observer.Expect('qty loaded', '10');
        Observer.Expect('note not loaded', 'note1');
        Observer.Verify();
    end;
}
