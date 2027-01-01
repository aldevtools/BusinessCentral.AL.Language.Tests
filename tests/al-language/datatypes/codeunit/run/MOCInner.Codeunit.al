// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/codeunit/codeunit-run-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); objects 68761-68769 below (self-contained)
// local object: the codeunits, the table, the interface, the page, the report and the xmlport below are the call chains under test
// Probe: al-runner issue 9715. Which object the missing-object error names as the caller ("from the object X"), for a
// codeunit, report, page, xmlport and query id that no app declares, run from the test method itself, from a local
// procedure of the test codeunit, from a helper codeunit, from a codeunit a helper calls (nested), three codeunits deep,
// from a local procedure of a helper, from an event subscriber, a table trigger, an interface method and the OnRun of a
// codeunit the test runs. The Observer masks the emit version ("n").
// BC names the object of the frame below the calling frame: the publisher's for a subscriber, and the test method's
// caller for a call the test method makes itself. Under the classic test runner (codeunit 130450) that caller is
// "Test Runner - Mgt"; on the TestRunnerHub the test method has no AL caller and BC names the test codeunit (measured
// on BC 27.5, 28.5 and 29.0; the local, helper, nested and OnRun cells, also run on the hub, gave the same names there).
// A run in a trigger of a page, a report or an xmlport names that page, report or xmlport itself, although the test method
// is the frame below it in the call stack (measured on BC 28.5). A table trigger names the calling object.
// The Expect text "Test Runner - Mgt." routes this codeunit to the classic runner.
// BC versions: 27, 28, 29

codeunit 68761 "MOC Inner"
{
    procedure RunMissingCodeunit(Id: Integer)
    begin
        Codeunit.Run(Id);
    end;

    procedure RunMissingCodeunitGuarded(Id: Integer): Boolean
    begin
        exit(Codeunit.Run(Id));
    end;

    procedure RunMissingReport(Id: Integer)
    begin
        Report.Run(Id);
    end;

    procedure RunMissingPage(Id: Integer)
    begin
        Page.Run(Id);
    end;

    procedure RunMissingXmlPort(Id: Integer)
    begin
        Xmlport.Run(Id);
    end;

    procedure SaveMissingQuery(Id: Integer)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        Query.SaveAsXml(Id, OutS);
    end;

    procedure RunMissingCodeunitViaLocal(Id: Integer)
    begin
        LocalRunMissingCodeunit(Id);
    end;

    local procedure LocalRunMissingCodeunit(Id: Integer)
    begin
        Codeunit.Run(Id);
    end;

    procedure OpenMissingTable(Id: Integer)
    var
        Ref: RecordRef;
    begin
        Ref.Open(Id);
    end;

    procedure AddMissingTable(Id: Integer)
    var
        Builder: FilterPageBuilder;
    begin
        Builder.AddTable('T', Id);
    end;

    [Obsolete('The attribute is under test.', '1.0')]
    procedure RunMissingReportObsolete(Id: Integer)
    begin
        Report.Run(Id);
    end;

    procedure RunMissingReportViaLocal(Id: Integer)
    begin
        LocalRunMissingReport(Id);
    end;

    local procedure LocalRunMissingReport(Id: Integer)
    begin
        Report.Run(Id);
    end;

    [TryFunction]
    procedure TryRunMissingReport(Id: Integer)
    begin
        Report.Run(Id);
    end;

    [Obsolete('The attribute is under test.', '1.0')]
    procedure RunMissingCodeunitObsolete(Id: Integer)
    begin
        Codeunit.Run(Id);
    end;
}

codeunit 68762 "MOC Outer"
{
    procedure RunMissingCodeunit(Id: Integer)
    var
        Inner: Codeunit "MOC Inner";
    begin
        Inner.RunMissingCodeunit(Id);
    end;

    procedure RunMissingCodeunitGuarded(Id: Integer): Boolean
    var
        Inner: Codeunit "MOC Inner";
    begin
        exit(Inner.RunMissingCodeunitGuarded(Id));
    end;

    procedure RunMissingReport(Id: Integer)
    var
        Inner: Codeunit "MOC Inner";
    begin
        Inner.RunMissingReport(Id);
    end;

    procedure RunMissingPage(Id: Integer)
    var
        Inner: Codeunit "MOC Inner";
    begin
        Inner.RunMissingPage(Id);
    end;

    procedure RunMissingXmlPort(Id: Integer)
    var
        Inner: Codeunit "MOC Inner";
    begin
        Inner.RunMissingXmlPort(Id);
    end;

    procedure SaveMissingQuery(Id: Integer)
    var
        Inner: Codeunit "MOC Inner";
    begin
        Inner.SaveMissingQuery(Id);
    end;

    procedure RunMissingReportObsolete(Id: Integer)
    var
        Inner: Codeunit "MOC Inner";
    begin
        Inner.RunMissingReportObsolete(Id);
    end;

    procedure TryRunMissingReport(Id: Integer)
    var
        Inner: Codeunit "MOC Inner";
    begin
        Inner.TryRunMissingReport(Id);
    end;

    procedure RunMissingCodeunitObsolete(Id: Integer)
    var
        Inner: Codeunit "MOC Inner";
    begin
        Inner.RunMissingCodeunitObsolete(Id);
    end;
}

codeunit 68765 "MOC Top"
{
    procedure RunMissingCodeunit(Id: Integer)
    var
        Outer: Codeunit "MOC Outer";
    begin
        Outer.RunMissingCodeunit(Id);
    end;

    procedure RunMissingReport(Id: Integer)
    var
        Outer: Codeunit "MOC Outer";
    begin
        Outer.RunMissingReport(Id);
    end;

    procedure RunMissingCodeunitObsolete(Id: Integer)
    var
        Outer: Codeunit "MOC Outer";
    begin
        Outer.RunMissingCodeunitObsolete(Id);
    end;
}

codeunit 68766 "MOC Publisher"
{
    procedure Raise(Id: Integer)
    begin
        OnMissingRun(Id);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnMissingRun(Id: Integer)
    begin
    end;

    [Obsolete('The attribute is under test.', '1.0')]
    procedure RaiseMissingRunObsolete(Id: Integer)
    begin
        OnMissingRun(Id);
    end;
}

codeunit 68767 "MOC Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"MOC Publisher", 'OnMissingRun', '', false, false)]
    local procedure RunMissingOnEvent(Id: Integer)
    begin
        Codeunit.Run(Id);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"MOC Missing Caller Tests", 'OnRunMissingFromTest', '', false, false)]
    local procedure RunMissingFromTest(Id: Integer)
    begin
        Codeunit.Run(Id);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"MOC Missing Caller Tests", 'OnOpenMissingFromTest', '', false, false)]
    local procedure OpenMissingFromTest(Id: Integer)
    var
        Ref: RecordRef;
    begin
        Ref.Open(Id);
    end;
}

table 68768 "MOC Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    begin
        Codeunit.Run(99999999);
    end;
}

interface "MOC Missing Runner"
{
    procedure RunMissing(Id: Integer);
}

codeunit 68769 "MOC Impl" implements "MOC Missing Runner"
{
    procedure RunMissing(Id: Integer)
    begin
        Codeunit.Run(Id);
    end;
}

codeunit 68763 "MOC Run Missing OnRun"
{
    trigger OnRun()
    begin
        Codeunit.Run(99999999);
    end;
}

page 68761 "MOC Page"
{
    PageType = Card;
    ApplicationArea = All;

    actions
    {
        area(Processing)
        {
            action(RunMissing)
            {
                trigger OnAction()
                begin
                    Codeunit.Run(99999999);
                end;
            }
            action(RunMissingGuarded)
            {
                trigger OnAction()
                begin
                    if Codeunit.Run(99999999) then;
                end;
            }
            action(RunMissingReport)
            {
                trigger OnAction()
                begin
                    Report.Run(99999999);
                end;
            }
            action(RunMissingViaProcedure)
            {
                trigger OnAction()
                begin
                    LocalRunMissing();
                end;
            }
        }
    }

    local procedure LocalRunMissing()
    begin
        Codeunit.Run(99999999);
    end;
}

page 68762 "MOC Open Page"
{
    PageType = Card;
    ApplicationArea = All;

    trigger OnOpenPage()
    begin
        Codeunit.Run(99999999);
    end;
}

page 68764 "MOC Part Page"
{
    PageType = CardPart;
    ApplicationArea = All;

    trigger OnOpenPage()
    begin
        Codeunit.Run(99999999);
    end;
}

page 68763 "MOC Host Page"
{
    PageType = Card;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            part(Lines; "MOC Part Page") { }
        }
    }
}

report 68762 "MOC Post Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    trigger OnPostReport()
    begin
        Codeunit.Run(99999999);
    end;
}

report 68761 "MOC Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    trigger OnPreReport()
    begin
        Codeunit.Run(99999999);
    end;
}

xmlport 68761 "MOC XmlPort"
{
    Direction = Both;
    Format = Xml;

    schema
    {
        textelement(Root)
        {
        }
    }

    trigger OnPreXmlPort()
    begin
        Codeunit.Run(99999999);
    end;
}

codeunit 68764 "MOC Missing Caller Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // ---- the test method itself makes the call ----

    [Test]
    procedure Direct_Codeunit_Statement()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ClearLastError();
        asserterror Codeunit.Run(99999999);
        Observer.ObserveError('direct codeunit statement');
        Observer.Expect('direct codeunit statement|text', 'You tried to invoke the CodeUnit object with the ID 99999999 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('direct codeunit statement|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Direct_Codeunit_Guarded()
    var
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        ClearLastError();
        asserterror Ok := Codeunit.Run(99999999);
        Observer.ObserveError('direct codeunit guarded');
        Observer.Expect('direct codeunit guarded|text', 'You tried to invoke the CodeUnit object with the ID 99999999 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('direct codeunit guarded|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Direct_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ClearLastError();
        asserterror Report.Run(99999999);
        Observer.ObserveError('direct report');
        Observer.Expect('direct report|text', 'You tried to invoke the Report object with the ID 99999999 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('direct report|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Direct_Page()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ClearLastError();
        asserterror Page.Run(99999999);
        Observer.ObserveError('direct page');
        Observer.Expect('direct page|text', 'You tried to invoke the Page object with the ID 99999999 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('direct page|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Direct_XmlPort()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ClearLastError();
        asserterror Xmlport.Run(99999999);
        Observer.ObserveError('direct xmlport');
        Observer.Expect('direct xmlport|text', 'You tried to invoke the XmlPort object with the ID 99999999 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('direct xmlport|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Direct_Query()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        ClearLastError();
        TempBlob.CreateOutStream(OutS);
        asserterror Query.SaveAsXml(99999999, OutS);
        Observer.ObserveError('direct query');
        Observer.Expect('direct query|text', 'You tried to invoke the Query object with the ID 99999999 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('direct query|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    // ---- a local procedure of the test codeunit makes the call ----

    [Test]
    procedure Local_Codeunit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ClearLastError();
        asserterror LocalRunMissingCodeunit(99999999);
        Observer.ObserveError('local codeunit');
        Observer.Expect('local codeunit|text', 'You tried to invoke the CodeUnit object with the ID 99999999 from the object MOC Missing Caller Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('local codeunit|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Local_Report()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ClearLastError();
        asserterror LocalRunMissingReport(99999999);
        Observer.ObserveError('local report');
        Observer.Expect('local report|text', 'You tried to invoke the Report object with the ID 99999999 from the object MOC Missing Caller Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('local report|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    // ---- a helper codeunit makes the call ----

    [Test]
    procedure Helper_All()
    var
        Observer: Codeunit "Probe Observer";
        Inner: Codeunit "MOC Inner";
        Ok: Boolean;
    begin
        ClearLastError();
        asserterror Inner.RunMissingCodeunit(99999999);
        Observer.ObserveError('helper codeunit statement');
        ClearLastError();
        asserterror Ok := Inner.RunMissingCodeunitGuarded(99999999);
        Observer.ObserveError('helper codeunit guarded');
        ClearLastError();
        asserterror Inner.RunMissingReport(99999999);
        Observer.ObserveError('helper report');
        ClearLastError();
        asserterror Inner.RunMissingPage(99999999);
        Observer.ObserveError('helper page');
        ClearLastError();
        asserterror Inner.RunMissingXmlPort(99999999);
        Observer.ObserveError('helper xmlport');
        ClearLastError();
        asserterror Inner.SaveMissingQuery(99999999);
        Observer.ObserveError('helper query');
        Observer.Expect('helper codeunit statement|text', 'You tried to invoke the CodeUnit object with the ID 99999999 from the object MOC Missing Caller Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('helper codeunit statement|code', 'AL:MetadataNotFound');
        Observer.Expect('helper codeunit guarded|text', 'You tried to invoke the CodeUnit object with the ID 99999999 from the object MOC Missing Caller Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('helper codeunit guarded|code', 'AL:MetadataNotFound');
        Observer.Expect('helper report|text', 'You tried to invoke the Report object with the ID 99999999 from the object MOC Missing Caller Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('helper report|code', 'AL:MetadataNotFound');
        Observer.Expect('helper page|text', 'You tried to invoke the Page object with the ID 99999999 from the object MOC Missing Caller Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('helper page|code', 'AL:MetadataNotFound');
        Observer.Expect('helper xmlport|text', 'You tried to invoke the XmlPort object with the ID 99999999 from the object MOC Missing Caller Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('helper xmlport|code', 'AL:MetadataNotFound');
        Observer.Expect('helper query|text', 'You tried to invoke the Query object with the ID 99999999 from the object MOC Missing Caller Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('helper query|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    // ---- nested: the test calls Outer, Outer calls Inner, Inner makes the call ----

    [Test]
    procedure Nested_All()
    var
        Observer: Codeunit "Probe Observer";
        Outer: Codeunit "MOC Outer";
        Ok: Boolean;
    begin
        ClearLastError();
        asserterror Outer.RunMissingCodeunit(99999999);
        Observer.ObserveError('nested codeunit statement');
        ClearLastError();
        asserterror Ok := Outer.RunMissingCodeunitGuarded(99999999);
        Observer.ObserveError('nested codeunit guarded');
        ClearLastError();
        asserterror Outer.RunMissingReport(99999999);
        Observer.ObserveError('nested report');
        ClearLastError();
        asserterror Outer.RunMissingPage(99999999);
        Observer.ObserveError('nested page');
        ClearLastError();
        asserterror Outer.RunMissingXmlPort(99999999);
        Observer.ObserveError('nested xmlport');
        ClearLastError();
        asserterror Outer.SaveMissingQuery(99999999);
        Observer.ObserveError('nested query');
        Observer.Expect('nested codeunit statement|text', 'You tried to invoke the CodeUnit object with the ID 99999999 from the object MOC Outer. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('nested codeunit statement|code', 'AL:MetadataNotFound');
        Observer.Expect('nested codeunit guarded|text', 'You tried to invoke the CodeUnit object with the ID 99999999 from the object MOC Outer. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('nested codeunit guarded|code', 'AL:MetadataNotFound');
        Observer.Expect('nested report|text', 'You tried to invoke the Report object with the ID 99999999 from the object MOC Outer. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('nested report|code', 'AL:MetadataNotFound');
        Observer.Expect('nested page|text', 'You tried to invoke the Page object with the ID 99999999 from the object MOC Outer. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('nested page|code', 'AL:MetadataNotFound');
        Observer.Expect('nested xmlport|text', 'You tried to invoke the XmlPort object with the ID 99999999 from the object MOC Outer. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('nested xmlport|code', 'AL:MetadataNotFound');
        Observer.Expect('nested query|text', 'You tried to invoke the Query object with the ID 99999999 from the object MOC Outer. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('nested query|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    // ---- four deep: the test calls Top, Top calls Outer, Outer calls Inner, Inner makes the call ----

    [Test]
    procedure Deep_All()
    var
        Observer: Codeunit "Probe Observer";
        Top: Codeunit "MOC Top";
    begin
        ClearLastError();
        asserterror Top.RunMissingCodeunit(99999999);
        Observer.ObserveError('deep codeunit');
        ClearLastError();
        asserterror Top.RunMissingReport(99999999);
        Observer.ObserveError('deep report');
        Observer.Expect('deep codeunit|text', 'You tried to invoke the CodeUnit object with the ID 99999999 from the object MOC Outer. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('deep codeunit|code', 'AL:MetadataNotFound');
        Observer.Expect('deep report|text', 'You tried to invoke the Report object with the ID 99999999 from the object MOC Outer. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('deep report|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    // ---- a helper codeunit's local procedure makes the call ----

    [Test]
    procedure HelperLocal_Codeunit()
    var
        Observer: Codeunit "Probe Observer";
        Inner: Codeunit "MOC Inner";
    begin
        ClearLastError();
        asserterror Inner.RunMissingCodeunitViaLocal(99999999);
        Observer.ObserveError('helper local codeunit');
        Observer.Expect('helper local codeunit|text', 'You tried to invoke the CodeUnit object with the ID 99999999 from the object MOC Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('helper local codeunit|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    // ---- an event subscriber makes the call ----

    [Test]
    procedure Subscriber_Codeunit()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "MOC Publisher";
    begin
        ClearLastError();
        asserterror Publisher.Raise(99999999);
        Observer.ObserveError('subscriber codeunit');
        Observer.Expect('subscriber codeunit|text', 'You tried to invoke the CodeUnit object with the ID 99999999 from the object MOC Publisher. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('subscriber codeunit|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    // ---- a table trigger makes the call ----

    [Test]
    procedure TableTrigger_Codeunit()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "MOC Row";
    begin
        ClearLastError();
        Row.Id := 1;
        asserterror Row.Insert(true);
        Observer.ObserveError('table trigger codeunit');
        Observer.Expect('table trigger codeunit|text', 'You tried to invoke the CodeUnit object with the ID 99999999 from the object MOC Missing Caller Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('table trigger codeunit|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    // ---- an interface method makes the call ----

    [Test]
    procedure Interface_Codeunit()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "MOC Impl";
        Runner: Interface "MOC Missing Runner";
    begin
        ClearLastError();
        Runner := Impl;
        asserterror Runner.RunMissing(99999999);
        Observer.ObserveError('interface codeunit');
        Observer.Expect('interface codeunit|text', 'You tried to invoke the CodeUnit object with the ID 99999999 from the object MOC Missing Caller Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('interface codeunit|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    // ---- the OnRun of a codeunit the test runs makes the call ----

    [Test]
    procedure OnRun_Codeunit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ClearLastError();
        asserterror Codeunit.Run(Codeunit::"MOC Run Missing OnRun");
        Observer.ObserveError('onrun codeunit');
        Observer.Expect('onrun codeunit|text', 'You tried to invoke the CodeUnit object with the ID 99999999 from the object MOC Missing Caller Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('onrun codeunit|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    local procedure LocalRunMissingCodeunit(Id: Integer)
    begin
        Codeunit.Run(Id);
    end;

    local procedure LocalRunMissingReport(Id: Integer)
    begin
        Report.Run(Id);
    end;

    // ---- the test method itself makes a call that is no run by id, or hands an xmlport a stream ----

    [Test]
    procedure Direct_RecordRefOpen()
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
    begin
        Initialize();

        ClearLastError();
        asserterror Ref.Open(99999999);
        Observer.ObserveError('direct recordref open');
        Observer.Expect('direct recordref open|text', 'You tried to invoke the Table object with the ID 99999999 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('direct recordref open|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Direct_RecordRefOpenTemporary()
    var
        Observer: Codeunit "Probe Observer";
        Ref: RecordRef;
    begin
        Initialize();

        ClearLastError();
        asserterror Ref.Open(99999999, true);
        Observer.ObserveError('direct recordref open temporary');
        Observer.Expect('direct recordref open temporary|text', 'You tried to invoke the Table object with the ID 99999999 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('direct recordref open temporary|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Direct_FilterPageBuilderAddTable()
    var
        Observer: Codeunit "Probe Observer";
        Builder: FilterPageBuilder;
    begin
        Initialize();

        ClearLastError();
        asserterror Builder.AddTable('T', 99999999);
        Observer.ObserveError('direct addtable');
        Observer.Expect('direct addtable|text', 'You tried to invoke the Table object with the ID 99999999 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('direct addtable|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Direct_XmlPortExport()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Initialize();

        ClearLastError();
        TempBlob.CreateOutStream(OutS);
        asserterror Xmlport.Export(99999999, OutS);
        Observer.ObserveError('direct xmlport export');
        Observer.Expect('direct xmlport export|text', 'You tried to invoke the XmlPort object with the ID 99999999 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('direct xmlport export|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Direct_XmlPortImport()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
    begin
        Initialize();

        ClearLastError();
        TempBlob.CreateInStream(InS);
        asserterror Xmlport.Import(99999999, InS);
        Observer.ObserveError('direct xmlport import');
        Observer.Expect('direct xmlport import|text', 'You tried to invoke the XmlPort object with the ID 99999999 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('direct xmlport import|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Direct_ReportRunModal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ClearLastError();
        asserterror Report.RunModal(99999999);
        Observer.ObserveError('direct report runmodal');
        Observer.Expect('direct report runmodal|text', 'You tried to invoke the Report object with the ID 99999999 from the object Test Runner - Mgt. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('direct report runmodal|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    // ---- one frame between the test method and the call: a table, a trigger of another object, a handler, a subscriber ----

    [Test]
    procedure Helper_RecordRefOpen()
    var
        Observer: Codeunit "Probe Observer";
        Inner: Codeunit "MOC Inner";
    begin
        Initialize();

        ClearLastError();
        asserterror Inner.OpenMissingTable(99999999);
        Observer.ObserveError('helper recordref open');
        Observer.Expect('helper recordref open|text', 'You tried to invoke the Table object with the ID 99999999 from the object MOC Missing Caller Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('helper recordref open|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Helper_FilterPageBuilderAddTable()
    var
        Observer: Codeunit "Probe Observer";
        Inner: Codeunit "MOC Inner";
    begin
        Initialize();

        ClearLastError();
        asserterror Inner.AddMissingTable(99999999);
        Observer.ObserveError('helper addtable');
        Observer.Expect('helper addtable|text', 'You tried to invoke the Table object with the ID 99999999 from the object MOC Missing Caller Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('helper addtable|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Local_RecordRefOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ClearLastError();
        asserterror LocalOpenMissingTable(99999999);
        Observer.ObserveError('local recordref open');
        Observer.Expect('local recordref open|text', 'You tried to invoke the Table object with the ID 99999999 from the object MOC Missing Caller Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('local recordref open|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure PageTrigger_Codeunit()
    var
        Observer: Codeunit "Probe Observer";
        CardPage: TestPage "MOC Open Page";
    begin
        Initialize();

        ClearLastError();
        asserterror CardPage.OpenView();
        Observer.ObserveError('page trigger codeunit');
        Observer.Expect('page trigger codeunit|text', 'You tried to invoke the CodeUnit object with the ID 99999999 from the object MOC Open Page. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('page trigger codeunit|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure PageAction_Codeunit()
    var
        Observer: Codeunit "Probe Observer";
        CardPage: TestPage "MOC Page";
    begin
        Initialize();

        ClearLastError();
        CardPage.OpenView();
        asserterror CardPage.RunMissing.Invoke();
        Observer.ObserveError('page action codeunit');
        Observer.Expect('page action codeunit|text', 'You tried to invoke the CodeUnit object with the ID 99999999 from the object MOC Page. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('page action codeunit|code', 'TestWrapped:AL');
        Observer.Verify();
    end;

    [Test]
    procedure ReportTrigger_Codeunit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ClearLastError();
        asserterror Report.Run(Report::"MOC Report");
        Observer.ObserveError('report trigger codeunit');
        Observer.Expect('report trigger codeunit|text', 'You tried to invoke the CodeUnit object with the ID 99999999 from the object MOC Report. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('report trigger codeunit|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPortTrigger_Codeunit()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Initialize();

        ClearLastError();
        TempBlob.CreateOutStream(OutS);
        asserterror Xmlport.Export(Xmlport::"MOC XmlPort", OutS);
        Observer.ObserveError('xmlport trigger codeunit');
        Observer.Expect('xmlport trigger codeunit|text', 'You tried to invoke the CodeUnit object with the ID 99999999 from the object MOC XmlPort. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('xmlport trigger codeunit|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunMissingHandler')]
    procedure Handler_Codeunit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ClearLastError();
        asserterror Message('MOC');
        Observer.ObserveError('handler codeunit');
        Observer.Expect('handler codeunit|text', 'You tried to invoke the CodeUnit object with the ID 99999999 from the object MOC Missing Caller Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('handler codeunit|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure OwnSubscriber_Codeunit()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ClearLastError();
        asserterror OnRunMissingFromTest(99999999);
        Observer.ObserveError('own subscriber codeunit');
        Observer.Expect('own subscriber codeunit|text', 'You tried to invoke the CodeUnit object with the ID 99999999 from the object MOC Missing Caller Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('own subscriber codeunit|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [MessageHandler]
    procedure RunMissingHandler(Msg: Text[1024])
    begin
        Codeunit.Run(99999999);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRunMissingFromTest(Id: Integer)
    begin
    end;

    local procedure LocalOpenMissingTable(Id: Integer)
    var
        Ref: RecordRef;
    begin
        Ref.Open(Id);
    end;

    // ---- the same callers with an attribute, a try function, a report, another trigger or another way in ----

    [Test]
    procedure Nested_ReportObsolete()
    var
        Observer: Codeunit "Probe Observer";
        Outer: Codeunit "MOC Outer";
    begin
        Initialize();

        ClearLastError();
        asserterror Outer.RunMissingReportObsolete(99999999);
        Observer.ObserveError('nested report obsolete');
        Observer.Expect('nested report obsolete|text', 'You tried to invoke the Report object with the ID 99999999 from the object MOC Outer. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('nested report obsolete|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Nested_ReportTryFunction()
    var
        Observer: Codeunit "Probe Observer";
        Outer: Codeunit "MOC Outer";
    begin
        Initialize();

        ClearLastError();
        asserterror Outer.TryRunMissingReport(99999999);
        Observer.ObserveError('nested report try function');
        Observer.Expect('nested report try function|text', 'You tried to invoke the Report object with the ID 99999999 from the object MOC Outer. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('nested report try function|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure HelperLocal_Report()
    var
        Observer: Codeunit "Probe Observer";
        Inner: Codeunit "MOC Inner";
    begin
        Initialize();

        ClearLastError();
        asserterror Inner.RunMissingReportViaLocal(99999999);
        Observer.ObserveError('helper local report');
        Observer.Expect('helper local report|text', 'You tried to invoke the Report object with the ID 99999999 from the object MOC Inner. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('helper local report|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure Subscriber_CodeunitObsolete()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "MOC Publisher";
    begin
        Initialize();

        ClearLastError();
        asserterror Publisher.RaiseMissingRunObsolete(99999999);
        Observer.ObserveError('subscriber codeunit obsolete');
        Observer.Expect('subscriber codeunit obsolete|text', 'You tried to invoke the CodeUnit object with the ID 99999999 from the object MOC Publisher. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('subscriber codeunit obsolete|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure OwnSubscriber_RecordRefOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ClearLastError();
        asserterror OnOpenMissingFromTest(99999999);
        Observer.ObserveError('own subscriber recordref open');
        Observer.Expect('own subscriber recordref open|text', 'You tried to invoke the Table object with the ID 99999999 from the object MOC Missing Caller Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('own subscriber recordref open|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure PageAction_CodeunitGuarded()
    var
        Observer: Codeunit "Probe Observer";
        CardPage: TestPage "MOC Page";
    begin
        Initialize();

        ClearLastError();
        CardPage.OpenView();
        asserterror CardPage.RunMissingGuarded.Invoke();
        Observer.ObserveError('page action codeunit guarded');
        Observer.Expect('page action codeunit guarded|text', 'You tried to invoke the CodeUnit object with the ID 99999999 from the object MOC Page. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('page action codeunit guarded|code', 'TestWrapped:AL');
        Observer.Verify();
    end;

    [Test]
    procedure PageAction_Report()
    var
        Observer: Codeunit "Probe Observer";
        CardPage: TestPage "MOC Page";
    begin
        Initialize();

        ClearLastError();
        CardPage.OpenView();
        asserterror CardPage.RunMissingReport.Invoke();
        Observer.ObserveError('page action report');
        Observer.Expect('page action report|text', 'You tried to invoke the Report object with the ID 99999999 from the object MOC Page. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('page action report|code', 'TestWrapped:AL');
        Observer.Verify();
    end;

    [Test]
    procedure PageAction_LocalProcedure()
    var
        Observer: Codeunit "Probe Observer";
        CardPage: TestPage "MOC Page";
    begin
        Initialize();

        ClearLastError();
        CardPage.OpenView();
        asserterror CardPage.RunMissingViaProcedure.Invoke();
        Observer.ObserveError('page action local procedure');
        Observer.Expect('page action local procedure|text', 'You tried to invoke the CodeUnit object with the ID 99999999 from the object MOC Page. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('page action local procedure|code', 'TestWrapped:AL');
        Observer.Verify();
    end;

    [Test]
    procedure PageTrigger_Part()
    var
        Observer: Codeunit "Probe Observer";
        HostPage: TestPage "MOC Host Page";
    begin
        Initialize();

        ClearLastError();
        asserterror HostPage.OpenView();
        Observer.ObserveError('page trigger part');
        Observer.Expect('page trigger part|text', 'You tried to invoke the CodeUnit object with the ID 99999999 from the object MOC Part Page. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('page trigger part|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure ReportTrigger_ReportVariable()
    var
        Observer: Codeunit "Probe Observer";
        MocReport: Report "MOC Report";
    begin
        Initialize();

        ClearLastError();
        asserterror MocReport.Run();
        Observer.ObserveError('report trigger variable');
        Observer.Expect('report trigger variable|text', 'You tried to invoke the CodeUnit object with the ID 99999999 from the object MOC Report. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('report trigger variable|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure ReportTrigger_OnPostReport()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ClearLastError();
        asserterror Report.Run(Report::"MOC Post Report");
        Observer.ObserveError('report trigger onpostreport');
        Observer.Expect('report trigger onpostreport|text', 'You tried to invoke the CodeUnit object with the ID 99999999 from the object MOC Post Report. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('report trigger onpostreport|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPortTrigger_Import()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
        OutS: OutStream;
    begin
        Initialize();

        ClearLastError();
        TempBlob.CreateOutStream(OutS);
        OutS.WriteText('<Root/>');
        TempBlob.CreateInStream(InS);
        asserterror Xmlport.Import(Xmlport::"MOC XmlPort", InS);
        Observer.ObserveError('xmlport trigger import');
        Observer.Expect('xmlport trigger import|text', 'You tried to invoke the CodeUnit object with the ID 99999999 from the object MOC XmlPort. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('xmlport trigger import|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunMissingConfirmHandler')]
    procedure Handler_CodeunitConfirm()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ClearLastError();
        asserterror if Confirm('MOC') then;
        Observer.ObserveError('handler codeunit confirm');
        Observer.Expect('handler codeunit confirm|text', 'You tried to invoke the CodeUnit object with the ID 99999999 from the object MOC Missing Caller Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('handler codeunit confirm|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OpenMissingHandler')]
    procedure Handler_RecordRefOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ClearLastError();
        asserterror Message('MOC');
        Observer.ObserveError('handler recordref open');
        Observer.Expect('handler recordref open|text', 'You tried to invoke the Table object with the ID 99999999 from the object MOC Missing Caller Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('handler recordref open|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('RunMissingLocalHandler')]
    procedure Handler_LocalProcedure()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        ClearLastError();
        asserterror Message('MOC');
        Observer.ObserveError('handler local procedure');
        Observer.Expect('handler local procedure|text', 'You tried to invoke the CodeUnit object with the ID 99999999 from the object MOC Missing Caller Tests. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('handler local procedure|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    [ConfirmHandler]
    procedure RunMissingConfirmHandler(Question: Text[1024]; var Reply: Boolean)
    begin
        Codeunit.Run(99999999);
    end;

    [MessageHandler]
    procedure OpenMissingHandler(Msg: Text[1024])
    var
        Ref: RecordRef;
    begin
        Ref.Open(99999999);
    end;

    [MessageHandler]
    procedure RunMissingLocalHandler(Msg: Text[1024])
    begin
        LocalRunMissingFromHandler();
    end;

    local procedure LocalRunMissingFromHandler()
    begin
        Codeunit.Run(99999999);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnOpenMissingFromTest(Id: Integer)
    begin
    end;

    [Test]
    procedure Deep_CodeunitObsolete()
    var
        Observer: Codeunit "Probe Observer";
        Top: Codeunit "MOC Top";
    begin
        Initialize();

        ClearLastError();
        asserterror Top.RunMissingCodeunitObsolete(99999999);
        Observer.ObserveError('deep codeunit obsolete');
        Observer.Expect('deep codeunit obsolete|text', 'You tried to invoke the CodeUnit object with the ID 99999999 from the object MOC Outer. An object with that ID does not exist in the current application compiled with emit version n.');
        Observer.Expect('deep codeunit obsolete|code', 'AL:MetadataNotFound');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Row: Record "MOC Row";
    begin
        Row.DeleteAll();
    end;
}
