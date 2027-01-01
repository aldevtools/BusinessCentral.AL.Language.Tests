// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
// Scope: in-scope
// Fixtures used: reports 52329..52332 of ReportDocumentReadyFixtures.al
// Facts: OnAfterDocumentReady reaches a subscriber that another codeunit bound, when the test codeunit declares no variable of the
//   subscriber codeunit, also when the format is passed in a ReportFormat variable.
// local object: the log, subscriber and binder belong to this test codeunit only.

codeunit 52344 "Test Report Ready Binding"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Binder: Codeunit "LT ReadyBind Binder";
        Log: Codeunit "LT ReadyBind Log";

    [Test]
    procedure VariableFormat_Xml_RaisedOnce()
    begin
        AssertRaisedOnceFor(52329, ReportFormat::Xml);
    end;

    [Test]
    procedure VariableFormat_Pdf_RaisedOnce()
    begin
        AssertRaisedOnceFor(52330, ReportFormat::Pdf);
    end;

    [Test]
    procedure VariableFormat_Word_RaisedOnce()
    begin
        AssertRaisedOnceFor(52331, ReportFormat::Word);
    end;

    [Test]
    procedure VariableFormat_Excel_RaisedOnce()
    begin
        AssertRaisedOnceFor(52332, ReportFormat::Excel);
    end;

    [Test]
    procedure VariableFormat_Html_RaisedOnce()
    begin
        AssertRaisedOnceFor(52331, ReportFormat::Html);
    end;

    [Test]
    procedure LiteralFormat_Xml_RaisedOnce()
    var
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        Saved: Boolean;
    begin
        Log.Reset();
        TempBlob.CreateOutStream(OutStr);
        Binder.Bind();
        Saved := Report.SaveAs(52329, '', ReportFormat::Xml, OutStr);
        Binder.Unbind();
        Assert.IsTrue(Saved, 'SaveAs result');
        Assert.AreEqual(1, Log.Calls(), 'the event is raised once');
    end;

    local procedure AssertRaisedOnceFor(ReportId: Integer; Format1: ReportFormat)
    var
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        Saved: Boolean;
    begin
        Log.Reset();
        TempBlob.CreateOutStream(OutStr);
        Binder.Bind();
        Saved := Report.SaveAs(ReportId, '', Format1, OutStr);
        Binder.Unbind();
        Assert.IsTrue(Saved, 'SaveAs result');
        Assert.AreEqual(1, Log.Calls(), 'the event is raised once');
    end;
}

codeunit 52345 "LT ReadyBind Log"
{
    SingleInstance = true;

    var
        CallCount: Integer;

    procedure Reset()
    begin
        CallCount := 0;
    end;

    procedure Add()
    begin
        CallCount += 1;
    end;

    procedure Calls(): Integer
    begin
        exit(CallCount);
    end;
}

codeunit 52346 "LT ReadyBind Subscriber"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, 'OnAfterDocumentReady', '', false, false)]
    local procedure OnReady(ObjectId: Integer; ObjectPayload: JsonObject; DocumentStream: InStream; var TargetStream: OutStream; var Success: Boolean)
    var
        Log: Codeunit "LT ReadyBind Log";
    begin
        if ObjectId in [52329 .. 52332] then
            Log.Add();
    end;
}

codeunit 52347 "LT ReadyBind Binder"
{
    var
        Subscriber: Codeunit "LT ReadyBind Subscriber";

    procedure Bind()
    begin
        BindSubscription(Subscriber);
    end;

    procedure Unbind()
    begin
        UnbindSubscription(Subscriber);
    end;
}
