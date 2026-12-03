// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-commit-method
// Scope: in-scope
// Fixtures used: self-contained table 70525
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: Commit, rollback by error and asserterror, LockTable, SetLoadFields with Modify, modify of unchanged records, Rename effects.
// BC versions: 29 (27 and 28 by CI)

codeunit 56289 "LT DbT Transactions General"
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

    local procedure FailingWrite()
    var
        Rec: Record "LT DbT Tx";
    begin
        Rec.Id := 500;
        Rec.Insert(false);
        Error('failing write');
    end;

    [Test]
    procedure Asserterror_RollsBackOwnWritesOnly()
    var
        Rec: Record "LT DbT Tx";
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Add(1);
        Observer.Observe('count before', Format(Rec.Count()));
        asserterror FailingWrite();
        Observer.ObserveError('failing write');
        Observer.Observe('count after', Format(Rec.Count()));
        Observer.Observe('row 1 exists', Format(Rec.Get(1)));
        Observer.Expect('count before', '1');
        Observer.Expect('failing write|text', 'failing write');
        Observer.Expect('failing write|code', 'Dialog');
        Observer.Expect('count after', '0');
        Observer.Expect('row 1 exists', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Delete_AfterCommitRollback()
    var
        Rec: Record "LT DbT Tx";
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Add(1);
        Add(2);
        Commit();
        Rec.DeleteAll(false);
        Observer.Observe('count after deleteall', Format(Rec.Count()));
        asserterror Error('boom');
        Observer.ObserveError('error');
        Observer.Observe('count after error', Format(Rec.Count()));
        Observer.Expect('count after deleteall', '0');
        Observer.Expect('error|text', 'boom');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('count after error', '2');
        Observer.Verify();
    end;
}
