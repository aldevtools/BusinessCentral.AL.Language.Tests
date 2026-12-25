// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/reportinstance-language-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/reportinstance-formatregion-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Area: what a report variable does when OnInitReport sets a format region or a language, by the first use of the variable. The next cells to
//   the FirstUse tests of ReportLanguageColumnSources.al.
//   Region, Format: OnInitReport sets a format region (a rejected one, en-GB, en-US, de-DE), without and with Format in the trigger; the first
//   use reads or sets Language or FormatRegion, calls a procedure or runs the report.
//   InitLanguage: OnInitReport sets a language, then a region (a rejected one too), a Format or both.
//   Modal, Run: Language, FormatRegion, a procedure or a second run after a RunModal or a Run; the language or region of OnPreReport.
//   Save: SaveAs to Xml of a report whose OnInitReport sets a region. Only the answer is checked, not the dataset.
// Facts: a rejected region raises its error at the first use, whatever that use is, also after a language. Any other region reads back through FormatRegion of the
//   variable, en-US too, which reads '' inside the report. Format in OnInitReport follows a region that was set before it.
//   After a RunModal OnInitReport does not run again, Language and FormatRegion read what a trigger of the run set, and a second run raises an
//   error. After a Run the variable is new: OnInitReport runs again at the next use.
// local object: the tests check the triggers and the values of the reports.
// Probe: written against a local BC 28.5; every literal asserted below is what that tier produced.
// BC versions: 27, 28, 29

table 67014 "LT RLI Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

codeunit 67020 "LT RLI Mode"
{
    SingleInstance = true;

    var
        Region: Text;
        What: Text;
        Seen: Text;

    procedure Start(NewWhat: Text; NewRegion: Text)
    begin
        What := NewWhat;
        Region := NewRegion;
        Seen := '';
    end;

    procedure Has(Value: Text): Boolean
    begin
        exit(StrPos(What, Value) > 0);
    end;

    procedure GetRegion(): Text
    begin
        exit(Region);
    end;

    procedure Note(Value: Text)
    begin
        Seen += Value + ';';
    end;

    procedure GetSeen(): Text
    begin
        exit(Seen);
    end;
}

report 67000 "LT RLI Proc Rpt"
{
    ProcessingOnly = true;
    UsageCategory = None;
    UseRequestPage = false;

    var
        Mode: Codeunit "LT RLI Mode";
        Amount: Integer;

    trigger OnInitReport()
    begin
        Amount := 5;
        Mode.Note('init');
        if Mode.Has('initlang') then
            CurrReport.Language := 1036;
        if Mode.Has('region') then
            CurrReport.FormatRegion := Mode.GetRegion();
        if Mode.Has('format') then
            Mode.Note('f=' + Format(1234.5) + ' ' + Format(20261225D));
        if Mode.Has('readback') then
            Mode.Note('r=' + CurrReport.FormatRegion);
    end;

    trigger OnPreReport()
    begin
        if Mode.Has('prelang') then
            CurrReport.Language := 1036;
        if Mode.Has('dedepre') then
            CurrReport.FormatRegion := 'de-DE';
        Mode.Note('pre ' + Format(Amount, 0, 9) + ' l=' + Format(CurrReport.Language, 0, 9) + ' r=' + CurrReport.FormatRegion + ' f=' + Format(1234.5));
    end;

    procedure SetAmount(NewAmount: Integer)
    begin
        Amount := NewAmount;
    end;

    procedure GetAmount(): Integer
    begin
        exit(Amount);
    end;
}
report 67001 "LT RLI Data Rpt"
{
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; "LT RLI Row")
        {
            DataItemTableView = sorting("Entry No.");
            column(EntryNo; "Entry No.") { }
        }
    }

    var
        Mode: Codeunit "LT RLI Mode";
        Amount: Integer;

    trigger OnInitReport()
    begin
        Amount := 5;
        Mode.Note('init');
        if Mode.Has('initlang') then
            CurrReport.Language := 1036;
        if Mode.Has('region') then
            CurrReport.FormatRegion := Mode.GetRegion();
        if Mode.Has('format') then
            Mode.Note('f=' + Format(1234.5) + ' ' + Format(20261225D));
        if Mode.Has('readback') then
            Mode.Note('r=' + CurrReport.FormatRegion);
    end;

    trigger OnPreReport()
    begin
        if Mode.Has('prelang') then
            CurrReport.Language := 1036;
        if Mode.Has('dedepre') then
            CurrReport.FormatRegion := 'de-DE';
        Mode.Note('pre ' + Format(Amount, 0, 9) + ' l=' + Format(CurrReport.Language, 0, 9) + ' r=' + CurrReport.FormatRegion + ' f=' + Format(1234.5));
    end;

    procedure SetAmount(NewAmount: Integer)
    begin
        Amount := NewAmount;
    end;

    procedure GetAmount(): Integer
    begin
        exit(Amount);
    end;
}
codeunit 67043 "LT RLI Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Mode: Codeunit "LT RLI Mode";

    [Test]
    procedure Region_ZzZZ_SetLanguageThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'zz-ZZ');
        asserterror Rpt.Language := 1031;
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'An unsupported language was selected (''zz-ZZ'' - ''Requested culture is not supported by the current platform'').');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_ZzZZ_ReadLanguage()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'zz-ZZ');
        asserterror Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'An unsupported language was selected (''zz-ZZ'' - ''Requested culture is not supported by the current platform'').');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_ZzZZ_ReadRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'zz-ZZ');
        asserterror Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'An unsupported language was selected (''zz-ZZ'' - ''Requested culture is not supported by the current platform'').');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_ZzZZ_ReadLanguageThenRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region readback', 'zz-ZZ');
        asserterror Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'An unsupported language was selected (''zz-ZZ'' - ''Requested culture is not supported by the current platform'').');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_ZzZZ_ReadLanguageThenRun()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'zz-ZZ');
        asserterror Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'An unsupported language was selected (''zz-ZZ'' - ''Requested culture is not supported by the current platform'').');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_ZzZZ_RunOnly()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'zz-ZZ');
        asserterror Rpt.Run();
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'An unsupported language was selected (''zz-ZZ'' - ''Requested culture is not supported by the current platform'').');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_ZzZZ_ReadLanguageThenProcedure()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'zz-ZZ');
        asserterror Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'An unsupported language was selected (''zz-ZZ'' - ''Requested culture is not supported by the current platform'').');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_ZzZZ_ProcedureOnly()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'zz-ZZ');
        asserterror Mode.Note('A=' + Format(Rpt.GetAmount(), 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'An unsupported language was selected (''zz-ZZ'' - ''Requested culture is not supported by the current platform'').');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_ZzZZ_SetRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'zz-ZZ');
        asserterror Rpt.FormatRegion := 'de-DE';
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'An unsupported language was selected (''zz-ZZ'' - ''Requested culture is not supported by the current platform'').');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Blank_SetLanguageThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', '');
        asserterror Rpt.Language := 1031;
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'Invalid language ID supplied: 0.');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Blank_ReadLanguage()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', '');
        asserterror Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'Invalid language ID supplied: 0.');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Blank_ReadRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', '');
        asserterror Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'Invalid language ID supplied: 0.');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Blank_ReadLanguageThenRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region readback', '');
        asserterror Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'Invalid language ID supplied: 0.');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Blank_ReadLanguageThenRun()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', '');
        asserterror Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'Invalid language ID supplied: 0.');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Blank_RunOnly()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', '');
        asserterror Rpt.Run();
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'Invalid language ID supplied: 0.');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Blank_ReadLanguageThenProcedure()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', '');
        asserterror Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'Invalid language ID supplied: 0.');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Blank_ProcedureOnly()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', '');
        asserterror Mode.Note('A=' + Format(Rpt.GetAmount(), 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'Invalid language ID supplied: 0.');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Blank_SetRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', '');
        asserterror Rpt.FormatRegion := 'de-DE';
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'Invalid language ID supplied: 0.');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_De_SetLanguageThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'de');
        asserterror Rpt.Language := 1031;
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'An unsupported language was selected (''de'' - ''Requested culture is not supported by the current platform'').');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_De_ReadLanguage()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'de');
        asserterror Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'An unsupported language was selected (''de'' - ''Requested culture is not supported by the current platform'').');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_De_ReadRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'de');
        asserterror Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'An unsupported language was selected (''de'' - ''Requested culture is not supported by the current platform'').');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_De_ReadLanguageThenRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region readback', 'de');
        asserterror Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'An unsupported language was selected (''de'' - ''Requested culture is not supported by the current platform'').');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_De_ReadLanguageThenRun()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'de');
        asserterror Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'An unsupported language was selected (''de'' - ''Requested culture is not supported by the current platform'').');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_De_RunOnly()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'de');
        asserterror Rpt.Run();
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'An unsupported language was selected (''de'' - ''Requested culture is not supported by the current platform'').');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_De_ReadLanguageThenProcedure()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'de');
        asserterror Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'An unsupported language was selected (''de'' - ''Requested culture is not supported by the current platform'').');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_De_ProcedureOnly()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'de');
        asserterror Mode.Note('A=' + Format(Rpt.GetAmount(), 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'An unsupported language was selected (''de'' - ''Requested culture is not supported by the current platform'').');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_De_SetRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'de');
        asserterror Rpt.FormatRegion := 'de-DE';
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'An unsupported language was selected (''de'' - ''Requested culture is not supported by the current platform'').');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_EnGB_SetLanguageThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'en-GB');
        Rpt.Language := 1031;
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;L=1031;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_EnGB_ReadLanguage()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'en-GB');
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;L=-1;L=-1;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_EnGB_ReadRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'en-GB');
        Mode.Note('R=' + Rpt.FormatRegion);
        Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;R=en-GB;R=en-GB;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_EnGB_ReadLanguageThenRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region readback', 'en-GB');
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;r=en-GB;L=-1;R=en-GB;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_EnGB_ReadLanguageThenRun()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'en-GB');
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Rpt.Run();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;L=-1;pre 5 l=1033 r=en-GB f=1,234.5;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_EnGB_RunOnly()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'en-GB');
        Rpt.Run();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;pre 5 l=1033 r=en-GB f=1,234.5;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_EnGB_ReadLanguageThenProcedure()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'en-GB');
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Mode.Note('A=' + Format(Rpt.GetAmount(), 0, 9));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;L=-1;A=5;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_EnGB_ProcedureOnly()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'en-GB');
        Mode.Note('A=' + Format(Rpt.GetAmount(), 0, 9));
        Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;A=5;R=en-GB;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_EnGB_SetRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'en-GB');
        Rpt.FormatRegion := 'de-DE';
        Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;R=de-DE;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_EnUS_SetLanguageThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'en-US');
        Rpt.Language := 1031;
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;L=1031;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_EnUS_ReadLanguage()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'en-US');
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;L=-1;L=-1;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_EnUS_ReadRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'en-US');
        Mode.Note('R=' + Rpt.FormatRegion);
        Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;R=en-US;R=en-US;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_EnUS_ReadLanguageThenRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region readback', 'en-US');
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;r=;L=-1;R=en-US;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_EnUS_ReadLanguageThenRun()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'en-US');
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Rpt.Run();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;L=-1;pre 5 l=1033 r= f=1,234.5;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_EnUS_RunOnly()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'en-US');
        Rpt.Run();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;pre 5 l=1033 r= f=1,234.5;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_EnUS_ReadLanguageThenProcedure()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'en-US');
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Mode.Note('A=' + Format(Rpt.GetAmount(), 0, 9));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;L=-1;A=5;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_EnUS_ProcedureOnly()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'en-US');
        Mode.Note('A=' + Format(Rpt.GetAmount(), 0, 9));
        Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;A=5;R=en-US;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_EnUS_SetRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'en-US');
        Rpt.FormatRegion := 'de-DE';
        Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;R=de-DE;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_DeDE_SetLanguageThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'de-DE');
        Rpt.Language := 1031;
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;L=1031;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_DeDE_ReadLanguage()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'de-DE');
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;L=-1;L=-1;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_DeDE_ReadRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'de-DE');
        Mode.Note('R=' + Rpt.FormatRegion);
        Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;R=de-DE;R=de-DE;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_DeDE_ReadLanguageThenRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region readback', 'de-DE');
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;r=de-DE;L=-1;R=de-DE;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_DeDE_ReadLanguageThenRun()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'de-DE');
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Rpt.Run();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;L=-1;pre 5 l=1033 r=de-DE f=1.234,5;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_DeDE_RunOnly()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'de-DE');
        Rpt.Run();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;pre 5 l=1033 r=de-DE f=1.234,5;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_DeDE_ReadLanguageThenProcedure()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'de-DE');
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Mode.Note('A=' + Format(Rpt.GetAmount(), 0, 9));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;L=-1;A=5;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_DeDE_ProcedureOnly()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'de-DE');
        Mode.Note('A=' + Format(Rpt.GetAmount(), 0, 9));
        Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;A=5;R=de-DE;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_DeDE_SetRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'de-DE');
        Rpt.FormatRegion := 'de-DE';
        Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;R=de-DE;');
        Observer.Verify();
    end;

    [Test]
    procedure Format_DeDE_ReadLanguage()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region format', 'de-DE');
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;f=1.234,5 25.12.26;L=-1;');
        Observer.Verify();
    end;

    [Test]
    procedure Format_DeDE_SetLanguageThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region format', 'de-DE');
        Rpt.Language := 1031;
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;f=1.234,5 25.12.26;L=1031;');
        Observer.Verify();
    end;

    [Test]
    procedure Format_DeDE_ReadRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region format', 'de-DE');
        Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;f=1.234,5 25.12.26;R=de-DE;');
        Observer.Verify();
    end;

    [Test]
    procedure Format_DeDE_RunOnly()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region format', 'de-DE');
        Rpt.Run();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;f=1.234,5 25.12.26;pre 5 l=1033 r=de-DE f=1.234,5;');
        Observer.Verify();
    end;

    [Test]
    procedure Format_EnGB_ReadLanguage()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region format', 'en-GB');
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;f=1,234.5 25/12/26;L=-1;');
        Observer.Verify();
    end;

    [Test]
    procedure Format_EnGB_SetLanguageThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region format', 'en-GB');
        Rpt.Language := 1031;
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;f=1,234.5 25/12/26;L=1031;');
        Observer.Verify();
    end;

    [Test]
    procedure Format_EnGB_ReadRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region format', 'en-GB');
        Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;f=1,234.5 25/12/26;R=en-GB;');
        Observer.Verify();
    end;

    [Test]
    procedure Format_EnGB_RunOnly()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region format', 'en-GB');
        Rpt.Run();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;f=1,234.5 25/12/26;pre 5 l=1033 r=en-GB f=1,234.5;');
        Observer.Verify();
    end;

    [Test]
    procedure Format_EnUS_ReadLanguage()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region format', 'en-US');
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;f=1,234.5 12/25/26;L=-1;');
        Observer.Verify();
    end;

    [Test]
    procedure Format_EnUS_SetLanguageThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region format', 'en-US');
        Rpt.Language := 1031;
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;f=1,234.5 12/25/26;L=1031;');
        Observer.Verify();
    end;

    [Test]
    procedure Format_EnUS_ReadRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region format', 'en-US');
        Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;f=1,234.5 12/25/26;R=en-US;');
        Observer.Verify();
    end;

    [Test]
    procedure Format_EnUS_RunOnly()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region format', 'en-US');
        Rpt.Run();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;f=1,234.5 12/25/26;pre 5 l=1033 r= f=1,234.5;');
        Observer.Verify();
    end;

    [Test]
    procedure Format_NoRegion_ReadLanguage()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('format', '');
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;f=1,234.5 12/25/26;L=-1;');
        Observer.Verify();
    end;

    [Test]
    procedure Modal_ThenLanguage()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('', '');
        Rpt.RunModal();
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;pre 5 l=1033 r= f=1,234.5;L=-1;');
        Observer.Verify();
    end;

    [Test]
    procedure Modal_ThenLanguageTwice()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('', '');
        Rpt.RunModal();
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;pre 5 l=1033 r= f=1,234.5;L=-1;L=-1;');
        Observer.Verify();
    end;

    [Test]
    procedure Modal_ThenRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('', '');
        Rpt.RunModal();
        Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;pre 5 l=1033 r= f=1,234.5;R=;');
        Observer.Verify();
    end;

    [Test]
    procedure Modal_ThenProcedure()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('', '');
        Rpt.SetAmount(7);
        Rpt.RunModal();
        Mode.Note('A=' + Format(Rpt.GetAmount(), 0, 9));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;pre 7 l=1033 r= f=1,234.5;A=7;');
        Observer.Verify();
    end;

    [Test]
    procedure Modal_ThenLanguageThenProcedure()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('', '');
        Rpt.SetAmount(7);
        Rpt.RunModal();
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Mode.Note('A=' + Format(Rpt.GetAmount(), 0, 9));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;pre 7 l=1033 r= f=1,234.5;L=-1;A=7;');
        Observer.Verify();
    end;

    [Test]
    procedure Modal_ThenModal()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('', '');
        Rpt.SetAmount(7);
        Rpt.RunModal();
        asserterror Rpt.RunModal();
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'The object has been run. Use the function CLEAR(Report).');
        Observer.Expect('seen', 'init;pre 7 l=1033 r= f=1,234.5;');
        Observer.Verify();
    end;

    [Test]
    procedure Modal_ThenRun()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('', '');
        Rpt.SetAmount(7);
        Rpt.RunModal();
        asserterror Rpt.Run();
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'The object has been run. Use the function CLEAR(Report).');
        Observer.Expect('seen', 'init;pre 7 l=1033 r= f=1,234.5;');
        Observer.Verify();
    end;

    [Test]
    procedure Modal_ThenSetLanguageThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('', '');
        Rpt.RunModal();
        Rpt.Language := 1031;
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;pre 5 l=1033 r= f=1,234.5;L=1031;');
        Observer.Verify();
    end;

    [Test]
    procedure Modal_LanguageThenModalThenLanguage()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('', '');
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Rpt.SetAmount(7);
        Rpt.RunModal();
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;L=-1;pre 7 l=1033 r= f=1,234.5;L=-1;');
        Observer.Verify();
    end;

    [Test]
    procedure Modal_InitLanguage_ThenLanguage()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('initlang', '');
        Rpt.RunModal();
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;pre 5 l=1036 r= f=1,234.5;L=1036;');
        Observer.Verify();
    end;

    [Test]
    procedure Modal_PreLanguage_ThenLanguage()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('prelang', '');
        Rpt.RunModal();
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;pre 5 l=1036 r= f=1,234.5;L=1036;');
        Observer.Verify();
    end;

    [Test]
    procedure Modal_PreRegion_ThenRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('dedepre', '');
        Rpt.RunModal();
        Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;pre 5 l=1033 r=de-DE f=1.234,5;R=de-DE;');
        Observer.Verify();
    end;

    [Test]
    procedure Modal_InitRegion_ThenRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('region', 'en-GB');
        Rpt.RunModal();
        Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;pre 5 l=1033 r=en-GB f=1,234.5;R=en-GB;');
        Observer.Verify();
    end;

    [Test]
    procedure Run_ThenLanguage()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('', '');
        Rpt.Run();
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;pre 5 l=1033 r= f=1,234.5;init;L=-1;');
        Observer.Verify();
    end;

    [Test]
    procedure Run_ThenRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('', '');
        Rpt.Run();
        Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;pre 5 l=1033 r= f=1,234.5;init;R=;');
        Observer.Verify();
    end;

    [Test]
    procedure Run_ThenLanguageThenProcedure()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('', '');
        Rpt.SetAmount(7);
        Rpt.Run();
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Mode.Note('A=' + Format(Rpt.GetAmount(), 0, 9));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;pre 7 l=1033 r= f=1,234.5;init;L=-1;A=5;');
        Observer.Verify();
    end;

    [Test]
    procedure Run_PreLanguage_ThenLanguage()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('prelang', '');
        Rpt.Run();
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;pre 5 l=1036 r= f=1,234.5;init;L=-1;');
        Observer.Verify();
    end;

    [Test]
    procedure Run_PreRegion_ThenRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('dedepre', '');
        Rpt.Run();
        Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;pre 5 l=1033 r=de-DE f=1.234,5;init;R=;');
        Observer.Verify();
    end;

    [Test]
    procedure Save_DeDE_ReadRegionThenSaveAs()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        Rpt: Report "LT RLI Data Rpt";
        OutS: OutStream;
    begin
        Mode.Start('region', 'de-DE');
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        Mode.Note('R=' + Rpt.FormatRegion);
        Mode.Note('S=' + Format(Rpt.SaveAs('', ReportFormat::Xml, OutS), 0, 9));
        Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;R=de-DE;pre 5 l=1033 r=de-DE f=1.234,5;S=true;R=de-DE;');
        Observer.Verify();
    end;

    [Test]
    procedure Save_DeDE_SaveAsOnly()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        Rpt: Report "LT RLI Data Rpt";
        OutS: OutStream;
    begin
        Mode.Start('region', 'de-DE');
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        Mode.Note('S=' + Format(Rpt.SaveAs('', ReportFormat::Xml, OutS), 0, 9));
        Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;pre 5 l=1033 r=de-DE f=1.234,5;S=true;R=de-DE;');
        Observer.Verify();
    end;

    [Test]
    procedure Save_EnGB_ReadRegionThenSaveAs()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        Rpt: Report "LT RLI Data Rpt";
        OutS: OutStream;
    begin
        Mode.Start('region', 'en-GB');
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        Mode.Note('R=' + Rpt.FormatRegion);
        Mode.Note('S=' + Format(Rpt.SaveAs('', ReportFormat::Xml, OutS), 0, 9));
        Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;R=en-GB;pre 5 l=1033 r=en-GB f=1,234.5;S=true;R=en-GB;');
        Observer.Verify();
    end;

    [Test]
    procedure Save_EnGB_SaveAsOnly()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        Rpt: Report "LT RLI Data Rpt";
        OutS: OutStream;
    begin
        Mode.Start('region', 'en-GB');
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        Mode.Note('S=' + Format(Rpt.SaveAs('', ReportFormat::Xml, OutS), 0, 9));
        Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;pre 5 l=1033 r=en-GB f=1,234.5;S=true;R=en-GB;');
        Observer.Verify();
    end;

    [Test]
    procedure Save_ZzZZ_ReadRegionThenSaveAs()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        Rpt: Report "LT RLI Data Rpt";
        OutS: OutStream;
    begin
        Mode.Start('region', 'zz-ZZ');
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        asserterror Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'An unsupported language was selected (''zz-ZZ'' - ''Requested culture is not supported by the current platform'').');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure Save_ZzZZ_SaveAsOnly()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        Rpt: Report "LT RLI Data Rpt";
        OutS: OutStream;
    begin
        Mode.Start('region', 'zz-ZZ');
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        asserterror Mode.Note('S=' + Format(Rpt.SaveAs('', ReportFormat::Xml, OutS), 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'An unsupported language was selected (''zz-ZZ'' - ''Requested culture is not supported by the current platform'').');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure InitLanguage_Region_ZzZZ_ReadLanguage()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('initlang region', 'zz-ZZ');
        asserterror Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'An unsupported language was selected (''zz-ZZ'' - ''Requested culture is not supported by the current platform'').');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure InitLanguage_Region_ZzZZ_ReadRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('initlang region', 'zz-ZZ');
        asserterror Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'An unsupported language was selected (''zz-ZZ'' - ''Requested culture is not supported by the current platform'').');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure InitLanguage_Region_ZzZZ_SetLanguageThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('initlang region', 'zz-ZZ');
        asserterror Rpt.Language := 1031;
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'An unsupported language was selected (''zz-ZZ'' - ''Requested culture is not supported by the current platform'').');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure InitLanguage_Region_Blank_ReadLanguage()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('initlang region', '');
        asserterror Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'Invalid language ID supplied: 0.');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure InitLanguage_Region_Blank_ReadRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('initlang region', '');
        asserterror Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'Invalid language ID supplied: 0.');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure InitLanguage_Region_Blank_SetLanguageThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('initlang region', '');
        asserterror Rpt.Language := 1031;
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'Invalid language ID supplied: 0.');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure InitLanguage_Region_De_ReadLanguage()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('initlang region', 'de');
        asserterror Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'An unsupported language was selected (''de'' - ''Requested culture is not supported by the current platform'').');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure InitLanguage_Region_De_ReadRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('initlang region', 'de');
        asserterror Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'An unsupported language was selected (''de'' - ''Requested culture is not supported by the current platform'').');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure InitLanguage_Region_De_SetLanguageThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('initlang region', 'de');
        asserterror Rpt.Language := 1031;
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'An unsupported language was selected (''de'' - ''Requested culture is not supported by the current platform'').');
        Observer.Expect('seen', 'init;');
        Observer.Verify();
    end;

    [Test]
    procedure InitLanguage_Region_DeDE_ReadLanguage()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('initlang region format', 'de-DE');
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;f=1.234,5 25.12.26;L=1036;L=1036;');
        Observer.Verify();
    end;

    [Test]
    procedure InitLanguage_Region_DeDE_ReadRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('initlang region format', 'de-DE');
        Mode.Note('R=' + Rpt.FormatRegion);
        Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;f=1.234,5 25.12.26;R=de-DE;R=de-DE;');
        Observer.Verify();
    end;

    [Test]
    procedure InitLanguage_Region_EnGB_ReadLanguage()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('initlang region format', 'en-GB');
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;f=1,234.5 25/12/26;L=1036;L=1036;');
        Observer.Verify();
    end;

    [Test]
    procedure InitLanguage_Region_EnGB_ReadRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('initlang region format', 'en-GB');
        Mode.Note('R=' + Rpt.FormatRegion);
        Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;f=1,234.5 25/12/26;R=en-GB;R=en-GB;');
        Observer.Verify();
    end;

    [Test]
    procedure InitLanguage_Region_EnUS_ReadLanguage()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('initlang region format', 'en-US');
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;f=1,234.5 12/25/26;L=1036;L=1036;');
        Observer.Verify();
    end;

    [Test]
    procedure InitLanguage_Region_EnUS_ReadRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('initlang region format', 'en-US');
        Mode.Note('R=' + Rpt.FormatRegion);
        Mode.Note('R=' + Rpt.FormatRegion);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;f=1,234.5 12/25/26;R=en-US;R=en-US;');
        Observer.Verify();
    end;

    [Test]
    procedure InitLanguage_Format_ReadLanguage()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RLI Proc Rpt";
    begin
        Mode.Start('initlang format', '');
        Mode.Note('L=' + Format(Rpt.Language, 0, 9));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init;f=1,234.5 12/25/26;L=1036;');
        Observer.Verify();
    end;
}
