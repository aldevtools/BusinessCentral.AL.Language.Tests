// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-in-al
// Scope: in-scope
// Fixtures used: cross-app fixture B (the extension app): table, report, pages, their extensions, an extension of Base
//   Application report "Chart of Accounts", and the subscriber codeunits XB EVR4Plain, Single, Manual and ManualSingle
// Probe (al-runner issue 8557): the Event Subscription row, and whether the subscriber fires, for business events of table,
//   report and page extensions (public and local), for an internal business event and a protected internal event of a
//   table extension, and for events of pages of type ReportPreview, ReportProcessingOnly and XmlPort.
// One rule for every row: the publisher is the base object, Event Type is the attribute of the event, the row is Active with
//   no error, and only a Manual codeunit that is not bound stays silent.
// Measured on BC 28.5 with a standalone generated matrix: every combination of Integration, Business and Internal event,
//   IncludeSender, access (public, local, internal, protected), Skip flag pair, subscriber codeunit kind, and subscriber in
//   the publisher's app, in a friend app and (except internal events) in another app.
// Not extensible, so no cell: page types API (AL0454), PromptDialog, UserControlHost and ConfigurationDialog (AL0564).
// BC versions: 27, 28, 29

codeunit 60398 "EVT EVR Row Access Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Plain: Codeunit "XB EVR4Plain";
        Single: Codeunit "XB EVR4Single";
        Manual: Codeunit "XB EVR4Manual";
        ManualSingle: Codeunit "XB EVR4ManualSingle";

    local procedure CheckRow(Cu: Integer; Tag: Text; Fn: Text; EventType: Text; Kind: Integer; Id: Integer; Ev: Text; IsManual: Boolean; Bound: Boolean; Log: Text)
    var
        Sub: Record "Event Subscription";
        Name: Text;
    begin
        Name := Tag + '.' + Fn;
        Assert.IsTrue(Sub.Get(Cu, Fn), Name + ' has no row');
        Assert.AreEqual(EventType, Format(Sub."Event Type"), Name + ' Event Type');
        Assert.AreEqual(Kind, Sub."Publisher Object Type", Name + ' Publisher Object Type');
        Assert.AreEqual(Id, Sub."Publisher Object ID", Name + ' Publisher Object ID');
        Assert.AreEqual(Ev, Sub."Published Function", Name + ' Published Function');
        Assert.IsTrue(Sub.Active, Name + ' Active');
        Assert.AreEqual('', Sub."Error Information", Name + ' Error Information');
        if IsManual then
            Assert.AreEqual('Manual', Format(Sub."Subscriber Instance"), Name + ' Subscriber Instance')
        else
            Assert.AreEqual('Static-Automatic', Format(Sub."Subscriber Instance"), Name + ' Subscriber Instance');
        if IsManual and Bound then
            Assert.AreEqual(1, Sub."Active Manual Instances", Name + ' Active Manual Instances')
        else
            Assert.AreEqual(0, Sub."Active Manual Instances", Name + ' Active Manual Instances');
        Assert.AreEqual(Bound or not IsManual, Log.Contains('|' + Name + '|'), Name + ' fired');
    end;

    local procedure CheckEvent(Fn: Text; EventType: Text; Kind: Integer; Id: Integer; Ev: Text; Bound: Boolean; Log: Text)
    begin
        CheckRow(Codeunit::"XB EVR4Plain", 'P', Fn, EventType, Kind, Id, Ev, false, Bound, Log);
        CheckRow(Codeunit::"XB EVR4Single", 'S', Fn, EventType, Kind, Id, Ev, false, Bound, Log);
        CheckRow(Codeunit::"XB EVR4Manual", 'M', Fn, EventType, Kind, Id, Ev, true, Bound, Log);
        CheckRow(Codeunit::"XB EVR4ManualSingle", 'MS', Fn, EventType, Kind, Id, Ev, true, Bound, Log);
    end;

    local procedure Bind()
    begin
        BindSubscription(Manual);
        BindSubscription(ManualSingle);
    end;

    local procedure Unbind()
    begin
        UnbindSubscription(Manual);
        UnbindSubscription(ManualSingle);
    end;

    local procedure PageKind(): Integer
    var
        Sub: Record "Event Subscription";
    begin
        exit(Sub."Publisher Object Type"::Page);
    end;

    local procedure ReportKind(): Integer
    var
        Sub: Record "Event Subscription";
    begin
        exit(Sub."Publisher Object Type"::Report);
    end;

    local procedure CheckPair(Prefix: Text; FirstType: Text; Kind: Integer; Id: Integer; Bound: Boolean; Log: Text)
    begin
        CheckEvent(Prefix + '_Biz', FirstType, Kind, Id, 'OnBiz', Bound, Log);
        CheckEvent(Prefix + '_BizLoc', 'Business', Kind, Id, 'OnBizLoc', Bound, Log);
    end;

    [Test]
    procedure TableExtensionBusinessAndInternalEvents()
    var
        Sub: Record "Event Subscription";
        Tab: Record "XB EVR4Tab";
        Log: Text;
        Bound: Boolean;
    begin
        foreach Bound in BoundStates() do begin
            if Bound then
                Bind();
            Log := '';
            Tab.RaiseAll(Log);
            CheckPair('Tab', 'Business', Sub."Publisher Object Type"::Table, Database::"XB EVR4Tab", Bound, Log);
            CheckEvent('Tab_BizInt', 'Business', Sub."Publisher Object Type"::Table, Database::"XB EVR4Tab", 'OnBizInt', Bound, Log);
            CheckEvent('Tab_IntProt', 'Internal', Sub."Publisher Object Type"::Table, Database::"XB EVR4Tab", 'OnIntProt', Bound, Log);
            if Bound then
                Unbind();
        end;
    end;

    local procedure BoundStates() States: List of [Boolean]
    begin
        States.Add(true);
        States.Add(false);
    end;

    [Test]
    procedure ReportExtensionBusinessEvents()
    var
        Rep: Report "XB EVR4Rep";
        BaseRep: Report "Chart of Accounts";
        Log: Text;
        Bound: Boolean;
    begin
        foreach Bound in BoundStates() do begin
            if Bound then
                Bind();
            Log := '';
            Rep.RaiseAll(Log);
            BaseRep.RaiseAll(Log);
            CheckPair('Rep', 'Business', ReportKind(), Report::"XB EVR4Rep", Bound, Log);
            CheckPair('BaseRep', 'Business', ReportKind(), Report::"Chart of Accounts", Bound, Log);
            if Bound then
                Unbind();
        end;
    end;

    [Test]
    procedure PageExtensionBusinessEvents()
    var
        Card: Page "XB EVR4Card";
        ListPage: Page "XB EVR4List";
        Part: Page "XB EVR4Part";
        Log: Text;
        Bound: Boolean;
    begin
        foreach Bound in BoundStates() do begin
            if Bound then
                Bind();
            Log := '';
            Card.RaiseAll(Log);
            ListPage.RaiseAll(Log);
            Part.RaiseAll(Log);
            CheckPair('Card', 'Business', PageKind(), Page::"XB EVR4Card", Bound, Log);
            CheckPair('List', 'Business', PageKind(), Page::"XB EVR4List", Bound, Log);
            CheckPair('Part', 'Business', PageKind(), Page::"XB EVR4Part", Bound, Log);
            if Bound then
                Unbind();
        end;
    end;

    [Test]
    procedure ReportPreviewProcessingOnlyAndXmlPortPageTypes()
    var
        Prev: Page "XB EVR4Prev";
        Proc: Page "XB EVR4Proc";
        Xml: Page "XB EVR4Xml";
        Log: Text;
        Bound: Boolean;
    begin
        foreach Bound in BoundStates() do begin
            if Bound then
                Bind();
            Log := '';
            Prev.RaiseAll(Log);
            Proc.RaiseAll(Log);
            Xml.RaiseAll(Log);
            CheckPair('Prev', 'Integration', PageKind(), Page::"XB EVR4Prev", Bound, Log);
            CheckPair('Proc', 'Integration', PageKind(), Page::"XB EVR4Proc", Bound, Log);
            CheckPair('Xml', 'Integration', PageKind(), Page::"XB EVR4Xml", Bound, Log);
            if Bound then
                Unbind();
        end;
    end;
}
