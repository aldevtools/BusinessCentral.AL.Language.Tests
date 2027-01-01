// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own objects in XRecVarSinksObjects.al (79239-79242, 79244, 79247): table, table extension, card page,
//   the SingleInstance log and the runner codeunit the tests call.
// Probe (al-runner issue 10290): the shapes the xRec var-parameter cells (xrec-rec-methods, corpus PR 1912, and XRecVarFieldsTests.al,
//   corpus PR 1940) leave open. In an Insert(true), Delete(true), Modify(true) or Rename trigger a table procedure on Rec is called with
//   the trigger's xRec as its var parameter X (Rec.P<Route>(xRec)). The call stands in the table's trigger (T), the table extension's
//   OnBefore<Op> (EB) or OnAfter<Op> (EA). The stored rows are K='OLD', V='sto' and K='B', V='bee'; the buffer has V='buf' (K='NEW' for
//   Insert); Rename goes to 'REN'. Log lines are "<tag> x=<xRec K,V> r=<Rec K,V>": every trigger logs on entry (E.B<op>, T.<op>, E.O<op>,
//   E.A<op>) and, after its route, again with "!"; the route's own lines stand between them. Test names are <Op>_<Position>_<Route>.
//   Routes (X.V := 'xch' means the procedure writes the parameter first; xRec by name is the procedure's own xRec):
//   - SetRec / SetRecClean: X.V := 'xch' (not in Clean), P.SetRecord(xRec) on an unopened page variable, then the log reads the page's Rec.
//     SetRecNamed: xRec.V := 'xch' by name, then P.SetRecord(X).
//   - SetView / SetViewClean: X.V := 'xch' and X.SetRange(V, 'xf') (not in Clean), P.SetTableView(xRec), the log reads the page's
//     GetView and Rec. SetRecView / SetRecViewClean: SetRecord(xRec) then SetTableView(xRec) the same way.
//   - RunV / RunK / RunClean: Page.Run(Page::Card, xRec) with a trapped TestPage; RunV writes X.V := 'xch', RunK writes X.K := 'B',
//     RunClean writes nothing. The "tp" observation is the TestPage's K,V.
//   - Fpb / FpbClean: X.V := 'xch' and X.SetRange(V, 'xf') (not in Clean), FilterPageBuilder.AddRecord('T', xRec), the log reads GetView('T').
//   - AsgOutRd / CpyOutRd / TfOutRd: X.V := 'xch', then Tmp := xRec, Tmp.Copy(xRec) or Tmp.TransferFields(xRec), then the procedure reads
//     Tmp ("c"). AsgOutNo / CpyOutNo / TfOutNo: the same without the read of Tmp.
//   - AsgIn / CpyIn / TfIn: Tmp := Rec with V := 'asg', 'cpy' or 'tfi', then X := Tmp, X.Copy(Tmp) or X.TransferFields(Tmp); the procedure
//     reads its own xRec by name ("p").
//   - ParamRead: reads X only ("r"). NamedOnly: reads xRec by name only ("n"; X is never named). NamedParam: reads xRec by name, then X.
//     NamedThenParam: reads xRec.K by name, then X.V := 'xch', then reads X. ParamWriteRead: X.V := 'xch', reads X.
//     XRecWriteParamRead: xRec.V := 'xch' by name, reads X.
//   Positions: all routes at T; EB and EA only for SetRec, SetView, RunV, Fpb, AsgOutRd, AsgOutNo, CpyOutRd, TfOutRd, ParamRead, NamedOnly,
//   NamedThenParam. The table extension's own OnInsert/OnDelete/OnModify/OnRename (EO) only log. Temporary records are in XRecVarFieldsTests.al.
//   More routes (cells added after the first measurement; all at T, EB and EA in all four operations, including ParamWriteRead and
//   XRecWriteParamRead, whose T cells were there before). Card2 is a second card page whose OnOpenPage logs "op <K,V> <GetView>";
//   "h" is the page handler's own TestPage reading K,V.
//   - SetViewNamed: xRec.SetRange(V, 'xf') by name, then P.SetTableView(X), the log reads the page's GetView and Rec ("pn").
//     FpbNamed: xRec.SetRange(V, 'xf') by name, then FilterPageBuilder.AddRecord('T', X) ("fn"). NamedFilterRead: xRec.SetRange by
//     name, then the log reads X.GetView ("nf").
//   - ModalV / ModalK: X.V := 'xch' or X.K := 'B', then Page.RunModal(Card2, xRec) with a ModalPageHandler. ModalKNamed: xRec.K := 'B' by
//     name, then Page.RunModal(Card2, X). ModalRec: X.V := 'xch', P.SetRecord(xRec), P.RunModal(). ModalView: X.V := 'xch',
//     X.SetRange(V, 'sto'), P.SetTableView(xRec), P.RunModal().
//   - RunPH / RunPHK: as ModalV / ModalK with Page.Run and a PageHandler. RunPRec: X.V := 'xch', P.SetRecord(xRec), P.Run(), PageHandler.
//   The new cells are Ins/Del/Mod/Ren_<T|EB|EA>_<route>.
// Facts (measured on local BC 27.5, 28.5 and 29.0 with identical values; the Observe lines below carry the values):
//   - The var parameter X is the trigger's xRec in every route, at every position and in all four operations: what the procedure writes to
//     X (field value, filter) shows in the procedure's own xRec, in the trigger after the call and in the later triggers of the operation;
//     what it writes to xRec by name shows in X.
//   - In a call from code (Insert, Delete, Modify, Rename of a variable) xRec holds the buffer: an unwritten xRec reads V='buf' (not the stored
//     'sto'); in Rename xRec keeps the old key 'OLD' while Rec has 'REN'.
//   - A copy of the shared xRec (assignment, Copy, TransferFields) holds what X had at the copy; the copy not being read changes nothing.
//     The same copies INTO X replace xRec (value, and the key in Rename stays the one the copy has).
//   - Page.SetRecord(xRec) and Page.SetTableView(xRec) of an unopened page take the written value and the written filter. Page.Run(Id,
//     xRec) shows the row of xRec's primary key as the database has it at that moment: a write to a non-key field of X does not reach the page.
//   - FilterPageBuilder.AddRecord takes the filter written through X.
//   - A procedure that only reads X, or only reads xRec by name, sees the same buffer values as without any sharing.
//   - A filter set on xRec BY NAME reaches the sink through X exactly as a filter set through X does: Page.SetTableView(X) takes it,
//     FilterPageBuilder.AddRecord('T', X) takes it, and X.GetView() reads it (same values as SetView, Fpb and the written-through-X cells).
//   - Page.RunModal(Id, xRec), Page.Run(Id, xRec) (with their handlers) and P.SetRecord(xRec) followed by P.RunModal() or P.Run() behave
//     as Page.Run(Id, xRec) of RunV: the handler's page shows the row of xRec's primary key as the database holds it at that moment
//     (a write to a non-key field does not reach it; a write to the key, through X or by name, opens the row of the new key); the
//     page's own OnOpenPage still sees the written value for SetRecord. At EA the database already holds the written row.
//   - P.SetTableView(xRec) with a filter written through X before P.RunModal() opens the page on the filtered rows.
//   - A write by name (xRec.V := ...) or through X inside a procedure that is handed X reaches the trigger's xRec at EB and EA too.
// BC versions: 27, 28, 29

codeunit 79243 "XVS Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Runner: Codeunit "XVS Runner";

    [Test]
    procedure Ins_T_SetRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 1);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; pg NEW,xch ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_SetRecClean()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 2);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; pg NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; E.AI! x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_SetRecNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 3);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; pg NEW,xch ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_SetView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 4);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; pt VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) , ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_SetViewClean()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 5);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; pt VERSION(1) SORTING(K) , ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; E.AI! x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_SetRecView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 6);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; pb VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) NEW,xch ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_SetRecViewClean()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 7);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; pb VERSION(1) SORTING(K) NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; E.AI! x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_RunV()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "XVS Card";
    begin
        TP.Trap();
        Runner.Run(1, 'T.I', 8);
        Observer.Observe('log', Runner.Dump());
        Observer.Observe('tp', TP.K.Value + ',' + TP.V.Value);
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Expect('tp', 'OLD,sto');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_RunK()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "XVS Card";
    begin
        TP.Trap();
        Runner.Run(1, 'T.I', 9);
        Observer.Observe('log', Runner.Dump());
        Observer.Observe('tp', TP.K.Value + ',' + TP.V.Value);
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=B,buf r=NEW,buf ; E.OI x=B,buf r=NEW,buf ; E.AI x=B,buf r=NEW,buf ; E.AI! x=B,buf r=NEW,buf');
        Observer.Expect('tp', 'B,bee');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_RunClean()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "XVS Card";
    begin
        TP.Trap();
        Runner.Run(1, 'T.I', 10);
        Observer.Observe('log', Runner.Dump());
        Observer.Observe('tp', TP.K.Value + ',' + TP.V.Value);
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; E.AI! x=NEW,buf r=NEW,buf');
        Observer.Expect('tp', 'OLD,sto');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_Fpb()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 11);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; fp VERSION(1) SORTING(Field1) WHERE(Field2=1(xf)) ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_FpbClean()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 12);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; fp VERSION(1) SORTING(Field1) ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; E.AI! x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_AsgOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 13);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; c NEW,xch ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_AsgOutNo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 14);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_CpyOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 15);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; c NEW,xch ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_CpyOutNo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 16);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_TfOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 17);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; c NEW,xch ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_TfOutNo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 18);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_AsgIn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 19);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; p NEW,asg ; T.I! x=NEW,asg r=NEW,buf ; E.OI x=NEW,asg r=NEW,buf ; E.AI x=NEW,asg r=NEW,buf ; E.AI! x=NEW,asg r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_CpyIn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 20);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; p NEW,cpy ; T.I! x=NEW,cpy r=NEW,buf ; E.OI x=NEW,cpy r=NEW,buf ; E.AI x=NEW,cpy r=NEW,buf ; E.AI! x=NEW,cpy r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_TfIn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 21);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; p NEW,tfi ; T.I! x=NEW,tfi r=NEW,buf ; E.OI x=NEW,tfi r=NEW,buf ; E.AI x=NEW,tfi r=NEW,buf ; E.AI! x=NEW,tfi r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_ParamRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 22);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; r NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; E.AI! x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_NamedOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 23);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; n NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; E.AI! x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_NamedParam()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 24);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; n NEW,buf ; r NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; E.AI! x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_NamedThenParam()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 25);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; n NEW ; r NEW,xch ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_ParamWriteRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 26);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; r NEW,xch ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_XRecWriteParamRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 27);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; r NEW,xch ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_SetRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.BI', 1);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; pg NEW,xch ; E.BI! x=NEW,xch r=NEW,buf ; T.I x=NEW,xch r=NEW,buf ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_SetView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.BI', 4);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; pt VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) , ; E.BI! x=NEW,xch r=NEW,buf ; T.I x=NEW,xch r=NEW,buf ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_RunV()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "XVS Card";
    begin
        TP.Trap();
        Runner.Run(1, 'E.BI', 8);
        Observer.Observe('log', Runner.Dump());
        Observer.Observe('tp', TP.K.Value + ',' + TP.V.Value);
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,xch r=NEW,buf ; T.I x=NEW,xch r=NEW,buf ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Expect('tp', 'OLD,sto');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_Fpb()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.BI', 11);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; fp VERSION(1) SORTING(Field1) WHERE(Field2=1(xf)) ; E.BI! x=NEW,xch r=NEW,buf ; T.I x=NEW,xch r=NEW,buf ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_AsgOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.BI', 13);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; c NEW,xch ; E.BI! x=NEW,xch r=NEW,buf ; T.I x=NEW,xch r=NEW,buf ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_AsgOutNo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.BI', 14);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,xch r=NEW,buf ; T.I x=NEW,xch r=NEW,buf ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_CpyOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.BI', 15);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; c NEW,xch ; E.BI! x=NEW,xch r=NEW,buf ; T.I x=NEW,xch r=NEW,buf ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_TfOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.BI', 17);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; c NEW,xch ; E.BI! x=NEW,xch r=NEW,buf ; T.I x=NEW,xch r=NEW,buf ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_ParamRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.BI', 22);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; r NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; E.AI! x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_NamedOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.BI', 23);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; n NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; E.AI! x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_NamedThenParam()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.BI', 25);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; n NEW ; r NEW,xch ; E.BI! x=NEW,xch r=NEW,buf ; T.I x=NEW,xch r=NEW,buf ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_SetRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.AI', 1);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; pg NEW,xch ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_SetView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.AI', 4);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; pt VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) , ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_RunV()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "XVS Card";
    begin
        TP.Trap();
        Runner.Run(1, 'E.AI', 8);
        Observer.Observe('log', Runner.Dump());
        Observer.Observe('tp', TP.K.Value + ',' + TP.V.Value);
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Expect('tp', 'NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_Fpb()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.AI', 11);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; fp VERSION(1) SORTING(Field1) WHERE(Field2=1(xf)) ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_AsgOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.AI', 13);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; c NEW,xch ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_AsgOutNo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.AI', 14);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_CpyOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.AI', 15);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; c NEW,xch ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_TfOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.AI', 17);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; c NEW,xch ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_ParamRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.AI', 22);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; r NEW,buf ; E.AI! x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_NamedOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.AI', 23);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; n NEW,buf ; E.AI! x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_NamedThenParam()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.AI', 25);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; n NEW ; r NEW,xch ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_SetRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 1);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; pg OLD,xch ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_SetRecClean()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 2);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; pg OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; E.AD! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_SetRecNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 3);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; pg OLD,xch ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_SetView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 4);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; pt VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) , ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_SetViewClean()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 5);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; pt VERSION(1) SORTING(K) , ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; E.AD! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_SetRecView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 6);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; pb VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) OLD,xch ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_SetRecViewClean()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 7);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; pb VERSION(1) SORTING(K) OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; E.AD! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_RunV()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "XVS Card";
    begin
        TP.Trap();
        Runner.Run(2, 'T.D', 8);
        Observer.Observe('log', Runner.Dump());
        Observer.Observe('tp', TP.K.Value + ',' + TP.V.Value);
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Expect('tp', 'OLD,sto');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_RunK()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "XVS Card";
    begin
        TP.Trap();
        Runner.Run(2, 'T.D', 9);
        Observer.Observe('log', Runner.Dump());
        Observer.Observe('tp', TP.K.Value + ',' + TP.V.Value);
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=B,buf r=OLD,buf ; E.OD x=B,buf r=OLD,buf ; E.AD x=B,buf r=OLD,buf ; E.AD! x=B,buf r=OLD,buf');
        Observer.Expect('tp', 'B,bee');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_RunClean()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "XVS Card";
    begin
        TP.Trap();
        Runner.Run(2, 'T.D', 10);
        Observer.Observe('log', Runner.Dump());
        Observer.Observe('tp', TP.K.Value + ',' + TP.V.Value);
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; E.AD! x=OLD,buf r=OLD,buf');
        Observer.Expect('tp', 'OLD,sto');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_Fpb()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 11);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; fp VERSION(1) SORTING(Field1) WHERE(Field2=1(xf)) ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_FpbClean()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 12);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; fp VERSION(1) SORTING(Field1) ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; E.AD! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_AsgOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 13);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; c OLD,xch ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_AsgOutNo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 14);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_CpyOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 15);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; c OLD,xch ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_CpyOutNo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 16);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_TfOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 17);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; c OLD,xch ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_TfOutNo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 18);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_AsgIn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 19);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; p OLD,asg ; T.D! x=OLD,asg r=OLD,buf ; E.OD x=OLD,asg r=OLD,buf ; E.AD x=OLD,asg r=OLD,buf ; E.AD! x=OLD,asg r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_CpyIn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 20);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; p OLD,cpy ; T.D! x=OLD,cpy r=OLD,buf ; E.OD x=OLD,cpy r=OLD,buf ; E.AD x=OLD,cpy r=OLD,buf ; E.AD! x=OLD,cpy r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_TfIn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 21);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; p OLD,tfi ; T.D! x=OLD,tfi r=OLD,buf ; E.OD x=OLD,tfi r=OLD,buf ; E.AD x=OLD,tfi r=OLD,buf ; E.AD! x=OLD,tfi r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_ParamRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 22);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; r OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; E.AD! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_NamedOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 23);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; n OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; E.AD! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_NamedParam()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 24);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; n OLD,buf ; r OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; E.AD! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_NamedThenParam()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 25);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; n OLD ; r OLD,xch ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_ParamWriteRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 26);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; r OLD,xch ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_XRecWriteParamRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 27);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; r OLD,xch ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_SetRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.BD', 1);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; pg OLD,xch ; E.BD! x=OLD,xch r=OLD,buf ; T.D x=OLD,xch r=OLD,buf ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_SetView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.BD', 4);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; pt VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) , ; E.BD! x=OLD,xch r=OLD,buf ; T.D x=OLD,xch r=OLD,buf ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_RunV()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "XVS Card";
    begin
        TP.Trap();
        Runner.Run(2, 'E.BD', 8);
        Observer.Observe('log', Runner.Dump());
        Observer.Observe('tp', TP.K.Value + ',' + TP.V.Value);
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,xch r=OLD,buf ; T.D x=OLD,xch r=OLD,buf ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Expect('tp', 'OLD,sto');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_Fpb()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.BD', 11);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; fp VERSION(1) SORTING(Field1) WHERE(Field2=1(xf)) ; E.BD! x=OLD,xch r=OLD,buf ; T.D x=OLD,xch r=OLD,buf ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_AsgOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.BD', 13);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; c OLD,xch ; E.BD! x=OLD,xch r=OLD,buf ; T.D x=OLD,xch r=OLD,buf ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_AsgOutNo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.BD', 14);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,xch r=OLD,buf ; T.D x=OLD,xch r=OLD,buf ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_CpyOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.BD', 15);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; c OLD,xch ; E.BD! x=OLD,xch r=OLD,buf ; T.D x=OLD,xch r=OLD,buf ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_TfOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.BD', 17);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; c OLD,xch ; E.BD! x=OLD,xch r=OLD,buf ; T.D x=OLD,xch r=OLD,buf ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_ParamRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.BD', 22);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; r OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; E.AD! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_NamedOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.BD', 23);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; n OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; E.AD! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_NamedThenParam()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.BD', 25);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; n OLD ; r OLD,xch ; E.BD! x=OLD,xch r=OLD,buf ; T.D x=OLD,xch r=OLD,buf ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_SetRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.AD', 1);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; pg OLD,xch ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_SetView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.AD', 4);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; pt VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) , ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_RunV()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "XVS Card";
    begin
        TP.Trap();
        Runner.Run(2, 'E.AD', 8);
        Observer.Observe('log', Runner.Dump());
        Observer.Observe('tp', TP.K.Value + ',' + TP.V.Value);
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Expect('tp', 'B,bee');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_Fpb()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.AD', 11);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; fp VERSION(1) SORTING(Field1) WHERE(Field2=1(xf)) ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_AsgOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.AD', 13);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; c OLD,xch ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_AsgOutNo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.AD', 14);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_CpyOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.AD', 15);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; c OLD,xch ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_TfOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.AD', 17);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; c OLD,xch ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_ParamRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.AD', 22);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; r OLD,buf ; E.AD! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_NamedOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.AD', 23);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; n OLD,buf ; E.AD! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_NamedThenParam()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.AD', 25);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; n OLD ; r OLD,xch ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_SetRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 1);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; pg OLD,xch ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_SetRecClean()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 2);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; pg OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; E.AM! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_SetRecNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 3);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; pg OLD,xch ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_SetView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 4);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; pt VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) , ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_SetViewClean()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 5);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; pt VERSION(1) SORTING(K) , ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; E.AM! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_SetRecView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 6);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; pb VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) OLD,xch ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_SetRecViewClean()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 7);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; pb VERSION(1) SORTING(K) OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; E.AM! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_RunV()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "XVS Card";
    begin
        TP.Trap();
        Runner.Run(3, 'T.M', 8);
        Observer.Observe('log', Runner.Dump());
        Observer.Observe('tp', TP.K.Value + ',' + TP.V.Value);
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Expect('tp', 'OLD,sto');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_RunK()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "XVS Card";
    begin
        TP.Trap();
        Runner.Run(3, 'T.M', 9);
        Observer.Observe('log', Runner.Dump());
        Observer.Observe('tp', TP.K.Value + ',' + TP.V.Value);
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=B,buf r=OLD,buf ; E.OM x=B,buf r=OLD,buf ; E.AM x=B,buf r=OLD,buf ; E.AM! x=B,buf r=OLD,buf');
        Observer.Expect('tp', 'B,bee');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_RunClean()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "XVS Card";
    begin
        TP.Trap();
        Runner.Run(3, 'T.M', 10);
        Observer.Observe('log', Runner.Dump());
        Observer.Observe('tp', TP.K.Value + ',' + TP.V.Value);
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; E.AM! x=OLD,buf r=OLD,buf');
        Observer.Expect('tp', 'OLD,sto');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_Fpb()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 11);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; fp VERSION(1) SORTING(Field1) WHERE(Field2=1(xf)) ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_FpbClean()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 12);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; fp VERSION(1) SORTING(Field1) ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; E.AM! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_AsgOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 13);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; c OLD,xch ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_AsgOutNo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 14);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_CpyOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 15);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; c OLD,xch ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_CpyOutNo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 16);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_TfOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 17);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; c OLD,xch ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_TfOutNo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 18);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_AsgIn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 19);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; p OLD,asg ; T.M! x=OLD,asg r=OLD,buf ; E.OM x=OLD,asg r=OLD,buf ; E.AM x=OLD,asg r=OLD,buf ; E.AM! x=OLD,asg r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_CpyIn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 20);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; p OLD,cpy ; T.M! x=OLD,cpy r=OLD,buf ; E.OM x=OLD,cpy r=OLD,buf ; E.AM x=OLD,cpy r=OLD,buf ; E.AM! x=OLD,cpy r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_TfIn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 21);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; p OLD,tfi ; T.M! x=OLD,tfi r=OLD,buf ; E.OM x=OLD,tfi r=OLD,buf ; E.AM x=OLD,tfi r=OLD,buf ; E.AM! x=OLD,tfi r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_ParamRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 22);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; r OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; E.AM! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_NamedOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 23);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; n OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; E.AM! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_NamedParam()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 24);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; n OLD,buf ; r OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; E.AM! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_NamedThenParam()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 25);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; n OLD ; r OLD,xch ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_ParamWriteRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 26);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; r OLD,xch ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_XRecWriteParamRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 27);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; r OLD,xch ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_SetRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.BM', 1);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; pg OLD,xch ; E.BM! x=OLD,xch r=OLD,buf ; T.M x=OLD,xch r=OLD,buf ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_SetView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.BM', 4);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; pt VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) , ; E.BM! x=OLD,xch r=OLD,buf ; T.M x=OLD,xch r=OLD,buf ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_RunV()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "XVS Card";
    begin
        TP.Trap();
        Runner.Run(3, 'E.BM', 8);
        Observer.Observe('log', Runner.Dump());
        Observer.Observe('tp', TP.K.Value + ',' + TP.V.Value);
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,xch r=OLD,buf ; T.M x=OLD,xch r=OLD,buf ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Expect('tp', 'OLD,sto');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_Fpb()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.BM', 11);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; fp VERSION(1) SORTING(Field1) WHERE(Field2=1(xf)) ; E.BM! x=OLD,xch r=OLD,buf ; T.M x=OLD,xch r=OLD,buf ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_AsgOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.BM', 13);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; c OLD,xch ; E.BM! x=OLD,xch r=OLD,buf ; T.M x=OLD,xch r=OLD,buf ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_AsgOutNo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.BM', 14);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,xch r=OLD,buf ; T.M x=OLD,xch r=OLD,buf ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_CpyOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.BM', 15);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; c OLD,xch ; E.BM! x=OLD,xch r=OLD,buf ; T.M x=OLD,xch r=OLD,buf ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_TfOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.BM', 17);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; c OLD,xch ; E.BM! x=OLD,xch r=OLD,buf ; T.M x=OLD,xch r=OLD,buf ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_ParamRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.BM', 22);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; r OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; E.AM! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_NamedOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.BM', 23);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; n OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; E.AM! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_NamedThenParam()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.BM', 25);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; n OLD ; r OLD,xch ; E.BM! x=OLD,xch r=OLD,buf ; T.M x=OLD,xch r=OLD,buf ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_SetRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.AM', 1);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; pg OLD,xch ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_SetView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.AM', 4);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; pt VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) , ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_RunV()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "XVS Card";
    begin
        TP.Trap();
        Runner.Run(3, 'E.AM', 8);
        Observer.Observe('log', Runner.Dump());
        Observer.Observe('tp', TP.K.Value + ',' + TP.V.Value);
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Expect('tp', 'OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_Fpb()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.AM', 11);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; fp VERSION(1) SORTING(Field1) WHERE(Field2=1(xf)) ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_AsgOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.AM', 13);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; c OLD,xch ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_AsgOutNo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.AM', 14);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_CpyOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.AM', 15);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; c OLD,xch ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_TfOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.AM', 17);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; c OLD,xch ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_ParamRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.AM', 22);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; r OLD,buf ; E.AM! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_NamedOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.AM', 23);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; n OLD,buf ; E.AM! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_NamedThenParam()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.AM', 25);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; n OLD ; r OLD,xch ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_SetRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 1);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; pg OLD,xch ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_SetRecClean()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 2);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; pg OLD,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; E.AR! x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_SetRecNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 3);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; pg OLD,xch ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_SetView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 4);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; pt VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) , ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_SetViewClean()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 5);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; pt VERSION(1) SORTING(K) , ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; E.AR! x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_SetRecView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 6);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; pb VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) OLD,xch ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_SetRecViewClean()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 7);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; pb VERSION(1) SORTING(K) OLD,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; E.AR! x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_RunV()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "XVS Card";
    begin
        TP.Trap();
        Runner.Run(4, 'T.R', 8);
        Observer.Observe('log', Runner.Dump());
        Observer.Observe('tp', TP.K.Value + ',' + TP.V.Value);
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Expect('tp', 'OLD,sto');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_RunK()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "XVS Card";
    begin
        TP.Trap();
        Runner.Run(4, 'T.R', 9);
        Observer.Observe('log', Runner.Dump());
        Observer.Observe('tp', TP.K.Value + ',' + TP.V.Value);
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=B,buf r=REN,buf ; E.OR x=B,buf r=REN,buf ; E.AR x=B,buf r=REN,buf ; E.AR! x=B,buf r=REN,buf');
        Observer.Expect('tp', 'B,bee');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_RunClean()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "XVS Card";
    begin
        TP.Trap();
        Runner.Run(4, 'T.R', 10);
        Observer.Observe('log', Runner.Dump());
        Observer.Observe('tp', TP.K.Value + ',' + TP.V.Value);
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; E.AR! x=OLD,buf r=REN,buf');
        Observer.Expect('tp', 'OLD,sto');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_Fpb()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 11);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; fp VERSION(1) SORTING(Field1) WHERE(Field2=1(xf)) ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_FpbClean()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 12);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; fp VERSION(1) SORTING(Field1) ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; E.AR! x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_AsgOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 13);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; c OLD,xch ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_AsgOutNo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 14);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_CpyOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 15);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; c OLD,xch ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_CpyOutNo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 16);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_TfOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 17);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; c OLD,xch ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_TfOutNo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 18);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_AsgIn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 19);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; p REN,asg ; T.R! x=REN,asg r=REN,buf ; E.OR x=REN,asg r=REN,buf ; E.AR x=REN,asg r=REN,buf ; E.AR! x=REN,asg r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_CpyIn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 20);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; p REN,cpy ; T.R! x=REN,cpy r=REN,buf ; E.OR x=REN,cpy r=REN,buf ; E.AR x=REN,cpy r=REN,buf ; E.AR! x=REN,cpy r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_TfIn()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 21);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; p REN,tfi ; T.R! x=REN,tfi r=REN,buf ; E.OR x=REN,tfi r=REN,buf ; E.AR x=REN,tfi r=REN,buf ; E.AR! x=REN,tfi r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_ParamRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 22);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; r OLD,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; E.AR! x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_NamedOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 23);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; n OLD,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; E.AR! x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_NamedParam()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 24);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; n OLD,buf ; r OLD,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; E.AR! x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_NamedThenParam()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 25);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; n OLD ; r OLD,xch ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_ParamWriteRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 26);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; r OLD,xch ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_XRecWriteParamRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 27);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; r OLD,xch ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_SetRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.BR', 1);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; pg OLD,xch ; E.BR! x=OLD,xch r=REN,buf ; T.R x=OLD,xch r=REN,buf ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_SetView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.BR', 4);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; pt VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) , ; E.BR! x=OLD,xch r=REN,buf ; T.R x=OLD,xch r=REN,buf ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_RunV()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "XVS Card";
    begin
        TP.Trap();
        Runner.Run(4, 'E.BR', 8);
        Observer.Observe('log', Runner.Dump());
        Observer.Observe('tp', TP.K.Value + ',' + TP.V.Value);
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,xch r=REN,buf ; T.R x=OLD,xch r=REN,buf ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Expect('tp', 'OLD,sto');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_Fpb()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.BR', 11);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; fp VERSION(1) SORTING(Field1) WHERE(Field2=1(xf)) ; E.BR! x=OLD,xch r=REN,buf ; T.R x=OLD,xch r=REN,buf ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_AsgOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.BR', 13);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; c OLD,xch ; E.BR! x=OLD,xch r=REN,buf ; T.R x=OLD,xch r=REN,buf ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_AsgOutNo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.BR', 14);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,xch r=REN,buf ; T.R x=OLD,xch r=REN,buf ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_CpyOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.BR', 15);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; c OLD,xch ; E.BR! x=OLD,xch r=REN,buf ; T.R x=OLD,xch r=REN,buf ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_TfOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.BR', 17);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; c OLD,xch ; E.BR! x=OLD,xch r=REN,buf ; T.R x=OLD,xch r=REN,buf ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_ParamRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.BR', 22);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; r OLD,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; E.AR! x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_NamedOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.BR', 23);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; n OLD,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; E.AR! x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_NamedThenParam()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.BR', 25);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; n OLD ; r OLD,xch ; E.BR! x=OLD,xch r=REN,buf ; T.R x=OLD,xch r=REN,buf ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_SetRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.AR', 1);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; pg OLD,xch ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_SetView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.AR', 4);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; pt VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) , ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_RunV()
    var
        Observer: Codeunit "Probe Observer";
        TP: TestPage "XVS Card";
    begin
        TP.Trap();
        Runner.Run(4, 'E.AR', 8);
        Observer.Observe('log', Runner.Dump());
        Observer.Observe('tp', TP.K.Value + ',' + TP.V.Value);
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Expect('tp', 'REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_Fpb()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.AR', 11);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; fp VERSION(1) SORTING(Field1) WHERE(Field2=1(xf)) ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_AsgOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.AR', 13);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; c OLD,xch ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_AsgOutNo()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.AR', 14);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_CpyOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.AR', 15);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; c OLD,xch ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_TfOutRd()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.AR', 17);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; c OLD,xch ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_ParamRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.AR', 22);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; r OLD,buf ; E.AR! x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_NamedOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.AR', 23);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; n OLD,buf ; E.AR! x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_NamedThenParam()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.AR', 25);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; n OLD ; r OLD,xch ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_SetViewNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 28);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; pn VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) , ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; E.AI! x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_SetViewNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.BI', 28);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; pn VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) , ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; E.AI! x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_SetViewNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.AI', 28);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; pn VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) , ; E.AI! x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_SetViewNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 28);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; pn VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) , ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; E.AD! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_SetViewNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.BD', 28);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; pn VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) , ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; E.AD! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_SetViewNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.AD', 28);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; pn VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) , ; E.AD! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_SetViewNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 28);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; pn VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) , ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; E.AM! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_SetViewNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.BM', 28);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; pn VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) , ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; E.AM! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_SetViewNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.AM', 28);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; pn VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) , ; E.AM! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_SetViewNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 28);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; pn VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) , ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; E.AR! x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_SetViewNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.BR', 28);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; pn VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) , ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; E.AR! x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_SetViewNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.AR', 28);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; pn VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) , ; E.AR! x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_FpbNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 29);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; fn VERSION(1) SORTING(Field1) WHERE(Field2=1(xf)) ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; E.AI! x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_FpbNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.BI', 29);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; fn VERSION(1) SORTING(Field1) WHERE(Field2=1(xf)) ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; E.AI! x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_FpbNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.AI', 29);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; fn VERSION(1) SORTING(Field1) WHERE(Field2=1(xf)) ; E.AI! x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_FpbNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 29);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; fn VERSION(1) SORTING(Field1) WHERE(Field2=1(xf)) ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; E.AD! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_FpbNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.BD', 29);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; fn VERSION(1) SORTING(Field1) WHERE(Field2=1(xf)) ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; E.AD! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_FpbNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.AD', 29);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; fn VERSION(1) SORTING(Field1) WHERE(Field2=1(xf)) ; E.AD! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_FpbNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 29);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; fn VERSION(1) SORTING(Field1) WHERE(Field2=1(xf)) ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; E.AM! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_FpbNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.BM', 29);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; fn VERSION(1) SORTING(Field1) WHERE(Field2=1(xf)) ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; E.AM! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_FpbNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.AM', 29);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; fn VERSION(1) SORTING(Field1) WHERE(Field2=1(xf)) ; E.AM! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_FpbNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 29);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; fn VERSION(1) SORTING(Field1) WHERE(Field2=1(xf)) ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; E.AR! x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_FpbNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.BR', 29);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; fn VERSION(1) SORTING(Field1) WHERE(Field2=1(xf)) ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; E.AR! x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_FpbNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.AR', 29);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; fn VERSION(1) SORTING(Field1) WHERE(Field2=1(xf)) ; E.AR! x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Ins_T_ModalV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 30);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; op NEW,xch VERSION(1) SORTING(K) ; h OLD,sto ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Ins_EB_ModalV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.BI', 30);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; op NEW,xch VERSION(1) SORTING(K) ; h OLD,sto ; E.BI! x=NEW,xch r=NEW,buf ; T.I x=NEW,xch r=NEW,buf ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Ins_EA_ModalV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.AI', 30);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; op NEW,xch VERSION(1) SORTING(K) ; h NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Del_T_ModalV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 30);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; op OLD,xch VERSION(1) SORTING(K) ; h OLD,sto ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Del_EB_ModalV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.BD', 30);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; op OLD,xch VERSION(1) SORTING(K) ; h OLD,sto ; E.BD! x=OLD,xch r=OLD,buf ; T.D x=OLD,xch r=OLD,buf ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Del_EA_ModalV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.AD', 30);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; op OLD,xch VERSION(1) SORTING(K) ; h B,bee ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Mod_T_ModalV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 30);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; op OLD,xch VERSION(1) SORTING(K) ; h OLD,sto ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Mod_EB_ModalV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.BM', 30);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; op OLD,xch VERSION(1) SORTING(K) ; h OLD,sto ; E.BM! x=OLD,xch r=OLD,buf ; T.M x=OLD,xch r=OLD,buf ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Mod_EA_ModalV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.AM', 30);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; op OLD,xch VERSION(1) SORTING(K) ; h OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Ren_T_ModalV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 30);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; op OLD,xch VERSION(1) SORTING(K) ; h OLD,sto ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Ren_EB_ModalV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.BR', 30);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; op OLD,xch VERSION(1) SORTING(K) ; h OLD,sto ; E.BR! x=OLD,xch r=REN,buf ; T.R x=OLD,xch r=REN,buf ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Ren_EA_ModalV()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.AR', 30);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; op OLD,xch VERSION(1) SORTING(K) ; h REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Ins_T_ModalK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 31);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; T.I! x=B,buf r=NEW,buf ; E.OI x=B,buf r=NEW,buf ; E.AI x=B,buf r=NEW,buf ; E.AI! x=B,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Ins_EB_ModalK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.BI', 31);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; E.BI! x=B,buf r=NEW,buf ; T.I x=B,buf r=NEW,buf ; T.I! x=B,buf r=NEW,buf ; E.OI x=B,buf r=NEW,buf ; E.AI x=B,buf r=NEW,buf ; E.AI! x=B,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Ins_EA_ModalK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.AI', 31);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; E.AI! x=B,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Del_T_ModalK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 31);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; T.D! x=B,buf r=OLD,buf ; E.OD x=B,buf r=OLD,buf ; E.AD x=B,buf r=OLD,buf ; E.AD! x=B,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Del_EB_ModalK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.BD', 31);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; E.BD! x=B,buf r=OLD,buf ; T.D x=B,buf r=OLD,buf ; T.D! x=B,buf r=OLD,buf ; E.OD x=B,buf r=OLD,buf ; E.AD x=B,buf r=OLD,buf ; E.AD! x=B,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Del_EA_ModalK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.AD', 31);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; E.AD! x=B,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Mod_T_ModalK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 31);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; T.M! x=B,buf r=OLD,buf ; E.OM x=B,buf r=OLD,buf ; E.AM x=B,buf r=OLD,buf ; E.AM! x=B,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Mod_EB_ModalK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.BM', 31);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; E.BM! x=B,buf r=OLD,buf ; T.M x=B,buf r=OLD,buf ; T.M! x=B,buf r=OLD,buf ; E.OM x=B,buf r=OLD,buf ; E.AM x=B,buf r=OLD,buf ; E.AM! x=B,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Mod_EA_ModalK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.AM', 31);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; E.AM! x=B,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Ren_T_ModalK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 31);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; T.R! x=B,buf r=REN,buf ; E.OR x=B,buf r=REN,buf ; E.AR x=B,buf r=REN,buf ; E.AR! x=B,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Ren_EB_ModalK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.BR', 31);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; E.BR! x=B,buf r=REN,buf ; T.R x=B,buf r=REN,buf ; T.R! x=B,buf r=REN,buf ; E.OR x=B,buf r=REN,buf ; E.AR x=B,buf r=REN,buf ; E.AR! x=B,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Ren_EA_ModalK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.AR', 31);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; E.AR! x=B,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Ins_T_ModalRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 32);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; op NEW,xch VERSION(1) SORTING(K) ; h OLD,sto ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Ins_EB_ModalRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.BI', 32);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; op NEW,xch VERSION(1) SORTING(K) ; h OLD,sto ; E.BI! x=NEW,xch r=NEW,buf ; T.I x=NEW,xch r=NEW,buf ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Ins_EA_ModalRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.AI', 32);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; op NEW,xch VERSION(1) SORTING(K) ; h NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Del_T_ModalRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 32);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; op OLD,xch VERSION(1) SORTING(K) ; h OLD,sto ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Del_EB_ModalRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.BD', 32);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; op OLD,xch VERSION(1) SORTING(K) ; h OLD,sto ; E.BD! x=OLD,xch r=OLD,buf ; T.D x=OLD,xch r=OLD,buf ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Del_EA_ModalRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.AD', 32);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; op OLD,xch VERSION(1) SORTING(K) ; h B,bee ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Mod_T_ModalRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 32);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; op OLD,xch VERSION(1) SORTING(K) ; h OLD,sto ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Mod_EB_ModalRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.BM', 32);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; op OLD,xch VERSION(1) SORTING(K) ; h OLD,sto ; E.BM! x=OLD,xch r=OLD,buf ; T.M x=OLD,xch r=OLD,buf ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Mod_EA_ModalRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.AM', 32);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; op OLD,xch VERSION(1) SORTING(K) ; h OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Ren_T_ModalRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 32);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; op OLD,xch VERSION(1) SORTING(K) ; h OLD,sto ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Ren_EB_ModalRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.BR', 32);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; op OLD,xch VERSION(1) SORTING(K) ; h OLD,sto ; E.BR! x=OLD,xch r=REN,buf ; T.R x=OLD,xch r=REN,buf ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Ren_EA_ModalRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.AR', 32);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; op OLD,xch VERSION(1) SORTING(K) ; h REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Ins_T_ModalView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 33);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; op , VERSION(1) SORTING(K) WHERE(V=FILTER(sto)) ; h OLD,sto ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Ins_EB_ModalView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.BI', 33);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; op , VERSION(1) SORTING(K) WHERE(V=FILTER(sto)) ; h OLD,sto ; E.BI! x=NEW,xch r=NEW,buf ; T.I x=NEW,xch r=NEW,buf ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Ins_EA_ModalView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.AI', 33);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; op , VERSION(1) SORTING(K) WHERE(V=FILTER(sto)) ; h OLD,sto ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Del_T_ModalView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 33);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; op , VERSION(1) SORTING(K) WHERE(V=FILTER(sto)) ; h OLD,sto ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Del_EB_ModalView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.BD', 33);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; op , VERSION(1) SORTING(K) WHERE(V=FILTER(sto)) ; h OLD,sto ; E.BD! x=OLD,xch r=OLD,buf ; T.D x=OLD,xch r=OLD,buf ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Del_EA_ModalView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.AD', 33);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; op , VERSION(1) SORTING(K) WHERE(V=FILTER(sto)) ; h , ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Mod_T_ModalView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 33);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; op , VERSION(1) SORTING(K) WHERE(V=FILTER(sto)) ; h OLD,sto ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Mod_EB_ModalView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.BM', 33);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; op , VERSION(1) SORTING(K) WHERE(V=FILTER(sto)) ; h OLD,sto ; E.BM! x=OLD,xch r=OLD,buf ; T.M x=OLD,xch r=OLD,buf ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Mod_EA_ModalView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.AM', 33);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; op , VERSION(1) SORTING(K) WHERE(V=FILTER(sto)) ; h , ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Ren_T_ModalView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 33);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; op , VERSION(1) SORTING(K) WHERE(V=FILTER(sto)) ; h OLD,sto ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Ren_EB_ModalView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.BR', 33);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; op , VERSION(1) SORTING(K) WHERE(V=FILTER(sto)) ; h OLD,sto ; E.BR! x=OLD,xch r=REN,buf ; T.R x=OLD,xch r=REN,buf ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Ren_EA_ModalView()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.AR', 33);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; op , VERSION(1) SORTING(K) WHERE(V=FILTER(sto)) ; h , ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Ins_T_RunPH()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 34);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; op NEW,xch VERSION(1) SORTING(K) ; h OLD,sto ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Ins_EB_RunPH()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.BI', 34);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; op NEW,xch VERSION(1) SORTING(K) ; h OLD,sto ; E.BI! x=NEW,xch r=NEW,buf ; T.I x=NEW,xch r=NEW,buf ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Ins_EA_RunPH()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.AI', 34);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; op NEW,xch VERSION(1) SORTING(K) ; h NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Del_T_RunPH()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 34);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; op OLD,xch VERSION(1) SORTING(K) ; h OLD,sto ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Del_EB_RunPH()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.BD', 34);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; op OLD,xch VERSION(1) SORTING(K) ; h OLD,sto ; E.BD! x=OLD,xch r=OLD,buf ; T.D x=OLD,xch r=OLD,buf ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Del_EA_RunPH()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.AD', 34);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; op OLD,xch VERSION(1) SORTING(K) ; h B,bee ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Mod_T_RunPH()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 34);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; op OLD,xch VERSION(1) SORTING(K) ; h OLD,sto ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Mod_EB_RunPH()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.BM', 34);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; op OLD,xch VERSION(1) SORTING(K) ; h OLD,sto ; E.BM! x=OLD,xch r=OLD,buf ; T.M x=OLD,xch r=OLD,buf ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Mod_EA_RunPH()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.AM', 34);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; op OLD,xch VERSION(1) SORTING(K) ; h OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Ren_T_RunPH()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 34);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; op OLD,xch VERSION(1) SORTING(K) ; h OLD,sto ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Ren_EB_RunPH()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.BR', 34);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; op OLD,xch VERSION(1) SORTING(K) ; h OLD,sto ; E.BR! x=OLD,xch r=REN,buf ; T.R x=OLD,xch r=REN,buf ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Ren_EA_RunPH()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.AR', 34);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; op OLD,xch VERSION(1) SORTING(K) ; h REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Ins_T_RunPHK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 35);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; T.I! x=B,buf r=NEW,buf ; E.OI x=B,buf r=NEW,buf ; E.AI x=B,buf r=NEW,buf ; E.AI! x=B,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Ins_EB_RunPHK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.BI', 35);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; E.BI! x=B,buf r=NEW,buf ; T.I x=B,buf r=NEW,buf ; T.I! x=B,buf r=NEW,buf ; E.OI x=B,buf r=NEW,buf ; E.AI x=B,buf r=NEW,buf ; E.AI! x=B,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Ins_EA_RunPHK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.AI', 35);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; E.AI! x=B,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Del_T_RunPHK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 35);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; T.D! x=B,buf r=OLD,buf ; E.OD x=B,buf r=OLD,buf ; E.AD x=B,buf r=OLD,buf ; E.AD! x=B,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Del_EB_RunPHK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.BD', 35);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; E.BD! x=B,buf r=OLD,buf ; T.D x=B,buf r=OLD,buf ; T.D! x=B,buf r=OLD,buf ; E.OD x=B,buf r=OLD,buf ; E.AD x=B,buf r=OLD,buf ; E.AD! x=B,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Del_EA_RunPHK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.AD', 35);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; E.AD! x=B,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Mod_T_RunPHK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 35);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; T.M! x=B,buf r=OLD,buf ; E.OM x=B,buf r=OLD,buf ; E.AM x=B,buf r=OLD,buf ; E.AM! x=B,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Mod_EB_RunPHK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.BM', 35);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; E.BM! x=B,buf r=OLD,buf ; T.M x=B,buf r=OLD,buf ; T.M! x=B,buf r=OLD,buf ; E.OM x=B,buf r=OLD,buf ; E.AM x=B,buf r=OLD,buf ; E.AM! x=B,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Mod_EA_RunPHK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.AM', 35);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; E.AM! x=B,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Ren_T_RunPHK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 35);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; T.R! x=B,buf r=REN,buf ; E.OR x=B,buf r=REN,buf ; E.AR x=B,buf r=REN,buf ; E.AR! x=B,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Ren_EB_RunPHK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.BR', 35);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; E.BR! x=B,buf r=REN,buf ; T.R x=B,buf r=REN,buf ; T.R! x=B,buf r=REN,buf ; E.OR x=B,buf r=REN,buf ; E.AR x=B,buf r=REN,buf ; E.AR! x=B,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Ren_EA_RunPHK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.AR', 35);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; E.AR! x=B,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_T_NamedFilterRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 36);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; nf VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; E.AI! x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_NamedFilterRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.BI', 36);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; nf VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; E.AI! x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_NamedFilterRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.AI', 36);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; nf VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) ; E.AI! x=NEW,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_T_NamedFilterRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 36);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; nf VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; E.AD! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_NamedFilterRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.BD', 36);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; nf VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; E.AD! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_NamedFilterRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.AD', 36);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; nf VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) ; E.AD! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_T_NamedFilterRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 36);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; nf VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; E.AM! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_NamedFilterRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.BM', 36);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; nf VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; E.AM! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_NamedFilterRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.AM', 36);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; nf VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) ; E.AM! x=OLD,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_T_NamedFilterRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 36);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; nf VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; E.AR! x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_NamedFilterRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.BR', 36);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; nf VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; E.AR! x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_NamedFilterRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.AR', 36);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; nf VERSION(1) SORTING(K) WHERE(V=FILTER(xf)) ; E.AR! x=OLD,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Ins_T_RunPRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 37);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; op NEW,xch VERSION(1) SORTING(K) ; h OLD,sto ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Ins_EB_RunPRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.BI', 37);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; op NEW,xch VERSION(1) SORTING(K) ; h OLD,sto ; E.BI! x=NEW,xch r=NEW,buf ; T.I x=NEW,xch r=NEW,buf ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Ins_EA_RunPRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.AI', 37);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; op NEW,xch VERSION(1) SORTING(K) ; h NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Del_T_RunPRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 37);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; op OLD,xch VERSION(1) SORTING(K) ; h OLD,sto ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Del_EB_RunPRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.BD', 37);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; op OLD,xch VERSION(1) SORTING(K) ; h OLD,sto ; E.BD! x=OLD,xch r=OLD,buf ; T.D x=OLD,xch r=OLD,buf ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Del_EA_RunPRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.AD', 37);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; op OLD,xch VERSION(1) SORTING(K) ; h B,bee ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Mod_T_RunPRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 37);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; op OLD,xch VERSION(1) SORTING(K) ; h OLD,sto ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Mod_EB_RunPRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.BM', 37);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; op OLD,xch VERSION(1) SORTING(K) ; h OLD,sto ; E.BM! x=OLD,xch r=OLD,buf ; T.M x=OLD,xch r=OLD,buf ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Mod_EA_RunPRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.AM', 37);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; op OLD,xch VERSION(1) SORTING(K) ; h OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Ren_T_RunPRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 37);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; op OLD,xch VERSION(1) SORTING(K) ; h OLD,sto ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Ren_EB_RunPRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.BR', 37);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; op OLD,xch VERSION(1) SORTING(K) ; h OLD,sto ; E.BR! x=OLD,xch r=REN,buf ; T.R x=OLD,xch r=REN,buf ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_PH')]
    procedure Ren_EA_RunPRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.AR', 37);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; op OLD,xch VERSION(1) SORTING(K) ; h REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Ins_T_ModalKNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'T.I', 38);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; T.I! x=B,buf r=NEW,buf ; E.OI x=B,buf r=NEW,buf ; E.AI x=B,buf r=NEW,buf ; E.AI! x=B,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Ins_EB_ModalKNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.BI', 38);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; E.BI! x=B,buf r=NEW,buf ; T.I x=B,buf r=NEW,buf ; T.I! x=B,buf r=NEW,buf ; E.OI x=B,buf r=NEW,buf ; E.AI x=B,buf r=NEW,buf ; E.AI! x=B,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Ins_EA_ModalKNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.AI', 38);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; E.AI! x=B,buf r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Del_T_ModalKNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'T.D', 38);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; T.D! x=B,buf r=OLD,buf ; E.OD x=B,buf r=OLD,buf ; E.AD x=B,buf r=OLD,buf ; E.AD! x=B,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Del_EB_ModalKNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.BD', 38);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; E.BD! x=B,buf r=OLD,buf ; T.D x=B,buf r=OLD,buf ; T.D! x=B,buf r=OLD,buf ; E.OD x=B,buf r=OLD,buf ; E.AD x=B,buf r=OLD,buf ; E.AD! x=B,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Del_EA_ModalKNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.AD', 38);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; E.AD! x=B,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Mod_T_ModalKNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'T.M', 38);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; T.M! x=B,buf r=OLD,buf ; E.OM x=B,buf r=OLD,buf ; E.AM x=B,buf r=OLD,buf ; E.AM! x=B,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Mod_EB_ModalKNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.BM', 38);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; E.BM! x=B,buf r=OLD,buf ; T.M x=B,buf r=OLD,buf ; T.M! x=B,buf r=OLD,buf ; E.OM x=B,buf r=OLD,buf ; E.AM x=B,buf r=OLD,buf ; E.AM! x=B,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Mod_EA_ModalKNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.AM', 38);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; E.AM! x=B,buf r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Ren_T_ModalKNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'T.R', 38);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; T.R! x=B,buf r=REN,buf ; E.OR x=B,buf r=REN,buf ; E.AR x=B,buf r=REN,buf ; E.AR! x=B,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Ren_EB_ModalKNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.BR', 38);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; E.BR! x=B,buf r=REN,buf ; T.R x=B,buf r=REN,buf ; T.R! x=B,buf r=REN,buf ; E.OR x=B,buf r=REN,buf ; E.AR x=B,buf r=REN,buf ; E.AR! x=B,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XVS_MPH')]
    procedure Ren_EA_ModalKNamed()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.AR', 38);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; op B,buf VERSION(1) SORTING(K) ; h B,bee ; E.AR! x=B,buf r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_ParamWriteRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.BI', 26);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; r NEW,xch ; E.BI! x=NEW,xch r=NEW,buf ; T.I x=NEW,xch r=NEW,buf ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_ParamWriteRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.AI', 26);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; r NEW,xch ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_ParamWriteRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.BD', 26);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; r OLD,xch ; E.BD! x=OLD,xch r=OLD,buf ; T.D x=OLD,xch r=OLD,buf ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_ParamWriteRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.AD', 26);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; r OLD,xch ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_ParamWriteRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.BM', 26);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; r OLD,xch ; E.BM! x=OLD,xch r=OLD,buf ; T.M x=OLD,xch r=OLD,buf ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_ParamWriteRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.AM', 26);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; r OLD,xch ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_ParamWriteRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.BR', 26);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; r OLD,xch ; E.BR! x=OLD,xch r=REN,buf ; T.R x=OLD,xch r=REN,buf ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_ParamWriteRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.AR', 26);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; r OLD,xch ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EB_XRecWriteParamRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.BI', 27);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; r NEW,xch ; E.BI! x=NEW,xch r=NEW,buf ; T.I x=NEW,xch r=NEW,buf ; T.I! x=NEW,xch r=NEW,buf ; E.OI x=NEW,xch r=NEW,buf ; E.AI x=NEW,xch r=NEW,buf ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ins_EA_XRecWriteParamRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(1, 'E.AI', 27);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BI x=NEW,buf r=NEW,buf ; E.BI! x=NEW,buf r=NEW,buf ; T.I x=NEW,buf r=NEW,buf ; T.I! x=NEW,buf r=NEW,buf ; E.OI x=NEW,buf r=NEW,buf ; E.AI x=NEW,buf r=NEW,buf ; r NEW,xch ; E.AI! x=NEW,xch r=NEW,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EB_XRecWriteParamRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.BD', 27);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; r OLD,xch ; E.BD! x=OLD,xch r=OLD,buf ; T.D x=OLD,xch r=OLD,buf ; T.D! x=OLD,xch r=OLD,buf ; E.OD x=OLD,xch r=OLD,buf ; E.AD x=OLD,xch r=OLD,buf ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Del_EA_XRecWriteParamRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(2, 'E.AD', 27);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BD x=OLD,buf r=OLD,buf ; E.BD! x=OLD,buf r=OLD,buf ; T.D x=OLD,buf r=OLD,buf ; T.D! x=OLD,buf r=OLD,buf ; E.OD x=OLD,buf r=OLD,buf ; E.AD x=OLD,buf r=OLD,buf ; r OLD,xch ; E.AD! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EB_XRecWriteParamRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.BM', 27);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; r OLD,xch ; E.BM! x=OLD,xch r=OLD,buf ; T.M x=OLD,xch r=OLD,buf ; T.M! x=OLD,xch r=OLD,buf ; E.OM x=OLD,xch r=OLD,buf ; E.AM x=OLD,xch r=OLD,buf ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Mod_EA_XRecWriteParamRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(3, 'E.AM', 27);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BM x=OLD,buf r=OLD,buf ; E.BM! x=OLD,buf r=OLD,buf ; T.M x=OLD,buf r=OLD,buf ; T.M! x=OLD,buf r=OLD,buf ; E.OM x=OLD,buf r=OLD,buf ; E.AM x=OLD,buf r=OLD,buf ; r OLD,xch ; E.AM! x=OLD,xch r=OLD,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EB_XRecWriteParamRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.BR', 27);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; r OLD,xch ; E.BR! x=OLD,xch r=REN,buf ; T.R x=OLD,xch r=REN,buf ; T.R! x=OLD,xch r=REN,buf ; E.OR x=OLD,xch r=REN,buf ; E.AR x=OLD,xch r=REN,buf ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [Test]
    procedure Ren_EA_XRecWriteParamRead()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Runner.Run(4, 'E.AR', 27);
        Observer.Observe('log', Runner.Dump());
        Observer.Expect('log', 'E.BR x=OLD,buf r=REN,buf ; E.BR! x=OLD,buf r=REN,buf ; T.R x=OLD,buf r=REN,buf ; T.R! x=OLD,buf r=REN,buf ; E.OR x=OLD,buf r=REN,buf ; E.AR x=OLD,buf r=REN,buf ; r OLD,xch ; E.AR! x=OLD,xch r=REN,buf');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure XVS_MPH(var P: TestPage "XVS Card2")
    begin
        Runner.Note('h ' + P.K.Value + ',' + P.V.Value);
        P.OK().Invoke();
    end;

    [PageHandler]
    procedure XVS_PH(var P: TestPage "XVS Card2")
    begin
        Runner.Note('h ' + P.K.Value + ',' + P.V.Value);
    end;
}
