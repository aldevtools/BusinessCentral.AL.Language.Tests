// New() on a List or Worksheet host with a linked list part, then a part action twice, with no key typed (PA) or with the
// host key H25 typed first (KPA). E: no host has a line. L: every host has one line. All cells start with OpenEdit and
// GoToKey('H2'). Expected values are the text BC 28.5 gave. They are written short; Expand restores the full text:
// R(h/x) = one round of the part's OnNewRecord (Rec link h, xRec link x) and OnAfterGetCurrRecord (both h);
// {E..} / {L..} = the stored rows, without / with the three seeded lines: 3 = H1,H2,H3; _ = also the blank key; 25 = also H25.
// Not here: the typed form with no group on a host whose part showed no line, see "HostMove" tests (LI_NO_T, WS_NO_T).
// Not measured: BC 27.5 and 29.0, other host page types under these groups, a first row other than H2.
codeunit 95601 "HNPA Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";
        Log: Codeunit "HNPA Log";

    [Test]
    procedure List_T_PA_E()
    begin
        Check(ListT(false, false), OpenPlain() + RoundsPA());
    end;

    [Test]
    procedure List_T_PA_L()
    begin
        Check(ListT(true, false), OpenLines() + RoundsPALines());
    end;

    [Test]
    procedure List_T_KPA_L()
    begin
        Check(ListT(true, true), OpenLines() + RoundsKPALines());
    end;

    [Test]
    procedure List_GF_PA_E()
    begin
        Check(ListGF(false, false), OpenReadOnly() + ReadOnlyPA());
    end;

    [Test]
    procedure List_GF_PA_L()
    begin
        Check(ListGF(true, false), OpenLines() + ReadOnlyPALines());
    end;

    [Test]
    procedure List_GF_KPA_E()
    begin
        Check(ListGF(false, true), OpenReadOnly() + ReadOnlyKPA());
    end;

    [Test]
    procedure List_GF_KPA_L()
    begin
        Check(ListGF(true, true), OpenLines() + ReadOnlyKPALines());
    end;

    [Test]
    procedure List_GV_PA_E()
    begin
        Check(ListGV(false, false), OpenReadOnly() + ReadOnlyPA());
    end;

    [Test]
    procedure List_GV_PA_L()
    begin
        Check(ListGV(true, false), OpenLines() + ReadOnlyPALines());
    end;

    [Test]
    procedure List_GV_KPA_E()
    begin
        Check(ListGV(false, true), OpenReadOnly() + ReadOnlyKPA());
    end;

    [Test]
    procedure List_GV_KPA_L()
    begin
        Check(ListGV(true, true), OpenLines() + ReadOnlyKPALines());
    end;

    [Test]
    procedure List_PE_PA_E()
    begin
        Check(ListPE(false, false), OpenReadOnly() + ReadOnlyPA());
    end;

    [Test]
    procedure List_PE_PA_L()
    begin
        Check(ListPE(true, false), OpenLines() + ReadOnlyPALines());
    end;

    [Test]
    procedure List_PE_KPA_E()
    begin
        Check(ListPE(false, true), OpenReadOnly() + ReadOnlyKPA());
    end;

    [Test]
    procedure List_PE_KPA_L()
    begin
        Check(ListPE(true, true), OpenLines() + ReadOnlyKPALines());
    end;

    [Test]
    procedure List_GT_PA_E()
    begin
        Check(ListGT(false, false), OpenPlain() + RoundsPA());
    end;

    [Test]
    procedure List_GT_PA_L()
    begin
        Check(ListGT(true, false), OpenLines() + RoundsPALines());
    end;

    [Test]
    procedure List_GT_KPA_E()
    begin
        Check(ListGT(false, true), OpenPlain() + RoundsKPA());
    end;

    [Test]
    procedure List_GT_KPA_L()
    begin
        Check(ListGT(true, true), OpenLines() + RoundsKPALines());
    end;

    [Test]
    procedure Sheet_T_PA_E()
    begin
        Check(SheetT(false, false), OpenPlain() + RoundsPA());
    end;

    [Test]
    procedure Sheet_T_PA_L()
    begin
        Check(SheetT(true, false), OpenLines() + RoundsPALines());
    end;

    [Test]
    procedure Sheet_T_KPA_L()
    begin
        Check(SheetT(true, true), OpenLines() + RoundsKPALines());
    end;

    [Test]
    procedure Sheet_GF_PA_E()
    begin
        Check(SheetGF(false, false), OpenReadOnly() + ReadOnlyPA());
    end;

    [Test]
    procedure Sheet_GF_PA_L()
    begin
        Check(SheetGF(true, false), OpenLines() + ReadOnlyPALines());
    end;

    [Test]
    procedure Sheet_GF_KPA_E()
    begin
        Check(SheetGF(false, true), OpenReadOnly() + ReadOnlyKPA());
    end;

    [Test]
    procedure Sheet_GF_KPA_L()
    begin
        Check(SheetGF(true, true), OpenLines() + ReadOnlyKPALines());
    end;

    [Test]
    procedure Sheet_GV_PA_E()
    begin
        Check(SheetGV(false, false), OpenReadOnly() + ReadOnlyPA());
    end;

    [Test]
    procedure Sheet_GV_PA_L()
    begin
        Check(SheetGV(true, false), OpenLines() + ReadOnlyPALines());
    end;

    [Test]
    procedure Sheet_GV_KPA_E()
    begin
        Check(SheetGV(false, true), OpenReadOnly() + ReadOnlyKPA());
    end;

    [Test]
    procedure Sheet_GV_KPA_L()
    begin
        Check(SheetGV(true, true), OpenLines() + ReadOnlyKPALines());
    end;

    [Test]
    procedure Sheet_PE_PA_E()
    begin
        Check(SheetPE(false, false), OpenReadOnly() + ReadOnlyPA());
    end;

    [Test]
    procedure Sheet_PE_PA_L()
    begin
        Check(SheetPE(true, false), OpenLines() + ReadOnlyPALines());
    end;

    [Test]
    procedure Sheet_PE_KPA_E()
    begin
        Check(SheetPE(false, true), OpenReadOnly() + ReadOnlyKPA());
    end;

    [Test]
    procedure Sheet_PE_KPA_L()
    begin
        Check(SheetPE(true, true), OpenLines() + ReadOnlyKPALines());
    end;

    [Test]
    procedure Sheet_GT_PA_E()
    begin
        Check(SheetGT(false, false), OpenPlain() + RoundsPA());
    end;

    [Test]
    procedure Sheet_GT_PA_L()
    begin
        Check(SheetGT(true, false), OpenLines() + RoundsPALines());
    end;

    [Test]
    procedure Sheet_GT_KPA_E()
    begin
        Check(SheetGT(false, true), OpenPlain() + RoundsKPA());
    end;

    [Test]
    procedure Sheet_GT_KPA_L()
    begin
        Check(SheetGT(true, true), OpenLines() + RoundsKPALines());
    end;

    // Document host, part action after New() beside a part with OnNewRecord alone: BC stores the host.
    [Test]
    procedure Doc_NewOnly_PartAction()
    var
        P: TestPage "HNPA Doc New";
    begin
        Log.InitOne();
        P.OpenEdit();
        Log.CountStep('open');
        P.New();
        Log.CountStep('new');
        P.Lines.DumpAct.Invoke();
        Log.CountStep('PA');
        Log.CountStep('hno=' + P.NoCtl.Value());
        P.DumpAct.Invoke();
        Log.CountStep('dump');
        Log.CountStep('d=' + P.Lines.DescrCtl.Value());
        P.Close();
        Log.CountStep('close');
        Assert.AreEqual('open[C:H1;]h1l1 new[N:;C:;]h1l1 PA[I:;p.N:/x=H1;p.N:/x=;p.N:/x=H1;act:h=,l=0,d=,k=,a=0,f=false;p.N:/x=H1;p.N:/x=;p.N:/x=H1;]h2l1 hno=[]h2l1 dump[proc:h=,l=0,d=,k=,a=0,f=false;C:;p.N:/x=H1;p.N:/x=;p.N:/x=H1;]h2l1 d=[]h2l1 close[]h2l1 ', Log.KeptText(), 'triggers and row counts per step');
    end;

    [Test]
    procedure Doc_NewAndFind_PartAction()
    var
        P: TestPage "HNPA Doc Find";
    begin
        Log.InitOne();
        P.OpenEdit();
        Log.CountStep('open');
        P.New();
        Log.CountStep('new');
        P.Lines.DumpAct.Invoke();
        Log.CountStep('PA');
        Log.CountStep('hno=' + P.NoCtl.Value());
        P.DumpAct.Invoke();
        Log.CountStep('dump');
        Log.CountStep('d=' + P.Lines.DescrCtl.Value());
        P.Close();
        Log.CountStep('close');
        Assert.AreEqual('open[C:H1;p.F:=></H1/Yes;]h1l1 new[N:;C:;]h1l1 PA[I:;p.F:=></H1/No;p.N:/x=H1;p.N:/x=;p.N:/x=H1;act:h=,l=0,d=,k=,a=0,f=false;p.F:=>//No;p.F:=><//No;p.N:/x=H1;p.N:/x=;p.N:/x=H1;]h2l1 hno=[]h2l1 dump[proc:h=,l=0,d=,k=,a=0,f=false;C:;p.F:=>//No;p.F:=><//No;p.N:/x=H1;p.N:/x=;p.N:/x=H1;]h2l1 d=[]h2l1 close[]h2l1 ', Log.KeptText(), 'triggers and row counts per step');
    end;

    [Test]
    procedure Doc_Subscriber_PartAction()
    var
        P: TestPage "HNPA Doc Sub";
    begin
        Log.InitOne();
        P.OpenEdit();
        Log.CountStep('open');
        P.New();
        Log.CountStep('new');
        P.Lines.DumpAct.Invoke();
        Log.CountStep('PA');
        Log.CountStep('hno=' + P.NoCtl.Value());
        P.DumpAct.Invoke();
        Log.CountStep('dump');
        Log.CountStep('d=' + P.Lines.DescrCtl.Value());
        P.Close();
        Log.CountStep('close');
        Assert.AreEqual('open[C:H1;]h1l1 new[N:;C:;]h1l1 PA[I:;s.N:/x=H1;s.N:/x=;s.N:/x=H1;act:h=,l=0,d=,k=,a=0,f=false;s.N:/x=H1;s.N:/x=;s.N:/x=H1;]h2l1 hno=[]h2l1 dump[proc:h=,l=0,d=,k=,a=0,f=false;C:;s.N:/x=H1;s.N:/x=;s.N:/x=H1;]h2l1 d=[]h2l1 close[]h2l1 ', Log.KeptText(), 'triggers and row counts per step');
    end;

    // A host action before the part action runs rounds but stores nothing; the part action then stores the host.
    [Test]
    procedure Doc_NewOnly_HostActionThenPartAction()
    var
        P: TestPage "HNPA Doc Plain";
    begin
        Log.InitOne();
        P.OpenEdit();
        P.New();
        Log.CountStep('new');
        P.DumpAct.Invoke();
        Log.CountStep('proc');
        P.Lines.DumpAct.Invoke();
        Log.CountStep('act');
        P.Close();
        Log.CountStep('close');
        Assert.AreEqual('new[C:H1;N:;C:;]h1l1 proc[p.N:/x=H1;p.N:/x=;p.N:/x=H1;proc:h=,l=0,d=,k=,a=0,f=false;]h1l1 act[I:;p.N:/x=H1;p.N:/x=;p.N:/x=H1;act:h=,l=0,d=,k=,a=0,f=false;p.N:/x=H1;p.N:/x=;p.N:/x=H1;]h2l1 close[]h2l1 ', Log.KeptText(), 'triggers and row counts per step');
    end;

    // The open step. No line, part editable: three rounds per host row.
    local procedure OpenPlain(): Text
    begin
        exit('open[R:H1/x=;R:H2/x=H1;R:H3/x=H2;R:H1/x=H3;R:H1/x=H1;C:H1/x=;R(H1/);R(H1/);R(H1/);R:H2/x=H1;R:H2/x=H2;C:H2/x=H1;R(H2/);R(H2/);R(H2/);]{E3} ');
    end;

    // No line, group or part not editable: two rounds per host row.
    local procedure OpenReadOnly(): Text
    begin
        exit('open[R:H1/x=;R:H2/x=H1;R:H3/x=H2;R:H1/x=H3;R:H1/x=H1;C:H1/x=;R(H1/);R(H1/);R:H2/x=H1;R:H2/x=H2;C:H2/x=H1;R(H2/);R(H2/);]{E3} ');
    end;

    // With a line the open step is the same for every variant.
    local procedure OpenLines(): Text
    begin
        exit('open[R:H1/x=;R:H2/x=H1;R:H3/x=H2;R:H1/x=H3;R:H1/x=H1;C:H1/x=;p.R:H1/10000/x=;p.R:H1/10000/x=H1;p.C:H1/10000/x=H1;R:H2/x=H1;R:H2/x=H2;C:H2/x=H1;p.R:H2/10000/x=H1;p.R:H2/10000/x=H2;p.C:H2/10000/x=H1;]{L3} ');
    end;

    local procedure RoundsPA(): Text
    begin
        exit('new[N:/x=H3;C:/x=;]{E3} PA[OIR:/x=H2;I:;R(/);R(/);R(/);act:/0/;R(/);R(/);R(/);]{E_} PA[act:/0/;R(/);R(/);R(/);]{E_} hno=[]{E_} close[]{E_} REST[] ');
    end;

    local procedure RoundsPALines(): Text
    begin
        exit('new[N:/x=H3;C:/x=;]{L3} PA[OIR:/x=H2;I:;R(/H2);R(/);R(/H2);act:/0/;R(/H2);R(/);R(/H2);]{L_} PA[act:/0/;R(/H2);R(/);R(/H2);]{L_} hno=[]{L_} close[]{L_} REST[] ');
    end;

    local procedure RoundsKPA(): Text
    begin
        exit('new[N:/x=H3;C:/x=;]{E3} typed[R(/);R(/);R(/);R(/);R(/);R(/);]{E3} PA[OIR:H25/x=H2;I:H25;R(H25/);R(H25/);R(H25/);act:H25/0/;R(H25/);R(H25/);R(H25/);]{E25} PA[act:H25/0/;R(H25/);R(H25/);R(H25/);]{E25} hno=H25[]{E25} close[]{E25} REST[] ');
    end;

    local procedure RoundsKPALines(): Text
    begin
        exit('new[N:/x=H3;C:/x=;]{L3} typed[R(/H2);R(/);R(/H2);R(/H2);R(/);R(/H2);]{L3} PA[OIR:H25/x=H2;I:H25;R(H25/H2);R(H25/);R(H25/H2);act:H25/0/;R(H25/H2);R(H25/);R(H25/H2);]{L25} PA[act:H25/0/;R(H25/H2);R(H25/);R(H25/H2);]{L25} hno=H25[]{L25} close[]{L25} REST[] ');
    end;

    local procedure ReadOnlyPA(): Text
    begin
        exit('new[N:/x=H3;C:/x=;]{E3} PA[OIR:/x=H2;I:;R(/);R(/);act:/0/;R(/);R(/);]{E_} PA[act:/0/;R(/);R(/);]{E_} hno=[]{E_} close[]{E_} REST[] ');
    end;

    local procedure ReadOnlyPALines(): Text
    begin
        exit('new[N:/x=H3;C:/x=;]{L3} PA[OIR:/x=H2;I:;R(/H2);R(/);act:/0/;R(/H2);R(/);]{L_} PA[act:/0/;R(/H2);R(/);]{L_} hno=[]{L_} close[]{L_} REST[] ');
    end;

    local procedure ReadOnlyKPA(): Text
    begin
        exit('new[N:/x=H3;C:/x=;]{E3} typed[R(/);R(/);R(/);R(/);]{E3} PA[OIR:H25/x=H2;I:H25;R(H25/);R(H25/);act:H25/0/;R(H25/);R(H25/);]{E25} PA[act:H25/0/;R(H25/);R(H25/);]{E25} hno=H25[]{E25} close[]{E25} REST[] ');
    end;

    local procedure ReadOnlyKPALines(): Text
    begin
        exit('new[N:/x=H3;C:/x=;]{L3} typed[R(/H2);R(/);R(/H2);R(/);]{L3} PA[OIR:H25/x=H2;I:H25;R(H25/H2);R(H25/);act:H25/0/;R(H25/H2);R(H25/);]{L25} PA[act:H25/0/;R(H25/H2);R(H25/);]{L25} hno=H25[]{L25} close[]{L25} REST[] ');
    end;

    local procedure Check(Actual: Text; Expected: Text)
    begin
        Assert.AreEqual(Expand(Expected), Actual, 'triggers and stored rows per step');
    end;

    local procedure Expand(Short: Text) Full: Text
    var
        Lines: Text;
        H: Text;
        X: Text;
        i: Integer;
        j: Integer;
    begin
        Full := Short;
        for i := 1 to 4 do begin
            case i of
                1:
                    H := '';
                2:
                    H := 'H1';
                3:
                    H := 'H2';
                4:
                    H := 'H25';
            end;
            for j := 1 to 2 do begin
                if j = 1 then
                    X := ''
                else
                    X := 'H2';
                Full := Full.Replace('R(' + H + '/' + X + ');', 'p.N:' + H + '/0/x=' + X + ';p.C:' + H + '/0/x=' + H + ';');
            end;
        end;
        Lines := '<H1/10000/LH1><H2/10000/LH2><H3/10000/LH3>';
        Full := Full.Replace('{E3}', '{h=<H1><H2><H3> l=}');
        Full := Full.Replace('{E_}', '{h=<><H1><H2><H3> l=}');
        Full := Full.Replace('{E25}', '{h=<H1><H2><H25><H3> l=}');
        Full := Full.Replace('{L3}', '{h=<H1><H2><H3> l=' + Lines + '}');
        Full := Full.Replace('{L_}', '{h=<><H1><H2><H3> l=' + Lines + '}');
        Full := Full.Replace('{L25}', '{h=<H1><H2><H25><H3> l=' + Lines + '}');
    end;

    local procedure ListT(WithLines: Boolean; Typed: Boolean): Text
    var
        P: TestPage "HNPA List T";
    begin
        Log.Init(WithLines);
        P.OpenEdit();
        P.GoToKey('H2');
        Log.Step('open');
        P.New();
        Log.Step('new');
        if Typed then begin
            P.NoCtl.SetValue('H25');
            Log.Step('typed');
        end;
        P.Lines.DumpAct.Invoke();
        Log.Step('PA');
        P.Lines.DumpAct.Invoke();
        Log.Step('PA');
        Log.Step('hno=' + P.NoCtl.Value());
        P.Close();
        Log.Step('close');
        exit(Log.Result());
    end;

    local procedure ListGF(WithLines: Boolean; Typed: Boolean): Text
    var
        P: TestPage "HNPA List GF";
    begin
        Log.Init(WithLines);
        P.OpenEdit();
        P.GoToKey('H2');
        Log.Step('open');
        P.New();
        Log.Step('new');
        if Typed then begin
            P.NoCtl.SetValue('H25');
            Log.Step('typed');
        end;
        P.Lines.DumpAct.Invoke();
        Log.Step('PA');
        P.Lines.DumpAct.Invoke();
        Log.Step('PA');
        Log.Step('hno=' + P.NoCtl.Value());
        P.Close();
        Log.Step('close');
        exit(Log.Result());
    end;

    local procedure ListGV(WithLines: Boolean; Typed: Boolean): Text
    var
        P: TestPage "HNPA List GV";
    begin
        Log.Init(WithLines);
        P.OpenEdit();
        P.GoToKey('H2');
        Log.Step('open');
        P.New();
        Log.Step('new');
        if Typed then begin
            P.NoCtl.SetValue('H25');
            Log.Step('typed');
        end;
        P.Lines.DumpAct.Invoke();
        Log.Step('PA');
        P.Lines.DumpAct.Invoke();
        Log.Step('PA');
        Log.Step('hno=' + P.NoCtl.Value());
        P.Close();
        Log.Step('close');
        exit(Log.Result());
    end;

    local procedure ListPE(WithLines: Boolean; Typed: Boolean): Text
    var
        P: TestPage "HNPA List PE";
    begin
        Log.Init(WithLines);
        P.OpenEdit();
        P.GoToKey('H2');
        Log.Step('open');
        P.New();
        Log.Step('new');
        if Typed then begin
            P.NoCtl.SetValue('H25');
            Log.Step('typed');
        end;
        P.Lines.DumpAct.Invoke();
        Log.Step('PA');
        P.Lines.DumpAct.Invoke();
        Log.Step('PA');
        Log.Step('hno=' + P.NoCtl.Value());
        P.Close();
        Log.Step('close');
        exit(Log.Result());
    end;

    local procedure ListGT(WithLines: Boolean; Typed: Boolean): Text
    var
        P: TestPage "HNPA List GT";
    begin
        Log.Init(WithLines);
        P.OpenEdit();
        P.GoToKey('H2');
        Log.Step('open');
        P.New();
        Log.Step('new');
        if Typed then begin
            P.NoCtl.SetValue('H25');
            Log.Step('typed');
        end;
        P.Lines.DumpAct.Invoke();
        Log.Step('PA');
        P.Lines.DumpAct.Invoke();
        Log.Step('PA');
        Log.Step('hno=' + P.NoCtl.Value());
        P.Close();
        Log.Step('close');
        exit(Log.Result());
    end;

    local procedure SheetT(WithLines: Boolean; Typed: Boolean): Text
    var
        P: TestPage "HNPA Sheet T";
    begin
        Log.Init(WithLines);
        P.OpenEdit();
        P.GoToKey('H2');
        Log.Step('open');
        P.New();
        Log.Step('new');
        if Typed then begin
            P.NoCtl.SetValue('H25');
            Log.Step('typed');
        end;
        P.Lines.DumpAct.Invoke();
        Log.Step('PA');
        P.Lines.DumpAct.Invoke();
        Log.Step('PA');
        Log.Step('hno=' + P.NoCtl.Value());
        P.Close();
        Log.Step('close');
        exit(Log.Result());
    end;

    local procedure SheetGF(WithLines: Boolean; Typed: Boolean): Text
    var
        P: TestPage "HNPA Sheet GF";
    begin
        Log.Init(WithLines);
        P.OpenEdit();
        P.GoToKey('H2');
        Log.Step('open');
        P.New();
        Log.Step('new');
        if Typed then begin
            P.NoCtl.SetValue('H25');
            Log.Step('typed');
        end;
        P.Lines.DumpAct.Invoke();
        Log.Step('PA');
        P.Lines.DumpAct.Invoke();
        Log.Step('PA');
        Log.Step('hno=' + P.NoCtl.Value());
        P.Close();
        Log.Step('close');
        exit(Log.Result());
    end;

    local procedure SheetGV(WithLines: Boolean; Typed: Boolean): Text
    var
        P: TestPage "HNPA Sheet GV";
    begin
        Log.Init(WithLines);
        P.OpenEdit();
        P.GoToKey('H2');
        Log.Step('open');
        P.New();
        Log.Step('new');
        if Typed then begin
            P.NoCtl.SetValue('H25');
            Log.Step('typed');
        end;
        P.Lines.DumpAct.Invoke();
        Log.Step('PA');
        P.Lines.DumpAct.Invoke();
        Log.Step('PA');
        Log.Step('hno=' + P.NoCtl.Value());
        P.Close();
        Log.Step('close');
        exit(Log.Result());
    end;

    local procedure SheetPE(WithLines: Boolean; Typed: Boolean): Text
    var
        P: TestPage "HNPA Sheet PE";
    begin
        Log.Init(WithLines);
        P.OpenEdit();
        P.GoToKey('H2');
        Log.Step('open');
        P.New();
        Log.Step('new');
        if Typed then begin
            P.NoCtl.SetValue('H25');
            Log.Step('typed');
        end;
        P.Lines.DumpAct.Invoke();
        Log.Step('PA');
        P.Lines.DumpAct.Invoke();
        Log.Step('PA');
        Log.Step('hno=' + P.NoCtl.Value());
        P.Close();
        Log.Step('close');
        exit(Log.Result());
    end;

    local procedure SheetGT(WithLines: Boolean; Typed: Boolean): Text
    var
        P: TestPage "HNPA Sheet GT";
    begin
        Log.Init(WithLines);
        P.OpenEdit();
        P.GoToKey('H2');
        Log.Step('open');
        P.New();
        Log.Step('new');
        if Typed then begin
            P.NoCtl.SetValue('H25');
            Log.Step('typed');
        end;
        P.Lines.DumpAct.Invoke();
        Log.Step('PA');
        P.Lines.DumpAct.Invoke();
        Log.Step('PA');
        Log.Step('hno=' + P.NoCtl.Value());
        P.Close();
        Log.Step('close');
        exit(Log.Result());
    end;
}
