// H2 of PageTriggerVetoState.al: the insert is vetoed because the test typed a stored key, then more writes follow.
codeunit 81911 "PTA V4 Key Taken Tests"
{
    Subtype = Test;

    var
        C: Codeunit "PTA V4 Run";

    [Test]
    procedure KeyTaken_CardNamedTrigger()
    begin
        C.Start('H2.CN0');
        C.Check('Y.EN.p Y.ON.p', 'v=2// n!Ee v=2/b/ S!Ek v=2/b/ {I Ti}2a,3a, s=closed');
        C.Check('E.EN.p', 'v=2// v=2/b/ v=2/b/c {I M Tm Cl}2b+c,3a, s=closed');
    end;

    [Test]
    [HandlerFunctions('M_CN0')]
    procedure KeyTaken_CardNamedTrigger_RunModal()
    begin
        C.Start('H2.CN0');
        C.Check('E.MD.n', 'v=2// md!Ea {I M Tm Cl}2a,3a, s=closed');
    end;

    [Test]
    [HandlerFunctions('P_CN0')]
    procedure KeyTaken_CardNamedTrigger_PageRun()
    begin
        C.Start('H2.CN0');
        C.Check('N.PR.n N.PR.s V.PR.n V.PR.s', 'v=2// pr!Ea {I M Tm Cl}2a,3a, s=closed');
        C.Check('Y.PR.n', 'v=2// n!Ee v=2/b/ pr!Ek {I Ti}2a,3a, s=closed');
        C.Check('Y.PR.p', 'v=2// pr!Ee {I Ti}2a,3a, s=closed');
        C.Check('Y.PR.s', 'v=2// n!Ee v=2/b/ S!Ek v=2/b/ {I Ti}2a,3a, s=closed');
    end;

    [Test]
    procedure KeyTaken_CardNamedTriggerDelayedInsert()
    begin
        C.Start('H2.CN1');
        C.Check('N.EN.p N.ON.p V.EN.p V.ON.p E.EN.p', 'v=2// v=2/b/ v=2/b/c {I Cl}2a,3a, s=closed');
        C.Check('Y.EN.p Y.ON.p', 'v=2// v=2/b/ v=2/b/c C!Ew {I Ti}2a,3a, s=open');
    end;

    [Test]
    [HandlerFunctions('M_CN1')]
    procedure KeyTaken_CardNamedTriggerDelayedInsert_RunModal()
    begin
        C.Start('H2.CN1');
        C.Check('Y.MD.p', 'v=2// v=2/b/ v=2/b/c md!Ew {I Ti I Ti}2a,3a, s=closed');
    end;

    [Test]
    [HandlerFunctions('P_CN1')]
    procedure KeyTaken_CardNamedTriggerDelayedInsert_PageRun()
    begin
        C.Start('H2.CN1');
        C.Check('N.PR.p V.PR.p', 'v=2// v=2/b/ v=2/b/c {I Cl}2a,3a, s=closed');
        C.Check('Y.PR.p', 'v=2// v=2/b/ v=2/b/c pr!Ew {I Ti I Ti}2a,3a, s=closed');
        C.Check('N.PR.s', 'v=2// pr!Ea {I Cl}2a,3a, s=closed');
    end;

    [Test]
    procedure KeyTaken_CardExtensionTrigger()
    begin
        C.Start('H2.CX0');
        C.Check('X.EN.p X.ON.p', 'v=2// v=2/b/ v=2/b/c {XI XM Tm Cl}2b+c,3a, s=closed');
    end;

    [Test]
    [HandlerFunctions('M_CX0')]
    procedure KeyTaken_CardExtensionTrigger_RunModal()
    begin
        C.Start('H2.CX0');
        C.Check('X.MD.n', 'v=2// md!Ea {XI XM Tm Cl}2a,3a, s=closed');
    end;

    [Test]
    [HandlerFunctions('P_CX0')]
    procedure KeyTaken_CardExtensionTrigger_PageRun()
    begin
        C.Start('H2.CX0');
        C.Check('X.PR.n X.PR.s', 'v=2// pr!Ea {XI XM Tm Cl}2a,3a, s=closed');
        C.Check('X.PR.p', 'v=2// v=2/b/ v=2/b/c {XI XM Tm Cl}2b+c,3a, s=closed');
    end;

    [Test]
    procedure KeyTaken_CardExtensionTriggerDelayedInsert()
    begin
        C.Start('H2.CX1');
        C.Check('X.EN.p X.ON.p', 'v=2// v=2/b/ v=2/b/c {XI Cl}2a,3a, s=closed');
    end;

    [Test]
    [HandlerFunctions('M_CX1')]
    procedure KeyTaken_CardExtensionTriggerDelayedInsert_RunModal()
    begin
        C.Start('H2.CX1');
        C.Check('X.MD.p', 'v=2// v=2/b/ v=2/b/c md!Er {XI Cl}2a,3a, s=closed');
        C.Check('X.MD.n', 'v=2// md!Ea {XI Cl}2a,3a, s=closed');
    end;

    [Test]
    [HandlerFunctions('P_CX1')]
    procedure KeyTaken_CardExtensionTriggerDelayedInsert_PageRun()
    begin
        C.Start('H2.CX1');
        C.Check('X.PR.p', 'v=2// v=2/b/ v=2/b/c {XI Cl}2a,3a, s=closed');
    end;

    [Test]
    procedure KeyTaken_ListNamedTrigger()
    begin
        C.Start('H2.LN0');
        C.Check('Y.EN.p Y.ON.p', 'v=2// n!Ee v=2/b/ S!Ek v=2/b/ {I Ti}2a,3a, s=closed');
        C.Check('V.ON.p', 'v=2// v=2/b/ v=2/b/c {I M Tm Cl}2b+c,3a, s=closed');
    end;

    [Test]
    [HandlerFunctions('M_LN0')]
    procedure KeyTaken_ListNamedTrigger_RunModal()
    begin
        C.Start('H2.LN0');
        C.Check('E.MD.n', 'v=2// md!Ea {I M Tm Cl}2a,3a, s=closed');
    end;

    [Test]
    [HandlerFunctions('P_LN0')]
    procedure KeyTaken_ListNamedTrigger_PageRun()
    begin
        C.Start('H2.LN0');
        C.Check('N.PR.n N.PR.s V.PR.n V.PR.s', 'v=2// pr!Ea {I M Tm Cl}2a,3a, s=closed');
        C.Check('Y.PR.n', 'v=2// n!Ee v=2/b/ pr!Ek {I Ti}2a,3a, s=closed');
        C.Check('Y.PR.p', 'v=2// pr!Ee {I Ti}2a,3a, s=closed');
        C.Check('Y.PR.s', 'v=2// n!Ee v=2/b/ S!Ek v=2/b/ {I Ti}2a,3a, s=closed');
    end;

    [Test]
    procedure KeyTaken_ListNamedTriggerDelayedInsert()
    begin
        C.Start('H2.LN1');
        C.Check('N.EN.p N.ON.p V.EN.p V.ON.p E.ON.p', 'v=2// v=2/b/ v=2/b/c {I Cl}2a,3a, s=closed');
        C.Check('Y.EN.p Y.ON.p', 'v=2// v=2/b/ v=2/b/c C!Ew {I Ti}2a,3a, s=open');
    end;

    [Test]
    [HandlerFunctions('M_LN1')]
    procedure KeyTaken_ListNamedTriggerDelayedInsert_RunModal()
    begin
        C.Start('H2.LN1');
        C.Check('N.MD.p', 'v=2// v=2/b/ v=2/b/c md!Er {I Cl}2a,3a, s=closed');
        C.Check('V.MD.n', 'v=2// md!Ea {I Cl}2a,3a, s=closed');
    end;

    [Test]
    [HandlerFunctions('P_LN1')]
    procedure KeyTaken_ListNamedTriggerDelayedInsert_PageRun()
    begin
        C.Start('H2.LN1');
        C.Check('N.PR.p V.PR.p', 'v=2// v=2/b/ v=2/b/c {I Cl}2a,3a, s=closed');
        C.Check('Y.PR.p', 'v=2// v=2/b/ v=2/b/c pr!Ew {I Ti I Ti}2a,3a, s=closed');
    end;

    [Test]
    procedure KeyTaken_ListExtensionTrigger()
    begin
        C.Start('H2.LX0');
        C.Check('X.EN.p X.ON.p', 'v=2// v=2/b/ v=2/b/c {XI XM Tm Cl}2b+c,3a, s=closed');
    end;

    [Test]
    [HandlerFunctions('M_LX1')]
    procedure KeyTaken_ListExtensionTriggerDelayedInsert_RunModal()
    begin
        C.Start('H2.LX1');
        C.Check('X.MD.p', 'v=2// v=2/b/ v=2/b/c md!Er {XI Cl}2a,3a, s=closed');
        C.Check('X.MD.n', 'v=2// md!Ea {XI Cl}2a,3a, s=closed');
    end;

    [Test]
    procedure KeyTaken_ListPartNamedTrigger()
    begin
        C.Start('H2.PN0');
        C.Check('E.ON.p N.ON.p V.ON.p Y.ON.p', 'v=2/a/ v=2/b/ v=2/b/c {M Tm Cl}2b+c,3a, s=closed');
        C.Check('Y.EN.p', 'v=2// n!Ee v=2/b/ S!Ek v=2/b/ {I Ti}2a,3a, s=closed');
    end;

    [Test]
    [HandlerFunctions('M_PN0')]
    procedure KeyTaken_ListPartNamedTrigger_RunModal()
    begin
        C.Start('H2.PN0');
        C.Check('E.MD.n', 'v=2// md!Ea {I M Tm Cl}2a,3a, s=closed');
    end;

    [Test]
    [HandlerFunctions('P_PN0')]
    procedure KeyTaken_ListPartNamedTrigger_PageRun()
    begin
        C.Start('H2.PN0');
        C.Check('N.PR.s', 'v=2// pr!Ea {I M Tm Cl}2a,3a, s=closed');
    end;

    [Test]
    procedure KeyTaken_ListPartNamedTriggerDelayedInsert()
    begin
        C.Start('H2.PN1');
        C.Check('E.ON.p N.ON.p V.ON.p Y.ON.p', 'v=2/a/ v=2/b/ v=2/b/c {M Tm Cl}2b+c,3a, s=closed');
        C.Check('N.EN.p V.EN.p', 'v=2// v=2/b/ v=2/b/c {I Cl}2a,3a, s=closed');
        C.Check('Y.EN.p', 'v=2// v=2/b/ v=2/b/c C!Ew {I Ti}2a,3a, s=open');
    end;

    [Test]
    [HandlerFunctions('M_PN1')]
    procedure KeyTaken_ListPartNamedTriggerDelayedInsert_RunModal()
    begin
        C.Start('H2.PN1');
        C.Check('N.MD.p', 'v=2// v=2/b/ v=2/b/c md!Er {I Cl}2a,3a, s=closed');
        C.Check('Y.MD.n', 'v=2// md!Ea {I Ti}2a,3a, s=closed');
    end;

    [Test]
    [HandlerFunctions('P_PN1')]
    procedure KeyTaken_ListPartNamedTriggerDelayedInsert_PageRun()
    begin
        C.Start('H2.PN1');
        C.Check('E.PR.p', 'v=2// v=2/b/ v=2/b/c {I Cl}2a,3a, s=closed');
    end;

    [Test]
    procedure KeyTaken_ListPartExtensionTrigger()
    begin
        C.Start('H2.PX0');
        C.Check('X.EN.p', 'v=2// v=2/b/ v=2/b/c {XI XM Tm Cl}2b+c,3a, s=closed');
        C.Check('X.ON.p', 'v=2/a/ v=2/b/ v=2/b/c {XM Tm Cl}2b+c,3a, s=closed');
    end;

    [Test]
    [HandlerFunctions('M_PX0')]
    procedure KeyTaken_ListPartExtensionTrigger_RunModal()
    begin
        C.Start('H2.PX0');
        C.Check('X.MD.n', 'v=2// md!Ea {XI XM Tm Cl}2a,3a, s=closed');
    end;

    [Test]
    procedure KeyTaken_ListPartExtensionTriggerDelayedInsert()
    begin
        C.Start('H2.PX1');
        C.Check('X.EN.p', 'v=2// v=2/b/ v=2/b/c {XI Cl}2a,3a, s=closed');
        C.Check('X.ON.p', 'v=2/a/ v=2/b/ v=2/b/c {XM Tm Cl}2b+c,3a, s=closed');
    end;

    [Test]
    [HandlerFunctions('M_PX1')]
    procedure KeyTaken_ListPartExtensionTriggerDelayedInsert_RunModal()
    begin
        C.Start('H2.PX1');
        C.Check('X.MD.p', 'v=2// v=2/b/ v=2/b/c md!Er {XI Cl}2a,3a, s=closed');
        C.Check('X.MD.n', 'v=2// md!Ea {XI Cl}2a,3a, s=closed');
    end;

    [ModalPageHandler] procedure M_CN0(var T: TestPage "PTA V4 CN0") var St: Codeunit "PTA V4 Step"; begin St.RunCN0(T); end;
    [ModalPageHandler] procedure M_CN1(var T: TestPage "PTA V4 CN1") var St: Codeunit "PTA V4 Step"; begin St.RunCN1(T); end;
    [ModalPageHandler] procedure M_CX0(var T: TestPage "PTA V4 CX0") var St: Codeunit "PTA V4 Step"; begin St.RunCX0(T); end;
    [ModalPageHandler] procedure M_CX1(var T: TestPage "PTA V4 CX1") var St: Codeunit "PTA V4 Step"; begin St.RunCX1(T); end;
    [ModalPageHandler] procedure M_LN0(var T: TestPage "PTA V4 LN0") var St: Codeunit "PTA V4 Step"; begin St.RunLN0(T); end;
    [ModalPageHandler] procedure M_LN1(var T: TestPage "PTA V4 LN1") var St: Codeunit "PTA V4 Step"; begin St.RunLN1(T); end;
    [ModalPageHandler] procedure M_LX1(var T: TestPage "PTA V4 LX1") var St: Codeunit "PTA V4 Step"; begin St.RunLX1(T); end;
    [ModalPageHandler] procedure M_PN0(var T: TestPage "PTA V4 PN0") var St: Codeunit "PTA V4 Step"; begin St.RunPN0(T); end;
    [ModalPageHandler] procedure M_PN1(var T: TestPage "PTA V4 PN1") var St: Codeunit "PTA V4 Step"; begin St.RunPN1(T); end;
    [ModalPageHandler] procedure M_PX0(var T: TestPage "PTA V4 PX0") var St: Codeunit "PTA V4 Step"; begin St.RunPX0(T); end;
    [ModalPageHandler] procedure M_PX1(var T: TestPage "PTA V4 PX1") var St: Codeunit "PTA V4 Step"; begin St.RunPX1(T); end;
    [PageHandler] procedure P_CN0(var T: TestPage "PTA V4 CN0") var St: Codeunit "PTA V4 Step"; begin St.RunCN0(T); end;
    [PageHandler] procedure P_CN1(var T: TestPage "PTA V4 CN1") var St: Codeunit "PTA V4 Step"; begin St.RunCN1(T); end;
    [PageHandler] procedure P_CX0(var T: TestPage "PTA V4 CX0") var St: Codeunit "PTA V4 Step"; begin St.RunCX0(T); end;
    [PageHandler] procedure P_CX1(var T: TestPage "PTA V4 CX1") var St: Codeunit "PTA V4 Step"; begin St.RunCX1(T); end;
    [PageHandler] procedure P_LN0(var T: TestPage "PTA V4 LN0") var St: Codeunit "PTA V4 Step"; begin St.RunLN0(T); end;
    [PageHandler] procedure P_LN1(var T: TestPage "PTA V4 LN1") var St: Codeunit "PTA V4 Step"; begin St.RunLN1(T); end;
    [PageHandler] procedure P_PN0(var T: TestPage "PTA V4 PN0") var St: Codeunit "PTA V4 Step"; begin St.RunPN0(T); end;
    [PageHandler] procedure P_PN1(var T: TestPage "PTA V4 PN1") var St: Codeunit "PTA V4 Step"; begin St.RunPN1(T); end;
}

// H3: the modify of row 1 is vetoed, then the test moves away and back.
codeunit 81912 "PTA V4 Move Back Tests"
{
    Subtype = Test;

    var
        C: Codeunit "PTA V4 Run";

    [Test]
    procedure MoveBack_CardNamedTrigger()
    begin
        C.Start('H3.CN0');
        C.Check('E.7 N.7', 'v=2/a/ v=2/d/ v=1/a/ v=2/d/ {M M Tm Cl}1a,2d,3a, s=closed');
        C.Check('N.1 N.3 N.6 E.1 E.3 E.6', 'v=2/a/ v=1/a/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.10 E.10', 'v=2/a/ v=1/a/ v=2/a/z {M Cl}1a,2a+z,3a, s=closed');
        C.Check('N.11 N.4 E.11 E.4', 'v=3/a/ v=1/a/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.12 E.12', 'v=1/a/ v=2/a/ v=1/a/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.13 E.13', 'v=2/a/ v=3/a/ X=No v=3/a/ v=2/a/ v=1/a/ P=No v=1/a/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.14 E.14', 'v=2/a/ v=1/a/ v=2/a/ v=1/a/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.2 E.2', 'v=2/a/ v=3/a/ v=2/a/ v=1/a/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.5 E.5', 'v=3/a/ v=2/a/ v=1/a/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.8 E.8', 'v=2/a/ v=2/d/ v=1/a/ v=2/a/ {M M Cl}1a,2a,3a, s=closed');
        C.Check('N.9 E.9', 'v=2/a/ v=1/a/z {M Cl}1a+z,2a,3a, s=closed');
        C.Check('Y.1 Y.3 Y.6', 'v=2/a/ v=1/b/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.10', 'v=2/a/ v=1/b/ v=2/a/z {M Tm Cl}1b,2a+z,3a, s=closed');
        C.Check('Y.11 Y.4', 'v=3/a/ v=1/b/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.12', 'v=1/b/ v=2/a/ v=1/b/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.13', 'v=2/a/ v=3/a/ X=No v=3/a/ v=2/a/ v=1/b/ P=No v=1/b/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.14', 'v=2/a/ v=1/b/ v=2/a/ v=1/b/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.2', 'v=2/a/ v=3/a/ v=2/a/ v=1/b/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.5', 'v=3/a/ v=2/a/ v=1/b/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.7 Y.8', 'v=2/a/ v=2/d/ v=1/b/ v=2/d/ {M Tm M Tm Cl}1b,2d,3a, s=closed');
        C.Check('Y.9', 'v=2/a/ v=1/b/z {M Tm Cl}1b+z,2a,3a, s=closed');
    end;

    [Test]
    procedure MoveBack_ListNamedTrigger()
    begin
        C.Start('H3.LN0');
        C.Check('Y.1 Y.3 Y.6', 'v=2/a/ v=1/b/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.11 Y.4', 'v=3/a/ v=1/b/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.12', 'v=1/b/ v=2/a/ v=1/b/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.13', 'v=2/a/ v=3/a/ v=0// v=3/a/ v=2/a/ v=1/b/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.14', 'v=2/a/ v=1/b/ v=2/a/ v=1/b/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.2', 'v=2/a/ v=3/a/ v=2/a/ v=1/b/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.5', 'v=3/a/ v=2/a/ v=1/b/ {M Tm Cl}1b,2a,3a, s=closed');
        C.Check('Y.7 Y.8', 'v=2/a/ v=2/d/ v=1/b/ v=2/d/ {M Tm M Tm Cl}1b,2d,3a, s=closed');
    end;

    [Test]
    procedure MoveBack_ListNamedTrigger_More()
    begin
        C.Start('H3.LN0');
        C.Check('E.7 N.7', 'v=2/a/ v=2/d/ v=1/b/ v=2/d/ {M M Tm Cl}1a,2d,3a, s=closed');
        C.Check('N.11 N.4 E.11 E.4', 'v=3/a/ v=1/b/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.12 E.12', 'v=1/b/ v=2/a/ v=1/b/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.5 E.5', 'v=3/a/ v=2/a/ v=1/b/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.6 N.1 N.3 E.1 E.3 E.6', 'v=2/a/ v=1/b/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.8 E.8', 'v=2/a/ v=2/d/ v=1/b/ v=2/d/ {M M Cl}1a,2a,3a, s=closed');
        C.Check('Y.10', 'v=2/a/ v=1/b/ v=2/a/ {M Tm Cl}1b,2a+z,3a, s=closed');
        C.Check('Y.9', 'v=2/a/ v=1/b/ {M Tm Cl}1b+z,2a,3a, s=closed');
        C.Check('N.10 E.10', 'v=2/a/ v=1/b/ v=2/a/ {M Cl}1a,2a+z,3a, s=closed');
        C.Check('N.13 E.13', 'v=2/a/ v=3/a/ v=0// v=3/a/ v=2/a/ v=1/b/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.14 E.14', 'v=2/a/ v=1/b/ v=2/a/ v=1/b/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.2 E.2', 'v=2/a/ v=3/a/ v=2/a/ v=1/b/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.9 E.9', 'v=2/a/ v=1/b/ {M Cl}1a+z,2a,3a, s=closed');
    end;
}

// H4: the modify of row 2 is vetoed, then one other page call.
codeunit 81913 "PTA V4 Call Tests"
{
    Subtype = Test;

    var
        C: Codeunit "PTA V4 Run";

    [Test]
    procedure CallAfterVeto_CardNamedTrigger()
    begin
        C.Start('H4.CN0');
        SameOnEveryPage();
        C.Check('N.A E.A', 'v=2/a/ {M A Cl}1a,2a,3a, s=closed');
        C.Check('E.K', 'v!E9 C!E9 {M Cl}1a,2a,3a, s=closed');
        C.Check('E.P E.Q', 'v=1/a/ {M Cl}1a,2a,3a, s=closed');
        C.Check('E.G3 E.L E.R3 E.X', 'v=3/a/ {M Cl}1a,2a,3a, s=closed');
        C.Check('E.Z', 'v=2/b/ {M Cl}1a,2a,3a, s=closed');
        C.Check('E.w', 'v=0// {M Cl}1a,2a,3a, s=closed');
    end;

    [Test]
    procedure CallAfterVeto_ListNamedTrigger()
    begin
        C.Start('H4.LN0');
        SameOnEveryPage();
        C.Check('N.A', 'v=2/a/ {M A Cl}1a,2a,3a, s=closed');
        C.Check('E.C', 'v!E9 C!E9 {M Cl}1a,2a,3a, s=closed');
    end;

    [Test]
    procedure CallAfterVeto_ListPartNamedTrigger()
    begin
        C.Start('H4.PN0');
        SameOnEveryPage();
        C.Check('N.A', 'v=2/a/ {M A Cl}1a,2a,3a, s=closed');
        C.Check('E.F', 'v=1/a/ {M Cl}1a,2a,3a, s=closed');
        C.Check('Y.h', 'v=2/b/ {M Tm Cl}1a,2b,3a, s=closed');
    end;

    [Test]
    procedure CallAfterVeto_ListPartNamedTrigger_HostCalls()
    begin
        C.Start('H4.PN0');
        C.Check('N.a E.a', 'v=2/a/ {M HA Cl}1a,2a,3a, s=closed');
        C.Check('N.h E.h', 'v=2/b/ {M Cl}1a,2a,3a, s=closed');
        C.Check('Y.a', 'v=2/b/ {M Tm HA Cl}1a,2b,3a, s=closed');
    end;

    // The cells that have the same result on the card, the list and the list part.
    local procedure SameOnEveryPage()
    begin
        C.Check('N.C N.K', 'v!E9 C!E9 {M Cl}1a,2a,3a, s=closed');
        C.Check('N.F N.P N.Q', 'v=1/a/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.G3 N.L N.R3 N.X', 'v=3/a/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.Z', 'v=2/b/ {M Cl}1a,2a,3a, s=closed');
        C.Check('N.w', 'v=0// {M Cl}1a,2a,3a, s=closed');
        C.Check('Y.A', 'v=2/b/ {M Tm A Cl}1a,2b,3a, s=closed');
        C.Check('Y.C Y.K', 'v!E9 C!E9 {M Tm Cl}1a,2b,3a, s=closed');
        C.Check('Y.F Y.P Y.Q', 'v=1/a/ {M Tm Cl}1a,2b,3a, s=closed');
        C.Check('Y.G3 Y.L Y.R3 Y.X', 'v=3/a/ {M Tm Cl}1a,2b,3a, s=closed');
        C.Check('Y.Z', 'v=2/b/ {M Tm Cl}1a,2b,3a, s=closed');
        C.Check('Y.w', 'v=0// {M Tm Cl}1a,2b,3a, s=closed');
    end;
}
