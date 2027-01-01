// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-extension-install-code
// Scope: in-scope
// Fixtures used: CmInstallObjects.al in this folder (install codeunit 93329, tables 93330-93332, 93336), Probe Observer (69160).
// Probe (writer Y64, al-runner issues 6643 and 6649): what install codeunit 93329 recorded: AllObj / AllObjWithCaption rows of type TableData of
//   Base Application tables during OnInstallAppPerCompany and OnInstallAppPerDatabase, the reporter's setup row (a field whose OnValidate reads
//   AllObjWithCaption for TableData 5050, validated during the per-company install), and NavApp.LoadPackageData in install code. The install
//   writes one row per company; the tests read the row of the current company.
// al-runner issue 9953 (Y64_Install_AllObjTableDataKinds_*): the same install code also notes Render.Describe (cross-app fixture A, codeunit 61373) of
//   the AllObjWithCaption TableData row of a TableType = Temporary, CRM (support app) and CDS table, Base Application's CDS table 5341, the virtual
//   tables Integer, AllObj, Date and Field, table 61370 of XApp A and table 3901 of System Application. Each text equals the test session's, per
//   company and per database; the session values are pinned in metadata/session-system/AllObjNamespace.al (Y79_..._AppColumns_*). First measured
//   with a standalone app on local BC 27.5, 28.5 and 29.0 (same result on all three), then this file on a local BC 29.0 full-app leg.
// BC versions: 27-29

codeunit 93333 "LT Y64 Install Leads"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Seen(Co: Text; Code: Code[30]): Text
    var
        S: Record "LT Y64 Install Seen";
    begin
        if not S.Get(Co, Code) then
            exit('<missing>');
        exit(S.Txt);
    end;

    local procedure Here(Code: Code[30]): Text
    begin
        exit(Seen(CopyStr(CompanyName(), 1, 30), Code));
    end;

    [Test]
    procedure Y64_Install_AllObjTableData_PerCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('context', Here('CONTEXT'));
        Observer.Observe('allobjcap tabledata 5050', Here('ALLOBJCAP TABLEDATA 5050'));
        Observer.Observe('allobj tabledata 5050', Here('ALLOBJ TABLEDATA 5050'));
        Observer.Observe('allobjcap table 5050', Here('ALLOBJCAP TABLE 5050'));
        Observer.Observe('allobjcap tabledata own', Here('ALLOBJCAP TABLEDATA OWN'));
        Observer.Observe('allobjcap tabledata 18', Here('ALLOBJCAP TABLEDATA 18'));
        Observer.Expect('context', 'Install');
        Observer.Expect('allobjcap tabledata 5050', 'Yes|Contact|Contact');
        Observer.Expect('allobj tabledata 5050', 'Yes|Contact');
        Observer.Expect('allobjcap table 5050', 'Yes|Contact|Contact');
        Observer.Expect('allobjcap tabledata own', 'Yes|LT Y64 Install Setup|LT Y64 Install Setup');
        Observer.Expect('allobjcap tabledata 18', 'Yes|Customer|Customer');
        Observer.Verify();
    end;

    [Test]
    procedure Y64_Install_AllObjTableData_PerDatabase()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('context', Seen('<db>', 'CONTEXT'));
        Observer.Observe('allobjcap tabledata 5050', Seen('<db>', 'ALLOBJCAP TABLEDATA 5050'));
        Observer.Observe('allobj tabledata 5050', Seen('<db>', 'ALLOBJ TABLEDATA 5050'));
        Observer.Expect('context', 'Install');
        Observer.Expect('allobjcap tabledata 5050', 'Yes|Contact|Contact');
        Observer.Expect('allobj tabledata 5050', 'Yes|Contact');
        Observer.Verify();
    end;

    [Test]
    procedure Y64_Install_SetupValidate_ReporterShape()
    var
        Observer: Codeunit "Probe Observer";
        MySetup: Record "LT Y64 Install Setup";
    begin
        Observer.Observe('validate in install', Here('SETUP VALIDATE'));
        Observer.Observe('setup row', Format(MySetup.Get(Database::Contact)) + '|' + MySetup.TableName);
        Clear(MySetup);
        MySetup.Validate("Table ID", Database::Contact);
        Observer.Observe('validate in test', MySetup.TableName);
        Observer.Expect('validate in install', 'ok|Contact');
        Observer.Expect('setup row', 'Yes|Contact');
        Observer.Expect('validate in test', 'Contact');
        Observer.Verify();
    end;

    [Test]
    procedure Y64_Install_LoadPackageData()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT Y64 Install Pkg Row";
        DbRow: Record "LT Y64 Install Pkg Db Row";
    begin
        Observer.Observe('per company own table', Here('LOAD OWN TABLE'));
        Observer.Observe('per database table', Seen('<db>', 'LOAD DB TABLE'));
        Observer.Observe('rows now', Format(Row.Count()) + '|' + Format(DbRow.Count()));
        Observer.Expect('per company own table', 'ok|rows=0');
        Observer.Expect('per database table', 'ok|rows=0');
        Observer.Expect('rows now', '0|0');
        Observer.Verify();
    end;

    // al-runner issue 9953: the AllObjWithCaption TableData rows of other table kinds as install codeunit 93329 described them (SeeDescribe in
    // CmInstallObjects.al, text of Render.Describe in tests/al-language-xapp-a/Y79XaObjects.al), against the same Describe in this test session.
    local procedure DescribeTargets(var Codes: List of [Text]; var Ids: List of [Integer]; var Owners: List of [Text])
    begin
        Codes.Add('DESCRIBE TEMPORARY');
        Ids.Add(Database::"ALT Temp Only");
        Owners.Add('');
        Codes.Add('DESCRIBE CRM');
        Ids.Add(Database::"ALT CRM Entity");
        Owners.Add('');
        Codes.Add('DESCRIBE CDS');
        Ids.Add(Database::"LT U Cds Option");
        Owners.Add('');
        Codes.Add('DESCRIBE BASE CDS');
        Ids.Add(5341);
        Owners.Add('');
        Codes.Add('DESCRIBE INTEGER');
        Ids.Add(Database::Integer);
        Owners.Add('');
        Codes.Add('DESCRIBE ALLOBJ');
        Ids.Add(Database::AllObj);
        Owners.Add('');
        Codes.Add('DESCRIBE DATE');
        Ids.Add(Database::Date);
        Owners.Add('');
        Codes.Add('DESCRIBE FIELD');
        Ids.Add(Database::Field);
        Owners.Add('');
        Codes.Add('DESCRIBE XAPP A');
        Ids.Add(61370);
        Owners.Add('cd6a4292-f27b-4af9-89bc-15a5956f5c71');
        Codes.Add('DESCRIBE SYSTEM APP');
        Ids.Add(3901);
        Owners.Add('63ca2fa4-4f03-4f2b-a480-172fef340d3f');
    end;

    local procedure SessionDescribe(TableId: Integer; Owner: Text): Text
    var
        Render: Codeunit "LT Y79 XA Render";
        Info: ModuleInfo;
        AppId: Guid;
    begin
        if Owner = '' then
            NavApp.GetCurrentModuleInfo(Info)
        else begin
            Evaluate(AppId, Owner);
            if NavApp.GetModuleInfo(AppId, Info) then;
        end;
        exit(Render.Describe(TableId, Info));
    end;

    // One line per target: 'same' when the install text equals the test session's text, else both texts.
    local procedure CompareDescribe(Co: Text): Text
    var
        Codes: List of [Text];
        Ids: List of [Integer];
        Owners: List of [Text];
        I: Integer;
        Installed: Text;
        SessionText: Text;
        Result: Text;
    begin
        DescribeTargets(Codes, Ids, Owners);
        for I := 1 to Codes.Count() do begin
            Installed := Seen(CopyStr(Co, 1, 30), CopyStr(Codes.Get(I), 1, 30));
            SessionText := SessionDescribe(Ids.Get(I), Owners.Get(I));
            if Installed = SessionText then
                Result += Codes.Get(I) + '=same;'
            else
                Result += Codes.Get(I) + '=install[' + Installed + '] session[' + SessionText + '];';
        end;
        exit(Result);
    end;

    [Test]
    procedure Y64_Install_AllObjTableDataKinds_PerCompany()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('install vs session', CompareDescribe(CompanyName()));
        Observer.Expect('install vs session', 'DESCRIBE TEMPORARY=same;DESCRIBE CRM=same;DESCRIBE CDS=same;DESCRIBE BASE CDS=same;DESCRIBE INTEGER=same;DESCRIBE ALLOBJ=same;DESCRIBE DATE=same;DESCRIBE FIELD=same;DESCRIBE XAPP A=same;DESCRIBE SYSTEM APP=same;');
        Observer.Verify();
    end;

    [Test]
    procedure Y64_Install_AllObjTableDataKinds_PerDatabase()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('install vs session', CompareDescribe('<db>'));
        Observer.Expect('install vs session', 'DESCRIBE TEMPORARY=same;DESCRIBE CRM=same;DESCRIBE CDS=same;DESCRIBE BASE CDS=same;DESCRIBE INTEGER=same;DESCRIBE ALLOBJ=same;DESCRIBE DATE=same;DESCRIBE FIELD=same;DESCRIBE XAPP A=same;DESCRIBE SYSTEM APP=same;');
        Observer.Verify();
    end;
}
