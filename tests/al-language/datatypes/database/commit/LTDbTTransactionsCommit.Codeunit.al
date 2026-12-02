// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-commit-method
// Scope: in-scope
// Fixtures used: self-contained table 70525
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: Commit, rollback by error and asserterror, LockTable, SetLoadFields with Modify, modify of unchanged records, Rename effects.
// BC versions: 29 (27 and 28 by CI)

codeunit 56286 "LT DbT Transactions Commit"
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
    procedure Commit_ThenAsserterror()
    var
        Rec: Record "LT DbT Tx";
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Add(1);
        Commit();
        Add(2);
        asserterror FailingWrite();
        Observer.ObserveError('failing write');
        Observer.Observe('count after rollback', Format(Rec.Count()));
        Observer.Observe('row 500', Format(Rec.Get(500)));
        Observer.Observe('row 2', Format(Rec.Get(2)));
        Observer.Expect('failing write|text', 'failing write');
        Observer.Expect('failing write|code', 'Dialog');
        Observer.Expect('count after rollback', '1');
        Observer.Expect('row 500', 'No');
        Observer.Expect('row 2', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure Commit_KeepsRowsAfterLaterError()
    var
        Rec: Record "LT DbT Tx";
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Add(1);
        Add(2);
        Commit();
        Rec.Get(1);
        Rec.Name := 'changed';
        Rec.Modify(true);
        asserterror Error('boom');
        Observer.ObserveError('plain error');
        Rec.Get(1);
        Observer.Observe('name after error', Rec.Name);
        Observer.Observe('count', Format(Rec.Count()));
        Observer.Expect('plain error|text', 'boom');
        Observer.Expect('plain error|code', 'Dialog');
        Observer.Expect('name after error', 'n1');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Commit_InsideAsserterror()
    var
        Rec: Record "LT DbT Tx";
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Add(1);
        Commit();
        Add(2);
        Commit();
        Add(3);
        asserterror Error('x');
        Observer.ObserveError('error');
        Observer.Observe('count', Format(Rec.Count()));
        Observer.Observe('3 exists', Format(Rec.Get(3)));
        Observer.Expect('error|text', 'x');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('count', '2');
        Observer.Expect('3 exists', 'No');
        Observer.Verify();
    end;
}
