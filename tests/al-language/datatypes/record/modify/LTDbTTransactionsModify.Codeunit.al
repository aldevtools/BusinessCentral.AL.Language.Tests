// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-commit-method
// Scope: in-scope
// Fixtures used: self-contained table 70525
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: Commit, rollback by error and asserterror, LockTable, SetLoadFields with Modify, modify of unchanged records, Rename effects.
// BC versions: 29 (27 and 28 by CI)

codeunit 56287 "LT DbT Transactions Modify"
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
    procedure Modify_AfterCommitRollback()
    var
        Rec: Record "LT DbT Tx";
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Add(1);
        Commit();
        Rec.Get(1);
        Rec.Qty := 999;
        Rec.Modify(true);
        asserterror Error('boom');
        Observer.ObserveError('error');
        Rec.Get(1);
        Observer.Observe('qty after error', Format(Rec.Qty));
        Observer.Expect('error|text', 'boom');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('qty after error', '10');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_UnchangedAndReturn()
    var
        Rec: Record "LT DbT Tx";
        Other: Record "LT DbT Tx";
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Prep();
        Add(1);
        Rec.Get(1);
        Ok := Rec.Modify(true);
        Observer.Observe('unchanged modify returns', Format(Ok));
        Other.Get(1);
        Other.Qty := 5;
        Other.Modify(true);
        Ok := Rec.Modify(true);
        Observer.Observe('stale modify returns', Format(Ok));
        Rec.Get(1);
        Observer.Observe('qty after stale modify', Format(Rec.Qty));
        Observer.Expect('unchanged modify returns', 'Yes');
        Observer.Expect('stale modify returns', 'Yes');
        Observer.Expect('qty after stale modify', '10');
        Observer.Verify();
    end;

    [Test]
    procedure Modify_StaleRecordOverwrites()
    var
        Rec: Record "LT DbT Tx";
        Other: Record "LT DbT Tx";
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Add(1);
        Rec.Get(1);
        Other.Get(1);
        Other.Qty := 5;
        Other.Modify(true);
        Rec.Name := 'stale';
        Observer.Observe('stale modify returns', Format(Rec.Modify(true)));
        Rec.Get(1);
        Observer.Observe('name', Rec.Name);
        Observer.Observe('qty', Format(Rec.Qty));
        Observer.Expect('stale modify returns', 'Yes');
        Observer.Expect('name', 'stale');
        Observer.Expect('qty', '10');
        Observer.Verify();
    end;
}
