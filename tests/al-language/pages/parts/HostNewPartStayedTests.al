// New() called again, or after other steps, on a host with a linked list part. Hosts H1, H2, H3; where a test calls
// Initialize(true), H1 has one line. Every test opens the host with OpenEdit; New() itself runs no part trigger.
// Each Check reads the part triggers logged since the last one, and the stored rows as "hosts|host/line/text".
// Not measured: BC 27.5 and 29.0, OpenView and OpenNew for these sequences, part triggers other than the three groups.
codeunit 76141 "HNS Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "HNS Log";

    [Test]
    procedure Doc_Find_ActionNewKey_AsksFindForEarlierLine()
    var
        P: TestPage "HNS DO FN";
    begin
        Initialize(true);
        P.OpenEdit();
        Check('open', 'F=><=Yes:H1/10000/x=/0;', 'H1,H2,H3,|H1/10000,');
        P.New();
        Check('N', '', 'H1,H2,H3,|H1/10000,');
        P.Look.Invoke();
        Check('HA', 'F=><=No:H1/10000/x=H1/10000;' + 'N:/0/x=H1/10000;' + 'N:/0/x=/0;' + 'N:/0/x=H1/10000;' + HostAct(''), 'H1,H2,H3,|H1/10000,');
        P.New();
        Check('N', '', 'H1,H2,H3,|H1/10000,');
        P.NoCtl.SetValue('D1');
        Check('K:D1', 'F=><=No:/0/x=/0;' + 'N:/0/x=H1/10000;' + 'N:/0/x=/0;' + 'N:/0/x=H1/10000;' + 'F=><=No:/0/x=/0;' + 'N:/0/x=H1/10000;' + 'N:/0/x=/0;' + 'N:/0/x=H1/10000;', 'H1,H2,H3,|H1/10000,');
        P.Lines.DumpAct.Invoke();
        Check('PA', 'F=><=No:/0/x=/0;' + 'N:D1/0/x=H1/10000;' + 'N:D1/0/x=/0;' + 'N:D1/0/x=H1/10000;' + Act('D1/0') + 'F=>=No:D1/0/x=D1/0;' + 'F=><=No:D1/0/x=D1/0;' + 'N:D1/0/x=H1/10000;' + 'N:D1/0/x=/0;' + 'N:D1/0/x=H1/10000;', 'D1,H1,H2,H3,|H1/10000,');
        P.Look.Invoke();
        Check('HA', HostAct('D1') + 'F=>=No:D1/0/x=D1/0;' + 'F=><=No:D1/0/x=D1/0;' + 'N:D1/0/x=H1/10000;' + 'N:D1/0/x=/0;' + 'N:D1/0/x=H1/10000;', 'D1,H1,H2,H3,|H1/10000,');
        P.Lines.DumpAct.Invoke();
        Check('PA', Act('D1/0') + 'F=>=No:D1/0/x=D1/0;' + 'F=><=No:D1/0/x=D1/0;' + 'N:D1/0/x=H1/10000;' + 'N:D1/0/x=/0;' + 'N:D1/0/x=H1/10000;', 'D1,H1,H2,H3,|H1/10000,');
        Assert.AreEqual('D1', P.NoCtl.Value(), 'host key');
        Check('no', '', 'D1,H1,H2,H3,|H1/10000,');
        P.Close();
        Check('close', '', 'D1,H1,H2,H3,|H1/10000,');
        Cleanup();
    end;

    [Test]
    procedure Doc_Find_StoredNewKey_AsksFindForEarlierLine()
    var
        P: TestPage "HNS DO FN";
    begin
        Initialize(true);
        P.OpenEdit();
        Check('open', 'F=><=Yes:H1/10000/x=/0;', 'H1,H2,H3,|H1/10000,');
        P.New();
        Check('N', '', 'H1,H2,H3,|H1/10000,');
        P.NoCtl.SetValue('D0');
        Check('K:D0', 'F=><=No:H1/10000/x=H1/10000;' + 'N:/0/x=H1/10000;' + 'N:/0/x=/0;' + 'N:/0/x=H1/10000;' + 'F=><=No:/0/x=/0;' + 'N:/0/x=H1/10000;' + 'N:/0/x=/0;' + 'N:/0/x=H1/10000;', 'H1,H2,H3,|H1/10000,');
        P.New();
        Check('N', '', 'D0,H1,H2,H3,|H1/10000,');
        P.NoCtl.SetValue('D1');
        Check('K:D1', 'F=><=No:/0/x=/0;' + 'N:/0/x=H1/10000;' + 'N:/0/x=/0;' + 'N:/0/x=H1/10000;' + 'F=><=No:/0/x=/0;' + 'N:/0/x=H1/10000;' + 'N:/0/x=/0;' + 'N:/0/x=H1/10000;', 'D0,H1,H2,H3,|H1/10000,');
        P.Lines.DumpAct.Invoke();
        Check('PA', 'F=><=No:/0/x=/0;' + 'N:D1/0/x=H1/10000;' + 'N:D1/0/x=/0;' + 'N:D1/0/x=H1/10000;' + Act('D1/0') + 'F=>=No:D1/0/x=D1/0;' + 'F=><=No:D1/0/x=D1/0;' + 'N:D1/0/x=H1/10000;' + 'N:D1/0/x=/0;' + 'N:D1/0/x=H1/10000;', 'D0,D1,H1,H2,H3,|H1/10000,');
        P.Look.Invoke();
        Check('HA', HostAct('D1') + 'F=>=No:D1/0/x=D1/0;' + 'F=><=No:D1/0/x=D1/0;' + 'N:D1/0/x=H1/10000;' + 'N:D1/0/x=/0;' + 'N:D1/0/x=H1/10000;', 'D0,D1,H1,H2,H3,|H1/10000,');
        Assert.AreEqual('D1', P.NoCtl.Value(), 'host key');
        Check('no', '', 'D0,D1,H1,H2,H3,|H1/10000,');
        P.Close();
        Check('close', '', 'D0,D1,H1,H2,H3,|H1/10000,');
        Cleanup();
    end;

    [Test]
    procedure Doc_Curr_NewStaysOnFailedInsert()
    var
        P: TestPage "HNS DO CU";
    begin
        Initialize(false);
        P.OpenEdit();
        Check('open', Times(3, Curr('H1/0')), 'H1,H2,H3,|');
        P.New();
        Check('N', '', 'H1,H2,H3,|');
        P.NoCtl.SetValue('H3');
        Check('K:H3', Times(6, Curr('/0')), 'H1,H2,H3,|');
        P.New();
        Check('N', '', 'H1,H2,H3,|');
        P.NoCtl.SetValue('D1');
        Check('K:D1', Times(4, Curr('/0')), 'H1,H2,H3,|');
        P.Lines.DumpAct.Invoke();
        Check('PA', Times(3, Curr('D1/0')) + Act('D1/0') + Times(3, Curr('D1/0')), 'D1,H1,H2,H3,|');
        P.Look.Invoke();
        Check('HA', HostAct('D1') + Times(3, Curr('D1/0')), 'D1,H1,H2,H3,|');
        Assert.AreEqual('D1', P.NoCtl.Value(), 'host key');
        Check('no', '', 'D1,H1,H2,H3,|');
        P.Close();
        Check('close', '', 'D1,H1,H2,H3,|');
        Cleanup();
    end;

    [Test]
    procedure Doc_Curr_GoToKeyMissThenNew()
    var
        P: TestPage "HNS DO CU";
    begin
        Initialize(false);
        P.OpenEdit();
        Check('open', Times(3, Curr('H1/0')), 'H1,H2,H3,|');
        if P.GoToKey('ZZ') then;
        Check('G:ZZ', Times(3, Curr('H2/0')) + Times(3, Curr('H3/0')) + Times(3, Curr('H1/0')), 'H1,H2,H3,|');
        P.New();
        Check('N', '', 'H1,H2,H3,|');
        P.NoCtl.SetValue('D1');
        Check('K:D1', Times(6, Curr('/0')), 'H1,H2,H3,|');
        P.Lines.DumpAct.Invoke();
        Check('PA', Times(3, Curr('D1/0')) + Act('D1/0') + Times(3, Curr('D1/0')), 'D1,H1,H2,H3,|');
        P.Look.Invoke();
        Check('HA', HostAct('D1') + Times(3, Curr('D1/0')), 'D1,H1,H2,H3,|');
        P.Lines.DumpAct.Invoke();
        Check('PA', Act('D1/0') + Times(3, Curr('D1/0')), 'D1,H1,H2,H3,|');
        Assert.AreEqual('D1', P.NoCtl.Value(), 'host key');
        Check('no', '', 'D1,H1,H2,H3,|');
        P.Close();
        Check('close', '', 'D1,H1,H2,H3,|');
        Cleanup();
    end;

    [Test]
    procedure List_Curr_ActionNewKey()
    var
        P: TestPage "HNS LI CU";
    begin
        Initialize(false);
        P.OpenEdit();
        Check('open', Times(3, Curr('H1/0')), 'H1,H2,H3,|');
        P.New();
        Check('N', '', 'H1,H2,H3,|');
        P.Look.Invoke();
        Check('HA', Times(3, Curr('/0')) + HostAct('') + Times(3, Curr('/0')), 'H1,H2,H3,|');
        P.New();
        Check('N', '', 'H1,H2,H3,|');
        P.NoCtl.SetValue('D1');
        Check('K:D1', Times(6, Curr('/0')), 'H1,H2,H3,|');
        P.Lines.DumpAct.Invoke();
        Check('PA', Times(3, Curr('D1/0')) + Act('D1/0') + Times(3, Curr('D1/0')), 'D1,H1,H2,H3,|');
        P.Look.Invoke();
        Check('HA', HostAct('D1') + Times(3, Curr('D1/0')), 'D1,H1,H2,H3,|');
        P.Lines.DumpAct.Invoke();
        Check('PA', Act('D1/0') + Times(3, Curr('D1/0')), 'D1,H1,H2,H3,|');
        Assert.AreEqual('D1', P.NoCtl.Value(), 'host key');
        Check('no', '', 'D1,H1,H2,H3,|');
        P.Close();
        Check('close', '', 'D1,H1,H2,H3,|');
        Cleanup();
    end;

    [Test]
    procedure DocDelayed_Curr_NewKeyTwice()
    var
        P: TestPage "HNS DO CU Delayed";
    begin
        Initialize(false);
        P.OpenEdit();
        Check('open', Times(3, Curr('H1/0')), 'H1,H2,H3,|');
        P.New();
        Check('N', '', 'H1,H2,H3,|');
        P.NoCtl.SetValue('D0');
        Check('K:D0', Times(3, Curr('/0')) + Times(3, Curr('D0/0')), 'H1,H2,H3,|');
        P.New();
        Check('N', '', 'D0,H1,H2,H3,|');
        P.NoCtl.SetValue('D1');
        Check('K:D1', Times(3, Curr('/0')) + Times(3, Curr('D1/0')), 'D0,H1,H2,H3,|');
        P.Lines.DumpAct.Invoke();
        Check('PA', Act('D1/0') + Times(3, Curr('D1/0')), 'D0,D1,H1,H2,H3,|');
        P.Look.Invoke();
        Check('HA', HostAct('D1') + Times(3, Curr('D1/0')), 'D0,D1,H1,H2,H3,|');
        Assert.AreEqual('D1', P.NoCtl.Value(), 'host key');
        Check('no', '', 'D0,D1,H1,H2,H3,|');
        P.Close();
        Check('close', '', 'D0,D1,H1,H2,H3,|');
        Cleanup();
    end;

    [Test]
    procedure Doc_Curr_SecondNewAfterPartAction()
    var
        P: TestPage "HNS DO CU";
    begin
        Initialize(false);
        P.OpenEdit();
        if P.GoToKey('H2') then;
        Check('open', Times(3, Curr('H1/0')) + Times(3, Curr('H2/0')), 'H1,H2,H3,|');
        P.New();
        Check('new', '', 'H1,H2,H3,|');
        P.NoCtl.SetValue('H25');
        Check('typed', Times(6, Curr('/0')), 'H1,H2,H3,|');
        P.Lines.DumpAct.Invoke();
        Check('PA', Times(3, Curr('H25/0')) + Act('H25/0') + Times(3, Curr('H25/0')), 'H1,H2,H25,H3,|');
        P.New();
        Check('new2', '', 'H1,H2,H25,H3,|');
        P.NoCtl.SetValue('H26');
        Check('typed2', Times(6, Curr('/0')), 'H1,H2,H25,H3,|');
        P.Lines.DumpAct.Invoke();
        Check('PA2', Times(3, Curr('H26/0')) + Act('H26/0') + Times(3, Curr('H26/0')), 'H1,H2,H25,H26,H3,|');
        Assert.AreEqual('', P.Lines.DescrCtl.Value(), 'line text');
        Check('d', '', 'H1,H2,H25,H26,H3,|');
        Assert.AreEqual('H26', P.NoCtl.Value(), 'host key');
        Check('hno', '', 'H1,H2,H25,H26,H3,|');
        P.Close();
        Check('close', '', 'H1,H2,H25,H26,H3,|');
        Cleanup();
    end;

    [Test]
    procedure Doc_Curr_NewTwiceThenKey()
    var
        P: TestPage "HNS DO CU";
    begin
        Initialize(false);
        P.OpenEdit();
        if P.GoToKey('H2') then;
        Check('open', Times(3, Curr('H1/0')) + Times(3, Curr('H2/0')), 'H1,H2,H3,|');
        P.New();
        Check('new', '', 'H1,H2,H3,|');
        P.New();
        Check('new2', '', 'H1,H2,H3,|');
        P.NoCtl.SetValue('H26');
        Check('typed2', Times(6, Curr('/0')), 'H1,H2,H3,|');
        P.Lines.DumpAct.Invoke();
        Check('PA2', Times(3, Curr('H26/0')) + Act('H26/0') + Times(3, Curr('H26/0')), 'H1,H2,H26,H3,|');
        Assert.AreEqual('', P.Lines.DescrCtl.Value(), 'line text');
        Check('d', '', 'H1,H2,H26,H3,|');
        Assert.AreEqual('H26', P.NoCtl.Value(), 'host key');
        Check('hno', '', 'H1,H2,H26,H3,|');
        P.Close();
        Check('close', '', 'H1,H2,H26,H3,|');
        Cleanup();
    end;

    [Test]
    procedure List_Curr_NewTwiceThenKey()
    var
        P: TestPage "HNS LI CU";
    begin
        Initialize(false);
        P.OpenEdit();
        if P.GoToKey('H2') then;
        Check('open', Times(3, Curr('H1/0')) + Times(3, Curr('H2/0')), 'H1,H2,H3,|');
        P.New();
        Check('new', '', 'H1,H2,H3,|');
        P.New();
        Check('new2', '', 'H1,H2,H3,|');
        P.NoCtl.SetValue('H26');
        Check('typed2', Times(6, Curr('/0')), 'H1,H2,H3,|');
        P.Lines.DumpAct.Invoke();
        Check('PA2', Times(3, Curr('H26/0')) + Act('H26/0') + Times(3, Curr('H26/0')), 'H1,H2,H26,H3,|');
        Assert.AreEqual('', P.Lines.DescrCtl.Value(), 'line text');
        Check('d', '', 'H1,H2,H26,H3,|');
        Assert.AreEqual('H26', P.NoCtl.Value(), 'host key');
        Check('hno', '', 'H1,H2,H26,H3,|');
        P.Close();
        Check('close', '', 'H1,H2,H26,H3,|');
        Cleanup();
    end;

    [Test]
    procedure Doc_FindCurr_SecondNewAfterPartAction()
    var
        P: TestPage "HNS DO FC";
    begin
        Initialize(false);
        P.OpenEdit();
        if P.GoToKey('H2') then;
        Check('open', 'F=><=No:/0/x=/0;' + Times(3, Curr('H1/0')) + 'F=><=No:H1/0/x=H1/0;' + Times(3, Curr('H2/0')), 'H1,H2,H3,|');
        P.New();
        Check('new', '', 'H1,H2,H3,|');
        P.NoCtl.SetValue('H25');
        Check('typed', 'F=><=No:H2/0/x=H2/0;' + Times(3, Curr('/0')) + 'F=><=No:/0/x=/0;' + Times(3, Curr('/0')), 'H1,H2,H3,|');
        P.Lines.DumpAct.Invoke();
        Check('PA', 'F=><=No:/0/x=/0;' + Times(3, Curr('H25/0')) + Act('H25/0') + 'F=><=No:H25/0/x=H25/0;' + Times(3, Curr('H25/0')), 'H1,H2,H25,H3,|');
        P.New();
        Check('new2', '', 'H1,H2,H25,H3,|');
        P.NoCtl.SetValue('H26');
        Check('typed2', 'F=><=No:H25/0/x=H25/0;' + Times(3, Curr('/0')) + 'F=><=No:/0/x=/0;' + Times(3, Curr('/0')), 'H1,H2,H25,H3,|');
        P.Lines.DumpAct.Invoke();
        Check('PA2', 'F=><=No:/0/x=/0;' + Times(3, Curr('H26/0')) + Act('H26/0') + 'F=><=No:H26/0/x=H26/0;' + Times(3, Curr('H26/0')), 'H1,H2,H25,H26,H3,|');
        Assert.AreEqual('', P.Lines.DescrCtl.Value(), 'line text');
        Check('d', '', 'H1,H2,H25,H26,H3,|');
        Assert.AreEqual('H26', P.NoCtl.Value(), 'host key');
        Check('hno', '', 'H1,H2,H25,H26,H3,|');
        P.Close();
        Check('close', '', 'H1,H2,H25,H26,H3,|');
        Cleanup();
    end;

    [Test]
    procedure Doc_FindCurr_NewTwiceThenKey()
    var
        P: TestPage "HNS DO FC";
    begin
        Initialize(false);
        P.OpenEdit();
        if P.GoToKey('H2') then;
        Check('open', 'F=><=No:/0/x=/0;' + Times(3, Curr('H1/0')) + 'F=><=No:H1/0/x=H1/0;' + Times(3, Curr('H2/0')), 'H1,H2,H3,|');
        P.New();
        Check('new', '', 'H1,H2,H3,|');
        P.New();
        Check('new2', '', 'H1,H2,H3,|');
        P.NoCtl.SetValue('H26');
        Check('typed2', 'F=><=No:H2/0/x=H2/0;' + Times(3, Curr('/0')) + 'F=><=No:/0/x=/0;' + Times(3, Curr('/0')), 'H1,H2,H3,|');
        P.Lines.DumpAct.Invoke();
        Check('PA2', 'F=><=No:/0/x=/0;' + Times(3, Curr('H26/0')) + Act('H26/0') + 'F=><=No:H26/0/x=H26/0;' + Times(3, Curr('H26/0')), 'H1,H2,H26,H3,|');
        Assert.AreEqual('', P.Lines.DescrCtl.Value(), 'line text');
        Check('d', '', 'H1,H2,H26,H3,|');
        Assert.AreEqual('H26', P.NoCtl.Value(), 'host key');
        Check('hno', '', 'H1,H2,H26,H3,|');
        P.Close();
        Check('close', '', 'H1,H2,H26,H3,|');
        Cleanup();
    end;

    [Test]
    procedure Doc_Curr_SecondNewAfterPartLine()
    var
        P: TestPage "HNS DO CU";
    begin
        Initialize(false);
        P.OpenEdit();
        if P.GoToKey('H2') then;
        Check('open', Times(3, Curr('H1/0')) + Times(3, Curr('H2/0')), 'H1,H2,H3,|');
        P.New();
        Check('new', '', 'H1,H2,H3,|');
        P.NoCtl.SetValue('H25');
        Check('typed', Times(6, Curr('/0')), 'H1,H2,H3,|');
        P.Lines.DumpAct.Invoke();
        Check('PA', Times(3, Curr('H25/0')) + Act('H25/0') + Times(3, Curr('H25/0')), 'H1,H2,H25,H3,|');
        P.Lines.DescrCtl.SetValue('x');
        Check('line', '', 'H1,H2,H25,H3,|');
        P.New();
        Check('new2', '', 'H1,H2,H25,H3,|');
        P.NoCtl.SetValue('H26');
        Check('typed2', Times(6, Curr('/0')), 'H1,H2,H25,H3,|H25/10000/x,');
        P.Lines.DumpAct.Invoke();
        Check('PA2', Times(3, Curr('H26/0')) + Act('H26/0') + Times(3, Curr('H26/0')), 'H1,H2,H25,H26,H3,|H25/10000/x,');
        Assert.AreEqual('', P.Lines.DescrCtl.Value(), 'line text');
        Check('d', '', 'H1,H2,H25,H26,H3,|H25/10000/x,');
        Assert.AreEqual('H26', P.NoCtl.Value(), 'host key');
        Check('hno', '', 'H1,H2,H25,H26,H3,|H25/10000/x,');
        P.Close();
        Check('close', '', 'H1,H2,H25,H26,H3,|H25/10000/x,');
        Cleanup();
    end;

    [Test]
    procedure List_Curr_SecondNewAfterPartLine()
    var
        P: TestPage "HNS LI CU";
    begin
        Initialize(false);
        P.OpenEdit();
        if P.GoToKey('H2') then;
        Check('open', Times(3, Curr('H1/0')) + Times(3, Curr('H2/0')), 'H1,H2,H3,|');
        P.New();
        Check('new', '', 'H1,H2,H3,|');
        P.NoCtl.SetValue('H25');
        Check('typed', Times(6, Curr('/0')), 'H1,H2,H3,|');
        P.Lines.DumpAct.Invoke();
        Check('PA', Times(3, Curr('H25/0')) + Act('H25/0') + Times(3, Curr('H25/0')), 'H1,H2,H25,H3,|');
        P.Lines.DescrCtl.SetValue('x');
        Check('line', '', 'H1,H2,H25,H3,|');
        P.New();
        Check('new2', '', 'H1,H2,H25,H3,|');
        P.NoCtl.SetValue('H26');
        Check('typed2', Times(6, Curr('/0')), 'H1,H2,H25,H3,|H25/10000/x,');
        P.Lines.DumpAct.Invoke();
        Check('PA2', Times(3, Curr('H26/0')) + Act('H26/0') + Times(3, Curr('H26/0')), 'H1,H2,H25,H26,H3,|H25/10000/x,');
        Assert.AreEqual('', P.Lines.DescrCtl.Value(), 'line text');
        Check('d', '', 'H1,H2,H25,H26,H3,|H25/10000/x,');
        Assert.AreEqual('H26', P.NoCtl.Value(), 'host key');
        Check('hno', '', 'H1,H2,H25,H26,H3,|H25/10000/x,');
        P.Close();
        Check('close', '', 'H1,H2,H25,H26,H3,|H25/10000/x,');
        Cleanup();
    end;

    local procedure Initialize(WithLine: Boolean)
    var
        Host: Record "HNS Host";
        Line: Record "HNS Line";
        i: Integer;
    begin
        Cleanup();
        for i := 1 to 3 do begin
            Host."No." := 'H' + Format(i);
            Host.Insert();
        end;
        if WithLine then begin
            Line."Host No." := 'H1';
            Line."Line No." := 10000;
            Line.Insert();
        end;
        Commit();
        Log.Reset();
    end;

    local procedure Cleanup()
    var
        Host: Record "HNS Host";
        Line: Record "HNS Line";
    begin
        Host.DeleteAll();
        Line.DeleteAll();
    end;

    local procedure Check(Step: Text; Triggers: Text; Rows: Text)
    begin
        Assert.AreEqual(Triggers, Log.Take(), Step + ': part triggers');
        Assert.AreEqual(Rows, Stored(), Step + ': stored rows');
    end;

    local procedure Stored() Res: Text
    var
        Host: Record "HNS Host";
        Line: Record "HNS Line";
    begin
        if Host.FindSet() then
            repeat
                Res += Host."No." + ',';
            until Host.Next() = 0;
        Res += '|';
        if Line.FindSet() then
            repeat
                Res += Line."Host No." + '/' + Format(Line."Line No.", 0, 9);
                if Line.Descr <> '' then
                    Res += '/' + Line.Descr;
                Res += ',';
            until Line.Next() = 0;
    end;

    local procedure Curr(Row: Text): Text
    begin
        exit('C:' + Row + '/x=' + Row + ';');
    end;

    local procedure Act(Row: Text): Text
    begin
        exit('act:' + Row + '/x=' + Row + ';');
    end;

    local procedure HostAct(HostNo: Text): Text
    begin
        exit('h.act:' + HostNo + ';');
    end;

    local procedure Times(Count: Integer; Entry: Text) Res: Text
    var
        i: Integer;
    begin
        for i := 1 to Count do
            Res += Entry;
    end;
}
