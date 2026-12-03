// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-commit-method
// Scope: in-scope
// Fixtures used: self-contained table 70525
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: Commit, rollback by error and asserterror, LockTable, SetLoadFields with Modify, modify of unchanged records, Rename effects.
// BC versions: 29 (27 and 28 by CI)

codeunit 56291 "LT DbT Transactions LockTable"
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

    [Test]
    procedure LockTable_EmptyTable()
    var
        Rec: Record "LT DbT Tx";
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Rec.LockTable();
        Observer.Observe('isempty', Format(Rec.IsEmpty()));
        Observer.Observe('findfirst', Format(Rec.FindFirst()));
        Observer.Expect('isempty', 'Yes');
        Observer.Expect('findfirst', 'No');
        Observer.Verify();
    end;
}
