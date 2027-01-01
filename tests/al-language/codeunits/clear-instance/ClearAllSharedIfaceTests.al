// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: the objects in ClearAllSharedIfaceObjects.al (tables 99871 and 99872, codeunits 99860 to 99864, page 99892, report 99600)
// Probe: measured on BC 28.5 on Linux (al-runner issue 12493), observed first, then asserted.
// Shape: a holder has a codeunit global "Def" and an Interface global "Cur". "Initialize" runs ClearAll() and then assigns
//   the handler to Cur. Another variable (the holder's Def, a caller's codeunit variable or a caller's Interface variable)
//   shares the instance. State text: v = Text, c = call counter, r = record field, f = record filters, t = temporary rows.
// Facts:
//   - ClearAll() resets a shared codeunit instance in place (Text, Integer, record fields and filters), for every variable
//     that shares it. Its temporary rows stay. This is so for a plain codeunit, SingleInstance, page, report and table
//     holder, with a handler that was never called or was called before.
//   - ClearAll() resets the instance behind a holder's Interface global too; the Interface global stays assigned.
//   - A List or Dictionary of the interface is only emptied: ClearAll() does not reset the instances in it, unless the
//     same instance is also a codeunit global of the holder.
//   - Clear(codeunit variable) on a shared instance gives that variable a new empty instance; the other variables keep the
//     old one. Clear(Interface variable) only unassigns it.
// Not measured: a page, report or table holder with an Interface variable sharer or with lists; a SingleInstance handler;
//   an array of interfaces.

codeunit 99865 "CAS Shared Iface Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        R: Text;

    local procedure A(Tag: Text; T: Text)
    begin
        R += ' {' + Tag + '}' + T;
    end;

    local procedure Expect(Cell: Text; Expected: Text)
    var
        Actual: Text;
    begin
        Actual := R;
        R := '';
        Assert.AreEqual(Expected, Actual, Cell);
    end;

    [Test]
    procedure C01_Plain_NeverCalled()
    var
        H: Codeunit "CAS Plain";
    begin
        R := '';
        H.InitDefault();
        A('1', H.Call());
        A('2', H.Call());
        H.SetDef('Z');
        A('3', H.Call());
        A('def', H.DefState());
        H.InitDefault();
        A('def2', H.DefState());
        A('4', H.Call());
        Expect('C01 plain holder, handler never called',
            ' {1}h1/1 {2}h2/2 {3}hZ3/3 {def}v=Z c=3 r=Z f=No.: Z t=1 {def2}v= c=0 r= f= t=1 {4}h1/1');
    end;

    // The three cells of the SingleInstance holder are one test: the holder keeps its state for the whole session,
    // so each cell starts from the state the one before it left. This is the order in which they were measured.
    [Test]
    procedure C02_C07_C14_SingleInstanceHolder()
    var
        H: Codeunit "CAS Single";
        V: Codeunit "CAS Handler";
    begin
        R := '';
        H.InitDefault();
        A('1', H.Call());
        A('2', H.Call());
        H.SetDef('Z');
        A('3', H.Call());
        A('def', H.DefState());
        H.InitDefault();
        A('def2', H.DefState());
        A('4', H.Call());
        Expect('C02 SingleInstance holder, handler never called',
            ' {1}h1/1 {2}h2/2 {3}hZ3/3 {def}v=Z c=3 r=Z f=No.: Z t=1 {def2}v= c=0 r= f= t=1 {4}h1/1');

        H.SetDef('Y');
        A('pre', H.DefState());
        H.InitDefault();
        A('def', H.DefState());
        A('1', H.Call());
        A('def1', H.DefState());
        Expect('C07 SingleInstance holder, handler called before',
            ' {pre}v=Y c=1 r=Y f=No.: Y t=2 {def}v= c=0 r= f= t=2 {1}h1/1 {def1}v= c=1 r= f= t=2');

        V.SetValue('Y');
        H.Initialize(V);
        A('1', H.Call());
        H.Initialize(V);
        A('v2', V.State());
        A('2', H.Call());
        Expect('C14 SingleInstance holder, caller codeunit variable', ' {1}hY1/1 {v2}v= c=0 r= f= t=1 {2}h1/1');
    end;

    [Test]
    procedure C03_Page_NeverCalled()
    var
        H: Page "CAS Page";
    begin
        R := '';
        H.InitDefault();
        A('1', H.Call());
        A('2', H.Call());
        H.SetDef('Z');
        A('3', H.Call());
        A('def', H.DefState());
        H.InitDefault();
        A('def2', H.DefState());
        A('4', H.Call());
        Expect('C03 page holder, handler never called',
            ' {1}h1/1 {2}h2/2 {3}hZ3/3 {def}v=Z c=3 r=Z f=No.: Z t=1 {def2}v= c=0 r= f= t=1 {4}h1/1');
    end;

    [Test]
    procedure C04_Report_NeverCalled()
    var
        H: Report "CAS Report";
    begin
        R := '';
        H.InitDefault();
        A('1', H.Call());
        A('2', H.Call());
        H.SetDef('Z');
        A('3', H.Call());
        A('def', H.DefState());
        H.InitDefault();
        A('def2', H.DefState());
        A('4', H.Call());
        Expect('C04 report holder, handler never called',
            ' {1}h1/1 {2}h2/2 {3}hZ3/3 {def}v=Z c=3 r=Z f=No.: Z t=1 {def2}v= c=0 r= f= t=1 {4}h1/1');
    end;

    [Test]
    procedure C05_Table_NeverCalled()
    var
        H: Record "CAS Table";
    begin
        R := '';
        H.InitDefault();
        A('1', H.Call());
        A('2', H.Call());
        H.SetDef('Z');
        A('3', H.Call());
        A('def', H.DefState());
        H.InitDefault();
        A('def2', H.DefState());
        A('4', H.Call());
        Expect('C05 table holder, handler never called',
            ' {1}h1/1 {2}h2/2 {3}hZ3/3 {def}v=Z c=3 r=Z f=No.: Z t=1 {def2}v= c=0 r= f= t=1 {4}h1/1');
    end;

    [Test]
    procedure C06_Plain_CalledBefore()
    var
        H: Codeunit "CAS Plain";
    begin
        R := '';
        H.SetDef('Z');
        A('pre', H.DefState());
        H.InitDefault();
        A('def', H.DefState());
        A('1', H.Call());
        A('def1', H.DefState());
        Expect('C06 plain holder, handler called before',
            ' {pre}v=Z c=0 r=Z f=No.: Z t=1 {def}v= c=0 r= f= t=1 {1}h1/1 {def1}v= c=1 r= f= t=1');
    end;

    [Test]
    procedure C08_Page_CalledBefore()
    var
        H: Page "CAS Page";
    begin
        R := '';
        H.SetDef('Z');
        H.InitDefault();
        A('def', H.DefState());
        A('1', H.Call());
        Expect('C08 page holder, handler called before', ' {def}v= c=0 r= f= t=1 {1}h1/1');
    end;

    [Test]
    procedure C09_Report_CalledBefore()
    var
        H: Report "CAS Report";
    begin
        R := '';
        H.SetDef('Z');
        H.InitDefault();
        A('def', H.DefState());
        A('1', H.Call());
        Expect('C09 report holder, handler called before', ' {def}v= c=0 r= f= t=1 {1}h1/1');
    end;

    [Test]
    procedure C10_Table_CalledBefore()
    var
        H: Record "CAS Table";
    begin
        R := '';
        H.SetDef('Z');
        H.InitDefault();
        A('def', H.DefState());
        A('1', H.Call());
        Expect('C10 table holder, handler called before', ' {def}v= c=0 r= f= t=1 {1}h1/1');
    end;

    // The holder's Interface global shares the instance with the caller's codeunit variable.
    [Test]
    procedure C11_Plain_CallerVar()
    var
        H: Codeunit "CAS Plain";
        V: Codeunit "CAS Handler";
    begin
        R := '';
        V.SetValue('Y');
        H.Initialize(V);
        A('1', H.Call());
        A('v1', V.State());
        H.Initialize(V);
        A('v2', V.State());
        A('2', H.Call());
        V.SetValue('X');
        A('3', H.Call());
        Expect('C11 plain holder, caller codeunit variable',
            ' {1}hY1/1 {v1}v=Y c=1 r=Y f=No.: Y t=1 {v2}v= c=0 r= f= t=1 {2}h1/1 {3}hX2/2');
    end;

    [Test]
    procedure C12_Plain_CallerVarOtherNext()
    var
        H: Codeunit "CAS Plain";
        V: Codeunit "CAS Handler";
        W: Codeunit "CAS Handler";
    begin
        R := '';
        V.SetValue('Y');
        H.Initialize(V);
        W.SetValue('W');
        H.Initialize(W);
        A('v', V.State());
        A('w', W.State());
        A('cur', H.CurState());
        Expect('C12 another instance assigned next',
            ' {v}v= c=0 r= f= t=1 {w}v=W c=0 r=W f=No.: W t=1 {cur}v=W c=0 r=W f=No.: W t=1');
    end;

    [Test]
    procedure C13_Plain_ClearAllOnly()
    var
        H: Codeunit "CAS Plain";
        V: Codeunit "CAS Handler";
        T: Text;
    begin
        R := '';
        V.SetValue('Y');
        H.Use(V);
        H.DoClearAll();
        A('v', V.State());
        A('curOk', Format(H.TryCurState(T)) + ' ' + T + ' ' + GetLastErrorText());
        V.SetValue('N');
        H.Use(V);
        A('again', H.CurState());
        Expect('C13 ClearAll only: the Interface global stays assigned',
            ' {v}v= c=0 r= f= t=1 {curOk}Yes v= c=0 r= f= t=1  {again}v=N c=0 r=N f=No.: N t=2');
    end;

    [Test]
    procedure C15_Page_CallerVar()
    var
        H: Page "CAS Page";
        V: Codeunit "CAS Handler";
    begin
        R := '';
        V.SetValue('Y');
        H.Initialize(V);
        A('1', H.Call());
        H.Initialize(V);
        A('v2', V.State());
        A('2', H.Call());
        Expect('C15 page holder, caller codeunit variable', ' {1}hY1/1 {v2}v= c=0 r= f= t=1 {2}h1/1');
    end;

    [Test]
    procedure C16_Report_CallerVar()
    var
        H: Report "CAS Report";
        V: Codeunit "CAS Handler";
    begin
        R := '';
        V.SetValue('Y');
        H.Initialize(V);
        A('1', H.Call());
        H.Initialize(V);
        A('v2', V.State());
        A('2', H.Call());
        Expect('C16 report holder, caller codeunit variable', ' {1}hY1/1 {v2}v= c=0 r= f= t=1 {2}h1/1');
    end;

    [Test]
    procedure C17_Table_CallerVar()
    var
        H: Record "CAS Table";
        V: Codeunit "CAS Handler";
    begin
        R := '';
        V.SetValue('Y');
        H.Initialize(V);
        A('1', H.Call());
        H.Initialize(V);
        A('v2', V.State());
        A('2', H.Call());
        Expect('C17 table holder, caller codeunit variable', ' {1}hY1/1 {v2}v= c=0 r= f= t=1 {2}h1/1');
    end;

    // The caller holds an Interface variable.
    [Test]
    procedure C18_Plain_CallerIface()
    var
        H: Codeunit "CAS Plain";
        V: Codeunit "CAS Handler";
        I: Interface "CAS IFace";
    begin
        R := '';
        I := V;
        I.SetValue('Y');
        H.Initialize(I);
        H.Initialize(I);
        A('i', I.State());
        A('v', V.State());
        A('1', H.Call());
        Expect('C18 caller Interface variable', ' {i}v= c=0 r= f= t=1 {v}v= c=0 r= f= t=1 {1}h1/1');
    end;

    // Clear(Var) in place of ClearAll().
    [Test]
    procedure C19_ClearDefShared()
    var
        H: Codeunit "CAS Plain";
    begin
        R := '';
        H.InitDefault();
        H.SetDef('Z');
        A('1', H.Call());
        H.ClearDef();
        A('def', H.DefState());
        A('cur', H.CurState());
        H.SetDef('Q');
        A('def2', H.DefState());
        A('cur2', H.CurState());
        Expect('C19 Clear of the codeunit global',
            ' {1}hZ1/1 {def}v= c=0 r= f= t=0 {cur}v=Z c=1 r=Z f=No.: Z t=1 {def2}v=Q c=0 r=Q f=No.: Q t=1 {cur2}v=Z c=1 r=Z f=No.: Z t=1');
    end;

    [Test]
    procedure C20_ClearCurShared()
    var
        H: Codeunit "CAS Plain";
        V: Codeunit "CAS Handler";
        T: Text;
    begin
        R := '';
        V.SetValue('Y');
        H.Use(V);
        H.ClearCur();
        A('v', V.State());
        A('curOk', Format(H.TryCurState(T)) + ' ' + T + ' ' + GetLastErrorText());
        Expect('C20 Clear of the Interface global', ' {v}v=Y c=0 r=Y f=No.: Y t=1 {curOk}No  Interface not initialized');
    end;

    [Test]
    procedure C21_ClearCallerVar()
    var
        H: Codeunit "CAS Plain";
        V: Codeunit "CAS Handler";
    begin
        R := '';
        V.SetValue('Y');
        H.Use(V);
        Clear(V);
        A('v', V.State());
        A('cur', H.CurState());
        V.SetValue('N');
        A('cur2', H.CurState());
        Expect('C21 Clear of the caller codeunit variable',
            ' {v}v= c=0 r= f= t=0 {cur}v=Y c=0 r=Y f=No.: Y t=1 {cur2}v=Y c=0 r=Y f=No.: Y t=1');
    end;

    // List and Dictionary of the interface.
    [Test]
    procedure C22_ListDictNeverCalled()
    var
        H: Codeunit "CAS Plain";
    begin
        R := '';
        H.ListDefault();
        H.DoClearAll();
        A('counts', H.ListCount());
        A('def', H.DefState());
        Expect('C22 List and Dictionary of the holder', ' {counts}0,0 {def}v= c=0 r= f= t=0');
    end;

    [Test]
    procedure C23_ListDictTestShares()
    var
        V: Codeunit "CAS Handler";
        L: List of [Interface "CAS IFace"];
        D: Dictionary of [Integer, Interface "CAS IFace"];
    begin
        R := '';
        V.SetValue('Y');
        L.Add(V);
        D.Add(1, V);
        ClearAll();
        A('counts', Format(L.Count()) + ',' + Format(D.Count()));
        A('v', V.State());
        Expect('C23 ClearAll in the test codeunit: its locals stay', ' {counts}1,1 {v}v=Y c=0 r=Y f=No.: Y t=1');
    end;

    [Test]
    procedure C24_ListDictHolderClearAllCallerShares()
    var
        H: Codeunit "CAS List Holder";
        V: Codeunit "CAS Handler";
    begin
        R := '';
        V.SetValue('Y');
        H.Add(V);
        H.DoClearAll();
        A('counts', H.Counts());
        A('v', V.State());
        V.SetValue('N');
        H.Add(V);
        A('after', H.First());
        Expect('C24 the instances in a cleared List are not reset',
            ' {counts}0,0 {v}v=Y c=0 r=Y f=No.: Y t=1 {after}v=N c=0 r=N f=No.: N t=2');
    end;

    [Test]
    procedure C25_ListDictOwnGlobalCalled()
    var
        H: Codeunit "CAS Plain";
    begin
        R := '';
        H.SetDef('Z');
        H.ListDefault();
        H.DoClearAll();
        A('counts', H.ListCount());
        A('def', H.DefState());
        Expect('C25 listed instance that is also a global', ' {counts}0,0 {def}v= c=0 r= f= t=1');
    end;

    // Second level.
    [Test]
    procedure C26_SecondLevelNeverCalled()
    var
        H: Codeunit "CAS Plain";
        M: Codeunit "CAS Mid";
    begin
        R := '';
        M.Init();
        H.Initialize(M);
        A('1', H.Call());
        M.SetValue('Z');
        A('2', H.Call());
        H.Initialize(M);
        A('m', M.State());
        M.Init();
        A('3', H.Call());
        A('m2', M.State());
        Expect('C26 second level, never called',
            ' {1}mid:h1/1 {2}midZ:hZ2/2 {m} inner v= c=0 r= f= t=1 {3}mid:h1/1 {m2} inner v= c=1 r= f= t=1');
    end;

    [Test]
    procedure C27_SecondLevelCalled()
    var
        M: Codeunit "CAS Mid";
    begin
        R := '';
        M.SetValue('Z');
        M.Init();
        A('m', M.State());
        A('1', M.Name());
        M.Init();
        A('m2', M.State());
        A('2', M.Name());
        Expect('C27 second level, called', ' {m} inner v= c=0 r= f= t=1 {1}mid:h1 {m2} inner v= c=0 r= f= t=1 {2}mid:h1');
    end;
}
