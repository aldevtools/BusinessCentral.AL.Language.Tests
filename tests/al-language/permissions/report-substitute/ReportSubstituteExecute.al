// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-inherentpermissions-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); ReportSubstituteObjects.al (63953-64066); Permissions Mock (131006) from the dependency.
// Probe: runner PR 10501 (Report InherentPermissions). The question: a test lowers its permissions with SetExactPermissionSet to one assigned set, and an
//   OnAfterSubstituteReport subscriber replaces report O by report P. Which report's Execute permission and which InherentPermissions declaration decide
//   whether the run starts? The static Report.Run(O), Report.RunModal(O) and Report.Execute(O, '') are called from this codeunit, which has no report
//   variable. O and P are processing reports; P's OnInitReport logs 'P' and calls CurrReport.Quit, O's OnInitReport logs 'O' (it shows whether O ever runs).
//   Matrix per entry point: declaration (neither report, O only, P only) x set (Execute on P only, on both, on neither, on O only). Also
//   Report.GetSubstituteReportId(O) under the same sets, and all four calls with no assignment. A cell records the error code, which of the two report
//   names the error text mentions (the text itself is language dependent), the OnInitReport log and which report the returned id is.
//   Every test first runs a warm-up pair with no assignment (Execute is checked when the session loads an object, and a fresh session would otherwise
//   fail on a platform object before it reaches a report).
// Facts (BC 29.0; BC 27.5 and 28.5 in the CI run):
//   - The Execute permission of P decides, never that of O: with Execute on P (set P or set both) the call runs P's OnInitReport and no error is raised
//     under every declaration; with Execute on neither or on O only, the call raises DB:ExecuteObjDenied for P (the text names P), and no
//     OnInitReport runs. O's OnInitReport never runs, with or without a permission on O.
//   - InherentPermissions = X on P lets the call run under the set with no Execute at all, and under the set with Execute on O only. InherentPermissions
//     = X on O only does not: the cell is denied for P as with no declaration.
//   - The three entry points (Run, RunModal, Execute) agree in every cell.
//   - GetSubstituteReportId(O) returns P and raises no error in every cell, also under the set with Execute on neither report; no OnInitReport runs.
//   - No assignment: the three entry points run P's OnInitReport and no other.
// BC versions: 27, 28, 29

codeunit 63956 "LT SubRep Report Substitute"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Mock: Codeunit "Permissions Mock";
        Log: Codeunit "LT SubRep Log";
        Subscriber: Codeunit "LT SubRep Subscriber";
        ResultId: Integer;

    [Test]
    procedure Run_DeclNeither()
    var
        WasStarted: Boolean;
    begin
        Warm();
        WasStarted := StartMock();
        Cell('sp', 'LT SubRep P', 1, Report::"LT SubRep Ru Dn Sp O", Report::"LT SubRep Ru Dn Sp P", 'LT SubRep Ru Dn Sp O', 'LT SubRep Ru Dn Sp P');
        Cell('sb', 'LT SubRep B', 2, Report::"LT SubRep Ru Dn Sb O", Report::"LT SubRep Ru Dn Sb P", 'LT SubRep Ru Dn Sb O', 'LT SubRep Ru Dn Sb P');
        Cell('sn', 'LT SubRep N', 3, Report::"LT SubRep Ru Dn Sn O", Report::"LT SubRep Ru Dn Sn P", 'LT SubRep Ru Dn Sn O', 'LT SubRep Ru Dn Sn P');
        Cell('so', 'LT SubRep O', 4, Report::"LT SubRep Ru Dn So O", Report::"LT SubRep Ru Dn So P", 'LT SubRep Ru Dn So O', 'LT SubRep Ru Dn So P');
        RestoreMock(WasStarted);
        Observer.Expect('sp|code', 'Dialog');
        Observer.Expect('sp|error names', '');
        Observer.Expect('sp|OnInitReport', 'P;');
        Observer.Expect('sp|returned id', 'none');
        Observer.Expect('sb|code', 'Dialog');
        Observer.Expect('sb|error names', '');
        Observer.Expect('sb|OnInitReport', 'P;');
        Observer.Expect('sb|returned id', 'none');
        Observer.Expect('sn|code', 'DB:ExecuteObjDenied');
        Observer.Expect('sn|error names', 'P');
        Observer.Expect('sn|OnInitReport', '');
        Observer.Expect('sn|returned id', 'none');
        Observer.Expect('so|code', 'DB:ExecuteObjDenied');
        Observer.Expect('so|error names', 'P');
        Observer.Expect('so|OnInitReport', '');
        Observer.Expect('so|returned id', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure Run_DeclOOnly()
    var
        WasStarted: Boolean;
    begin
        Warm();
        WasStarted := StartMock();
        Cell('sp', 'LT SubRep P', 5, Report::"LT SubRep Ru Do Sp O", Report::"LT SubRep Ru Do Sp P", 'LT SubRep Ru Do Sp O', 'LT SubRep Ru Do Sp P');
        Cell('sb', 'LT SubRep B', 6, Report::"LT SubRep Ru Do Sb O", Report::"LT SubRep Ru Do Sb P", 'LT SubRep Ru Do Sb O', 'LT SubRep Ru Do Sb P');
        Cell('sn', 'LT SubRep N', 7, Report::"LT SubRep Ru Do Sn O", Report::"LT SubRep Ru Do Sn P", 'LT SubRep Ru Do Sn O', 'LT SubRep Ru Do Sn P');
        Cell('so', 'LT SubRep O', 8, Report::"LT SubRep Ru Do So O", Report::"LT SubRep Ru Do So P", 'LT SubRep Ru Do So O', 'LT SubRep Ru Do So P');
        RestoreMock(WasStarted);
        Observer.Expect('sp|code', 'Dialog');
        Observer.Expect('sp|error names', '');
        Observer.Expect('sp|OnInitReport', 'P;');
        Observer.Expect('sp|returned id', 'none');
        Observer.Expect('sb|code', 'Dialog');
        Observer.Expect('sb|error names', '');
        Observer.Expect('sb|OnInitReport', 'P;');
        Observer.Expect('sb|returned id', 'none');
        Observer.Expect('sn|code', 'DB:ExecuteObjDenied');
        Observer.Expect('sn|error names', 'P');
        Observer.Expect('sn|OnInitReport', '');
        Observer.Expect('sn|returned id', 'none');
        Observer.Expect('so|code', 'DB:ExecuteObjDenied');
        Observer.Expect('so|error names', 'P');
        Observer.Expect('so|OnInitReport', '');
        Observer.Expect('so|returned id', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure Run_DeclPOnly()
    var
        WasStarted: Boolean;
    begin
        Warm();
        WasStarted := StartMock();
        Cell('sp', 'LT SubRep P', 9, Report::"LT SubRep Ru Dp Sp O", Report::"LT SubRep Ru Dp Sp P", 'LT SubRep Ru Dp Sp O', 'LT SubRep Ru Dp Sp P');
        Cell('sb', 'LT SubRep B', 10, Report::"LT SubRep Ru Dp Sb O", Report::"LT SubRep Ru Dp Sb P", 'LT SubRep Ru Dp Sb O', 'LT SubRep Ru Dp Sb P');
        Cell('sn', 'LT SubRep N', 11, Report::"LT SubRep Ru Dp Sn O", Report::"LT SubRep Ru Dp Sn P", 'LT SubRep Ru Dp Sn O', 'LT SubRep Ru Dp Sn P');
        Cell('so', 'LT SubRep O', 12, Report::"LT SubRep Ru Dp So O", Report::"LT SubRep Ru Dp So P", 'LT SubRep Ru Dp So O', 'LT SubRep Ru Dp So P');
        RestoreMock(WasStarted);
        Observer.Expect('sp|code', 'Dialog');
        Observer.Expect('sp|error names', '');
        Observer.Expect('sp|OnInitReport', 'P;');
        Observer.Expect('sp|returned id', 'none');
        Observer.Expect('sb|code', 'Dialog');
        Observer.Expect('sb|error names', '');
        Observer.Expect('sb|OnInitReport', 'P;');
        Observer.Expect('sb|returned id', 'none');
        Observer.Expect('sn|code', 'Dialog');
        Observer.Expect('sn|error names', '');
        Observer.Expect('sn|OnInitReport', 'P;');
        Observer.Expect('sn|returned id', 'none');
        Observer.Expect('so|code', 'Dialog');
        Observer.Expect('so|error names', '');
        Observer.Expect('so|OnInitReport', 'P;');
        Observer.Expect('so|returned id', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure RunModal_DeclNeither()
    var
        WasStarted: Boolean;
    begin
        Warm();
        WasStarted := StartMock();
        Cell('sp', 'LT SubRep P', 14, Report::"LT SubRep Mo Dn Sp O", Report::"LT SubRep Mo Dn Sp P", 'LT SubRep Mo Dn Sp O', 'LT SubRep Mo Dn Sp P');
        Cell('sb', 'LT SubRep B', 15, Report::"LT SubRep Mo Dn Sb O", Report::"LT SubRep Mo Dn Sb P", 'LT SubRep Mo Dn Sb O', 'LT SubRep Mo Dn Sb P');
        Cell('sn', 'LT SubRep N', 16, Report::"LT SubRep Mo Dn Sn O", Report::"LT SubRep Mo Dn Sn P", 'LT SubRep Mo Dn Sn O', 'LT SubRep Mo Dn Sn P');
        Cell('so', 'LT SubRep O', 17, Report::"LT SubRep Mo Dn So O", Report::"LT SubRep Mo Dn So P", 'LT SubRep Mo Dn So O', 'LT SubRep Mo Dn So P');
        RestoreMock(WasStarted);
        Observer.Expect('sp|code', 'Dialog');
        Observer.Expect('sp|error names', '');
        Observer.Expect('sp|OnInitReport', 'P;');
        Observer.Expect('sp|returned id', 'none');
        Observer.Expect('sb|code', 'Dialog');
        Observer.Expect('sb|error names', '');
        Observer.Expect('sb|OnInitReport', 'P;');
        Observer.Expect('sb|returned id', 'none');
        Observer.Expect('sn|code', 'DB:ExecuteObjDenied');
        Observer.Expect('sn|error names', 'P');
        Observer.Expect('sn|OnInitReport', '');
        Observer.Expect('sn|returned id', 'none');
        Observer.Expect('so|code', 'DB:ExecuteObjDenied');
        Observer.Expect('so|error names', 'P');
        Observer.Expect('so|OnInitReport', '');
        Observer.Expect('so|returned id', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure RunModal_DeclOOnly()
    var
        WasStarted: Boolean;
    begin
        Warm();
        WasStarted := StartMock();
        Cell('sp', 'LT SubRep P', 18, Report::"LT SubRep Mo Do Sp O", Report::"LT SubRep Mo Do Sp P", 'LT SubRep Mo Do Sp O', 'LT SubRep Mo Do Sp P');
        Cell('sb', 'LT SubRep B', 19, Report::"LT SubRep Mo Do Sb O", Report::"LT SubRep Mo Do Sb P", 'LT SubRep Mo Do Sb O', 'LT SubRep Mo Do Sb P');
        Cell('sn', 'LT SubRep N', 20, Report::"LT SubRep Mo Do Sn O", Report::"LT SubRep Mo Do Sn P", 'LT SubRep Mo Do Sn O', 'LT SubRep Mo Do Sn P');
        Cell('so', 'LT SubRep O', 21, Report::"LT SubRep Mo Do So O", Report::"LT SubRep Mo Do So P", 'LT SubRep Mo Do So O', 'LT SubRep Mo Do So P');
        RestoreMock(WasStarted);
        Observer.Expect('sp|code', 'Dialog');
        Observer.Expect('sp|error names', '');
        Observer.Expect('sp|OnInitReport', 'P;');
        Observer.Expect('sp|returned id', 'none');
        Observer.Expect('sb|code', 'Dialog');
        Observer.Expect('sb|error names', '');
        Observer.Expect('sb|OnInitReport', 'P;');
        Observer.Expect('sb|returned id', 'none');
        Observer.Expect('sn|code', 'DB:ExecuteObjDenied');
        Observer.Expect('sn|error names', 'P');
        Observer.Expect('sn|OnInitReport', '');
        Observer.Expect('sn|returned id', 'none');
        Observer.Expect('so|code', 'DB:ExecuteObjDenied');
        Observer.Expect('so|error names', 'P');
        Observer.Expect('so|OnInitReport', '');
        Observer.Expect('so|returned id', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure RunModal_DeclPOnly()
    var
        WasStarted: Boolean;
    begin
        Warm();
        WasStarted := StartMock();
        Cell('sp', 'LT SubRep P', 22, Report::"LT SubRep Mo Dp Sp O", Report::"LT SubRep Mo Dp Sp P", 'LT SubRep Mo Dp Sp O', 'LT SubRep Mo Dp Sp P');
        Cell('sb', 'LT SubRep B', 23, Report::"LT SubRep Mo Dp Sb O", Report::"LT SubRep Mo Dp Sb P", 'LT SubRep Mo Dp Sb O', 'LT SubRep Mo Dp Sb P');
        Cell('sn', 'LT SubRep N', 24, Report::"LT SubRep Mo Dp Sn O", Report::"LT SubRep Mo Dp Sn P", 'LT SubRep Mo Dp Sn O', 'LT SubRep Mo Dp Sn P');
        Cell('so', 'LT SubRep O', 25, Report::"LT SubRep Mo Dp So O", Report::"LT SubRep Mo Dp So P", 'LT SubRep Mo Dp So O', 'LT SubRep Mo Dp So P');
        RestoreMock(WasStarted);
        Observer.Expect('sp|code', 'Dialog');
        Observer.Expect('sp|error names', '');
        Observer.Expect('sp|OnInitReport', 'P;');
        Observer.Expect('sp|returned id', 'none');
        Observer.Expect('sb|code', 'Dialog');
        Observer.Expect('sb|error names', '');
        Observer.Expect('sb|OnInitReport', 'P;');
        Observer.Expect('sb|returned id', 'none');
        Observer.Expect('sn|code', 'Dialog');
        Observer.Expect('sn|error names', '');
        Observer.Expect('sn|OnInitReport', 'P;');
        Observer.Expect('sn|returned id', 'none');
        Observer.Expect('so|code', 'Dialog');
        Observer.Expect('so|error names', '');
        Observer.Expect('so|OnInitReport', 'P;');
        Observer.Expect('so|returned id', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure Execute_DeclNeither()
    var
        WasStarted: Boolean;
    begin
        Warm();
        WasStarted := StartMock();
        Cell('sp', 'LT SubRep P', 27, Report::"LT SubRep Ex Dn Sp O", Report::"LT SubRep Ex Dn Sp P", 'LT SubRep Ex Dn Sp O', 'LT SubRep Ex Dn Sp P');
        Cell('sb', 'LT SubRep B', 28, Report::"LT SubRep Ex Dn Sb O", Report::"LT SubRep Ex Dn Sb P", 'LT SubRep Ex Dn Sb O', 'LT SubRep Ex Dn Sb P');
        Cell('sn', 'LT SubRep N', 29, Report::"LT SubRep Ex Dn Sn O", Report::"LT SubRep Ex Dn Sn P", 'LT SubRep Ex Dn Sn O', 'LT SubRep Ex Dn Sn P');
        Cell('so', 'LT SubRep O', 30, Report::"LT SubRep Ex Dn So O", Report::"LT SubRep Ex Dn So P", 'LT SubRep Ex Dn So O', 'LT SubRep Ex Dn So P');
        RestoreMock(WasStarted);
        Observer.Expect('sp|code', 'Dialog');
        Observer.Expect('sp|error names', '');
        Observer.Expect('sp|OnInitReport', 'P;');
        Observer.Expect('sp|returned id', 'none');
        Observer.Expect('sb|code', 'Dialog');
        Observer.Expect('sb|error names', '');
        Observer.Expect('sb|OnInitReport', 'P;');
        Observer.Expect('sb|returned id', 'none');
        Observer.Expect('sn|code', 'DB:ExecuteObjDenied');
        Observer.Expect('sn|error names', 'P');
        Observer.Expect('sn|OnInitReport', '');
        Observer.Expect('sn|returned id', 'none');
        Observer.Expect('so|code', 'DB:ExecuteObjDenied');
        Observer.Expect('so|error names', 'P');
        Observer.Expect('so|OnInitReport', '');
        Observer.Expect('so|returned id', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure Execute_DeclOOnly()
    var
        WasStarted: Boolean;
    begin
        Warm();
        WasStarted := StartMock();
        Cell('sp', 'LT SubRep P', 31, Report::"LT SubRep Ex Do Sp O", Report::"LT SubRep Ex Do Sp P", 'LT SubRep Ex Do Sp O', 'LT SubRep Ex Do Sp P');
        Cell('sb', 'LT SubRep B', 32, Report::"LT SubRep Ex Do Sb O", Report::"LT SubRep Ex Do Sb P", 'LT SubRep Ex Do Sb O', 'LT SubRep Ex Do Sb P');
        Cell('sn', 'LT SubRep N', 33, Report::"LT SubRep Ex Do Sn O", Report::"LT SubRep Ex Do Sn P", 'LT SubRep Ex Do Sn O', 'LT SubRep Ex Do Sn P');
        Cell('so', 'LT SubRep O', 34, Report::"LT SubRep Ex Do So O", Report::"LT SubRep Ex Do So P", 'LT SubRep Ex Do So O', 'LT SubRep Ex Do So P');
        RestoreMock(WasStarted);
        Observer.Expect('sp|code', 'Dialog');
        Observer.Expect('sp|error names', '');
        Observer.Expect('sp|OnInitReport', 'P;');
        Observer.Expect('sp|returned id', 'none');
        Observer.Expect('sb|code', 'Dialog');
        Observer.Expect('sb|error names', '');
        Observer.Expect('sb|OnInitReport', 'P;');
        Observer.Expect('sb|returned id', 'none');
        Observer.Expect('sn|code', 'DB:ExecuteObjDenied');
        Observer.Expect('sn|error names', 'P');
        Observer.Expect('sn|OnInitReport', '');
        Observer.Expect('sn|returned id', 'none');
        Observer.Expect('so|code', 'DB:ExecuteObjDenied');
        Observer.Expect('so|error names', 'P');
        Observer.Expect('so|OnInitReport', '');
        Observer.Expect('so|returned id', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure Execute_DeclPOnly()
    var
        WasStarted: Boolean;
    begin
        Warm();
        WasStarted := StartMock();
        Cell('sp', 'LT SubRep P', 35, Report::"LT SubRep Ex Dp Sp O", Report::"LT SubRep Ex Dp Sp P", 'LT SubRep Ex Dp Sp O', 'LT SubRep Ex Dp Sp P');
        Cell('sb', 'LT SubRep B', 36, Report::"LT SubRep Ex Dp Sb O", Report::"LT SubRep Ex Dp Sb P", 'LT SubRep Ex Dp Sb O', 'LT SubRep Ex Dp Sb P');
        Cell('sn', 'LT SubRep N', 37, Report::"LT SubRep Ex Dp Sn O", Report::"LT SubRep Ex Dp Sn P", 'LT SubRep Ex Dp Sn O', 'LT SubRep Ex Dp Sn P');
        Cell('so', 'LT SubRep O', 38, Report::"LT SubRep Ex Dp So O", Report::"LT SubRep Ex Dp So P", 'LT SubRep Ex Dp So O', 'LT SubRep Ex Dp So P');
        RestoreMock(WasStarted);
        Observer.Expect('sp|code', 'Dialog');
        Observer.Expect('sp|error names', '');
        Observer.Expect('sp|OnInitReport', 'P;');
        Observer.Expect('sp|returned id', 'none');
        Observer.Expect('sb|code', 'Dialog');
        Observer.Expect('sb|error names', '');
        Observer.Expect('sb|OnInitReport', 'P;');
        Observer.Expect('sb|returned id', 'none');
        Observer.Expect('sn|code', 'Dialog');
        Observer.Expect('sn|error names', '');
        Observer.Expect('sn|OnInitReport', 'P;');
        Observer.Expect('sn|returned id', 'none');
        Observer.Expect('so|code', 'Dialog');
        Observer.Expect('so|error names', '');
        Observer.Expect('so|OnInitReport', 'P;');
        Observer.Expect('so|returned id', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure GetSubstituteReportId_DeclNeither()
    var
        WasStarted: Boolean;
    begin
        Warm();
        WasStarted := StartMock();
        Cell('sp', 'LT SubRep P', 40, Report::"LT SubRep Ge Dn Sp O", Report::"LT SubRep Ge Dn Sp P", 'LT SubRep Ge Dn Sp O', 'LT SubRep Ge Dn Sp P');
        Cell('sb', 'LT SubRep B', 41, Report::"LT SubRep Ge Dn Sb O", Report::"LT SubRep Ge Dn Sb P", 'LT SubRep Ge Dn Sb O', 'LT SubRep Ge Dn Sb P');
        Cell('sn', 'LT SubRep N', 42, Report::"LT SubRep Ge Dn Sn O", Report::"LT SubRep Ge Dn Sn P", 'LT SubRep Ge Dn Sn O', 'LT SubRep Ge Dn Sn P');
        Cell('so', 'LT SubRep O', 43, Report::"LT SubRep Ge Dn So O", Report::"LT SubRep Ge Dn So P", 'LT SubRep Ge Dn So O', 'LT SubRep Ge Dn So P');
        RestoreMock(WasStarted);
        Observer.Expect('sp|code', 'Dialog');
        Observer.Expect('sp|error names', '');
        Observer.Expect('sp|OnInitReport', '');
        Observer.Expect('sp|returned id', 'P');
        Observer.Expect('sb|code', 'Dialog');
        Observer.Expect('sb|error names', '');
        Observer.Expect('sb|OnInitReport', '');
        Observer.Expect('sb|returned id', 'P');
        Observer.Expect('sn|code', 'Dialog');
        Observer.Expect('sn|error names', '');
        Observer.Expect('sn|OnInitReport', '');
        Observer.Expect('sn|returned id', 'P');
        Observer.Expect('so|code', 'Dialog');
        Observer.Expect('so|error names', '');
        Observer.Expect('so|OnInitReport', '');
        Observer.Expect('so|returned id', 'P');
        Observer.Verify();
    end;

    [Test]
    procedure GetSubstituteReportId_DeclOOnly()
    var
        WasStarted: Boolean;
    begin
        Warm();
        WasStarted := StartMock();
        Cell('sp', 'LT SubRep P', 44, Report::"LT SubRep Ge Do Sp O", Report::"LT SubRep Ge Do Sp P", 'LT SubRep Ge Do Sp O', 'LT SubRep Ge Do Sp P');
        Cell('sb', 'LT SubRep B', 45, Report::"LT SubRep Ge Do Sb O", Report::"LT SubRep Ge Do Sb P", 'LT SubRep Ge Do Sb O', 'LT SubRep Ge Do Sb P');
        Cell('sn', 'LT SubRep N', 46, Report::"LT SubRep Ge Do Sn O", Report::"LT SubRep Ge Do Sn P", 'LT SubRep Ge Do Sn O', 'LT SubRep Ge Do Sn P');
        Cell('so', 'LT SubRep O', 47, Report::"LT SubRep Ge Do So O", Report::"LT SubRep Ge Do So P", 'LT SubRep Ge Do So O', 'LT SubRep Ge Do So P');
        RestoreMock(WasStarted);
        Observer.Expect('sp|code', 'Dialog');
        Observer.Expect('sp|error names', '');
        Observer.Expect('sp|OnInitReport', '');
        Observer.Expect('sp|returned id', 'P');
        Observer.Expect('sb|code', 'Dialog');
        Observer.Expect('sb|error names', '');
        Observer.Expect('sb|OnInitReport', '');
        Observer.Expect('sb|returned id', 'P');
        Observer.Expect('sn|code', 'Dialog');
        Observer.Expect('sn|error names', '');
        Observer.Expect('sn|OnInitReport', '');
        Observer.Expect('sn|returned id', 'P');
        Observer.Expect('so|code', 'Dialog');
        Observer.Expect('so|error names', '');
        Observer.Expect('so|OnInitReport', '');
        Observer.Expect('so|returned id', 'P');
        Observer.Verify();
    end;

    [Test]
    procedure GetSubstituteReportId_DeclPOnly()
    var
        WasStarted: Boolean;
    begin
        Warm();
        WasStarted := StartMock();
        Cell('sp', 'LT SubRep P', 48, Report::"LT SubRep Ge Dp Sp O", Report::"LT SubRep Ge Dp Sp P", 'LT SubRep Ge Dp Sp O', 'LT SubRep Ge Dp Sp P');
        Cell('sb', 'LT SubRep B', 49, Report::"LT SubRep Ge Dp Sb O", Report::"LT SubRep Ge Dp Sb P", 'LT SubRep Ge Dp Sb O', 'LT SubRep Ge Dp Sb P');
        Cell('sn', 'LT SubRep N', 50, Report::"LT SubRep Ge Dp Sn O", Report::"LT SubRep Ge Dp Sn P", 'LT SubRep Ge Dp Sn O', 'LT SubRep Ge Dp Sn P');
        Cell('so', 'LT SubRep O', 51, Report::"LT SubRep Ge Dp So O", Report::"LT SubRep Ge Dp So P", 'LT SubRep Ge Dp So O', 'LT SubRep Ge Dp So P');
        RestoreMock(WasStarted);
        Observer.Expect('sp|code', 'Dialog');
        Observer.Expect('sp|error names', '');
        Observer.Expect('sp|OnInitReport', '');
        Observer.Expect('sp|returned id', 'P');
        Observer.Expect('sb|code', 'Dialog');
        Observer.Expect('sb|error names', '');
        Observer.Expect('sb|OnInitReport', '');
        Observer.Expect('sb|returned id', 'P');
        Observer.Expect('sn|code', 'Dialog');
        Observer.Expect('sn|error names', '');
        Observer.Expect('sn|OnInitReport', '');
        Observer.Expect('sn|returned id', 'P');
        Observer.Expect('so|code', 'Dialog');
        Observer.Expect('so|error names', '');
        Observer.Expect('so|OnInitReport', '');
        Observer.Expect('so|returned id', 'P');
        Observer.Verify();
    end;

    [Test]
    procedure NoAssignment_Baseline()
    begin
        Warm();
        Cell('ru_sx', '', 13, Report::"LT SubRep Ru Dn Sx O", Report::"LT SubRep Ru Dn Sx P", 'LT SubRep Ru Dn Sx O', 'LT SubRep Ru Dn Sx P');
        Cell('mo_sx', '', 26, Report::"LT SubRep Mo Dn Sx O", Report::"LT SubRep Mo Dn Sx P", 'LT SubRep Mo Dn Sx O', 'LT SubRep Mo Dn Sx P');
        Cell('ex_sx', '', 39, Report::"LT SubRep Ex Dn Sx O", Report::"LT SubRep Ex Dn Sx P", 'LT SubRep Ex Dn Sx O', 'LT SubRep Ex Dn Sx P');
        Cell('ge_sx', '', 52, Report::"LT SubRep Ge Dn Sx O", Report::"LT SubRep Ge Dn Sx P", 'LT SubRep Ge Dn Sx O', 'LT SubRep Ge Dn Sx P');
        Observer.Expect('ru_sx|code', 'Dialog');
        Observer.Expect('ru_sx|error names', '');
        Observer.Expect('ru_sx|OnInitReport', 'P;');
        Observer.Expect('ru_sx|returned id', 'none');
        Observer.Expect('mo_sx|code', 'Dialog');
        Observer.Expect('mo_sx|error names', '');
        Observer.Expect('mo_sx|OnInitReport', 'P;');
        Observer.Expect('mo_sx|returned id', 'none');
        Observer.Expect('ex_sx|code', 'Dialog');
        Observer.Expect('ex_sx|error names', '');
        Observer.Expect('ex_sx|OnInitReport', 'P;');
        Observer.Expect('ex_sx|returned id', 'none');
        Observer.Expect('ge_sx|code', 'Dialog');
        Observer.Expect('ge_sx|error names', '');
        Observer.Expect('ge_sx|OnInitReport', '');
        Observer.Expect('ge_sx|returned id', 'P');
        Observer.Verify();
    end;

    // Loads what a report run, a substitution and a permission check need, with no assignment, before the exact set is assigned: the Execute check
    // runs when the session loads an object, and a fresh session would otherwise end in a denial on a platform object before it reaches a report.
    local procedure Warm()
    var
        i: Integer;
    begin
        for i := 54 to 57 do begin
            Subscriber.Register(Report::"LT SubRep Wa Dn Sx O", Report::"LT SubRep Wa Dn Sx P");
            Seed();
            asserterror Op(i);
            ClearLastError();
        end;
        Log.Clear();
    end;

    local procedure Seed()
    var
        Row: Record "LT SubRep Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
        Log.Clear();
        ResultId := 0;
    end;

    local procedure Cell(CellName: Text; SetName: Code[20]; Which: Integer; OId: Integer; PId: Integer; OName: Text; PName: Text)
    var
        ErrorText: Text;
        ErrorCode: Text;
        Mentions: Text;
        Returned: Text;
    begin
        Seed();
        Subscriber.Register(OId, PId);
        Mock.ClearAssignments();
        if SetName <> '' then
            Mock.SetExactPermissionSet(SetName);
        asserterror Op(Which);
        ErrorText := GetLastErrorText();
        ErrorCode := GetLastErrorCode();
        Mock.ClearAssignments();
        ClearLastError();
        if ErrorText.Contains(OName) then
            Mentions += 'O';
        if ErrorText.Contains(PName) then
            Mentions += 'P';
        case true of
            ResultId = 0:
                Returned := 'none';
            ResultId = OId:
                Returned := 'O';
            ResultId = PId:
                Returned := 'P';
            else
                Returned := 'other';
        end;
        Observer.Observe(CellName + '|code', ErrorCode);
        Observer.Observe(CellName + '|error names', Mentions);
        Observer.Observe(CellName + '|OnInitReport', Log.Value());
        Observer.Observe(CellName + '|returned id', Returned);
    end;

    local procedure Op(Which: Integer)
    begin
        case Which of
            1:
                Report.Run(Report::"LT SubRep Ru Dn Sp O");
            2:
                Report.Run(Report::"LT SubRep Ru Dn Sb O");
            3:
                Report.Run(Report::"LT SubRep Ru Dn Sn O");
            4:
                Report.Run(Report::"LT SubRep Ru Dn So O");
            5:
                Report.Run(Report::"LT SubRep Ru Do Sp O");
            6:
                Report.Run(Report::"LT SubRep Ru Do Sb O");
            7:
                Report.Run(Report::"LT SubRep Ru Do Sn O");
            8:
                Report.Run(Report::"LT SubRep Ru Do So O");
            9:
                Report.Run(Report::"LT SubRep Ru Dp Sp O");
            10:
                Report.Run(Report::"LT SubRep Ru Dp Sb O");
            11:
                Report.Run(Report::"LT SubRep Ru Dp Sn O");
            12:
                Report.Run(Report::"LT SubRep Ru Dp So O");
            13:
                Report.Run(Report::"LT SubRep Ru Dn Sx O");
            14:
                Report.RunModal(Report::"LT SubRep Mo Dn Sp O");
            15:
                Report.RunModal(Report::"LT SubRep Mo Dn Sb O");
            16:
                Report.RunModal(Report::"LT SubRep Mo Dn Sn O");
            17:
                Report.RunModal(Report::"LT SubRep Mo Dn So O");
            18:
                Report.RunModal(Report::"LT SubRep Mo Do Sp O");
            19:
                Report.RunModal(Report::"LT SubRep Mo Do Sb O");
            20:
                Report.RunModal(Report::"LT SubRep Mo Do Sn O");
            21:
                Report.RunModal(Report::"LT SubRep Mo Do So O");
            22:
                Report.RunModal(Report::"LT SubRep Mo Dp Sp O");
            23:
                Report.RunModal(Report::"LT SubRep Mo Dp Sb O");
            24:
                Report.RunModal(Report::"LT SubRep Mo Dp Sn O");
            25:
                Report.RunModal(Report::"LT SubRep Mo Dp So O");
            26:
                Report.RunModal(Report::"LT SubRep Mo Dn Sx O");
            27:
                Report.Execute(Report::"LT SubRep Ex Dn Sp O", '');
            28:
                Report.Execute(Report::"LT SubRep Ex Dn Sb O", '');
            29:
                Report.Execute(Report::"LT SubRep Ex Dn Sn O", '');
            30:
                Report.Execute(Report::"LT SubRep Ex Dn So O", '');
            31:
                Report.Execute(Report::"LT SubRep Ex Do Sp O", '');
            32:
                Report.Execute(Report::"LT SubRep Ex Do Sb O", '');
            33:
                Report.Execute(Report::"LT SubRep Ex Do Sn O", '');
            34:
                Report.Execute(Report::"LT SubRep Ex Do So O", '');
            35:
                Report.Execute(Report::"LT SubRep Ex Dp Sp O", '');
            36:
                Report.Execute(Report::"LT SubRep Ex Dp Sb O", '');
            37:
                Report.Execute(Report::"LT SubRep Ex Dp Sn O", '');
            38:
                Report.Execute(Report::"LT SubRep Ex Dp So O", '');
            39:
                Report.Execute(Report::"LT SubRep Ex Dn Sx O", '');
            40:
                ResultId := Report.GetSubstituteReportId(Report::"LT SubRep Ge Dn Sp O");
            41:
                ResultId := Report.GetSubstituteReportId(Report::"LT SubRep Ge Dn Sb O");
            42:
                ResultId := Report.GetSubstituteReportId(Report::"LT SubRep Ge Dn Sn O");
            43:
                ResultId := Report.GetSubstituteReportId(Report::"LT SubRep Ge Dn So O");
            44:
                ResultId := Report.GetSubstituteReportId(Report::"LT SubRep Ge Do Sp O");
            45:
                ResultId := Report.GetSubstituteReportId(Report::"LT SubRep Ge Do Sb O");
            46:
                ResultId := Report.GetSubstituteReportId(Report::"LT SubRep Ge Do Sn O");
            47:
                ResultId := Report.GetSubstituteReportId(Report::"LT SubRep Ge Do So O");
            48:
                ResultId := Report.GetSubstituteReportId(Report::"LT SubRep Ge Dp Sp O");
            49:
                ResultId := Report.GetSubstituteReportId(Report::"LT SubRep Ge Dp Sb O");
            50:
                ResultId := Report.GetSubstituteReportId(Report::"LT SubRep Ge Dp Sn O");
            51:
                ResultId := Report.GetSubstituteReportId(Report::"LT SubRep Ge Dp So O");
            52:
                ResultId := Report.GetSubstituteReportId(Report::"LT SubRep Ge Dn Sx O");
            54:
                Report.Run(Report::"LT SubRep Wa Dn Sx O");
            55:
                Report.RunModal(Report::"LT SubRep Wa Dn Sx O");
            56:
                Report.Execute(Report::"LT SubRep Wa Dn Sx O", '');
            57:
                ResultId := Report.GetSubstituteReportId(Report::"LT SubRep Wa Dn Sx O");
        end;
        Error('LT SubRep no error');
    end;

    local procedure StartMock() WasStarted: Boolean
    begin
        WasStarted := Mock.IsStarted();
        if not WasStarted then
            Mock.Start();
    end;

    local procedure RestoreMock(WasStarted: Boolean)
    begin
        Mock.ClearAssignments();
        if not WasStarted then
            Mock.Stop();
    end;
}
