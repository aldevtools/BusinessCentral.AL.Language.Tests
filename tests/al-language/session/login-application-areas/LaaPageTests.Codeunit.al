// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-app-area
// Scope: in-scope
// Fixtures used: Assert (60021), the pages and the page extension of LaaPages.al.
// Probe: al-runner issue 12841. Which controls a TestPage finds under the application areas a test starts with when it runs
//   without a test isolation rollback. "The list" is explained in LaaValuesTests.Codeunit.al.
// BC result (measured on BC 28.5): under the list a control, action or part is removed when it has no area, or only areas
//   outside the list (Advanced, an area of the app). Shown: area All, an area of the list, and a control that takes an area
//   of the list from its page. The same list set by the test gives the same result. An empty text shows every control.
// Each cell below is "Visible;Enabled;Editable;Value;SetValue" or "Visible;Value" or "Visible;Invoke" / "Visible;SetValue".
//   A removed element gives the error code of the access instead.
// This codeunit must not hold an asserterror: a test with asserterror and Invoke runs in a client session, which empties
//   the application areas before each test.
#if BC28PLUS
codeunit 90835 "LT LAA Page Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure LoginList_PageWithoutArea()
    begin
        AssertListPrecondition();
        AssertPageWithoutAreaUnderList();
    end;

    [Test]
    procedure ListSetByTheTest_PageWithoutArea()
    begin
        AssertListPrecondition();
        ApplicationArea(ApplicationArea());
        AssertPageWithoutAreaUnderList();
    end;

    [Test]
    procedure EmptyAreas_PageWithoutArea()
    begin
        ApplicationArea('');
        Check('None', 'Yes;Yes;Yes;a;new', Five('None'));
        Check('All', 'Yes;Yes;Yes;b;new', Five('All'));
        Check('Suite', 'Yes;Yes;Yes;c;new', Five('Suite'));
        Check('Adv', 'Yes;Yes;Yes;d;new', Five('Adv'));
        Check('GrpNone', 'Yes;Yes;Yes;e;new', Five('GrpNone'));
        Check('GrpAll', 'Yes;Yes;Yes;f;new', Five('GrpAll'));
        Check('NoneAct', 'Yes;invoked', Two('NoneAct'));
        Check('AllAct', 'Yes;invoked', Two('AllAct'));
        Check('NonePart SubNone', 'Yes;set', Two('NonePart'));
        Check('NonePart SubAll', 'Yes;set', Two('NonePartAll'));
        Check('AllPart SubAll', 'Yes;set', Two('AllPart'));
        Check('AllPart SubNone', 'Yes;set', Two('AllPartNone'));
    end;

    [Test]
    procedure LoginList_OtherPages()
    begin
        AssertListPrecondition();
        AssertOtherPagesUnderList();
    end;

    [Test]
    procedure ListSetByTheTest_OtherPages()
    begin
        AssertListPrecondition();
        ApplicationArea(ApplicationArea());
        AssertOtherPagesUnderList();
    end;

    [Test]
    procedure EmptyAreas_OtherPages()
    begin
        ApplicationArea('');
        Check('Suite page, no area', 'Yes;a', Read('SuiteNone'));
        Check('Suite page, Advanced', 'Yes;d', Read('SuiteAdv'));
        Check('Suite page, group, no area', 'Yes;e', Read('SuiteGrpNone'));
        Check('Suite page, group, All', 'Yes;f', Read('SuiteGrpAll'));
        Check('Advanced page, no area', 'Yes;a', Read('AdvNone'));
        Check('Advanced page, All', 'Yes;b', Read('AdvAll'));
        Check('list, no area', 'Yes;read', Read('ListNone'));
        Check('list, All', 'Yes;read', Read('ListAll'));
        Check('page extension, no area', 'Yes;x', Read('ExtNone'));
        Check('page extension, All', 'Yes;x', Read('ExtAll'));
    end;

    [Test]
    procedure LoginList_PageWithAreaAll()
    begin
        AssertListPrecondition();
        Assert.AreEqual('None,All,Basic,Suite', Found(), 'controls found under the list');
    end;

    [Test]
    procedure EmptyAreas_PageWithAreaAll()
    begin
        ApplicationArea('');
        Assert.AreEqual('None,All,Basic,Suite,Advanced,Own', Found(), 'controls found with an empty text');
    end;

    [Test]
    procedure BasicSetByTheTest_PageWithAreaAll()
    begin
        ApplicationArea('#Basic');
        Assert.AreEqual('None,All,Basic', Found(), 'controls found under #Basic');
    end;

    local procedure AssertListPrecondition()
    var
        AppAreaMgmt: Codeunit "Application Area Mgmt. Facade";
        Areas: Text;
    begin
        Areas := ApplicationArea();
        Assert.AreEqual(AppAreaMgmt.GetApplicationAreaSetup(), Areas, 'the test starts with the list of the setup rows');
        Assert.IsTrue(StrPos(Areas + ',', '#Suite,') > 0, 'the list holds #Suite');
        Assert.IsTrue(StrPos(Areas + ',', '#Advanced,') = 0, 'the list does not hold #Advanced');
    end;

    local procedure AssertPageWithoutAreaUnderList()
    var
        NoField: Text;
    begin
        NoField := 'TestFieldNotFound;TestFieldNotFound;TestFieldNotFound;TestFieldNotFound;TestFieldNotFound';
        Check('None', NoField, Five('None'));
        Check('All', 'Yes;Yes;Yes;b;new', Five('All'));
        Check('Suite', 'Yes;Yes;Yes;c;new', Five('Suite'));
        Check('Adv', NoField, Five('Adv'));
        Check('GrpNone', NoField, Five('GrpNone'));
        Check('GrpAll', 'Yes;Yes;Yes;f;new', Five('GrpAll'));
        Check('NoneAct', 'TestActionNotFound;TestActionNotFound', Two('NoneAct'));
        Check('AllAct', 'Yes;invoked', Two('AllAct'));
        Check('NonePart SubNone', 'TestPartNotFound;TestPartNotFound', Two('NonePart'));
        Check('NonePart SubAll', 'TestPartNotFound;TestPartNotFound', Two('NonePartAll'));
        Check('AllPart SubAll', 'Yes;set', Two('AllPart'));
        Check('AllPart SubNone', 'TestFieldNotFound;TestFieldNotFound', Two('AllPartNone'));
    end;

    local procedure AssertOtherPagesUnderList()
    var
        NoField: Text;
    begin
        NoField := 'TestFieldNotFound;TestFieldNotFound';
        Check('Suite page, no area', 'Yes;a', Read('SuiteNone'));
        Check('Suite page, Advanced', NoField, Read('SuiteAdv'));
        Check('Suite page, group, no area', 'Yes;e', Read('SuiteGrpNone'));
        Check('Suite page, group, All', 'Yes;f', Read('SuiteGrpAll'));
        Check('Advanced page, no area', NoField, Read('AdvNone'));
        Check('Advanced page, All', 'Yes;b', Read('AdvAll'));
        Check('list, no area', NoField, Read('ListNone'));
        Check('list, All', 'Yes;read', Read('ListAll'));
        Check('page extension, no area', NoField, Read('ExtNone'));
        Check('page extension, All', 'Yes;x', Read('ExtAll'));
    end;

    local procedure Check(Cell: Text; Expected: Text; Actual: Text)
    begin
        Assert.AreEqual(Expected, Actual, Cell);
    end;

    local procedure Five(Ctl: Text): Text
    begin
        exit(One(Ctl, 'Visible') + ';' + One(Ctl, 'Enabled') + ';' + One(Ctl, 'Editable') + ';' + One(Ctl, 'Value') + ';' + One(Ctl, 'Set'));
    end;

    local procedure Two(Ctl: Text): Text
    begin
        exit(One(Ctl, 'Visible') + ';' + One(Ctl, 'Set'));
    end;

    local procedure Read(Ctl: Text): Text
    begin
        exit(One(Ctl, 'Visible') + ';' + One(Ctl, 'Value'));
    end;

    local procedure One(Ctl: Text; Op: Text): Text
    var
        Result: Text;
    begin
        ClearLastError();
        if TryOne(Ctl, Op, Result) then
            exit(Result);
        exit(GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryOne(Ctl: Text; Op: Text; var Result: Text)
    var
        P: TestPage "LT LAA No Area";
        S: TestPage "LT LAA Suite Area";
        V: TestPage "LT LAA Adv Area";
        L: TestPage "LT LAA List";
        T: TestPage "Payment Terms";
        Seen: Text;
    begin
        case true of
            Ctl.StartsWith('Suite') and (Ctl <> 'Suite'):
                S.OpenEdit();
            Ctl in ['AdvNone', 'AdvAll']:
                V.OpenEdit();
            Ctl.StartsWith('List'):
                L.OpenView();
            Ctl.StartsWith('Ext'):
                T.OpenView();
            else
                P.OpenEdit();
        end;
        case Ctl + Op of
            'NoneVisible':
                Result := Format(P.NoneCtl.Visible());
            'NoneEnabled':
                Result := Format(P.NoneCtl.Enabled());
            'NoneEditable':
                Result := Format(P.NoneCtl.Editable());
            'NoneValue':
                Result := P.NoneCtl.Value();
            'NoneSet':
                begin
                    P.NoneCtl.SetValue('new');
                    Result := P.NoneCtl.Value();
                end;
            'AllVisible':
                Result := Format(P.AllCtl.Visible());
            'AllEnabled':
                Result := Format(P.AllCtl.Enabled());
            'AllEditable':
                Result := Format(P.AllCtl.Editable());
            'AllValue':
                Result := P.AllCtl.Value();
            'AllSet':
                begin
                    P.AllCtl.SetValue('new');
                    Result := P.AllCtl.Value();
                end;
            'SuiteVisible':
                Result := Format(P.SuiteCtl.Visible());
            'SuiteEnabled':
                Result := Format(P.SuiteCtl.Enabled());
            'SuiteEditable':
                Result := Format(P.SuiteCtl.Editable());
            'SuiteValue':
                Result := P.SuiteCtl.Value();
            'SuiteSet':
                begin
                    P.SuiteCtl.SetValue('new');
                    Result := P.SuiteCtl.Value();
                end;
            'AdvVisible':
                Result := Format(P.AdvCtl.Visible());
            'AdvEnabled':
                Result := Format(P.AdvCtl.Enabled());
            'AdvEditable':
                Result := Format(P.AdvCtl.Editable());
            'AdvValue':
                Result := P.AdvCtl.Value();
            'AdvSet':
                begin
                    P.AdvCtl.SetValue('new');
                    Result := P.AdvCtl.Value();
                end;
            'GrpNoneVisible':
                Result := Format(P.GrpNone.Visible());
            'GrpNoneEnabled':
                Result := Format(P.GrpNone.Enabled());
            'GrpNoneEditable':
                Result := Format(P.GrpNone.Editable());
            'GrpNoneValue':
                Result := P.GrpNone.Value();
            'GrpNoneSet':
                begin
                    P.GrpNone.SetValue('new');
                    Result := P.GrpNone.Value();
                end;
            'GrpAllVisible':
                Result := Format(P.GrpAll.Visible());
            'GrpAllEnabled':
                Result := Format(P.GrpAll.Enabled());
            'GrpAllEditable':
                Result := Format(P.GrpAll.Editable());
            'GrpAllValue':
                Result := P.GrpAll.Value();
            'GrpAllSet':
                begin
                    P.GrpAll.SetValue('new');
                    Result := P.GrpAll.Value();
                end;
            'NoneActVisible':
                Result := Format(P.NoneAct.Visible());
            'NoneActSet':
                begin
                    P.NoneAct.Invoke();
                    Result := 'invoked';
                end;
            'AllActVisible':
                Result := Format(P.AllAct.Visible());
            'AllActSet':
                begin
                    P.AllAct.Invoke();
                    Result := 'invoked';
                end;
            'NonePartVisible':
                Result := Format(P.NonePart.SubNone.Visible());
            'NonePartSet':
                begin
                    P.NonePart.SubNone.SetValue('new');
                    Result := 'set';
                end;
            'NonePartAllVisible':
                Result := Format(P.NonePart.SubAll.Visible());
            'NonePartAllSet':
                begin
                    P.NonePart.SubAll.SetValue('new');
                    Result := 'set';
                end;
            'AllPartVisible':
                Result := Format(P.AllPart.SubAll.Visible());
            'AllPartSet':
                begin
                    P.AllPart.SubAll.SetValue('new');
                    Result := 'set';
                end;
            'AllPartNoneVisible':
                Result := Format(P.AllPart.SubNone.Visible());
            'AllPartNoneSet':
                begin
                    P.AllPart.SubNone.SetValue('new');
                    Result := 'set';
                end;
            'SuiteNoneVisible':
                Result := Format(S.NoneCtl.Visible());
            'SuiteNoneValue':
                Result := S.NoneCtl.Value();
            'SuiteAdvVisible':
                Result := Format(S.AdvCtl.Visible());
            'SuiteAdvValue':
                Result := S.AdvCtl.Value();
            'SuiteGrpNoneVisible':
                Result := Format(S.GrpNone.Visible());
            'SuiteGrpNoneValue':
                Result := S.GrpNone.Value();
            'SuiteGrpAllVisible':
                Result := Format(S.GrpAll.Visible());
            'SuiteGrpAllValue':
                Result := S.GrpAll.Value();
            'AdvNoneVisible':
                Result := Format(V.NoneCtl.Visible());
            'AdvNoneValue':
                Result := V.NoneCtl.Value();
            'AdvAllVisible':
                Result := Format(V.AllCtl.Visible());
            'AdvAllValue':
                Result := V.AllCtl.Value();
            'ListNoneVisible':
                Result := Format(L.NoneCtl.Visible());
            'ListNoneValue':
                begin
                    // The value is assigned: a Value() whose result is discarded did not raise for the removed control.
                    Seen := L.NoneCtl.Value();
                    Result := 'read';
                end;
            'ListAllVisible':
                Result := Format(L.AllCtl.Visible());
            'ListAllValue':
                begin
                    Seen := L.AllCtl.Value();
                    Result := 'read';
                end;
            'ExtNoneVisible':
                Result := Format(T.LTLAANone.Visible());
            'ExtNoneValue':
                Result := T.LTLAANone.Value();
            'ExtAllVisible':
                Result := Format(T.LTLAAAll.Visible());
            'ExtAllValue':
                Result := T.LTLAAAll.Value();
            else
                Result := 'no such cell';
        end;
    end;

    local procedure Found(): Text
    var
        P: TestPage "LT LAA All Area";
        Result: Text;
    begin
        P.OpenEdit();
        if HasNone(P) then
            Result += 'None,';
        if HasAll(P) then
            Result += 'All,';
        if HasBasic(P) then
            Result += 'Basic,';
        if HasSuite(P) then
            Result += 'Suite,';
        if HasAdvanced(P) then
            Result += 'Advanced,';
        if HasOwn(P) then
            Result += 'Own,';
        P.Close();
        exit(Result.TrimEnd(','));
    end;

    [TryFunction]
    local procedure HasNone(var P: TestPage "LT LAA All Area")
    begin
        if P.NoneCtl.Visible() then;
    end;

    [TryFunction]
    local procedure HasAll(var P: TestPage "LT LAA All Area")
    begin
        if P.AllCtl.Visible() then;
    end;

    [TryFunction]
    local procedure HasBasic(var P: TestPage "LT LAA All Area")
    begin
        if P.BasicCtl.Visible() then;
    end;

    [TryFunction]
    local procedure HasSuite(var P: TestPage "LT LAA All Area")
    begin
        if P.SuiteCtl.Visible() then;
    end;

    [TryFunction]
    local procedure HasAdvanced(var P: TestPage "LT LAA All Area")
    begin
        if P.AdvancedCtl.Visible() then;
    end;

    [TryFunction]
    local procedure HasOwn(var P: TestPage "LT LAA All Area")
    begin
        if P.OwnCtl.Visible() then;
    end;
}
#endif
