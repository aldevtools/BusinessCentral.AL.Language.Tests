// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/database/database-commit-method
// Scope: in-scope
// Fixtures used: self-contained table 70525
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: Commit, rollback by error and asserterror, LockTable, SetLoadFields with Modify, modify of unchanged records, Rename effects.
// BC versions: 29 (27 and 28 by CI)

codeunit 56288 "LT DbT Transactions Rename"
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
    procedure Rename_Effects()
    var
        Rec: Record "LT DbT Tx";
        Other: Record "LT DbT Tx";
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Add(1);
        Add(2);
        Rec.Get(1);
        Rec.Rename(10);
        Observer.Observe('id on var', Format(Rec.Id));
        Observer.Observe('old key exists', Format(Other.Get(1)));
        Observer.Observe('new key exists', Format(Other.Get(10)));
        Observer.Observe('other fields kept', Other.Name + '/' + Format(Other.Qty) + '/' + Other.Note);
        Observer.Observe('count', Format(Other.Count()));
        Observer.Expect('id on var', '10');
        Observer.Expect('old key exists', 'No');
        Observer.Expect('new key exists', 'Yes');
        Observer.Expect('other fields kept', 'n1/10/note1');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_ErrorLeavesRecord()
    var
        Rec: Record "LT DbT Tx";
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Add(1);
        Add(2);
        Commit();
        Rec.Get(1);
        asserterror Rec.Rename(2);
        Observer.ObserveError('rename onto existing');
        Observer.Observe('id on var', Format(Rec.Id));
        Observer.Observe('count', Format(Rec.Count()));
        Observer.Expect('rename onto existing|text', 'The record in table LT DbT Tx already exists. Identification fields and values: Id=''2''');
        Observer.Expect('rename onto existing|code', 'DB:RecordExists');
        Observer.Expect('id on var', '1');
        Observer.Expect('count', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_ToZeroAndNegative()
    var
        Rec: Record "LT DbT Tx";
        Observer: Codeunit "Probe Observer";
    begin
        Prep();
        Add(1);
        Rec.Get(1);
        Rec.Rename(0);
        Observer.Observe('id', Format(Rec.Id));
        Rec.Rename(-5);
        Observer.Observe('id negative', Format(Rec.Id));
        Observer.Observe('count', Format(Rec.Count()));
        Observer.Expect('id', '0');
        Observer.Expect('id negative', '-5');
        Observer.Expect('count', '1');
        Observer.Verify();
    end;
}
