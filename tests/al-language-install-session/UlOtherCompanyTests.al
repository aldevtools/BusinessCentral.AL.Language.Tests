// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-open-method
//   and https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-changecompany-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); LT ULO Read, LT ULO Subs (UlOtherCompany.al).
// Probe: al-runner corpus bump (the install-session fixture "LT IS9 Subs" 75432 reads "User Login" 9008 through a RecordRef in the
//   company-open raise of every company of this app's install session). What 9008 "User Login" and the related per-database table
//   9011 "User Environment Login" hold when read in the current company, in a named company (RecordRef.Open(No, false, Company)) and
//   through RecordRef.ChangeCompany, in this app's install session (company open, per-company and per-database install code) and in
//   the test session (at its company open and in the test). Also whether each table is per company (Table Metadata
//   DataPerCompany). Companies are tagged "session company" (the company of the test session), "other company" or "blank"; no
//   names or ids. A Record variable of "User Login" does not compile outside the System Application (Access = Internal; must-not-
//   compile case 4043-record-var-internal-table-user-login.al), so the RecordRef is the only way to read it.
// Related, already pinned: tests/al-language/app-lifecycle/install/general/UlInstallUserLoginTests.al (main app's install session, ChangeCompany reads).
// Measured on BC 27.5, 28.5 and 29.0 (W1 sandbox artifacts on the corpus-pinned bc-linux stack, CI setup of each version): first as a
//   standalone app with the same reads (all three versions, same values), then this case as a local leg of this app's CI job on 29.0
//   (fresh stack, same publish order as CI); the corpus CI run confirms all three. Results:
//   - Install session (company open, per-company install, per-database install), in each company: "User Login" holds no row in the
//     current company, in the other company and in the session company, read directly, by Open(No, false, Company) and through
//     ChangeCompany. In the per-database install code (blank company) the direct read raises "You must choose a company before you
//     can access the "User Login" table."; a named company or ChangeCompany reads like the other cells (no row).
//   - "User Environment Login" (per database) already holds one row, for the current user, in the install session; the company
//     named in Open(No, false, Company) does not change the rows.
//   - RecordRef.CurrentCompany() is the named company after Open(No, false, Company) and after ChangeCompany, for both tables.
//   - Test session, at its company open: the same as in the install session (no "User Login" row anywhere). In the test: the
//     session company holds one "User Login" row, for the current user (first and last login set, penultimate blank); the other
//     company holds none.
//   - Table Metadata: 9008 DataPerCompany = Yes, 9011 DataPerCompany = No.
// Not measured: a database where the user logged in to the other company before the install; upgrade code; Windows (the Windows
//   nightly compares it).
// BC versions: 27 - 29
codeunit 75436 "LT ULO Other Company Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Tag(Company: Text): Text
    begin
        if Company = '' then
            exit('blank');
        if Company = CompanyName() then
            exit('session company');
        exit('other company');
    end;

    local procedure ReadKey(Target: Text; Method: Text; TableNo: Integer): Text
    begin
        if Method = 'current' then
            exit('current company, ' + Format(TableNo));
        exit(Tag(Target) + ' by ' + Method + ', ' + Format(TableNo));
    end;

    local procedure ObserveReads(var Observer: Codeunit "Probe Observer"; var Reads: Dictionary of [Text, Text])
    var
        Keys: List of [Text];
        ReadName: Text;
        Facts: Text;
    begin
        Keys.Add('current company, 9008');
        Keys.Add('current company, 9011');
        Keys.Add('session company by open company, 9008');
        Keys.Add('session company by change company, 9008');
        Keys.Add('session company by open company, 9011');
        Keys.Add('other company by open company, 9008');
        Keys.Add('other company by change company, 9008');
        Keys.Add('other company by open company, 9011');
        Observer.Observe('reads', Format(Reads.Count()));
        foreach ReadName in Keys do begin
            if not Reads.Get(ReadName, Facts) then
                Facts := 'not read';
            Observer.Observe(ReadName, Facts);
        end;
    end;

    local procedure ObserveInstallReads(var Observer: Codeunit "Probe Observer"; Kind: Text; InCompany: Text)
    var
        Log: Record "LT ULO Read";
        Reads: Dictionary of [Text, Text];
        Contexts: Text;
    begin
        Log.SetCurrentKey(Id);
        Log.SetRange(Kind, Kind);
        case InCompany of
            'session company':
                Log.SetRange(Company, CompanyName());
            'blank':
                Log.SetRange(Company, '');
            else
                Log.SetFilter(Company, '<>%1&<>%2', CompanyName(), '');
        end;
        if Log.FindSet() then
            repeat
                if not Reads.ContainsKey(ReadKey(Log.Target, Log.Method, Log."Table No")) then
                    Reads.Add(ReadKey(Log.Target, Log.Method, Log."Table No"), Log.Facts);
                if StrPos(Contexts, Log.Context + ';') = 0 then
                    Contexts += Log.Context + ';';
            until Log.Next() = 0;
        Observer.Observe('contexts', Contexts);
        ObserveReads(Observer, Reads);
    end;

    [Test]
    procedure InstallCompanyOpen_InSessionCompany_Reads()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveInstallReads(Observer, 'company open', 'session company');
        Observer.Expect('contexts', 'Install;');
        Observer.Expect('reads', '8');
        Observer.Expect('current company, 9008', 'rows=0|current user=0|other users=0|current company=Yes');
        Observer.Expect('current company, 9011', 'rows=1|current user=1|other users=0|current company=Yes');
        Observer.Expect('session company by open company, 9008', 'rows=0|current user=0|other users=0|current company=Yes');
        Observer.Expect('session company by change company, 9008', 'rows=0|current user=0|other users=0|current company=Yes');
        Observer.Expect('session company by open company, 9011', 'rows=1|current user=1|other users=0|current company=Yes');
        Observer.Expect('other company by open company, 9008', 'rows=0|current user=0|other users=0|current company=No');
        Observer.Expect('other company by change company, 9008', 'rows=0|current user=0|other users=0|current company=No');
        Observer.Expect('other company by open company, 9011', 'rows=1|current user=1|other users=0|current company=No');
        Observer.Verify();
    end;

    [Test]
    procedure InstallCompanyOpen_InOtherCompany_Reads()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveInstallReads(Observer, 'company open', 'other company');
        Observer.Expect('contexts', 'Install;');
        Observer.Expect('reads', '8');
        Observer.Expect('current company, 9008', 'rows=0|current user=0|other users=0|current company=Yes');
        Observer.Expect('current company, 9011', 'rows=1|current user=1|other users=0|current company=Yes');
        Observer.Expect('session company by open company, 9008', 'rows=0|current user=0|other users=0|current company=No');
        Observer.Expect('session company by change company, 9008', 'rows=0|current user=0|other users=0|current company=No');
        Observer.Expect('session company by open company, 9011', 'rows=1|current user=1|other users=0|current company=No');
        Observer.Expect('other company by open company, 9008', 'rows=0|current user=0|other users=0|current company=Yes');
        Observer.Expect('other company by change company, 9008', 'rows=0|current user=0|other users=0|current company=Yes');
        Observer.Expect('other company by open company, 9011', 'rows=1|current user=1|other users=0|current company=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure InstallPerCompany_InSessionCompany_Reads()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveInstallReads(Observer, 'install per company', 'session company');
        Observer.Expect('contexts', 'Install;');
        Observer.Expect('reads', '8');
        Observer.Expect('current company, 9008', 'rows=0|current user=0|other users=0|current company=Yes');
        Observer.Expect('current company, 9011', 'rows=1|current user=1|other users=0|current company=Yes');
        Observer.Expect('session company by open company, 9008', 'rows=0|current user=0|other users=0|current company=Yes');
        Observer.Expect('session company by change company, 9008', 'rows=0|current user=0|other users=0|current company=Yes');
        Observer.Expect('session company by open company, 9011', 'rows=1|current user=1|other users=0|current company=Yes');
        Observer.Expect('other company by open company, 9008', 'rows=0|current user=0|other users=0|current company=No');
        Observer.Expect('other company by change company, 9008', 'rows=0|current user=0|other users=0|current company=No');
        Observer.Expect('other company by open company, 9011', 'rows=1|current user=1|other users=0|current company=No');
        Observer.Verify();
    end;

    [Test]
    procedure InstallPerCompany_InOtherCompany_Reads()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveInstallReads(Observer, 'install per company', 'other company');
        Observer.Expect('contexts', 'Install;');
        Observer.Expect('reads', '8');
        Observer.Expect('current company, 9008', 'rows=0|current user=0|other users=0|current company=Yes');
        Observer.Expect('current company, 9011', 'rows=1|current user=1|other users=0|current company=Yes');
        Observer.Expect('session company by open company, 9008', 'rows=0|current user=0|other users=0|current company=No');
        Observer.Expect('session company by change company, 9008', 'rows=0|current user=0|other users=0|current company=No');
        Observer.Expect('session company by open company, 9011', 'rows=1|current user=1|other users=0|current company=No');
        Observer.Expect('other company by open company, 9008', 'rows=0|current user=0|other users=0|current company=Yes');
        Observer.Expect('other company by change company, 9008', 'rows=0|current user=0|other users=0|current company=Yes');
        Observer.Expect('other company by open company, 9011', 'rows=1|current user=1|other users=0|current company=Yes');
        Observer.Verify();
    end;

    [Test]
    procedure InstallPerDatabase_BlankCompany_Reads()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveInstallReads(Observer, 'install per database', 'blank');
        Observer.Expect('contexts', 'Install;');
        Observer.Expect('reads', '8');
        Observer.Expect('current company, 9008', 'error: You must choose a company before you can access the "User Login" table.');
        Observer.Expect('current company, 9011', 'rows=1|current user=1|other users=0|current company=Yes');
        Observer.Expect('session company by open company, 9008', 'rows=0|current user=0|other users=0|current company=No');
        Observer.Expect('session company by change company, 9008', 'rows=0|current user=0|other users=0|current company=No');
        Observer.Expect('session company by open company, 9011', 'rows=1|current user=1|other users=0|current company=No');
        Observer.Expect('other company by open company, 9008', 'rows=0|current user=0|other users=0|current company=No');
        Observer.Expect('other company by change company, 9008', 'rows=0|current user=0|other users=0|current company=No');
        Observer.Expect('other company by open company, 9011', 'rows=1|current user=1|other users=0|current company=No');
        Observer.Verify();
    end;

    [Test]
    procedure TestSessionCompanyOpen_Reads()
    var
        Observer: Codeunit "Probe Observer";
        Subs: Codeunit "LT ULO Subs";
        Reads: Dictionary of [Text, Text];
        Line: Text;
        Parts: List of [Text];
        TableNo: Integer;
    begin
        foreach Line in Subs.TakenAtCompanyOpen() do begin
            Parts := Line.Split('|');
            Evaluate(TableNo, Parts.Get(3));
            if not Reads.ContainsKey(ReadKey(Parts.Get(1), Parts.Get(2), TableNo)) then
                Reads.Add(ReadKey(Parts.Get(1), Parts.Get(2), TableNo), Line.Substring(StrLen(Parts.Get(1) + Parts.Get(2) + Parts.Get(3)) + 4));
        end;
        ObserveReads(Observer, Reads);
        Observer.Expect('reads', '8');
        Observer.Expect('current company, 9008', 'rows=0|current user=0|other users=0|current company=Yes');
        Observer.Expect('current company, 9011', 'rows=1|current user=1|other users=0|current company=Yes');
        Observer.Expect('session company by open company, 9008', 'rows=0|current user=0|other users=0|current company=Yes');
        Observer.Expect('session company by change company, 9008', 'rows=0|current user=0|other users=0|current company=Yes');
        Observer.Expect('session company by open company, 9011', 'rows=1|current user=1|other users=0|current company=Yes');
        Observer.Expect('other company by open company, 9008', 'rows=0|current user=0|other users=0|current company=No');
        Observer.Expect('other company by change company, 9008', 'rows=0|current user=0|other users=0|current company=No');
        Observer.Expect('other company by open company, 9011', 'rows=1|current user=1|other users=0|current company=No');
        Observer.Verify();
    end;

    [Test]
    procedure TestSession_Reads()
    var
        Observer: Codeunit "Probe Observer";
        Subs: Codeunit "LT ULO Subs";
        Company: Record Company;
        Reads: Dictionary of [Text, Text];
    begin
        Reads.Add(ReadKey('', 'current', 9008), Subs.Read(9008, '', 'current'));
        Reads.Add(ReadKey('', 'current', 9011), Subs.Read(9011, '', 'current'));
        Company.SetRange(Name, CompanyName());
        if Company.FindFirst() then begin
            Reads.Add(ReadKey(Company.Name, 'open company', 9008), Subs.Read(9008, Company.Name, 'open company'));
            Reads.Add(ReadKey(Company.Name, 'change company', 9008), Subs.Read(9008, Company.Name, 'change company'));
            Reads.Add(ReadKey(Company.Name, 'open company', 9011), Subs.Read(9011, Company.Name, 'open company'));
        end;
        Company.SetFilter(Name, '<>%1', CompanyName());
        if Company.FindFirst() then begin
            Reads.Add(ReadKey(Company.Name, 'open company', 9008), Subs.Read(9008, Company.Name, 'open company'));
            Reads.Add(ReadKey(Company.Name, 'change company', 9008), Subs.Read(9008, Company.Name, 'change company'));
            Reads.Add(ReadKey(Company.Name, 'open company', 9011), Subs.Read(9011, Company.Name, 'open company'));
        end;
        ObserveReads(Observer, Reads);
        Observer.Expect('reads', '8');
        Observer.Expect('current company, 9008', 'rows=1|current user=1|other users=0|first login blank=No|penultimate blank=Yes|last blank=No|current company=Yes');
        Observer.Expect('current company, 9011', 'rows=1|current user=1|other users=0|current company=Yes');
        Observer.Expect('session company by open company, 9008', 'rows=1|current user=1|other users=0|first login blank=No|penultimate blank=Yes|last blank=No|current company=Yes');
        Observer.Expect('session company by change company, 9008', 'rows=1|current user=1|other users=0|first login blank=No|penultimate blank=Yes|last blank=No|current company=Yes');
        Observer.Expect('session company by open company, 9011', 'rows=1|current user=1|other users=0|current company=Yes');
        Observer.Expect('other company by open company, 9008', 'rows=0|current user=0|other users=0|current company=No');
        Observer.Expect('other company by change company, 9008', 'rows=0|current user=0|other users=0|current company=No');
        Observer.Expect('other company by open company, 9011', 'rows=1|current user=1|other users=0|current company=No');
        Observer.Verify();
    end;

    [Test]
    procedure TableMetadata_DataPerCompany_UserLoginTables()
    var
        Observer: Codeunit "Probe Observer";
        TableMetadata: Record "Table Metadata";
    begin
        TableMetadata.Get(9008);
        Observer.Observe('9008 DataPerCompany', Format(TableMetadata.DataPerCompany));
        TableMetadata.Get(9011);
        Observer.Observe('9011 DataPerCompany', Format(TableMetadata.DataPerCompany));
        Observer.Expect('9008 DataPerCompany', 'Yes');
        Observer.Expect('9011 DataPerCompany', 'No');
        Observer.Verify();
    end;
}
