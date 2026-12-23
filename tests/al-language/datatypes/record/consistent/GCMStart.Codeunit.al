// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-consistent-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/codeunit/codeunit-run-method
// Scope: in-scope
// Fixtures used: Assert; own objects 99600-99602 (GCM X, GCM Y, GCM Z), 99765-99777 (GCM Log, GCM Inner N / Z / X / E / EZ,
//   GCM Outer, GCM Tests 1 to 6)
// Probe: one matrix for the START of a Codeunit.Run while the caller holds a Consistent(false) mark (al-runner pull request 10334),
//   beside ConsistentGuardedRunRecArg.al (codeunit "GRA Tests"), which measures the runs by id at top level.
// Reading a cell name: S_ how the run starts (id, idrec, var, varrec; g = result used, u = not used); N_ inside another guarded
//   run; T_ inside a TryFunction; I_ what the inner codeunit is and does; M_ the marks of the caller; A_ the record argument;
//   F_ the filters on the argument. The marks of each cell are the Consistent calls in its procedure.
// Reading a value: log = what ran ('in' = OnRun started, 'out' = it ended), what the run returned and whether a Commit after it
//   still finds a mark ('mark=', CLEAN = none). end = the error that left the cell (END = the cell ran to its end). after =
//   the same Commit check after that error.

table 99600 "GCM X"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 99601 "GCM Y"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 99602 "GCM Z"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Descr; Text[30]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByName; Name) { }
    }
}

// SingleInstance, so that the log and the step choice survive a rollback.
codeunit 99765 "GCM Log"
{
    SingleInstance = true;

    var
        Lines: Text;
        Mode: Text;
        OuterCell: Integer;

    procedure Reset(NewMode: Text)
    begin
        Lines := '';
        Mode := NewMode;
        OuterCell := 0;
    end;

    procedure Add(Line: Text)
    begin
        Lines += Line + ';';
    end;

    procedure Get(): Text
    begin
        exit(Lines);
    end;

    procedure SetOuter(NewCell: Integer)
    begin
        OuterCell := NewCell;
    end;

    procedure Outer(): Integer
    begin
        exit(OuterCell);
    end;

    // What the inner codeunit does: ok, err (Error), getfail (Get of a missing row), release (Consistent(true) on its own variables).
    procedure Step()
    var
        RelX: Record "GCM X";
        RelY: Record "GCM Y";
    begin
        Add('in');
        case Mode of
            'err':
                Error('BOOM');
            'getfail':
                RelY.Get(99);
            'release':
                begin
                    RelX.Consistent(true);
                    RelY.Consistent(true);
                end;
        end;
        Add('out');
    end;
}

codeunit 99766 "GCM Inner N"
{
    trigger OnRun()
    var
        Log: Codeunit "GCM Log";
    begin
        Log.Step();
    end;
}

codeunit 99767 "GCM Inner Z"
{
    TableNo = "GCM Z";

    trigger OnRun()
    var
        Log: Codeunit "GCM Log";
    begin
        Log.Step();
    end;
}

codeunit 99768 "GCM Inner X"
{
    TableNo = "GCM X";

    trigger OnRun()
    var
        Log: Codeunit "GCM Log";
    begin
        Log.Step();
    end;
}

codeunit 99769 "GCM Inner E"
{
}

codeunit 99770 "GCM Inner EZ"
{
    TableNo = "GCM Z";
}

// The outer guarded run of the nested cells: it runs the cell chosen with "GCM Log".SetOuter.
codeunit 99771 "GCM Outer"
{
    trigger OnRun()
    var
        Log: Codeunit "GCM Log";
        T0: Codeunit "GCM Tests 1";
        T1: Codeunit "GCM Tests 2";
        T2: Codeunit "GCM Tests 3";
        T3: Codeunit "GCM Tests 4";
        T4: Codeunit "GCM Tests 5";
    begin
        case Log.Outer() of
            21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35:
                T0.RunOuter(Log.Outer());
            36:
                T1.RunOuter(Log.Outer());
            81:
                T2.RunOuter(Log.Outer());
            138:
                T3.RunOuter(Log.Outer());
            141, 144, 147, 150:
                T4.RunOuter(Log.Outer());
        end;
    end;
}

codeunit 99772 "GCM Tests 1"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Initialize(Mode: Text)
    var
        X: Record "GCM X";
        Y: Record "GCM Y";
        Z: Record "GCM Z";
        Log: Codeunit "GCM Log";
    begin
        X.Consistent(true);
        Y.Consistent(true);
        Z.Consistent(true);
        X.DeleteAll();
        Y.DeleteAll();
        Z.DeleteAll();
        X.Id := 1;
        X.Name := 'caller';
        X.Insert();
        Y.Id := 1;
        Y.Name := 'caller';
        Y.Insert();
        Z.Id := 1;
        Z.Name := 'caller';
        Z.Descr := 'd';
        Z.Insert();
        Commit();
        ClearLastError();
        Log.Reset(Mode);
    end;

    // Whether a Commit still finds a table marked inconsistent: CLEAN, or the text of the error Commit raises.
    local procedure MarkState() State: Text
    begin
        asserterror
        begin
            Commit();
            Error('CLEAN');
        end;
        State := GetLastErrorText();
        ClearLastError();
    end;

    // The whole observation of a cell: the log, the error that left the cell, and the mark state after that error.
    local procedure Seen(): Text
    var
        Log: Codeunit "GCM Log";
        Code: Text;
        Message: Text;
    begin
        Code := GetLastErrorCode();
        Message := GetLastErrorText();
        ClearLastError();
        exit(Short('log=' + Log.Get() + ' end=' + Code + '/' + Message + ' after=' + MarkState()));
    end;

    // INC(X) / INC(Y): exactly the whole inconsistency error text of GCM X / GCM Y; any other text stays as it is.
    local procedure Short(Value: Text): Text
    begin
        exit(Value.Replace(Inconsistent('GCM X'), 'INC(X)').Replace(Inconsistent('GCM Y'), 'INC(Y)'));
    end;

    local procedure Inconsistent(TableName: Text): Text
    begin
        exit('The transaction cannot be completed because it will cause inconsistencies in the ' + TableName + ' table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
    end;

    [Test]
    procedure S_id_g_ok()
    begin
        Initialize('ok');
        asserterror DoS_id_g_ok();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'S_id_g_ok');
    end;

    local procedure DoS_id_g_ok()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure S_id_g_err()
    begin
        Initialize('err');
        asserterror DoS_id_g_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'S_id_g_err');
    end;

    local procedure DoS_id_g_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure S_id_u_ok()
    begin
        Initialize('ok');
        asserterror DoS_id_u_ok();
        Assert.AreEqual('log=in;out;ran;mark=INC(X); end=Dialog/END after=CLEAN', Seen(), 'S_id_u_ok');
    end;

    local procedure DoS_id_u_ok()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure S_id_u_err()
    begin
        Initialize('err');
        asserterror DoS_id_u_err();
        Assert.AreEqual('log=in; end=Dialog/BOOM after=CLEAN', Seen(), 'S_id_u_err');
    end;

    local procedure DoS_id_u_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure S_id_g_nomark()
    begin
        Initialize('ok');
        asserterror DoS_id_g_nomark();
        Assert.AreEqual('log=in;out;run=Yes;mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'S_id_g_nomark');
    end;

    local procedure DoS_id_g_nomark()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure S_idrec_g_ok()
    begin
        Initialize('ok');
        asserterror DoS_idrec_g_ok();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'S_idrec_g_ok');
    end;

    local procedure DoS_idrec_g_ok()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure S_idrec_g_err()
    begin
        Initialize('err');
        asserterror DoS_idrec_g_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'S_idrec_g_err');
    end;

    local procedure DoS_idrec_g_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure S_idrec_u_ok()
    begin
        Initialize('ok');
        asserterror DoS_idrec_u_ok();
        Assert.AreEqual('log=in;out;ran;mark=INC(X); end=Dialog/END after=CLEAN', Seen(), 'S_idrec_u_ok');
    end;

    local procedure DoS_idrec_u_ok()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure S_idrec_u_err()
    begin
        Initialize('err');
        asserterror DoS_idrec_u_err();
        Assert.AreEqual('log=in; end=Dialog/BOOM after=CLEAN', Seen(), 'S_idrec_u_err');
    end;

    local procedure DoS_idrec_u_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure S_idrec_g_nomark()
    begin
        Initialize('ok');
        asserterror DoS_idrec_g_nomark();
        Assert.AreEqual('log=in;out;run=Yes;mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'S_idrec_g_nomark');
    end;

    local procedure DoS_idrec_g_nomark()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure S_var_g_ok()
    begin
        Initialize('ok');
        asserterror DoS_var_g_ok();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'S_var_g_ok');
    end;

    local procedure DoS_var_g_ok()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Inner: Codeunit "GCM Inner N";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        Ok := Inner.Run();
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure S_var_g_err()
    begin
        Initialize('err');
        asserterror DoS_var_g_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'S_var_g_err');
    end;

    local procedure DoS_var_g_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Inner: Codeunit "GCM Inner N";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        Ok := Inner.Run();
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure S_var_u_ok()
    begin
        Initialize('ok');
        asserterror DoS_var_u_ok();
        Assert.AreEqual('log=in;out;ran;mark=INC(X); end=Dialog/END after=CLEAN', Seen(), 'S_var_u_ok');
    end;

    local procedure DoS_var_u_ok()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Inner: Codeunit "GCM Inner N";
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        Inner.Run();
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure S_var_u_err()
    begin
        Initialize('err');
        asserterror DoS_var_u_err();
        Assert.AreEqual('log=in; end=Dialog/BOOM after=CLEAN', Seen(), 'S_var_u_err');
    end;

    local procedure DoS_var_u_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Inner: Codeunit "GCM Inner N";
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        Inner.Run();
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure S_var_g_nomark()
    begin
        Initialize('ok');
        asserterror DoS_var_g_nomark();
        Assert.AreEqual('log=in;out;run=Yes;mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'S_var_g_nomark');
    end;

    local procedure DoS_var_g_nomark()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Inner: Codeunit "GCM Inner N";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Inner.Run();
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure S_varrec_g_ok()
    begin
        Initialize('ok');
        asserterror DoS_varrec_g_ok();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'S_varrec_g_ok');
    end;

    local procedure DoS_varrec_g_ok()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Inner: Codeunit "GCM Inner Z";
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        Ok := Inner.Run(Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure S_varrec_g_err()
    begin
        Initialize('err');
        asserterror DoS_varrec_g_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'S_varrec_g_err');
    end;

    local procedure DoS_varrec_g_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Inner: Codeunit "GCM Inner Z";
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        Ok := Inner.Run(Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure S_varrec_u_ok()
    begin
        Initialize('ok');
        asserterror DoS_varrec_u_ok();
        Assert.AreEqual('log=in;out;ran;mark=INC(X); end=Dialog/END after=CLEAN', Seen(), 'S_varrec_u_ok');
    end;

    local procedure DoS_varrec_u_ok()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Inner: Codeunit "GCM Inner Z";
        Z: Record "GCM Z";
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        Inner.Run(Z);
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure S_varrec_u_err()
    begin
        Initialize('err');
        asserterror DoS_varrec_u_err();
        Assert.AreEqual('log=in; end=Dialog/BOOM after=CLEAN', Seen(), 'S_varrec_u_err');
    end;

    local procedure DoS_varrec_u_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Inner: Codeunit "GCM Inner Z";
        Z: Record "GCM Z";
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        Inner.Run(Z);
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure S_varrec_g_nomark()
    begin
        Initialize('ok');
        asserterror DoS_varrec_g_nomark();
        Assert.AreEqual('log=in;out;run=Yes;mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'S_varrec_g_nomark');
    end;

    local procedure DoS_varrec_g_nomark()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Inner: Codeunit "GCM Inner Z";
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Inner.Run(Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure N_id_ok()
    begin
        Initialize('ok');
        asserterror DoN_id_ok();
        Assert.AreEqual('log=outer=No;ocode=DB:TableInConsistent otext=INC(X);omark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'N_id_ok');
    end;

    local procedure DoN_id_ok()
    var
        Log: Codeunit "GCM Log";
        Outer: Codeunit "GCM Outer";
        Ok: Boolean;
    begin
        Log.SetOuter(21);
        Ok := Outer.Run();
        Log.Add('outer=' + Format(Ok));
        if not Ok then
            Log.Add('ocode=' + GetLastErrorCode() + ' otext=' + GetLastErrorText());
        Log.Add('omark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure N_id_err()
    begin
        Initialize('err');
        asserterror DoN_id_err();
        Assert.AreEqual('log=outer=No;ocode=DB:TableInConsistent otext=INC(X);omark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'N_id_err');
    end;

    local procedure DoN_id_err()
    var
        Log: Codeunit "GCM Log";
        Outer: Codeunit "GCM Outer";
        Ok: Boolean;
    begin
        Log.SetOuter(22);
        Ok := Outer.Run();
        Log.Add('outer=' + Format(Ok));
        if not Ok then
            Log.Add('ocode=' + GetLastErrorCode() + ' otext=' + GetLastErrorText());
        Log.Add('omark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure N_id_nomark()
    begin
        Initialize('ok');
        asserterror DoN_id_nomark();
        Assert.AreEqual('log=in;out;run=Yes;mark=CLEAN;outer=Yes;omark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'N_id_nomark');
    end;

    local procedure DoN_id_nomark()
    var
        Log: Codeunit "GCM Log";
        Outer: Codeunit "GCM Outer";
        Ok: Boolean;
    begin
        Log.SetOuter(23);
        Ok := Outer.Run();
        Log.Add('outer=' + Format(Ok));
        if not Ok then
            Log.Add('ocode=' + GetLastErrorCode() + ' otext=' + GetLastErrorText());
        Log.Add('omark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure N_id_unguarded()
    begin
        Initialize('ok');
        asserterror DoN_id_unguarded();
        Assert.AreEqual('log=in;out;ran;mark=INC(X);outer=Yes;omark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'N_id_unguarded');
    end;

    local procedure DoN_id_unguarded()
    var
        Log: Codeunit "GCM Log";
        Outer: Codeunit "GCM Outer";
        Ok: Boolean;
    begin
        Log.SetOuter(24);
        Ok := Outer.Run();
        Log.Add('outer=' + Format(Ok));
        if not Ok then
            Log.Add('ocode=' + GetLastErrorCode() + ' otext=' + GetLastErrorText());
        Log.Add('omark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure N_idrec_ok()
    begin
        Initialize('ok');
        asserterror DoN_idrec_ok();
        Assert.AreEqual('log=outer=No;ocode=DB:TableInConsistent otext=INC(X);omark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'N_idrec_ok');
    end;

    local procedure DoN_idrec_ok()
    var
        Log: Codeunit "GCM Log";
        Outer: Codeunit "GCM Outer";
        Ok: Boolean;
    begin
        Log.SetOuter(25);
        Ok := Outer.Run();
        Log.Add('outer=' + Format(Ok));
        if not Ok then
            Log.Add('ocode=' + GetLastErrorCode() + ' otext=' + GetLastErrorText());
        Log.Add('omark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure N_idrec_err()
    begin
        Initialize('err');
        asserterror DoN_idrec_err();
        Assert.AreEqual('log=outer=No;ocode=DB:TableInConsistent otext=INC(X);omark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'N_idrec_err');
    end;

    local procedure DoN_idrec_err()
    var
        Log: Codeunit "GCM Log";
        Outer: Codeunit "GCM Outer";
        Ok: Boolean;
    begin
        Log.SetOuter(26);
        Ok := Outer.Run();
        Log.Add('outer=' + Format(Ok));
        if not Ok then
            Log.Add('ocode=' + GetLastErrorCode() + ' otext=' + GetLastErrorText());
        Log.Add('omark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure N_idrec_nomark()
    begin
        Initialize('ok');
        asserterror DoN_idrec_nomark();
        Assert.AreEqual('log=in;out;run=Yes;mark=CLEAN;outer=Yes;omark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'N_idrec_nomark');
    end;

    local procedure DoN_idrec_nomark()
    var
        Log: Codeunit "GCM Log";
        Outer: Codeunit "GCM Outer";
        Ok: Boolean;
    begin
        Log.SetOuter(27);
        Ok := Outer.Run();
        Log.Add('outer=' + Format(Ok));
        if not Ok then
            Log.Add('ocode=' + GetLastErrorCode() + ' otext=' + GetLastErrorText());
        Log.Add('omark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure N_idrec_unguarded()
    begin
        Initialize('ok');
        asserterror DoN_idrec_unguarded();
        Assert.AreEqual('log=in;out;ran;mark=INC(X);outer=Yes;omark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'N_idrec_unguarded');
    end;

    local procedure DoN_idrec_unguarded()
    var
        Log: Codeunit "GCM Log";
        Outer: Codeunit "GCM Outer";
        Ok: Boolean;
    begin
        Log.SetOuter(28);
        Ok := Outer.Run();
        Log.Add('outer=' + Format(Ok));
        if not Ok then
            Log.Add('ocode=' + GetLastErrorCode() + ' otext=' + GetLastErrorText());
        Log.Add('omark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure N_var_ok()
    begin
        Initialize('ok');
        asserterror DoN_var_ok();
        Assert.AreEqual('log=outer=No;ocode=DB:TableInConsistent otext=INC(X);omark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'N_var_ok');
    end;

    local procedure DoN_var_ok()
    var
        Log: Codeunit "GCM Log";
        Outer: Codeunit "GCM Outer";
        Ok: Boolean;
    begin
        Log.SetOuter(29);
        Ok := Outer.Run();
        Log.Add('outer=' + Format(Ok));
        if not Ok then
            Log.Add('ocode=' + GetLastErrorCode() + ' otext=' + GetLastErrorText());
        Log.Add('omark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure N_var_err()
    begin
        Initialize('err');
        asserterror DoN_var_err();
        Assert.AreEqual('log=outer=No;ocode=DB:TableInConsistent otext=INC(X);omark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'N_var_err');
    end;

    local procedure DoN_var_err()
    var
        Log: Codeunit "GCM Log";
        Outer: Codeunit "GCM Outer";
        Ok: Boolean;
    begin
        Log.SetOuter(30);
        Ok := Outer.Run();
        Log.Add('outer=' + Format(Ok));
        if not Ok then
            Log.Add('ocode=' + GetLastErrorCode() + ' otext=' + GetLastErrorText());
        Log.Add('omark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure N_var_nomark()
    begin
        Initialize('ok');
        asserterror DoN_var_nomark();
        Assert.AreEqual('log=in;out;run=Yes;mark=CLEAN;outer=Yes;omark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'N_var_nomark');
    end;

    local procedure DoN_var_nomark()
    var
        Log: Codeunit "GCM Log";
        Outer: Codeunit "GCM Outer";
        Ok: Boolean;
    begin
        Log.SetOuter(31);
        Ok := Outer.Run();
        Log.Add('outer=' + Format(Ok));
        if not Ok then
            Log.Add('ocode=' + GetLastErrorCode() + ' otext=' + GetLastErrorText());
        Log.Add('omark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure N_var_unguarded()
    begin
        Initialize('ok');
        asserterror DoN_var_unguarded();
        Assert.AreEqual('log=in;out;ran;mark=INC(X);outer=Yes;omark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'N_var_unguarded');
    end;

    local procedure DoN_var_unguarded()
    var
        Log: Codeunit "GCM Log";
        Outer: Codeunit "GCM Outer";
        Ok: Boolean;
    begin
        Log.SetOuter(32);
        Ok := Outer.Run();
        Log.Add('outer=' + Format(Ok));
        if not Ok then
            Log.Add('ocode=' + GetLastErrorCode() + ' otext=' + GetLastErrorText());
        Log.Add('omark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure N_varrec_ok()
    begin
        Initialize('ok');
        asserterror DoN_varrec_ok();
        Assert.AreEqual('log=outer=No;ocode=DB:TableInConsistent otext=INC(X);omark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'N_varrec_ok');
    end;

    local procedure DoN_varrec_ok()
    var
        Log: Codeunit "GCM Log";
        Outer: Codeunit "GCM Outer";
        Ok: Boolean;
    begin
        Log.SetOuter(33);
        Ok := Outer.Run();
        Log.Add('outer=' + Format(Ok));
        if not Ok then
            Log.Add('ocode=' + GetLastErrorCode() + ' otext=' + GetLastErrorText());
        Log.Add('omark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure N_varrec_err()
    begin
        Initialize('err');
        asserterror DoN_varrec_err();
        Assert.AreEqual('log=outer=No;ocode=DB:TableInConsistent otext=INC(X);omark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'N_varrec_err');
    end;

    local procedure DoN_varrec_err()
    var
        Log: Codeunit "GCM Log";
        Outer: Codeunit "GCM Outer";
        Ok: Boolean;
    begin
        Log.SetOuter(34);
        Ok := Outer.Run();
        Log.Add('outer=' + Format(Ok));
        if not Ok then
            Log.Add('ocode=' + GetLastErrorCode() + ' otext=' + GetLastErrorText());
        Log.Add('omark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure N_varrec_nomark()
    begin
        Initialize('ok');
        asserterror DoN_varrec_nomark();
        Assert.AreEqual('log=in;out;run=Yes;mark=CLEAN;outer=Yes;omark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'N_varrec_nomark');
    end;

    local procedure DoN_varrec_nomark()
    var
        Log: Codeunit "GCM Log";
        Outer: Codeunit "GCM Outer";
        Ok: Boolean;
    begin
        Log.SetOuter(35);
        Ok := Outer.Run();
        Log.Add('outer=' + Format(Ok));
        if not Ok then
            Log.Add('ocode=' + GetLastErrorCode() + ' otext=' + GetLastErrorText());
        Log.Add('omark=' + MarkState());
        Error('END');
    end;

    procedure RunOuter(CellNo: Integer)
    begin
        case CellNo of
            21:
                CellN_id_ok();
            22:
                CellN_id_err();
            23:
                CellN_id_nomark();
            24:
                CellN_id_unguarded();
            25:
                CellN_idrec_ok();
            26:
                CellN_idrec_err();
            27:
                CellN_idrec_nomark();
            28:
                CellN_idrec_unguarded();
            29:
                CellN_var_ok();
            30:
                CellN_var_err();
            31:
                CellN_var_nomark();
            32:
                CellN_var_unguarded();
            33:
                CellN_varrec_ok();
            34:
                CellN_varrec_err();
            35:
                CellN_varrec_nomark();
        end;
    end;

    local procedure CellN_id_ok()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
    end;

    local procedure CellN_id_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
    end;

    local procedure CellN_id_nomark()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
    end;

    local procedure CellN_id_unguarded()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
    end;

    local procedure CellN_idrec_ok()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
    end;

    local procedure CellN_idrec_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
    end;

    local procedure CellN_idrec_nomark()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
    end;

    local procedure CellN_idrec_unguarded()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
    end;

    local procedure CellN_var_ok()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Inner: Codeunit "GCM Inner N";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        Ok := Inner.Run();
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
    end;

    local procedure CellN_var_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Inner: Codeunit "GCM Inner N";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        Ok := Inner.Run();
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
    end;

    local procedure CellN_var_nomark()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Inner: Codeunit "GCM Inner N";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Inner.Run();
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
    end;

    local procedure CellN_var_unguarded()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Inner: Codeunit "GCM Inner N";
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        Inner.Run();
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
    end;

    local procedure CellN_varrec_ok()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Inner: Codeunit "GCM Inner Z";
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        Ok := Inner.Run(Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
    end;

    local procedure CellN_varrec_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Inner: Codeunit "GCM Inner Z";
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        Ok := Inner.Run(Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
    end;

    local procedure CellN_varrec_nomark()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Inner: Codeunit "GCM Inner Z";
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Inner.Run(Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
    end;

}

codeunit 99773 "GCM Tests 2"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Initialize(Mode: Text)
    var
        X: Record "GCM X";
        Y: Record "GCM Y";
        Z: Record "GCM Z";
        Log: Codeunit "GCM Log";
    begin
        X.Consistent(true);
        Y.Consistent(true);
        Z.Consistent(true);
        X.DeleteAll();
        Y.DeleteAll();
        Z.DeleteAll();
        X.Id := 1;
        X.Name := 'caller';
        X.Insert();
        Y.Id := 1;
        Y.Name := 'caller';
        Y.Insert();
        Z.Id := 1;
        Z.Name := 'caller';
        Z.Descr := 'd';
        Z.Insert();
        Commit();
        ClearLastError();
        Log.Reset(Mode);
    end;

    // Whether a Commit still finds a table marked inconsistent: CLEAN, or the text of the error Commit raises.
    local procedure MarkState() State: Text
    begin
        asserterror
        begin
            Commit();
            Error('CLEAN');
        end;
        State := GetLastErrorText();
        ClearLastError();
    end;

    // The whole observation of a cell: the log, the error that left the cell, and the mark state after that error.
    local procedure Seen(): Text
    var
        Log: Codeunit "GCM Log";
        Code: Text;
        Message: Text;
    begin
        Code := GetLastErrorCode();
        Message := GetLastErrorText();
        ClearLastError();
        exit(Short('log=' + Log.Get() + ' end=' + Code + '/' + Message + ' after=' + MarkState()));
    end;

    // INC(X) / INC(Y): exactly the whole inconsistency error text of GCM X / GCM Y; any other text stays as it is.
    local procedure Short(Value: Text): Text
    begin
        exit(Value.Replace(Inconsistent('GCM X'), 'INC(X)').Replace(Inconsistent('GCM Y'), 'INC(Y)'));
    end;

    local procedure Inconsistent(TableName: Text): Text
    begin
        exit('The transaction cannot be completed because it will cause inconsistencies in the ' + TableName + ' table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
    end;

    [Test]
    procedure N_varrec_unguarded()
    begin
        Initialize('ok');
        asserterror DoN_varrec_unguarded();
        Assert.AreEqual('log=in;out;ran;mark=INC(X);outer=Yes;omark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'N_varrec_unguarded');
    end;

    local procedure DoN_varrec_unguarded()
    var
        Log: Codeunit "GCM Log";
        Outer: Codeunit "GCM Outer";
        Ok: Boolean;
    begin
        Log.SetOuter(36);
        Ok := Outer.Run();
        Log.Add('outer=' + Format(Ok));
        if not Ok then
            Log.Add('ocode=' + GetLastErrorCode() + ' otext=' + GetLastErrorText());
        Log.Add('omark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure T_tryused_id_ok()
    begin
        Initialize('ok');
        asserterror DoT_tryused_id_ok();
        Assert.AreEqual('log=try=No;tcode=DB:TableInConsistent ttext=INC(X);mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'T_tryused_id_ok');
    end;

    [TryFunction]
    local procedure TryT_tryused_id_ok()
    var
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;

    local procedure DoT_tryused_id_ok()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        TryOk: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        TryOk := TryT_tryused_id_ok();
        Log.Add('try=' + Format(TryOk));
        if not TryOk then
            Log.Add('tcode=' + GetLastErrorCode() + ' ttext=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure T_tryused_id_err()
    begin
        Initialize('err');
        asserterror DoT_tryused_id_err();
        Assert.AreEqual('log=try=No;tcode=DB:TableInConsistent ttext=INC(X);mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'T_tryused_id_err');
    end;

    [TryFunction]
    local procedure TryT_tryused_id_err()
    var
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;

    local procedure DoT_tryused_id_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        TryOk: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        TryOk := TryT_tryused_id_err();
        Log.Add('try=' + Format(TryOk));
        if not TryOk then
            Log.Add('tcode=' + GetLastErrorCode() + ' ttext=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure T_tryused_idrec_ok()
    begin
        Initialize('ok');
        asserterror DoT_tryused_idrec_ok();
        Assert.AreEqual('log=try=No;tcode=DB:TableInConsistent ttext=INC(X);mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'T_tryused_idrec_ok');
    end;

    [TryFunction]
    local procedure TryT_tryused_idrec_ok()
    var
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;

    local procedure DoT_tryused_idrec_ok()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        TryOk: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        TryOk := TryT_tryused_idrec_ok();
        Log.Add('try=' + Format(TryOk));
        if not TryOk then
            Log.Add('tcode=' + GetLastErrorCode() + ' ttext=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure T_tryused_idrec_err()
    begin
        Initialize('err');
        asserterror DoT_tryused_idrec_err();
        Assert.AreEqual('log=try=No;tcode=DB:TableInConsistent ttext=INC(X);mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'T_tryused_idrec_err');
    end;

    [TryFunction]
    local procedure TryT_tryused_idrec_err()
    var
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;

    local procedure DoT_tryused_idrec_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        TryOk: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        TryOk := TryT_tryused_idrec_err();
        Log.Add('try=' + Format(TryOk));
        if not TryOk then
            Log.Add('tcode=' + GetLastErrorCode() + ' ttext=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure T_tryused_var_ok()
    begin
        Initialize('ok');
        asserterror DoT_tryused_var_ok();
        Assert.AreEqual('log=try=No;tcode=DB:TableInConsistent ttext=INC(X);mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'T_tryused_var_ok');
    end;

    [TryFunction]
    local procedure TryT_tryused_var_ok()
    var
        Inner: Codeunit "GCM Inner N";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Inner.Run();
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;

    local procedure DoT_tryused_var_ok()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        TryOk: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        TryOk := TryT_tryused_var_ok();
        Log.Add('try=' + Format(TryOk));
        if not TryOk then
            Log.Add('tcode=' + GetLastErrorCode() + ' ttext=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure T_tryused_var_err()
    begin
        Initialize('err');
        asserterror DoT_tryused_var_err();
        Assert.AreEqual('log=try=No;tcode=DB:TableInConsistent ttext=INC(X);mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'T_tryused_var_err');
    end;

    [TryFunction]
    local procedure TryT_tryused_var_err()
    var
        Inner: Codeunit "GCM Inner N";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Inner.Run();
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;

    local procedure DoT_tryused_var_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        TryOk: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        TryOk := TryT_tryused_var_err();
        Log.Add('try=' + Format(TryOk));
        if not TryOk then
            Log.Add('tcode=' + GetLastErrorCode() + ' ttext=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure T_tryused_varrec_ok()
    begin
        Initialize('ok');
        asserterror DoT_tryused_varrec_ok();
        Assert.AreEqual('log=try=No;tcode=DB:TableInConsistent ttext=INC(X);mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'T_tryused_varrec_ok');
    end;

    [TryFunction]
    local procedure TryT_tryused_varrec_ok()
    var
        Inner: Codeunit "GCM Inner Z";
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Inner.Run(Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;

    local procedure DoT_tryused_varrec_ok()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        TryOk: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        TryOk := TryT_tryused_varrec_ok();
        Log.Add('try=' + Format(TryOk));
        if not TryOk then
            Log.Add('tcode=' + GetLastErrorCode() + ' ttext=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure T_tryused_varrec_err()
    begin
        Initialize('err');
        asserterror DoT_tryused_varrec_err();
        Assert.AreEqual('log=try=No;tcode=DB:TableInConsistent ttext=INC(X);mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'T_tryused_varrec_err');
    end;

    [TryFunction]
    local procedure TryT_tryused_varrec_err()
    var
        Inner: Codeunit "GCM Inner Z";
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Inner.Run(Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;

    local procedure DoT_tryused_varrec_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        TryOk: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        TryOk := TryT_tryused_varrec_err();
        Log.Add('try=' + Format(TryOk));
        if not TryOk then
            Log.Add('tcode=' + GetLastErrorCode() + ' ttext=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure T_tryused_nomark()
    begin
        Initialize('ok');
        asserterror DoT_tryused_nomark();
        Assert.AreEqual('log=in;out;run=Yes;try=Yes;mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'T_tryused_nomark');
    end;

    [TryFunction]
    local procedure TryT_tryused_nomark()
    var
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;

    local procedure DoT_tryused_nomark()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        TryOk: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        TryOk := TryT_tryused_nomark();
        Log.Add('try=' + Format(TryOk));
        if not TryOk then
            Log.Add('tcode=' + GetLastErrorCode() + ' ttext=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure T_tryused_unguarded()
    begin
        Initialize('ok');
        asserterror DoT_tryused_unguarded();
        Assert.AreEqual('log=in;out;ran;try=Yes;mark=INC(X); end=Dialog/END after=CLEAN', Seen(), 'T_tryused_unguarded');
    end;

    [TryFunction]
    local procedure TryT_tryused_unguarded()
    var
        Log: Codeunit "GCM Log";
    begin
        Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('ran');
    end;

    local procedure DoT_tryused_unguarded()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        TryOk: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        TryOk := TryT_tryused_unguarded();
        Log.Add('try=' + Format(TryOk));
        if not TryOk then
            Log.Add('tcode=' + GetLastErrorCode() + ' ttext=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure T_tryunused_id_ok()
    begin
        Initialize('ok');
        asserterror DoT_tryunused_id_ok();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'T_tryunused_id_ok');
    end;

    [TryFunction]
    local procedure TryT_tryunused_id_ok()
    var
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;

    local procedure DoT_tryunused_id_ok()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        TryT_tryunused_id_ok();
        Log.Add('after-try');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure T_tryunused_id_err()
    begin
        Initialize('err');
        asserterror DoT_tryunused_id_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'T_tryunused_id_err');
    end;

    [TryFunction]
    local procedure TryT_tryunused_id_err()
    var
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;

    local procedure DoT_tryunused_id_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        TryT_tryunused_id_err();
        Log.Add('after-try');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure T_tryunused_idrec_ok()
    begin
        Initialize('ok');
        asserterror DoT_tryunused_idrec_ok();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'T_tryunused_idrec_ok');
    end;

    [TryFunction]
    local procedure TryT_tryunused_idrec_ok()
    var
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;

    local procedure DoT_tryunused_idrec_ok()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        TryT_tryunused_idrec_ok();
        Log.Add('after-try');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure T_tryunused_idrec_err()
    begin
        Initialize('err');
        asserterror DoT_tryunused_idrec_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'T_tryunused_idrec_err');
    end;

    [TryFunction]
    local procedure TryT_tryunused_idrec_err()
    var
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;

    local procedure DoT_tryunused_idrec_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        TryT_tryunused_idrec_err();
        Log.Add('after-try');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure T_tryunused_var_ok()
    begin
        Initialize('ok');
        asserterror DoT_tryunused_var_ok();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'T_tryunused_var_ok');
    end;

    [TryFunction]
    local procedure TryT_tryunused_var_ok()
    var
        Inner: Codeunit "GCM Inner N";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Inner.Run();
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;

    local procedure DoT_tryunused_var_ok()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        TryT_tryunused_var_ok();
        Log.Add('after-try');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure T_tryunused_var_err()
    begin
        Initialize('err');
        asserterror DoT_tryunused_var_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'T_tryunused_var_err');
    end;

    [TryFunction]
    local procedure TryT_tryunused_var_err()
    var
        Inner: Codeunit "GCM Inner N";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Inner.Run();
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;

    local procedure DoT_tryunused_var_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        TryT_tryunused_var_err();
        Log.Add('after-try');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure T_tryunused_varrec_ok()
    begin
        Initialize('ok');
        asserterror DoT_tryunused_varrec_ok();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'T_tryunused_varrec_ok');
    end;

    [TryFunction]
    local procedure TryT_tryunused_varrec_ok()
    var
        Inner: Codeunit "GCM Inner Z";
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Inner.Run(Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;

    local procedure DoT_tryunused_varrec_ok()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        TryT_tryunused_varrec_ok();
        Log.Add('after-try');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure T_tryunused_varrec_err()
    begin
        Initialize('err');
        asserterror DoT_tryunused_varrec_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'T_tryunused_varrec_err');
    end;

    [TryFunction]
    local procedure TryT_tryunused_varrec_err()
    var
        Inner: Codeunit "GCM Inner Z";
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Inner.Run(Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;

    local procedure DoT_tryunused_varrec_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        TryT_tryunused_varrec_err();
        Log.Add('after-try');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure T_tryunused_nomark()
    begin
        Initialize('ok');
        asserterror DoT_tryunused_nomark();
        Assert.AreEqual('log=in;out;run=Yes;after-try;mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'T_tryunused_nomark');
    end;

    [TryFunction]
    local procedure TryT_tryunused_nomark()
    var
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;

    local procedure DoT_tryunused_nomark()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        TryT_tryunused_nomark();
        Log.Add('after-try');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure T_tryunused_unguarded()
    begin
        Initialize('ok');
        asserterror DoT_tryunused_unguarded();
        Assert.AreEqual('log=in;out;ran;after-try;mark=INC(X); end=Dialog/END after=CLEAN', Seen(), 'T_tryunused_unguarded');
    end;

    [TryFunction]
    local procedure TryT_tryunused_unguarded()
    var
        Log: Codeunit "GCM Log";
    begin
        Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('ran');
    end;

    local procedure DoT_tryunused_unguarded()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        TryT_tryunused_unguarded();
        Log.Add('after-try');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure I_n_err()
    begin
        Initialize('err');
        asserterror DoI_n_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'I_n_err');
    end;

    local procedure DoI_n_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure I_z_err()
    begin
        Initialize('err');
        asserterror DoI_z_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'I_z_err');
    end;

    local procedure DoI_z_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure I_nomark_err()
    begin
        Initialize('err');
        asserterror DoI_nomark_err();
        Assert.AreEqual('log=in;run=No;code=Dialog text=BOOM;mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'I_nomark_err');
    end;

    local procedure DoI_nomark_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure I_n_getfail()
    begin
        Initialize('getfail');
        asserterror DoI_n_getfail();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'I_n_getfail');
    end;

    local procedure DoI_n_getfail()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure I_z_getfail()
    begin
        Initialize('getfail');
        asserterror DoI_z_getfail();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'I_z_getfail');
    end;

    local procedure DoI_z_getfail()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure I_nomark_getfail()
    begin
        Initialize('getfail');
        asserterror DoI_nomark_getfail();
        Assert.AreEqual('log=in;run=No;code=DB:RecordNotFound text=The GCM Y does not exist. Identification fields and values: Id=''99'';mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'I_nomark_getfail');
    end;

    local procedure DoI_nomark_getfail()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure I_n_release()
    begin
        Initialize('release');
        asserterror DoI_n_release();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'I_n_release');
    end;

    local procedure DoI_n_release()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure I_z_release()
    begin
        Initialize('release');
        asserterror DoI_z_release();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'I_z_release');
    end;

    local procedure DoI_z_release()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure I_nomark_release()
    begin
        Initialize('release');
        asserterror DoI_nomark_release();
        Assert.AreEqual('log=in;out;run=Yes;mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'I_nomark_release');
    end;

    local procedure DoI_nomark_release()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure I_empty_id_g()
    begin
        Initialize('ok');
        asserterror DoI_empty_id_g();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'I_empty_id_g');
    end;

    local procedure DoI_empty_id_g()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner E");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure I_empty_var_g()
    begin
        Initialize('ok');
        asserterror DoI_empty_var_g();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'I_empty_var_g');
    end;

    local procedure DoI_empty_var_g()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Inner: Codeunit "GCM Inner E";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        Ok := Inner.Run();
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure I_emptyz_idrec_g()
    begin
        Initialize('ok');
        asserterror DoI_emptyz_idrec_g();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'I_emptyz_idrec_g');
    end;

    local procedure DoI_emptyz_idrec_g()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner EZ", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure I_emptyz_varrec_g()
    begin
        Initialize('ok');
        asserterror DoI_emptyz_varrec_g();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'I_emptyz_varrec_g');
    end;

    local procedure DoI_emptyz_varrec_g()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Inner: Codeunit "GCM Inner EZ";
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        Ok := Inner.Run(Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure I_tableno_norec_id_g()
    begin
        Initialize('ok');
        asserterror DoI_tableno_norec_id_g();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'I_tableno_norec_id_g');
    end;

    local procedure DoI_tableno_norec_id_g()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    procedure RunOuter(CellNo: Integer)
    begin
        case CellNo of
            36:
                CellN_varrec_unguarded();
        end;
    end;

    local procedure CellN_varrec_unguarded()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Inner: Codeunit "GCM Inner Z";
        Z: Record "GCM Z";
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        Inner.Run(Z);
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
    end;

}

codeunit 99774 "GCM Tests 3"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Initialize(Mode: Text)
    var
        X: Record "GCM X";
        Y: Record "GCM Y";
        Z: Record "GCM Z";
        Log: Codeunit "GCM Log";
    begin
        X.Consistent(true);
        Y.Consistent(true);
        Z.Consistent(true);
        X.DeleteAll();
        Y.DeleteAll();
        Z.DeleteAll();
        X.Id := 1;
        X.Name := 'caller';
        X.Insert();
        Y.Id := 1;
        Y.Name := 'caller';
        Y.Insert();
        Z.Id := 1;
        Z.Name := 'caller';
        Z.Descr := 'd';
        Z.Insert();
        Commit();
        ClearLastError();
        Log.Reset(Mode);
    end;

    // Whether a Commit still finds a table marked inconsistent: CLEAN, or the text of the error Commit raises.
    local procedure MarkState() State: Text
    begin
        asserterror
        begin
            Commit();
            Error('CLEAN');
        end;
        State := GetLastErrorText();
        ClearLastError();
    end;

    // The whole observation of a cell: the log, the error that left the cell, and the mark state after that error.
    local procedure Seen(): Text
    var
        Log: Codeunit "GCM Log";
        Code: Text;
        Message: Text;
    begin
        Code := GetLastErrorCode();
        Message := GetLastErrorText();
        ClearLastError();
        exit(Short('log=' + Log.Get() + ' end=' + Code + '/' + Message + ' after=' + MarkState()));
    end;

    // INC(X) / INC(Y): exactly the whole inconsistency error text of GCM X / GCM Y; any other text stays as it is.
    local procedure Short(Value: Text): Text
    begin
        exit(Value.Replace(Inconsistent('GCM X'), 'INC(X)').Replace(Inconsistent('GCM Y'), 'INC(Y)'));
    end;

    local procedure Inconsistent(TableName: Text): Text
    begin
        exit('The transaction cannot be completed because it will cause inconsistencies in the ' + TableName + ' table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
    end;

    [Test]
    procedure I_notableno_rec_id_g()
    begin
        Initialize('ok');
        asserterror DoI_notableno_rec_id_g();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'I_notableno_rec_id_g');
    end;

    local procedure DoI_notableno_rec_id_g()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure I_empty_id_u()
    begin
        Initialize('ok');
        asserterror DoI_empty_id_u();
        Assert.AreEqual('log=ran;mark=INC(X); end=Dialog/END after=CLEAN', Seen(), 'I_empty_id_u');
    end;

    local procedure DoI_empty_id_u()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        Codeunit.Run(Codeunit::"GCM Inner E");
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure I_empty_var_u()
    begin
        Initialize('ok');
        asserterror DoI_empty_var_u();
        Assert.AreEqual('log=ran;mark=INC(X); end=Dialog/END after=CLEAN', Seen(), 'I_empty_var_u');
    end;

    local procedure DoI_empty_var_u()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Inner: Codeunit "GCM Inner E";
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        Inner.Run();
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure I_emptyz_idrec_u()
    begin
        Initialize('ok');
        asserterror DoI_emptyz_idrec_u();
        Assert.AreEqual('log=ran;mark=INC(X); end=Dialog/END after=CLEAN', Seen(), 'I_emptyz_idrec_u');
    end;

    local procedure DoI_emptyz_idrec_u()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        Codeunit.Run(Codeunit::"GCM Inner EZ", Z);
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure I_emptyz_varrec_u()
    begin
        Initialize('ok');
        asserterror DoI_emptyz_varrec_u();
        Assert.AreEqual('log=ran;mark=INC(X); end=Dialog/END after=CLEAN', Seen(), 'I_emptyz_varrec_u');
    end;

    local procedure DoI_emptyz_varrec_u()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Inner: Codeunit "GCM Inner EZ";
        Z: Record "GCM Z";
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        Inner.Run(Z);
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure I_tableno_norec_id_u()
    begin
        Initialize('ok');
        asserterror DoI_tableno_norec_id_u();
        Assert.AreEqual('log=in;out;ran;mark=INC(X); end=Dialog/END after=CLEAN', Seen(), 'I_tableno_norec_id_u');
    end;

    local procedure DoI_tableno_norec_id_u()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        Codeunit.Run(Codeunit::"GCM Inner Z");
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure I_notableno_rec_id_u()
    begin
        Initialize('ok');
        asserterror DoI_notableno_rec_id_u();
        Assert.AreEqual('log=in;out;ran;mark=INC(X); end=Dialog/END after=CLEAN', Seen(), 'I_notableno_rec_id_u');
    end;

    local procedure DoI_notableno_rec_id_u()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        Codeunit.Run(Codeunit::"GCM Inner N", Z);
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure I_empty_nomark()
    begin
        Initialize('ok');
        asserterror DoI_empty_nomark();
        Assert.AreEqual('log=run=Yes;mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'I_empty_nomark');
    end;

    local procedure DoI_empty_nomark()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner E");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure I_tableno_norec_nomark()
    begin
        Initialize('ok');
        asserterror DoI_tableno_norec_nomark();
        Assert.AreEqual('log=in;out;run=Yes;mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'I_tableno_norec_nomark');
    end;

    local procedure DoI_tableno_norec_nomark()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure I_notableno_rec_nomark()
    begin
        Initialize('ok');
        asserterror DoI_notableno_rec_nomark();
        Assert.AreEqual('log=in;out;run=Yes;mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'I_notableno_rec_nomark');
    end;

    local procedure DoI_notableno_rec_nomark()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure I_empty_nest()
    begin
        Initialize('ok');
        asserterror DoI_empty_nest();
        Assert.AreEqual('log=outer=No;ocode=DB:TableInConsistent otext=INC(X);omark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'I_empty_nest');
    end;

    local procedure DoI_empty_nest()
    var
        Log: Codeunit "GCM Log";
        Outer: Codeunit "GCM Outer";
        Ok: Boolean;
    begin
        Log.SetOuter(81);
        Ok := Outer.Run();
        Log.Add('outer=' + Format(Ok));
        if not Ok then
            Log.Add('ocode=' + GetLastErrorCode() + ' otext=' + GetLastErrorText());
        Log.Add('omark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure I_empty_tryused()
    begin
        Initialize('ok');
        asserterror DoI_empty_tryused();
        Assert.AreEqual('log=try=No;tcode=DB:TableInConsistent ttext=INC(X);mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'I_empty_tryused');
    end;

    [TryFunction]
    local procedure TryI_empty_tryused()
    var
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner E");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;

    local procedure DoI_empty_tryused()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        TryOk: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        TryOk := TryI_empty_tryused();
        Log.Add('try=' + Format(TryOk));
        if not TryOk then
            Log.Add('tcode=' + GetLastErrorCode() + ' ttext=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_ff()
    begin
        Initialize('ok');
        asserterror DoM_ff();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_ff');
    end;

    local procedure DoM_ff()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        XB.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_ff_err()
    begin
        Initialize('err');
        asserterror DoM_ff_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_ff_err');
    end;

    local procedure DoM_ff_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        XB.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_ff_u()
    begin
        Initialize('ok');
        asserterror DoM_ff_u();
        Assert.AreEqual('log=in;out;ran;mark=INC(X); end=Dialog/END after=CLEAN', Seen(), 'M_ff_u');
    end;

    local procedure DoM_ff_u()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        XB.Consistent(false);
        Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_fff()
    begin
        Initialize('ok');
        asserterror DoM_fff();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_fff');
    end;

    local procedure DoM_fff()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        XB.Consistent(false);
        XC.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_fff_err()
    begin
        Initialize('err');
        asserterror DoM_fff_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_fff_err');
    end;

    local procedure DoM_fff_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        XB.Consistent(false);
        XC.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_fff_u()
    begin
        Initialize('ok');
        asserterror DoM_fff_u();
        Assert.AreEqual('log=in;out;ran;mark=INC(X); end=Dialog/END after=CLEAN', Seen(), 'M_fff_u');
    end;

    local procedure DoM_fff_u()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        XB.Consistent(false);
        XC.Consistent(false);
        Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_same2()
    begin
        Initialize('ok');
        asserterror DoM_same2();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_same2');
    end;

    local procedure DoM_same2()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_same2_err()
    begin
        Initialize('err');
        asserterror DoM_same2_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_same2_err');
    end;

    local procedure DoM_same2_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_same2_u()
    begin
        Initialize('ok');
        asserterror DoM_same2_u();
        Assert.AreEqual('log=in;out;ran;mark=INC(X); end=Dialog/END after=CLEAN', Seen(), 'M_same2_u');
    end;

    local procedure DoM_same2_u()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        XA.Consistent(false);
        Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_xy()
    begin
        Initialize('ok');
        asserterror DoM_xy();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_xy');
    end;

    local procedure DoM_xy()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        YA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_xy_err()
    begin
        Initialize('err');
        asserterror DoM_xy_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_xy_err');
    end;

    local procedure DoM_xy_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        YA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_xy_u()
    begin
        Initialize('ok');
        asserterror DoM_xy_u();
        Assert.AreEqual('log=in;out;ran;mark=INC(X); end=Dialog/END after=CLEAN', Seen(), 'M_xy_u');
    end;

    local procedure DoM_xy_u()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        YA.Consistent(false);
        Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_yx()
    begin
        Initialize('ok');
        asserterror DoM_yx();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(Y) after=CLEAN', Seen(), 'M_yx');
    end;

    local procedure DoM_yx()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        YA.Consistent(false);
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_yx_err()
    begin
        Initialize('err');
        asserterror DoM_yx_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(Y) after=CLEAN', Seen(), 'M_yx_err');
    end;

    local procedure DoM_yx_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        YA.Consistent(false);
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_yx_u()
    begin
        Initialize('ok');
        asserterror DoM_yx_u();
        Assert.AreEqual('log=in;out;ran;mark=INC(Y); end=Dialog/END after=CLEAN', Seen(), 'M_yx_u');
    end;

    local procedure DoM_yx_u()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        YA.Consistent(false);
        XA.Consistent(false);
        Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_xy_relx()
    begin
        Initialize('ok');
        asserterror DoM_xy_relx();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(Y) after=CLEAN', Seen(), 'M_xy_relx');
    end;

    local procedure DoM_xy_relx()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        YA.Consistent(false);
        XA.Consistent(true);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_xy_relx_err()
    begin
        Initialize('err');
        asserterror DoM_xy_relx_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(Y) after=CLEAN', Seen(), 'M_xy_relx_err');
    end;

    local procedure DoM_xy_relx_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        YA.Consistent(false);
        XA.Consistent(true);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_xy_relx_u()
    begin
        Initialize('ok');
        asserterror DoM_xy_relx_u();
        Assert.AreEqual('log=in;out;ran;mark=INC(Y); end=Dialog/END after=CLEAN', Seen(), 'M_xy_relx_u');
    end;

    local procedure DoM_xy_relx_u()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        YA.Consistent(false);
        XA.Consistent(true);
        Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_xy_rely()
    begin
        Initialize('ok');
        asserterror DoM_xy_rely();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_xy_rely');
    end;

    local procedure DoM_xy_rely()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        YA.Consistent(false);
        YA.Consistent(true);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_xy_rely_err()
    begin
        Initialize('err');
        asserterror DoM_xy_rely_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_xy_rely_err');
    end;

    local procedure DoM_xy_rely_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        YA.Consistent(false);
        YA.Consistent(true);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_xy_rely_u()
    begin
        Initialize('ok');
        asserterror DoM_xy_rely_u();
        Assert.AreEqual('log=in;out;ran;mark=INC(X); end=Dialog/END after=CLEAN', Seen(), 'M_xy_rely_u');
    end;

    local procedure DoM_xy_rely_u()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        YA.Consistent(false);
        YA.Consistent(true);
        Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_rel_same()
    begin
        Initialize('ok');
        asserterror DoM_rel_same();
        Assert.AreEqual('log=in;out;run=Yes;mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'M_rel_same');
    end;

    local procedure DoM_rel_same()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        XA.Consistent(true);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_rel_same_err()
    begin
        Initialize('err');
        asserterror DoM_rel_same_err();
        Assert.AreEqual('log=in;run=No;code=Dialog text=BOOM;mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'M_rel_same_err');
    end;

    local procedure DoM_rel_same_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        XA.Consistent(true);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    procedure RunOuter(CellNo: Integer)
    begin
        case CellNo of
            81:
                CellI_empty_nest();
        end;
    end;

    local procedure CellI_empty_nest()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner E");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
    end;

}

codeunit 99775 "GCM Tests 4"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Initialize(Mode: Text)
    var
        X: Record "GCM X";
        Y: Record "GCM Y";
        Z: Record "GCM Z";
        Log: Codeunit "GCM Log";
    begin
        X.Consistent(true);
        Y.Consistent(true);
        Z.Consistent(true);
        X.DeleteAll();
        Y.DeleteAll();
        Z.DeleteAll();
        X.Id := 1;
        X.Name := 'caller';
        X.Insert();
        Y.Id := 1;
        Y.Name := 'caller';
        Y.Insert();
        Z.Id := 1;
        Z.Name := 'caller';
        Z.Descr := 'd';
        Z.Insert();
        Commit();
        ClearLastError();
        Log.Reset(Mode);
    end;

    // Whether a Commit still finds a table marked inconsistent: CLEAN, or the text of the error Commit raises.
    local procedure MarkState() State: Text
    begin
        asserterror
        begin
            Commit();
            Error('CLEAN');
        end;
        State := GetLastErrorText();
        ClearLastError();
    end;

    // The whole observation of a cell: the log, the error that left the cell, and the mark state after that error.
    local procedure Seen(): Text
    var
        Log: Codeunit "GCM Log";
        Code: Text;
        Message: Text;
    begin
        Code := GetLastErrorCode();
        Message := GetLastErrorText();
        ClearLastError();
        exit(Short('log=' + Log.Get() + ' end=' + Code + '/' + Message + ' after=' + MarkState()));
    end;

    // INC(X) / INC(Y): exactly the whole inconsistency error text of GCM X / GCM Y; any other text stays as it is.
    local procedure Short(Value: Text): Text
    begin
        exit(Value.Replace(Inconsistent('GCM X'), 'INC(X)').Replace(Inconsistent('GCM Y'), 'INC(Y)'));
    end;

    local procedure Inconsistent(TableName: Text): Text
    begin
        exit('The transaction cannot be completed because it will cause inconsistencies in the ' + TableName + ' table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
    end;

    [Test]
    procedure M_rel_same_u()
    begin
        Initialize('ok');
        asserterror DoM_rel_same_u();
        Assert.AreEqual('log=in;out;ran;mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'M_rel_same_u');
    end;

    local procedure DoM_rel_same_u()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        XA.Consistent(true);
        Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_rel_other()
    begin
        Initialize('ok');
        asserterror DoM_rel_other();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_rel_other');
    end;

    local procedure DoM_rel_other()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        XB.Consistent(true);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_rel_other_err()
    begin
        Initialize('err');
        asserterror DoM_rel_other_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_rel_other_err');
    end;

    local procedure DoM_rel_other_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        XB.Consistent(true);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_rel_other_u()
    begin
        Initialize('ok');
        asserterror DoM_rel_other_u();
        Assert.AreEqual('log=in;out;ran;mark=INC(X); end=Dialog/END after=CLEAN', Seen(), 'M_rel_other_u');
    end;

    local procedure DoM_rel_other_u()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        XB.Consistent(true);
        Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_rel_again()
    begin
        Initialize('ok');
        asserterror DoM_rel_again();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_rel_again');
    end;

    local procedure DoM_rel_again()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        XB.Consistent(true);
        XC.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_rel_again_err()
    begin
        Initialize('err');
        asserterror DoM_rel_again_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_rel_again_err');
    end;

    local procedure DoM_rel_again_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        XB.Consistent(true);
        XC.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_rel_again_u()
    begin
        Initialize('ok');
        asserterror DoM_rel_again_u();
        Assert.AreEqual('log=in;out;ran;mark=INC(X); end=Dialog/END after=CLEAN', Seen(), 'M_rel_again_u');
    end;

    local procedure DoM_rel_again_u()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        XB.Consistent(true);
        XC.Consistent(false);
        Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_rel_again_a()
    begin
        Initialize('ok');
        asserterror DoM_rel_again_a();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_rel_again_a');
    end;

    local procedure DoM_rel_again_a()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        XB.Consistent(true);
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_rel_again_a_err()
    begin
        Initialize('err');
        asserterror DoM_rel_again_a_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_rel_again_a_err');
    end;

    local procedure DoM_rel_again_a_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        XB.Consistent(true);
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_rel_again_a_u()
    begin
        Initialize('ok');
        asserterror DoM_rel_again_a_u();
        Assert.AreEqual('log=in;out;ran;mark=INC(X); end=Dialog/END after=CLEAN', Seen(), 'M_rel_again_a_u');
    end;

    local procedure DoM_rel_again_a_u()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        XB.Consistent(true);
        XA.Consistent(false);
        Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_ff_rela()
    begin
        Initialize('ok');
        asserterror DoM_ff_rela();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_ff_rela');
    end;

    local procedure DoM_ff_rela()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        XB.Consistent(false);
        XA.Consistent(true);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_ff_rela_err()
    begin
        Initialize('err');
        asserterror DoM_ff_rela_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_ff_rela_err');
    end;

    local procedure DoM_ff_rela_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        XB.Consistent(false);
        XA.Consistent(true);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_ff_rela_u()
    begin
        Initialize('ok');
        asserterror DoM_ff_rela_u();
        Assert.AreEqual('log=in;out;ran;mark=INC(X); end=Dialog/END after=CLEAN', Seen(), 'M_ff_rela_u');
    end;

    local procedure DoM_ff_rela_u()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        XB.Consistent(false);
        XA.Consistent(true);
        Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_tmp()
    begin
        Initialize('ok');
        asserterror DoM_tmp();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_tmp');
    end;

    local procedure DoM_tmp()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        TX.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_tmp_err()
    begin
        Initialize('err');
        asserterror DoM_tmp_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_tmp_err');
    end;

    local procedure DoM_tmp_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        TX.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_tmp_u()
    begin
        Initialize('ok');
        asserterror DoM_tmp_u();
        Assert.AreEqual('log=in;out;ran;mark=INC(X); end=Dialog/END after=CLEAN', Seen(), 'M_tmp_u');
    end;

    local procedure DoM_tmp_u()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        TX.Consistent(false);
        Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_tmp_rel_same()
    begin
        Initialize('ok');
        asserterror DoM_tmp_rel_same();
        Assert.AreEqual('log=in;out;run=Yes;mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'M_tmp_rel_same');
    end;

    local procedure DoM_tmp_rel_same()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        TX.Consistent(false);
        TX.Consistent(true);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_tmp_rel_same_err()
    begin
        Initialize('err');
        asserterror DoM_tmp_rel_same_err();
        Assert.AreEqual('log=in;run=No;code=Dialog text=BOOM;mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'M_tmp_rel_same_err');
    end;

    local procedure DoM_tmp_rel_same_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        TX.Consistent(false);
        TX.Consistent(true);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_tmp_rel_same_u()
    begin
        Initialize('ok');
        asserterror DoM_tmp_rel_same_u();
        Assert.AreEqual('log=in;out;ran;mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'M_tmp_rel_same_u');
    end;

    local procedure DoM_tmp_rel_same_u()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        TX.Consistent(false);
        TX.Consistent(true);
        Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_tmp_rel_tmp()
    begin
        Initialize('ok');
        asserterror DoM_tmp_rel_tmp();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_tmp_rel_tmp');
    end;

    local procedure DoM_tmp_rel_tmp()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        TX.Consistent(false);
        TX2.Consistent(true);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_tmp_rel_tmp_err()
    begin
        Initialize('err');
        asserterror DoM_tmp_rel_tmp_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_tmp_rel_tmp_err');
    end;

    local procedure DoM_tmp_rel_tmp_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        TX.Consistent(false);
        TX2.Consistent(true);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_tmp_rel_tmp_u()
    begin
        Initialize('ok');
        asserterror DoM_tmp_rel_tmp_u();
        Assert.AreEqual('log=in;out;ran;mark=INC(X); end=Dialog/END after=CLEAN', Seen(), 'M_tmp_rel_tmp_u');
    end;

    local procedure DoM_tmp_rel_tmp_u()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        TX.Consistent(false);
        TX2.Consistent(true);
        Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_tmp_rel_db()
    begin
        Initialize('ok');
        asserterror DoM_tmp_rel_db();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_tmp_rel_db');
    end;

    local procedure DoM_tmp_rel_db()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        TX.Consistent(false);
        XA.Consistent(true);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_tmp_rel_db_err()
    begin
        Initialize('err');
        asserterror DoM_tmp_rel_db_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_tmp_rel_db_err');
    end;

    local procedure DoM_tmp_rel_db_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        TX.Consistent(false);
        XA.Consistent(true);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_tmp_rel_db_u()
    begin
        Initialize('ok');
        asserterror DoM_tmp_rel_db_u();
        Assert.AreEqual('log=in;out;ran;mark=INC(X); end=Dialog/END after=CLEAN', Seen(), 'M_tmp_rel_db_u');
    end;

    local procedure DoM_tmp_rel_db_u()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        TX.Consistent(false);
        XA.Consistent(true);
        Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_db_rel_tmp()
    begin
        Initialize('ok');
        asserterror DoM_db_rel_tmp();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_db_rel_tmp');
    end;

    local procedure DoM_db_rel_tmp()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        TX.Consistent(true);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_db_rel_tmp_err()
    begin
        Initialize('err');
        asserterror DoM_db_rel_tmp_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_db_rel_tmp_err');
    end;

    local procedure DoM_db_rel_tmp_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        TX.Consistent(true);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_db_rel_tmp_u()
    begin
        Initialize('ok');
        asserterror DoM_db_rel_tmp_u();
        Assert.AreEqual('log=in;out;ran;mark=INC(X); end=Dialog/END after=CLEAN', Seen(), 'M_db_rel_tmp_u');
    end;

    local procedure DoM_db_rel_tmp_u()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        TX.Consistent(true);
        Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_tmp_and_db()
    begin
        Initialize('ok');
        asserterror DoM_tmp_and_db();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_tmp_and_db');
    end;

    local procedure DoM_tmp_and_db()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        TX.Consistent(false);
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_tmp_and_db_err()
    begin
        Initialize('err');
        asserterror DoM_tmp_and_db_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_tmp_and_db_err');
    end;

    local procedure DoM_tmp_and_db_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        TX.Consistent(false);
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_tmp_and_db_u()
    begin
        Initialize('ok');
        asserterror DoM_tmp_and_db_u();
        Assert.AreEqual('log=in;out;ran;mark=INC(X); end=Dialog/END after=CLEAN', Seen(), 'M_tmp_and_db_u');
    end;

    local procedure DoM_tmp_and_db_u()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Log: Codeunit "GCM Log";
    begin
        TX.Consistent(false);
        XA.Consistent(false);
        Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_ff_varrec()
    begin
        Initialize('ok');
        asserterror DoM_ff_varrec();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_ff_varrec');
    end;

    local procedure DoM_ff_varrec()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Inner: Codeunit "GCM Inner Z";
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        XB.Consistent(false);
        ClearLastError();
        Ok := Inner.Run(Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_ff_nest()
    begin
        Initialize('ok');
        asserterror DoM_ff_nest();
        Assert.AreEqual('log=outer=No;ocode=DB:TableInConsistent otext=INC(X);omark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'M_ff_nest');
    end;

    local procedure DoM_ff_nest()
    var
        Log: Codeunit "GCM Log";
        Outer: Codeunit "GCM Outer";
        Ok: Boolean;
    begin
        Log.SetOuter(138);
        Ok := Outer.Run();
        Log.Add('outer=' + Format(Ok));
        if not Ok then
            Log.Add('ocode=' + GetLastErrorCode() + ' otext=' + GetLastErrorText());
        Log.Add('omark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_ff_tryused()
    begin
        Initialize('ok');
        asserterror DoM_ff_tryused();
        Assert.AreEqual('log=try=No;tcode=DB:TableInConsistent ttext=INC(X);mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'M_ff_tryused');
    end;

    [TryFunction]
    local procedure TryM_ff_tryused()
    var
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;

    local procedure DoM_ff_tryused()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        TryOk: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        XB.Consistent(false);
        ClearLastError();
        TryOk := TryM_ff_tryused();
        Log.Add('try=' + Format(TryOk));
        if not TryOk then
            Log.Add('tcode=' + GetLastErrorCode() + ' ttext=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_xy_varrec()
    begin
        Initialize('ok');
        asserterror DoM_xy_varrec();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_xy_varrec');
    end;

    local procedure DoM_xy_varrec()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Inner: Codeunit "GCM Inner Z";
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        YA.Consistent(false);
        ClearLastError();
        Ok := Inner.Run(Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    procedure RunOuter(CellNo: Integer)
    begin
        case CellNo of
            138:
                CellM_ff_nest();
        end;
    end;

    local procedure CellM_ff_nest()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        XB.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
    end;

}

codeunit 99776 "GCM Tests 5"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Initialize(Mode: Text)
    var
        X: Record "GCM X";
        Y: Record "GCM Y";
        Z: Record "GCM Z";
        Log: Codeunit "GCM Log";
    begin
        X.Consistent(true);
        Y.Consistent(true);
        Z.Consistent(true);
        X.DeleteAll();
        Y.DeleteAll();
        Z.DeleteAll();
        X.Id := 1;
        X.Name := 'caller';
        X.Insert();
        Y.Id := 1;
        Y.Name := 'caller';
        Y.Insert();
        Z.Id := 1;
        Z.Name := 'caller';
        Z.Descr := 'd';
        Z.Insert();
        Commit();
        ClearLastError();
        Log.Reset(Mode);
    end;

    // Whether a Commit still finds a table marked inconsistent: CLEAN, or the text of the error Commit raises.
    local procedure MarkState() State: Text
    begin
        asserterror
        begin
            Commit();
            Error('CLEAN');
        end;
        State := GetLastErrorText();
        ClearLastError();
    end;

    // The whole observation of a cell: the log, the error that left the cell, and the mark state after that error.
    local procedure Seen(): Text
    var
        Log: Codeunit "GCM Log";
        Code: Text;
        Message: Text;
    begin
        Code := GetLastErrorCode();
        Message := GetLastErrorText();
        ClearLastError();
        exit(Short('log=' + Log.Get() + ' end=' + Code + '/' + Message + ' after=' + MarkState()));
    end;

    // INC(X) / INC(Y): exactly the whole inconsistency error text of GCM X / GCM Y; any other text stays as it is.
    local procedure Short(Value: Text): Text
    begin
        exit(Value.Replace(Inconsistent('GCM X'), 'INC(X)').Replace(Inconsistent('GCM Y'), 'INC(Y)'));
    end;

    local procedure Inconsistent(TableName: Text): Text
    begin
        exit('The transaction cannot be completed because it will cause inconsistencies in the ' + TableName + ' table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
    end;

    [Test]
    procedure M_xy_nest()
    begin
        Initialize('ok');
        asserterror DoM_xy_nest();
        Assert.AreEqual('log=outer=No;ocode=DB:TableInConsistent otext=INC(X);omark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'M_xy_nest');
    end;

    local procedure DoM_xy_nest()
    var
        Log: Codeunit "GCM Log";
        Outer: Codeunit "GCM Outer";
        Ok: Boolean;
    begin
        Log.SetOuter(141);
        Ok := Outer.Run();
        Log.Add('outer=' + Format(Ok));
        if not Ok then
            Log.Add('ocode=' + GetLastErrorCode() + ' otext=' + GetLastErrorText());
        Log.Add('omark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_xy_tryused()
    begin
        Initialize('ok');
        asserterror DoM_xy_tryused();
        Assert.AreEqual('log=try=No;tcode=DB:TableInConsistent ttext=INC(X);mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'M_xy_tryused');
    end;

    [TryFunction]
    local procedure TryM_xy_tryused()
    var
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;

    local procedure DoM_xy_tryused()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        TryOk: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        YA.Consistent(false);
        ClearLastError();
        TryOk := TryM_xy_tryused();
        Log.Add('try=' + Format(TryOk));
        if not TryOk then
            Log.Add('tcode=' + GetLastErrorCode() + ' ttext=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_tmp_varrec()
    begin
        Initialize('ok');
        asserterror DoM_tmp_varrec();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_tmp_varrec');
    end;

    local procedure DoM_tmp_varrec()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Inner: Codeunit "GCM Inner Z";
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        TX.Consistent(false);
        ClearLastError();
        Ok := Inner.Run(Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_tmp_nest()
    begin
        Initialize('ok');
        asserterror DoM_tmp_nest();
        Assert.AreEqual('log=outer=No;ocode=DB:TableInConsistent otext=INC(X);omark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'M_tmp_nest');
    end;

    local procedure DoM_tmp_nest()
    var
        Log: Codeunit "GCM Log";
        Outer: Codeunit "GCM Outer";
        Ok: Boolean;
    begin
        Log.SetOuter(144);
        Ok := Outer.Run();
        Log.Add('outer=' + Format(Ok));
        if not Ok then
            Log.Add('ocode=' + GetLastErrorCode() + ' otext=' + GetLastErrorText());
        Log.Add('omark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_tmp_tryused()
    begin
        Initialize('ok');
        asserterror DoM_tmp_tryused();
        Assert.AreEqual('log=try=No;tcode=DB:TableInConsistent ttext=INC(X);mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'M_tmp_tryused');
    end;

    [TryFunction]
    local procedure TryM_tmp_tryused()
    var
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;

    local procedure DoM_tmp_tryused()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        TryOk: Boolean;
        Log: Codeunit "GCM Log";
    begin
        TX.Consistent(false);
        ClearLastError();
        TryOk := TryM_tmp_tryused();
        Log.Add('try=' + Format(TryOk));
        if not TryOk then
            Log.Add('tcode=' + GetLastErrorCode() + ' ttext=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_rel_other_varrec()
    begin
        Initialize('ok');
        asserterror DoM_rel_other_varrec();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_rel_other_varrec');
    end;

    local procedure DoM_rel_other_varrec()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Inner: Codeunit "GCM Inner Z";
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        XB.Consistent(true);
        ClearLastError();
        Ok := Inner.Run(Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_rel_other_nest()
    begin
        Initialize('ok');
        asserterror DoM_rel_other_nest();
        Assert.AreEqual('log=outer=No;ocode=DB:TableInConsistent otext=INC(X);omark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'M_rel_other_nest');
    end;

    local procedure DoM_rel_other_nest()
    var
        Log: Codeunit "GCM Log";
        Outer: Codeunit "GCM Outer";
        Ok: Boolean;
    begin
        Log.SetOuter(147);
        Ok := Outer.Run();
        Log.Add('outer=' + Format(Ok));
        if not Ok then
            Log.Add('ocode=' + GetLastErrorCode() + ' otext=' + GetLastErrorText());
        Log.Add('omark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_rel_other_tryused()
    begin
        Initialize('ok');
        asserterror DoM_rel_other_tryused();
        Assert.AreEqual('log=try=No;tcode=DB:TableInConsistent ttext=INC(X);mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'M_rel_other_tryused');
    end;

    [TryFunction]
    local procedure TryM_rel_other_tryused()
    var
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;

    local procedure DoM_rel_other_tryused()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        TryOk: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        XB.Consistent(true);
        ClearLastError();
        TryOk := TryM_rel_other_tryused();
        Log.Add('try=' + Format(TryOk));
        if not TryOk then
            Log.Add('tcode=' + GetLastErrorCode() + ' ttext=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_tmp_rel_db_varrec()
    begin
        Initialize('ok');
        asserterror DoM_tmp_rel_db_varrec();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'M_tmp_rel_db_varrec');
    end;

    local procedure DoM_tmp_rel_db_varrec()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Inner: Codeunit "GCM Inner Z";
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        TX.Consistent(false);
        XA.Consistent(true);
        ClearLastError();
        Ok := Inner.Run(Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_tmp_rel_db_nest()
    begin
        Initialize('ok');
        asserterror DoM_tmp_rel_db_nest();
        Assert.AreEqual('log=outer=No;ocode=DB:TableInConsistent otext=INC(X);omark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'M_tmp_rel_db_nest');
    end;

    local procedure DoM_tmp_rel_db_nest()
    var
        Log: Codeunit "GCM Log";
        Outer: Codeunit "GCM Outer";
        Ok: Boolean;
    begin
        Log.SetOuter(150);
        Ok := Outer.Run();
        Log.Add('outer=' + Format(Ok));
        if not Ok then
            Log.Add('ocode=' + GetLastErrorCode() + ' otext=' + GetLastErrorText());
        Log.Add('omark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure M_tmp_rel_db_tryused()
    begin
        Initialize('ok');
        asserterror DoM_tmp_rel_db_tryused();
        Assert.AreEqual('log=try=No;tcode=DB:TableInConsistent ttext=INC(X);mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'M_tmp_rel_db_tryused');
    end;

    [TryFunction]
    local procedure TryM_tmp_rel_db_tryused()
    var
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
    end;

    local procedure DoM_tmp_rel_db_tryused()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        TryOk: Boolean;
        Log: Codeunit "GCM Log";
    begin
        TX.Consistent(false);
        XA.Consistent(true);
        ClearLastError();
        TryOk := TryM_tmp_rel_db_tryused();
        Log.Add('try=' + Format(TryOk));
        if not TryOk then
            Log.Add('tcode=' + GetLastErrorCode() + ' ttext=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure A_unmarked_row()
    begin
        Initialize('ok');
        asserterror DoA_unmarked_row();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'A_unmarked_row');
    end;

    local procedure DoA_unmarked_row()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure A_marked_row()
    begin
        Initialize('ok');
        asserterror DoA_marked_row();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'A_marked_row');
    end;

    local procedure DoA_marked_row()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        X: Record "GCM X";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        X.Get(1);
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner X", X);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure A_temp()
    begin
        Initialize('ok');
        asserterror DoA_temp();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'A_temp');
    end;

    local procedure DoA_temp()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Id := 5;
        Z.Name := 'temp';
        Z.Insert();
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure A_norow()
    begin
        Initialize('ok');
        asserterror DoA_norow();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'A_norow');
    end;

    local procedure DoA_norow()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure A_unmarked_row_nomark()
    begin
        Initialize('ok');
        asserterror DoA_unmarked_row_nomark();
        Assert.AreEqual('log=in;out;run=Yes;mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'A_unmarked_row_nomark');
    end;

    local procedure DoA_unmarked_row_nomark()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure A_marked_row_nomark()
    begin
        Initialize('ok');
        asserterror DoA_marked_row_nomark();
        Assert.AreEqual('log=in;out;run=Yes;mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'A_marked_row_nomark');
    end;

    local procedure DoA_marked_row_nomark()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        X: Record "GCM X";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        X.Get(1);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner X", X);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure A_temp_nomark()
    begin
        Initialize('ok');
        asserterror DoA_temp_nomark();
        Assert.AreEqual('log=in;out;run=Yes;mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'A_temp_nomark');
    end;

    local procedure DoA_temp_nomark()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Id := 5;
        Z.Name := 'temp';
        Z.Insert();
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure A_norow_nomark()
    begin
        Initialize('ok');
        asserterror DoA_norow_nomark();
        Assert.AreEqual('log=in;out;run=Yes;mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'A_norow_nomark');
    end;

    local procedure DoA_norow_nomark()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure A_marked_row_err()
    begin
        Initialize('err');
        asserterror DoA_marked_row_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'A_marked_row_err');
    end;

    local procedure DoA_marked_row_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        X: Record "GCM X";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        X.Get(1);
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner X", X);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure A_marked_row_err_ff()
    begin
        Initialize('err');
        asserterror DoA_marked_row_err_ff();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'A_marked_row_err_ff');
    end;

    local procedure DoA_marked_row_err_ff()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        X: Record "GCM X";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        X.Get(1);
        XA.Consistent(false);
        XB.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner X", X);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure A_marked_row_err_xy()
    begin
        Initialize('err');
        asserterror DoA_marked_row_err_xy();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'A_marked_row_err_xy');
    end;

    local procedure DoA_marked_row_err_xy()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        X: Record "GCM X";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        X.Get(1);
        XA.Consistent(false);
        YA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner X", X);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure A_marked_varrec()
    begin
        Initialize('ok');
        asserterror DoA_marked_varrec();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'A_marked_varrec');
    end;

    local procedure DoA_marked_varrec()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Inner: Codeunit "GCM Inner X";
        X: Record "GCM X";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        X.Get(1);
        XA.Consistent(false);
        ClearLastError();
        Ok := Inner.Run(X);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure A_marked_row_tmpmark()
    begin
        Initialize('ok');
        asserterror DoA_marked_row_tmpmark();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'A_marked_row_tmpmark');
    end;

    local procedure DoA_marked_row_tmpmark()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        X: Record "GCM X";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        X.Get(1);
        TX.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner X", X);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure A_marked_row_u()
    begin
        Initialize('ok');
        asserterror DoA_marked_row_u();
        Assert.AreEqual('log=in;out;ran;mark=INC(X); end=Dialog/END after=CLEAN', Seen(), 'A_marked_row_u');
    end;

    local procedure DoA_marked_row_u()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        X: Record "GCM X";
        Log: Codeunit "GCM Log";
    begin
        X.Get(1);
        XA.Consistent(false);
        Codeunit.Run(Codeunit::"GCM Inner X", X);
        Log.Add('ran');
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure A_marked_temp()
    begin
        Initialize('ok');
        asserterror DoA_marked_temp();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'A_marked_temp');
    end;

    local procedure DoA_marked_temp()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        X: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        X.Id := 5;
        X.Name := 'temp';
        X.Insert();
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner X", X);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure A_curkey()
    begin
        Initialize('ok');
        asserterror DoA_curkey();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'A_curkey');
    end;

    local procedure DoA_curkey()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.SetCurrentKey(Name);
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure A_descending()
    begin
        Initialize('ok');
        asserterror DoA_descending();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'A_descending');
    end;

    local procedure DoA_descending()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.Ascending(false);
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure A_recordref_variant()
    begin
        Initialize('ok');
        asserterror DoA_recordref_variant();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'A_recordref_variant');
    end;

    local procedure DoA_recordref_variant()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        RRef: RecordRef;
        V: Variant;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        RRef.GetTable(Z);
        V := RRef;
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", V);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure A_record_variant()
    begin
        Initialize('ok');
        asserterror DoA_record_variant();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'A_record_variant');
    end;

    local procedure DoA_record_variant()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        RRef: RecordRef;
        V: Variant;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        V := Z;
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", V);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure A_mark()
    begin
        Initialize('ok');
        asserterror DoA_mark();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'A_mark');
    end;

    local procedure DoA_mark()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.Mark(true);
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure A_markedonly()
    begin
        Initialize('ok');
        asserterror DoA_markedonly();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'A_markedonly');
    end;

    local procedure DoA_markedonly()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.Mark(true);
        Z.MarkedOnly(true);
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure A_markedonly_nomarks()
    begin
        Initialize('ok');
        asserterror DoA_markedonly_nomarks();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'A_markedonly_nomarks');
    end;

    local procedure DoA_markedonly_nomarks()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.MarkedOnly(true);
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_key()
    begin
        Initialize('ok');
        asserterror DoF_key();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_key');
    end;

    local procedure DoF_key()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.SetRange(Id, 1);
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_key_err()
    begin
        Initialize('err');
        asserterror DoF_key_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_key_err');
    end;

    local procedure DoF_key_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.SetRange(Id, 1);
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    procedure RunOuter(CellNo: Integer)
    begin
        case CellNo of
            141:
                CellM_xy_nest();
            144:
                CellM_tmp_nest();
            147:
                CellM_rel_other_nest();
            150:
                CellM_tmp_rel_db_nest();
        end;
    end;

    local procedure CellM_xy_nest()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        YA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
    end;

    local procedure CellM_tmp_nest()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        TX.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
    end;

    local procedure CellM_rel_other_nest()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        XA.Consistent(false);
        XB.Consistent(true);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
    end;

    local procedure CellM_tmp_rel_db_nest()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        TX.Consistent(false);
        XA.Consistent(true);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner N");
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
    end;

}

codeunit 99777 "GCM Tests 6"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Initialize(Mode: Text)
    var
        X: Record "GCM X";
        Y: Record "GCM Y";
        Z: Record "GCM Z";
        Log: Codeunit "GCM Log";
    begin
        X.Consistent(true);
        Y.Consistent(true);
        Z.Consistent(true);
        X.DeleteAll();
        Y.DeleteAll();
        Z.DeleteAll();
        X.Id := 1;
        X.Name := 'caller';
        X.Insert();
        Y.Id := 1;
        Y.Name := 'caller';
        Y.Insert();
        Z.Id := 1;
        Z.Name := 'caller';
        Z.Descr := 'd';
        Z.Insert();
        Commit();
        ClearLastError();
        Log.Reset(Mode);
    end;

    // Whether a Commit still finds a table marked inconsistent: CLEAN, or the text of the error Commit raises.
    local procedure MarkState() State: Text
    begin
        asserterror
        begin
            Commit();
            Error('CLEAN');
        end;
        State := GetLastErrorText();
        ClearLastError();
    end;

    // The whole observation of a cell: the log, the error that left the cell, and the mark state after that error.
    local procedure Seen(): Text
    var
        Log: Codeunit "GCM Log";
        Code: Text;
        Message: Text;
    begin
        Code := GetLastErrorCode();
        Message := GetLastErrorText();
        ClearLastError();
        exit(Short('log=' + Log.Get() + ' end=' + Code + '/' + Message + ' after=' + MarkState()));
    end;

    // INC(X) / INC(Y): exactly the whole inconsistency error text of GCM X / GCM Y; any other text stays as it is.
    local procedure Short(Value: Text): Text
    begin
        exit(Value.Replace(Inconsistent('GCM X'), 'INC(X)').Replace(Inconsistent('GCM Y'), 'INC(Y)'));
    end;

    local procedure Inconsistent(TableName: Text): Text
    begin
        exit('The transaction cannot be completed because it will cause inconsistencies in the ' + TableName + ' table. Check where and how the CONSISTENT function is used in the transaction to find the reason for the error.\\Contact your system administrator.\\Tables can be marked as inconsistent during comprehensive tasks, such as posting. This prevents data from being updated incorrectly.');
    end;

    [Test]
    procedure F_name()
    begin
        Initialize('ok');
        asserterror DoF_name();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_name');
    end;

    local procedure DoF_name()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.SetRange(Name, 'caller');
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_name_err()
    begin
        Initialize('err');
        asserterror DoF_name_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_name_err');
    end;

    local procedure DoF_name_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.SetRange(Name, 'caller');
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_key_name()
    begin
        Initialize('ok');
        asserterror DoF_key_name();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_key_name');
    end;

    local procedure DoF_key_name()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.SetRange(Id, 1);
        Z.SetRange(Name, 'caller');
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_key_name_err()
    begin
        Initialize('err');
        asserterror DoF_key_name_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_key_name_err');
    end;

    local procedure DoF_key_name_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.SetRange(Id, 1);
        Z.SetRange(Name, 'caller');
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_name_key()
    begin
        Initialize('ok');
        asserterror DoF_name_key();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_name_key');
    end;

    local procedure DoF_name_key()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.SetRange(Name, 'caller');
        Z.SetRange(Id, 1);
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_name_key_err()
    begin
        Initialize('err');
        asserterror DoF_name_key_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_name_key_err');
    end;

    local procedure DoF_name_key_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.SetRange(Name, 'caller');
        Z.SetRange(Id, 1);
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_key_name_key()
    begin
        Initialize('ok');
        asserterror DoF_key_name_key();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_key_name_key');
    end;

    local procedure DoF_key_name_key()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.SetRange(Id, 1);
        Z.SetRange(Name, 'caller');
        Z.SetRange(Id, 1);
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_key_name_key_err()
    begin
        Initialize('err');
        asserterror DoF_key_name_key_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_key_name_key_err');
    end;

    local procedure DoF_key_name_key_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.SetRange(Id, 1);
        Z.SetRange(Name, 'caller');
        Z.SetRange(Id, 1);
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_key_name_descr()
    begin
        Initialize('ok');
        asserterror DoF_key_name_descr();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_key_name_descr');
    end;

    local procedure DoF_key_name_descr()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.SetRange(Id, 1);
        Z.SetRange(Name, 'caller');
        Z.SetRange(Descr, 'd');
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_key_name_descr_err()
    begin
        Initialize('err');
        asserterror DoF_key_name_descr_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_key_name_descr_err');
    end;

    local procedure DoF_key_name_descr_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.SetRange(Id, 1);
        Z.SetRange(Name, 'caller');
        Z.SetRange(Descr, 'd');
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_descr_name_key()
    begin
        Initialize('ok');
        asserterror DoF_descr_name_key();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_descr_name_key');
    end;

    local procedure DoF_descr_name_key()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.SetRange(Descr, 'd');
        Z.SetRange(Name, 'caller');
        Z.SetRange(Id, 1);
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_descr_name_key_err()
    begin
        Initialize('err');
        asserterror DoF_descr_name_key_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_descr_name_key_err');
    end;

    local procedure DoF_descr_name_key_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.SetRange(Descr, 'd');
        Z.SetRange(Name, 'caller');
        Z.SetRange(Id, 1);
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_name_descr()
    begin
        Initialize('ok');
        asserterror DoF_name_descr();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_name_descr');
    end;

    local procedure DoF_name_descr()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.SetRange(Name, 'caller');
        Z.SetRange(Descr, 'd');
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_name_descr_err()
    begin
        Initialize('err');
        asserterror DoF_name_descr_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_name_descr_err');
    end;

    local procedure DoF_name_descr_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.SetRange(Name, 'caller');
        Z.SetRange(Descr, 'd');
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_descr_name()
    begin
        Initialize('ok');
        asserterror DoF_descr_name();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_descr_name');
    end;

    local procedure DoF_descr_name()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.SetRange(Descr, 'd');
        Z.SetRange(Name, 'caller');
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_descr_name_err()
    begin
        Initialize('err');
        asserterror DoF_descr_name_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_descr_name_err');
    end;

    local procedure DoF_descr_name_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.SetRange(Descr, 'd');
        Z.SetRange(Name, 'caller');
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_setfilter_range()
    begin
        Initialize('ok');
        asserterror DoF_setfilter_range();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_setfilter_range');
    end;

    local procedure DoF_setfilter_range()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.SetFilter(Id, '0..5');
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_setfilter_range_err()
    begin
        Initialize('err');
        asserterror DoF_setfilter_range_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_setfilter_range_err');
    end;

    local procedure DoF_setfilter_range_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.SetFilter(Id, '0..5');
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_setrange_range()
    begin
        Initialize('ok');
        asserterror DoF_setrange_range();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_setrange_range');
    end;

    local procedure DoF_setrange_range()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.SetRange(Id, 0, 5);
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_setrange_range_err()
    begin
        Initialize('err');
        asserterror DoF_setrange_range_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_setrange_range_err');
    end;

    local procedure DoF_setrange_range_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.SetRange(Id, 0, 5);
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_setfilter_name()
    begin
        Initialize('ok');
        asserterror DoF_setfilter_name();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_setfilter_name');
    end;

    local procedure DoF_setfilter_name()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.SetFilter(Name, 'call*|zzz');
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_setfilter_name_err()
    begin
        Initialize('err');
        asserterror DoF_setfilter_name_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_setfilter_name_err');
    end;

    local procedure DoF_setfilter_name_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.SetFilter(Name, 'call*|zzz');
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_range_and_name()
    begin
        Initialize('ok');
        asserterror DoF_range_and_name();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_range_and_name');
    end;

    local procedure DoF_range_and_name()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.SetRange(Id, 0, 5);
        Z.SetRange(Name, 'caller');
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_range_and_name_err()
    begin
        Initialize('err');
        asserterror DoF_range_and_name_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_range_and_name_err');
    end;

    local procedure DoF_range_and_name_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.SetRange(Id, 0, 5);
        Z.SetRange(Name, 'caller');
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_g2()
    begin
        Initialize('ok');
        asserterror DoF_g2();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_g2');
    end;

    local procedure DoF_g2()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.FilterGroup(2);
        Z.SetRange(Name, 'caller');
        Z.FilterGroup(0);
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_g2_err()
    begin
        Initialize('err');
        asserterror DoF_g2_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_g2_err');
    end;

    local procedure DoF_g2_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.FilterGroup(2);
        Z.SetRange(Name, 'caller');
        Z.FilterGroup(0);
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_g2_left()
    begin
        Initialize('ok');
        asserterror DoF_g2_left();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_g2_left');
    end;

    local procedure DoF_g2_left()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.FilterGroup(2);
        Z.SetRange(Name, 'caller');
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_g2_left_err()
    begin
        Initialize('err');
        asserterror DoF_g2_left_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_g2_left_err');
    end;

    local procedure DoF_g2_left_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.FilterGroup(2);
        Z.SetRange(Name, 'caller');
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_g2_and_key()
    begin
        Initialize('ok');
        asserterror DoF_g2_and_key();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_g2_and_key');
    end;

    local procedure DoF_g2_and_key()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.FilterGroup(2);
        Z.SetRange(Name, 'caller');
        Z.FilterGroup(0);
        Z.SetRange(Id, 1);
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_g2_and_key_err()
    begin
        Initialize('err');
        asserterror DoF_g2_and_key_err();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_g2_and_key_err');
    end;

    local procedure DoF_g2_and_key_err()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.FilterGroup(2);
        Z.SetRange(Name, 'caller');
        Z.FilterGroup(0);
        Z.SetRange(Id, 1);
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_name_key_norow()
    begin
        Initialize('ok');
        asserterror DoF_name_key_norow();
        Assert.AreEqual('log= end=DB:TableInConsistent/INC(X) after=CLEAN', Seen(), 'F_name_key_norow');
    end;

    local procedure DoF_name_key_norow()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.SetRange(Name, 'caller');
        Z.SetRange(Id, 1);
        XA.Consistent(false);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_key_name_nomark()
    begin
        Initialize('ok');
        asserterror DoF_key_name_nomark();
        Assert.AreEqual('log=in;out;run=Yes;mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'F_key_name_nomark');
    end;

    local procedure DoF_key_name_nomark()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.SetRange(Id, 1);
        Z.SetRange(Name, 'caller');
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

    [Test]
    procedure F_name_key_nomark()
    begin
        Initialize('ok');
        asserterror DoF_name_key_nomark();
        Assert.AreEqual('log=in;out;run=Yes;mark=CLEAN; end=Dialog/END after=CLEAN', Seen(), 'F_name_key_nomark');
    end;

    local procedure DoF_name_key_nomark()
    var
        XA: Record "GCM X";
        XB: Record "GCM X";
        XC: Record "GCM X";
        YA: Record "GCM Y";
        TX: Record "GCM X" temporary;
        TX2: Record "GCM X" temporary;
        Z: Record "GCM Z";
        Ok: Boolean;
        Log: Codeunit "GCM Log";
    begin
        Z.Get(1);
        Z.SetRange(Name, 'caller');
        Z.SetRange(Id, 1);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"GCM Inner Z", Z);
        Log.Add('run=' + Format(Ok));
        if not Ok then
            Log.Add('code=' + GetLastErrorCode() + ' text=' + GetLastErrorText());
        Log.Add('mark=' + MarkState());
        Error('END');
    end;

}
