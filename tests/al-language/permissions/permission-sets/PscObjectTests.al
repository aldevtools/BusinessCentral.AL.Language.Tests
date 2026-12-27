// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-permissions-on-database-objects
// Scope: in-scope
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers; every literal asserted below is what all three produced.
// Fixtures used: PscObjects.al, PscSets.al.
// BC facts: execute permissions compose like table permissions. An excluded object is refused; a second set that grants it
// gives it back. An execute permission granted only indirectly (x) runs nothing, also not from code of another codeunit.
// Y = the object opens or runs, - = the permission check refuses it. With PermissionsMock.Set() an excluded codeunit
// still runs (see Set_Objects_Excluded), so the cases that measure an exclusion use SetExactPermissionSet.
// Every case has objects of its own: Execute is checked the first time a session loads an object.

codeunit 72662 "PSC Object Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";
        PermissionsMock: Codeunit "Permissions Mock";
        Caller: Codeunit "PSC Caller";

    // codeunit, report and page, in this order: one set includes both objects of each type and excludes one of them
    [Test]
    procedure Exact_Objects_Excluded()
    var
        ExcludedPage: TestPage "PSC P K1E";
        OtherPage: TestPage "PSC P K1O";
        Excluded: Text;
        Other: Text;
    begin
        Start('PSC H1');
        Excluded := Cu(Codeunit::"PSC K1E") + Rep(Report::"PSC R K1E");
        asserterror begin
            ExcludedPage.OpenView();
            ExcludedPage.Close();
            Error('ALLOWED');
        end;
        Excluded += Result();
        Other := Cu(Codeunit::"PSC K1O") + Rep(Report::"PSC R K1O");
        asserterror begin
            OtherPage.OpenView();
            OtherPage.Close();
            Error('ALLOWED');
        end;
        Other += Result();
        Check('excluded=--- other=YYY', 'excluded=' + Excluded + ' other=' + Other);
    end;

    [Test]
    procedure Exact_Objects_SiblingGrantsBack()
    var
        Excluded: Text;
        Other: Text;
    begin
        Start('PSC H2SIB');
        Excluded := Cu(Codeunit::"PSC K2E");
        Other := Cu(Codeunit::"PSC K2O");
        Check('excluded=Y other=Y', 'excluded=' + Excluded + ' other=' + Other);
    end;

    [Test]
    procedure Exact_Objects_ExcludingThenGranting()
    var
        Excluded: Text;
        Other: Text;
    begin
        Start('PSC H3');
        PermissionsMock.Assign('PSC X3O');
        Excluded := Cu(Codeunit::"PSC K3E");
        Other := Cu(Codeunit::"PSC K3O");
        Check('excluded=Y other=Y', 'excluded=' + Excluded + ' other=' + Other);
    end;

    [Test]
    procedure Exact_Objects_GrantingThenExcluding()
    var
        Excluded: Text;
        Other: Text;
    begin
        Start('PSC X4O');
        PermissionsMock.Assign('PSC H4');
        Excluded := Cu(Codeunit::"PSC K4E");
        Other := Cu(Codeunit::"PSC K4O");
        Check('excluded=Y other=Y', 'excluded=' + Excluded + ' other=' + Other);
    end;

    // codeunit, report and page, in this order: a wildcard grant minus one object of each type
    [Test]
    procedure Exact_Objects_WildcardMinusOne()
    var
        ExcludedPage: TestPage "PSC P K5E";
        OtherPage: TestPage "PSC P K5O";
        Excluded: Text;
        Other: Text;
    begin
        Start('PSC H5');
        Excluded := Cu(Codeunit::"PSC K5E") + Rep(Report::"PSC R K5E");
        asserterror begin
            ExcludedPage.OpenView();
            ExcludedPage.Close();
            Error('ALLOWED');
        end;
        Excluded += Result();
        Other := Cu(Codeunit::"PSC K5O") + Rep(Report::"PSC R K5O");
        asserterror begin
            OtherPage.OpenView();
            OtherPage.Close();
            Error('ALLOWED');
        end;
        Other += Result();
        Check('excluded=--- other=YYY', 'excluded=' + Excluded + ' other=' + Other);
    end;

    [Test]
    procedure Exact_Objects_NoGrant()
    var
        ExcludedPage: TestPage "PSC P K6E";
        OtherPage: TestPage "PSC P K6O";
        Excluded: Text;
        Other: Text;
    begin
        Start('PSC DIR');
        Excluded := Cu(Codeunit::"PSC K6E") + Rep(Report::"PSC R K6E");
        asserterror begin
            ExcludedPage.OpenView();
            ExcludedPage.Close();
            Error('ALLOWED');
        end;
        Excluded += Result();
        Other := Cu(Codeunit::"PSC K6O") + Rep(Report::"PSC R K6O");
        asserterror begin
            OtherPage.OpenView();
            OtherPage.Close();
            Error('ALLOWED');
        end;
        Other += Result();
        Check('excluded=--- other=---', 'excluded=' + Excluded + ' other=' + Other);
    end;

    [Test]
    procedure Set_Objects_Excluded()
    var
        Excluded: Text;
        Other: Text;
    begin
        PermissionsMock.Start();
        PermissionsMock.Set('PSC H7');
        Excluded := Cu(Codeunit::"PSC K7E");
        Other := Cu(Codeunit::"PSC K7O");
        Check('excluded=Y other=Y', 'excluded=' + Excluded + ' other=' + Other);
    end;

    // reports alone: a named grant, and an exclusion with either report run first
    [Test]
    procedure Exact_Report_NamedGrant()
    var
        First: Text;
        Second: Text;
    begin
        Start('PSC RN1');
        First := Rep(Report::"PSC R N1A");
        Second := Rep(Report::"PSC R N1B");
        Check('first=Y second=Y', 'first=' + First + ' second=' + Second);
    end;

    [Test]
    procedure Exact_Report_KeptThenExcluded()
    var
        Excluded: Text;
        Kept: Text;
    begin
        Start('PSC RH2');
        Kept := Rep(Report::"PSC R N2B");
        Excluded := Rep(Report::"PSC R N2A");
        Check('excluded=- kept=Y', 'excluded=' + Excluded + ' kept=' + Kept);
    end;

    [Test]
    procedure Exact_Report_ExcludedThenKept()
    var
        Excluded: Text;
        Kept: Text;
    begin
        Start('PSC RH3');
        Excluded := Rep(Report::"PSC R N3A");
        Kept := Rep(Report::"PSC R N3B");
        Check('excluded=- kept=Y', 'excluded=' + Excluded + ' kept=' + Kept);
    end;

    // indirect execute: run by the test (codeunit) and by "PSC Caller" (viacode)
    [Test]
    procedure Exact_Indirect_Only()
    var
        Page: TestPage "PSC P XO";
        Outcome: Text;
    begin
        Start('PSC EI XO');
        Outcome := 'codeunit=' + Cu(Codeunit::"PSC XO D") + ' viacode=' + Via(Codeunit::"PSC XO V") + ' report=' + Rep(Report::"PSC R XO");
        asserterror begin
            Page.OpenView();
            Page.Close();
            Error('ALLOWED');
        end;
        Outcome += ' page=' + Result();
        Check('codeunit=- viacode=- report=- page=-', Outcome);
    end;

    [Test]
    procedure Exact_Indirect_DirectMinusIndirect()
    var
        Page: TestPage "PSC P MX";
        Outcome: Text;
    begin
        Start('PSC EI MX');
        Outcome := 'codeunit=' + Cu(Codeunit::"PSC MX D") + ' viacode=' + Via(Codeunit::"PSC MX V") + ' report=' + Rep(Report::"PSC R MX");
        asserterror begin
            Page.OpenView();
            Page.Close();
            Error('ALLOWED');
        end;
        Outcome += ' page=' + Result();
        Check('codeunit=- viacode=- report=- page=-', Outcome);
    end;

    [Test]
    procedure Exact_Indirect_IndirectMinusDirect()
    var
        Outcome: Text;
    begin
        Start('PSC EI XM');
        Outcome := 'codeunit=' + Cu(Codeunit::"PSC XM D") + ' viacode=' + Via(Codeunit::"PSC XM V");
        Check('codeunit=- viacode=-', Outcome);
    end;

    [Test]
    procedure Exact_Indirect_IndirectMinusIndirect()
    var
        Outcome: Text;
    begin
        Start('PSC EI XX');
        Outcome := 'codeunit=' + Cu(Codeunit::"PSC XX D") + ' viacode=' + Via(Codeunit::"PSC XX V");
        Check('codeunit=- viacode=-', Outcome);
    end;

    // the caller runs a codeunit granted directly and refuses one that is not granted
    [Test]
    procedure Exact_Indirect_CallerControls()
    var
        Outcome: Text;
    begin
        Start('PSC EI CTL');
        Outcome := 'granted=' + Via(Codeunit::"PSC GX V") + ' nogrant=' + Via(Codeunit::"PSC NG V");
        Check('granted=Y nogrant=-', Outcome);
    end;

    local procedure Start(SetName: Code[20])
    begin
        LoadReportManagement();
        PermissionsMock.Start();
        PermissionsMock.SetExactPermissionSet(SetName);
    end;

    // Report.Run also needs execute on codeunit 44 ReportManagement the first time a session loads it. No set here
    // grants that, so a report runs before the permissions are narrowed; otherwise the order of the tests decides.
    local procedure LoadReportManagement()
    begin
        Report.Run(Report::"PSC R WARM", false);
    end;

    local procedure Check(Expected: Text; Actual: Text)
    begin
        PermissionsMock.Stop();
        Assert.AreEqual(Expected, Actual, 'execute permissions');
    end;

    local procedure Cu(Id: Integer): Text
    begin
        asserterror begin
            Codeunit.Run(Id);
            Error('ALLOWED');
        end;
        exit(Result());
    end;

    local procedure Via(Id: Integer): Text
    begin
        asserterror begin
            Caller.Go(Id);
            Error('ALLOWED');
        end;
        exit(Result());
    end;

    local procedure Rep(Id: Integer): Text
    begin
        asserterror begin
            Report.Run(Id, false);
            Error('ALLOWED');
        end;
        exit(Result());
    end;

    local procedure Result(): Text
    var
        ErrorText: Text;
    begin
        ErrorText := GetLastErrorText();
        ClearLastError();
        if ErrorText = 'ALLOWED' then
            exit('Y');
        if ErrorText.Contains('permissions prevented') then
            exit('-');
        exit('<' + CopyStr(ErrorText, 1, 90) + '>');
    end;
}
