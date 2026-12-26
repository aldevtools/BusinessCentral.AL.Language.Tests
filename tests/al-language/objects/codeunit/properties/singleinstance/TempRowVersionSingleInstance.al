// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table "TRV Row" (76920, TempRowVersionCopies.al), own codeunits 76932 and 76933
// local object: the temporary record held by a SingleInstance codeunit is what is under test.
// Probe (al-runner, pin bump group "contradicts", part A): SystemRowVersion of a temporary row that a SingleInstance codeunit holds,
//   written in one test and read in the next test of the same codeunit (a fresh row and a copy of a database row), and after a new
//   temporary write in the later test.
// Probe: every literal asserted below is what BC produced. Facts: the next test of the codeunit still sees both rows with their held
//   values (fresh 0, db copy db); a row inserted after Init of the buffer positioned on the db copy holds db; the earlier rows keep
//   their values after that write.
// BC versions: 27, 28, 29

codeunit 76932 "TRV SI Holder"
{
    SingleInstance = true;

    var
        TempRow: Record "TRV Row" temporary;
        HeldDbV: BigInteger;

    procedure Fill()
    var
        Db: Record "TRV Row";
    begin
        TempRow.Reset();
        TempRow.DeleteAll();
        Db.DeleteAll();
        Db.Init();
        Db.Id := 'D1';
        Db.Insert();
        Db.Get('D1');
        HeldDbV := Db.SystemRowVersion;
        TempRow.Init();
        TempRow.Id := 'S';
        TempRow.Insert();
        TempRow := Db;
        TempRow.Insert();
    end;

    procedure DbV(): BigInteger
    begin
        exit(HeldDbV);
    end;

    procedure Version(Id: Code[20]): BigInteger
    begin
        TempRow.Reset();
        TempRow.Get(Id);
        exit(TempRow.SystemRowVersion);
    end;

    procedure AddFresh(Id: Code[20])
    begin
        TempRow.Init();
        TempRow.Id := Id;
        TempRow.Insert();
    end;

    procedure CountAt(V: BigInteger): Integer
    begin
        TempRow.Reset();
        TempRow.SetRange(SystemRowVersion, V);
        exit(TempRow.Count());
    end;

    procedure RowCount(): Integer
    begin
        TempRow.Reset();
        exit(TempRow.Count());
    end;
}

codeunit 76933 "TRV SI Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Rel(V: BigInteger; DbV: BigInteger): Text
    begin
        if V = 0 then
            exit('zero');
        if V = DbV then
            exit('db');
        if V > DbV then
            exit('above db');
        if V > 0 then
            exit('positive below db');
        exit('negative');
    end;

    [Test]
    procedure SingleInstance_1_Write()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Codeunit "TRV SI Holder";
    begin
        Holder.Fill();
        Observer.Observe('fresh', Rel(Holder.Version('S'), Holder.DbV()));
        Observer.Observe('db copy', Rel(Holder.Version('D1'), Holder.DbV()));
        Observer.Expect('fresh', 'zero');
        Observer.Expect('db copy', 'db');
        Observer.Verify();
    end;

    [Test]
    procedure SingleInstance_2_ReadInNextTest()
    var
        Observer: Codeunit "Probe Observer";
        Holder: Codeunit "TRV SI Holder";
        DbV: BigInteger;
    begin
        DbV := Holder.DbV();
        Observer.Observe('rows held', Format(Holder.RowCount()));
        Observer.Observe('db version kept nonzero', Format(DbV <> 0));
        if Holder.RowCount() = 2 then begin
            Observer.Observe('fresh', Rel(Holder.Version('S'), DbV));
            Observer.Observe('db copy', Rel(Holder.Version('D1'), DbV));
            Observer.Observe('=0 count', Format(Holder.CountAt(0)));
            Observer.Observe('=db count', Format(Holder.CountAt(DbV)));
            Holder.AddFresh('N');
            Observer.Observe('new fresh', Rel(Holder.Version('N'), DbV));
            Observer.Observe('fresh after new write', Rel(Holder.Version('S'), DbV));
            Observer.Observe('db copy after new write', Rel(Holder.Version('D1'), DbV));
            Observer.Observe('=0 count after new write', Format(Holder.CountAt(0)));
        end;
        Observer.Expect('rows held', '2');
        Observer.Expect('db version kept nonzero', 'Yes');
        Observer.Expect('fresh', 'zero');
        Observer.Expect('db copy', 'db');
        Observer.Expect('=0 count', '1');
        Observer.Expect('=db count', '1');
        Observer.Expect('new fresh', 'db');
        Observer.Expect('fresh after new write', 'zero');
        Observer.Expect('db copy after new write', 'db');
        Observer.Expect('=0 count after new write', '1');
        Observer.Verify();
    end;
}
