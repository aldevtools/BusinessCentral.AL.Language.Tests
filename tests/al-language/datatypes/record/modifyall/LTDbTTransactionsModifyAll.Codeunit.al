// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-commit-method
// Scope: in-scope
// Fixtures used: self-contained table 70525
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: Commit, rollback by error and asserterror, LockTable, SetLoadFields with Modify, modify of unchanged records, Rename effects.
// BC versions: 29 (27 and 28 by CI)

codeunit 56290 "LT DbT Transactions ModifyAll"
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
    procedure ModifyAll_Basics()
    var
        Rec: Record "LT DbT Tx";
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Add(1);
        Add(2);
        Add(3);
        Rec.SetFilter(Id, '>1');
        Rec.ModifyAll(Qty, 0);
        Rec.Reset();
        Rec.FindSet();
        repeat
            Observer.Observe('qty of ' + Format(Rec.Id), Format(Rec.Qty));
        until Rec.Next() = 0;
        Rec.SetRange(Id, 99);
        Rec.ModifyAll(Qty, 5);
        Observer.Observe('empty set ok', 'done');
        Rec.Reset();
        Rec.ModifyAll(Note, '');
        Rec.FindFirst();
        Observer.Observe('note blank', Rec.Note);
        Observer.Expect('qty of 1', '10');
        Observer.Expect('qty of 2', '0');
        Observer.Expect('qty of 3', '0');
        Observer.Expect('empty set ok', 'done');
        Observer.Expect('note blank', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyAll_PrimaryKeyField()
    var
        Rec: Record "LT DbT Tx";
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Add(1);
        Add(2);
        asserterror Rec.ModifyAll(Id, 5);
        Observer.ObserveError('modifyall primary key');
        Observer.Observe('count', Format(Rec.Count()));
        Observer.Expect('modifyall primary key|text', 'The MODIFYALL function cannot be used on the Id field in the LT DbT Tx table because it is part of the primary key.');
        Observer.Expect('modifyall primary key|code', 'DB:Ok');
        Observer.Expect('count', '0');
        Observer.Verify();
    end;
}
