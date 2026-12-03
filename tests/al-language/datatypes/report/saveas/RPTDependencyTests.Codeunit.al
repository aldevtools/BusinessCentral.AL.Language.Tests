// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-report-ext-object
// Scope: in-scope (Cloud-compatible)
// Fixtures used: XApp A report, XApp B owner, XApp C consumer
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

    local procedure Seed()
    var
        Row: Record "LT RpT Row";
        Child: Record "LT RpT Child";
        I: Integer;
    begin
        Row.DeleteAll();
        Child.DeleteAll();
        L.Take();
        L.SetMode('');
        for I := 1 to 3 do begin
            Row.Id := I;
            Row.Grp := 1;
            Row.Insert();
        end;
        for I := 10 to 12 do begin
            Child.Id := I;
            Child.ParentId := 1;
            Child.Insert();
        end;
        Commit();
    end;

    [Test]
    procedure CurrReport_Members_SaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT RpT Helper";
        Xml: Text;
    begin
        Seed();
        Helper.Save(Report::"LT RpT CurrReport", '', Xml);
        Observer.Observe('log', L.Take());
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    var
        L: Codeunit "LT RpT Skip Log";
}
