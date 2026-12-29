// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: the objects in ClearAllKindsObjects.al
// Probe: measured on BC 28.5 on Linux (al-runner issue 12493), observed first, then asserted.
// State text: v = Text, c = call counter, r = record field, f = record filters, t = temporary rows.
// Facts:
//   - ClearAll() never unassigns an Interface global: not in a codeunit, page or test codeunit, shared or not, and not
//     an array element. The instance behind it is reset (temporary rows stay).
//   - A SingleInstance codeunit instance is not reset, and the Interface global that holds it stays assigned.
//   - A SingleInstance codeunit, page, report or table that holds a caller's Interface variable resets that instance.
// Not measured: BC 27.5 and 29.0. Clear(variable) on a SingleInstance codeunit. Kinds of global variables under a
//   report, table, SingleInstance or test codeunit holder.

codeunit 93945 "CAK Stays Assigned Tests"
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
    procedure ClearAll_Codeunit_UnsharedIfaceGlobal_StaysAssigned()
    var
        H: Codeunit "CAK Own";
    begin
        R := '';
        H.InitOwn();
        A('before', H.CurState());
        H.DoClearAll();
        A('after', H.CurState());
        A('call', H.Call());
        A('again', H.CurState());
        Expect('D1 codeunit', ' {before}v=Y c=1 r=Y f=No.: Y t=1 {after}v= c=0 r= f= t=1 {call}h1 {again}v= c=1 r= f= t=1');
    end;

    [Test]
    procedure ClearAll_Page_UnsharedIfaceGlobal_StaysAssigned()
    var
        H: Page "CAK Own Page";
    begin
        R := '';
        H.InitOwn();
        A('before', H.CurState());
        H.DoClearAll();
        A('after', H.CurState());
        A('call', H.Call());
        A('again', H.CurState());
        Expect('D2 page', ' {before}v=Y c=1 r=Y f=No.: Y t=1 {after}v= c=0 r= f= t=1 {call}h1 {again}v= c=1 r= f= t=1');
    end;

    [Test]
    procedure ClearAll_IfaceGlobalHandedOut_IsTheSameInstance()
    var
        H: Codeunit "CAK Own";
        I: Interface "CAK IFace";
    begin
        R := '';
        H.InitOwn();
        H.DoClearAll();
        I := H.GetCur();
        A('i', I.State());
        I.SetValue('N');
        A('cur', H.CurState());
        Expect('D3 handed out after ClearAll', ' {i}v= c=0 r= f= t=1 {cur}v=N c=0 r=N f=No.: N t=2');
    end;

    [Test]
    procedure ClearAll_ArrayOfInterface_ElementsStayAssigned()
    var
        H: Codeunit "CAK Arr Owner";
        V: Codeunit "CAK Handler";
        W: Codeunit "CAK Handler";
    begin
        R := '';
        V.SetValue('Y');
        H.Setup(V);
        H.GetCu(W);
        H.DoClearAll();
        A('v', V.State());
        A('if1', H.IfState(1));
        A('if2', H.IfState(2));
        A('if3', H.IfState(3));
        A('cu1', H.CuState(1));
        A('cu2', H.CuState(2));
        A('w', W.State());
        Expect('E4 arrays of interfaces and codeunits',
            ' {v}v= c=0 r= f= t=1 {if1}v= c=0 r= f= t=1 {if2}v= c=0 r= f= t=1 {if3}ERR Interface not initialized {cu1}v= c=0 r= f= t=1 {cu2}v= c=0 r= f= t=1 {w}v= c=0 r= f= t=1');
    end;
}

codeunit 93946 "CAK SI Instance Tests"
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
    procedure ClearAll_SingleInstanceBehindIfaceGlobal_NotReset()
    var
        H: Codeunit "CAK Iface Owner";
        S: Codeunit "CAK Single One";
        S2: Codeunit "CAK Single One";
        I: Interface "CAK IFace";
    begin
        R := '';
        S.SetValue('Y');
        S.Name();
        I := S;
        H.Use(I);
        H.DoClearAll();
        A('v', S.State());
        A('other', S2.State());
        A('i', I.State());
        A('cur', H.CurState());
        Expect('E1 caller variables and Interface global', ' {v}v=Y c=1 t=1 {other}v=Y c=1 t=1 {i}v=Y c=1 t=1 {cur}v=Y c=1 t=1');
    end;

    [Test]
    procedure ClearAll_SingleInstanceCodeunitGlobal_NotReset()
    var
        H: Codeunit "CAK Single Global Owner";
        S: Codeunit "CAK Single Two";
    begin
        R := '';
        H.Setup();
        H.DoClearAll();
        A('def', H.DefState());
        A('v', S.State());
        A('cur', H.CurState());
        Expect('E2 holder codeunit global', ' {def}v=Y c=1 t=1 {v}v=Y c=1 t=1 {cur}v=Y c=1 t=1');
    end;

    [Test]
    procedure ClearAll_Page_SingleInstanceIfaceGlobal_NotReset()
    var
        H: Page "CAK Iface Page";
        S: Codeunit "CAK Single Three";
    begin
        R := '';
        S.SetValue('Y');
        S.Name();
        H.Use(S);
        H.DoClearAll();
        A('v', S.State());
        A('cur', H.CurState());
        Expect('E3 page holder', ' {v}v=Y c=1 t=1 {cur}v=Y c=1 t=1');
    end;
}

codeunit 93947 "CAK Holder Kind Tests"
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
    procedure ClearAll_SingleInstanceHolder_ResetsCallerIfaceInstance()
    var
        H: Codeunit "CAK Single";
        V: Codeunit "CAK Handler";
        I: Interface "CAK IFace";
    begin
        R := '';
        I := V;
        I.SetValue('Y');
        H.Initialize(I);
        H.Initialize(I);
        A('i', I.State());
        A('v', V.State());
        A('cur', H.CurState());
        A('1', H.Call());
        Expect('A1 SingleInstance codeunit', ' {i}v= c=0 r= f= t=1 {v}v= c=0 r= f= t=1 {cur}v= c=0 r= f= t=1 {1}h1/1');
    end;

    [Test]
    procedure ClearAll_PageHolder_ResetsCallerIfaceInstance()
    var
        H: Page "CAK Holder Page";
        V: Codeunit "CAK Handler";
        I: Interface "CAK IFace";
    begin
        R := '';
        I := V;
        I.SetValue('Y');
        H.Initialize(I);
        H.Initialize(I);
        A('i', I.State());
        A('v', V.State());
        A('cur', H.CurState());
        A('1', H.Call());
        Expect('A2 page', ' {i}v= c=0 r= f= t=1 {v}v= c=0 r= f= t=1 {cur}v= c=0 r= f= t=1 {1}h1/1');
    end;

    [Test]
    procedure ClearAll_ReportHolder_ResetsCallerIfaceInstance()
    var
        H: Report "CAK Holder Report";
        V: Codeunit "CAK Handler";
        I: Interface "CAK IFace";
    begin
        R := '';
        I := V;
        I.SetValue('Y');
        H.Initialize(I);
        H.Initialize(I);
        A('i', I.State());
        A('v', V.State());
        A('cur', H.CurState());
        A('1', H.Call());
        Expect('A3 report', ' {i}v= c=0 r= f= t=1 {v}v= c=0 r= f= t=1 {cur}v= c=0 r= f= t=1 {1}h1/1');
    end;

    [Test]
    procedure ClearAll_TableHolder_ResetsCallerIfaceInstance()
    var
        H: Record "CAK Holder Table";
        V: Codeunit "CAK Handler";
        I: Interface "CAK IFace";
    begin
        R := '';
        I := V;
        I.SetValue('Y');
        H.Initialize(I);
        H.Initialize(I);
        A('i', I.State());
        A('v', V.State());
        A('cur', H.CurState());
        A('1', H.Call());
        Expect('A4 table', ' {i}v= c=0 r= f= t=1 {v}v= c=0 r= f= t=1 {cur}v= c=0 r= f= t=1 {1}h1/1');
    end;
}

// The test codeunit itself runs ClearAll(). Its globals are Def, GI and N.
codeunit 93948 "CAK Test Owner Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Def: Codeunit "CAK Handler";
        GI: Interface "CAK IFace";
        N: Integer;

    [TryFunction]
    local procedure TryGI(var S: Text)
    begin
        S := GI.State();
    end;

    local procedure GIState(): Text
    var
        S: Text;
    begin
        if TryGI(S) then
            exit(S);
        exit('ERR ' + GetLastErrorText());
    end;

    [Test]
    procedure ClearAll_TestCodeunit_ResetsSharedCodeunitGlobal()
    var
        Assert: Codeunit Assert;
        V: Codeunit "CAK Handler";
    begin
        Def.SetValue('Y');
        V := Def;
        N := 7;
        ClearAll();
        Assert.AreEqual('{n}0 {def}v= c=0 r= f= t=1 {v}v= c=0 r= f= t=1',
            StrSubstNo('{n}%1 {def}%2 {v}%3', N, Def.State(), V.State()), 'E5 codeunit global shared with a local');
    end;

    [Test]
    procedure ClearAll_TestCodeunit_IfaceGlobalSharingLocal_Stays()
    var
        Assert: Codeunit Assert;
        V: Codeunit "CAK Handler";
        I: Interface "CAK IFace";
    begin
        V.SetValue('Y');
        I := V;
        GI := I;
        ClearAll();
        Assert.AreEqual('{gi}v= c=0 r= f= t=1 {v}v= c=0 r= f= t=1 {i}v= c=0 r= f= t=1',
            StrSubstNo('{gi}%1 {v}%2 {i}%3', GIState(), V.State(), I.State()), 'E6 Interface global shares a local');
    end;

    [Test]
    procedure ClearAll_TestCodeunit_UnsharedIfaceGlobal_Stays()
    var
        Assert: Codeunit Assert;
        S: Text;
    begin
        SetOwn();
        ClearAll();
        S := GIState();
        Assert.AreEqual('{gi}v= c=0 r= f= t=1', StrSubstNo('{gi}%1', S), 'E7 unshared Interface global');
    end;

    [Test]
    procedure ClearAll_TestCodeunit_IfaceGlobalSharingGlobal_Stays()
    var
        Assert: Codeunit Assert;
    begin
        Def.SetValue('Y');
        GI := Def;
        ClearAll();
        Assert.AreEqual('{def}v= c=0 r= f= t=1 {gi}v= c=0 r= f= t=1',
            StrSubstNo('{def}%1 {gi}%2', Def.State(), GIState()), 'E8 Interface global shares a codeunit global');
    end;

    local procedure SetOwn()
    var
        V: Codeunit "CAK Handler";
    begin
        V.SetValue('Y');
        GI := V;
    end;
}
