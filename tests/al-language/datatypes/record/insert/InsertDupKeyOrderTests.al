// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-insert--method
// Probe (al-runner 10948): which duplicate error a database or temporary Insert reports when a row with its primary key
// and a row with its SystemId exist. Sites: T table OnInsert, E table extension OnInsert, S OnBeforeInsertEvent subscriber,
// X a plain Insert with the SystemId assigned. Writer: 1 Rec.Insert(false), 2 Rec.Insert(true), 3 another variable inserts,
// 4 a Get of a committed row. States: 1 Get, 2 SetLoadFields, 3 Copy, 4 temporary, 5 fresh.
// BC versions: 27, 28, 29

codeunit 64985 "LT DKO Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Go(Site: Text; W: Integer; Pk: Boolean; S: Integer; St: Integer; Rn: Boolean; G: Boolean): Text
    var
        T: Record "LT DKO Row";
        Mode: Codeunit "LT DKO Mode";
        Sub: Codeunit "LT DKO Sub";
        Ok: Boolean;
        Msg: Text;
        Out: Text;
    begin
        T.DeleteAll(false);
        T.K := 'K1';
        T.A := 'a1';
        T.Insert(false);
        Mode.Arm(Site, W, Pk, S, St, Rn, G);
        Commit();
        ClearLastError();
        if Site = 'S' then
            BindSubscription(Sub);
        Ok := Codeunit.Run(Codeunit::"LT DKO Worker");
        if Site = 'S' then
            UnbindSubscription(Sub);
        Msg := GetLastErrorText();
        if Msg.Contains('System ID=') then
            Msg := 'SYSID ' + CopyStr(Msg, 1, 40)
        else
            if Msg.Contains('already exists') then
                Msg := 'KEY ' + CopyStr(Msg, StrLen(Msg) - 20);
        Out := Format(Ok) + '|' + GetLastErrorCode() + '|' + CopyStr(Msg, 1, 90) + '|' + Mode.All() + '|db ';
        T.Reset();
        if T.FindSet() then
            repeat
                Out += T.K + '/' + T.A + ';';
            until T.Next() = 0;
        if G then
            Out := Format(Ok) + '|' + Mode.All().Split(';').Get(1) + '|' + CopyStr(Out, StrPos(Out, '|db ') + 1);
        exit(Out);
    end;

    [Test]
    procedure O_T1_Ps_Is()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('T', 1, true, 1, 1, true, false));
        Observer.Observe('state 2', Go('T', 1, true, 1, 2, true, false));
        Observer.Observe('state 3', Go('T', 1, true, 1, 3, true, false));
        Observer.Observe('state 4', Go('T', 1, true, 1, 4, true, false));
        Observer.Observe('state 5', Go('T', 1, true, 1, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_T1_Ps_Is_G()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('T', 1, true, 1, 1, true, true));
        Observer.Observe('state 2', Go('T', 1, true, 1, 2, true, true));
        Observer.Observe('state 3', Go('T', 1, true, 1, 3, true, true));
        Observer.Observe('state 4', Go('T', 1, true, 1, 4, true, true));
        Observer.Observe('state 5', Go('T', 1, true, 1, 5, true, true));
        Observer.Expect('state 1', 'Yes|ins=No|db K1/a1;K9/a1;');
        Observer.Expect('state 2', 'Yes|ins=No|db K1/a1;K9/a1;');
        Observer.Expect('state 3', 'Yes|ins=No|db K1/a1;K9/a1;');
        Observer.Expect('state 4', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 5', 'Yes|ins=No|db K1/a1;K9/a9;');
        Observer.Verify();
    end;

    [Test]
    procedure O_T1_Ps_Id()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('T', 1, true, 2, 1, true, false));
        Observer.Observe('state 2', Go('T', 1, true, 2, 2, true, false));
        Observer.Observe('state 3', Go('T', 1, true, 2, 3, true, false));
        Observer.Observe('state 4', Go('T', 1, true, 2, 4, true, false));
        Observer.Observe('state 5', Go('T', 1, true, 2, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_T1_Pd_Is()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('T', 1, false, 1, 1, true, false));
        Observer.Observe('state 2', Go('T', 1, false, 1, 2, true, false));
        Observer.Observe('state 3', Go('T', 1, false, 1, 3, true, false));
        Observer.Observe('state 4', Go('T', 1, false, 1, 4, true, false));
        Observer.Observe('state 5', Go('T', 1, false, 1, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 4', 'Yes|||sid=null;*K1/a1;*K9/a1;*KX/a1;|db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_T1_Pd_Is_G()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('T', 1, false, 1, 1, true, true));
        Observer.Observe('state 2', Go('T', 1, false, 1, 2, true, true));
        Observer.Observe('state 3', Go('T', 1, false, 1, 3, true, true));
        Observer.Observe('state 4', Go('T', 1, false, 1, 4, true, true));
        Observer.Observe('state 5', Go('T', 1, false, 1, 5, true, true));
        Observer.Expect('state 1', 'Yes|ins=No|db K1/a1;KX/a1;');
        Observer.Expect('state 2', 'Yes|ins=No|db K1/a1;KX/a1;');
        Observer.Expect('state 3', 'Yes|ins=No|db K1/a1;KX/a1;');
        Observer.Expect('state 4', 'Yes|ins=Yes|db K1/a1;');
        Observer.Expect('state 5', 'Yes|ins=No|db K1/a1;KX/a9;');
        Observer.Verify();
    end;

    [Test]
    procedure O_T1_Pd_Id()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('T', 1, false, 2, 1, true, false));
        Observer.Observe('state 2', Go('T', 1, false, 2, 2, true, false));
        Observer.Observe('state 3', Go('T', 1, false, 2, 3, true, false));
        Observer.Observe('state 4', Go('T', 1, false, 2, 4, true, false));
        Observer.Observe('state 5', Go('T', 1, false, 2, 5, true, false));
        Observer.Expect('state 1', 'Yes|||K1/a1;*K9/a1;KX/a1;|db K1/a1;K9/a1;KX/a1;');
        Observer.Expect('state 2', 'Yes|||K1/a1;*K9/a1;KX/a1;|db K1/a1;K9/a1;KX/a1;');
        Observer.Expect('state 3', 'Yes|||K1/a1;*K9/a1;KX/a1;|db K1/a1;K9/a1;KX/a1;');
        Observer.Expect('state 4', 'Yes|||K1/a1;*K9/a1;KX/a1;|db K1/a1;');
        Observer.Expect('state 5', 'Yes|||K1/a1;*K9/a9;KX/a9;|db K1/a1;K9/a9;KX/a9;');
        Observer.Verify();
    end;

    [Test]
    procedure O_T2_Ps_Is()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('T', 2, true, 1, 1, true, false));
        Observer.Observe('state 2', Go('T', 2, true, 1, 2, true, false));
        Observer.Observe('state 3', Go('T', 2, true, 1, 3, true, false));
        Observer.Observe('state 4', Go('T', 2, true, 1, 4, true, false));
        Observer.Observe('state 5', Go('T', 2, true, 1, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_T2_Ps_Is_G()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('T', 2, true, 1, 1, true, true));
        Observer.Observe('state 2', Go('T', 2, true, 1, 2, true, true));
        Observer.Observe('state 3', Go('T', 2, true, 1, 3, true, true));
        Observer.Observe('state 4', Go('T', 2, true, 1, 4, true, true));
        Observer.Observe('state 5', Go('T', 2, true, 1, 5, true, true));
        Observer.Expect('state 1', 'Yes|ins=No|db K1/a1;K9/a1;');
        Observer.Expect('state 2', 'Yes|ins=No|db K1/a1;K9/a1;');
        Observer.Expect('state 3', 'Yes|ins=No|db K1/a1;K9/a1;');
        Observer.Expect('state 4', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 5', 'Yes|ins=No|db K1/a1;K9/a9;');
        Observer.Verify();
    end;

    [Test]
    procedure O_T2_Ps_Id()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('T', 2, true, 2, 1, true, false));
        Observer.Observe('state 2', Go('T', 2, true, 2, 2, true, false));
        Observer.Observe('state 3', Go('T', 2, true, 2, 3, true, false));
        Observer.Observe('state 4', Go('T', 2, true, 2, 4, true, false));
        Observer.Observe('state 5', Go('T', 2, true, 2, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_T2_Pd_Is()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('T', 2, false, 1, 1, true, false));
        Observer.Observe('state 2', Go('T', 2, false, 1, 2, true, false));
        Observer.Observe('state 3', Go('T', 2, false, 1, 3, true, false));
        Observer.Observe('state 4', Go('T', 2, false, 1, 4, true, false));
        Observer.Observe('state 5', Go('T', 2, false, 1, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 4', 'Yes|||sid=null;*K1/a1;*K9/a1;*KX/a1;|db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_T2_Pd_Is_G()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('T', 2, false, 1, 1, true, true));
        Observer.Observe('state 2', Go('T', 2, false, 1, 2, true, true));
        Observer.Observe('state 3', Go('T', 2, false, 1, 3, true, true));
        Observer.Observe('state 4', Go('T', 2, false, 1, 4, true, true));
        Observer.Observe('state 5', Go('T', 2, false, 1, 5, true, true));
        Observer.Expect('state 1', 'Yes|ins=No|db K1/a1;KX/a1;');
        Observer.Expect('state 2', 'Yes|ins=No|db K1/a1;KX/a1;');
        Observer.Expect('state 3', 'Yes|ins=No|db K1/a1;KX/a1;');
        Observer.Expect('state 4', 'Yes|ins=Yes|db K1/a1;');
        Observer.Expect('state 5', 'Yes|ins=No|db K1/a1;KX/a9;');
        Observer.Verify();
    end;

    [Test]
    procedure O_T2_Pd_Id()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('T', 2, false, 2, 1, true, false));
        Observer.Observe('state 2', Go('T', 2, false, 2, 2, true, false));
        Observer.Observe('state 3', Go('T', 2, false, 2, 3, true, false));
        Observer.Observe('state 4', Go('T', 2, false, 2, 4, true, false));
        Observer.Observe('state 5', Go('T', 2, false, 2, 5, true, false));
        Observer.Expect('state 1', 'Yes|||K1/a1;*K9/a1;KX/a1;|db K1/a1;K9/a1;KX/a1;');
        Observer.Expect('state 2', 'Yes|||K1/a1;*K9/a1;KX/a1;|db K1/a1;K9/a1;KX/a1;');
        Observer.Expect('state 3', 'Yes|||K1/a1;*K9/a1;KX/a1;|db K1/a1;K9/a1;KX/a1;');
        Observer.Expect('state 4', 'Yes|||K1/a1;*K9/a1;KX/a1;|db K1/a1;');
        Observer.Expect('state 5', 'Yes|||K1/a1;*K9/a9;KX/a9;|db K1/a1;K9/a9;KX/a9;');
        Observer.Verify();
    end;

    [Test]
    procedure O_T3_Ps_Is()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('T', 3, true, 1, 1, true, false));
        Observer.Observe('state 2', Go('T', 3, true, 1, 2, true, false));
        Observer.Observe('state 3', Go('T', 3, true, 1, 3, true, false));
        Observer.Observe('state 4', Go('T', 3, true, 1, 4, true, false));
        Observer.Observe('state 5', Go('T', 3, true, 1, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_T3_Ps_Is_G()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('T', 3, true, 1, 1, true, true));
        Observer.Observe('state 2', Go('T', 3, true, 1, 2, true, true));
        Observer.Observe('state 3', Go('T', 3, true, 1, 3, true, true));
        Observer.Observe('state 4', Go('T', 3, true, 1, 4, true, true));
        Observer.Observe('state 5', Go('T', 3, true, 1, 5, true, true));
        Observer.Expect('state 1', 'Yes|ins=No|db K1/a1;K9/o;');
        Observer.Expect('state 2', 'Yes|ins=No|db K1/a1;K9/o;');
        Observer.Expect('state 3', 'Yes|ins=No|db K1/a1;K9/o;');
        Observer.Expect('state 4', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 5', 'Yes|ins=No|db K1/a1;K9/o;');
        Observer.Verify();
    end;

    [Test]
    procedure O_T3_Ps_Id()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('T', 3, true, 2, 1, true, false));
        Observer.Observe('state 2', Go('T', 3, true, 2, 2, true, false));
        Observer.Observe('state 3', Go('T', 3, true, 2, 3, true, false));
        Observer.Observe('state 4', Go('T', 3, true, 2, 4, true, false));
        Observer.Observe('state 5', Go('T', 3, true, 2, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_T3_Pd_Is()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('T', 3, false, 1, 1, true, false));
        Observer.Observe('state 2', Go('T', 3, false, 1, 2, true, false));
        Observer.Observe('state 3', Go('T', 3, false, 1, 3, true, false));
        Observer.Observe('state 4', Go('T', 3, false, 1, 4, true, false));
        Observer.Observe('state 5', Go('T', 3, false, 1, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 4', 'Yes|||sid=null;*K1/a1;*K9/a1;*KX/o;|db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_T3_Pd_Is_G()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('T', 3, false, 1, 1, true, true));
        Observer.Observe('state 2', Go('T', 3, false, 1, 2, true, true));
        Observer.Observe('state 3', Go('T', 3, false, 1, 3, true, true));
        Observer.Observe('state 4', Go('T', 3, false, 1, 4, true, true));
        Observer.Observe('state 5', Go('T', 3, false, 1, 5, true, true));
        Observer.Expect('state 1', 'Yes|ins=No|db K1/a1;KX/o;');
        Observer.Expect('state 2', 'Yes|ins=No|db K1/a1;KX/o;');
        Observer.Expect('state 3', 'Yes|ins=No|db K1/a1;KX/o;');
        Observer.Expect('state 4', 'Yes|ins=Yes|db K1/a1;');
        Observer.Expect('state 5', 'Yes|ins=No|db K1/a1;KX/o;');
        Observer.Verify();
    end;

    [Test]
    procedure O_T3_Pd_Id()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('T', 3, false, 2, 1, true, false));
        Observer.Observe('state 2', Go('T', 3, false, 2, 2, true, false));
        Observer.Observe('state 3', Go('T', 3, false, 2, 3, true, false));
        Observer.Observe('state 4', Go('T', 3, false, 2, 4, true, false));
        Observer.Observe('state 5', Go('T', 3, false, 2, 5, true, false));
        Observer.Expect('state 1', 'Yes|||K1/a1;*K9/a1;KX/o;|db K1/a1;K9/a1;KX/o;');
        Observer.Expect('state 2', 'Yes|||K1/a1;*K9/a1;KX/o;|db K1/a1;K9/a1;KX/o;');
        Observer.Expect('state 3', 'Yes|||K1/a1;*K9/a1;KX/o;|db K1/a1;K9/a1;KX/o;');
        Observer.Expect('state 4', 'Yes|||K1/a1;*K9/a1;KX/o;|db K1/a1;');
        Observer.Expect('state 5', 'Yes|||K1/a1;*K9/a9;KX/o;|db K1/a1;K9/a9;KX/o;');
        Observer.Verify();
    end;

    [Test]
    procedure O_T4_Ps_Is()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('T', 4, true, 1, 1, true, false));
        Observer.Observe('state 2', Go('T', 4, true, 1, 2, true, false));
        Observer.Observe('state 3', Go('T', 4, true, 1, 3, true, false));
        Observer.Observe('state 4', Go('T', 4, true, 1, 4, true, false));
        Observer.Observe('state 5', Go('T', 4, true, 1, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_T4_Ps_Is_G()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('T', 4, true, 1, 1, true, true));
        Observer.Observe('state 2', Go('T', 4, true, 1, 2, true, true));
        Observer.Observe('state 3', Go('T', 4, true, 1, 3, true, true));
        Observer.Observe('state 4', Go('T', 4, true, 1, 4, true, true));
        Observer.Observe('state 5', Go('T', 4, true, 1, 5, true, true));
        Observer.Expect('state 1', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 2', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 3', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 4', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 5', 'Yes|ins=No|db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_T4_Ps_Id()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('T', 4, true, 2, 1, true, false));
        Observer.Observe('state 2', Go('T', 4, true, 2, 2, true, false));
        Observer.Observe('state 3', Go('T', 4, true, 2, 3, true, false));
        Observer.Observe('state 4', Go('T', 4, true, 2, 4, true, false));
        Observer.Observe('state 5', Go('T', 4, true, 2, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_T4_Pd_Is()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('T', 4, false, 1, 1, true, false));
        Observer.Observe('state 2', Go('T', 4, false, 1, 2, true, false));
        Observer.Observe('state 3', Go('T', 4, false, 1, 3, true, false));
        Observer.Observe('state 4', Go('T', 4, false, 1, 4, true, false));
        Observer.Observe('state 5', Go('T', 4, false, 1, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 4', 'Yes|||sid=null;*K1/a1;*K9/a1;|db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_T4_Pd_Is_G()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('T', 4, false, 1, 1, true, true));
        Observer.Observe('state 2', Go('T', 4, false, 1, 2, true, true));
        Observer.Observe('state 3', Go('T', 4, false, 1, 3, true, true));
        Observer.Observe('state 4', Go('T', 4, false, 1, 4, true, true));
        Observer.Observe('state 5', Go('T', 4, false, 1, 5, true, true));
        Observer.Expect('state 1', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 2', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 3', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 4', 'Yes|ins=Yes|db K1/a1;');
        Observer.Expect('state 5', 'Yes|ins=No|db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_T4_Pd_Id()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('T', 4, false, 2, 1, true, false));
        Observer.Observe('state 2', Go('T', 4, false, 2, 2, true, false));
        Observer.Observe('state 3', Go('T', 4, false, 2, 3, true, false));
        Observer.Observe('state 4', Go('T', 4, false, 2, 4, true, false));
        Observer.Observe('state 5', Go('T', 4, false, 2, 5, true, false));
        Observer.Expect('state 1', 'Yes|||K1/a1;*K9/a1;|db K1/a1;K9/a1;');
        Observer.Expect('state 2', 'Yes|||K1/a1;*K9/a1;|db K1/a1;K9/a1;');
        Observer.Expect('state 3', 'Yes|||K1/a1;*K9/a1;|db K1/a1;K9/a1;');
        Observer.Expect('state 4', 'Yes|||K1/a1;*K9/a1;|db K1/a1;');
        Observer.Expect('state 5', 'Yes|||K1/a1;*K9/a9;|db K1/a1;K9/a9;');
        Observer.Verify();
    end;

    [Test]
    procedure O_E1_Ps_Is()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('E', 1, true, 1, 1, true, false));
        Observer.Observe('state 2', Go('E', 1, true, 1, 2, true, false));
        Observer.Observe('state 3', Go('E', 1, true, 1, 3, true, false));
        Observer.Observe('state 4', Go('E', 1, true, 1, 4, true, false));
        Observer.Observe('state 5', Go('E', 1, true, 1, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_E1_Ps_Is_G()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('E', 1, true, 1, 1, true, true));
        Observer.Observe('state 2', Go('E', 1, true, 1, 2, true, true));
        Observer.Observe('state 3', Go('E', 1, true, 1, 3, true, true));
        Observer.Observe('state 4', Go('E', 1, true, 1, 4, true, true));
        Observer.Observe('state 5', Go('E', 1, true, 1, 5, true, true));
        Observer.Expect('state 1', 'Yes|ins=No|db K1/a1;K9/a1;');
        Observer.Expect('state 2', 'Yes|ins=No|db K1/a1;K9/a1;');
        Observer.Expect('state 3', 'Yes|ins=No|db K1/a1;K9/a1;');
        Observer.Expect('state 4', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 5', 'Yes|ins=No|db K1/a1;K9/a9;');
        Observer.Verify();
    end;

    [Test]
    procedure O_E1_Ps_Id()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('E', 1, true, 2, 1, true, false));
        Observer.Observe('state 2', Go('E', 1, true, 2, 2, true, false));
        Observer.Observe('state 3', Go('E', 1, true, 2, 3, true, false));
        Observer.Observe('state 4', Go('E', 1, true, 2, 4, true, false));
        Observer.Observe('state 5', Go('E', 1, true, 2, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_E1_Pd_Is()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('E', 1, false, 1, 1, true, false));
        Observer.Observe('state 2', Go('E', 1, false, 1, 2, true, false));
        Observer.Observe('state 3', Go('E', 1, false, 1, 3, true, false));
        Observer.Observe('state 4', Go('E', 1, false, 1, 4, true, false));
        Observer.Observe('state 5', Go('E', 1, false, 1, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 4', 'Yes|||sid=null;*K1/a1;*K9/a1;*KX/a1;|db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_E1_Pd_Is_G()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('E', 1, false, 1, 1, true, true));
        Observer.Observe('state 2', Go('E', 1, false, 1, 2, true, true));
        Observer.Observe('state 3', Go('E', 1, false, 1, 3, true, true));
        Observer.Observe('state 4', Go('E', 1, false, 1, 4, true, true));
        Observer.Observe('state 5', Go('E', 1, false, 1, 5, true, true));
        Observer.Expect('state 1', 'Yes|ins=No|db K1/a1;KX/a1;');
        Observer.Expect('state 2', 'Yes|ins=No|db K1/a1;KX/a1;');
        Observer.Expect('state 3', 'Yes|ins=No|db K1/a1;KX/a1;');
        Observer.Expect('state 4', 'Yes|ins=Yes|db K1/a1;');
        Observer.Expect('state 5', 'Yes|ins=No|db K1/a1;KX/a9;');
        Observer.Verify();
    end;

    [Test]
    procedure O_E1_Pd_Id()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('E', 1, false, 2, 1, true, false));
        Observer.Observe('state 2', Go('E', 1, false, 2, 2, true, false));
        Observer.Observe('state 3', Go('E', 1, false, 2, 3, true, false));
        Observer.Observe('state 4', Go('E', 1, false, 2, 4, true, false));
        Observer.Observe('state 5', Go('E', 1, false, 2, 5, true, false));
        Observer.Expect('state 1', 'Yes|||K1/a1;*K9/a1;KX/a1;|db K1/a1;K9/a1;KX/a1;');
        Observer.Expect('state 2', 'Yes|||K1/a1;*K9/a1;KX/a1;|db K1/a1;K9/a1;KX/a1;');
        Observer.Expect('state 3', 'Yes|||K1/a1;*K9/a1;KX/a1;|db K1/a1;K9/a1;KX/a1;');
        Observer.Expect('state 4', 'Yes|||K1/a1;*K9/a1;KX/a1;|db K1/a1;');
        Observer.Expect('state 5', 'Yes|||K1/a1;*K9/a9;KX/a9;|db K1/a1;K9/a9;KX/a9;');
        Observer.Verify();
    end;

    [Test]
    procedure O_E2_Ps_Is()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('E', 2, true, 1, 1, true, false));
        Observer.Observe('state 2', Go('E', 2, true, 1, 2, true, false));
        Observer.Observe('state 3', Go('E', 2, true, 1, 3, true, false));
        Observer.Observe('state 4', Go('E', 2, true, 1, 4, true, false));
        Observer.Observe('state 5', Go('E', 2, true, 1, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_E2_Ps_Is_G()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('E', 2, true, 1, 1, true, true));
        Observer.Observe('state 2', Go('E', 2, true, 1, 2, true, true));
        Observer.Observe('state 3', Go('E', 2, true, 1, 3, true, true));
        Observer.Observe('state 4', Go('E', 2, true, 1, 4, true, true));
        Observer.Observe('state 5', Go('E', 2, true, 1, 5, true, true));
        Observer.Expect('state 1', 'Yes|ins=No|db K1/a1;K9/a1;');
        Observer.Expect('state 2', 'Yes|ins=No|db K1/a1;K9/a1;');
        Observer.Expect('state 3', 'Yes|ins=No|db K1/a1;K9/a1;');
        Observer.Expect('state 4', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 5', 'Yes|ins=No|db K1/a1;K9/a9;');
        Observer.Verify();
    end;

    [Test]
    procedure O_E2_Ps_Id()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('E', 2, true, 2, 1, true, false));
        Observer.Observe('state 2', Go('E', 2, true, 2, 2, true, false));
        Observer.Observe('state 3', Go('E', 2, true, 2, 3, true, false));
        Observer.Observe('state 4', Go('E', 2, true, 2, 4, true, false));
        Observer.Observe('state 5', Go('E', 2, true, 2, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_E2_Pd_Is()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('E', 2, false, 1, 1, true, false));
        Observer.Observe('state 2', Go('E', 2, false, 1, 2, true, false));
        Observer.Observe('state 3', Go('E', 2, false, 1, 3, true, false));
        Observer.Observe('state 4', Go('E', 2, false, 1, 4, true, false));
        Observer.Observe('state 5', Go('E', 2, false, 1, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 4', 'Yes|||sid=null;*K1/a1;*K9/a1;*KX/a1;|db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_E2_Pd_Is_G()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('E', 2, false, 1, 1, true, true));
        Observer.Observe('state 2', Go('E', 2, false, 1, 2, true, true));
        Observer.Observe('state 3', Go('E', 2, false, 1, 3, true, true));
        Observer.Observe('state 4', Go('E', 2, false, 1, 4, true, true));
        Observer.Observe('state 5', Go('E', 2, false, 1, 5, true, true));
        Observer.Expect('state 1', 'Yes|ins=No|db K1/a1;KX/a1;');
        Observer.Expect('state 2', 'Yes|ins=No|db K1/a1;KX/a1;');
        Observer.Expect('state 3', 'Yes|ins=No|db K1/a1;KX/a1;');
        Observer.Expect('state 4', 'Yes|ins=Yes|db K1/a1;');
        Observer.Expect('state 5', 'Yes|ins=No|db K1/a1;KX/a9;');
        Observer.Verify();
    end;

    [Test]
    procedure O_E2_Pd_Id()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('E', 2, false, 2, 1, true, false));
        Observer.Observe('state 2', Go('E', 2, false, 2, 2, true, false));
        Observer.Observe('state 3', Go('E', 2, false, 2, 3, true, false));
        Observer.Observe('state 4', Go('E', 2, false, 2, 4, true, false));
        Observer.Observe('state 5', Go('E', 2, false, 2, 5, true, false));
        Observer.Expect('state 1', 'Yes|||K1/a1;*K9/a1;KX/a1;|db K1/a1;K9/a1;KX/a1;');
        Observer.Expect('state 2', 'Yes|||K1/a1;*K9/a1;KX/a1;|db K1/a1;K9/a1;KX/a1;');
        Observer.Expect('state 3', 'Yes|||K1/a1;*K9/a1;KX/a1;|db K1/a1;K9/a1;KX/a1;');
        Observer.Expect('state 4', 'Yes|||K1/a1;*K9/a1;KX/a1;|db K1/a1;');
        Observer.Expect('state 5', 'Yes|||K1/a1;*K9/a9;KX/a9;|db K1/a1;K9/a9;KX/a9;');
        Observer.Verify();
    end;

    [Test]
    procedure O_E3_Ps_Is()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('E', 3, true, 1, 1, true, false));
        Observer.Observe('state 2', Go('E', 3, true, 1, 2, true, false));
        Observer.Observe('state 3', Go('E', 3, true, 1, 3, true, false));
        Observer.Observe('state 4', Go('E', 3, true, 1, 4, true, false));
        Observer.Observe('state 5', Go('E', 3, true, 1, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_E3_Ps_Is_G()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('E', 3, true, 1, 1, true, true));
        Observer.Observe('state 2', Go('E', 3, true, 1, 2, true, true));
        Observer.Observe('state 3', Go('E', 3, true, 1, 3, true, true));
        Observer.Observe('state 4', Go('E', 3, true, 1, 4, true, true));
        Observer.Observe('state 5', Go('E', 3, true, 1, 5, true, true));
        Observer.Expect('state 1', 'Yes|ins=No|db K1/a1;K9/o;');
        Observer.Expect('state 2', 'Yes|ins=No|db K1/a1;K9/o;');
        Observer.Expect('state 3', 'Yes|ins=No|db K1/a1;K9/o;');
        Observer.Expect('state 4', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 5', 'Yes|ins=No|db K1/a1;K9/o;');
        Observer.Verify();
    end;

    [Test]
    procedure O_E3_Ps_Id()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('E', 3, true, 2, 1, true, false));
        Observer.Observe('state 2', Go('E', 3, true, 2, 2, true, false));
        Observer.Observe('state 3', Go('E', 3, true, 2, 3, true, false));
        Observer.Observe('state 4', Go('E', 3, true, 2, 4, true, false));
        Observer.Observe('state 5', Go('E', 3, true, 2, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_E3_Pd_Is()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('E', 3, false, 1, 1, true, false));
        Observer.Observe('state 2', Go('E', 3, false, 1, 2, true, false));
        Observer.Observe('state 3', Go('E', 3, false, 1, 3, true, false));
        Observer.Observe('state 4', Go('E', 3, false, 1, 4, true, false));
        Observer.Observe('state 5', Go('E', 3, false, 1, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 4', 'Yes|||sid=null;*K1/a1;*K9/a1;*KX/o;|db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_E3_Pd_Is_G()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('E', 3, false, 1, 1, true, true));
        Observer.Observe('state 2', Go('E', 3, false, 1, 2, true, true));
        Observer.Observe('state 3', Go('E', 3, false, 1, 3, true, true));
        Observer.Observe('state 4', Go('E', 3, false, 1, 4, true, true));
        Observer.Observe('state 5', Go('E', 3, false, 1, 5, true, true));
        Observer.Expect('state 1', 'Yes|ins=No|db K1/a1;KX/o;');
        Observer.Expect('state 2', 'Yes|ins=No|db K1/a1;KX/o;');
        Observer.Expect('state 3', 'Yes|ins=No|db K1/a1;KX/o;');
        Observer.Expect('state 4', 'Yes|ins=Yes|db K1/a1;');
        Observer.Expect('state 5', 'Yes|ins=No|db K1/a1;KX/o;');
        Observer.Verify();
    end;

    [Test]
    procedure O_E3_Pd_Id()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('E', 3, false, 2, 1, true, false));
        Observer.Observe('state 2', Go('E', 3, false, 2, 2, true, false));
        Observer.Observe('state 3', Go('E', 3, false, 2, 3, true, false));
        Observer.Observe('state 4', Go('E', 3, false, 2, 4, true, false));
        Observer.Observe('state 5', Go('E', 3, false, 2, 5, true, false));
        Observer.Expect('state 1', 'Yes|||K1/a1;*K9/a1;KX/o;|db K1/a1;K9/a1;KX/o;');
        Observer.Expect('state 2', 'Yes|||K1/a1;*K9/a1;KX/o;|db K1/a1;K9/a1;KX/o;');
        Observer.Expect('state 3', 'Yes|||K1/a1;*K9/a1;KX/o;|db K1/a1;K9/a1;KX/o;');
        Observer.Expect('state 4', 'Yes|||K1/a1;*K9/a1;KX/o;|db K1/a1;');
        Observer.Expect('state 5', 'Yes|||K1/a1;*K9/a9;KX/o;|db K1/a1;K9/a9;KX/o;');
        Observer.Verify();
    end;

    [Test]
    procedure O_E4_Ps_Is()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('E', 4, true, 1, 1, true, false));
        Observer.Observe('state 2', Go('E', 4, true, 1, 2, true, false));
        Observer.Observe('state 3', Go('E', 4, true, 1, 3, true, false));
        Observer.Observe('state 4', Go('E', 4, true, 1, 4, true, false));
        Observer.Observe('state 5', Go('E', 4, true, 1, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_E4_Ps_Is_G()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('E', 4, true, 1, 1, true, true));
        Observer.Observe('state 2', Go('E', 4, true, 1, 2, true, true));
        Observer.Observe('state 3', Go('E', 4, true, 1, 3, true, true));
        Observer.Observe('state 4', Go('E', 4, true, 1, 4, true, true));
        Observer.Observe('state 5', Go('E', 4, true, 1, 5, true, true));
        Observer.Expect('state 1', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 2', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 3', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 4', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 5', 'Yes|ins=No|db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_E4_Ps_Id()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('E', 4, true, 2, 1, true, false));
        Observer.Observe('state 2', Go('E', 4, true, 2, 2, true, false));
        Observer.Observe('state 3', Go('E', 4, true, 2, 3, true, false));
        Observer.Observe('state 4', Go('E', 4, true, 2, 4, true, false));
        Observer.Observe('state 5', Go('E', 4, true, 2, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_E4_Pd_Is()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('E', 4, false, 1, 1, true, false));
        Observer.Observe('state 2', Go('E', 4, false, 1, 2, true, false));
        Observer.Observe('state 3', Go('E', 4, false, 1, 3, true, false));
        Observer.Observe('state 4', Go('E', 4, false, 1, 4, true, false));
        Observer.Observe('state 5', Go('E', 4, false, 1, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 4', 'Yes|||sid=null;*K1/a1;*K9/a1;|db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_E4_Pd_Is_G()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('E', 4, false, 1, 1, true, true));
        Observer.Observe('state 2', Go('E', 4, false, 1, 2, true, true));
        Observer.Observe('state 3', Go('E', 4, false, 1, 3, true, true));
        Observer.Observe('state 4', Go('E', 4, false, 1, 4, true, true));
        Observer.Observe('state 5', Go('E', 4, false, 1, 5, true, true));
        Observer.Expect('state 1', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 2', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 3', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 4', 'Yes|ins=Yes|db K1/a1;');
        Observer.Expect('state 5', 'Yes|ins=No|db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_E4_Pd_Id()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('E', 4, false, 2, 1, true, false));
        Observer.Observe('state 2', Go('E', 4, false, 2, 2, true, false));
        Observer.Observe('state 3', Go('E', 4, false, 2, 3, true, false));
        Observer.Observe('state 4', Go('E', 4, false, 2, 4, true, false));
        Observer.Observe('state 5', Go('E', 4, false, 2, 5, true, false));
        Observer.Expect('state 1', 'Yes|||K1/a1;*K9/a1;|db K1/a1;K9/a1;');
        Observer.Expect('state 2', 'Yes|||K1/a1;*K9/a1;|db K1/a1;K9/a1;');
        Observer.Expect('state 3', 'Yes|||K1/a1;*K9/a1;|db K1/a1;K9/a1;');
        Observer.Expect('state 4', 'Yes|||K1/a1;*K9/a1;|db K1/a1;');
        Observer.Expect('state 5', 'Yes|||K1/a1;*K9/a9;|db K1/a1;K9/a9;');
        Observer.Verify();
    end;

    [Test]
    procedure O_S1_Ps_Is()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('S', 1, true, 1, 1, true, false));
        Observer.Observe('state 2', Go('S', 1, true, 1, 2, true, false));
        Observer.Observe('state 3', Go('S', 1, true, 1, 3, true, false));
        Observer.Observe('state 4', Go('S', 1, true, 1, 4, true, false));
        Observer.Observe('state 5', Go('S', 1, true, 1, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_S1_Ps_Is_G()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('S', 1, true, 1, 1, true, true));
        Observer.Observe('state 2', Go('S', 1, true, 1, 2, true, true));
        Observer.Observe('state 3', Go('S', 1, true, 1, 3, true, true));
        Observer.Observe('state 4', Go('S', 1, true, 1, 4, true, true));
        Observer.Observe('state 5', Go('S', 1, true, 1, 5, true, true));
        Observer.Expect('state 1', 'Yes|ins=No|db K1/a1;K9/a1;');
        Observer.Expect('state 2', 'Yes|ins=No|db K1/a1;K9/a1;');
        Observer.Expect('state 3', 'Yes|ins=No|db K1/a1;K9/a1;');
        Observer.Expect('state 4', 'No||db K1/a1;');
        Observer.Expect('state 5', 'Yes|ins=No|db K1/a1;K9/a9;');
        Observer.Verify();
    end;

    [Test]
    procedure O_S1_Ps_Id()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('S', 1, true, 2, 1, true, false));
        Observer.Observe('state 2', Go('S', 1, true, 2, 2, true, false));
        Observer.Observe('state 3', Go('S', 1, true, 2, 3, true, false));
        Observer.Observe('state 4', Go('S', 1, true, 2, 4, true, false));
        Observer.Observe('state 5', Go('S', 1, true, 2, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_S1_Pd_Is()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('S', 1, false, 1, 1, true, false));
        Observer.Observe('state 2', Go('S', 1, false, 1, 2, true, false));
        Observer.Observe('state 3', Go('S', 1, false, 1, 3, true, false));
        Observer.Observe('state 4', Go('S', 1, false, 1, 4, true, false));
        Observer.Observe('state 5', Go('S', 1, false, 1, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 4', 'Yes|||sid=null;*K1/a1;*K9/a1;*KX/a1;|db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_S1_Pd_Is_G()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('S', 1, false, 1, 1, true, true));
        Observer.Observe('state 2', Go('S', 1, false, 1, 2, true, true));
        Observer.Observe('state 3', Go('S', 1, false, 1, 3, true, true));
        Observer.Observe('state 4', Go('S', 1, false, 1, 4, true, true));
        Observer.Observe('state 5', Go('S', 1, false, 1, 5, true, true));
        Observer.Expect('state 1', 'Yes|ins=No|db K1/a1;KX/a1;');
        Observer.Expect('state 2', 'Yes|ins=No|db K1/a1;KX/a1;');
        Observer.Expect('state 3', 'Yes|ins=No|db K1/a1;KX/a1;');
        Observer.Expect('state 4', 'Yes|ins=Yes|db K1/a1;');
        Observer.Expect('state 5', 'Yes|ins=No|db K1/a1;KX/a9;');
        Observer.Verify();
    end;

    [Test]
    procedure O_S1_Pd_Id()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('S', 1, false, 2, 1, true, false));
        Observer.Observe('state 2', Go('S', 1, false, 2, 2, true, false));
        Observer.Observe('state 3', Go('S', 1, false, 2, 3, true, false));
        Observer.Observe('state 4', Go('S', 1, false, 2, 4, true, false));
        Observer.Observe('state 5', Go('S', 1, false, 2, 5, true, false));
        Observer.Expect('state 1', 'Yes|||K1/a1;*K9/a1;KX/a1;|db K1/a1;K9/a1;KX/a1;');
        Observer.Expect('state 2', 'Yes|||K1/a1;*K9/a1;KX/a1;|db K1/a1;K9/a1;KX/a1;');
        Observer.Expect('state 3', 'Yes|||K1/a1;*K9/a1;KX/a1;|db K1/a1;K9/a1;KX/a1;');
        Observer.Expect('state 4', 'Yes|||*K1/a1;*K9/a1;KX/a1;|db K1/a1;');
        Observer.Expect('state 5', 'Yes|||K1/a1;*K9/a9;KX/a9;|db K1/a1;K9/a9;KX/a9;');
        Observer.Verify();
    end;

    [Test]
    procedure O_S2_Ps_Is()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('S', 2, true, 1, 1, true, false));
        Observer.Observe('state 2', Go('S', 2, true, 1, 2, true, false));
        Observer.Observe('state 3', Go('S', 2, true, 1, 3, true, false));
        Observer.Observe('state 4', Go('S', 2, true, 1, 4, true, false));
        Observer.Observe('state 5', Go('S', 2, true, 1, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_S2_Ps_Is_G()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('S', 2, true, 1, 1, true, true));
        Observer.Observe('state 2', Go('S', 2, true, 1, 2, true, true));
        Observer.Observe('state 3', Go('S', 2, true, 1, 3, true, true));
        Observer.Observe('state 4', Go('S', 2, true, 1, 4, true, true));
        Observer.Observe('state 5', Go('S', 2, true, 1, 5, true, true));
        Observer.Expect('state 1', 'Yes|ins=No|db K1/a1;K9/a1;');
        Observer.Expect('state 2', 'Yes|ins=No|db K1/a1;K9/a1;');
        Observer.Expect('state 3', 'Yes|ins=No|db K1/a1;K9/a1;');
        Observer.Expect('state 4', 'No||db K1/a1;');
        Observer.Expect('state 5', 'Yes|ins=No|db K1/a1;K9/a9;');
        Observer.Verify();
    end;

    [Test]
    procedure O_S2_Ps_Id()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('S', 2, true, 2, 1, true, false));
        Observer.Observe('state 2', Go('S', 2, true, 2, 2, true, false));
        Observer.Observe('state 3', Go('S', 2, true, 2, 3, true, false));
        Observer.Observe('state 4', Go('S', 2, true, 2, 4, true, false));
        Observer.Observe('state 5', Go('S', 2, true, 2, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_S2_Pd_Is()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('S', 2, false, 1, 1, true, false));
        Observer.Observe('state 2', Go('S', 2, false, 1, 2, true, false));
        Observer.Observe('state 3', Go('S', 2, false, 1, 3, true, false));
        Observer.Observe('state 4', Go('S', 2, false, 1, 4, true, false));
        Observer.Observe('state 5', Go('S', 2, false, 1, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 4', 'Yes|||sid=null;*K1/a1;*K9/a1;*KX/a1;|db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_S2_Pd_Is_G()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('S', 2, false, 1, 1, true, true));
        Observer.Observe('state 2', Go('S', 2, false, 1, 2, true, true));
        Observer.Observe('state 3', Go('S', 2, false, 1, 3, true, true));
        Observer.Observe('state 4', Go('S', 2, false, 1, 4, true, true));
        Observer.Observe('state 5', Go('S', 2, false, 1, 5, true, true));
        Observer.Expect('state 1', 'Yes|ins=No|db K1/a1;KX/a1;');
        Observer.Expect('state 2', 'Yes|ins=No|db K1/a1;KX/a1;');
        Observer.Expect('state 3', 'Yes|ins=No|db K1/a1;KX/a1;');
        Observer.Expect('state 4', 'Yes|ins=Yes|db K1/a1;');
        Observer.Expect('state 5', 'Yes|ins=No|db K1/a1;KX/a9;');
        Observer.Verify();
    end;

    [Test]
    procedure O_S2_Pd_Id()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('S', 2, false, 2, 1, true, false));
        Observer.Observe('state 2', Go('S', 2, false, 2, 2, true, false));
        Observer.Observe('state 3', Go('S', 2, false, 2, 3, true, false));
        Observer.Observe('state 4', Go('S', 2, false, 2, 4, true, false));
        Observer.Observe('state 5', Go('S', 2, false, 2, 5, true, false));
        Observer.Expect('state 1', 'Yes|||K1/a1;*K9/a1;KX/a1;|db K1/a1;K9/a1;KX/a1;');
        Observer.Expect('state 2', 'Yes|||K1/a1;*K9/a1;KX/a1;|db K1/a1;K9/a1;KX/a1;');
        Observer.Expect('state 3', 'Yes|||K1/a1;*K9/a1;KX/a1;|db K1/a1;K9/a1;KX/a1;');
        Observer.Expect('state 4', 'Yes|||*K1/a1;*K9/a1;KX/a1;|db K1/a1;');
        Observer.Expect('state 5', 'Yes|||K1/a1;*K9/a9;KX/a9;|db K1/a1;K9/a9;KX/a9;');
        Observer.Verify();
    end;

    [Test]
    procedure O_S3_Ps_Is()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('S', 3, true, 1, 1, true, false));
        Observer.Observe('state 2', Go('S', 3, true, 1, 2, true, false));
        Observer.Observe('state 3', Go('S', 3, true, 1, 3, true, false));
        Observer.Observe('state 4', Go('S', 3, true, 1, 4, true, false));
        Observer.Observe('state 5', Go('S', 3, true, 1, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_S3_Ps_Is_G()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('S', 3, true, 1, 1, true, true));
        Observer.Observe('state 2', Go('S', 3, true, 1, 2, true, true));
        Observer.Observe('state 3', Go('S', 3, true, 1, 3, true, true));
        Observer.Observe('state 4', Go('S', 3, true, 1, 4, true, true));
        Observer.Observe('state 5', Go('S', 3, true, 1, 5, true, true));
        Observer.Expect('state 1', 'Yes|ins=No|db K1/a1;K9/o;');
        Observer.Expect('state 2', 'Yes|ins=No|db K1/a1;K9/o;');
        Observer.Expect('state 3', 'Yes|ins=No|db K1/a1;K9/o;');
        Observer.Expect('state 4', 'No||db K1/a1;');
        Observer.Expect('state 5', 'Yes|ins=No|db K1/a1;K9/o;');
        Observer.Verify();
    end;

    [Test]
    procedure O_S3_Ps_Id()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('S', 3, true, 2, 1, true, false));
        Observer.Observe('state 2', Go('S', 3, true, 2, 2, true, false));
        Observer.Observe('state 3', Go('S', 3, true, 2, 3, true, false));
        Observer.Observe('state 4', Go('S', 3, true, 2, 4, true, false));
        Observer.Observe('state 5', Go('S', 3, true, 2, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|KEY ds and values: K=''K9''||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_S3_Pd_Is()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('S', 3, false, 1, 1, true, false));
        Observer.Observe('state 2', Go('S', 3, false, 1, 2, true, false));
        Observer.Observe('state 3', Go('S', 3, false, 1, 3, true, false));
        Observer.Observe('state 4', Go('S', 3, false, 1, 4, true, false));
        Observer.Observe('state 5', Go('S', 3, false, 1, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 4', 'Yes|||sid=null;*K1/a1;*K9/a1;*KX/o;|db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_S3_Pd_Is_G()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('S', 3, false, 1, 1, true, true));
        Observer.Observe('state 2', Go('S', 3, false, 1, 2, true, true));
        Observer.Observe('state 3', Go('S', 3, false, 1, 3, true, true));
        Observer.Observe('state 4', Go('S', 3, false, 1, 4, true, true));
        Observer.Observe('state 5', Go('S', 3, false, 1, 5, true, true));
        Observer.Expect('state 1', 'Yes|ins=No|db K1/a1;KX/o;');
        Observer.Expect('state 2', 'Yes|ins=No|db K1/a1;KX/o;');
        Observer.Expect('state 3', 'Yes|ins=No|db K1/a1;KX/o;');
        Observer.Expect('state 4', 'Yes|ins=Yes|db K1/a1;');
        Observer.Expect('state 5', 'Yes|ins=No|db K1/a1;KX/o;');
        Observer.Verify();
    end;

    [Test]
    procedure O_S3_Pd_Id()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('S', 3, false, 2, 1, true, false));
        Observer.Observe('state 2', Go('S', 3, false, 2, 2, true, false));
        Observer.Observe('state 3', Go('S', 3, false, 2, 3, true, false));
        Observer.Observe('state 4', Go('S', 3, false, 2, 4, true, false));
        Observer.Observe('state 5', Go('S', 3, false, 2, 5, true, false));
        Observer.Expect('state 1', 'Yes|||K1/a1;*K9/a1;KX/o;|db K1/a1;K9/a1;KX/o;');
        Observer.Expect('state 2', 'Yes|||K1/a1;*K9/a1;KX/o;|db K1/a1;K9/a1;KX/o;');
        Observer.Expect('state 3', 'Yes|||K1/a1;*K9/a1;KX/o;|db K1/a1;K9/a1;KX/o;');
        Observer.Expect('state 4', 'Yes|||*K1/a1;*K9/a1;KX/o;|db K1/a1;');
        Observer.Expect('state 5', 'Yes|||K1/a1;*K9/a9;KX/o;|db K1/a1;K9/a9;KX/o;');
        Observer.Verify();
    end;

    [Test]
    procedure O_S4_Ps_Is()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('S', 4, true, 1, 1, true, false));
        Observer.Observe('state 2', Go('S', 4, true, 1, 2, true, false));
        Observer.Observe('state 3', Go('S', 4, true, 1, 3, true, false));
        Observer.Observe('state 4', Go('S', 4, true, 1, 4, true, false));
        Observer.Observe('state 5', Go('S', 4, true, 1, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordNotFound|The LT DKO Row does not exist. Identification fields and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_S4_Ps_Is_G()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('S', 4, true, 1, 1, true, true));
        Observer.Observe('state 2', Go('S', 4, true, 1, 2, true, true));
        Observer.Observe('state 3', Go('S', 4, true, 1, 3, true, true));
        Observer.Observe('state 4', Go('S', 4, true, 1, 4, true, true));
        Observer.Observe('state 5', Go('S', 4, true, 1, 5, true, true));
        Observer.Expect('state 1', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 2', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 3', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 4', 'No||db K1/a1;');
        Observer.Expect('state 5', 'Yes|ins=No|db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_S4_Ps_Id()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('S', 4, true, 2, 1, true, false));
        Observer.Observe('state 2', Go('S', 4, true, 2, 2, true, false));
        Observer.Observe('state 3', Go('S', 4, true, 2, 3, true, false));
        Observer.Observe('state 4', Go('S', 4, true, 2, 4, true, false));
        Observer.Observe('state 5', Go('S', 4, true, 2, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordNotFound|The LT DKO Row does not exist. Identification fields and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_S4_Pd_Is()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('S', 4, false, 1, 1, true, false));
        Observer.Observe('state 2', Go('S', 4, false, 1, 2, true, false));
        Observer.Observe('state 3', Go('S', 4, false, 1, 3, true, false));
        Observer.Observe('state 4', Go('S', 4, false, 1, 4, true, false));
        Observer.Observe('state 5', Go('S', 4, false, 1, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordNotFound|The LT DKO Row does not exist. Identification fields and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_S4_Pd_Is_G()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('S', 4, false, 1, 1, true, true));
        Observer.Observe('state 2', Go('S', 4, false, 1, 2, true, true));
        Observer.Observe('state 3', Go('S', 4, false, 1, 3, true, true));
        Observer.Observe('state 4', Go('S', 4, false, 1, 4, true, true));
        Observer.Observe('state 5', Go('S', 4, false, 1, 5, true, true));
        Observer.Expect('state 1', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 2', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 3', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 4', 'No||db K1/a1;');
        Observer.Expect('state 5', 'Yes|ins=No|db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure O_S4_Pd_Id()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('S', 4, false, 2, 1, true, false));
        Observer.Observe('state 2', Go('S', 4, false, 2, 2, true, false));
        Observer.Observe('state 3', Go('S', 4, false, 2, 3, true, false));
        Observer.Observe('state 4', Go('S', 4, false, 2, 4, true, false));
        Observer.Observe('state 5', Go('S', 4, false, 2, 5, true, false));
        Observer.Expect('state 1', 'Yes|||K1/a1;*K9/a1;|db K1/a1;K9/a1;');
        Observer.Expect('state 2', 'Yes|||K1/a1;*K9/a1;|db K1/a1;K9/a1;');
        Observer.Expect('state 3', 'Yes|||K1/a1;*K9/a1;|db K1/a1;K9/a1;');
        Observer.Expect('state 4', 'No|DB:RecordNotFound|The LT DKO Row does not exist. Identification fields and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 5', 'Yes|||K1/a1;*K9/a9;|db K1/a1;K9/a9;');
        Observer.Verify();
    end;

    [Test]
    procedure X_Ps_Is_R0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('X', 0, true, 1, 1, false, false));
        Observer.Observe('state 2', Go('X', 0, true, 1, 2, false, false));
        Observer.Observe('state 3', Go('X', 0, true, 1, 3, false, false));
        Observer.Observe('state 4', Go('X', 0, true, 1, 4, false, false));
        Observer.Observe('state 5', Go('X', 0, true, 1, 5, false, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure X_Ps_Is_R0_G()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('X', 0, true, 1, 1, false, true));
        Observer.Observe('state 2', Go('X', 0, true, 1, 2, false, true));
        Observer.Observe('state 3', Go('X', 0, true, 1, 3, false, true));
        Observer.Observe('state 4', Go('X', 0, true, 1, 4, false, true));
        Observer.Observe('state 5', Go('X', 0, true, 1, 5, false, true));
        Observer.Expect('state 1', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 2', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 3', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 4', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 5', 'Yes|ins=No|db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure X_Ps_Is_R1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('X', 0, true, 1, 1, true, false));
        Observer.Observe('state 2', Go('X', 0, true, 1, 2, true, false));
        Observer.Observe('state 3', Go('X', 0, true, 1, 3, true, false));
        Observer.Observe('state 4', Go('X', 0, true, 1, 4, true, false));
        Observer.Observe('state 5', Go('X', 0, true, 1, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure X_Ps_Is_R1_G()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('X', 0, true, 1, 1, true, true));
        Observer.Observe('state 2', Go('X', 0, true, 1, 2, true, true));
        Observer.Observe('state 3', Go('X', 0, true, 1, 3, true, true));
        Observer.Observe('state 4', Go('X', 0, true, 1, 4, true, true));
        Observer.Observe('state 5', Go('X', 0, true, 1, 5, true, true));
        Observer.Expect('state 1', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 2', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 3', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 4', 'Yes|ins=No|db K1/a1;');
        Observer.Expect('state 5', 'Yes|ins=No|db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure X_Ps_Id_R0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('X', 0, true, 2, 1, false, false));
        Observer.Observe('state 2', Go('X', 0, true, 2, 2, false, false));
        Observer.Observe('state 3', Go('X', 0, true, 2, 3, false, false));
        Observer.Observe('state 4', Go('X', 0, true, 2, 4, false, false));
        Observer.Observe('state 5', Go('X', 0, true, 2, 5, false, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure X_Ps_Id_R1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('X', 0, true, 2, 1, true, false));
        Observer.Observe('state 2', Go('X', 0, true, 2, 2, true, false));
        Observer.Observe('state 3', Go('X', 0, true, 2, 3, true, false));
        Observer.Observe('state 4', Go('X', 0, true, 2, 4, true, false));
        Observer.Observe('state 5', Go('X', 0, true, 2, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure X_Ps_Ie_R0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('X', 0, true, 3, 1, false, false));
        Observer.Observe('state 2', Go('X', 0, true, 3, 2, false, false));
        Observer.Observe('state 3', Go('X', 0, true, 3, 3, false, false));
        Observer.Observe('state 4', Go('X', 0, true, 3, 4, false, false));
        Observer.Observe('state 5', Go('X', 0, true, 3, 5, false, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure X_Ps_Ie_R1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('X', 0, true, 3, 1, true, false));
        Observer.Observe('state 2', Go('X', 0, true, 3, 2, true, false));
        Observer.Observe('state 3', Go('X', 0, true, 3, 3, true, false));
        Observer.Observe('state 4', Go('X', 0, true, 3, 4, true, false));
        Observer.Observe('state 5', Go('X', 0, true, 3, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure X_Ps_In_R0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('X', 0, true, 4, 1, false, false));
        Observer.Observe('state 2', Go('X', 0, true, 4, 2, false, false));
        Observer.Observe('state 3', Go('X', 0, true, 4, 3, false, false));
        Observer.Observe('state 4', Go('X', 0, true, 4, 4, false, false));
        Observer.Observe('state 5', Go('X', 0, true, 4, 5, false, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure X_Ps_In_R1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('X', 0, true, 4, 1, true, false));
        Observer.Observe('state 2', Go('X', 0, true, 4, 2, true, false));
        Observer.Observe('state 3', Go('X', 0, true, 4, 3, true, false));
        Observer.Observe('state 4', Go('X', 0, true, 4, 4, true, false));
        Observer.Observe('state 5', Go('X', 0, true, 4, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 4', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|KEY ds and values: K=''K1''||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure X_Pd_Is_R0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('X', 0, false, 1, 1, false, false));
        Observer.Observe('state 2', Go('X', 0, false, 1, 2, false, false));
        Observer.Observe('state 3', Go('X', 0, false, 1, 3, false, false));
        Observer.Observe('state 4', Go('X', 0, false, 1, 4, false, false));
        Observer.Observe('state 5', Go('X', 0, false, 1, 5, false, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 4', 'Yes|||sid=null;*K1/a1;*K9/a1;|db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure X_Pd_Is_R0_G()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 4', Go('X', 0, false, 1, 4, false, true));
        Observer.Expect('state 4', 'Yes|ins=Yes|db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure X_Pd_Is_R1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('X', 0, false, 1, 1, true, false));
        Observer.Observe('state 2', Go('X', 0, false, 1, 2, true, false));
        Observer.Observe('state 3', Go('X', 0, false, 1, 3, true, false));
        Observer.Observe('state 4', Go('X', 0, false, 1, 4, true, false));
        Observer.Observe('state 5', Go('X', 0, false, 1, 5, true, false));
        Observer.Expect('state 1', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 2', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 3', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Expect('state 4', 'Yes|||sid=null;*K1/a1;*K9/a1;|db K1/a1;');
        Observer.Expect('state 5', 'No|DB:RecordExists|SYSID There is already a record in table LT DK||db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure X_Pd_Is_R1_G()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 4', Go('X', 0, false, 1, 4, true, true));
        Observer.Expect('state 4', 'Yes|ins=Yes|db K1/a1;');
        Observer.Verify();
    end;

    [Test]
    procedure X_Pd_Id_R0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('X', 0, false, 2, 1, false, false));
        Observer.Observe('state 2', Go('X', 0, false, 2, 2, false, false));
        Observer.Observe('state 3', Go('X', 0, false, 2, 3, false, false));
        Observer.Observe('state 4', Go('X', 0, false, 2, 4, false, false));
        Observer.Observe('state 5', Go('X', 0, false, 2, 5, false, false));
        Observer.Expect('state 1', 'Yes|||K1/a1;*K9/a1;|db K1/a1;K9/a1;');
        Observer.Expect('state 2', 'Yes|||K1/a1;*K9/a1;|db K1/a1;K9/a1;');
        Observer.Expect('state 3', 'Yes|||K1/a1;*K9/a1;|db K1/a1;K9/a1;');
        Observer.Expect('state 4', 'Yes|||K1/a1;*K9/a1;|db K1/a1;');
        Observer.Expect('state 5', 'Yes|||K1/a1;*K9/a9;|db K1/a1;K9/a9;');
        Observer.Verify();
    end;

    [Test]
    procedure X_Pd_Id_R1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('X', 0, false, 2, 1, true, false));
        Observer.Observe('state 2', Go('X', 0, false, 2, 2, true, false));
        Observer.Observe('state 3', Go('X', 0, false, 2, 3, true, false));
        Observer.Observe('state 4', Go('X', 0, false, 2, 4, true, false));
        Observer.Observe('state 5', Go('X', 0, false, 2, 5, true, false));
        Observer.Expect('state 1', 'Yes|||K1/a1;*K9/a1;|db K1/a1;K9/a1;');
        Observer.Expect('state 2', 'Yes|||K1/a1;*K9/a1;|db K1/a1;K9/a1;');
        Observer.Expect('state 3', 'Yes|||K1/a1;*K9/a1;|db K1/a1;K9/a1;');
        Observer.Expect('state 4', 'Yes|||K1/a1;*K9/a1;|db K1/a1;');
        Observer.Expect('state 5', 'Yes|||K1/a1;*K9/a9;|db K1/a1;K9/a9;');
        Observer.Verify();
    end;

    [Test]
    procedure X_Pd_Ie_R0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('X', 0, false, 3, 1, false, false));
        Observer.Observe('state 2', Go('X', 0, false, 3, 2, false, false));
        Observer.Observe('state 3', Go('X', 0, false, 3, 3, false, false));
        Observer.Observe('state 4', Go('X', 0, false, 3, 4, false, false));
        Observer.Observe('state 5', Go('X', 0, false, 3, 5, false, false));
        Observer.Expect('state 1', 'Yes|||K1/a1;*K9/a1;|db K1/a1;K9/a1;');
        Observer.Expect('state 2', 'Yes|||K1/a1;*K9/a1;|db K1/a1;K9/a1;');
        Observer.Expect('state 3', 'Yes|||K1/a1;*K9/a1;|db K1/a1;K9/a1;');
        Observer.Expect('state 4', 'Yes|||sid=null;*K1/a1;*K9/a1;|db K1/a1;');
        Observer.Expect('state 5', 'Yes|||K1/a1;*K9/a9;|db K1/a1;K9/a9;');
        Observer.Verify();
    end;

    [Test]
    procedure X_Pd_Ie_R1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('X', 0, false, 3, 1, true, false));
        Observer.Observe('state 2', Go('X', 0, false, 3, 2, true, false));
        Observer.Observe('state 3', Go('X', 0, false, 3, 3, true, false));
        Observer.Observe('state 4', Go('X', 0, false, 3, 4, true, false));
        Observer.Observe('state 5', Go('X', 0, false, 3, 5, true, false));
        Observer.Expect('state 1', 'Yes|||K1/a1;*K9/a1;|db K1/a1;K9/a1;');
        Observer.Expect('state 2', 'Yes|||K1/a1;*K9/a1;|db K1/a1;K9/a1;');
        Observer.Expect('state 3', 'Yes|||K1/a1;*K9/a1;|db K1/a1;K9/a1;');
        Observer.Expect('state 4', 'Yes|||sid=null;*K1/a1;*K9/a1;|db K1/a1;');
        Observer.Expect('state 5', 'Yes|||K1/a1;*K9/a9;|db K1/a1;K9/a9;');
        Observer.Verify();
    end;

    [Test]
    procedure X_Pd_In_R0()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('X', 0, false, 4, 1, false, false));
        Observer.Observe('state 2', Go('X', 0, false, 4, 2, false, false));
        Observer.Observe('state 3', Go('X', 0, false, 4, 3, false, false));
        Observer.Observe('state 4', Go('X', 0, false, 4, 4, false, false));
        Observer.Observe('state 5', Go('X', 0, false, 4, 5, false, false));
        Observer.Expect('state 1', 'Yes|||K1/a1;*K9/a1;|db K1/a1;K9/a1;');
        Observer.Expect('state 2', 'Yes|||K1/a1;*K9/a1;|db K1/a1;K9/a1;');
        Observer.Expect('state 3', 'Yes|||K1/a1;*K9/a1;|db K1/a1;K9/a1;');
        Observer.Expect('state 4', 'Yes|||sid=null;*K1/a1;*K9/a1;|db K1/a1;');
        Observer.Expect('state 5', 'Yes|||K1/a1;*K9/a9;|db K1/a1;K9/a9;');
        Observer.Verify();
    end;

    [Test]
    procedure X_Pd_In_R1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('state 1', Go('X', 0, false, 4, 1, true, false));
        Observer.Observe('state 2', Go('X', 0, false, 4, 2, true, false));
        Observer.Observe('state 3', Go('X', 0, false, 4, 3, true, false));
        Observer.Observe('state 4', Go('X', 0, false, 4, 4, true, false));
        Observer.Observe('state 5', Go('X', 0, false, 4, 5, true, false));
        Observer.Expect('state 1', 'Yes|||K1/a1;*K9/a1;|db K1/a1;K9/a1;');
        Observer.Expect('state 2', 'Yes|||K1/a1;*K9/a1;|db K1/a1;K9/a1;');
        Observer.Expect('state 3', 'Yes|||K1/a1;*K9/a1;|db K1/a1;K9/a1;');
        Observer.Expect('state 4', 'Yes|||sid=null;*K1/a1;*K9/a1;|db K1/a1;');
        Observer.Expect('state 5', 'Yes|||K1/a1;*K9/a9;|db K1/a1;K9/a9;');
        Observer.Verify();
    end;
}
