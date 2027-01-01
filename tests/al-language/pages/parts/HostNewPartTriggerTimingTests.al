// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-new-method
// Scope: in-scope
// Fixtures: HostNewPartTriggerTiming.al (tables, log, subscriber, parts) and HostNewPartTriggerTimingHosts.al (hosts).
// Probe (al-runner issue 12042): after TestPage.New() on a host whose linked part shows no row, which triggers does the part run, and
//   at which later call? Follows codeunit "HNE Tests" (New() itself) and the calls after New() of corpus pull request 3161.
// Results (measured on 28.5):
//   New() runs no part trigger, and Close right after it runs none. The first call that needs the page runs the deferred triggers: 3
//   rounds (OnNewRecord, OnAfterGetCurrRecord) on a host opened for edit, 1 on a view host, 2 when the part control or its group is not
//   editable on an edit host. A value typed in a host field runs the deferred rounds and its own. An OnFindRecord part runs one extra
//   p.F before each pass. A List host runs 1 round and does not store the host; ListPlus and Worksheet store it and run 3. A part linked
//   by const or filter stores the host and runs no round. A hidden part (constant Visible) runs nothing.
//   A host action that moves the host right after New() runs the deferred rounds before its own code.
// Cells: the test name is HostNewTiming_Part_Mode_Call.
//   Part: FindNew, FindCurr, FindNewCurr = OnFindRecord with OnNewRecord, OnAfterGetCurrRecord or both; New, Curr, NewCurr = their
//     controls without OnFindRecord. Every other name says what differs from the control host and part ("HNT H0" and "HNT P0").
//   Mode: Edit = OpenEdit, View = OpenView, OpenNew = OpenNew.
//   Call after New(): HostKey = a key typed, HostField = a non-key field typed, HostAction, PartAction, PartRead, PartNew = New() on the
//     part, Close, NewHostKeyPartLine = a key typed, then a value in a part line.
//   Moved{Next,Last}{L,N}: hosts H1 and H2 with one line each (L) or none (N). After New() a host action runs Rec.Next() or
//     Rec.FindLast() and CurrPage.Update(false). The name ends with what ran between: Dump = nothing, PartAction, HostKey.
//   Stored before each test: host H1 with one line, except as under Moved.
// Not measured: a key typed before Rec.FindLast() when the hosts have lines; a view host that moves after a part action or a key;
//   a view host with Rec.Next() and lines or Rec.FindLast() without lines; pages driven by a client session.
// Observed: each step is name[entries since the step before], then h<hosts>l<lines> when the counts are not 1 and 1.
// Log: N / C = OnNewRecord / OnAfterGetCurrRecord of the host with Rec."No."; I = OnInsert of the host table; p.O, p.F, p.N, p.R, p.C =
//   OnOpenPage, OnFindRecord (Which, link value of Rec, result), OnNewRecord (link value of Rec and xRec), OnAfterGetRecord and
//   OnAfterGetCurrRecord (link value, Line No.) of the part; s.N = the OnNewRecord subscriber; act / proc = the part's row, dumped by
//   the part's action or by the host's action (link value/Line No./Descr/Kind).

codeunit 76134 "HNT Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "HNT Log";

    local procedure Initialize()
    var
        Host: Record "HNT Host";
        Line: Record "HNT Line";
    begin
        Host.DeleteAll();
        Line.DeleteAll();
        Host."No." := 'H1';
        Host.Name := 'L1';
        Host.Insert();
        Line."Host No." := 'H1';
        Line."Line No." := 10000;
        Line.Descr := 'L1';
        Line.Kind := 'A';
        Line.Insert();
        Log.Reset();
    end;

    local procedure Step(Name: Text)
    var
        Host: Record "HNT Host";
        Line: Record "HNT Line";
        Counts: Text;
    begin
        if (Host.Count() <> 1) or (Line.Count() <> 1) then
            Counts := 'h' + Format(Host.Count()) + 'l' + Format(Line.Count());
        Log.Keep(Name, Counts);
    end;

    // Hosts H1 and H2, both with one line, or both without.
    local procedure InitTwoHosts(WithLines: Boolean)
    var
        Host: Record "HNT Host";
        Line: Record "HNT Line";
    begin
        Initialize();
        Host."No." := 'H2';
        Host.Name := 'L2';
        Host.Insert();
        if WithLines then begin
            Line."Host No." := 'H2';
            Line."Line No." := 10000;
            Line.Descr := 'L2';
            Line.Kind := 'A';
            Line.Insert();
        end else
            Line.DeleteAll();
        Log.Reset();
    end;

    // A host action moves the host after New(). Before: D = nothing, PA = the part's action, K = a key typed.
    local procedure MoveHost(Mode: Code[1]; Last: Boolean; Before: Code[2])
    var
        P: TestPage "HNT HMove";
    begin
        case Mode of 'E': P.OpenEdit(); 'V': P.OpenView(); end;
        Step('open'); P.New(); Step('new');
        case Before of
            'PA': begin P.Lines.DumpAct.Invoke(); Step('PA0'); end;
            'K': begin P.NoCtl.SetValue('N1'); Step('K'); end;
        end;
        if Last then P.LastAct.Invoke() else P.NextAct.Invoke();
        Step('move'); Step('hno=' + P.NoCtl.Value());
        P.Lines.DumpAct.Invoke(); Step('PA');
        P.DumpAct.Invoke(); Step('dump');
        Step('d=' + P.Lines.DescrCtl.Value());
        P.Close(); Step('close');
    end;

    local procedure Check(Expected: Text)
    begin
        Assert.AreEqual(Expected, Log.Result(), 'trigger log per step');
    end;

    // The part's New() on a view host: the error, and the triggers it ran before.
    local procedure CheckInsertNotAllowed(PageName: Text; PageId: Integer; Expected: Text)
    begin
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = ' + PageName + ', Id = ' + Format(PageId, 0, 9) + '.');
        Check(Expected);
    end;

    local procedure FindNew(Mode: Code[1]; Call: Code[10])
    var
        P: TestPage "HNT HFN";
    begin
        case Mode of 'E': P.OpenEdit(); 'V': P.OpenView(); 'N': P.OpenNew(); end;
        Step('open'); P.New(); Step('new');
        case Call of
            'K': P.NoCtl.SetValue('N1');
            'NK': P.NameCtl.SetValue('x');
            'HA': P.DumpAct.Invoke();
            'PA': P.Lines.DumpAct.Invoke();
            'PR': Step('read=' + P.Lines.DescrCtl.Value());
            'PN': P.Lines.New();
            'REP': begin P.NoCtl.SetValue('N1'); Step('key'); P.Lines.DescrCtl.SetValue('line'); end;
        end;
        if Call <> 'CL' then begin
            Step(Call); Step('hno=' + P.NoCtl.Value()); P.DumpAct.Invoke(); Step('dump'); Step('d=' + P.Lines.DescrCtl.Value());
        end;
        P.Close(); Step('close');
    end;

    local procedure FindNewViewPartNew()
    var
        P: TestPage "HNT HFN";
    begin
        P.OpenView(); Step('open'); P.New(); Step('new');
        asserterror P.Lines.New();
        CheckInsertNotAllowed('HNT FN', 77195, 'open[C:H1;p.F:=></H1/Yes;] new[N:;C:;] p.F:=></H1/No;p.N:/x=;');
        P.Close();
    end;

    local procedure FindCurr(Mode: Code[1]; Call: Code[10])
    var
        P: TestPage "HNT HFC";
    begin
        case Mode of 'E': P.OpenEdit(); 'V': P.OpenView(); 'N': P.OpenNew(); end;
        Step('open'); P.New(); Step('new');
        case Call of
            'K': P.NoCtl.SetValue('N1');
            'NK': P.NameCtl.SetValue('x');
            'HA': P.DumpAct.Invoke();
            'PA': P.Lines.DumpAct.Invoke();
            'PR': Step('read=' + P.Lines.DescrCtl.Value());
            'PN': P.Lines.New();
            'REP': begin P.NoCtl.SetValue('N1'); Step('key'); P.Lines.DescrCtl.SetValue('line'); end;
        end;
        if Call <> 'CL' then begin
            Step(Call); Step('hno=' + P.NoCtl.Value()); P.DumpAct.Invoke(); Step('dump'); Step('d=' + P.Lines.DescrCtl.Value());
        end;
        P.Close(); Step('close');
    end;

    local procedure FindCurrViewPartNew()
    var
        P: TestPage "HNT HFC";
    begin
        P.OpenView(); Step('open'); P.New(); Step('new');
        asserterror P.Lines.New();
        CheckInsertNotAllowed('HNT FC', 77196, 'open[C:H1;p.F:=></H1/Yes;p.F:=/H1/Yes;p.C:H1/10000;] new[N:;C:;] p.F:=></H1/No;p.C:/0;');
        P.Close();
    end;

    local procedure FindNewCurr(Mode: Code[1]; Call: Code[10])
    var
        P: TestPage "HNT HFNC";
    begin
        case Mode of 'E': P.OpenEdit(); 'V': P.OpenView(); 'N': P.OpenNew(); end;
        Step('open'); P.New(); Step('new');
        case Call of
            'K': P.NoCtl.SetValue('N1');
            'NK': P.NameCtl.SetValue('x');
            'HA': P.DumpAct.Invoke();
            'PA': P.Lines.DumpAct.Invoke();
            'PR': Step('read=' + P.Lines.DescrCtl.Value());
            'PN': P.Lines.New();
            'REP': begin P.NoCtl.SetValue('N1'); Step('key'); P.Lines.DescrCtl.SetValue('line'); end;
        end;
        if Call <> 'CL' then begin
            Step(Call); Step('hno=' + P.NoCtl.Value()); P.DumpAct.Invoke(); Step('dump'); Step('d=' + P.Lines.DescrCtl.Value());
        end;
        P.Close(); Step('close');
    end;

    local procedure FindNewCurrViewPartNew()
    var
        P: TestPage "HNT HFNC";
    begin
        P.OpenView(); Step('open'); P.New(); Step('new');
        asserterror P.Lines.New();
        CheckInsertNotAllowed('HNT FNC', 77197, 'open[C:H1;p.F:=></H1/Yes;p.F:=/H1/Yes;p.C:H1/10000;] new[N:;C:;] p.F:=></H1/No;p.N:/x=;p.C:/0;');
        P.Close();
    end;

    local procedure NewOnly(Mode: Code[1]; Call: Code[10])
    var
        P: TestPage "HNT HEN";
    begin
        case Mode of 'E': P.OpenEdit(); 'V': P.OpenView(); 'N': P.OpenNew(); end;
        Step('open'); P.New(); Step('new');
        case Call of
            'K': P.NoCtl.SetValue('N1');
            'NK': P.NameCtl.SetValue('x');
            'HA': P.DumpAct.Invoke();
            'PA': P.Lines.DumpAct.Invoke();
            'PR': Step('read=' + P.Lines.DescrCtl.Value());
            'PN': P.Lines.New();
            'REP': begin P.NoCtl.SetValue('N1'); Step('key'); P.Lines.DescrCtl.SetValue('line'); end;
        end;
        if Call <> 'CL' then begin
            Step(Call); Step('hno=' + P.NoCtl.Value()); P.DumpAct.Invoke(); Step('dump'); Step('d=' + P.Lines.DescrCtl.Value());
        end;
        P.Close(); Step('close');
    end;

    local procedure NewViewPartNew()
    var
        P: TestPage "HNT HEN";
    begin
        P.OpenView(); Step('open'); P.New(); Step('new');
        asserterror P.Lines.New();
        CheckInsertNotAllowed('HNT EN', 77198, 'open[C:H1;] new[N:;C:;] p.N:/x=;');
        P.Close();
    end;

    local procedure CurrOnly(Mode: Code[1]; Call: Code[10])
    var
        P: TestPage "HNT HEC";
    begin
        case Mode of 'E': P.OpenEdit(); 'V': P.OpenView(); 'N': P.OpenNew(); end;
        Step('open'); P.New(); Step('new');
        case Call of
            'K': P.NoCtl.SetValue('N1');
            'NK': P.NameCtl.SetValue('x');
            'HA': P.DumpAct.Invoke();
            'PA': P.Lines.DumpAct.Invoke();
            'PR': Step('read=' + P.Lines.DescrCtl.Value());
            'PN': P.Lines.New();
            'REP': begin P.NoCtl.SetValue('N1'); Step('key'); P.Lines.DescrCtl.SetValue('line'); end;
        end;
        if Call <> 'CL' then begin
            Step(Call); Step('hno=' + P.NoCtl.Value()); P.DumpAct.Invoke(); Step('dump'); Step('d=' + P.Lines.DescrCtl.Value());
        end;
        P.Close(); Step('close');
    end;

    local procedure CurrViewPartNew()
    var
        P: TestPage "HNT HEC";
    begin
        P.OpenView(); Step('open'); P.New(); Step('new');
        asserterror P.Lines.New();
        CheckInsertNotAllowed('HNT EC', 77199, 'open[C:H1;p.C:H1/10000;] new[N:;C:;] p.C:/0;');
        P.Close();
    end;

    local procedure NewCurr(Mode: Code[1]; Call: Code[10])
    var
        P: TestPage "HNT HENC";
    begin
        case Mode of 'E': P.OpenEdit(); 'V': P.OpenView(); 'N': P.OpenNew(); end;
        Step('open'); P.New(); Step('new');
        case Call of
            'K': P.NoCtl.SetValue('N1');
            'NK': P.NameCtl.SetValue('x');
            'HA': P.DumpAct.Invoke();
            'PA': P.Lines.DumpAct.Invoke();
            'PR': Step('read=' + P.Lines.DescrCtl.Value());
            'PN': P.Lines.New();
            'REP': begin P.NoCtl.SetValue('N1'); Step('key'); P.Lines.DescrCtl.SetValue('line'); end;
        end;
        if Call <> 'CL' then begin
            Step(Call); Step('hno=' + P.NoCtl.Value()); P.DumpAct.Invoke(); Step('dump'); Step('d=' + P.Lines.DescrCtl.Value());
        end;
        P.Close(); Step('close');
    end;

    local procedure NewCurrViewPartNew()
    var
        P: TestPage "HNT HENC";
    begin
        P.OpenView(); Step('open'); P.New(); Step('new');
        asserterror P.Lines.New();
        CheckInsertNotAllowed('HNT ENC', 77200, 'open[C:H1;p.C:H1/10000;] new[N:;C:;] p.N:/x=;p.C:/0;');
        P.Close();
    end;

    [Test]
    procedure HostNewTiming_FindNew_Edit_HostKey()
    begin
        Initialize(); FindNew('E', 'K');
        Check('open[C:H1;p.F:=></H1/Yes;] new[N:;C:;] K[p.F:=></H1/No;p.N:/x=H1;p.N:/x=;p.N:/x=H1;p.F:=><//No;p.N:/x=H1;p.N:/x=;p.N:/x=H1;] hno=N1[] dump[I:N1;proc:/0//;C:N1;p.F:=>//No;p.F:=><//No;p.N:N1/x=H1;p.N:N1/x=;p.N:N1/x=H1;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_FindNew_Edit_HostField()
    begin
        Initialize(); FindNew('E', 'NK');
        Check('open[C:H1;p.F:=></H1/Yes;] new[N:;C:;] NK[I:;p.F:=></H1/No;p.N:/x=H1;p.N:/x=;p.N:/x=H1;p.F:=><//No;p.N:/x=H1;p.N:/x=;p.N:/x=H1;]h2l1 hno=[]h2l1 dump[proc:/0//;C:;p.F:=>//No;p.F:=><//No;p.N:/x=H1;p.N:/x=;p.N:/x=H1;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_FindNew_Edit_HostAction()
    begin
        Initialize(); FindNew('E', 'HA');
        Check('open[C:H1;p.F:=></H1/Yes;] new[N:;C:;] HA[p.F:=></H1/No;p.N:/x=H1;p.N:/x=;p.N:/x=H1;proc:/0//;] hno=[] dump[proc:/0//;] d=[I:;p.F:=><//No;p.N:/x=H1;p.N:/x=;p.N:/x=H1;]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_FindNew_Edit_PartAction()
    begin
        Initialize(); FindNew('E', 'PA');
        Check('open[C:H1;p.F:=></H1/Yes;] new[N:;C:;] PA[I:;p.F:=></H1/No;p.N:/x=H1;p.N:/x=;p.N:/x=H1;act:/0//;p.F:=>//No;p.F:=><//No;p.N:/x=H1;p.N:/x=;p.N:/x=H1;]h2l1 hno=[]h2l1 dump[proc:/0//;C:;p.F:=>//No;p.F:=><//No;p.N:/x=H1;p.N:/x=;p.N:/x=H1;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_FindNew_Edit_PartRead()
    begin
        Initialize(); FindNew('E', 'PR');
        Check('open[C:H1;p.F:=></H1/Yes;] new[N:;C:;] read=[I:;p.F:=></H1/No;p.N:/x=H1;p.N:/x=;p.N:/x=H1;]h2l1 PR[]h2l1 hno=[]h2l1 dump[proc:/0//;C:;p.F:=>//No;p.F:=><//No;p.N:/x=H1;p.N:/x=;p.N:/x=H1;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_FindNew_Edit_PartNew()
    begin
        Initialize(); FindNew('E', 'PN');
        Check('open[C:H1;p.F:=></H1/Yes;] new[N:;C:;] PN[I:;p.F:=></H1/No;p.N:/x=H1;p.N:/x=;p.N:/x=H1;p.N:/x=H1;]h2l1 hno=[]h2l1 dump[proc:/0//;C:;p.F:=>//No;p.F:=><//No;p.N:/x=H1;p.N:/x=;p.N:/x=H1;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_FindNew_Edit_Close()
    begin
        Initialize(); FindNew('E', 'CL');
        Check('open[C:H1;p.F:=></H1/Yes;] new[N:;C:;] close[]');
    end;

    [Test]
    procedure HostNewTiming_FindNew_View_HostKey()
    begin
        Initialize(); FindNew('V', 'K');
        Check('open[C:H1;p.F:=></H1/Yes;] new[N:;C:;] K[p.F:=></H1/No;p.N:/x=;p.F:=><//No;p.N:/x=;] hno=N1[] dump[I:N1;proc:/0//;C:N1;p.F:=><//No;p.N:N1/x=;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_FindNew_View_HostField()
    begin
        Initialize(); FindNew('V', 'NK');
        Check('open[C:H1;p.F:=></H1/Yes;] new[N:;C:;] NK[p.F:=></H1/No;p.N:/x=;p.F:=><//No;p.N:/x=;] hno=[] dump[I:;proc:/0//;C:;p.F:=><//No;p.N:/x=;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_FindNew_View_HostAction()
    begin
        Initialize(); FindNew('V', 'HA');
        Check('open[C:H1;p.F:=></H1/Yes;] new[N:;C:;] HA[p.F:=></H1/No;p.N:/x=;proc:/0//;] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_FindNew_View_PartAction()
    begin
        Initialize(); FindNew('V', 'PA');
        Check('open[C:H1;p.F:=></H1/Yes;] new[N:;C:;] PA[p.F:=></H1/No;p.N:/x=;act:/0//;p.F:=><//No;p.N:/x=;] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_FindNew_View_PartRead()
    begin
        Initialize(); FindNew('V', 'PR');
        Check('open[C:H1;p.F:=></H1/Yes;] new[N:;C:;] read=[p.F:=></H1/No;p.N:/x=;] PR[] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_FindNew_View_PartNew()
    begin
        Initialize(); FindNewViewPartNew();
    end;

    [Test]
    procedure HostNewTiming_FindNew_View_Close()
    begin
        Initialize(); FindNew('V', 'CL');
        Check('open[C:H1;p.F:=></H1/Yes;] new[N:;C:;] close[]');
    end;

    [Test]
    procedure HostNewTiming_FindNew_OpenNew_NewHostKeyPartLine()
    begin
        Initialize(); FindNew('N', 'REP');
        Check('open[N:;C:;p.F:=><//No;p.N:/x=;p.N:/x=;p.N:/x=;] new[N:;C:;] key[p.F:=><//No;p.N:/x=;p.N:/x=;p.N:/x=;p.F:=><//No;p.N:/x=;p.N:/x=;p.N:/x=;] REP[I:N1;p.F:=><//No;p.N:N1/x=;p.N:N1/x=;p.N:N1/x=;]h2l1 hno=N1[]h2l1 dump[proc:N1/10000/line/;C:N1;p.F:=>/N1/Yes;]h2l2 d=line[]h2l2 close[]h2l2');
    end;

    [Test]
    procedure HostNewTiming_FindCurr_Edit_HostKey()
    begin
        Initialize(); FindCurr('E', 'K');
        Check('open[C:H1;p.F:=></H1/Yes;p.F:=/H1/Yes;p.C:H1/10000;] new[N:;C:;] K[p.F:=></H1/No;p.C:/0;p.C:/0;p.C:/0;p.F:=><//No;p.C:/0;p.C:/0;p.C:/0;] hno=N1[] dump[I:N1;proc:/0//;C:N1;p.F:=>//No;p.F:=><//No;p.C:N1/0;p.C:N1/0;p.C:N1/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_FindCurr_Edit_HostField()
    begin
        Initialize(); FindCurr('E', 'NK');
        Check('open[C:H1;p.F:=></H1/Yes;p.F:=/H1/Yes;p.C:H1/10000;] new[N:;C:;] NK[I:;p.F:=></H1/No;p.C:/0;p.C:/0;p.C:/0;p.F:=><//No;p.C:/0;p.C:/0;p.C:/0;]h2l1 hno=[]h2l1 dump[proc:/0//;C:;p.F:=>//No;p.F:=><//No;p.C:/0;p.C:/0;p.C:/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_FindCurr_Edit_HostAction()
    begin
        Initialize(); FindCurr('E', 'HA');
        Check('open[C:H1;p.F:=></H1/Yes;p.F:=/H1/Yes;p.C:H1/10000;] new[N:;C:;] HA[p.F:=></H1/No;p.C:/0;p.C:/0;p.C:/0;proc:/0//;] hno=[] dump[proc:/0//;] d=[I:;p.F:=><//No;p.C:/0;p.C:/0;p.C:/0;]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_FindCurr_Edit_PartAction()
    begin
        Initialize(); FindCurr('E', 'PA');
        Check('open[C:H1;p.F:=></H1/Yes;p.F:=/H1/Yes;p.C:H1/10000;] new[N:;C:;] PA[I:;p.F:=></H1/No;p.C:/0;p.C:/0;p.C:/0;act:/0//;p.F:=>//No;p.F:=><//No;p.C:/0;p.C:/0;p.C:/0;]h2l1 hno=[]h2l1 dump[proc:/0//;C:;p.F:=>//No;p.F:=><//No;p.C:/0;p.C:/0;p.C:/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_FindCurr_Edit_PartRead()
    begin
        Initialize(); FindCurr('E', 'PR');
        Check('open[C:H1;p.F:=></H1/Yes;p.F:=/H1/Yes;p.C:H1/10000;] new[N:;C:;] read=[I:;p.F:=></H1/No;p.C:/0;p.C:/0;p.C:/0;]h2l1 PR[]h2l1 hno=[]h2l1 dump[proc:/0//;C:;p.F:=>//No;p.F:=><//No;p.C:/0;p.C:/0;p.C:/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_FindCurr_Edit_PartNew()
    begin
        Initialize(); FindCurr('E', 'PN');
        Check('open[C:H1;p.F:=></H1/Yes;p.F:=/H1/Yes;p.C:H1/10000;] new[N:;C:;] PN[I:;p.F:=></H1/No;p.C:/0;p.C:/0;p.C:/0;p.C:/0;]h2l1 hno=[]h2l1 dump[proc:/0//;C:;p.F:=>//No;p.F:=><//No;p.C:/0;p.C:/0;p.C:/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_FindCurr_Edit_Close()
    begin
        Initialize(); FindCurr('E', 'CL');
        Check('open[C:H1;p.F:=></H1/Yes;p.F:=/H1/Yes;p.C:H1/10000;] new[N:;C:;] close[]');
    end;

    [Test]
    procedure HostNewTiming_FindCurr_View_HostKey()
    begin
        Initialize(); FindCurr('V', 'K');
        Check('open[C:H1;p.F:=></H1/Yes;p.F:=/H1/Yes;p.C:H1/10000;] new[N:;C:;] K[p.F:=></H1/No;p.C:/0;p.F:=><//No;p.C:/0;] hno=N1[] dump[I:N1;proc:/0//;C:N1;p.F:=><//No;p.C:N1/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_FindCurr_View_HostField()
    begin
        Initialize(); FindCurr('V', 'NK');
        Check('open[C:H1;p.F:=></H1/Yes;p.F:=/H1/Yes;p.C:H1/10000;] new[N:;C:;] NK[p.F:=></H1/No;p.C:/0;p.F:=><//No;p.C:/0;] hno=[] dump[I:;proc:/0//;C:;p.F:=><//No;p.C:/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_FindCurr_View_HostAction()
    begin
        Initialize(); FindCurr('V', 'HA');
        Check('open[C:H1;p.F:=></H1/Yes;p.F:=/H1/Yes;p.C:H1/10000;] new[N:;C:;] HA[p.F:=></H1/No;p.C:/0;proc:/0//;] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_FindCurr_View_PartAction()
    begin
        Initialize(); FindCurr('V', 'PA');
        Check('open[C:H1;p.F:=></H1/Yes;p.F:=/H1/Yes;p.C:H1/10000;] new[N:;C:;] PA[p.F:=></H1/No;p.C:/0;act:/0//;p.F:=><//No;p.C:/0;] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_FindCurr_View_PartRead()
    begin
        Initialize(); FindCurr('V', 'PR');
        Check('open[C:H1;p.F:=></H1/Yes;p.F:=/H1/Yes;p.C:H1/10000;] new[N:;C:;] read=[p.F:=></H1/No;p.C:/0;] PR[] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_FindCurr_View_PartNew()
    begin
        Initialize(); FindCurrViewPartNew();
    end;

    [Test]
    procedure HostNewTiming_FindCurr_View_Close()
    begin
        Initialize(); FindCurr('V', 'CL');
        Check('open[C:H1;p.F:=></H1/Yes;p.F:=/H1/Yes;p.C:H1/10000;] new[N:;C:;] close[]');
    end;

    [Test]
    procedure HostNewTiming_FindCurr_OpenNew_NewHostKeyPartLine()
    begin
        Initialize(); FindCurr('N', 'REP');
        Check('open[N:;C:;p.F:=><//No;p.C:/0;p.C:/0;p.C:/0;] new[N:;C:;] key[p.F:=><//No;p.C:/0;p.C:/0;p.C:/0;p.F:=><//No;p.C:/0;p.C:/0;p.C:/0;] REP[I:N1;p.F:=><//No;p.C:N1/0;p.C:N1/0;p.C:N1/0;]h2l1 hno=N1[]h2l1 dump[proc:N1/10000/line/;C:N1;p.F:=>/N1/Yes;p.F:=/N1/Yes;p.C:N1/10000;]h2l2 d=line[]h2l2 close[]h2l2');
    end;

    [Test]
    procedure HostNewTiming_FindNewCurr_Edit_HostKey()
    begin
        Initialize(); FindNewCurr('E', 'K');
        Check('open[C:H1;p.F:=></H1/Yes;p.F:=/H1/Yes;p.C:H1/10000;] new[N:;C:;] K[p.F:=></H1/No;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;p.F:=><//No;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;] hno=N1[] dump[I:N1;proc:/0//;C:N1;p.F:=>//No;p.F:=><//No;p.N:N1/x=H1;p.C:N1/0;p.N:N1/x=;p.C:N1/0;p.N:N1/x=H1;p.C:N1/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_FindNewCurr_Edit_HostField()
    begin
        Initialize(); FindNewCurr('E', 'NK');
        Check('open[C:H1;p.F:=></H1/Yes;p.F:=/H1/Yes;p.C:H1/10000;] new[N:;C:;] NK[I:;p.F:=></H1/No;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;p.F:=><//No;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h2l1 hno=[]h2l1 dump[proc:/0//;C:;p.F:=>//No;p.F:=><//No;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_FindNewCurr_Edit_HostAction()
    begin
        Initialize(); FindNewCurr('E', 'HA');
        Check('open[C:H1;p.F:=></H1/Yes;p.F:=/H1/Yes;p.C:H1/10000;] new[N:;C:;] HA[p.F:=></H1/No;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;proc:/0//;] hno=[] dump[proc:/0//;] d=[I:;p.F:=><//No;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_FindNewCurr_Edit_PartAction()
    begin
        Initialize(); FindNewCurr('E', 'PA');
        Check('open[C:H1;p.F:=></H1/Yes;p.F:=/H1/Yes;p.C:H1/10000;] new[N:;C:;] PA[I:;p.F:=></H1/No;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;act:/0//;p.F:=>//No;p.F:=><//No;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h2l1 hno=[]h2l1 dump[proc:/0//;C:;p.F:=>//No;p.F:=><//No;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_FindNewCurr_Edit_PartRead()
    begin
        Initialize(); FindNewCurr('E', 'PR');
        Check('open[C:H1;p.F:=></H1/Yes;p.F:=/H1/Yes;p.C:H1/10000;] new[N:;C:;] read=[I:;p.F:=></H1/No;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h2l1 PR[]h2l1 hno=[]h2l1 dump[proc:/0//;C:;p.F:=>//No;p.F:=><//No;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_FindNewCurr_Edit_PartNew()
    begin
        Initialize(); FindNewCurr('E', 'PN');
        Check('open[C:H1;p.F:=></H1/Yes;p.F:=/H1/Yes;p.C:H1/10000;] new[N:;C:;] PN[I:;p.F:=></H1/No;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;p.N:/x=H1;p.C:/0;]h2l1 hno=[]h2l1 dump[proc:/0//;C:;p.F:=>//No;p.F:=><//No;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_FindNewCurr_Edit_Close()
    begin
        Initialize(); FindNewCurr('E', 'CL');
        Check('open[C:H1;p.F:=></H1/Yes;p.F:=/H1/Yes;p.C:H1/10000;] new[N:;C:;] close[]');
    end;

    [Test]
    procedure HostNewTiming_FindNewCurr_View_HostKey()
    begin
        Initialize(); FindNewCurr('V', 'K');
        Check('open[C:H1;p.F:=></H1/Yes;p.F:=/H1/Yes;p.C:H1/10000;] new[N:;C:;] K[p.F:=></H1/No;p.N:/x=;p.C:/0;p.F:=><//No;p.N:/x=;p.C:/0;] hno=N1[] dump[I:N1;proc:/0//;C:N1;p.F:=><//No;p.N:N1/x=;p.C:N1/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_FindNewCurr_View_HostField()
    begin
        Initialize(); FindNewCurr('V', 'NK');
        Check('open[C:H1;p.F:=></H1/Yes;p.F:=/H1/Yes;p.C:H1/10000;] new[N:;C:;] NK[p.F:=></H1/No;p.N:/x=;p.C:/0;p.F:=><//No;p.N:/x=;p.C:/0;] hno=[] dump[I:;proc:/0//;C:;p.F:=><//No;p.N:/x=;p.C:/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_FindNewCurr_View_HostAction()
    begin
        Initialize(); FindNewCurr('V', 'HA');
        Check('open[C:H1;p.F:=></H1/Yes;p.F:=/H1/Yes;p.C:H1/10000;] new[N:;C:;] HA[p.F:=></H1/No;p.N:/x=;p.C:/0;proc:/0//;] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_FindNewCurr_View_PartAction()
    begin
        Initialize(); FindNewCurr('V', 'PA');
        Check('open[C:H1;p.F:=></H1/Yes;p.F:=/H1/Yes;p.C:H1/10000;] new[N:;C:;] PA[p.F:=></H1/No;p.N:/x=;p.C:/0;act:/0//;p.F:=><//No;p.N:/x=;p.C:/0;] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_FindNewCurr_View_PartRead()
    begin
        Initialize(); FindNewCurr('V', 'PR');
        Check('open[C:H1;p.F:=></H1/Yes;p.F:=/H1/Yes;p.C:H1/10000;] new[N:;C:;] read=[p.F:=></H1/No;p.N:/x=;p.C:/0;] PR[] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_FindNewCurr_View_PartNew()
    begin
        Initialize(); FindNewCurrViewPartNew();
    end;

    [Test]
    procedure HostNewTiming_FindNewCurr_View_Close()
    begin
        Initialize(); FindNewCurr('V', 'CL');
        Check('open[C:H1;p.F:=></H1/Yes;p.F:=/H1/Yes;p.C:H1/10000;] new[N:;C:;] close[]');
    end;

    [Test]
    procedure HostNewTiming_FindNewCurr_OpenNew_NewHostKeyPartLine()
    begin
        Initialize(); FindNewCurr('N', 'REP');
        Check('open[N:;C:;p.F:=><//No;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] new[N:;C:;] key[p.F:=><//No;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.F:=><//No;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] REP[I:N1;p.F:=><//No;p.N:N1/x=;p.C:N1/0;p.N:N1/x=;p.C:N1/0;p.N:N1/x=;p.C:N1/0;]h2l1 hno=N1[]h2l1 dump[proc:N1/10000/line/;C:N1;p.F:=>/N1/Yes;p.F:=/N1/Yes;p.C:N1/10000;]h2l2 d=line[]h2l2 close[]h2l2');
    end;

    [Test]
    procedure HostNewTiming_New_Edit_HostKey()
    begin
        Initialize(); NewOnly('E', 'K');
        Check('open[C:H1;] new[N:;C:;] K[p.N:/x=H1;p.N:/x=;p.N:/x=H1;p.N:/x=H1;p.N:/x=;p.N:/x=H1;] hno=N1[] dump[I:N1;proc:/0//;C:N1;p.N:N1/x=H1;p.N:N1/x=;p.N:N1/x=H1;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_New_Edit_HostField()
    begin
        Initialize(); NewOnly('E', 'NK');
        Check('open[C:H1;] new[N:;C:;] NK[I:;p.N:/x=H1;p.N:/x=;p.N:/x=H1;p.N:/x=H1;p.N:/x=;p.N:/x=H1;]h2l1 hno=[]h2l1 dump[proc:/0//;C:;p.N:/x=H1;p.N:/x=;p.N:/x=H1;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_New_Edit_HostAction()
    begin
        Initialize(); NewOnly('E', 'HA');
        Check('open[C:H1;] new[N:;C:;] HA[p.N:/x=H1;p.N:/x=;p.N:/x=H1;proc:/0//;] hno=[] dump[proc:/0//;] d=[I:;p.N:/x=H1;p.N:/x=;p.N:/x=H1;]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_New_Edit_PartAction()
    begin
        Initialize(); NewOnly('E', 'PA');
        Check('open[C:H1;] new[N:;C:;] PA[I:;p.N:/x=H1;p.N:/x=;p.N:/x=H1;act:/0//;p.N:/x=H1;p.N:/x=;p.N:/x=H1;]h2l1 hno=[]h2l1 dump[proc:/0//;C:;p.N:/x=H1;p.N:/x=;p.N:/x=H1;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_New_Edit_PartRead()
    begin
        Initialize(); NewOnly('E', 'PR');
        Check('open[C:H1;] new[N:;C:;] read=[I:;p.N:/x=H1;p.N:/x=;p.N:/x=H1;]h2l1 PR[]h2l1 hno=[]h2l1 dump[proc:/0//;C:;p.N:/x=H1;p.N:/x=;p.N:/x=H1;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_New_Edit_PartNew()
    begin
        Initialize(); NewOnly('E', 'PN');
        Check('open[C:H1;] new[N:;C:;] PN[I:;p.N:/x=H1;p.N:/x=;p.N:/x=H1;p.N:/x=H1;]h2l1 hno=[]h2l1 dump[proc:/0//;C:;p.N:/x=H1;p.N:/x=;p.N:/x=H1;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_New_Edit_Close()
    begin
        Initialize(); NewOnly('E', 'CL');
        Check('open[C:H1;] new[N:;C:;] close[]');
    end;

    [Test]
    procedure HostNewTiming_New_View_HostKey()
    begin
        Initialize(); NewOnly('V', 'K');
        Check('open[C:H1;] new[N:;C:;] K[p.N:/x=;p.N:/x=;] hno=N1[] dump[I:N1;proc:/0//;C:N1;p.N:N1/x=;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_New_View_HostField()
    begin
        Initialize(); NewOnly('V', 'NK');
        Check('open[C:H1;] new[N:;C:;] NK[p.N:/x=;p.N:/x=;] hno=[] dump[I:;proc:/0//;C:;p.N:/x=;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_New_View_HostAction()
    begin
        Initialize(); NewOnly('V', 'HA');
        Check('open[C:H1;] new[N:;C:;] HA[p.N:/x=;proc:/0//;] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_New_View_PartAction()
    begin
        Initialize(); NewOnly('V', 'PA');
        Check('open[C:H1;] new[N:;C:;] PA[p.N:/x=;act:/0//;p.N:/x=;] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_New_View_PartRead()
    begin
        Initialize(); NewOnly('V', 'PR');
        Check('open[C:H1;] new[N:;C:;] read=[p.N:/x=;] PR[] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_New_View_PartNew()
    begin
        Initialize(); NewViewPartNew();
    end;

    [Test]
    procedure HostNewTiming_New_View_Close()
    begin
        Initialize(); NewOnly('V', 'CL');
        Check('open[C:H1;] new[N:;C:;] close[]');
    end;

    [Test]
    procedure HostNewTiming_New_OpenNew_NewHostKeyPartLine()
    begin
        Initialize(); NewOnly('N', 'REP');
        Check('open[N:;C:;p.N:/x=;p.N:/x=;p.N:/x=;] new[N:;C:;] key[p.N:/x=;p.N:/x=;p.N:/x=;p.N:/x=;p.N:/x=;p.N:/x=;] REP[I:N1;p.N:N1/x=;p.N:N1/x=;p.N:N1/x=;]h2l1 hno=N1[]h2l1 dump[proc:N1/10000/line/;C:N1;]h2l2 d=line[]h2l2 close[]h2l2');
    end;

    [Test]
    procedure HostNewTiming_Curr_Edit_HostKey()
    begin
        Initialize(); CurrOnly('E', 'K');
        Check('open[C:H1;p.C:H1/10000;] new[N:;C:;] K[p.C:/0;p.C:/0;p.C:/0;p.C:/0;p.C:/0;p.C:/0;] hno=N1[] dump[I:N1;proc:/0//;C:N1;p.C:N1/0;p.C:N1/0;p.C:N1/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_Curr_Edit_HostField()
    begin
        Initialize(); CurrOnly('E', 'NK');
        Check('open[C:H1;p.C:H1/10000;] new[N:;C:;] NK[I:;p.C:/0;p.C:/0;p.C:/0;p.C:/0;p.C:/0;p.C:/0;]h2l1 hno=[]h2l1 dump[proc:/0//;C:;p.C:/0;p.C:/0;p.C:/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_Curr_Edit_HostAction()
    begin
        Initialize(); CurrOnly('E', 'HA');
        Check('open[C:H1;p.C:H1/10000;] new[N:;C:;] HA[p.C:/0;p.C:/0;p.C:/0;proc:/0//;] hno=[] dump[proc:/0//;] d=[I:;p.C:/0;p.C:/0;p.C:/0;]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_Curr_Edit_PartAction()
    begin
        Initialize(); CurrOnly('E', 'PA');
        Check('open[C:H1;p.C:H1/10000;] new[N:;C:;] PA[I:;p.C:/0;p.C:/0;p.C:/0;act:/0//;p.C:/0;p.C:/0;p.C:/0;]h2l1 hno=[]h2l1 dump[proc:/0//;C:;p.C:/0;p.C:/0;p.C:/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_Curr_Edit_PartRead()
    begin
        Initialize(); CurrOnly('E', 'PR');
        Check('open[C:H1;p.C:H1/10000;] new[N:;C:;] read=[I:;p.C:/0;p.C:/0;p.C:/0;]h2l1 PR[]h2l1 hno=[]h2l1 dump[proc:/0//;C:;p.C:/0;p.C:/0;p.C:/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_Curr_Edit_PartNew()
    begin
        Initialize(); CurrOnly('E', 'PN');
        Check('open[C:H1;p.C:H1/10000;] new[N:;C:;] PN[I:;p.C:/0;p.C:/0;p.C:/0;p.C:/0;]h2l1 hno=[]h2l1 dump[proc:/0//;C:;p.C:/0;p.C:/0;p.C:/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_Curr_Edit_Close()
    begin
        Initialize(); CurrOnly('E', 'CL');
        Check('open[C:H1;p.C:H1/10000;] new[N:;C:;] close[]');
    end;

    [Test]
    procedure HostNewTiming_Curr_View_HostKey()
    begin
        Initialize(); CurrOnly('V', 'K');
        Check('open[C:H1;p.C:H1/10000;] new[N:;C:;] K[p.C:/0;p.C:/0;] hno=N1[] dump[I:N1;proc:/0//;C:N1;p.C:N1/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_Curr_View_HostField()
    begin
        Initialize(); CurrOnly('V', 'NK');
        Check('open[C:H1;p.C:H1/10000;] new[N:;C:;] NK[p.C:/0;p.C:/0;] hno=[] dump[I:;proc:/0//;C:;p.C:/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_Curr_View_HostAction()
    begin
        Initialize(); CurrOnly('V', 'HA');
        Check('open[C:H1;p.C:H1/10000;] new[N:;C:;] HA[p.C:/0;proc:/0//;] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_Curr_View_PartAction()
    begin
        Initialize(); CurrOnly('V', 'PA');
        Check('open[C:H1;p.C:H1/10000;] new[N:;C:;] PA[p.C:/0;act:/0//;p.C:/0;] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_Curr_View_PartRead()
    begin
        Initialize(); CurrOnly('V', 'PR');
        Check('open[C:H1;p.C:H1/10000;] new[N:;C:;] read=[p.C:/0;] PR[] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_Curr_View_PartNew()
    begin
        Initialize(); CurrViewPartNew();
    end;

    [Test]
    procedure HostNewTiming_Curr_View_Close()
    begin
        Initialize(); CurrOnly('V', 'CL');
        Check('open[C:H1;p.C:H1/10000;] new[N:;C:;] close[]');
    end;

    [Test]
    procedure HostNewTiming_Curr_OpenNew_NewHostKeyPartLine()
    begin
        Initialize(); CurrOnly('N', 'REP');
        Check('open[N:;C:;p.C:/0;p.C:/0;p.C:/0;] new[N:;C:;] key[p.C:/0;p.C:/0;p.C:/0;p.C:/0;p.C:/0;p.C:/0;] REP[I:N1;p.C:N1/0;p.C:N1/0;p.C:N1/0;]h2l1 hno=N1[]h2l1 dump[proc:N1/10000/line/;C:N1;p.C:N1/10000;]h2l2 d=line[]h2l2 close[]h2l2');
    end;

    [Test]
    procedure HostNewTiming_NewCurr_Edit_HostKey()
    begin
        Initialize(); NewCurr('E', 'K');
        Check('open[C:H1;p.C:H1/10000;] new[N:;C:;] K[p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;] hno=N1[] dump[I:N1;proc:/0//;C:N1;p.N:N1/x=H1;p.C:N1/0;p.N:N1/x=;p.C:N1/0;p.N:N1/x=H1;p.C:N1/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_NewCurr_Edit_HostField()
    begin
        Initialize(); NewCurr('E', 'NK');
        Check('open[C:H1;p.C:H1/10000;] new[N:;C:;] NK[I:;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h2l1 hno=[]h2l1 dump[proc:/0//;C:;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_NewCurr_Edit_HostAction()
    begin
        Initialize(); NewCurr('E', 'HA');
        Check('open[C:H1;p.C:H1/10000;] new[N:;C:;] HA[p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;proc:/0//;] hno=[] dump[proc:/0//;] d=[I:;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_NewCurr_Edit_PartAction()
    begin
        Initialize(); NewCurr('E', 'PA');
        Check('open[C:H1;p.C:H1/10000;] new[N:;C:;] PA[I:;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;act:/0//;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h2l1 hno=[]h2l1 dump[proc:/0//;C:;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_NewCurr_Edit_PartRead()
    begin
        Initialize(); NewCurr('E', 'PR');
        Check('open[C:H1;p.C:H1/10000;] new[N:;C:;] read=[I:;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h2l1 PR[]h2l1 hno=[]h2l1 dump[proc:/0//;C:;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_NewCurr_Edit_PartNew()
    begin
        Initialize(); NewCurr('E', 'PN');
        Check('open[C:H1;p.C:H1/10000;] new[N:;C:;] PN[I:;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;p.N:/x=H1;p.C:/0;]h2l1 hno=[]h2l1 dump[proc:/0//;C:;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_NewCurr_Edit_Close()
    begin
        Initialize(); NewCurr('E', 'CL');
        Check('open[C:H1;p.C:H1/10000;] new[N:;C:;] close[]');
    end;

    [Test]
    procedure HostNewTiming_NewCurr_View_HostKey()
    begin
        Initialize(); NewCurr('V', 'K');
        Check('open[C:H1;p.C:H1/10000;] new[N:;C:;] K[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hno=N1[] dump[I:N1;proc:/0//;C:N1;p.N:N1/x=;p.C:N1/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_NewCurr_View_HostField()
    begin
        Initialize(); NewCurr('V', 'NK');
        Check('open[C:H1;p.C:H1/10000;] new[N:;C:;] NK[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hno=[] dump[I:;proc:/0//;C:;p.N:/x=;p.C:/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_NewCurr_View_HostAction()
    begin
        Initialize(); NewCurr('V', 'HA');
        Check('open[C:H1;p.C:H1/10000;] new[N:;C:;] HA[p.N:/x=;p.C:/0;proc:/0//;] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_NewCurr_View_PartAction()
    begin
        Initialize(); NewCurr('V', 'PA');
        Check('open[C:H1;p.C:H1/10000;] new[N:;C:;] PA[p.N:/x=;p.C:/0;act:/0//;p.N:/x=;p.C:/0;] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_NewCurr_View_PartRead()
    begin
        Initialize(); NewCurr('V', 'PR');
        Check('open[C:H1;p.C:H1/10000;] new[N:;C:;] read=[p.N:/x=;p.C:/0;] PR[] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_NewCurr_View_PartNew()
    begin
        Initialize(); NewCurrViewPartNew();
    end;

    [Test]
    procedure HostNewTiming_NewCurr_View_Close()
    begin
        Initialize(); NewCurr('V', 'CL');
        Check('open[C:H1;p.C:H1/10000;] new[N:;C:;] close[]');
    end;

    [Test]
    procedure HostNewTiming_NewCurr_OpenNew_NewHostKeyPartLine()
    begin
        Initialize(); NewCurr('N', 'REP');
        Check('open[N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] new[N:;C:;] key[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] REP[I:N1;p.N:N1/x=;p.C:N1/0;p.N:N1/x=;p.C:N1/0;p.N:N1/x=;p.C:N1/0;]h2l1 hno=N1[]h2l1 dump[proc:N1/10000/line/;C:N1;p.C:N1/10000;]h2l2 d=line[]h2l2 close[]h2l2');
    end;
    local procedure OnNewOnly(Mode: Code[1]; Call: Code[10])
    var
        P: TestPage "HNT HPN";
    begin
        case Mode of 'E': P.OpenEdit(); 'V': P.OpenView(); end;
        Step('open'); P.New(); Step('new');
        case Call of 'K': P.NoCtl.SetValue('N1'); 'HA': P.DumpAct.Invoke(); 'PA': P.Lines.DumpAct.Invoke(); end;
        if Call <> 'CL' then begin
            Step(Call); Step('hno=' + P.NoCtl.Value()); P.DumpAct.Invoke(); Step('dump'); Step('d=' + P.Lines.DescrCtl.Value());
        end;
        P.Close(); Step('close');
    end;

    local procedure SubscriberOnly(Mode: Code[1]; Call: Code[10])
    var
        P: TestPage "HNT HPS";
    begin
        case Mode of 'E': P.OpenEdit(); 'V': P.OpenView(); end;
        Step('open'); P.New(); Step('new');
        case Call of 'K': P.NoCtl.SetValue('N1'); 'HA': P.DumpAct.Invoke(); 'PA': P.Lines.DumpAct.Invoke(); end;
        if Call <> 'CL' then begin
            Step(Call); Step('hno=' + P.NoCtl.Value()); P.DumpAct.Invoke(); Step('dump'); Step('d=' + P.Lines.DescrCtl.Value());
        end;
        P.Close(); Step('close');
    end;

    [Test]
    procedure HostNewTiming_OnNewRecordOnly_View_HostKey()
    begin
        Initialize(); OnNewOnly('V', 'K');
        Check('open[C:H1;] new[N:;C:;] K[p.N:/x=;p.N:/x=;] hno=N1[] dump[I:N1;proc:/0//;C:N1;p.N:N1/x=;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_OnNewRecordOnly_View_HostAction()
    begin
        Initialize(); OnNewOnly('V', 'HA');
        Check('open[C:H1;] new[N:;C:;] HA[p.N:/x=;proc:/0//;] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_OnNewRecordOnly_View_PartAction()
    begin
        Initialize(); OnNewOnly('V', 'PA');
        Check('open[C:H1;] new[N:;C:;] PA[p.N:/x=;act:/0//;p.N:/x=;] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_OnNewRecordOnly_View_Close()
    begin
        Initialize(); OnNewOnly('V', 'CL');
        Check('open[C:H1;] new[N:;C:;] close[]');
    end;

    [Test]
    procedure HostNewTiming_SubscriberOnly_View_HostKey()
    begin
        Initialize(); SubscriberOnly('V', 'K');
        Check('open[C:H1;] new[N:;C:;] K[s.N:/x=;s.N:/x=;] hno=N1[] dump[I:N1;proc:/0//;C:N1;s.N:N1/x=;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_SubscriberOnly_View_HostAction()
    begin
        Initialize(); SubscriberOnly('V', 'HA');
        Check('open[C:H1;] new[N:;C:;] HA[s.N:/x=;proc:/0//;] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_SubscriberOnly_View_PartAction()
    begin
        Initialize(); SubscriberOnly('V', 'PA');
        Check('open[C:H1;] new[N:;C:;] PA[s.N:/x=;act:/0//;s.N:/x=;] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_SubscriberOnly_View_Close()
    begin
        Initialize(); SubscriberOnly('V', 'CL');
        Check('open[C:H1;] new[N:;C:;] close[]');
    end;

    [Test]
    procedure HostNewTiming_SubscriberOnly_Edit_HostKey()
    begin
        Initialize(); SubscriberOnly('E', 'K');
        Check('open[C:H1;] new[N:;C:;] K[s.N:/x=H1;s.N:/x=;s.N:/x=H1;s.N:/x=H1;s.N:/x=;s.N:/x=H1;] hno=N1[] dump[I:N1;proc:/0//;C:N1;s.N:N1/x=H1;s.N:N1/x=;s.N:N1/x=H1;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_SubscriberOnly_Edit_HostAction()
    begin
        Initialize(); SubscriberOnly('E', 'HA');
        Check('open[C:H1;] new[N:;C:;] HA[s.N:/x=H1;s.N:/x=;s.N:/x=H1;proc:/0//;] hno=[] dump[proc:/0//;] d=[I:;s.N:/x=H1;s.N:/x=;s.N:/x=H1;]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_SubscriberOnly_Edit_PartAction()
    begin
        Initialize(); SubscriberOnly('E', 'PA');
        Check('open[C:H1;] new[N:;C:;] PA[I:;s.N:/x=H1;s.N:/x=;s.N:/x=H1;act:/0//;s.N:/x=H1;s.N:/x=;s.N:/x=H1;]h2l1 hno=[]h2l1 dump[proc:/0//;C:;s.N:/x=H1;s.N:/x=;s.N:/x=H1;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_SubscriberOnly_Edit_Close()
    begin
        Initialize(); SubscriberOnly('E', 'CL');
        Check('open[C:H1;] new[N:;C:;] close[]');
    end;

    local procedure FactBox(Call: Code[10])
    var
        P: TestPage "HNT HFB";
    begin
        P.OpenView(); Step('open'); P.New(); Step('new');
        case Call of 'K': P.NoCtl.SetValue('N1'); 'HA': P.DumpAct.Invoke(); 'PA': P.Lines.DumpAct.Invoke(); end;
        if Call <> 'CL' then begin
            Step(Call); Step('hno=' + P.NoCtl.Value()); P.DumpAct.Invoke(); Step('dump'); Step('d=' + P.Lines.DescrCtl.Value());
        end;
        P.Close(); Step('close');
    end;

    local procedure PartPageNotEditable(Call: Code[10])
    var
        P: TestPage "HNT HP1";
    begin
        P.OpenView(); Step('open'); P.New(); Step('new');
        case Call of 'K': P.NoCtl.SetValue('N1'); 'HA': P.DumpAct.Invoke(); 'PA': P.Lines.DumpAct.Invoke(); end;
        if Call <> 'CL' then begin
            Step(Call); Step('hno=' + P.NoCtl.Value()); P.DumpAct.Invoke(); Step('dump'); Step('d=' + P.Lines.DescrCtl.Value());
        end;
        P.Close(); Step('close');
    end;

    local procedure PartInsertNotAllowed(Call: Code[10])
    var
        P: TestPage "HNT HP2";
    begin
        P.OpenView(); Step('open'); P.New(); Step('new');
        case Call of 'K': P.NoCtl.SetValue('N1'); 'HA': P.DumpAct.Invoke(); 'PA': P.Lines.DumpAct.Invoke(); end;
        if Call <> 'CL' then begin
            Step(Call); Step('hno=' + P.NoCtl.Value()); P.DumpAct.Invoke(); Step('dump'); Step('d=' + P.Lines.DescrCtl.Value());
        end;
        P.Close(); Step('close');
    end;

    local procedure ControlNotEditable(Call: Code[10])
    var
        P: TestPage "HNT HCE";
    begin
        P.OpenView(); Step('open'); P.New(); Step('new');
        case Call of 'K': P.NoCtl.SetValue('N1'); 'HA': P.DumpAct.Invoke(); 'PA': P.Lines.DumpAct.Invoke(); end;
        if Call <> 'CL' then begin
            Step(Call); Step('hno=' + P.NoCtl.Value()); P.DumpAct.Invoke(); Step('dump'); Step('d=' + P.Lines.DescrCtl.Value());
        end;
        P.Close(); Step('close');
    end;

    [Test]
    procedure HostNewTiming_FactBox_View_HostKey()
    begin
        Initialize(); FactBox('K');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] K[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hno=N1[] dump[I:N1;proc:/0//;C:N1;p.N:N1/x=;p.C:N1/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_FactBox_View_HostAction()
    begin
        Initialize(); FactBox('HA');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] HA[p.N:/x=;p.C:/0;proc:/0//;] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_FactBox_View_PartAction()
    begin
        Initialize(); FactBox('PA');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] PA[p.N:/x=;p.C:/0;act:/0//;p.N:/x=;p.C:/0;] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_FactBox_View_Close()
    begin
        Initialize(); FactBox('CL');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] close[]');
    end;

    [Test]
    procedure HostNewTiming_ControlNotEditable_View_HostKey()
    begin
        Initialize(); ControlNotEditable('K');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] K[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hno=N1[] dump[I:N1;proc:/0//;C:N1;p.N:N1/x=;p.C:N1/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_ControlNotEditable_View_HostAction()
    begin
        Initialize(); ControlNotEditable('HA');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] HA[p.N:/x=;p.C:/0;proc:/0//;] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_ControlNotEditable_View_PartAction()
    begin
        Initialize(); ControlNotEditable('PA');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] PA[p.N:/x=;p.C:/0;act:/0//;p.N:/x=;p.C:/0;] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_ControlNotEditable_View_Close()
    begin
        Initialize(); ControlNotEditable('CL');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] close[]');
    end;

    [Test]
    procedure HostNewTiming_PartPageNotEditable_View_HostKey()
    begin
        Initialize(); PartPageNotEditable('K');
        Check('open[C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] K[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hno=N1[] dump[I:N1;proc:/0//;C:N1;p.N:N1/x=;p.C:N1/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_PartPageNotEditable_View_HostAction()
    begin
        Initialize(); PartPageNotEditable('HA');
        Check('open[C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] HA[p.N:/x=;p.C:/0;proc:/0//;] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_PartPageNotEditable_View_PartAction()
    begin
        Initialize(); PartPageNotEditable('PA');
        Check('open[C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] PA[p.N:/x=;p.C:/0;act:/0//;p.N:/x=;p.C:/0;] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_PartPageNotEditable_View_Close()
    begin
        Initialize(); PartPageNotEditable('CL');
        Check('open[C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] close[]');
    end;

    [Test]
    procedure HostNewTiming_PartInsertNotAllowed_View_HostKey()
    begin
        Initialize(); PartInsertNotAllowed('K');
        Check('open[C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] K[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hno=N1[] dump[I:N1;proc:/0//;C:N1;p.N:N1/x=;p.C:N1/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_PartInsertNotAllowed_View_HostAction()
    begin
        Initialize(); PartInsertNotAllowed('HA');
        Check('open[C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] HA[p.N:/x=;p.C:/0;proc:/0//;] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_PartInsertNotAllowed_View_PartAction()
    begin
        Initialize(); PartInsertNotAllowed('PA');
        Check('open[C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] PA[p.N:/x=;p.C:/0;act:/0//;p.N:/x=;p.C:/0;] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_PartInsertNotAllowed_View_Close()
    begin
        Initialize(); PartInsertNotAllowed('CL');
        Check('open[C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] close[]');
    end;

    local procedure ReadListPlus()
    var
        P: TestPage "HNT LP";
    begin
        P.OpenEdit(); Step('open'); P.New(); Step('new');
        Step('read=' + P.Lines.DescrCtl.Value()); Step('hno=' + P.NoCtl.Value()); P.DumpAct.Invoke(); Step('dump');
        P.Close(); Step('close');
    end;

    local procedure ReadList()
    var
        P: TestPage "HNT List";
    begin
        P.OpenEdit(); Step('open'); P.New(); Step('new');
        Step('read=' + P.Lines.DescrCtl.Value()); Step('hno=' + P.NoCtl.Value()); P.DumpAct.Invoke(); Step('dump');
        P.Close(); Step('close');
    end;

    local procedure ReadWorksheet()
    var
        P: TestPage "HNT Ws";
    begin
        P.OpenEdit(); Step('open'); P.New(); Step('new');
        Step('read=' + P.Lines.DescrCtl.Value()); Step('hno=' + P.NoCtl.Value()); P.DumpAct.Invoke(); Step('dump');
        P.Close(); Step('close');
    end;

    local procedure ReadConstLink()
    var
        P: TestPage "HNT HConst";
    begin
        P.OpenEdit(); Step('open'); P.New(); Step('new');
        Step('read=' + P.Lines.DescrCtl.Value()); Step('hno=' + P.NoCtl.Value()); P.DumpAct.Invoke(); Step('dump');
        P.Close(); Step('close');
    end;

    local procedure ReadFilterLink()
    var
        P: TestPage "HNT HFilt";
    begin
        P.OpenEdit(); Step('open'); P.New(); Step('new');
        Step('read=' + P.Lines.DescrCtl.Value()); Step('hno=' + P.NoCtl.Value()); P.DumpAct.Invoke(); Step('dump');
        P.Close(); Step('close');
    end;

    local procedure Hidden(Mode: Code[1]; Call: Code[10])
    var
        P: TestPage "HNT HVis";
    begin
        case Mode of 'E': P.OpenEdit(); 'V': P.OpenView(); end;
        Step('open'); P.New(); Step('new');
        if Call = 'NK' then begin
            P.NameCtl.SetValue('x'); Step('NK');
        end;
        P.Close(); Step('close');
    end;

    [Test]
    procedure HostNewTiming_ListPlus_Edit_PartRead()
    begin
        Initialize(); ReadListPlus();
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] read=[I:;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h2l1 hno=[]h2l1 dump[proc:/0//;C:;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_Worksheet_Edit_PartRead()
    begin
        Initialize(); ReadWorksheet();
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] read=[I:;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h2l1 hno=[]h2l1 dump[proc:/0//;C:;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_List_Edit_PartRead()
    begin
        Initialize(); ReadList();
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] read=[p.N:/x=;p.C:/0;] hno=[] dump[proc:/0//;C:H1;N:;C:;p.N:/x=;p.C:/0;] close[]');
    end;

    [Test]
    procedure HostNewTiming_ConstLink_Edit_PartRead()
    begin
        Initialize(); ReadConstLink();
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] read=L1[I:;]h2l1 hno=[]h2l1 dump[proc:H1/10000/L1/A;C:;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_FilterLink_Edit_PartRead()
    begin
        Initialize(); ReadFilterLink();
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] read=L1[I:;]h2l1 hno=[]h2l1 dump[proc:H1/10000/L1/A;C:;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_Hidden_View_HostField()
    begin
        Initialize(); Hidden('V', 'NK');
        Check('open[C:H1;] new[N:;C:;] NK[] close[I:;]h2l1');
    end;

    [Test]
    procedure HostNewTiming_Hidden_View_Close()
    begin
        Initialize(); Hidden('V', 'CL');
        Check('open[C:H1;] new[N:;C:;] close[]');
    end;

    [Test]
    procedure HostNewTiming_Hidden_Edit_HostField()
    begin
        Initialize(); Hidden('E', 'NK');
        Check('open[C:H1;] new[N:;C:;] NK[I:;]h2l1 close[]h2l1');
    end;

    local procedure EditableVar(Mode: Code[1]; Call: Code[10]; Flag: Boolean)
    var
        P: TestPage "HNT HEVar";
    begin
        Log.SetFlag(Flag);
        case Mode of 'E': P.OpenEdit(); 'V': P.OpenView(); end;
        Step('open'); P.New(); Step('new');
        case Call of 'K': P.NoCtl.SetValue('N1'); 'HA': P.DumpAct.Invoke(); 'PA': P.Lines.DumpAct.Invoke(); end;
        if Call <> 'CL' then begin
            Step(Call); Step('hno=' + P.NoCtl.Value()); P.DumpAct.Invoke(); Step('dump'); Step('d=' + P.Lines.DescrCtl.Value());
        end;
        P.Close(); Step('close');
    end;

    local procedure GroupNotEditable(Mode: Code[1]; Call: Code[10])
    var
        P: TestPage "HNT HGrp";
    begin
        case Mode of 'E': P.OpenEdit(); 'V': P.OpenView(); end;
        Step('open'); P.New(); Step('new');
        case Call of 'K': P.NoCtl.SetValue('N1'); 'HA': P.DumpAct.Invoke(); 'PA': P.Lines.DumpAct.Invoke(); end;
        if Call <> 'CL' then begin
            Step(Call); Step('hno=' + P.NoCtl.Value()); P.DumpAct.Invoke(); Step('dump'); Step('d=' + P.Lines.DescrCtl.Value());
        end;
        P.Close(); Step('close');
    end;

    // The part starts invisible; "ShowAct" makes it visible.
    local procedure VisibleVar(Mode: Code[1]; Call: Code[10])
    var
        P: TestPage "HNT HVVar";
    begin
        case Mode of 'E': P.OpenEdit(); 'V': P.OpenView(); end;
        Step('open'); P.New(); Step('new');
        case Call of
            'K': begin P.NoCtl.SetValue('N1'); Step('K'); end;
            'HA': begin P.DumpAct.Invoke(); Step('HA'); end;
            'NK': begin P.NameCtl.SetValue('x'); Step('NK'); end;
            'SHPA': begin P.ShowAct.Invoke(); Step('show'); P.Lines.DumpAct.Invoke(); Step('PA'); end;
            'KSHPR': begin P.NoCtl.SetValue('N1'); Step('K'); P.ShowAct.Invoke(); Step('show'); Step('read=' + P.Lines.DescrCtl.Value()); end;
            'HASHPA': begin P.DumpAct.Invoke(); Step('HA'); P.ShowAct.Invoke(); Step('show'); P.Lines.DumpAct.Invoke(); Step('PA'); end;
        end;
        if Call <> 'CL' then begin
            Step('hno=' + P.NoCtl.Value()); P.DumpAct.Invoke(); Step('dump');
        end;
        P.Close(); Step('close');
    end;

    [Test]
    procedure HostNewTiming_EditableVarFalse_Edit_HostKey()
    begin
        Initialize(); EditableVar('E', 'K', false);
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] K[p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;] hno=N1[] dump[I:N1;proc:/0//;C:N1;p.N:N1/x=H1;p.C:N1/0;p.N:N1/x=;p.C:N1/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_EditableVarFalse_Edit_HostAction()
    begin
        Initialize(); EditableVar('E', 'HA', false);
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] HA[p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;proc:/0//;] hno=[] dump[proc:/0//;] d=[I:;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_EditableVarFalse_Edit_PartAction()
    begin
        Initialize(); EditableVar('E', 'PA', false);
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] PA[I:;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;act:/0//;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;]h2l1 hno=[]h2l1 dump[proc:/0//;C:;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_EditableVarFalse_Edit_Close()
    begin
        Initialize(); EditableVar('E', 'CL', false);
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] close[]');
    end;

    [Test]
    procedure HostNewTiming_EditableVarFalse_View_HostKey()
    begin
        Initialize(); EditableVar('V', 'K', false);
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] K[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hno=N1[] dump[I:N1;proc:/0//;C:N1;p.N:N1/x=;p.C:N1/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_EditableVarFalse_View_HostAction()
    begin
        Initialize(); EditableVar('V', 'HA', false);
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] HA[p.N:/x=;p.C:/0;proc:/0//;] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_EditableVarFalse_View_PartAction()
    begin
        Initialize(); EditableVar('V', 'PA', false);
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] PA[p.N:/x=;p.C:/0;act:/0//;p.N:/x=;p.C:/0;] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_EditableVarFalse_View_Close()
    begin
        Initialize(); EditableVar('V', 'CL', false);
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] close[]');
    end;

    [Test]
    procedure HostNewTiming_EditableVarTrue_Edit_HostKey()
    begin
        Initialize(); EditableVar('E', 'K', true);
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] K[p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;] hno=N1[] dump[I:N1;proc:/0//;C:N1;p.N:N1/x=H1;p.C:N1/0;p.N:N1/x=;p.C:N1/0;p.N:N1/x=H1;p.C:N1/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_EditableVarTrue_Edit_HostAction()
    begin
        Initialize(); EditableVar('E', 'HA', true);
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] HA[p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;proc:/0//;] hno=[] dump[proc:/0//;] d=[I:;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_EditableVarTrue_View_HostKey()
    begin
        Initialize(); EditableVar('V', 'K', true);
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] K[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hno=N1[] dump[I:N1;proc:/0//;C:N1;p.N:N1/x=;p.C:N1/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_EditableVarTrue_View_HostAction()
    begin
        Initialize(); EditableVar('V', 'HA', true);
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] HA[p.N:/x=;p.C:/0;proc:/0//;] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_GroupNotEditable_Edit_HostKey()
    begin
        Initialize(); GroupNotEditable('E', 'K');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] K[p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;] hno=N1[] dump[I:N1;proc:/0//;C:N1;p.N:N1/x=H1;p.C:N1/0;p.N:N1/x=;p.C:N1/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_GroupNotEditable_Edit_HostAction()
    begin
        Initialize(); GroupNotEditable('E', 'HA');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] HA[p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;proc:/0//;] hno=[] dump[proc:/0//;] d=[I:;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_GroupNotEditable_Edit_PartAction()
    begin
        Initialize(); GroupNotEditable('E', 'PA');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] PA[I:;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;act:/0//;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;]h2l1 hno=[]h2l1 dump[proc:/0//;C:;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_GroupNotEditable_Edit_Close()
    begin
        Initialize(); GroupNotEditable('E', 'CL');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] close[]');
    end;

    [Test]
    procedure HostNewTiming_GroupNotEditable_View_HostKey()
    begin
        Initialize(); GroupNotEditable('V', 'K');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] K[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hno=N1[] dump[I:N1;proc:/0//;C:N1;p.N:N1/x=;p.C:N1/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_GroupNotEditable_View_HostAction()
    begin
        Initialize(); GroupNotEditable('V', 'HA');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] HA[p.N:/x=;p.C:/0;proc:/0//;] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_GroupNotEditable_View_PartAction()
    begin
        Initialize(); GroupNotEditable('V', 'PA');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] PA[p.N:/x=;p.C:/0;act:/0//;p.N:/x=;p.C:/0;] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_GroupNotEditable_View_Close()
    begin
        Initialize(); GroupNotEditable('V', 'CL');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] close[]');
    end;

    [Test]
    procedure HostNewTiming_VisibleVar_Edit_HostKey()
    begin
        Initialize(); VisibleVar('E', 'K');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] K[p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;] hno=N1[] dump[I:N1;proc:/0//;C:N1;p.N:N1/x=H1;p.C:N1/0;p.N:N1/x=;p.C:N1/0;p.N:N1/x=H1;p.C:N1/0;]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_VisibleVar_Edit_HostAction()
    begin
        Initialize(); VisibleVar('E', 'HA');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] HA[p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;proc:/0//;] hno=[] dump[proc:/0//;] close[]');
    end;

    [Test]
    procedure HostNewTiming_VisibleVar_Edit_Close()
    begin
        Initialize(); VisibleVar('E', 'CL');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] close[]');
    end;

    [Test]
    procedure HostNewTiming_VisibleVar_Edit_ShowPartAction()
    begin
        Initialize(); VisibleVar('E', 'SHPA');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] show[p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;] PA[I:;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;act:/0//;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h2l1 hno=[]h2l1 dump[proc:/0//;C:;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_VisibleVar_Edit_HostKeyShowPartRead()
    begin
        Initialize(); VisibleVar('E', 'KSHPR');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] K[p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;] show[I:N1;p.N:N1/x=H1;p.C:N1/0;p.N:N1/x=;p.C:N1/0;p.N:N1/x=H1;p.C:N1/0;C:N1;p.N:N1/x=H1;p.C:N1/0;p.N:N1/x=;p.C:N1/0;p.N:N1/x=H1;p.C:N1/0;]h2l1 read=[]h2l1 hno=N1[]h2l1 dump[proc:N1/0//;C:N1;p.N:N1/x=H1;p.C:N1/0;p.N:N1/x=;p.C:N1/0;p.N:N1/x=H1;p.C:N1/0;]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_VisibleVar_Edit_HostActionShowPartAction()
    begin
        Initialize(); VisibleVar('E', 'HASHPA');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] HA[p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;proc:/0//;] show[p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;] PA[I:;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;act:/0//;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h2l1 hno=[]h2l1 dump[proc:/0//;C:;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_VisibleVar_Edit_HostField()
    begin
        Initialize(); VisibleVar('E', 'NK');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] NK[I:;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h2l1 hno=[]h2l1 dump[proc:/0//;C:;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_VisibleVar_View_HostKey()
    begin
        Initialize(); VisibleVar('V', 'K');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] K[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hno=N1[] dump[I:N1;proc:/0//;C:N1;p.N:N1/x=;p.C:N1/0;]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_VisibleVar_View_HostAction()
    begin
        Initialize(); VisibleVar('V', 'HA');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] HA[p.N:/x=;p.C:/0;proc:/0//;] hno=[] dump[proc:/0//;] close[]');
    end;

    [Test]
    procedure HostNewTiming_VisibleVar_View_Close()
    begin
        Initialize(); VisibleVar('V', 'CL');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] close[]');
    end;

    [Test]
    procedure HostNewTiming_VisibleVar_View_ShowPartAction()
    begin
        Initialize(); VisibleVar('V', 'SHPA');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] show[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] PA[act:/0//;p.N:/x=;p.C:/0;] hno=[] dump[proc:/0//;] close[]');
    end;

    [Test]
    procedure HostNewTiming_VisibleVar_View_HostKeyShowPartRead()
    begin
        Initialize(); VisibleVar('V', 'KSHPR');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] K[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] show[I:N1;p.N:N1/x=;p.C:N1/0;C:N1;p.N:N1/x=;p.C:N1/0;]h2l1 read=[]h2l1 hno=N1[]h2l1 dump[proc:N1/0//;C:N1;p.N:N1/x=;p.C:N1/0;]h2l1 close[]h2l1');
    end;

    [Test]
    procedure HostNewTiming_VisibleVar_View_HostActionShowPartAction()
    begin
        Initialize(); VisibleVar('V', 'HASHPA');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] HA[p.N:/x=;p.C:/0;proc:/0//;] show[p.N:/x=;p.C:/0;] PA[act:/0//;p.N:/x=;p.C:/0;] hno=[] dump[proc:/0//;] close[]');
    end;

    [Test]
    procedure HostNewTiming_VisibleVar_View_HostField()
    begin
        Initialize(); VisibleVar('V', 'NK');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] NK[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hno=[] dump[I:;proc:/0//;C:;p.N:/x=;p.C:/0;]h2l1 close[]h2l1');
    end;

    local procedure TwoLinks(Mode: Code[1]; Call: Code[10])
    var
        P: TestPage "HNT HL2";
    begin
        case Mode of 'E': P.OpenEdit(); 'V': P.OpenView(); end;
        Step('open'); P.New(); Step('new');
        case Call of 'K': P.NoCtl.SetValue('N1'); 'HA': P.DumpAct.Invoke(); end;
        Step(Call); Step('hno=' + P.NoCtl.Value()); P.DumpAct.Invoke(); Step('dump'); Step('d=' + P.Lines.DescrCtl.Value());
        P.Close(); Step('close');
    end;

    local procedure ConstAndFieldLink(Mode: Code[1]; Call: Code[10])
    var
        P: TestPage "HNT HL2C";
    begin
        case Mode of 'E': P.OpenEdit(); 'V': P.OpenView(); end;
        Step('open'); P.New(); Step('new');
        case Call of 'K': P.NoCtl.SetValue('N1'); 'HA': P.DumpAct.Invoke(); end;
        Step(Call); Step('hno=' + P.NoCtl.Value()); P.DumpAct.Invoke(); Step('dump'); Step('d=' + P.Lines.DescrCtl.Value());
        P.Close(); Step('close');
    end;

    local procedure ThreeLinks(Mode: Code[1]; Call: Code[10])
    var
        P: TestPage "HNT HL3";
    begin
        case Mode of 'E': P.OpenEdit(); 'V': P.OpenView(); end;
        Step('open'); P.New(); Step('new');
        case Call of 'K': P.NoCtl.SetValue('N1'); 'HA': P.DumpAct.Invoke(); end;
        Step(Call); Step('hno=' + P.NoCtl.Value()); P.DumpAct.Invoke(); Step('dump'); Step('d=' + P.Lines.DescrCtl.Value());
        P.Close(); Step('close');
    end;

    // The log of a host key typed and of a host action, the same for two and three link lines.
    local procedure CheckLinksEditKey()
    begin
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] K[p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;] hno=N1[] dump[I:N1;proc:/0//;C:N1;p.N:N1/x=H1;p.C:N1/0;p.N:N1/x=;p.C:N1/0;p.N:N1/x=H1;p.C:N1/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    local procedure CheckLinksEditAction()
    begin
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] HA[p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;proc:/0//;] hno=[] dump[proc:/0//;] d=[I:;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h2l1 close[]h2l1');
    end;

    local procedure CheckLinksViewKey()
    begin
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] K[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hno=N1[] dump[I:N1;proc:/0//;C:N1;p.N:N1/x=;p.C:N1/0;]h2l1 d=[]h2l1 close[]h2l1');
    end;

    local procedure CheckLinksViewAction()
    begin
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] new[N:;C:;] HA[p.N:/x=;p.C:/0;proc:/0//;] hno=[] dump[proc:/0//;] d=[] close[]');
    end;

    [Test]
    procedure HostNewTiming_TwoLinks_Edit_HostKey()
    begin
        Initialize(); TwoLinks('E', 'K'); CheckLinksEditKey();
    end;

    [Test]
    procedure HostNewTiming_TwoLinks_Edit_HostAction()
    begin
        Initialize(); TwoLinks('E', 'HA'); CheckLinksEditAction();
    end;

    [Test]
    procedure HostNewTiming_TwoLinks_View_HostKey()
    begin
        Initialize(); TwoLinks('V', 'K'); CheckLinksViewKey();
    end;

    [Test]
    procedure HostNewTiming_TwoLinks_View_HostAction()
    begin
        Initialize(); TwoLinks('V', 'HA'); CheckLinksViewAction();
    end;

    [Test]
    procedure HostNewTiming_ConstAndFieldLink_Edit_HostKey()
    begin
        Initialize(); ConstAndFieldLink('E', 'K'); CheckLinksEditKey();
    end;

    [Test]
    procedure HostNewTiming_ConstAndFieldLink_Edit_HostAction()
    begin
        Initialize(); ConstAndFieldLink('E', 'HA'); CheckLinksEditAction();
    end;

    [Test]
    procedure HostNewTiming_ConstAndFieldLink_View_HostKey()
    begin
        Initialize(); ConstAndFieldLink('V', 'K'); CheckLinksViewKey();
    end;

    [Test]
    procedure HostNewTiming_ConstAndFieldLink_View_HostAction()
    begin
        Initialize(); ConstAndFieldLink('V', 'HA'); CheckLinksViewAction();
    end;

    [Test]
    procedure HostNewTiming_ThreeLinks_Edit_HostKey()
    begin
        Initialize(); ThreeLinks('E', 'K'); CheckLinksEditKey();
    end;

    [Test]
    procedure HostNewTiming_ThreeLinks_Edit_HostAction()
    begin
        Initialize(); ThreeLinks('E', 'HA'); CheckLinksEditAction();
    end;

    [Test]
    procedure HostNewTiming_ThreeLinks_View_HostKey()
    begin
        Initialize(); ThreeLinks('V', 'K'); CheckLinksViewKey();
    end;

    [Test]
    procedure HostNewTiming_ThreeLinks_View_HostAction()
    begin
        Initialize(); ThreeLinks('V', 'HA'); CheckLinksViewAction();
    end;

    [Test]
    procedure HostNewTiming_MovedNextL_Edit_Dump()
    begin
        InitTwoHosts(true); MoveHost('E', false, 'D');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;]h2l2 new[N:;C:;]h2l2 move[p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;next=1/H1;]h2l2 hno=[]h2l2 PA[I:;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;act:/0//;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h3l2 dump[proc:/0//;C:;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h3l2 d=[]h3l2 close[]h3l2');
    end;

    [Test]
    procedure HostNewTiming_MovedNextN_Edit_Dump()
    begin
        InitTwoHosts(false); MoveHost('E', false, 'D');
        Check('open[p.O;C:H1;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;]h2l0 new[N:;C:;]h2l0 move[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;next=1/H1;]h2l0 hno=[]h2l0 PA[I:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;act:/0//;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;]h3l0 dump[proc:/0//;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;]h3l0 d=[]h3l0 close[]h3l0');
    end;

    [Test]
    procedure HostNewTiming_MovedLastL_Edit_Dump()
    begin
        InitTwoHosts(true); MoveHost('E', true, 'D');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;]h2l2 new[N:;C:;]h2l2 move[p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;last=Yes/H2;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h2l2 hno=H2[]h2l2 PA[I:H2;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;act:/0//;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;]h2l2 dump[]h2l2 d=[]h2l2 close[]h2l2');
    end;

    [Test]
    procedure HostNewTiming_MovedLastN_Edit_Dump()
    begin
        InitTwoHosts(false); MoveHost('E', true, 'D');
        Check('open[p.O;C:H1;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;]h2l0 new[N:;C:;]h2l0 move[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;last=Yes/H2;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;]h2l0 hno=H2[]h2l0 PA[I:H2;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;act:/0//;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;]h2l0 dump[]h2l0 d=[]h2l0 close[]h2l0');
    end;

    [Test]
    procedure HostNewTiming_MovedNextL_Edit_PartAction()
    begin
        InitTwoHosts(true); MoveHost('E', false, 'PA');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;]h2l2 new[N:;C:;]h2l2 PA0[I:;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;act:/0//;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h3l2 move[next=1/H1;C:H1;p.R:H1/10000;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;p.N:H1/x=H1;p.C:H1/0;]h3l2 hno=H1[]h3l2 PA[p.R:H1/0;act:H1/0//;p.R:H1/10000;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;p.N:H1/x=H1;p.C:H1/0;]h3l2 dump[proc:H1/0//;C:H1;p.R:H1/10000;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;p.N:H1/x=H1;p.C:H1/0;]h3l2 d=[]h3l2 close[]h3l2');
    end;

    [Test]
    procedure HostNewTiming_MovedNextN_Edit_PartAction()
    begin
        InitTwoHosts(false); MoveHost('E', false, 'PA');
        Check('open[p.O;C:H1;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;]h2l0 new[N:;C:;]h2l0 PA0[I:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;act:/0//;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;]h3l0 move[next=1/H1;C:H1;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;]h3l0 hno=H1[]h3l0 PA[act:H1/0//;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;]h3l0 dump[proc:H1/0//;C:H1;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;]h3l0 d=[]h3l0 close[]h3l0');
    end;

    [Test]
    procedure HostNewTiming_MovedLastL_Edit_PartAction()
    begin
        InitTwoHosts(true); MoveHost('E', true, 'PA');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;]h2l2 new[N:;C:;]h2l2 PA0[I:;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;act:/0//;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h3l2 move[last=Yes/H2;C:H2;p.R:H2/10000;p.R:H2/10000;p.C:H2/10000;p.N:H2/x=H2;p.C:H2/0;]h3l2 hno=H2[]h3l2 PA[p.R:H2/0;act:H2/0//;p.R:H2/10000;p.R:H2/10000;p.R:H2/10000;p.C:H2/10000;p.N:H2/x=H2;p.C:H2/0;]h3l2 dump[proc:H2/0//;C:H2;p.R:H2/10000;p.R:H2/10000;p.R:H2/10000;p.C:H2/10000;p.N:H2/x=H2;p.C:H2/0;]h3l2 d=[]h3l2 close[]h3l2');
    end;

    [Test]
    procedure HostNewTiming_MovedLastN_Edit_PartAction()
    begin
        InitTwoHosts(false); MoveHost('E', true, 'PA');
        Check('open[p.O;C:H1;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;]h2l0 new[N:;C:;]h2l0 PA0[I:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;act:/0//;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;]h3l0 move[last=Yes/H2;C:H2;p.N:H2/x=;p.C:H2/0;p.N:H2/x=;p.C:H2/0;p.N:H2/x=;p.C:H2/0;]h3l0 hno=H2[]h3l0 PA[act:H2/0//;p.N:H2/x=;p.C:H2/0;p.N:H2/x=;p.C:H2/0;p.N:H2/x=;p.C:H2/0;]h3l0 dump[proc:H2/0//;C:H2;p.N:H2/x=;p.C:H2/0;p.N:H2/x=;p.C:H2/0;p.N:H2/x=;p.C:H2/0;]h3l0 d=[]h3l0 close[]h3l0');
    end;

    [Test]
    procedure HostNewTiming_MovedNextL_Edit_HostKey()
    begin
        InitTwoHosts(true); MoveHost('E', false, 'K');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;]h2l2 new[N:;C:;]h2l2 K[p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;p.N:/x=H1;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=H1;p.C:/0;]h2l2 move[I:N1;next=0/N1;C:N1;p.N:N1/x=H1;p.C:N1/0;p.N:N1/x=;p.C:N1/0;p.N:N1/x=H1;p.C:N1/0;]h3l2 hno=N1[]h3l2 PA[act:N1/0//;p.N:N1/x=H1;p.C:N1/0;p.N:N1/x=;p.C:N1/0;p.N:N1/x=H1;p.C:N1/0;]h3l2 dump[proc:N1/0//;C:N1;p.N:N1/x=H1;p.C:N1/0;p.N:N1/x=;p.C:N1/0;p.N:N1/x=H1;p.C:N1/0;]h3l2 d=[]h3l2 close[]h3l2');
    end;

    [Test]
    procedure HostNewTiming_MovedNextN_Edit_HostKey()
    begin
        InitTwoHosts(false); MoveHost('E', false, 'K');
        Check('open[p.O;C:H1;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;]h2l0 new[N:;C:;]h2l0 K[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;]h2l0 move[I:N1;next=0/N1;C:N1;p.N:N1/x=;p.C:N1/0;p.N:N1/x=;p.C:N1/0;p.N:N1/x=;p.C:N1/0;]h3l0 hno=N1[]h3l0 PA[act:N1/0//;p.N:N1/x=;p.C:N1/0;p.N:N1/x=;p.C:N1/0;p.N:N1/x=;p.C:N1/0;]h3l0 dump[proc:N1/0//;C:N1;p.N:N1/x=;p.C:N1/0;p.N:N1/x=;p.C:N1/0;p.N:N1/x=;p.C:N1/0;]h3l0 d=[]h3l0 close[]h3l0');
    end;

    [Test]
    procedure HostNewTiming_MovedLastN_Edit_HostKey()
    begin
        InitTwoHosts(false); MoveHost('E', true, 'K');
        Check('open[p.O;C:H1;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;]h2l0 new[N:;C:;]h2l0 K[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;]h2l0 move[I:N1;last=Yes/N1;C:N1;p.N:N1/x=;p.C:N1/0;p.N:N1/x=;p.C:N1/0;p.N:N1/x=;p.C:N1/0;]h3l0 hno=N1[]h3l0 PA[act:N1/0//;p.N:N1/x=;p.C:N1/0;p.N:N1/x=;p.C:N1/0;p.N:N1/x=;p.C:N1/0;]h3l0 dump[proc:N1/0//;C:N1;p.N:N1/x=;p.C:N1/0;p.N:N1/x=;p.C:N1/0;p.N:N1/x=;p.C:N1/0;]h3l0 d=[]h3l0 close[]h3l0');
    end;

    [Test]
    procedure HostNewTiming_MovedNextN_View_Dump()
    begin
        InitTwoHosts(false); MoveHost('V', false, 'D');
        Check('open[p.O;C:H1;p.N:H1/x=;p.C:H1/0;]h2l0 new[N:;C:;]h2l0 move[p.N:/x=;p.C:/0;next=1/H1;]h2l0 hno=[]h2l0 PA[act:/0//;p.N:/x=;p.C:/0;]h2l0 dump[proc:/0//;]h2l0 d=[]h2l0 close[]h2l0');
    end;

    [Test]
    procedure HostNewTiming_MovedLastL_View_Dump()
    begin
        InitTwoHosts(true); MoveHost('V', true, 'D');
        Check('open[p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;]h2l2 new[N:;C:;]h2l2 move[p.N:/x=;p.C:/0;last=Yes/H2;p.N:/x=;p.C:/0;]h2l2 hno=H2[]h2l2 PA[act:/0//;p.N:/x=;p.C:/0;]h2l2 dump[proc:/0//;]h2l2 d=[]h2l2 close[]h2l2');
    end;

    // END OF CELLS
}
