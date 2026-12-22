// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setloadfields-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 55432-55435 in XRecNotLoadedObjects.al.
// Probe (al-runner 10948): what xRec and Rec hold in Modify(true), Rename and DeleteAll(true) table and table extension
//   triggers, and in Insert(false) and Delete(false) event subscribers, when the record variable did not load every field.
//   The subscribers read xRec through a table procedure on Rec, because the Insert and Delete events have no xRec parameter.
// Setups: Load_* = SetLoadFields(A) and Get. CopyPart_* = the same on another variable, then Copy. CopyFull_* = Get of every
//   field on another variable, then Copy. After that, another variable changes C in the database (K1; DeleteAll: K1 and K2).
// Facts:
//   - No statement raises an error, and every site reads all four fields of xRec and of Rec.
//   - xRec holds what Rec holds at every site. Rename is the exception: xRec has the old key.
//   - Load_* and CopyPart_* give the same values. A field that was not loaded (B, C) has the value of the row, so C shows the
//     other variable's change. Modify(true) and Rename keep that change in the stored row.
//   - CopyFull_* keeps the values of the copy (C is the old value). Modify(true) writes the old C over the other change, and
//     Rename stores the old C under the new key. DeleteAll(true) reads the rows again and shows the changed C.
//   - Insert(false) with a new key after the read: the unloaded fields come from the row that was read, and are stored.
//   - Not measured: whether BC loads the missing fields before the first trigger or when the first site reads them (every
//     first site here reads all fields). XRecWholeTests.al Row_LoadFields_DeleteTrue reads Variant copies only.
// BC versions: 27, 28, 29
codeunit 55436 "LT XRN NotLoaded Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT XRN Log";

    local procedure Start()
    var
        T: Record "LT XRN Row";
    begin
        T.DeleteAll(false);
        Seed('K1', '1');
        Seed('K2', '2');
        Seed('K3', '3');
        Log.Reset();
    end;

    local procedure Seed(Key1: Code[10]; Suffix: Text)
    var
        T: Record "LT XRN Row";
    begin
        T.Init();
        T.K := Key1;
        T.A := 'a' + Suffix;
        T.B := 'b' + Suffix;
        T.C := 'c' + Suffix;
        T.Insert(false);
    end;

    local procedure ChangeInDatabase(Key1: Code[10]; NewC: Text[10])
    var
        T: Record "LT XRN Row";
    begin
        T.Get(Key1);
        T.C := NewC;
        T.Modify(false);
    end;

    local procedure Flush(var Observer: Codeunit "Probe Observer")
    var
        i: Integer;
    begin
        Observer.Observe('lines', Format(Log.Count()));
        for i := 1 to Log.Count() do
            Observer.Observe(Format(i), Log.Line(i));
        Log.Reset();
    end;

    local procedure ObserveStored(var Observer: Codeunit "Probe Observer")
    var
        T: Record "LT XRN Row";
        Rows: Text;
    begin
        if T.FindSet() then
            repeat
                Rows += T.K + '/' + T.A + '/' + T.B + '/' + T.C + ';';
            until T.Next() = 0;
        Observer.Observe('db', Rows);
    end;

    [Test]
    procedure Load_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRN Row";
    begin
        Start();
        R.SetLoadFields(A);
        R.Get('K1');
        ChangeInDatabase('K1', 'dbC1');
        R.A := 'nA';
        R.Modify(true);
        Flush(Observer);
        ObserveStored(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'E.BM x=K1/nA/b1/dbC1 r=K1/nA/b1/dbC1');
        Observer.Expect('2', 'T.M x=K1/nA/b1/dbC1 r=K1/nA/b1/dbC1');
        Observer.Expect('3', 'E.M x=K1/nA/b1/dbC1 r=K1/nA/b1/dbC1');
        Observer.Expect('4', 'E.AM x=K1/nA/b1/dbC1 r=K1/nA/b1/dbC1');
        Observer.Expect('db', 'K1/nA/b1/dbC1;K2/a2/b2/c2;K3/a3/b3/c3;');
        Observer.Verify();
    end;

    [Test]
    procedure Load_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRN Row";
    begin
        Start();
        R.SetLoadFields(A);
        R.Get('K1');
        ChangeInDatabase('K1', 'dbC1');
        R.Rename('K9');
        Flush(Observer);
        ObserveStored(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'E.BR x=K1/a1/b1/dbC1 r=K9/a1/b1/dbC1');
        Observer.Expect('2', 'T.R x=K1/a1/b1/dbC1 r=K9/a1/b1/dbC1');
        Observer.Expect('3', 'E.R x=K1/a1/b1/dbC1 r=K9/a1/b1/dbC1');
        Observer.Expect('4', 'E.AR x=K1/a1/b1/dbC1 r=K9/a1/b1/dbC1');
        Observer.Expect('db', 'K2/a2/b2/c2;K3/a3/b3/c3;K9/a1/b1/dbC1;');
        Observer.Verify();
    end;

    [Test]
    procedure Load_DeleteAllTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRN Row";
    begin
        Start();
        R.SetLoadFields(A);
        R.Get('K1');
        ChangeInDatabase('K1', 'dbC1');
        ChangeInDatabase('K2', 'dbC2');
        R.SetRange(K, 'K1', 'K3');
        R.DeleteAll(true);
        Flush(Observer);
        ObserveStored(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'E.BD x=K1/a1/b1/dbC1 r=K1/a1/b1/dbC1');
        Observer.Expect('2', 'T.D x=K1/a1/b1/dbC1 r=K1/a1/b1/dbC1');
        Observer.Expect('3', 'E.D x=K1/a1/b1/dbC1 r=K1/a1/b1/dbC1');
        Observer.Expect('4', 'E.AD x=K1/a1/b1/dbC1 r=K1/a1/b1/dbC1');
        Observer.Expect('5', 'E.BD x=K2/a2/b2/dbC2 r=K2/a2/b2/dbC2');
        Observer.Expect('6', 'T.D x=K2/a2/b2/dbC2 r=K2/a2/b2/dbC2');
        Observer.Expect('7', 'E.D x=K2/a2/b2/dbC2 r=K2/a2/b2/dbC2');
        Observer.Expect('8', 'E.AD x=K2/a2/b2/dbC2 r=K2/a2/b2/dbC2');
        Observer.Expect('9', 'E.BD x=K3/a3/b3/c3 r=K3/a3/b3/c3');
        Observer.Expect('10', 'T.D x=K3/a3/b3/c3 r=K3/a3/b3/c3');
        Observer.Expect('11', 'E.D x=K3/a3/b3/c3 r=K3/a3/b3/c3');
        Observer.Expect('12', 'E.AD x=K3/a3/b3/c3 r=K3/a3/b3/c3');
        Observer.Expect('db', '');
        Observer.Verify();
    end;

    [Test]
    procedure Load_SubInsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        Subs: Codeunit "LT XRN Subs";
        R: Record "LT XRN Row";
    begin
        Start();
        R.SetLoadFields(A);
        R.Get('K1');
        ChangeInDatabase('K1', 'dbC1');
        BindSubscription(Subs);
        R.K := 'K7';
        R.Insert(false);
        Flush(Observer);
        ObserveStored(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BI x=K7/a1/b1/dbC1 r=K7/a1/b1/dbC1');
        Observer.Expect('2', 'S.AI x=K7/a1/b1/dbC1 r=K7/a1/b1/dbC1');
        Observer.Expect('db', 'K1/a1/b1/dbC1;K2/a2/b2/c2;K3/a3/b3/c3;K7/a1/b1/dbC1;');
        Observer.Verify();
    end;

    [Test]
    procedure Load_SubDeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        Subs: Codeunit "LT XRN Subs";
        R: Record "LT XRN Row";
    begin
        Start();
        R.SetLoadFields(A);
        R.Get('K1');
        ChangeInDatabase('K1', 'dbC1');
        BindSubscription(Subs);
        R.Delete(false);
        Flush(Observer);
        ObserveStored(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BD x=K1/a1/b1/dbC1 r=K1/a1/b1/dbC1');
        Observer.Expect('2', 'S.AD x=K1/a1/b1/dbC1 r=K1/a1/b1/dbC1');
        Observer.Expect('db', 'K2/a2/b2/c2;K3/a3/b3/c3;');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPart_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRN Row";
        O2: Record "LT XRN Row";
    begin
        Start();
        O2.SetLoadFields(A);
        O2.Get('K1');
        R.Copy(O2);
        ChangeInDatabase('K1', 'dbC1');
        R.A := 'nA';
        R.Modify(true);
        Flush(Observer);
        ObserveStored(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'E.BM x=K1/nA/b1/dbC1 r=K1/nA/b1/dbC1');
        Observer.Expect('2', 'T.M x=K1/nA/b1/dbC1 r=K1/nA/b1/dbC1');
        Observer.Expect('3', 'E.M x=K1/nA/b1/dbC1 r=K1/nA/b1/dbC1');
        Observer.Expect('4', 'E.AM x=K1/nA/b1/dbC1 r=K1/nA/b1/dbC1');
        Observer.Expect('db', 'K1/nA/b1/dbC1;K2/a2/b2/c2;K3/a3/b3/c3;');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPart_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRN Row";
        O2: Record "LT XRN Row";
    begin
        Start();
        O2.SetLoadFields(A);
        O2.Get('K1');
        R.Copy(O2);
        ChangeInDatabase('K1', 'dbC1');
        R.Rename('K9');
        Flush(Observer);
        ObserveStored(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'E.BR x=K1/a1/b1/dbC1 r=K9/a1/b1/dbC1');
        Observer.Expect('2', 'T.R x=K1/a1/b1/dbC1 r=K9/a1/b1/dbC1');
        Observer.Expect('3', 'E.R x=K1/a1/b1/dbC1 r=K9/a1/b1/dbC1');
        Observer.Expect('4', 'E.AR x=K1/a1/b1/dbC1 r=K9/a1/b1/dbC1');
        Observer.Expect('db', 'K2/a2/b2/c2;K3/a3/b3/c3;K9/a1/b1/dbC1;');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPart_DeleteAllTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRN Row";
        O2: Record "LT XRN Row";
    begin
        Start();
        O2.SetLoadFields(A);
        O2.Get('K1');
        R.Copy(O2);
        ChangeInDatabase('K1', 'dbC1');
        ChangeInDatabase('K2', 'dbC2');
        R.SetRange(K, 'K1', 'K3');
        R.DeleteAll(true);
        Flush(Observer);
        ObserveStored(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'E.BD x=K1/a1/b1/dbC1 r=K1/a1/b1/dbC1');
        Observer.Expect('2', 'T.D x=K1/a1/b1/dbC1 r=K1/a1/b1/dbC1');
        Observer.Expect('3', 'E.D x=K1/a1/b1/dbC1 r=K1/a1/b1/dbC1');
        Observer.Expect('4', 'E.AD x=K1/a1/b1/dbC1 r=K1/a1/b1/dbC1');
        Observer.Expect('5', 'E.BD x=K2/a2/b2/dbC2 r=K2/a2/b2/dbC2');
        Observer.Expect('6', 'T.D x=K2/a2/b2/dbC2 r=K2/a2/b2/dbC2');
        Observer.Expect('7', 'E.D x=K2/a2/b2/dbC2 r=K2/a2/b2/dbC2');
        Observer.Expect('8', 'E.AD x=K2/a2/b2/dbC2 r=K2/a2/b2/dbC2');
        Observer.Expect('9', 'E.BD x=K3/a3/b3/c3 r=K3/a3/b3/c3');
        Observer.Expect('10', 'T.D x=K3/a3/b3/c3 r=K3/a3/b3/c3');
        Observer.Expect('11', 'E.D x=K3/a3/b3/c3 r=K3/a3/b3/c3');
        Observer.Expect('12', 'E.AD x=K3/a3/b3/c3 r=K3/a3/b3/c3');
        Observer.Expect('db', '');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPart_SubInsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        Subs: Codeunit "LT XRN Subs";
        R: Record "LT XRN Row";
        O2: Record "LT XRN Row";
    begin
        Start();
        O2.SetLoadFields(A);
        O2.Get('K1');
        R.Copy(O2);
        ChangeInDatabase('K1', 'dbC1');
        BindSubscription(Subs);
        R.K := 'K7';
        R.Insert(false);
        Flush(Observer);
        ObserveStored(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BI x=K7/a1/b1/dbC1 r=K7/a1/b1/dbC1');
        Observer.Expect('2', 'S.AI x=K7/a1/b1/dbC1 r=K7/a1/b1/dbC1');
        Observer.Expect('db', 'K1/a1/b1/dbC1;K2/a2/b2/c2;K3/a3/b3/c3;K7/a1/b1/dbC1;');
        Observer.Verify();
    end;

    [Test]
    procedure CopyPart_SubDeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        Subs: Codeunit "LT XRN Subs";
        R: Record "LT XRN Row";
        O2: Record "LT XRN Row";
    begin
        Start();
        O2.SetLoadFields(A);
        O2.Get('K1');
        R.Copy(O2);
        ChangeInDatabase('K1', 'dbC1');
        BindSubscription(Subs);
        R.Delete(false);
        Flush(Observer);
        ObserveStored(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BD x=K1/a1/b1/dbC1 r=K1/a1/b1/dbC1');
        Observer.Expect('2', 'S.AD x=K1/a1/b1/dbC1 r=K1/a1/b1/dbC1');
        Observer.Expect('db', 'K2/a2/b2/c2;K3/a3/b3/c3;');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFull_ModifyTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRN Row";
        O2: Record "LT XRN Row";
    begin
        Start();
        O2.Get('K1');
        R.Copy(O2);
        ChangeInDatabase('K1', 'dbC1');
        R.A := 'nA';
        R.Modify(true);
        Flush(Observer);
        ObserveStored(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'E.BM x=K1/nA/b1/c1 r=K1/nA/b1/c1');
        Observer.Expect('2', 'T.M x=K1/nA/b1/c1 r=K1/nA/b1/c1');
        Observer.Expect('3', 'E.M x=K1/nA/b1/c1 r=K1/nA/b1/c1');
        Observer.Expect('4', 'E.AM x=K1/nA/b1/c1 r=K1/nA/b1/c1');
        Observer.Expect('db', 'K1/nA/b1/c1;K2/a2/b2/c2;K3/a3/b3/c3;');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFull_Rename()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRN Row";
        O2: Record "LT XRN Row";
    begin
        Start();
        O2.Get('K1');
        R.Copy(O2);
        ChangeInDatabase('K1', 'dbC1');
        R.Rename('K9');
        Flush(Observer);
        ObserveStored(Observer);
        Observer.Expect('lines', '4');
        Observer.Expect('1', 'E.BR x=K1/a1/b1/c1 r=K9/a1/b1/c1');
        Observer.Expect('2', 'T.R x=K1/a1/b1/c1 r=K9/a1/b1/c1');
        Observer.Expect('3', 'E.R x=K1/a1/b1/c1 r=K9/a1/b1/c1');
        Observer.Expect('4', 'E.AR x=K1/a1/b1/c1 r=K9/a1/b1/c1');
        Observer.Expect('db', 'K2/a2/b2/c2;K3/a3/b3/c3;K9/a1/b1/c1;');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFull_DeleteAllTrue()
    var
        Observer: Codeunit "Probe Observer";
        R: Record "LT XRN Row";
        O2: Record "LT XRN Row";
    begin
        Start();
        O2.Get('K1');
        R.Copy(O2);
        ChangeInDatabase('K1', 'dbC1');
        ChangeInDatabase('K2', 'dbC2');
        R.SetRange(K, 'K1', 'K3');
        R.DeleteAll(true);
        Flush(Observer);
        ObserveStored(Observer);
        Observer.Expect('lines', '12');
        Observer.Expect('1', 'E.BD x=K1/a1/b1/dbC1 r=K1/a1/b1/dbC1');
        Observer.Expect('2', 'T.D x=K1/a1/b1/dbC1 r=K1/a1/b1/dbC1');
        Observer.Expect('3', 'E.D x=K1/a1/b1/dbC1 r=K1/a1/b1/dbC1');
        Observer.Expect('4', 'E.AD x=K1/a1/b1/dbC1 r=K1/a1/b1/dbC1');
        Observer.Expect('5', 'E.BD x=K2/a2/b2/dbC2 r=K2/a2/b2/dbC2');
        Observer.Expect('6', 'T.D x=K2/a2/b2/dbC2 r=K2/a2/b2/dbC2');
        Observer.Expect('7', 'E.D x=K2/a2/b2/dbC2 r=K2/a2/b2/dbC2');
        Observer.Expect('8', 'E.AD x=K2/a2/b2/dbC2 r=K2/a2/b2/dbC2');
        Observer.Expect('9', 'E.BD x=K3/a3/b3/c3 r=K3/a3/b3/c3');
        Observer.Expect('10', 'T.D x=K3/a3/b3/c3 r=K3/a3/b3/c3');
        Observer.Expect('11', 'E.D x=K3/a3/b3/c3 r=K3/a3/b3/c3');
        Observer.Expect('12', 'E.AD x=K3/a3/b3/c3 r=K3/a3/b3/c3');
        Observer.Expect('db', '');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFull_SubInsertFalse()
    var
        Observer: Codeunit "Probe Observer";
        Subs: Codeunit "LT XRN Subs";
        R: Record "LT XRN Row";
        O2: Record "LT XRN Row";
    begin
        Start();
        O2.Get('K1');
        R.Copy(O2);
        ChangeInDatabase('K1', 'dbC1');
        BindSubscription(Subs);
        R.K := 'K7';
        R.Insert(false);
        Flush(Observer);
        ObserveStored(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BI x=K7/a1/b1/c1 r=K7/a1/b1/c1');
        Observer.Expect('2', 'S.AI x=K7/a1/b1/c1 r=K7/a1/b1/c1');
        Observer.Expect('db', 'K1/a1/b1/dbC1;K2/a2/b2/c2;K3/a3/b3/c3;K7/a1/b1/c1;');
        Observer.Verify();
    end;

    [Test]
    procedure CopyFull_SubDeleteFalse()
    var
        Observer: Codeunit "Probe Observer";
        Subs: Codeunit "LT XRN Subs";
        R: Record "LT XRN Row";
        O2: Record "LT XRN Row";
    begin
        Start();
        O2.Get('K1');
        R.Copy(O2);
        ChangeInDatabase('K1', 'dbC1');
        BindSubscription(Subs);
        R.Delete(false);
        Flush(Observer);
        ObserveStored(Observer);
        Observer.Expect('lines', '2');
        Observer.Expect('1', 'S.BD x=K1/a1/b1/c1 r=K1/a1/b1/c1');
        Observer.Expect('2', 'S.AD x=K1/a1/b1/c1 r=K1/a1/b1/c1');
        Observer.Expect('db', 'K2/a2/b2/c2;K3/a3/b3/c3;');
        Observer.Verify();
    end;
}
