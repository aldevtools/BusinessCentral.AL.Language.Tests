// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-inherentpermissions-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects of RisObjects.al; company 'LT RIS Co' (inserted when missing)
// Probe: al-runner issue 10589 (report properties). Measured in a standalone app on BC 28.5; the corpus CI legs run BC 27, 28 and 29.
// Facts:
//   - with TestPermissions = Disabled, a report with InherentPermissions = X, InherentEntitlements = X or both gives the same log
//     (triggers, rows, filters, loaded fields, read isolation, company, writes) as its twin without them for: a record or RecordRef
//     with SetLoadFields, ChangeCompany or ReadIsolation; CurrReport.ObjectId, also with a report extension; a start by another
//     report; a report variable that is a global, a var parameter or an array element; several Permissions grant texts; a SaveAs
//     whose result is not used.
// BC versions: 27 - 29

codeunit 62103 "LT RIS State Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure SetLoadFields_RunRecord()
    begin
        Observer.Observe('twin', RunRecord(Report::"LT RIS LN", 'SETLOADFIELDS'));
        Observer.Observe('InherentPermissions', RunRecord(Report::"LT RIS LX", 'SETLOADFIELDS'));
        Observer.Observe('InherentEntitlements', RunRecord(Report::"LT RIS LE", 'SETLOADFIELDS'));
        Observer.Observe('both', RunRecord(Report::"LT RIS LB", 'SETLOADFIELDS'));
        Observer.Expect('twin', 'init; pre; preitem []; row1 loaded=0 iso=Default other=0 txt=a; row2 loaded=1 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentPermissions', 'init; pre; preitem []; row1 loaded=0 iso=Default other=0 txt=a; row2 loaded=1 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentEntitlements', 'init; pre; preitem []; row1 loaded=0 iso=Default other=0 txt=a; row2 loaded=1 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('both', 'init; pre; preitem []; row1 loaded=0 iso=Default other=0 txt=a; row2 loaded=1 iso=Default other=0 txt=a; post; side=1');
        Observer.Verify();
    end;

    [Test]
    procedure SetLoadFields_ExecuteRecordRef()
    begin
        Observer.Observe('twin', ExecuteRecordRef(Report::"LT RIS LN", 'SETLOADFIELDS'));
        Observer.Observe('InherentPermissions', ExecuteRecordRef(Report::"LT RIS LX", 'SETLOADFIELDS'));
        Observer.Observe('InherentEntitlements', ExecuteRecordRef(Report::"LT RIS LE", 'SETLOADFIELDS'));
        Observer.Observe('both', ExecuteRecordRef(Report::"LT RIS LB", 'SETLOADFIELDS'));
        Observer.Expect('twin', 'init; pre; preitem []; row1 loaded=0 iso=Default other=0 txt=a; row2 loaded=1 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentPermissions', 'init; pre; preitem []; row1 loaded=0 iso=Default other=0 txt=a; row2 loaded=1 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentEntitlements', 'init; pre; preitem []; row1 loaded=0 iso=Default other=0 txt=a; row2 loaded=1 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('both', 'init; pre; preitem []; row1 loaded=0 iso=Default other=0 txt=a; row2 loaded=1 iso=Default other=0 txt=a; post; side=1');
        Observer.Verify();
    end;

    [Test]
    procedure SetLoadFields_SaveAsRecordRef()
    begin
        Observer.Observe('twin', SaveAsRecordRef(Report::"LT RIS MN", 'SETLOADFIELDS'));
        Observer.Observe('InherentPermissions', SaveAsRecordRef(Report::"LT RIS MX", 'SETLOADFIELDS'));
        Observer.Observe('InherentEntitlements', SaveAsRecordRef(Report::"LT RIS ME", 'SETLOADFIELDS'));
        Observer.Observe('both', SaveAsRecordRef(Report::"LT RIS MB", 'SETLOADFIELDS'));
        Observer.Expect('twin', 'saved=1 output=1 init; pre; preitem []; row1 loaded=0 iso=Default other=0 txt=a; row2 loaded=1 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentPermissions', 'saved=1 output=1 init; pre; preitem []; row1 loaded=0 iso=Default other=0 txt=a; row2 loaded=1 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentEntitlements', 'saved=1 output=1 init; pre; preitem []; row1 loaded=0 iso=Default other=0 txt=a; row2 loaded=1 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('both', 'saved=1 output=1 init; pre; preitem []; row1 loaded=0 iso=Default other=0 txt=a; row2 loaded=1 iso=Default other=0 txt=a; post; side=1');
        Observer.Verify();
    end;

    [Test]
    procedure ChangeCompany_RunRecord()
    begin
        Observer.Observe('twin', RunRecord(Report::"LT RIS PN", 'CHANGECOMPANY'));
        Observer.Observe('InherentPermissions', RunRecord(Report::"LT RIS PX", 'CHANGECOMPANY'));
        Observer.Observe('InherentEntitlements', RunRecord(Report::"LT RIS PE", 'CHANGECOMPANY'));
        Observer.Observe('both', RunRecord(Report::"LT RIS PB", 'CHANGECOMPANY'));
        Observer.Expect('twin', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentPermissions', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentEntitlements', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('both', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Verify();
    end;

    [Test]
    procedure ChangeCompany_ExecuteRecordRef()
    begin
        Observer.Observe('twin', ExecuteRecordRef(Report::"LT RIS PN", 'CHANGECOMPANY'));
        Observer.Observe('InherentPermissions', ExecuteRecordRef(Report::"LT RIS PX", 'CHANGECOMPANY'));
        Observer.Observe('InherentEntitlements', ExecuteRecordRef(Report::"LT RIS PE", 'CHANGECOMPANY'));
        Observer.Observe('both', ExecuteRecordRef(Report::"LT RIS PB", 'CHANGECOMPANY'));
        Observer.Expect('twin', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentPermissions', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentEntitlements', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('both', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Verify();
    end;

    [Test]
    procedure ChangeCompany_SaveAsRecordRef()
    begin
        Observer.Observe('twin', SaveAsRecordRef(Report::"LT RIS SN", 'CHANGECOMPANY'));
        Observer.Observe('InherentPermissions', SaveAsRecordRef(Report::"LT RIS SX", 'CHANGECOMPANY'));
        Observer.Observe('InherentEntitlements', SaveAsRecordRef(Report::"LT RIS SE", 'CHANGECOMPANY'));
        Observer.Observe('both', SaveAsRecordRef(Report::"LT RIS SB", 'CHANGECOMPANY'));
        Observer.Expect('twin', 'saved=1 output=1 init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentPermissions', 'saved=1 output=1 init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentEntitlements', 'saved=1 output=1 init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('both', 'saved=1 output=1 init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Verify();
    end;

    [Test]
    procedure ReadIsolation_RunRecord()
    begin
        Observer.Observe('twin', RunRecord(Report::"LT RIS PN", 'READISOLATION'));
        Observer.Observe('InherentPermissions', RunRecord(Report::"LT RIS PX", 'READISOLATION'));
        Observer.Observe('InherentEntitlements', RunRecord(Report::"LT RIS PE", 'READISOLATION'));
        Observer.Observe('both', RunRecord(Report::"LT RIS PB", 'READISOLATION'));
        Observer.Expect('twin', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentPermissions', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentEntitlements', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('both', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Verify();
    end;

    [Test]
    procedure ReadIsolation_ExecuteRecordRef()
    begin
        Observer.Observe('twin', ExecuteRecordRef(Report::"LT RIS PN", 'READISOLATION'));
        Observer.Observe('InherentPermissions', ExecuteRecordRef(Report::"LT RIS PX", 'READISOLATION'));
        Observer.Observe('InherentEntitlements', ExecuteRecordRef(Report::"LT RIS PE", 'READISOLATION'));
        Observer.Observe('both', ExecuteRecordRef(Report::"LT RIS PB", 'READISOLATION'));
        Observer.Expect('twin', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentPermissions', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentEntitlements', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('both', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Verify();
    end;

    [Test]
    procedure ReadIsolation_SaveAsRecordRef()
    begin
        Observer.Observe('twin', SaveAsRecordRef(Report::"LT RIS SN", 'READISOLATION'));
        Observer.Observe('InherentPermissions', SaveAsRecordRef(Report::"LT RIS SX", 'READISOLATION'));
        Observer.Observe('InherentEntitlements', SaveAsRecordRef(Report::"LT RIS SE", 'READISOLATION'));
        Observer.Observe('both', SaveAsRecordRef(Report::"LT RIS SB", 'READISOLATION'));
        Observer.Expect('twin', 'saved=1 output=1 init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentPermissions', 'saved=1 output=1 init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentEntitlements', 'saved=1 output=1 init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('both', 'saved=1 output=1 init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Verify();
    end;

    local procedure RunRecord(ReportId: Integer; State: Text): Text
    var
        Row: Record "LT RIS Row";
    begin
        Seed();
        case State of
            'SETLOADFIELDS':
                Row.SetLoadFields(Id);
            'CHANGECOMPANY':
                Row.ChangeCompany(OtherCompany());
            'READISOLATION':
                Row.ReadIsolation := IsolationLevel::UpdLock;
        end;
        Report.Run(ReportId, false, false, Row);
        exit(Done());
    end;

    local procedure SetState(var Reference: RecordRef; State: Text)
    begin
        Reference.Open(Database::"LT RIS Row");
        case State of
            'SETLOADFIELDS':
                Reference.SetLoadFields(1);
            'CHANGECOMPANY':
                Reference.ChangeCompany(OtherCompany());
            'READISOLATION':
                Reference.ReadIsolation := IsolationLevel::UpdLock;
        end;
    end;

    local procedure ExecuteRecordRef(ReportId: Integer; State: Text): Text
    var
        Reference: RecordRef;
    begin
        Seed();
        SetState(Reference, State);
        Report.Execute(ReportId, '', Reference);
        exit(Done());
    end;

    local procedure SaveAsRecordRef(ReportId: Integer; State: Text): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Reference: RecordRef;
        OutS: OutStream;
        Saved: Boolean;
    begin
        Seed();
        SetState(Reference, State);
        TempBlob.CreateOutStream(OutS);
        Saved := Report.SaveAs(ReportId, '', ReportFormat::Xml, OutS, Reference);
        exit('saved=' + Format(Saved, 0, 2) + ' output=' + Format(TempBlob.HasValue(), 0, 2) + ' ' + Done());
    end;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT RIS Log";

    local procedure Seed()
    var
        Company: Record Company;
        Row: Record "LT RIS Row";
        Other: Record "LT RIS Row";
        Side: Record "LT RIS Side";
        i: Integer;
    begin
        if not Company.Get(OtherCompany()) then begin
            Company.Init();
            Company.Name := OtherCompany();
            Company.Insert();
        end;
        Other.ChangeCompany(OtherCompany());
        Other.DeleteAll();
        Other.Id := 3;
        Other.Txt := 'c';
        Other.Insert();
        Row.DeleteAll();
        Side.DeleteAll();
        for i := 1 to 2 do begin
            Row.Init();
            Row.Id := i;
            Row.Txt := 'a';
            Row.Insert();
        end;
        Commit();
        ClearLastError();
        Log.Take();
        if BindSubscription(Log) then;
    end;

    local procedure OtherCompany(): Text[30]
    begin
        exit('LT RIS Co');
    end;

    local procedure Done(): Text
    var
        Side: Record "LT RIS Side";
    begin
        UnbindSubscription(Log);
        exit(Log.Take() + 'side=' + Format(Side.Count()));
    end;
}

codeunit 62104 "LT RIS Start Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ObjectId_Run()
    begin
        Observer.Observe('twin', RunStatic(Report::"LT RIS ON"));
        Observer.Observe('InherentPermissions', RunStatic(Report::"LT RIS OX"));
        Observer.Observe('InherentEntitlements', RunStatic(Report::"LT RIS OE"));
        Observer.Observe('both', RunStatic(Report::"LT RIS OB"));
        Observer.Expect('twin', 'init; pre; oid Report # / Report LT RIS Object; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentPermissions', 'init; pre; oid Report # / Report LT RIS Object; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentEntitlements', 'init; pre; oid Report # / Report LT RIS Object; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('both', 'init; pre; oid Report # / Report LT RIS Object; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Verify();
    end;

    [Test]
    procedure ObjectId_Variable()
    begin
        Observer.Observe('twin', OVariableN());
        Observer.Observe('InherentPermissions', OVariableX());
        Observer.Observe('InherentEntitlements', OVariableE());
        Observer.Observe('both', OVariableB());
        Observer.Expect('twin', 'init; pre; oid Report # / Report LT RIS Object; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentPermissions', 'init; pre; oid Report # / Report LT RIS Object; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentEntitlements', 'init; pre; oid Report # / Report LT RIS Object; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('both', 'init; pre; oid Report # / Report LT RIS Object; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Verify();
    end;

    [Test]
    procedure ObjectIdWithExtension_Run()
    begin
        Observer.Observe('twin', RunStatic(Report::"LT RIS QN"));
        Observer.Observe('InherentPermissions', RunStatic(Report::"LT RIS QX"));
        Observer.Observe('InherentEntitlements', RunStatic(Report::"LT RIS QE"));
        Observer.Observe('both', RunStatic(Report::"LT RIS QB"));
        Observer.Expect('twin', 'init; pre; oid Report # / Report LT RIS Object; ext oid Report # / Report LT RIS Object; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentPermissions', 'init; pre; oid Report # / Report LT RIS Object; ext oid Report # / Report LT RIS Object; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentEntitlements', 'init; pre; oid Report # / Report LT RIS Object; ext oid Report # / Report LT RIS Object; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('both', 'init; pre; oid Report # / Report LT RIS Object; ext oid Report # / Report LT RIS Object; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Verify();
    end;

    [Test]
    procedure ObjectIdWithExtension_Variable()
    begin
        Observer.Observe('twin', QVariableN());
        Observer.Observe('InherentPermissions', QVariableX());
        Observer.Observe('InherentEntitlements', QVariableE());
        Observer.Observe('both', QVariableB());
        Observer.Expect('twin', 'init; pre; oid Report # / Report LT RIS Object; ext oid Report # / Report LT RIS Object; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentPermissions', 'init; pre; oid Report # / Report LT RIS Object; ext oid Report # / Report LT RIS Object; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentEntitlements', 'init; pre; oid Report # / Report LT RIS Object; ext oid Report # / Report LT RIS Object; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('both', 'init; pre; oid Report # / Report LT RIS Object; ext oid Report # / Report LT RIS Object; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Verify();
    end;

    [Test]
    procedure StartedByReport_Run()
    begin
        Observer.Observe('twin', ByReport(Report::"LT RIS PN", 'RUN'));
        Observer.Observe('InherentPermissions', ByReport(Report::"LT RIS PX", 'RUN'));
        Observer.Observe('InherentEntitlements', ByReport(Report::"LT RIS PE", 'RUN'));
        Observer.Observe('both', ByReport(Report::"LT RIS PB", 'RUN'));
        Observer.Expect('twin', 'starter; init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; back; side=1');
        Observer.Expect('InherentPermissions', 'starter; init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; back; side=1');
        Observer.Expect('InherentEntitlements', 'starter; init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; back; side=1');
        Observer.Expect('both', 'starter; init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; back; side=1');
        Observer.Verify();
    end;

    [Test]
    procedure StartedByReport_Modal()
    begin
        Observer.Observe('twin', ByReport(Report::"LT RIS PN", 'MODAL'));
        Observer.Observe('InherentPermissions', ByReport(Report::"LT RIS PX", 'MODAL'));
        Observer.Observe('InherentEntitlements', ByReport(Report::"LT RIS PE", 'MODAL'));
        Observer.Observe('both', ByReport(Report::"LT RIS PB", 'MODAL'));
        Observer.Expect('twin', 'starter; init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; back; side=1');
        Observer.Expect('InherentPermissions', 'starter; init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; back; side=1');
        Observer.Expect('InherentEntitlements', 'starter; init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; back; side=1');
        Observer.Expect('both', 'starter; init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; back; side=1');
        Observer.Verify();
    end;

    [Test]
    procedure StartedByReport_Execute()
    begin
        Observer.Observe('twin', ByReport(Report::"LT RIS PN", 'EXECUTE'));
        Observer.Observe('InherentPermissions', ByReport(Report::"LT RIS PX", 'EXECUTE'));
        Observer.Observe('InherentEntitlements', ByReport(Report::"LT RIS PE", 'EXECUTE'));
        Observer.Observe('both', ByReport(Report::"LT RIS PB", 'EXECUTE'));
        Observer.Expect('twin', 'starter; init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; back; side=1');
        Observer.Expect('InherentPermissions', 'starter; init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; back; side=1');
        Observer.Expect('InherentEntitlements', 'starter; init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; back; side=1');
        Observer.Expect('both', 'starter; init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; back; side=1');
        Observer.Verify();
    end;

    [Test]
    procedure StartedByReport_Saveas()
    begin
        Observer.Observe('twin', ByReport(Report::"LT RIS SN", 'SAVEAS'));
        Observer.Observe('InherentPermissions', ByReport(Report::"LT RIS SX", 'SAVEAS'));
        Observer.Observe('InherentEntitlements', ByReport(Report::"LT RIS SE", 'SAVEAS'));
        Observer.Observe('both', ByReport(Report::"LT RIS SB", 'SAVEAS'));
        Observer.Expect('twin', 'starter; init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; saved=1 output=1; back; side=1');
        Observer.Expect('InherentPermissions', 'starter; init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; saved=1 output=1; back; side=1');
        Observer.Expect('InherentEntitlements', 'starter; init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; saved=1 output=1; back; side=1');
        Observer.Expect('both', 'starter; init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; saved=1 output=1; back; side=1');
        Observer.Verify();
    end;

    local procedure RunStatic(ReportId: Integer): Text
    begin
        Seed();
        Report.Run(ReportId, false);
        exit(Done());
    end;

    local procedure ByReport(Target: Integer; Form: Text): Text
    var
        Starter: Report "LT RIS Starter";
    begin
        Seed();
        Starter.Set(Target, Form);
        Starter.Run();
        exit(Done());
    end;

    local procedure OVariableN(): Text
    var
        Target: Report "LT RIS ON";
    begin
        Seed();
        Target.Run();
        exit(Done());
    end;

    local procedure OVariableX(): Text
    var
        Target: Report "LT RIS OX";
    begin
        Seed();
        Target.Run();
        exit(Done());
    end;

    local procedure OVariableE(): Text
    var
        Target: Report "LT RIS OE";
    begin
        Seed();
        Target.Run();
        exit(Done());
    end;

    local procedure OVariableB(): Text
    var
        Target: Report "LT RIS OB";
    begin
        Seed();
        Target.Run();
        exit(Done());
    end;

    local procedure QVariableN(): Text
    var
        Target: Report "LT RIS QN";
    begin
        Seed();
        Target.Run();
        exit(Done());
    end;

    local procedure QVariableX(): Text
    var
        Target: Report "LT RIS QX";
    begin
        Seed();
        Target.Run();
        exit(Done());
    end;

    local procedure QVariableE(): Text
    var
        Target: Report "LT RIS QE";
    begin
        Seed();
        Target.Run();
        exit(Done());
    end;

    local procedure QVariableB(): Text
    var
        Target: Report "LT RIS QB";
    begin
        Seed();
        Target.Run();
        exit(Done());
    end;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT RIS Log";

    local procedure Seed()
    var
        Company: Record Company;
        Row: Record "LT RIS Row";
        Other: Record "LT RIS Row";
        Side: Record "LT RIS Side";
        i: Integer;
    begin
        if not Company.Get(OtherCompany()) then begin
            Company.Init();
            Company.Name := OtherCompany();
            Company.Insert();
        end;
        Other.ChangeCompany(OtherCompany());
        Other.DeleteAll();
        Other.Id := 3;
        Other.Txt := 'c';
        Other.Insert();
        Row.DeleteAll();
        Side.DeleteAll();
        for i := 1 to 2 do begin
            Row.Init();
            Row.Id := i;
            Row.Txt := 'a';
            Row.Insert();
        end;
        Commit();
        ClearLastError();
        Log.Take();
        if BindSubscription(Log) then;
    end;

    local procedure OtherCompany(): Text[30]
    begin
        exit('LT RIS Co');
    end;

    local procedure Done(): Text
    var
        Side: Record "LT RIS Side";
    begin
        UnbindSubscription(Log);
        exit(Log.Take() + 'side=' + Format(Side.Count()));
    end;
}

codeunit 62105 "LT RIS Receiver Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Global_Run()
    begin
        Observer.Observe('twin', GlobalRunN());
        Observer.Observe('InherentPermissions', GlobalRunX());
        Observer.Observe('InherentEntitlements', GlobalRunE());
        Observer.Observe('both', GlobalRunB());
        Observer.Expect('twin', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentPermissions', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentEntitlements', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('both', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Verify();
    end;

    [Test]
    procedure Global_RunModal()
    begin
        Observer.Observe('twin', GlobalRunModalN());
        Observer.Observe('InherentPermissions', GlobalRunModalX());
        Observer.Observe('InherentEntitlements', GlobalRunModalE());
        Observer.Observe('both', GlobalRunModalB());
        Observer.Expect('twin', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentPermissions', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentEntitlements', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('both', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Verify();
    end;

    [Test]
    procedure Global_SetTableViewRun()
    begin
        Observer.Observe('twin', GlobalSetTableViewRunN());
        Observer.Observe('InherentPermissions', GlobalSetTableViewRunX());
        Observer.Observe('InherentEntitlements', GlobalSetTableViewRunE());
        Observer.Observe('both', GlobalSetTableViewRunB());
        Observer.Expect('twin', 'init; pre; preitem [Id: 2]; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentPermissions', 'init; pre; preitem [Id: 2]; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentEntitlements', 'init; pre; preitem [Id: 2]; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('both', 'init; pre; preitem [Id: 2]; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Verify();
    end;

    [Test]
    procedure Global_Execute()
    begin
        Observer.Observe('twin', GlobalExecuteN());
        Observer.Observe('InherentPermissions', GlobalExecuteX());
        Observer.Observe('InherentEntitlements', GlobalExecuteE());
        Observer.Observe('both', GlobalExecuteB());
        Observer.Expect('twin', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentPermissions', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentEntitlements', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('both', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Verify();
    end;

    [Test]
    procedure Global_SaveAs()
    begin
        Observer.Observe('twin', GlobalSaveAsN());
        Observer.Observe('InherentPermissions', GlobalSaveAsX());
        Observer.Observe('InherentEntitlements', GlobalSaveAsE());
        Observer.Observe('both', GlobalSaveAsB());
        Observer.Expect('twin', 'saved=1 output=1 init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentPermissions', 'saved=1 output=1 init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentEntitlements', 'saved=1 output=1 init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('both', 'saved=1 output=1 init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Verify();
    end;

    [Test]
    procedure VarParameter_Run()
    begin
        Observer.Observe('twin', VarParameterRunN());
        Observer.Observe('InherentPermissions', VarParameterRunX());
        Observer.Observe('InherentEntitlements', VarParameterRunE());
        Observer.Observe('both', VarParameterRunB());
        Observer.Expect('twin', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentPermissions', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentEntitlements', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('both', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Verify();
    end;

    [Test]
    procedure VarParameter_RunModal()
    begin
        Observer.Observe('twin', VarParameterRunModalN());
        Observer.Observe('InherentPermissions', VarParameterRunModalX());
        Observer.Observe('InherentEntitlements', VarParameterRunModalE());
        Observer.Observe('both', VarParameterRunModalB());
        Observer.Expect('twin', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentPermissions', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentEntitlements', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('both', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Verify();
    end;

    [Test]
    procedure VarParameter_SetTableViewRun()
    begin
        Observer.Observe('twin', VarParameterSetTableViewRunN());
        Observer.Observe('InherentPermissions', VarParameterSetTableViewRunX());
        Observer.Observe('InherentEntitlements', VarParameterSetTableViewRunE());
        Observer.Observe('both', VarParameterSetTableViewRunB());
        Observer.Expect('twin', 'init; pre; preitem [Id: 2]; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentPermissions', 'init; pre; preitem [Id: 2]; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentEntitlements', 'init; pre; preitem [Id: 2]; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('both', 'init; pre; preitem [Id: 2]; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Verify();
    end;

    [Test]
    procedure VarParameter_Execute()
    begin
        Observer.Observe('twin', VarParameterExecuteN());
        Observer.Observe('InherentPermissions', VarParameterExecuteX());
        Observer.Observe('InherentEntitlements', VarParameterExecuteE());
        Observer.Observe('both', VarParameterExecuteB());
        Observer.Expect('twin', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentPermissions', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentEntitlements', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('both', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Verify();
    end;

    [Test]
    procedure VarParameter_SaveAs()
    begin
        Observer.Observe('twin', VarParameterSaveAsN());
        Observer.Observe('InherentPermissions', VarParameterSaveAsX());
        Observer.Observe('InherentEntitlements', VarParameterSaveAsE());
        Observer.Observe('both', VarParameterSaveAsB());
        Observer.Expect('twin', 'saved=1 output=1 init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentPermissions', 'saved=1 output=1 init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentEntitlements', 'saved=1 output=1 init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('both', 'saved=1 output=1 init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayElement_Run()
    begin
        Observer.Observe('twin', ArrayElementRunN());
        Observer.Observe('InherentPermissions', ArrayElementRunX());
        Observer.Observe('InherentEntitlements', ArrayElementRunE());
        Observer.Observe('both', ArrayElementRunB());
        Observer.Expect('twin', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentPermissions', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentEntitlements', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('both', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayElement_RunModal()
    begin
        Observer.Observe('twin', ArrayElementRunModalN());
        Observer.Observe('InherentPermissions', ArrayElementRunModalX());
        Observer.Observe('InherentEntitlements', ArrayElementRunModalE());
        Observer.Observe('both', ArrayElementRunModalB());
        Observer.Expect('twin', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentPermissions', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentEntitlements', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('both', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayElement_SetTableViewRun()
    begin
        Observer.Observe('twin', ArrayElementSetTableViewRunN());
        Observer.Observe('InherentPermissions', ArrayElementSetTableViewRunX());
        Observer.Observe('InherentEntitlements', ArrayElementSetTableViewRunE());
        Observer.Observe('both', ArrayElementSetTableViewRunB());
        Observer.Expect('twin', 'init; pre; preitem [Id: 2]; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentPermissions', 'init; pre; preitem [Id: 2]; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentEntitlements', 'init; pre; preitem [Id: 2]; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('both', 'init; pre; preitem [Id: 2]; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayElement_Execute()
    begin
        Observer.Observe('twin', ArrayElementExecuteN());
        Observer.Observe('InherentPermissions', ArrayElementExecuteX());
        Observer.Observe('InherentEntitlements', ArrayElementExecuteE());
        Observer.Observe('both', ArrayElementExecuteB());
        Observer.Expect('twin', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentPermissions', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentEntitlements', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('both', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayElement_SaveAs()
    begin
        Observer.Observe('twin', ArrayElementSaveAsN());
        Observer.Observe('InherentPermissions', ArrayElementSaveAsX());
        Observer.Observe('InherentEntitlements', ArrayElementSaveAsE());
        Observer.Observe('both', ArrayElementSaveAsB());
        Observer.Expect('twin', 'saved=1 output=1 init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentPermissions', 'saved=1 output=1 init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentEntitlements', 'saved=1 output=1 init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('both', 'saved=1 output=1 init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Verify();
    end;

    local procedure GlobalRunN(): Text
    begin
        Seed();
        Clear(GlobalPN);
        GlobalPN.Run();
        exit(Done());
    end;

    local procedure GlobalRunX(): Text
    begin
        Seed();
        Clear(GlobalPX);
        GlobalPX.Run();
        exit(Done());
    end;

    local procedure GlobalRunE(): Text
    begin
        Seed();
        Clear(GlobalPE);
        GlobalPE.Run();
        exit(Done());
    end;

    local procedure GlobalRunB(): Text
    begin
        Seed();
        Clear(GlobalPB);
        GlobalPB.Run();
        exit(Done());
    end;

    local procedure GlobalRunModalN(): Text
    begin
        Seed();
        Clear(GlobalPN);
        GlobalPN.RunModal();
        exit(Done());
    end;

    local procedure GlobalRunModalX(): Text
    begin
        Seed();
        Clear(GlobalPX);
        GlobalPX.RunModal();
        exit(Done());
    end;

    local procedure GlobalRunModalE(): Text
    begin
        Seed();
        Clear(GlobalPE);
        GlobalPE.RunModal();
        exit(Done());
    end;

    local procedure GlobalRunModalB(): Text
    begin
        Seed();
        Clear(GlobalPB);
        GlobalPB.RunModal();
        exit(Done());
    end;

    local procedure GlobalSetTableViewRunN(): Text
    var
        Row: Record "LT RIS Row";
    begin
        Seed();
        Clear(GlobalPN);
        Row.SetRange(Id, 2);
        GlobalPN.SetTableView(Row);
        GlobalPN.Run();
        exit(Done());
    end;

    local procedure GlobalSetTableViewRunX(): Text
    var
        Row: Record "LT RIS Row";
    begin
        Seed();
        Clear(GlobalPX);
        Row.SetRange(Id, 2);
        GlobalPX.SetTableView(Row);
        GlobalPX.Run();
        exit(Done());
    end;

    local procedure GlobalSetTableViewRunE(): Text
    var
        Row: Record "LT RIS Row";
    begin
        Seed();
        Clear(GlobalPE);
        Row.SetRange(Id, 2);
        GlobalPE.SetTableView(Row);
        GlobalPE.Run();
        exit(Done());
    end;

    local procedure GlobalSetTableViewRunB(): Text
    var
        Row: Record "LT RIS Row";
    begin
        Seed();
        Clear(GlobalPB);
        Row.SetRange(Id, 2);
        GlobalPB.SetTableView(Row);
        GlobalPB.Run();
        exit(Done());
    end;

    local procedure GlobalExecuteN(): Text
    begin
        Seed();
        Clear(GlobalPN);
        GlobalPN.Execute('');
        exit(Done());
    end;

    local procedure GlobalExecuteX(): Text
    begin
        Seed();
        Clear(GlobalPX);
        GlobalPX.Execute('');
        exit(Done());
    end;

    local procedure GlobalExecuteE(): Text
    begin
        Seed();
        Clear(GlobalPE);
        GlobalPE.Execute('');
        exit(Done());
    end;

    local procedure GlobalExecuteB(): Text
    begin
        Seed();
        Clear(GlobalPB);
        GlobalPB.Execute('');
        exit(Done());
    end;

    local procedure GlobalSaveAsN(): Text
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Saved: Boolean;
        Note: Text;
    begin
        Seed();
        Clear(GlobalSN);
        TempBlob.CreateOutStream(OutS);
        Saved := GlobalSN.SaveAs('', ReportFormat::Xml, OutS);
        Note := 'saved=' + Format(Saved, 0, 2) + ' output=' + Format(TempBlob.HasValue(), 0, 2) + ' ';
        exit(Note + Done());
    end;

    local procedure GlobalSaveAsX(): Text
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Saved: Boolean;
        Note: Text;
    begin
        Seed();
        Clear(GlobalSX);
        TempBlob.CreateOutStream(OutS);
        Saved := GlobalSX.SaveAs('', ReportFormat::Xml, OutS);
        Note := 'saved=' + Format(Saved, 0, 2) + ' output=' + Format(TempBlob.HasValue(), 0, 2) + ' ';
        exit(Note + Done());
    end;

    local procedure GlobalSaveAsE(): Text
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Saved: Boolean;
        Note: Text;
    begin
        Seed();
        Clear(GlobalSE);
        TempBlob.CreateOutStream(OutS);
        Saved := GlobalSE.SaveAs('', ReportFormat::Xml, OutS);
        Note := 'saved=' + Format(Saved, 0, 2) + ' output=' + Format(TempBlob.HasValue(), 0, 2) + ' ';
        exit(Note + Done());
    end;

    local procedure GlobalSaveAsB(): Text
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Saved: Boolean;
        Note: Text;
    begin
        Seed();
        Clear(GlobalSB);
        TempBlob.CreateOutStream(OutS);
        Saved := GlobalSB.SaveAs('', ReportFormat::Xml, OutS);
        Note := 'saved=' + Format(Saved, 0, 2) + ' output=' + Format(TempBlob.HasValue(), 0, 2) + ' ';
        exit(Note + Done());
    end;

    local procedure VarParameterRunN(): Text
    var
        Target: Report "LT RIS PN";
    begin
        exit(VarParameterRunNOf(Target));
    end;

    local procedure VarParameterRunNOf(var Target: Report "LT RIS PN"): Text
    begin
        Seed();
        Target.Run();
        exit(Done());
    end;

    local procedure VarParameterRunX(): Text
    var
        Target: Report "LT RIS PX";
    begin
        exit(VarParameterRunXOf(Target));
    end;

    local procedure VarParameterRunXOf(var Target: Report "LT RIS PX"): Text
    begin
        Seed();
        Target.Run();
        exit(Done());
    end;

    local procedure VarParameterRunE(): Text
    var
        Target: Report "LT RIS PE";
    begin
        exit(VarParameterRunEOf(Target));
    end;

    local procedure VarParameterRunEOf(var Target: Report "LT RIS PE"): Text
    begin
        Seed();
        Target.Run();
        exit(Done());
    end;

    local procedure VarParameterRunB(): Text
    var
        Target: Report "LT RIS PB";
    begin
        exit(VarParameterRunBOf(Target));
    end;

    local procedure VarParameterRunBOf(var Target: Report "LT RIS PB"): Text
    begin
        Seed();
        Target.Run();
        exit(Done());
    end;

    local procedure VarParameterRunModalN(): Text
    var
        Target: Report "LT RIS PN";
    begin
        exit(VarParameterRunModalNOf(Target));
    end;

    local procedure VarParameterRunModalNOf(var Target: Report "LT RIS PN"): Text
    begin
        Seed();
        Target.RunModal();
        exit(Done());
    end;

    local procedure VarParameterRunModalX(): Text
    var
        Target: Report "LT RIS PX";
    begin
        exit(VarParameterRunModalXOf(Target));
    end;

    local procedure VarParameterRunModalXOf(var Target: Report "LT RIS PX"): Text
    begin
        Seed();
        Target.RunModal();
        exit(Done());
    end;

    local procedure VarParameterRunModalE(): Text
    var
        Target: Report "LT RIS PE";
    begin
        exit(VarParameterRunModalEOf(Target));
    end;

    local procedure VarParameterRunModalEOf(var Target: Report "LT RIS PE"): Text
    begin
        Seed();
        Target.RunModal();
        exit(Done());
    end;

    local procedure VarParameterRunModalB(): Text
    var
        Target: Report "LT RIS PB";
    begin
        exit(VarParameterRunModalBOf(Target));
    end;

    local procedure VarParameterRunModalBOf(var Target: Report "LT RIS PB"): Text
    begin
        Seed();
        Target.RunModal();
        exit(Done());
    end;

    local procedure VarParameterSetTableViewRunN(): Text
    var
        Target: Report "LT RIS PN";
    begin
        exit(VarParameterSetTableViewRunNOf(Target));
    end;

    local procedure VarParameterSetTableViewRunNOf(var Target: Report "LT RIS PN"): Text
    var
        Row: Record "LT RIS Row";
    begin
        Seed();
        Row.SetRange(Id, 2);
        Target.SetTableView(Row);
        Target.Run();
        exit(Done());
    end;

    local procedure VarParameterSetTableViewRunX(): Text
    var
        Target: Report "LT RIS PX";
    begin
        exit(VarParameterSetTableViewRunXOf(Target));
    end;

    local procedure VarParameterSetTableViewRunXOf(var Target: Report "LT RIS PX"): Text
    var
        Row: Record "LT RIS Row";
    begin
        Seed();
        Row.SetRange(Id, 2);
        Target.SetTableView(Row);
        Target.Run();
        exit(Done());
    end;

    local procedure VarParameterSetTableViewRunE(): Text
    var
        Target: Report "LT RIS PE";
    begin
        exit(VarParameterSetTableViewRunEOf(Target));
    end;

    local procedure VarParameterSetTableViewRunEOf(var Target: Report "LT RIS PE"): Text
    var
        Row: Record "LT RIS Row";
    begin
        Seed();
        Row.SetRange(Id, 2);
        Target.SetTableView(Row);
        Target.Run();
        exit(Done());
    end;

    local procedure VarParameterSetTableViewRunB(): Text
    var
        Target: Report "LT RIS PB";
    begin
        exit(VarParameterSetTableViewRunBOf(Target));
    end;

    local procedure VarParameterSetTableViewRunBOf(var Target: Report "LT RIS PB"): Text
    var
        Row: Record "LT RIS Row";
    begin
        Seed();
        Row.SetRange(Id, 2);
        Target.SetTableView(Row);
        Target.Run();
        exit(Done());
    end;

    local procedure VarParameterExecuteN(): Text
    var
        Target: Report "LT RIS PN";
    begin
        exit(VarParameterExecuteNOf(Target));
    end;

    local procedure VarParameterExecuteNOf(var Target: Report "LT RIS PN"): Text
    begin
        Seed();
        Target.Execute('');
        exit(Done());
    end;

    local procedure VarParameterExecuteX(): Text
    var
        Target: Report "LT RIS PX";
    begin
        exit(VarParameterExecuteXOf(Target));
    end;

    local procedure VarParameterExecuteXOf(var Target: Report "LT RIS PX"): Text
    begin
        Seed();
        Target.Execute('');
        exit(Done());
    end;

    local procedure VarParameterExecuteE(): Text
    var
        Target: Report "LT RIS PE";
    begin
        exit(VarParameterExecuteEOf(Target));
    end;

    local procedure VarParameterExecuteEOf(var Target: Report "LT RIS PE"): Text
    begin
        Seed();
        Target.Execute('');
        exit(Done());
    end;

    local procedure VarParameterExecuteB(): Text
    var
        Target: Report "LT RIS PB";
    begin
        exit(VarParameterExecuteBOf(Target));
    end;

    local procedure VarParameterExecuteBOf(var Target: Report "LT RIS PB"): Text
    begin
        Seed();
        Target.Execute('');
        exit(Done());
    end;

    local procedure VarParameterSaveAsN(): Text
    var
        Target: Report "LT RIS SN";
    begin
        exit(VarParameterSaveAsNOf(Target));
    end;

    local procedure VarParameterSaveAsNOf(var Target: Report "LT RIS SN"): Text
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Saved: Boolean;
        Note: Text;
    begin
        Seed();
        TempBlob.CreateOutStream(OutS);
        Saved := Target.SaveAs('', ReportFormat::Xml, OutS);
        Note := 'saved=' + Format(Saved, 0, 2) + ' output=' + Format(TempBlob.HasValue(), 0, 2) + ' ';
        exit(Note + Done());
    end;

    local procedure VarParameterSaveAsX(): Text
    var
        Target: Report "LT RIS SX";
    begin
        exit(VarParameterSaveAsXOf(Target));
    end;

    local procedure VarParameterSaveAsXOf(var Target: Report "LT RIS SX"): Text
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Saved: Boolean;
        Note: Text;
    begin
        Seed();
        TempBlob.CreateOutStream(OutS);
        Saved := Target.SaveAs('', ReportFormat::Xml, OutS);
        Note := 'saved=' + Format(Saved, 0, 2) + ' output=' + Format(TempBlob.HasValue(), 0, 2) + ' ';
        exit(Note + Done());
    end;

    local procedure VarParameterSaveAsE(): Text
    var
        Target: Report "LT RIS SE";
    begin
        exit(VarParameterSaveAsEOf(Target));
    end;

    local procedure VarParameterSaveAsEOf(var Target: Report "LT RIS SE"): Text
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Saved: Boolean;
        Note: Text;
    begin
        Seed();
        TempBlob.CreateOutStream(OutS);
        Saved := Target.SaveAs('', ReportFormat::Xml, OutS);
        Note := 'saved=' + Format(Saved, 0, 2) + ' output=' + Format(TempBlob.HasValue(), 0, 2) + ' ';
        exit(Note + Done());
    end;

    local procedure VarParameterSaveAsB(): Text
    var
        Target: Report "LT RIS SB";
    begin
        exit(VarParameterSaveAsBOf(Target));
    end;

    local procedure VarParameterSaveAsBOf(var Target: Report "LT RIS SB"): Text
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Saved: Boolean;
        Note: Text;
    begin
        Seed();
        TempBlob.CreateOutStream(OutS);
        Saved := Target.SaveAs('', ReportFormat::Xml, OutS);
        Note := 'saved=' + Format(Saved, 0, 2) + ' output=' + Format(TempBlob.HasValue(), 0, 2) + ' ';
        exit(Note + Done());
    end;

    local procedure ArrayElementRunN(): Text
    var
        Targets: array[2] of Report "LT RIS PN";
    begin
        Seed();
        Targets[2].Run();
        exit(Done());
    end;

    local procedure ArrayElementRunX(): Text
    var
        Targets: array[2] of Report "LT RIS PX";
    begin
        Seed();
        Targets[2].Run();
        exit(Done());
    end;

    local procedure ArrayElementRunE(): Text
    var
        Targets: array[2] of Report "LT RIS PE";
    begin
        Seed();
        Targets[2].Run();
        exit(Done());
    end;

    local procedure ArrayElementRunB(): Text
    var
        Targets: array[2] of Report "LT RIS PB";
    begin
        Seed();
        Targets[2].Run();
        exit(Done());
    end;

    local procedure ArrayElementRunModalN(): Text
    var
        Targets: array[2] of Report "LT RIS PN";
    begin
        Seed();
        Targets[2].RunModal();
        exit(Done());
    end;

    local procedure ArrayElementRunModalX(): Text
    var
        Targets: array[2] of Report "LT RIS PX";
    begin
        Seed();
        Targets[2].RunModal();
        exit(Done());
    end;

    local procedure ArrayElementRunModalE(): Text
    var
        Targets: array[2] of Report "LT RIS PE";
    begin
        Seed();
        Targets[2].RunModal();
        exit(Done());
    end;

    local procedure ArrayElementRunModalB(): Text
    var
        Targets: array[2] of Report "LT RIS PB";
    begin
        Seed();
        Targets[2].RunModal();
        exit(Done());
    end;

    local procedure ArrayElementSetTableViewRunN(): Text
    var
        Targets: array[2] of Report "LT RIS PN";
        Row: Record "LT RIS Row";
    begin
        Seed();
        Row.SetRange(Id, 2);
        Targets[2].SetTableView(Row);
        Targets[2].Run();
        exit(Done());
    end;

    local procedure ArrayElementSetTableViewRunX(): Text
    var
        Targets: array[2] of Report "LT RIS PX";
        Row: Record "LT RIS Row";
    begin
        Seed();
        Row.SetRange(Id, 2);
        Targets[2].SetTableView(Row);
        Targets[2].Run();
        exit(Done());
    end;

    local procedure ArrayElementSetTableViewRunE(): Text
    var
        Targets: array[2] of Report "LT RIS PE";
        Row: Record "LT RIS Row";
    begin
        Seed();
        Row.SetRange(Id, 2);
        Targets[2].SetTableView(Row);
        Targets[2].Run();
        exit(Done());
    end;

    local procedure ArrayElementSetTableViewRunB(): Text
    var
        Targets: array[2] of Report "LT RIS PB";
        Row: Record "LT RIS Row";
    begin
        Seed();
        Row.SetRange(Id, 2);
        Targets[2].SetTableView(Row);
        Targets[2].Run();
        exit(Done());
    end;

    local procedure ArrayElementExecuteN(): Text
    var
        Targets: array[2] of Report "LT RIS PN";
    begin
        Seed();
        Targets[2].Execute('');
        exit(Done());
    end;

    local procedure ArrayElementExecuteX(): Text
    var
        Targets: array[2] of Report "LT RIS PX";
    begin
        Seed();
        Targets[2].Execute('');
        exit(Done());
    end;

    local procedure ArrayElementExecuteE(): Text
    var
        Targets: array[2] of Report "LT RIS PE";
    begin
        Seed();
        Targets[2].Execute('');
        exit(Done());
    end;

    local procedure ArrayElementExecuteB(): Text
    var
        Targets: array[2] of Report "LT RIS PB";
    begin
        Seed();
        Targets[2].Execute('');
        exit(Done());
    end;

    local procedure ArrayElementSaveAsN(): Text
    var
        Targets: array[2] of Report "LT RIS SN";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Saved: Boolean;
        Note: Text;
    begin
        Seed();
        TempBlob.CreateOutStream(OutS);
        Saved := Targets[2].SaveAs('', ReportFormat::Xml, OutS);
        Note := 'saved=' + Format(Saved, 0, 2) + ' output=' + Format(TempBlob.HasValue(), 0, 2) + ' ';
        exit(Note + Done());
    end;

    local procedure ArrayElementSaveAsX(): Text
    var
        Targets: array[2] of Report "LT RIS SX";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Saved: Boolean;
        Note: Text;
    begin
        Seed();
        TempBlob.CreateOutStream(OutS);
        Saved := Targets[2].SaveAs('', ReportFormat::Xml, OutS);
        Note := 'saved=' + Format(Saved, 0, 2) + ' output=' + Format(TempBlob.HasValue(), 0, 2) + ' ';
        exit(Note + Done());
    end;

    local procedure ArrayElementSaveAsE(): Text
    var
        Targets: array[2] of Report "LT RIS SE";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Saved: Boolean;
        Note: Text;
    begin
        Seed();
        TempBlob.CreateOutStream(OutS);
        Saved := Targets[2].SaveAs('', ReportFormat::Xml, OutS);
        Note := 'saved=' + Format(Saved, 0, 2) + ' output=' + Format(TempBlob.HasValue(), 0, 2) + ' ';
        exit(Note + Done());
    end;

    local procedure ArrayElementSaveAsB(): Text
    var
        Targets: array[2] of Report "LT RIS SB";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        Saved: Boolean;
        Note: Text;
    begin
        Seed();
        TempBlob.CreateOutStream(OutS);
        Saved := Targets[2].SaveAs('', ReportFormat::Xml, OutS);
        Note := 'saved=' + Format(Saved, 0, 2) + ' output=' + Format(TempBlob.HasValue(), 0, 2) + ' ';
        exit(Note + Done());
    end;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT RIS Log";
        GlobalPN: Report "LT RIS PN";
        GlobalSN: Report "LT RIS SN";
        GlobalPX: Report "LT RIS PX";
        GlobalSX: Report "LT RIS SX";
        GlobalPE: Report "LT RIS PE";
        GlobalSE: Report "LT RIS SE";
        GlobalPB: Report "LT RIS PB";
        GlobalSB: Report "LT RIS SB";

    local procedure Seed()
    var
        Company: Record Company;
        Row: Record "LT RIS Row";
        Other: Record "LT RIS Row";
        Side: Record "LT RIS Side";
        i: Integer;
    begin
        if not Company.Get(OtherCompany()) then begin
            Company.Init();
            Company.Name := OtherCompany();
            Company.Insert();
        end;
        Other.ChangeCompany(OtherCompany());
        Other.DeleteAll();
        Other.Id := 3;
        Other.Txt := 'c';
        Other.Insert();
        Row.DeleteAll();
        Side.DeleteAll();
        for i := 1 to 2 do begin
            Row.Init();
            Row.Id := i;
            Row.Txt := 'a';
            Row.Insert();
        end;
        Commit();
        ClearLastError();
        Log.Take();
        if BindSubscription(Log) then;
    end;

    local procedure OtherCompany(): Text[30]
    begin
        exit('LT RIS Co');
    end;

    local procedure Done(): Text
    var
        Side: Record "LT RIS Side";
    begin
        UnbindSubscription(Log);
        exit(Log.Take() + 'side=' + Format(Side.Count()));
    end;
}

codeunit 62106 "LT RIS Form Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Grant_Uppercase()
    begin
        Observer.Observe('twin', RunStatic(Report::"LT RIS G2N"));
        Observer.Observe('InherentPermissions', RunStatic(Report::"LT RIS G2X"));
        Observer.Observe('InherentEntitlements', RunStatic(Report::"LT RIS G2E"));
        Observer.Observe('both', RunStatic(Report::"LT RIS G2B"));
        Observer.Expect('twin', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentPermissions', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentEntitlements', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('both', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Verify();
    end;

    [Test]
    procedure Grant_UnneededLetter()
    begin
        Observer.Observe('twin', RunStatic(Report::"LT RIS G3N"));
        Observer.Observe('InherentPermissions', RunStatic(Report::"LT RIS G3X"));
        Observer.Observe('InherentEntitlements', RunStatic(Report::"LT RIS G3E"));
        Observer.Observe('both', RunStatic(Report::"LT RIS G3B"));
        Observer.Expect('twin', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentPermissions', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('InherentEntitlements', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Expect('both', 'init; pre; preitem []; row1 iso=Default other=0 txt=a; row2 iso=Default other=0 txt=a; post; side=1');
        Observer.Verify();
    end;

    [Test]
    procedure DroppedSaveAs_RequestPageLayout()
    begin
        Observer.Observe('twin', Dropped(Report::"LT RIS K8N"));
        Observer.Observe('InherentPermissions', Dropped(Report::"LT RIS K8X"));
        Observer.Observe('InherentEntitlements', Dropped(Report::"LT RIS K8E"));
        Observer.Observe('both', Dropped(Report::"LT RIS K8B"));
        Observer.Expect('twin', 'output=1 init; pre; row1; row2; post; side=1');
        Observer.Expect('InherentPermissions', 'output=1 init; pre; row1; row2; post; side=1');
        Observer.Expect('InherentEntitlements', 'output=1 init; pre; row1; row2; post; side=1');
        Observer.Expect('both', 'output=1 init; pre; row1; row2; post; side=1');
        Observer.Verify();
    end;

    [Test]
    procedure DroppedSaveAs_TwoTopItems()
    begin
        Observer.Observe('twin', Dropped(Report::"LT RIS K9N"));
        Observer.Observe('InherentPermissions', Dropped(Report::"LT RIS K9X"));
        Observer.Observe('InherentEntitlements', Dropped(Report::"LT RIS K9E"));
        Observer.Observe('both', Dropped(Report::"LT RIS K9B"));
        Observer.Expect('twin', 'output=1 init; pre; row1; row2; second1; second2; post; side=1');
        Observer.Expect('InherentPermissions', 'output=1 init; pre; row1; row2; second1; second2; post; side=1');
        Observer.Expect('InherentEntitlements', 'output=1 init; pre; row1; row2; second1; second2; post; side=1');
        Observer.Expect('both', 'output=1 init; pre; row1; row2; second1; second2; post; side=1');
        Observer.Verify();
    end;

    local procedure RunStatic(ReportId: Integer): Text
    begin
        Seed();
        Report.Run(ReportId, false);
        exit(Done());
    end;

    local procedure Dropped(ReportId: Integer): Text
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Seed();
        TempBlob.CreateOutStream(OutS);
        Report.SaveAs(ReportId, '', ReportFormat::Xml, OutS);
        exit('output=' + Format(TempBlob.HasValue(), 0, 2) + ' ' + Done());
    end;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "LT RIS Log";

    local procedure Seed()
    var
        Company: Record Company;
        Row: Record "LT RIS Row";
        Other: Record "LT RIS Row";
        Side: Record "LT RIS Side";
        i: Integer;
    begin
        if not Company.Get(OtherCompany()) then begin
            Company.Init();
            Company.Name := OtherCompany();
            Company.Insert();
        end;
        Other.ChangeCompany(OtherCompany());
        Other.DeleteAll();
        Other.Id := 3;
        Other.Txt := 'c';
        Other.Insert();
        Row.DeleteAll();
        Side.DeleteAll();
        for i := 1 to 2 do begin
            Row.Init();
            Row.Id := i;
            Row.Txt := 'a';
            Row.Insert();
        end;
        Commit();
        ClearLastError();
        Log.Take();
        if BindSubscription(Log) then;
    end;

    local procedure OtherCompany(): Text[30]
    begin
        exit('LT RIS Co');
    end;

    local procedure Done(): Text
    var
        Side: Record "LT RIS Side";
    begin
        UnbindSubscription(Log);
        exit(Log.Take() + 'side=' + Format(Side.Count()));
    end;
}
