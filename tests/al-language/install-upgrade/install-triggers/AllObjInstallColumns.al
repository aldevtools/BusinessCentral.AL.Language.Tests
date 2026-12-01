// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-extension-install-code
// Scope: in-scope
// Fixtures used: Probe Observer (69160); fixture A's hub 94693 "INS AllObj Inst Hub" and log 94696 (tests/al-language-xapp-a/AllObjInstallXa.al,
//   procedure Columns), which the install codeunits 94694 (A), 61385 (B, AllObjInstallXb.al) and 61395 (D, AllObjInstallXd.al) run per company
//   and per database; tables 94697 (A), 61386 and 61387 (B; 61387 in a namespace, AllObjInstallNsXb.al), 61396 and 61397 (D; 61397 in a
//   namespace, AllObjInstallNsXd.al). B and D both depend on A and have no dependency path to each other.
// Probe (al-runner issue 9807, for issue 6924): the column values of the Table and TableData rows of AllObj (2000000038) and AllObjWithCaption
//   (2000000058) read in install code: "Object Name", Name (BC 29 and later), "Object Caption", "Object Subtype", "AL Namespace", "App Package
//   ID", "App Runtime Package ID", "App ID", and FindFirst and Count of the row filtered on its type and id. Targets: the installing app's own
//   table, the tables of the other two apps (installed earlier or later), the platform tables AllObj and Company, and Base Application's Contact.
// Facts (corpus PR CI 27.5, 28.5, 29.0; first measured with a standalone app set on a local BC 29.0 in both install orders of B and D):
//   - Every row the install code finds has exactly the values the test session reads for that row, in every column, in OnInstallAppPerCompany
//     and OnInstallAppPerDatabase. The tables of an app installed later have no row (Get finds nothing, as AllObjInstall_* of
//     Y79InstallUnrelated.al pin). The values are the same in each company's run of OnInstallAppPerCompany.
//   - Test session values (AllObjColumns_Session_*): see the Expect lines.
//   - al-runner issue 6924 (AllObjColumns_<app>_<phase>_Codeunit, AllObjColumns_Session_<app>_Codeunit): lookup FlowFields into the Codeunit
//     rows of AllObjWithCaption ("Object Caption", "Object Name"; table 94698 of fixture A) with CalcFields in install code give the test
//     session's values for the installing app's own install codeunit, for A's (a dependency) and for the other app without a dependency path
//     when it was installed earlier. For an app installed later both FlowFields are empty. Measured first with a standalone app set on a local
//     BC 29.0 in both install orders of B and D, where every AllObj and AllObjWithCaption row of every object type of the apps (Get,
//     SetRange+FindFirst, lookup and exist FlowFields, TableRelation Validate) read as in the test session, except rows of an app installed later.
// The install order is read from the hub's notes (the first note of each app), so the cells hold for any order of B and D (CI installs A, D, B).
// BC versions: 27 - 29
codeunit 94706 "LT AllObj Install Columns"
{
    Subtype = Test;

    local procedure AppOf(Target: Text): Text
    begin
        case Target of
            'A':
                exit('A');
            'B', 'Bns':
                exit('B');
            'D', 'Dns':
                exit('D');
        end;
        exit('');
    end;

    // The Seq of the first note of the install of App, 0 when there is none (notes of hub 94693 start with the app letter).
    local procedure FirstNote(App: Text): Integer
    var
        Row: Record "INS AllObj Inst Log";
    begin
        Row.SetCurrentKey(Seq);
        if Row.FindSet() then
            repeat
                if Row.Tag.StartsWith(App + '|') then
                    exit(Row.Seq);
            until Row.Next() = 0;
        exit(0);
    end;

    // The table of Target has a row during the install of Installing when it is a platform or Base Application table, the installing app's own,
    // or one of an app whose install notes start earlier.
    local procedure Visible(Target: Text; Installing: Text): Boolean
    var
        Owner: Text;
    begin
        Owner := AppOf(Target);
        if (Owner = '') or (Owner = Installing) then
            exit(true);
        exit((FirstNote(Owner) > 0) and (FirstNote(Owner) < FirstNote(Installing)));
    end;

    // The first note col|App|Phase|Target|RowName; '<none>' when there is none. Differs is set when a later note of the tag has another value.
    local procedure ColNote(App: Text; Phase: Text; Target: Text; RowName: Text; var Differs: Boolean): Text
    var
        Row: Record "INS AllObj Inst Log";
        Value: Text;
        Found: Boolean;
    begin
        Row.SetCurrentKey(Seq);
        Row.SetRange(Tag, 'col|' + App + '|' + Phase + '|' + Target + '|' + RowName);
        if Row.FindSet() then
            repeat
                if not Found then
                    Value := Row.Value
                else
                    if Row.Value <> Value then
                        Differs := true;
                Found := true;
            until Row.Next() = 0;
        if not Found then
            exit('<none>');
        exit(Value);
    end;

    // Package and app ids shown as the app they belong to; the platform's package as 'pkg platform' (the package of AllObj's own Table row).
    local procedure Shown(Value: Text): Text
    var
        Obj: Record AllObj;
        Info: ModuleInfo;
        EmptyGuid: Guid;
    begin
        NavApp.GetModuleInfo('cd6a4292-f27b-4af9-89bc-15a5956f5c71', Info);
        Value := Value.Replace(Format(Info.PackageId), 'pkg A').Replace(Format(Info.Id), 'app A');
        NavApp.GetModuleInfo('c87ced6d-11a6-4ad2-87c7-ac10083d0a2f', Info);
        Value := Value.Replace(Format(Info.PackageId), 'pkg B').Replace(Format(Info.Id), 'app B');
        NavApp.GetModuleInfo('e92be076-de11-44ed-895e-17031341df29', Info);
        Value := Value.Replace(Format(Info.PackageId), 'pkg D').Replace(Format(Info.Id), 'app D');
        NavApp.GetModuleInfo('437dbf0e-84ff-417a-965d-ed2bb9650972', Info);
        Value := Value.Replace(Format(Info.PackageId), 'pkg Base').Replace(Format(Info.Id), 'app Base');
        if Obj.Get(Obj."Object Type"::Table, Database::AllObj) then
            Value := Value.Replace(Format(Obj."App Package ID"), 'pkg platform');
        Value := Value.Replace(Format(EmptyGuid), 'empty');
        exit(OtherGuids(Value));
    end;

    // Every id left in braces (38 characters with the braces) becomes 'other guid'.
    local procedure OtherGuids(Value: Text): Text
    var
        Start: Integer;
        Result: Text;
    begin
        Start := Value.IndexOf('{');
        while (Start > 0) and (StrLen(Value) >= Start + 37) do begin
            if CopyStr(Value, Start + 37, 1) = '}' then begin
                Result += CopyStr(Value, 1, Start - 1) + 'other guid';
                Value := CopyStr(Value, Start + 38);
            end else begin
                Result += CopyStr(Value, 1, Start);
                Value := CopyStr(Value, Start + 1);
            end;
            Start := Value.IndexOf('{');
        end;
        exit(Result + Value);
    end;

    // Rows of one group: 'ao' AllObj, 'ac' AllObjWithCaption names, caption, subtype and namespace, 'ai' AllObjWithCaption ids; kind 0 Table, 1 TableData.
    local procedure Check(App: Text; Phase: Text; Group: Text)
    var
        Observer: Codeunit "Probe Observer";
        Hub: Codeunit "INS AllObj Inst Hub";
        Labels: List of [Text];
        Ids: List of [Integer];
        I: Integer;
        Kind: Integer;
        RowName: Text;
        Differs: Boolean;
    begin
        Observer.Observe('install notes', Format(FirstNote(App) > 0));
        Observer.Expect('install notes', 'Yes');
        Hub.ColTargets(Labels, Ids);
        for I := 1 to Labels.Count() do
            for Kind := 0 to 1 do begin
                RowName := Group + Format(Kind);
                Observer.Observe(Labels.Get(I) + ' ' + RowName, Shown(ColNote(App, Phase, Labels.Get(I), RowName, Differs)));
                if Visible(Labels.Get(I), App) then
                    Observer.Expect(Labels.Get(I) + ' ' + RowName, Shown(Hub.ColDescribe(RowName, Ids.Get(I))))
                else
                    Observer.Expect(Labels.Get(I) + ' ' + RowName, 'No');
            end;
        Observer.Observe('a company differs', Format(Differs));
        Observer.Expect('a company differs', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure AllObjColumns_A_db_AllObj()
    begin
        Check('A', 'db', 'ao');
    end;

    [Test]
    procedure AllObjColumns_A_db_CaptionNames()
    begin
        Check('A', 'db', 'ac');
    end;

    [Test]
    procedure AllObjColumns_A_db_CaptionIds()
    begin
        Check('A', 'db', 'ai');
    end;

    [Test]
    procedure AllObjColumns_A_co_AllObj()
    begin
        Check('A', 'co', 'ao');
    end;

    [Test]
    procedure AllObjColumns_A_co_CaptionNames()
    begin
        Check('A', 'co', 'ac');
    end;

    [Test]
    procedure AllObjColumns_A_co_CaptionIds()
    begin
        Check('A', 'co', 'ai');
    end;

    [Test]
    procedure AllObjColumns_B_db_AllObj()
    begin
        Check('B', 'db', 'ao');
    end;

    [Test]
    procedure AllObjColumns_B_db_CaptionNames()
    begin
        Check('B', 'db', 'ac');
    end;

    [Test]
    procedure AllObjColumns_B_db_CaptionIds()
    begin
        Check('B', 'db', 'ai');
    end;

    [Test]
    procedure AllObjColumns_B_co_AllObj()
    begin
        Check('B', 'co', 'ao');
    end;

    [Test]
    procedure AllObjColumns_B_co_CaptionNames()
    begin
        Check('B', 'co', 'ac');
    end;

    [Test]
    procedure AllObjColumns_B_co_CaptionIds()
    begin
        Check('B', 'co', 'ai');
    end;

    [Test]
    procedure AllObjColumns_D_db_AllObj()
    begin
        Check('D', 'db', 'ao');
    end;

    [Test]
    procedure AllObjColumns_D_db_CaptionNames()
    begin
        Check('D', 'db', 'ac');
    end;

    [Test]
    procedure AllObjColumns_D_db_CaptionIds()
    begin
        Check('D', 'db', 'ai');
    end;

    [Test]
    procedure AllObjColumns_D_co_AllObj()
    begin
        Check('D', 'co', 'ao');
    end;

    [Test]
    procedure AllObjColumns_D_co_CaptionNames()
    begin
        Check('D', 'co', 'ac');
    end;

    [Test]
    procedure AllObjColumns_D_co_CaptionIds()
    begin
        Check('D', 'co', 'ai');
    end;

    // The test session's values, the same text the hub notes in install code, with the field Name (BC 29 and later) taken out and
    // observed on its own.
    local procedure WithoutName5(Value: Text): Text
    var
        Start: Integer;
        Rest: Text;
    begin
        Start := Value.IndexOf(';name5=');
        if Start = 0 then
            exit(Value);
        Rest := CopyStr(Value, Start + 1);
        if Rest.IndexOf(';') = 0 then
            exit(CopyStr(Value, 1, Start - 1));
        exit(CopyStr(Value, 1, Start - 1) + CopyStr(Rest, Rest.IndexOf(';')));
    end;

    local procedure SessionValues(var Observer: Codeunit "Probe Observer"; Target: Text)
    var
        Hub: Codeunit "INS AllObj Inst Hub";
        Labels: List of [Text];
        Ids: List of [Integer];
        RowName: Text;
        Id: Integer;
#if BC29PLUS
        Obj: Record AllObj;
        Cap: Record AllObjWithCaption;
#endif
    begin
        Hub.ColTargets(Labels, Ids);
        Id := Ids.Get(Labels.IndexOf(Target));
        foreach RowName in Hub.ColRows() do
            Observer.Observe(RowName, Shown(WithoutName5(Hub.ColDescribe(RowName, Id))));
#if BC29PLUS
        Obj.Get(Obj."Object Type"::Table, Id);
        Observer.Observe('AllObj Name', Obj.Name);
        Cap.Get(Cap."Object Type"::Table, Id);
        Observer.Observe('AllObjWithCaption Name', Cap.Name);
#endif
    end;

    [Test]
    procedure AllObjColumns_Session_A()
    var
        Observer: Codeunit "Probe Observer";
    begin
        SessionValues(Observer, 'A');
        Observer.Expect('ao0', 'name=INS AllObj Inst XA Row;ns=;pkg=pkg A;rt=pkg A;findfirst=Yes;count=1');
        Observer.Expect('ao1', 'name=INS AllObj Inst XA Row;ns=;pkg=pkg A;rt=pkg A;findfirst=Yes;count=1');
        Observer.Expect('ac0', 'name=INS AllObj Inst XA Row;caption=INS AllObj Inst XA Row;subtype=Normal;ns=');
        Observer.Expect('ac1', 'name=INS AllObj Inst XA Row;caption=INS AllObj Inst XA Row;subtype=Normal;ns=');
        Observer.Expect('ai0', 'pkg=pkg A;rt=pkg A;app=app A;findfirst=Yes;count=1');
        Observer.Expect('ai1', 'pkg=pkg A;rt=pkg A;app=app A;findfirst=Yes;count=1');
#if BC29PLUS
        Observer.Expect('AllObj Name', 'INS AllObj Inst XA Row');
        Observer.Expect('AllObjWithCaption Name', 'INS AllObj Inst XA Row');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure AllObjColumns_Session_B()
    var
        Observer: Codeunit "Probe Observer";
    begin
        SessionValues(Observer, 'B');
        Observer.Expect('ao0', 'name=INS AllObj Inst XB Row;ns=;pkg=pkg B;rt=pkg B;findfirst=Yes;count=1');
        Observer.Expect('ao1', 'name=INS AllObj Inst XB Row;ns=;pkg=pkg B;rt=pkg B;findfirst=Yes;count=1');
        Observer.Expect('ac0', 'name=INS AllObj Inst XB Row;caption=INS AllObj Inst XB Row;subtype=Normal;ns=');
        Observer.Expect('ac1', 'name=INS AllObj Inst XB Row;caption=INS AllObj Inst XB Row;subtype=Normal;ns=');
        Observer.Expect('ai0', 'pkg=pkg B;rt=pkg B;app=app B;findfirst=Yes;count=1');
        Observer.Expect('ai1', 'pkg=pkg B;rt=pkg B;app=app B;findfirst=Yes;count=1');
#if BC29PLUS
        Observer.Expect('AllObj Name', 'INS AllObj Inst XB Row');
        Observer.Expect('AllObjWithCaption Name', 'INS AllObj Inst XB Row');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure AllObjColumns_Session_D()
    var
        Observer: Codeunit "Probe Observer";
    begin
        SessionValues(Observer, 'D');
        Observer.Expect('ao0', 'name=INS AllObj Inst XD Row;ns=;pkg=pkg D;rt=pkg D;findfirst=Yes;count=1');
        Observer.Expect('ao1', 'name=INS AllObj Inst XD Row;ns=;pkg=pkg D;rt=pkg D;findfirst=Yes;count=1');
        Observer.Expect('ac0', 'name=INS AllObj Inst XD Row;caption=INS AllObj Inst XD Row;subtype=Normal;ns=');
        Observer.Expect('ac1', 'name=INS AllObj Inst XD Row;caption=INS AllObj Inst XD Row;subtype=Normal;ns=');
        Observer.Expect('ai0', 'pkg=pkg D;rt=pkg D;app=app D;findfirst=Yes;count=1');
        Observer.Expect('ai1', 'pkg=pkg D;rt=pkg D;app=app D;findfirst=Yes;count=1');
#if BC29PLUS
        Observer.Expect('AllObj Name', 'INS AllObj Inst XD Row');
        Observer.Expect('AllObjWithCaption Name', 'INS AllObj Inst XD Row');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure AllObjColumns_Session_Bns()
    var
        Observer: Codeunit "Probe Observer";
    begin
        SessionValues(Observer, 'Bns');
        Observer.Expect('ao0', 'name=INS AllObj Inst XB Ns Row;ns=ALLanguage.Probe.AllObjInstallB;pkg=pkg B;rt=pkg B;findfirst=Yes;count=1');
        Observer.Expect('ao1', 'name=INS AllObj Inst XB Ns Row;ns=ALLanguage.Probe.AllObjInstallB;pkg=pkg B;rt=pkg B;findfirst=Yes;count=1');
        Observer.Expect('ac0', 'name=INS AllObj Inst XB Ns Row;caption=INS AllObj Inst XB Ns Row;subtype=Normal;ns=ALLanguage.Probe.AllObjInstallB');
        Observer.Expect('ac1', 'name=INS AllObj Inst XB Ns Row;caption=INS AllObj Inst XB Ns Row;subtype=Normal;ns=ALLanguage.Probe.AllObjInstallB');
        Observer.Expect('ai0', 'pkg=pkg B;rt=pkg B;app=app B;findfirst=Yes;count=1');
        Observer.Expect('ai1', 'pkg=pkg B;rt=pkg B;app=app B;findfirst=Yes;count=1');
#if BC29PLUS
        Observer.Expect('AllObj Name', 'INS AllObj Inst XB Ns Row');
        Observer.Expect('AllObjWithCaption Name', 'INS AllObj Inst XB Ns Row');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure AllObjColumns_Session_Dns()
    var
        Observer: Codeunit "Probe Observer";
    begin
        SessionValues(Observer, 'Dns');
        Observer.Expect('ao0', 'name=INS AllObj Inst XD Ns Row;ns=ALLanguage.Probe.AllObjInstallD;pkg=pkg D;rt=pkg D;findfirst=Yes;count=1');
        Observer.Expect('ao1', 'name=INS AllObj Inst XD Ns Row;ns=ALLanguage.Probe.AllObjInstallD;pkg=pkg D;rt=pkg D;findfirst=Yes;count=1');
        Observer.Expect('ac0', 'name=INS AllObj Inst XD Ns Row;caption=INS AllObj Inst XD Ns Row;subtype=Normal;ns=ALLanguage.Probe.AllObjInstallD');
        Observer.Expect('ac1', 'name=INS AllObj Inst XD Ns Row;caption=INS AllObj Inst XD Ns Row;subtype=Normal;ns=ALLanguage.Probe.AllObjInstallD');
        Observer.Expect('ai0', 'pkg=pkg D;rt=pkg D;app=app D;findfirst=Yes;count=1');
        Observer.Expect('ai1', 'pkg=pkg D;rt=pkg D;app=app D;findfirst=Yes;count=1');
#if BC29PLUS
        Observer.Expect('AllObj Name', 'INS AllObj Inst XD Ns Row');
        Observer.Expect('AllObjWithCaption Name', 'INS AllObj Inst XD Ns Row');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure AllObjColumns_Session_AllObj()
    var
        Observer: Codeunit "Probe Observer";
    begin
        SessionValues(Observer, 'AllObj');
        Observer.Expect('ao0', 'name=AllObj;ns=System.Reflection;pkg=pkg platform;rt=empty;findfirst=Yes;count=1');
        Observer.Expect('ao1', 'name=AllObj;ns=System.Reflection;pkg=pkg platform;rt=empty;findfirst=Yes;count=1');
        Observer.Expect('ac0', 'name=AllObj;caption=AllObj;subtype=Normal;ns=System.Reflection');
        Observer.Expect('ac1', 'name=AllObj;caption=AllObj;subtype=Normal;ns=System.Reflection');
        Observer.Expect('ai0', 'pkg=pkg platform;rt=empty;app=empty;findfirst=Yes;count=1');
        Observer.Expect('ai1', 'pkg=pkg platform;rt=empty;app=empty;findfirst=Yes;count=1');
#if BC29PLUS
        Observer.Expect('AllObj Name', 'AllObj');
        Observer.Expect('AllObjWithCaption Name', 'AllObj');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure AllObjColumns_Session_Company()
    var
        Observer: Codeunit "Probe Observer";
    begin
        SessionValues(Observer, 'Company');
        Observer.Expect('ao0', 'name=Company;ns=System.Environment;pkg=pkg platform;rt=empty;findfirst=Yes;count=1');
        Observer.Expect('ao1', 'name=Company;ns=System.Environment;pkg=pkg platform;rt=empty;findfirst=Yes;count=1');
        Observer.Expect('ac0', 'name=Company;caption=Company;subtype=Normal;ns=System.Environment');
        Observer.Expect('ac1', 'name=Company;caption=Company;subtype=Normal;ns=System.Environment');
        Observer.Expect('ai0', 'pkg=pkg platform;rt=empty;app=empty;findfirst=Yes;count=1');
        Observer.Expect('ai1', 'pkg=pkg platform;rt=empty;app=empty;findfirst=Yes;count=1');
#if BC29PLUS
        Observer.Expect('AllObj Name', 'Company');
        Observer.Expect('AllObjWithCaption Name', 'Company');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure AllObjColumns_Session_Contact()
    var
        Observer: Codeunit "Probe Observer";
    begin
        SessionValues(Observer, 'Contact');
        Observer.Expect('ao0', 'name=Contact;ns=Microsoft.CRM.Contact;pkg=pkg Base;rt=other guid;findfirst=Yes;count=1');
        Observer.Expect('ao1', 'name=Contact;ns=Microsoft.CRM.Contact;pkg=pkg Base;rt=other guid;findfirst=Yes;count=1');
        Observer.Expect('ac0', 'name=Contact;caption=Contact;subtype=Normal;ns=Microsoft.CRM.Contact');
        Observer.Expect('ac1', 'name=Contact;caption=Contact;subtype=Normal;ns=Microsoft.CRM.Contact');
        Observer.Expect('ai0', 'pkg=pkg Base;rt=other guid;app=app Base;findfirst=Yes;count=1');
        Observer.Expect('ai1', 'pkg=pkg Base;rt=other guid;app=app Base;findfirst=Yes;count=1');
#if BC29PLUS
        Observer.Expect('AllObj Name', 'Contact');
        Observer.Expect('AllObjWithCaption Name', 'Contact');
#endif
        Observer.Verify();
    end;
    // al-runner issue 6924: the first note cu|App|Phase|Target; '<none>' when there is none. Differs is set when a later note of the tag
    // (the run of OnInstallAppPerCompany in another company) has another value.
    local procedure CuNote(App: Text; Phase: Text; Target: Text; var Differs: Boolean): Text
    var
        Row: Record "INS AllObj Inst Log";
        Value: Text;
        Found: Boolean;
    begin
        Row.SetCurrentKey(Seq);
        Row.SetRange(Tag, 'cu|' + App + '|' + Phase + '|' + Target);
        if Row.FindSet() then
            repeat
                if not Found then
                    Value := Row.Value
                else
                    if Row.Value <> Value then
                        Differs := true;
                Found := true;
            until Row.Next() = 0;
        if not Found then
            exit('<none>');
        exit(Value);
    end;

    // The lookup FlowFields "Object Caption" and "Object Name" of the Codeunit rows of AllObjWithCaption for the install codeunits of A, B
    // and D, as the install code of App noted them, against the test session's CalcFields of the same fields.
    local procedure CheckCu(App: Text; Phase: Text)
    var
        Observer: Codeunit "Probe Observer";
        Hub: Codeunit "INS AllObj Inst Hub";
        Labels: List of [Text];
        Ids: List of [Integer];
        I: Integer;
        Differs: Boolean;
    begin
        Observer.Observe('install notes', Format(FirstNote(App) > 0));
        Observer.Expect('install notes', 'Yes');
        Hub.CuTargets(Labels, Ids);
        for I := 1 to Labels.Count() do begin
            Observer.Observe(Labels.Get(I) + ' codeunit', CuNote(App, Phase, Labels.Get(I), Differs));
            if Visible(Labels.Get(I), App) then
                Observer.Expect(Labels.Get(I) + ' codeunit', Hub.CuDescribe(Ids.Get(I)))
            else
                Observer.Expect(Labels.Get(I) + ' codeunit', 'caption=;name=');
        end;
        Observer.Observe('a company differs', Format(Differs));
        Observer.Expect('a company differs', 'No');
        Observer.Verify();
    end;

    [Test]
    procedure AllObjColumns_A_db_Codeunit()
    begin
        CheckCu('A', 'db');
    end;

    [Test]
    procedure AllObjColumns_A_co_Codeunit()
    begin
        CheckCu('A', 'co');
    end;

    [Test]
    procedure AllObjColumns_B_db_Codeunit()
    begin
        CheckCu('B', 'db');
    end;

    [Test]
    procedure AllObjColumns_B_co_Codeunit()
    begin
        CheckCu('B', 'co');
    end;

    [Test]
    procedure AllObjColumns_D_db_Codeunit()
    begin
        CheckCu('D', 'db');
    end;

    [Test]
    procedure AllObjColumns_D_co_Codeunit()
    begin
        CheckCu('D', 'co');
    end;

    local procedure SessionCu(Target: Text): Text
    var
        Hub: Codeunit "INS AllObj Inst Hub";
        Labels: List of [Text];
        Ids: List of [Integer];
    begin
        Hub.CuTargets(Labels, Ids);
        exit(Hub.CuDescribe(Ids.Get(Labels.IndexOf(Target))));
    end;

    [Test]
    procedure AllObjColumns_Session_A_Codeunit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('codeunit', SessionCu('A'));
        Observer.Expect('codeunit', 'caption=INS AllObj Inst XA Install;name=INS AllObj Inst XA Install');
        Observer.Verify();
    end;

    [Test]
    procedure AllObjColumns_Session_B_Codeunit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('codeunit', SessionCu('B'));
        Observer.Expect('codeunit', 'caption=INS AllObj Inst XB Install;name=INS AllObj Inst XB Install');
        Observer.Verify();
    end;

    [Test]
    procedure AllObjColumns_Session_D_Codeunit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('codeunit', SessionCu('D'));
        Observer.Expect('codeunit', 'caption=INS AllObj Inst XD Install;name=INS AllObj Inst XD Install');
        Observer.Verify();
    end;
}
