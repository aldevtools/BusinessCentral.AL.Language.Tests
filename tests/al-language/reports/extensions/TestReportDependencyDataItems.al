// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
// Scope: in-scope (Cloud-compatible)
// Fixtures used: XApp A report, XApp B owner, XApp C consumer; XApp A reports and report extensions 61102 and 61103, RPT Dependency
// Trace (61134), Probe Observer (69160); the consumer report extensions 69664 and 69665 below
// BC versions: 27.5+

codeunit 50898 "RPT Dependency Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Report_SaveAs_DependencyExtension_UsesOwnedDataItem()
    // CLAIM: A dependent extension sees the introducing extension's data item in triggers and in the XML dataset.
    var
        Data: Codeunit "Temp Blob";
        DataOut: OutStream;
    begin
        Initialize();
        Data.CreateOutStream(DataOut);
        if not Report.SaveAs(Report::"RPT Dependency Base", '', ReportFormat::Xml, DataOut) then
            Error('Report.SaveAs failed: %1', GetLastErrorText());
        AssertDependencyDataset(Data);
    end;

    [Test]
    procedure Report_SaveAs_RisingDependencyExtension_UsesOwnedDataItem()
    // CLAIM: A dependent extension with a higher object ID sees the introducing extension's data item in triggers and in the XML dataset.
    var
        Data: Codeunit "Temp Blob";
        DataOut: OutStream;
    begin
        Initialize();
        Data.CreateOutStream(DataOut);
        if not Report.SaveAs(Report::"RPT Dependency Rising Base", '', ReportFormat::Xml, DataOut) then
            Error('Report.SaveAs failed: %1', GetLastErrorText());
        AssertDependencyDataset(Data);
    end;

    local procedure AssertDependencyDataset(var Data: Codeunit "Temp Blob")
    var
        Trace: Codeunit "RPT Dependency Trace";
        DataIn: InStream;
        Line: Text;
        FoundColumn: Boolean;
    begin
        if Trace.Read() <> 'owner=2|dependent=2|before|footer|after=2|' then
            Error('Cross report observation: %1', Trace.Read());
        Data.CreateInStream(DataIn, TextEncoding::UTF8);
        while not DataIn.EOS() do begin
            DataIn.ReadText(Line);
            if StrPos(Line, '<Column name="DependentNo">2</Column>') > 0 then
                FoundColumn := true;
        end;
        if not FoundColumn then
            Error('The dependent column did not contain the owner row value.');
    end;

    local procedure Initialize()
    var
        Trace: Codeunit "RPT Dependency Trace";
    begin
        Trace.Reset();
    end;

    [Test]
    procedure Report_RunModalWithoutRequestPage_ModifyOfChildOfAddedItem_Observed()
    // CLAIM: Observation only, nothing is asserted yet: which modify() triggers of another app run on a data item that the report's own app adds beside a nested base item, and on its child, on a report variable with UseRequestPage(false) and RunModal.
    var
        Trace: Codeunit "RPT Dependency Trace";
        Observer: Codeunit "Probe Observer";
        NestedReport: Report "RPT Nested Proc Base";
    begin
        Initialize();
        NestedReport.UseRequestPage(false);
        NestedReport.RunModal();
        Observer.Observe('trace', Trace.Read());
        Observer.Finish();
    end;

    [Test]
    procedure Report_RunWithoutRequestPage_ModifyOfChildOfAddedItem_Observed()
    // CLAIM: Observation only, nothing is asserted yet: the same modify() triggers on a report variable with UseRequestPage(false) and Run.
    var
        Trace: Codeunit "RPT Dependency Trace";
        Observer: Codeunit "Probe Observer";
        NestedReport: Report "RPT Nested Proc Base";
    begin
        Initialize();
        NestedReport.UseRequestPage(false);
        NestedReport.Run();
        Observer.Observe('trace', Trace.Read());
        Observer.Finish();
    end;

    [Test]
    procedure Report_StaticRunModalWithoutRequestPage_ModifyOfChildOfAddedItem_Observed()
    // CLAIM: Observation only, nothing is asserted yet: the same modify() triggers on the static Report.RunModal with the request page off.
    var
        Trace: Codeunit "RPT Dependency Trace";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Report.RunModal(Report::"RPT Nested Proc Base", false);
        Observer.Observe('trace', Trace.Read());
        Observer.Finish();
    end;

    [Test]
    procedure Report_StaticRunWithoutRequestPage_ModifyOfChildOfAddedItem_Observed()
    // CLAIM: Observation only, nothing is asserted yet: the same modify() triggers on the static Report.Run with the request page off.
    var
        Trace: Codeunit "RPT Dependency Trace";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Report.Run(Report::"RPT Nested Proc Base", false);
        Observer.Observe('trace', Trace.Read());
        Observer.Finish();
    end;

    [Test]
    procedure Report_SaveAs_ColumnAndModifyOnChildOfAddedItem_Observed()
    // CLAIM: Observation only, nothing is asserted yet: the trigger trace and the XML dataset columns when another app modifies a data item that the report's own app adds beside a nested base item, and modifies and adds a column to its child.
    var
        Trace: Codeunit "RPT Dependency Trace";
        Observer: Codeunit "Probe Observer";
        Data: Codeunit "Temp Blob";
        DataOut: OutStream;
        DataIn: InStream;
        Line: Text;
        Columns: Text;
        Saved: Boolean;
    begin
        Initialize();
        Data.CreateOutStream(DataOut);
        Saved := Report.SaveAs(Report::"RPT Nested Data Base", '', ReportFormat::Xml, DataOut);
        Observer.Observe('saved', Format(Saved, 0, 9));
        if not Saved then
            Observer.ObserveError('saveAs');
        Data.CreateInStream(DataIn, TextEncoding::UTF8);
        while not DataIn.EOS() do begin
            DataIn.ReadText(Line);
            if StrPos(Line, '<Column name=') > 0 then
                Columns += DelChr(Line, '<', ' ');
        end;
        Observer.Observe('trace', Trace.Read());
        Observer.Observe('columns', Columns);
        Observer.Finish();
    end;
}

// local object: its modify() of a data item that the report's own app adds, and of that item's child, is under test.
reportextension 69664 "RPT Nested Proc Consumer" extends "RPT Nested Proc Base"
{
    dataset
    {
        modify(AddedHeader)
        {
            trigger OnBeforePreDataItem()
            var
                Trace: Codeunit "RPT Dependency Trace";
            begin
                Trace.Push('con.headerBeforePre');
            end;

            trigger OnAfterPreDataItem()
            var
                Trace: Codeunit "RPT Dependency Trace";
            begin
                Trace.Push('con.headerAfterPre');
            end;

            trigger OnBeforeAfterGetRecord()
            var
                Trace: Codeunit "RPT Dependency Trace";
            begin
                Trace.Push('con.headerBeforeAGR=' + Format(AddedHeader.Number));
            end;

            trigger OnAfterAfterGetRecord()
            var
                Trace: Codeunit "RPT Dependency Trace";
            begin
                Trace.Push('con.headerAfterAGR=' + Format(AddedHeader.Number));
            end;

            trigger OnBeforePostDataItem()
            var
                Trace: Codeunit "RPT Dependency Trace";
            begin
                Trace.Push('con.headerBeforePost');
            end;

            trigger OnAfterPostDataItem()
            var
                Trace: Codeunit "RPT Dependency Trace";
            begin
                Trace.Push('con.headerAfterPost');
            end;
        }
        modify(AddedLine)
        {
            trigger OnBeforePreDataItem()
            var
                Trace: Codeunit "RPT Dependency Trace";
            begin
                Trace.Push('con.lineBeforePre[' + AddedLine.GetFilter(Number) + ']');
            end;

            trigger OnAfterPreDataItem()
            var
                Trace: Codeunit "RPT Dependency Trace";
            begin
                Trace.Push('con.lineAfterPre[' + AddedLine.GetFilter(Number) + ']');
                AddedLine.SetRange(Number, 2, 3);
            end;

            trigger OnBeforeAfterGetRecord()
            var
                Trace: Codeunit "RPT Dependency Trace";
            begin
                Trace.Push('con.lineBeforeAGR=' + Format(AddedLine.Number));
            end;

            trigger OnAfterAfterGetRecord()
            var
                Trace: Codeunit "RPT Dependency Trace";
            begin
                Trace.Push('con.lineAfterAGR=' + Format(AddedLine.Number));
            end;

            trigger OnBeforePostDataItem()
            var
                Trace: Codeunit "RPT Dependency Trace";
            begin
                Trace.Push('con.lineBeforePost');
            end;

            trigger OnAfterPostDataItem()
            var
                Trace: Codeunit "RPT Dependency Trace";
            begin
                Trace.Push('con.lineAfterPost');
            end;
        }
    }
}

// local object: its modify() of a data item that the report's own app adds, and of that item's child, is under test.
reportextension 69665 "RPT Nested Data Consumer" extends "RPT Nested Data Base"
{
    dataset
    {
        modify(AddedHeader)
        {
            trigger OnBeforePreDataItem()
            var
                Trace: Codeunit "RPT Dependency Trace";
            begin
                Trace.Push('con.headerBeforePre');
            end;

            trigger OnAfterPreDataItem()
            var
                Trace: Codeunit "RPT Dependency Trace";
            begin
                Trace.Push('con.headerAfterPre');
            end;

            trigger OnBeforeAfterGetRecord()
            var
                Trace: Codeunit "RPT Dependency Trace";
            begin
                Trace.Push('con.headerBeforeAGR=' + Format(AddedHeader.Number));
            end;

            trigger OnAfterAfterGetRecord()
            var
                Trace: Codeunit "RPT Dependency Trace";
            begin
                Trace.Push('con.headerAfterAGR=' + Format(AddedHeader.Number));
            end;

            trigger OnBeforePostDataItem()
            var
                Trace: Codeunit "RPT Dependency Trace";
            begin
                Trace.Push('con.headerBeforePost');
            end;

            trigger OnAfterPostDataItem()
            var
                Trace: Codeunit "RPT Dependency Trace";
            begin
                Trace.Push('con.headerAfterPost');
            end;
        }
        modify(AddedLine)
        {
            trigger OnBeforePreDataItem()
            var
                Trace: Codeunit "RPT Dependency Trace";
            begin
                Trace.Push('con.lineBeforePre[' + AddedLine.GetFilter(Number) + ']');
            end;

            trigger OnAfterPreDataItem()
            var
                Trace: Codeunit "RPT Dependency Trace";
            begin
                Trace.Push('con.lineAfterPre[' + AddedLine.GetFilter(Number) + ']');
                AddedLine.SetRange(Number, 2, 3);
            end;

            trigger OnBeforeAfterGetRecord()
            var
                Trace: Codeunit "RPT Dependency Trace";
            begin
                Trace.Push('con.lineBeforeAGR=' + Format(AddedLine.Number));
            end;

            trigger OnAfterAfterGetRecord()
            var
                Trace: Codeunit "RPT Dependency Trace";
            begin
                Trace.Push('con.lineAfterAGR=' + Format(AddedLine.Number));
            end;

            trigger OnBeforePostDataItem()
            var
                Trace: Codeunit "RPT Dependency Trace";
            begin
                Trace.Push('con.lineBeforePost');
            end;

            trigger OnAfterPostDataItem()
            var
                Trace: Codeunit "RPT Dependency Trace";
            begin
                Trace.Push('con.lineAfterPost');
            end;
        }
        add(AddedLine)
        {
            column(ConsumerLineNo; AddedLine.Number) { }
        }
    }
}
