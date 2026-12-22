// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-layout-custom
// Scope: in-scope
// Fixtures used: Probe Observer (69160); LT RptMrg Row (70826), LT PnE Stream Rec (70825), LT RptMrg Helper (70835), report 70883 (ReportMergerFixtures.al);
//                own objects 90864-90867; layout files ./ReportMergerLayoutY2_NoCaption.rlblayout and ./ReportMergerLayoutY2_View.rlblayout of the app root
// Probe: written for al-runtime-rs assumption custom-layout-merger (writer Y2). The other files of this folder mask the values that name the user, the
//        company, the run and the clock. This file compares them with what AL can read (UserSecurityId(), CompanyName(), the app id of the module) instead
//        of printing them: the text form of invokedby, reportrunid, layoutapplicationid, invokeddatetime and companyname. It also reads filterviews after
//        SetTableView, with a RecordRef, with a data item view in the request parameters and for a report with DataItemTableView, and objectname of a
//        report without a Caption.
// Facts (BC 29 SaaS sandbox; the corpus CI legs check the other majors): invokedby is UserSecurityId() and layoutapplicationid the app id of the
//        module that holds the layout, both as lower-case GUID text without braces (a JSON string); reportrunid has the same form, is not the null
//        Guid and differs per SaveAs; companyname is CompanyName(). invokeddatetime is a JSON string of the form yyyy-mm-ddThh:mm:ss.fff+hh:mm
//        (an offset, not Z) that Evaluate(DateTime, Text, 9) reads as the time of the call; fff are the milliseconds of that time. When
//        the milliseconds end in zeros the fraction is shorter (seen as .d on BC 28.5, run 41193457271), so the test checks the three
//        digits only when the last millisecond digit is not 0. filterviews holds one object per data item,
//        {"name":"Rows","tableid":70826,"view":"VERSION(1) SORTING(Field1) WHERE(...)"}, after SetTableView, with a RecordRef and with a data item view
//        in the request parameters; it is [] for request parameters with options only and for a report whose only filter is its DataItemTableView.
//        A report without a Caption gives its object name as objectname.
// BC versions: 27, 28, 29

report 90864 "LT Y2 RptMrg NoCaption"
{
    UseRequestPage = false;
    DefaultRenderingLayout = Y2NoCap;

    dataset
    {
        dataitem(Rows; "LT RptMrg Row")
        {
            column(RowId; Id) { }
        }
    }

    rendering
    {
        layout(Y2NoCap)
        {
            Type = Custom;
            LayoutFile = './_fixtures/layouts/ReportMergerLayoutY2_NoCaption.rlblayout';
            MimeType = 'application/x-lmc-layout-y2';
        }
    }
}

report 90865 "LT Y2 RptMrg View"
{
    Caption = 'LT Y2 Merger View';
    UseRequestPage = false;
    DefaultRenderingLayout = Y2View;

    dataset
    {
        dataitem(Rows; "LT RptMrg Row")
        {
            DataItemTableView = sorting(Id) where(Id = const(1));
            column(RowId; Id) { }
        }
    }

    rendering
    {
        layout(Y2View)
        {
            Type = Custom;
            LayoutFile = './_fixtures/layouts/ReportMergerLayoutY2_View.rlblayout';
            MimeType = 'application/x-lmc-layout-y2';
        }
    }
}

codeunit 90866 "LT Y2 RptMrg Raw Capture"
{
    EventSubscriberInstance = Manual;

    var
        Payloads: List of [Text];

    procedure CallCount(): Integer
    begin
        exit(Payloads.Count());
    end;

    procedure Payload(Index: Integer; var Result: JsonObject): Boolean
    begin
        if (Index < 1) or (Index > Payloads.Count()) then
            exit(false);
        exit(Result.ReadFrom(Payloads.Get(Index)));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, OnCustomDocumentMergerEx, '', true, true)]
    local procedure OnMerge(ObjectID: Integer; ReportAction: Option SaveAsPdf,SaveAsWord,SaveAsExcel,Preview,Print,SaveAsHtml; ObjectPayload: JsonObject; var XmlData: InStream; LayoutData: InStream; var DocumentStream: OutStream; var IsHandled: Boolean)
    var
        Raw: Text;
    begin
        ObjectPayload.WriteTo(Raw);
        Payloads.Add(Raw);
        if not IsHandled then begin
            DocumentStream.WriteText('Y2-OUT');
            IsHandled := true;
        end;
    end;
}

codeunit 90867 "LT Y2 RptMrg Unmasked"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure BareGuid(G: Guid): Text
    begin
        exit(LowerCase(DelChr(Format(G), '=', '{}')));
    end;

    local procedure Value(var Payload: JsonObject; KeyName: Text): Text
    var
        Token: JsonToken;
    begin
        if not Payload.Get(KeyName, Token) then
            exit('<missing>');
        if not Token.IsValue() then
            exit('<not a value>');
        if Token.AsValue().IsNull() then
            exit('<null>');
        exit(Token.AsValue().AsText());
    end;

    local procedure Raw(var Payload: JsonObject; KeyName: Text): Text
    var
        Token: JsonToken;
        Result: Text;
    begin
        if not Payload.Get(KeyName, Token) then
            exit('<missing>');
        Token.WriteTo(Result);
        exit(Result);
    end;

    local procedure Digits(T: Text): Text
    var
        i: Integer;
        Result: Text;
        C: Text;
    begin
        for i := 1 to StrLen(T) do begin
            C := CopyStr(T, i, 1);
            if C in ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'] then
                Result += 'd'
            else
                Result += C;
        end;
        exit(Result);
    end;

    local procedure GuidShape(T: Text): Text
    begin
        exit(StrSubstNo('len=%1 lower=%2 braces=%3 dashes=%4', StrLen(T), T = LowerCase(T), StrPos(T, '{') > 0,
            StrLen(T) - StrLen(DelChr(T, '=', '-'))));
    end;

    local procedure SaveMain(var Cap: Codeunit "LT Y2 RptMrg Raw Capture"; var Payload: JsonObject)
    var
        Rep: Report "LT RptMrg Report";
        Tmp: Record "LT PnE Stream Rec" temporary;
        OutS: OutStream;
    begin
        Tmp.Data.CreateOutStream(OutS);
        BindSubscription(Cap);
        Rep.SaveAs('', ReportFormat::Pdf, OutS);
        UnbindSubscription(Cap);
        Cap.Payload(Cap.CallCount(), Payload);
    end;

    [Test]
    procedure Payload_Unmasked_UserRunAppCompany()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT RptMrg Helper";
        Cap: Codeunit "LT Y2 RptMrg Raw Capture";
        Payload: JsonObject;
        Info: ModuleInfo;
    begin
        Helper.SeedRows(2);
        SaveMain(Cap, Payload);
        NavApp.GetCurrentModuleInfo(Info);
        Observer.Observe('calls', Format(Cap.CallCount()));
        Observer.Observe('invokedby shape', GuidShape(Value(Payload, 'invokedby')));
        Observer.Observe('invokedby = UserSecurityId', Format(Value(Payload, 'invokedby') = BareGuid(UserSecurityId())));
        Observer.Observe('invokedby raw quoted', Format(Raw(Payload, 'invokedby') = '"' + BareGuid(UserSecurityId()) + '"'));
        Observer.Observe('layoutapplicationid shape', GuidShape(Value(Payload, 'layoutapplicationid')));
        Observer.Observe('layoutapplicationid = app id', Format(Value(Payload, 'layoutapplicationid') = BareGuid(Info.Id)));
        Observer.Observe('reportrunid shape', GuidShape(Value(Payload, 'reportrunid')));
        Observer.Observe('reportrunid null guid', Format(Value(Payload, 'reportrunid') = BareGuid(EmptyGuid())));
        Observer.Observe('companyname = CompanyName', Format(Value(Payload, 'companyname') = CompanyName()));
        Observer.Observe('companyname raw quoted', Format(Raw(Payload, 'companyname') = '"' + CompanyName() + '"'));
        Observer.Expect('calls', '1');
        Observer.Expect('invokedby shape', 'len=36 lower=Yes braces=No dashes=4');
        Observer.Expect('invokedby = UserSecurityId', 'Yes');
        Observer.Expect('invokedby raw quoted', 'Yes');
        Observer.Expect('layoutapplicationid shape', 'len=36 lower=Yes braces=No dashes=4');
        Observer.Expect('layoutapplicationid = app id', 'Yes');
        Observer.Expect('reportrunid shape', 'len=36 lower=Yes braces=No dashes=4');
        Observer.Expect('reportrunid null guid', 'No');
        Observer.Expect('companyname = CompanyName', 'Yes');
        Observer.Expect('companyname raw quoted', 'Yes');
        Observer.Verify();
    end;

    local procedure EmptyGuid(): Guid
    var
        G: Guid;
    begin
        exit(G);
    end;

    [Test]
    procedure Payload_Unmasked_InvokedDateTime()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT RptMrg Helper";
        Cap: Codeunit "LT Y2 RptMrg Raw Capture";
        Payload: JsonObject;
        Before: DateTime;
        After: DateTime;
        Stamp: DateTime;
        Txt: Text;
        Fraction: Text;
        Offset: Text;
        Ms: Text;
        MsOfDay: BigInteger;
    begin
        Helper.SeedRows(1);
        Before := CurrentDateTime();
        SaveMain(Cap, Payload);
        After := CurrentDateTime();
        Txt := Value(Payload, 'invokeddatetime');
        SplitFraction(Txt, Fraction, Offset);
        Observer.Observe('raw is a string', Format(CopyStr(Raw(Payload, 'invokeddatetime'), 1, 1) = '"'));
        Observer.Observe('shape without the fraction', Digits(CopyStr(Txt, 1, 19) + Offset));
        Observer.Observe('evaluates', Format(Evaluate(Stamp, Txt, 9)));
        Observer.Observe('within the call (1 s slack)', Format((Stamp >= Before - 1000) and (Stamp <= After + 1000)));
        // The milliseconds of the time Evaluate read, as three digits. The text was 'dddd-dd-ddTdd:dd:dd.ddd+dd:dd' in every run
        // except one where the milliseconds ended in 00 and BC wrote one digit; the length of the fraction is checked only when
        // the last millisecond digit is not 0, its value always.
        MsOfDay := Stamp - CreateDateTime(DT2Date(Stamp), 0T);
        Ms := Format(MsOfDay mod 1000);
        Ms := PadStr('', 3 - StrLen(Ms), '0') + Ms;
        if CopyStr(Ms, 3, 1) <> '0' then
            Observer.Observe('fraction', Fraction)
        else
            Observer.Observe('fraction', PadStr(Fraction, 3, '0'));
        Observer.Expect('raw is a string', 'Yes');
        Observer.Expect('shape without the fraction', 'dddd-dd-ddTdd:dd:dd+dd:dd');
        Observer.Expect('evaluates', 'Yes');
        Observer.Expect('within the call (1 s slack)', 'Yes');
        Observer.Expect('fraction', Ms);
        Observer.Verify();
    end;

    // Splits 'yyyy-mm-ddThh:mm:ss[.f...]<offset>' after the seconds: Fraction gets the digits after the dot (empty without a dot),
    // Offset the rest.
    local procedure SplitFraction(Txt: Text; var Fraction: Text; var Offset: Text)
    var
        i: Integer;
    begin
        Fraction := '';
        Offset := CopyStr(Txt, 20);
        if CopyStr(Offset, 1, 1) <> '.' then
            exit;
        i := 2;
        while (i <= StrLen(Offset)) and (CopyStr(Offset, i, 1) in ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9']) do
            i += 1;
        Fraction := CopyStr(Offset, 2, i - 2);
        Offset := CopyStr(Offset, i);
    end;

    [Test]
    procedure Payload_Unmasked_ReportRunIdPerCall()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT RptMrg Helper";
        Cap: Codeunit "LT Y2 RptMrg Raw Capture";
        First: JsonObject;
        Second: JsonObject;
    begin
        Helper.SeedRows(1);
        SaveMain(Cap, First);
        SaveMain(Cap, Second);
        Observer.Observe('calls', Format(Cap.CallCount()));
        Observer.Observe('reportrunid differs', Format(Value(First, 'reportrunid') <> Value(Second, 'reportrunid')));
        Observer.Observe('invokedby same', Format(Value(First, 'invokedby') = Value(Second, 'invokedby')));
        Observer.Expect('calls', '2');
        Observer.Expect('reportrunid differs', 'Yes');
        Observer.Expect('invokedby same', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure Payload_FilterViews_AfterSetTableView()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT RptMrg Helper";
        Cap: Codeunit "LT Y2 RptMrg Raw Capture";
        Rep: Report "LT RptMrg Report";
        Row: Record "LT RptMrg Row";
        Tmp: Record "LT PnE Stream Rec" temporary;
        Payload: JsonObject;
        OutS: OutStream;
    begin
        Helper.SeedRows(2);
        Row.SetRange(Id, 1);
        Row.SetFilter(Name, 'Al*');
        Rep.SetTableView(Row);
        Tmp.Data.CreateOutStream(OutS);
        BindSubscription(Cap);
        Rep.SaveAs('', ReportFormat::Pdf, OutS);
        UnbindSubscription(Cap);
        Cap.Payload(1, Payload);
        Observer.Observe('calls', Format(Cap.CallCount()));
        Observer.Observe('filterviews', Raw(Payload, 'filterviews'));
        Observer.Expect('calls', '1');
        Observer.Expect('filterviews', '[{"name":"Rows","tableid":70826,"view":"VERSION(1) SORTING(Field1) WHERE(Field1=1(1),Field2=1(Al*))"}]');
        Observer.Verify();
    end;

    [Test]
    procedure Payload_FilterViews_WithRecordRef()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT RptMrg Helper";
        Cap: Codeunit "LT Y2 RptMrg Raw Capture";
        Tmp: Record "LT PnE Stream Rec" temporary;
        RecRef: RecordRef;
        Payload: JsonObject;
        OutS: OutStream;
    begin
        Helper.SeedRows(2);
        RecRef.Open(Database::"LT RptMrg Row");
        RecRef.Field(1).SetRange(2);
        Tmp.Data.CreateOutStream(OutS);
        BindSubscription(Cap);
        Report.SaveAs(Report::"LT RptMrg Report", '', ReportFormat::Pdf, OutS, RecRef);
        UnbindSubscription(Cap);
        Cap.Payload(1, Payload);
        Observer.Observe('calls', Format(Cap.CallCount()));
        Observer.Observe('filterviews', Raw(Payload, 'filterviews'));
        Observer.Expect('calls', '1');
        Observer.Expect('filterviews', '[{"name":"Rows","tableid":70826,"view":"VERSION(1) SORTING(Field1) WHERE(Field1=1(2))"}]');
        Observer.Verify();
    end;

    [Test]
    procedure Payload_FilterViews_RequestParametersView()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT RptMrg Helper";
        Cap: Codeunit "LT Y2 RptMrg Raw Capture";
        Rep: Report "LT RptMrg Report";
        Tmp: Record "LT PnE Stream Rec" temporary;
        Payload: JsonObject;
        OutS: OutStream;
        Params: Text;
    begin
        Helper.SeedRows(2);
        Params := '<?xml version="1.0" standalone="yes"?><ReportParameters name="LT RptMrg Report" id="70883"><DataItems><DataItem name="Rows">VERSION(1) SORTING(Field1) WHERE(Field1=1(2))</DataItem></DataItems></ReportParameters>';
        Tmp.Data.CreateOutStream(OutS);
        BindSubscription(Cap);
        Rep.SaveAs(Params, ReportFormat::Pdf, OutS);
        UnbindSubscription(Cap);
        Cap.Payload(1, Payload);
        Observer.Observe('calls', Format(Cap.CallCount()));
        Observer.Observe('filterviews', Raw(Payload, 'filterviews'));
        Observer.Expect('calls', '1');
        Observer.Expect('filterviews', '[{"name":"Rows","tableid":70826,"view":"VERSION(1) SORTING(Field1) WHERE(Field1=1(2))"}]');
        Observer.Verify();
    end;

    [Test]
    procedure Payload_FilterViews_RequestParametersOptionsOnly()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT RptMrg Helper";
        Cap: Codeunit "LT Y2 RptMrg Raw Capture";
        Rep: Report "LT RptMrg Report";
        Tmp: Record "LT PnE Stream Rec" temporary;
        Payload: JsonObject;
        OutS: OutStream;
        Params: Text;
    begin
        Helper.SeedRows(2);
        Params := '<?xml version="1.0" standalone="yes"?><ReportParameters name="LT RptMrg Report" id="70883"><Options><Field name="ModeVal">3</Field></Options></ReportParameters>';
        Tmp.Data.CreateOutStream(OutS);
        BindSubscription(Cap);
        Rep.SaveAs(Params, ReportFormat::Pdf, OutS);
        UnbindSubscription(Cap);
        Cap.Payload(1, Payload);
        Observer.Observe('calls', Format(Cap.CallCount()));
        Observer.Observe('filterviews', Raw(Payload, 'filterviews'));
        Observer.Expect('calls', '1');
        Observer.Expect('filterviews', '[]');
        Observer.Verify();
    end;

    [Test]
    procedure Payload_FilterViews_DataItemTableView()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT RptMrg Helper";
        Cap: Codeunit "LT Y2 RptMrg Raw Capture";
        Rep: Report "LT Y2 RptMrg View";
        Tmp: Record "LT PnE Stream Rec" temporary;
        Payload: JsonObject;
        OutS: OutStream;
    begin
        Helper.SeedRows(2);
        Tmp.Data.CreateOutStream(OutS);
        BindSubscription(Cap);
        Rep.SaveAs('', ReportFormat::Pdf, OutS);
        UnbindSubscription(Cap);
        Cap.Payload(1, Payload);
        Observer.Observe('calls', Format(Cap.CallCount()));
        Observer.Observe('filterviews', Raw(Payload, 'filterviews'));
        Observer.Observe('objectname', Raw(Payload, 'objectname'));
        Observer.Observe('layoutname', Raw(Payload, 'layoutname'));
        Observer.Expect('calls', '1');
        Observer.Expect('filterviews', '[]');
        Observer.Expect('objectname', '"LT Y2 Merger View"');
        Observer.Expect('layoutname', '"Y2View"');
        Observer.Verify();
    end;

    [Test]
    procedure Payload_ReportWithoutCaption()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT RptMrg Helper";
        Cap: Codeunit "LT Y2 RptMrg Raw Capture";
        Rep: Report "LT Y2 RptMrg NoCaption";
        Tmp: Record "LT PnE Stream Rec" temporary;
        Payload: JsonObject;
        OutS: OutStream;
    begin
        Helper.SeedRows(1);
        Tmp.Data.CreateOutStream(OutS);
        BindSubscription(Cap);
        Rep.SaveAs('', ReportFormat::Pdf, OutS);
        UnbindSubscription(Cap);
        Cap.Payload(1, Payload);
        Observer.Observe('calls', Format(Cap.CallCount()));
        Observer.Observe('objectname', Raw(Payload, 'objectname'));
        Observer.Observe('objectid', Raw(Payload, 'objectid'));
        Observer.Observe('layoutname', Raw(Payload, 'layoutname'));
        Observer.Observe('layoutmimetype', Raw(Payload, 'layoutmimetype'));
        Observer.Expect('calls', '1');
        Observer.Expect('objectname', '"LT Y2 RptMrg NoCaption"');
        Observer.Expect('objectid', '90864');
        Observer.Expect('layoutname', '"Y2NoCap"');
        Observer.Expect('layoutmimetype', '"application/x-lmc-layout-y2"');
        Observer.Verify();
    end;
}
