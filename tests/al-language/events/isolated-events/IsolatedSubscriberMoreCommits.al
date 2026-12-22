// Probe: more kinds of platform commit inside a failing isolated event subscriber (AL Runner issue 10987, pull request 10992)
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-events-isolated
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-transactiontype-property
// Scope: in-scope
// Fixtures used: ALT Blob (60008); table 69622 "TxB Row" (events/isolated-events/IsolatedCommitBoundaries.al); own codeunits 69661 (tests),
//   69662 (publisher), 69663 (subscriber), 69664 (the codeunit the subscriber runs), 69665 (seeding under TransactionModel::None), xmlport
//   69660, page 69660, reports 69660 to 69664; Probe Observer (69160)
// Companion of codeunits/IsolatedSubscriberWriteKinds.al and of the cells of AL Commit(), used Codeunit.Run, static import, Update report and
//   StartSession.
// Every cell starts with rows 1, 2 and 3 committed (Source 'caller') and no pending write at the raise. The subscriber does the kind, which
//   writes row 30, inserts row 20 and raises; the K cell of a kind does the same without the Error. "rows" lists the rows the cell can leave
//   (1, 2, 3, 20, 30) that exist, each with its Source.
//   I1 a used instance import (XmlPortVar.SetSource; if XmlPortVar.Import() then;). I2 the statement form.
//   Q1 a report with TransactionType = Snapshot. Q2 with Browse. Q3 a report with a request page, answered by a RequestPageHandler, no
//     TransactionType. Q4 the same with Update.
//   N1 to N4 are tests with TransactionModel::None, the rows seeded as in every test by a used Codeunit.Run: N1 a statement Codeunit.Run, N2 a
//     statement Xmlport.Import, N3 a page action invoked on a TestPage, N4 a report.
// An error of BC's own is observed as the last error, not trapped away.
// MEASURED by a CI run of an earlier head, the same on BC 27.5, 28.5 and 29.0: I1, I2, Q3 and Q4 and their controls as written (I1, Q3 and Q4
//   leave row 30, I2 does not); Q1, Q2 and their controls raise the refusal of a write for the transaction type; N1 to N4 leave neither row 20
//   nor row 30 after the Error, and both without it.
// PREDICTED, not measured yet: the rows of Q1, Q2 and their controls (that run stopped at the last error).
// BC versions: 27.5, 28.5, 29.0

// local object: the isolated event.
codeunit 69662 "TxB Ic Publisher"
{
    procedure Raise(Scenario: Code[10])
    begin
        OnCell(Scenario);
    end;

    [IntegrationEvent(false, false, true)]
    local procedure OnCell(Scenario: Code[10])
    begin
    end;
}

// local object: the subscriber under test. A scenario that starts with K is the control without the Error.
codeunit 69663 "TxB Ic Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"TxB Ic Publisher", 'OnCell', '', false, false)]
    local procedure OnCell(Scenario: Code[10])
    var
        Kind: Code[10];
    begin
        Kind := Scenario;
        if CopyStr(Scenario, 1, 1) = 'K' then
            Kind := CopyStr(Scenario, 2);
        case Kind of
            'I1':
                Import(true);
            'I2':
                Import(false);
            'Q1':
                Report.Run(Report::"TxB Ic Snapshot Report");
            'Q2':
                Report.Run(Report::"TxB Ic Browse Report");
            'Q3':
                Report.Run(Report::"TxB Ic Req Report");
            'Q4':
                Report.Run(Report::"TxB Ic Req Update Report");
            'N1':
                Codeunit.Run(Codeunit::"TxB Ic X30");
            'N2':
                StaticImport();
            'N3':
                InvokeAction();
            'N4':
                Report.Run(Report::"TxB Ic Plain Report");
            else
                Error('unknown scenario %1', Scenario);
        end;
        Ins(20);
        if CopyStr(Scenario, 1, 1) <> 'K' then
            Error('txb ic subscriber fails');
    end;

    local procedure Import(Used: Boolean)
    var
        Payload: Record "ALT Blob" temporary;
        Rows: XmlPort "TxB Ic XmlPort";
        InStr: InStream;
    begin
        OpenPayload(Payload, InStr);
        Rows.SetSource(InStr);
        if Used then begin
            if Rows.Import() then;
        end else
            Rows.Import();
    end;

    local procedure StaticImport()
    var
        Payload: Record "ALT Blob" temporary;
        InStr: InStream;
    begin
        OpenPayload(Payload, InStr);
        Xmlport.Import(Xmlport::"TxB Ic XmlPort", InStr);
    end;

    local procedure OpenPayload(var Payload: Record "ALT Blob" temporary; var InStr: InStream)
    var
        OutStr: OutStream;
    begin
        Payload.Code := 'TMP';
        Payload.Insert();
        Payload.Data.CreateOutStream(OutStr);
        OutStr.WriteText('<?xml version="1.0" encoding="UTF-8"?><Rows><Row><EntryNo>30</EntryNo><Source>import</Source></Row></Rows>');
        Payload.Data.CreateInStream(InStr);
    end;

    local procedure InvokeAction()
    var
        Card: TestPage "TxB Ic Card";
    begin
        Card.OpenView();
        Card.WriteRow.Invoke();
        Card.Close();
    end;

    local procedure Ins(EntryNo: Integer)
    var
        Row: Record "TxB Row";
    begin
        Row."Entry No." := EntryNo;
        Row.Source := 'subscriber';
        Row.Insert();
    end;
}

// local object: imports rows into "TxB Row".
xmlport 69660 "TxB Ic XmlPort"
{
    Direction = Import;
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Rows)
        {
            tableelement(Row; "TxB Row")
            {
                fieldelement(EntryNo; Row."Entry No.") { }
                fieldelement(Source; Row.Source) { }
            }
        }
    }
}

// local object: inserts row 30.
codeunit 69664 "TxB Ic X30"
{
    trigger OnRun()
    var
        Row: Record "TxB Row";
    begin
        Row."Entry No." := 30;
        Row.Source := 'run';
        Row.Insert();
    end;
}

// local object: the rows 1, 2 and 3.
codeunit 69665 "TxB Ic Seeder"
{
    trigger OnRun()
    var
        Row: Record "TxB Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := 1 to 3 do begin
            Row."Entry No." := i;
            Row.Source := 'caller';
            Row.Insert();
        end;
    end;
}

// local object: a page whose action inserts row 30.
page 69660 "TxB Ic Card"
{
    PageType = Card;

    actions
    {
        area(Processing)
        {
            action(WriteRow)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Row: Record "TxB Row";
                begin
                    Row."Entry No." := 30;
                    Row.Source := 'page';
                    Row.Insert();
                end;
            }
        }
    }
}

// local object: inserts row 30; TransactionType Snapshot.
report 69660 "TxB Ic Snapshot Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;
    TransactionType = Snapshot;

    dataset
    {
        dataitem(Loop; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            trigger OnAfterGetRecord()
            var
                Row: Record "TxB Row";
            begin
                Row."Entry No." := 30;
                Row.Source := 'report';
                Row.Insert();
            end;
        }
    }
}

// local object: inserts row 30; TransactionType Browse.
report 69661 "TxB Ic Browse Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;
    TransactionType = Browse;

    dataset
    {
        dataitem(Loop; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            trigger OnAfterGetRecord()
            var
                Row: Record "TxB Row";
            begin
                Row."Entry No." := 30;
                Row.Source := 'report';
                Row.Insert();
            end;
        }
    }
}

// local object: inserts row 30; a request page, no TransactionType.
report 69662 "TxB Ic Req Report"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Loop; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            trigger OnAfterGetRecord()
            var
                Row: Record "TxB Row";
            begin
                Row."Entry No." := 30;
                Row.Source := 'report';
                Row.Insert();
            end;
        }
    }
}

// local object: inserts row 30; a request page, TransactionType Update.
report 69663 "TxB Ic Req Update Report"
{
    ProcessingOnly = true;
    TransactionType = Update;

    dataset
    {
        dataitem(Loop; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            trigger OnAfterGetRecord()
            var
                Row: Record "TxB Row";
            begin
                Row."Entry No." := 30;
                Row.Source := 'report';
                Row.Insert();
            end;
        }
    }
}

// local object: inserts row 30; no request page, no TransactionType.
report 69664 "TxB Ic Plain Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Loop; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            trigger OnAfterGetRecord()
            var
                Row: Record "TxB Row";
            begin
                Row."Entry No." := 30;
                Row.Source := 'report';
                Row.Insert();
            end;
        }
    }
}

codeunit 69661 "TxB Ic Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure IsolatedSubscriber_UsedInstanceImport()
    // CLAIM: (I1) In the failing isolated subscriber, a used instance import of row 30, insert 20, Error: row 30 stays and row 20 is rolled
    //   back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('I1', Observer);
        Observer.Expect('last error', 'txb ic subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,30=import');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_UsedInstanceImport_Control()
    // CLAIM: (KI1) The control of I1 without the Error: a used instance import of row 30, insert 20: rows 20 and 30 stay and there is no
    //   last error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('KI1', Observer);
        Observer.Expect('last error', '');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,20=subscriber,30=import');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_StatementInstanceImport()
    // CLAIM: (I2) In the failing isolated subscriber, an instance import of row 30 as a statement, insert 20, Error: rows 20 and 30 are
    //   rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('I2', Observer);
        Observer.Expect('last error', 'txb ic subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_StatementInstanceImport_Control()
    // CLAIM: (KI2) The control of I2 without the Error: an instance import of row 30 as a statement, insert 20: rows 20 and 30 stay and
    //   there is no last error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('KI2', Observer);
        Observer.Expect('last error', '');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,20=subscriber,30=import');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_SnapshotReport()
    // CLAIM: (Q1) In the failing isolated subscriber, a Snapshot report that inserts row 30: the insert is refused for the transaction
    //   type, and no row is left.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('Q1', Observer);
        Observer.Expect('last error', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('rows', '1=caller,2=caller,3=caller');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_SnapshotReport_Control()
    // CLAIM: (KQ1) The control of Q1 without the Error: the Snapshot report is refused the insert the same way, and no row is left.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('KQ1', Observer);
        Observer.Expect('last error', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('rows', '1=caller,2=caller,3=caller');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_BrowseReport()
    // CLAIM: (Q2) In the failing isolated subscriber, a Browse report that inserts row 30: the insert is refused for the transaction type,
    //   and no row is left.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('Q2', Observer);
        Observer.Expect('last error', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('rows', '1=caller,2=caller,3=caller');
        Observer.Verify();
    end;

    [Test]
    procedure IsolatedSubscriber_BrowseReport_Control()
    // CLAIM: (KQ2) The control of Q2 without the Error: the Browse report is refused the insert the same way, and no row is left.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('KQ2', Observer);
        Observer.Expect('last error', 'Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.');
        Observer.Expect('rows', '1=caller,2=caller,3=caller');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqPageHandler')]
    procedure IsolatedSubscriber_RequestPageReport()
    // CLAIM: (Q3) In the failing isolated subscriber, a report with a request page that inserts row 30, insert 20, Error: row 30 stays and
    //   row 20 is rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('Q3', Observer);
        Observer.Expect('last error', 'txb ic subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,30=report');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqPageHandler')]
    procedure IsolatedSubscriber_RequestPageReport_Control()
    // CLAIM: (KQ3) The control of Q3 without the Error: a report with a request page that inserts row 30, insert 20: rows 20 and 30 stay
    //   and there is no last error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('KQ3', Observer);
        Observer.Expect('last error', '');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,20=subscriber,30=report');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqUpdatePageHandler')]
    procedure IsolatedSubscriber_RequestPageUpdateReport()
    // CLAIM: (Q4) In the failing isolated subscriber, an Update report with a request page that inserts row 30, insert 20, Error: row 30
    //   stays and row 20 is rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('Q4', Observer);
        Observer.Expect('last error', 'txb ic subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,30=report');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReqUpdatePageHandler')]
    procedure IsolatedSubscriber_RequestPageUpdateReport_Control()
    // CLAIM: (KQ4) The control of Q4 without the Error: an Update report with a request page that inserts row 30, insert 20: rows 20 and 30
    //   stay and there is no last error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('KQ4', Observer);
        Observer.Expect('last error', '');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,20=subscriber,30=report');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure IsolatedSubscriber_None_StatementRun()
    // CLAIM: (N1) In the failing isolated subscriber under TransactionModel::None, a statement Codeunit.Run that inserts row 30, insert 20,
    //   Error: rows 20 and 30 are both rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('N1', Observer);
        Observer.Expect('last error', 'txb ic subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure IsolatedSubscriber_None_StatementRun_Control()
    // CLAIM: (KN1) The control of N1 without the Error: under TransactionModel::None, a statement Codeunit.Run that inserts row 30, insert
    //   20: rows 20 and 30 stay and there is no last error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('KN1', Observer);
        Observer.Expect('last error', '');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,20=subscriber,30=run');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure IsolatedSubscriber_None_StatementImport()
    // CLAIM: (N2) In the failing isolated subscriber under TransactionModel::None, a statement Xmlport.Import of row 30, insert 20, Error:
    //   rows 20 and 30 are both rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('N2', Observer);
        Observer.Expect('last error', 'txb ic subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure IsolatedSubscriber_None_StatementImport_Control()
    // CLAIM: (KN2) The control of N2 without the Error: under TransactionModel::None, a statement Xmlport.Import of row 30, insert 20: rows
    //   20 and 30 stay and there is no last error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('KN2', Observer);
        Observer.Expect('last error', '');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,20=subscriber,30=import');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure IsolatedSubscriber_None_PageAction()
    // CLAIM: (N3) In the failing isolated subscriber under TransactionModel::None, a page action that inserts row 30, insert 20, Error:
    //   rows 20 and 30 are both rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('N3', Observer);
        Observer.Expect('last error', 'txb ic subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure IsolatedSubscriber_None_PageAction_Control()
    // CLAIM: (KN3) The control of N3 without the Error: under TransactionModel::None, a page action that inserts row 30, insert 20: rows 20
    //   and 30 stay and there is no last error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('KN3', Observer);
        Observer.Expect('last error', '');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,20=subscriber,30=page');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure IsolatedSubscriber_None_Report()
    // CLAIM: (N4) In the failing isolated subscriber under TransactionModel::None, a report that inserts row 30, insert 20, Error: rows 20
    //   and 30 are both rolled back.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('N4', Observer);
        Observer.Expect('last error', 'txb ic subscriber fails');
        Observer.Expect('rows', '1=caller,2=caller,3=caller');
        Observer.Verify();
    end;

    [Test]
    [TransactionModel(TransactionModel::None)]
    procedure IsolatedSubscriber_None_Report_Control()
    // CLAIM: (KN4) The control of N4 without the Error: under TransactionModel::None, a report that inserts row 30, insert 20: rows 20 and
    //   30 stay and there is no last error.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RaiseAndObserve('KN4', Observer);
        Observer.Expect('last error', '');
        Observer.Expect('rows', '1=caller,2=caller,3=caller,20=subscriber,30=report');
        Observer.Verify();
    end;

    local procedure RaiseAndObserve(Scenario: Code[10]; var Observer: Codeunit "Probe Observer")
    var
        Publisher: Codeunit "TxB Ic Publisher";
    begin
        ClearLastError();
        Publisher.Raise(Scenario);
        Observer.Observe('last error', GetLastErrorText());
        Observer.Observe('rows', Rows());
    end;

    // Every test starts here: rows 1, 2 and 3, committed. The seeding is a used Codeunit.Run, which begins and commits a transaction of its
    // own, so it works in the TransactionModel::None tests too, where the test itself may not write.
    local procedure Initialize()
    begin
        if not Codeunit.Run(Codeunit::"TxB Ic Seeder") then
            Error(GetLastErrorText());
    end;

    local procedure Rows(): Text
    var
        Listed: Text;
    begin
        AddRow(Listed, 1);
        AddRow(Listed, 2);
        AddRow(Listed, 3);
        AddRow(Listed, 20);
        AddRow(Listed, 30);
        exit(Listed);
    end;

    local procedure AddRow(var Listed: Text; EntryNo: Integer)
    var
        Row: Record "TxB Row";
    begin
        if not Row.Get(EntryNo) then
            exit;
        if Listed <> '' then
            Listed += ',';
        Listed += Format(EntryNo) + '=' + Row.Source;
    end;

    [RequestPageHandler]
    procedure ReqPageHandler(var RequestPage: TestRequestPage "TxB Ic Req Report")
    begin
        RequestPage.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure ReqUpdatePageHandler(var RequestPage: TestRequestPage "TxB Ic Req Update Report")
    begin
        RequestPage.OK().Invoke();
    end;
}
