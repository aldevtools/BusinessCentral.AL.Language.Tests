// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/reportinstance-language-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/reportinstance-formatregion-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Area: what Language and FormatRegion of a report variable hold from one step to the next. A runtime that runs reports has to know which
//   values it keeps, which it drops and which an inner report sees; no other test measures these together.
//   One state: OnInitReport, OnPreReport or the caller sets Language (2067) or FormatRegion (de-DE), the report starts by RunModal, Run,
//   Execute or SaveAs, and the caller reads the variable. Asks whether the three writers leave the same state behind.
//   Second start: the same first start, then the same variable starts again, all four starts after all four. Asks what is carried over.
//   Caller's value: the same tests with the caller as writer. Asks which trigger is the first to see the value.
//   Inner report: a report started by Run, Execute or SaveAs sets Language and then starts, calls or reads an inner report. Asks which
//   language the triggers of the inner report see.
//   Unsupported language: OnInitReport sets 'fr' or 'xx-YY' as format region; the first use of the variable is a read or a set.
//   GlobalLanguage in OnPreReport of a SaveAs: what the dataset header and the labels name.
// Facts: after RunModal, Execute and SaveAs the variable keeps the value of every writer, and each second start raises an error before a
//   trigger runs. After a Run the variable is new. OnInitReport of the first start reads 1033 and '', also when the caller set a value;
//   OnPreReport reads the set value. An inner report sees the language of the outer report. An unsupported region raises an error.
// local object: the tests need reports with their own triggers, and a log that the triggers write to.
// Probe: written against a local BC 28.5; every literal asserted below is what that tier produced.
// BC versions: 27, 28, 29

enum 67080 "LT RVS Kind"
{
    value(0; One) { Caption = 'One cap'; }
    value(1; Two) { Caption = 'Two cap'; }
}

codeunit 67084 "LT RVS Mode"
{
    SingleInstance = true;

    var
        Writer: Text;
        Property: Text;
        What: Text;
        LanguageId: Integer;
        Seen: Text;

    procedure Start(NewWriter: Text; NewProperty: Text)
    begin
        Clear(What);
        Writer := NewWriter;
        Property := NewProperty;
        Seen := '';
    end;

    procedure StartOuter(NewWhat: Text; NewLanguage: Integer)
    begin
        Start('', '');
        What := NewWhat;
        LanguageId := NewLanguage;
    end;

    // Nothing sets a value any more: what a later step sees was kept.
    procedure StopWriting()
    begin
        Writer := '';
    end;

    procedure Writes(Place: Text; Which: Text): Boolean
    begin
        exit((Writer = Place) and (Property = Which));
    end;

    procedure GetWhat(): Text
    begin
        exit(What);
    end;

    procedure GetLanguage(): Integer
    begin
        exit(LanguageId);
    end;

    // No Format: a Format in the language or region under test is what some cells measure.
    procedure State(Language: Integer; Region: Text): Text
    begin
        exit('L=' + LanguageText(Language) + ' R=' + Region);
    end;

    procedure LanguageText(Language: Integer): Text
    begin
        case Language of
            -1:
                exit('-1');
            0:
                exit('0');
            1031:
                exit('1031');
            1033:
                exit('1033');
            2067:
                exit('2067');
        end;
        exit('other');
    end;

    procedure Note(Value: Text)
    begin
        Seen += Value + ';';
    end;

    procedure GetSeen(): Text
    begin
        exit(Seen);
    end;

    // The attributes and column values of a dataset, without the names of the report and its data items.
    procedure Dataset(var TempBlob: Codeunit "Temp Blob"): Text
    var
        InS: InStream;
        Line: Text;
        Result: Text;
    begin
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            Line := DelChr(Line, '<>', ' ');
            case true of
                Line.StartsWith('<ReportDataSet '):
                    Result += 'dataset ' + Line.Substring(Line.IndexOf(' language=') + 1) + ' ';
                Line.StartsWith('<DataItem '):
                    Result += Line + ' ';
                Line.StartsWith('<Column '):
                    Result += Line + ' ';
                Line.StartsWith('<Label'):
                    Result += Line + ' ';
            end;
        end;
        exit(Result);
    end;
}

codeunit 67098 "LT RVS Chain"
{
    var
        Mode: Codeunit "LT RVS Mode";
        Rpt: Report "LT RVS Rpt";

    procedure FirstStart(How: Text; Writer: Text; Property: Text)
    begin
        Mode.Start(Writer, Property);
        if Mode.Writes('Caller', 'Lang') then
            Rpt.Language := 2067;
        if Mode.Writes('Caller', 'Region') then
            Rpt.FormatRegion := 'de-DE';
        StartReport(How);
        Mode.StopWriting();
        Mode.Note('|');
    end;

    procedure StartReport(How: Text)
    var
        TempBlob: Codeunit "Temp Blob";
    begin
        ClearLastError();
        if not TryStartReport(How, TempBlob) then
            Mode.Note('error ' + GetLastErrorText())
        else
            if How = 'SaveAs' then
                Mode.Note(Mode.Dataset(TempBlob));
    end;

    [TryFunction]
    local procedure TryStartReport(How: Text; var TempBlob: Codeunit "Temp Blob")
    var
        OutS: OutStream;
    begin
        case How of
            'RunModal':
                Rpt.RunModal();
            'Run':
                Rpt.Run();
            'Execute':
                Rpt.Execute('');
            'SaveAs':
                begin
                    TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
                    Rpt.SaveAs('', ReportFormat::Xml, OutS);
                end;
        end;
    end;

    procedure Read()
    begin
        Mode.Note('language ' + Mode.LanguageText(Rpt.Language));
        Mode.Note('region ' + Rpt.FormatRegion);
    end;
}

codeunit 67099 "LT RVS Inner Start"
{
    procedure Start(How: Text)
    var
        Mode: Codeunit "LT RVS Mode";
        TempBlob: Codeunit "Temp Blob";
        Proc: Report "LT RVS Inner Proc";
        Data: Report "LT RVS Inner Data";
        OutS: OutStream;
    begin
        case How of
            'RunModal':
                Proc.RunModal();
            'Procedure':
                Proc.Touch();
            'Language':
                Mode.Note('language ' + Mode.LanguageText(Proc.Language));
            'SaveAs':
                begin
                    TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
                    Data.SaveAs('', ReportFormat::Xml, OutS);
                    Mode.Note(Mode.Dataset(TempBlob));
                end;
        end;
    end;
}

report 67080 "LT RVS Rpt"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = RvsLayout;

    dataset
    {
        dataitem(Loop; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(Amount; Amount) { }
            column(YesText; Format(true)) { }
        }
    }

    rendering
    {
        layout(RvsLayout)
        {
            Type = RDLC;
            LayoutFile = './_fixtures/layouts/FixtureLayout_12.rdlc';
        }
    }

    var
        Mode: Codeunit "LT RVS Mode";
        Amount: Decimal;

    trigger OnInitReport()
    begin
        Amount := 1234.5;
        Mode.Note('init ' + Mode.State(CurrReport.Language, CurrReport.FormatRegion));
        if Mode.Writes('Init', 'Lang') then
            CurrReport.Language := 2067;
        if Mode.Writes('Init', 'Region') then
            CurrReport.FormatRegion := 'de-DE';
    end;

    trigger OnPreReport()
    begin
        if Mode.Writes('Pre', 'Lang') then
            CurrReport.Language := 2067;
        if Mode.Writes('Pre', 'Region') then
            CurrReport.FormatRegion := 'de-DE';
        Mode.Note('pre ' + Mode.State(CurrReport.Language, CurrReport.FormatRegion) + ' ' + Format(true) + ' ' + Format(1234.5) + ' ' + Format(20261225D));
    end;
}

report 67081 "LT RVS Outer Proc"
{
    ProcessingOnly = true;
    UsageCategory = None;
    UseRequestPage = false;

    var
        Mode: Codeunit "LT RVS Mode";
        Inner: Codeunit "LT RVS Inner Start";

    trigger OnPreReport()
    begin
        CurrReport.Language := Mode.GetLanguage();
        Inner.Start(Mode.GetWhat());
        Mode.Note('outer ' + Mode.State(CurrReport.Language, CurrReport.FormatRegion));
    end;
}

report 67082 "LT RVS Outer Data"
{
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Loop; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(Number; Number) { }
        }
    }

    var
        Mode: Codeunit "LT RVS Mode";
        Inner: Codeunit "LT RVS Inner Start";

    trigger OnPreReport()
    begin
        CurrReport.Language := Mode.GetLanguage();
        Inner.Start(Mode.GetWhat());
        Mode.Note('outer ' + Mode.State(CurrReport.Language, CurrReport.FormatRegion));
    end;
}

report 67083 "LT RVS Inner Proc"
{
    ProcessingOnly = true;
    UsageCategory = None;
    UseRequestPage = false;

    var
        Mode: Codeunit "LT RVS Mode";
        Choice: Option Alpha,Beta;

    trigger OnInitReport()
    begin
        Choice := Choice::Beta;
        Mode.Note('init ' + Mode.State(CurrReport.Language, CurrReport.FormatRegion));
        Mode.Note(Format(true) + ' ' + Format(1234.5) + ' ' + Format(20261225D) + ' ' + Format(Choice) + ' ' + Format(Enum::"LT RVS Kind"::Two));
    end;

    trigger OnPreReport()
    begin
        Mode.Note('pre ' + Mode.State(CurrReport.Language, CurrReport.FormatRegion));
    end;

    procedure Touch()
    begin
        Mode.Note('touch');
    end;
}

report 67084 "LT RVS Inner Data"
{
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Loop; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(Number; Number) { }
        }
    }

    var
        Mode: Codeunit "LT RVS Mode";
        Choice: Option Alpha,Beta;

    trigger OnInitReport()
    begin
        Choice := Choice::Beta;
        Mode.Note('init ' + Mode.State(CurrReport.Language, CurrReport.FormatRegion));
        Mode.Note(Format(true) + ' ' + Format(1234.5) + ' ' + Format(20261225D) + ' ' + Format(Choice) + ' ' + Format(Enum::"LT RVS Kind"::Two));
    end;

    trigger OnPreReport()
    begin
        Mode.Note('pre ' + Mode.State(CurrReport.Language, CurrReport.FormatRegion));
    end;
}

report 67085 "LT RVS Label Rpt"
{
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Loop; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(Number; Number) { }
        }
    }

    labels
    {
        PageLbl = 'Page', Comment = 'DEU="Seite"';
        MlLbl = 'Total';
    }

    trigger OnPreReport()
    begin
        GlobalLanguage(1031);
    end;
}

report 67086 "LT RVS Caption Rpt"
{
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Loop; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(Number; Number) { IncludeCaption = true; }
        }
    }

    trigger OnPreReport()
    begin
        GlobalLanguage(1031);
    end;
}

report 67087 "LT RVS Name Rpt"
{
    ProcessingOnly = true;
    UsageCategory = None;
    UseRequestPage = false;

    var
        Mode: Codeunit "LT RVS Mode";

    trigger OnInitReport()
    begin
        CurrReport.FormatRegion := Mode.GetWhat();
        Mode.Note('init ' + Mode.State(CurrReport.Language, CurrReport.FormatRegion));
        Mode.Note(Format(1234.5) + ' ' + Format(20261225D));
    end;
}

codeunit 67130 "LT RVS Tests"
{
    Subtype = Test;

    var
        Mode: Codeunit "LT RVS Mode";

    [Test]
    procedure Lang_Init_RunModal_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('RunModal', 'Init', 'Lang');
        Chain.Read();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;language 2067;region ;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Init_RunModal_ThenRunModal()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('RunModal', 'Init', 'Lang');
        Chain.StartReport('RunModal');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Init_RunModal_ThenRun()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('RunModal', 'Init', 'Lang');
        Chain.StartReport('Run');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Init_RunModal_ThenExecute()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('RunModal', 'Init', 'Lang');
        Chain.StartReport('Execute');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Init_RunModal_ThenSaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('RunModal', 'Init', 'Lang');
        Chain.StartReport('SaveAs');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Init_Run_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Run', 'Init', 'Lang');
        Chain.Read();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;init L=1033 R=;language -1;region ;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Init_Run_ThenRunModal()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Run', 'Init', 'Lang');
        Chain.StartReport('RunModal');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;init L=1033 R=;pre L=1033 R= Yes 1,234.5 12/25/26;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Init_Run_ThenRun()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Run', 'Init', 'Lang');
        Chain.StartReport('Run');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;init L=1033 R=;pre L=1033 R= Yes 1,234.5 12/25/26;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Init_Run_ThenExecute()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Run', 'Init', 'Lang');
        Chain.StartReport('Execute');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;init L=1033 R=;pre L=1033 R= Yes 1,234.5 12/25/26;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Init_Run_ThenSaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Run', 'Init', 'Lang');
        Chain.StartReport('SaveAs');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;init L=1033 R=;pre L=1033 R= Yes 1,234.5 12/25/26;dataset language="en-US" formatRegion="en-US"> <DataItem language="en-US" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234.5</Column> <Column name="YesText">Yes</Column> ;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Init_Execute_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Execute', 'Init', 'Lang');
        Chain.Read();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;language 2067;region ;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Init_Execute_ThenRunModal()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Execute', 'Init', 'Lang');
        Chain.StartReport('RunModal');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Init_Execute_ThenRun()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Execute', 'Init', 'Lang');
        Chain.StartReport('Run');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Init_Execute_ThenExecute()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Execute', 'Init', 'Lang');
        Chain.StartReport('Execute');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Init_Execute_ThenSaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Execute', 'Init', 'Lang');
        Chain.StartReport('SaveAs');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Init_SaveAs_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('SaveAs', 'Init', 'Lang');
        Chain.Read();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;dataset language="nl-BE" formatRegion="en-US"> <DataItem language="nl-BE" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234.5</Column> <Column name="YesText">Ja</Column> ;|;language 2067;region ;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Init_SaveAs_ThenRunModal()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('SaveAs', 'Init', 'Lang');
        Chain.StartReport('RunModal');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;dataset language="nl-BE" formatRegion="en-US"> <DataItem language="nl-BE" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234.5</Column> <Column name="YesText">Ja</Column> ;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Init_SaveAs_ThenRun()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('SaveAs', 'Init', 'Lang');
        Chain.StartReport('Run');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;dataset language="nl-BE" formatRegion="en-US"> <DataItem language="nl-BE" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234.5</Column> <Column name="YesText">Ja</Column> ;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Init_SaveAs_ThenExecute()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('SaveAs', 'Init', 'Lang');
        Chain.StartReport('Execute');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;dataset language="nl-BE" formatRegion="en-US"> <DataItem language="nl-BE" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234.5</Column> <Column name="YesText">Ja</Column> ;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Init_SaveAs_ThenSaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('SaveAs', 'Init', 'Lang');
        Chain.StartReport('SaveAs');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;dataset language="nl-BE" formatRegion="en-US"> <DataItem language="nl-BE" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234.5</Column> <Column name="YesText">Ja</Column> ;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Pre_RunModal_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('RunModal', 'Pre', 'Lang');
        Chain.Read();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;language 2067;region ;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Pre_RunModal_ThenRunModal()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('RunModal', 'Pre', 'Lang');
        Chain.StartReport('RunModal');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Pre_RunModal_ThenRun()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('RunModal', 'Pre', 'Lang');
        Chain.StartReport('Run');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Pre_RunModal_ThenExecute()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('RunModal', 'Pre', 'Lang');
        Chain.StartReport('Execute');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Pre_RunModal_ThenSaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('RunModal', 'Pre', 'Lang');
        Chain.StartReport('SaveAs');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Pre_Run_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Run', 'Pre', 'Lang');
        Chain.Read();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;init L=1033 R=;language -1;region ;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Pre_Run_ThenRunModal()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Run', 'Pre', 'Lang');
        Chain.StartReport('RunModal');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;init L=1033 R=;pre L=1033 R= Yes 1,234.5 12/25/26;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Pre_Run_ThenRun()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Run', 'Pre', 'Lang');
        Chain.StartReport('Run');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;init L=1033 R=;pre L=1033 R= Yes 1,234.5 12/25/26;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Pre_Run_ThenExecute()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Run', 'Pre', 'Lang');
        Chain.StartReport('Execute');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;init L=1033 R=;pre L=1033 R= Yes 1,234.5 12/25/26;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Pre_Run_ThenSaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Run', 'Pre', 'Lang');
        Chain.StartReport('SaveAs');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;init L=1033 R=;pre L=1033 R= Yes 1,234.5 12/25/26;dataset language="en-US" formatRegion="en-US"> <DataItem language="en-US" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234.5</Column> <Column name="YesText">Yes</Column> ;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Pre_Execute_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Execute', 'Pre', 'Lang');
        Chain.Read();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;language 2067;region ;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Pre_Execute_ThenRunModal()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Execute', 'Pre', 'Lang');
        Chain.StartReport('RunModal');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Pre_Execute_ThenRun()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Execute', 'Pre', 'Lang');
        Chain.StartReport('Run');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Pre_Execute_ThenExecute()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Execute', 'Pre', 'Lang');
        Chain.StartReport('Execute');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Pre_Execute_ThenSaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Execute', 'Pre', 'Lang');
        Chain.StartReport('SaveAs');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Pre_SaveAs_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('SaveAs', 'Pre', 'Lang');
        Chain.Read();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;dataset language="nl-BE" formatRegion="en-US"> <DataItem language="nl-BE" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234.5</Column> <Column name="YesText">Ja</Column> ;|;language 2067;region ;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Pre_SaveAs_ThenRunModal()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('SaveAs', 'Pre', 'Lang');
        Chain.StartReport('RunModal');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;dataset language="nl-BE" formatRegion="en-US"> <DataItem language="nl-BE" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234.5</Column> <Column name="YesText">Ja</Column> ;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Pre_SaveAs_ThenRun()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('SaveAs', 'Pre', 'Lang');
        Chain.StartReport('Run');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;dataset language="nl-BE" formatRegion="en-US"> <DataItem language="nl-BE" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234.5</Column> <Column name="YesText">Ja</Column> ;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Pre_SaveAs_ThenExecute()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('SaveAs', 'Pre', 'Lang');
        Chain.StartReport('Execute');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;dataset language="nl-BE" formatRegion="en-US"> <DataItem language="nl-BE" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234.5</Column> <Column name="YesText">Ja</Column> ;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Pre_SaveAs_ThenSaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('SaveAs', 'Pre', 'Lang');
        Chain.StartReport('SaveAs');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;dataset language="nl-BE" formatRegion="en-US"> <DataItem language="nl-BE" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234.5</Column> <Column name="YesText">Ja</Column> ;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Caller_RunModal_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('RunModal', 'Caller', 'Lang');
        Chain.Read();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;language 2067;region ;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Caller_RunModal_ThenRunModal()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('RunModal', 'Caller', 'Lang');
        Chain.StartReport('RunModal');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Caller_RunModal_ThenRun()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('RunModal', 'Caller', 'Lang');
        Chain.StartReport('Run');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Caller_RunModal_ThenExecute()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('RunModal', 'Caller', 'Lang');
        Chain.StartReport('Execute');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Caller_RunModal_ThenSaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('RunModal', 'Caller', 'Lang');
        Chain.StartReport('SaveAs');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Caller_Run_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Run', 'Caller', 'Lang');
        Chain.Read();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;init L=1033 R=;language -1;region ;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Caller_Run_ThenRunModal()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Run', 'Caller', 'Lang');
        Chain.StartReport('RunModal');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;init L=1033 R=;pre L=1033 R= Yes 1,234.5 12/25/26;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Caller_Run_ThenRun()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Run', 'Caller', 'Lang');
        Chain.StartReport('Run');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;init L=1033 R=;pre L=1033 R= Yes 1,234.5 12/25/26;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Caller_Run_ThenExecute()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Run', 'Caller', 'Lang');
        Chain.StartReport('Execute');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;init L=1033 R=;pre L=1033 R= Yes 1,234.5 12/25/26;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Caller_Run_ThenSaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Run', 'Caller', 'Lang');
        Chain.StartReport('SaveAs');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;init L=1033 R=;pre L=1033 R= Yes 1,234.5 12/25/26;dataset language="en-US" formatRegion="en-US"> <DataItem language="en-US" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234.5</Column> <Column name="YesText">Yes</Column> ;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Caller_Execute_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Execute', 'Caller', 'Lang');
        Chain.Read();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;language 2067;region ;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Caller_Execute_ThenRunModal()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Execute', 'Caller', 'Lang');
        Chain.StartReport('RunModal');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Caller_Execute_ThenRun()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Execute', 'Caller', 'Lang');
        Chain.StartReport('Run');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Caller_Execute_ThenExecute()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Execute', 'Caller', 'Lang');
        Chain.StartReport('Execute');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Caller_Execute_ThenSaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Execute', 'Caller', 'Lang');
        Chain.StartReport('SaveAs');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Caller_SaveAs_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('SaveAs', 'Caller', 'Lang');
        Chain.Read();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;dataset language="nl-BE" formatRegion="en-US"> <DataItem language="nl-BE" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234.5</Column> <Column name="YesText">Ja</Column> ;|;language 2067;region ;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Caller_SaveAs_ThenRunModal()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('SaveAs', 'Caller', 'Lang');
        Chain.StartReport('RunModal');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;dataset language="nl-BE" formatRegion="en-US"> <DataItem language="nl-BE" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234.5</Column> <Column name="YesText">Ja</Column> ;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Caller_SaveAs_ThenRun()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('SaveAs', 'Caller', 'Lang');
        Chain.StartReport('Run');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;dataset language="nl-BE" formatRegion="en-US"> <DataItem language="nl-BE" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234.5</Column> <Column name="YesText">Ja</Column> ;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Caller_SaveAs_ThenExecute()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('SaveAs', 'Caller', 'Lang');
        Chain.StartReport('Execute');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;dataset language="nl-BE" formatRegion="en-US"> <DataItem language="nl-BE" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234.5</Column> <Column name="YesText">Ja</Column> ;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Lang_Caller_SaveAs_ThenSaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('SaveAs', 'Caller', 'Lang');
        Chain.StartReport('SaveAs');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=2067 R= Ja 1,234.5 12/25/26;dataset language="nl-BE" formatRegion="en-US"> <DataItem language="nl-BE" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234.5</Column> <Column name="YesText">Ja</Column> ;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Init_RunModal_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('RunModal', 'Init', 'Region');
        Chain.Read();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;language -1;region de-DE;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Init_RunModal_ThenRunModal()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('RunModal', 'Init', 'Region');
        Chain.StartReport('RunModal');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Init_RunModal_ThenRun()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('RunModal', 'Init', 'Region');
        Chain.StartReport('Run');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Init_RunModal_ThenExecute()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('RunModal', 'Init', 'Region');
        Chain.StartReport('Execute');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Init_RunModal_ThenSaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('RunModal', 'Init', 'Region');
        Chain.StartReport('SaveAs');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Init_Run_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Run', 'Init', 'Region');
        Chain.Read();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;init L=1033 R=;language -1;region ;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Init_Run_ThenRunModal()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Run', 'Init', 'Region');
        Chain.StartReport('RunModal');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;init L=1033 R=;pre L=1033 R= Yes 1,234.5 12/25/26;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Init_Run_ThenRun()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Run', 'Init', 'Region');
        Chain.StartReport('Run');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;init L=1033 R=;pre L=1033 R= Yes 1,234.5 12/25/26;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Init_Run_ThenExecute()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Run', 'Init', 'Region');
        Chain.StartReport('Execute');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;init L=1033 R=;pre L=1033 R= Yes 1,234.5 12/25/26;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Init_Run_ThenSaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Run', 'Init', 'Region');
        Chain.StartReport('SaveAs');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;init L=1033 R=;pre L=1033 R= Yes 1,234.5 12/25/26;dataset language="en-US" formatRegion="en-US"> <DataItem language="en-US" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234.5</Column> <Column name="YesText">Yes</Column> ;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Init_Execute_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Execute', 'Init', 'Region');
        Chain.Read();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;language -1;region de-DE;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Init_Execute_ThenRunModal()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Execute', 'Init', 'Region');
        Chain.StartReport('RunModal');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Init_Execute_ThenRun()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Execute', 'Init', 'Region');
        Chain.StartReport('Run');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Init_Execute_ThenExecute()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Execute', 'Init', 'Region');
        Chain.StartReport('Execute');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Init_Execute_ThenSaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Execute', 'Init', 'Region');
        Chain.StartReport('SaveAs');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Init_SaveAs_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('SaveAs', 'Init', 'Region');
        Chain.Read();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;dataset language="en-US" formatRegion="de-DE"> <DataItem language="en-US" formatRegion="de-DE" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234,5</Column> <Column name="YesText">Yes</Column> ;|;language -1;region de-DE;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Init_SaveAs_ThenRunModal()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('SaveAs', 'Init', 'Region');
        Chain.StartReport('RunModal');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;dataset language="en-US" formatRegion="de-DE"> <DataItem language="en-US" formatRegion="de-DE" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234,5</Column> <Column name="YesText">Yes</Column> ;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Init_SaveAs_ThenRun()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('SaveAs', 'Init', 'Region');
        Chain.StartReport('Run');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;dataset language="en-US" formatRegion="de-DE"> <DataItem language="en-US" formatRegion="de-DE" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234,5</Column> <Column name="YesText">Yes</Column> ;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Init_SaveAs_ThenExecute()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('SaveAs', 'Init', 'Region');
        Chain.StartReport('Execute');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;dataset language="en-US" formatRegion="de-DE"> <DataItem language="en-US" formatRegion="de-DE" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234,5</Column> <Column name="YesText">Yes</Column> ;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Init_SaveAs_ThenSaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('SaveAs', 'Init', 'Region');
        Chain.StartReport('SaveAs');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;dataset language="en-US" formatRegion="de-DE"> <DataItem language="en-US" formatRegion="de-DE" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234,5</Column> <Column name="YesText">Yes</Column> ;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Pre_RunModal_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('RunModal', 'Pre', 'Region');
        Chain.Read();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;language -1;region de-DE;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Pre_RunModal_ThenRunModal()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('RunModal', 'Pre', 'Region');
        Chain.StartReport('RunModal');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Pre_RunModal_ThenRun()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('RunModal', 'Pre', 'Region');
        Chain.StartReport('Run');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Pre_RunModal_ThenExecute()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('RunModal', 'Pre', 'Region');
        Chain.StartReport('Execute');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Pre_RunModal_ThenSaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('RunModal', 'Pre', 'Region');
        Chain.StartReport('SaveAs');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Pre_Run_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Run', 'Pre', 'Region');
        Chain.Read();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;init L=1033 R=;language -1;region ;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Pre_Run_ThenRunModal()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Run', 'Pre', 'Region');
        Chain.StartReport('RunModal');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;init L=1033 R=;pre L=1033 R= Yes 1,234.5 12/25/26;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Pre_Run_ThenRun()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Run', 'Pre', 'Region');
        Chain.StartReport('Run');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;init L=1033 R=;pre L=1033 R= Yes 1,234.5 12/25/26;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Pre_Run_ThenExecute()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Run', 'Pre', 'Region');
        Chain.StartReport('Execute');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;init L=1033 R=;pre L=1033 R= Yes 1,234.5 12/25/26;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Pre_Run_ThenSaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Run', 'Pre', 'Region');
        Chain.StartReport('SaveAs');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;init L=1033 R=;pre L=1033 R= Yes 1,234.5 12/25/26;dataset language="en-US" formatRegion="en-US"> <DataItem language="en-US" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234.5</Column> <Column name="YesText">Yes</Column> ;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Pre_Execute_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Execute', 'Pre', 'Region');
        Chain.Read();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;language -1;region de-DE;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Pre_Execute_ThenRunModal()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Execute', 'Pre', 'Region');
        Chain.StartReport('RunModal');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Pre_Execute_ThenRun()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Execute', 'Pre', 'Region');
        Chain.StartReport('Run');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Pre_Execute_ThenExecute()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Execute', 'Pre', 'Region');
        Chain.StartReport('Execute');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Pre_Execute_ThenSaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Execute', 'Pre', 'Region');
        Chain.StartReport('SaveAs');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Pre_SaveAs_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('SaveAs', 'Pre', 'Region');
        Chain.Read();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;dataset language="en-US" formatRegion="de-DE"> <DataItem language="en-US" formatRegion="de-DE" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234,5</Column> <Column name="YesText">Yes</Column> ;|;language -1;region de-DE;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Pre_SaveAs_ThenRunModal()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('SaveAs', 'Pre', 'Region');
        Chain.StartReport('RunModal');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;dataset language="en-US" formatRegion="de-DE"> <DataItem language="en-US" formatRegion="de-DE" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234,5</Column> <Column name="YesText">Yes</Column> ;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Pre_SaveAs_ThenRun()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('SaveAs', 'Pre', 'Region');
        Chain.StartReport('Run');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;dataset language="en-US" formatRegion="de-DE"> <DataItem language="en-US" formatRegion="de-DE" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234,5</Column> <Column name="YesText">Yes</Column> ;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Pre_SaveAs_ThenExecute()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('SaveAs', 'Pre', 'Region');
        Chain.StartReport('Execute');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;dataset language="en-US" formatRegion="de-DE"> <DataItem language="en-US" formatRegion="de-DE" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234,5</Column> <Column name="YesText">Yes</Column> ;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Pre_SaveAs_ThenSaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('SaveAs', 'Pre', 'Region');
        Chain.StartReport('SaveAs');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;dataset language="en-US" formatRegion="de-DE"> <DataItem language="en-US" formatRegion="de-DE" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234,5</Column> <Column name="YesText">Yes</Column> ;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Caller_RunModal_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('RunModal', 'Caller', 'Region');
        Chain.Read();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;language -1;region de-DE;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Caller_RunModal_ThenRunModal()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('RunModal', 'Caller', 'Region');
        Chain.StartReport('RunModal');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Caller_RunModal_ThenRun()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('RunModal', 'Caller', 'Region');
        Chain.StartReport('Run');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Caller_RunModal_ThenExecute()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('RunModal', 'Caller', 'Region');
        Chain.StartReport('Execute');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Caller_RunModal_ThenSaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('RunModal', 'Caller', 'Region');
        Chain.StartReport('SaveAs');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Caller_Run_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Run', 'Caller', 'Region');
        Chain.Read();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;init L=1033 R=;language -1;region ;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Caller_Run_ThenRunModal()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Run', 'Caller', 'Region');
        Chain.StartReport('RunModal');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;init L=1033 R=;pre L=1033 R= Yes 1,234.5 12/25/26;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Caller_Run_ThenRun()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Run', 'Caller', 'Region');
        Chain.StartReport('Run');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;init L=1033 R=;pre L=1033 R= Yes 1,234.5 12/25/26;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Caller_Run_ThenExecute()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Run', 'Caller', 'Region');
        Chain.StartReport('Execute');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;init L=1033 R=;pre L=1033 R= Yes 1,234.5 12/25/26;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Caller_Run_ThenSaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Run', 'Caller', 'Region');
        Chain.StartReport('SaveAs');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;init L=1033 R=;pre L=1033 R= Yes 1,234.5 12/25/26;dataset language="en-US" formatRegion="en-US"> <DataItem language="en-US" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234.5</Column> <Column name="YesText">Yes</Column> ;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Caller_Execute_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Execute', 'Caller', 'Region');
        Chain.Read();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;language -1;region de-DE;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Caller_Execute_ThenRunModal()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Execute', 'Caller', 'Region');
        Chain.StartReport('RunModal');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Caller_Execute_ThenRun()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Execute', 'Caller', 'Region');
        Chain.StartReport('Run');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Caller_Execute_ThenExecute()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Execute', 'Caller', 'Region');
        Chain.StartReport('Execute');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Caller_Execute_ThenSaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('Execute', 'Caller', 'Region');
        Chain.StartReport('SaveAs');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Caller_SaveAs_ThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('SaveAs', 'Caller', 'Region');
        Chain.Read();
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;dataset language="en-US" formatRegion="de-DE"> <DataItem language="en-US" formatRegion="de-DE" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234,5</Column> <Column name="YesText">Yes</Column> ;|;language -1;region de-DE;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Caller_SaveAs_ThenRunModal()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('SaveAs', 'Caller', 'Region');
        Chain.StartReport('RunModal');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;dataset language="en-US" formatRegion="de-DE"> <DataItem language="en-US" formatRegion="de-DE" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234,5</Column> <Column name="YesText">Yes</Column> ;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Caller_SaveAs_ThenRun()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('SaveAs', 'Caller', 'Region');
        Chain.StartReport('Run');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;dataset language="en-US" formatRegion="de-DE"> <DataItem language="en-US" formatRegion="de-DE" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234,5</Column> <Column name="YesText">Yes</Column> ;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Caller_SaveAs_ThenExecute()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('SaveAs', 'Caller', 'Region');
        Chain.StartReport('Execute');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;dataset language="en-US" formatRegion="de-DE"> <DataItem language="en-US" formatRegion="de-DE" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234,5</Column> <Column name="YesText">Yes</Column> ;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure Region_Caller_SaveAs_ThenSaveAs()
    var
        Observer: Codeunit "Probe Observer";
        Chain: Codeunit "LT RVS Chain";
    begin
        Chain.FirstStart('SaveAs', 'Caller', 'Region');
        Chain.StartReport('SaveAs');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1033 R=;pre L=1033 R=de-DE Yes 1.234,5 25.12.26;dataset language="en-US" formatRegion="de-DE"> <DataItem language="en-US" formatRegion="de-DE" name="Loop" tableId="2000000026"> <Column name="Amount" decimalformatter="#,##0.00">1234,5</Column> <Column name="YesText">Yes</Column> ;|;error The object has been run. Use the function CLEAR(Report).;');
        Observer.Verify();
    end;

    [Test]
    procedure OuterRun_1031_InnerRunModal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.StartOuter('RunModal', 1031);
        Report.Run(Report::"LT RVS Outer Proc", false);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1031 R=;Ja 1,234.5 12/25/26 Beta Two cap;pre L=1031 R=;outer L=1031 R=;');
        Observer.Verify();
    end;

    [Test]
    procedure OuterRun_2067_InnerRunModal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.StartOuter('RunModal', 2067);
        Report.Run(Report::"LT RVS Outer Proc", false);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=2067 R=;Ja 1,234.5 12/25/26 Beta Two cap;pre L=2067 R=;outer L=2067 R=;');
        Observer.Verify();
    end;

    [Test]
    procedure OuterRun_1031_InnerSaveAs()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.StartOuter('SaveAs', 1031);
        Report.Run(Report::"LT RVS Outer Proc", false);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1031 R=;Ja 1,234.5 12/25/26 Beta Two cap;pre L=1031 R=;dataset language="de-DE" formatRegion="en-US"> <DataItem language="de-DE" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Number">1</Column> ;outer L=1031 R=;');
        Observer.Verify();
    end;

    [Test]
    procedure OuterRun_2067_InnerSaveAs()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.StartOuter('SaveAs', 2067);
        Report.Run(Report::"LT RVS Outer Proc", false);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=2067 R=;Ja 1,234.5 12/25/26 Beta Two cap;pre L=2067 R=;dataset language="nl-BE" formatRegion="en-US"> <DataItem language="nl-BE" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Number">1</Column> ;outer L=2067 R=;');
        Observer.Verify();
    end;

    [Test]
    procedure OuterRun_1031_InnerProcedure()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.StartOuter('Procedure', 1031);
        Report.Run(Report::"LT RVS Outer Proc", false);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1031 R=;Ja 1,234.5 12/25/26 Beta Two cap;touch;outer L=1031 R=;');
        Observer.Verify();
    end;

    [Test]
    procedure OuterRun_2067_InnerProcedure()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.StartOuter('Procedure', 2067);
        Report.Run(Report::"LT RVS Outer Proc", false);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=2067 R=;Ja 1,234.5 12/25/26 Beta Two cap;touch;outer L=2067 R=;');
        Observer.Verify();
    end;

    [Test]
    procedure OuterRun_1031_InnerLanguage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.StartOuter('Language', 1031);
        Report.Run(Report::"LT RVS Outer Proc", false);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1031 R=;Ja 1,234.5 12/25/26 Beta Two cap;language -1;outer L=1031 R=;');
        Observer.Verify();
    end;

    [Test]
    procedure OuterRun_2067_InnerLanguage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.StartOuter('Language', 2067);
        Report.Run(Report::"LT RVS Outer Proc", false);
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=2067 R=;Ja 1,234.5 12/25/26 Beta Two cap;language -1;outer L=2067 R=;');
        Observer.Verify();
    end;

    [Test]
    procedure OuterExecute_1031_InnerRunModal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.StartOuter('RunModal', 1031);
        Report.Execute(Report::"LT RVS Outer Proc", '');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1031 R=;Ja 1,234.5 12/25/26 Beta Two cap;pre L=1031 R=;outer L=1031 R=;');
        Observer.Verify();
    end;

    [Test]
    procedure OuterExecute_2067_InnerRunModal()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.StartOuter('RunModal', 2067);
        Report.Execute(Report::"LT RVS Outer Proc", '');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=2067 R=;Ja 1,234.5 12/25/26 Beta Two cap;pre L=2067 R=;outer L=2067 R=;');
        Observer.Verify();
    end;

    [Test]
    procedure OuterExecute_1031_InnerSaveAs()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.StartOuter('SaveAs', 1031);
        Report.Execute(Report::"LT RVS Outer Proc", '');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1031 R=;Ja 1,234.5 12/25/26 Beta Two cap;pre L=1031 R=;dataset language="de-DE" formatRegion="en-US"> <DataItem language="de-DE" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Number">1</Column> ;outer L=1031 R=;');
        Observer.Verify();
    end;

    [Test]
    procedure OuterExecute_2067_InnerSaveAs()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.StartOuter('SaveAs', 2067);
        Report.Execute(Report::"LT RVS Outer Proc", '');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=2067 R=;Ja 1,234.5 12/25/26 Beta Two cap;pre L=2067 R=;dataset language="nl-BE" formatRegion="en-US"> <DataItem language="nl-BE" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Number">1</Column> ;outer L=2067 R=;');
        Observer.Verify();
    end;

    [Test]
    procedure OuterExecute_1031_InnerProcedure()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.StartOuter('Procedure', 1031);
        Report.Execute(Report::"LT RVS Outer Proc", '');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1031 R=;Ja 1,234.5 12/25/26 Beta Two cap;touch;outer L=1031 R=;');
        Observer.Verify();
    end;

    [Test]
    procedure OuterExecute_2067_InnerProcedure()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.StartOuter('Procedure', 2067);
        Report.Execute(Report::"LT RVS Outer Proc", '');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=2067 R=;Ja 1,234.5 12/25/26 Beta Two cap;touch;outer L=2067 R=;');
        Observer.Verify();
    end;

    [Test]
    procedure OuterExecute_1031_InnerLanguage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.StartOuter('Language', 1031);
        Report.Execute(Report::"LT RVS Outer Proc", '');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1031 R=;Ja 1,234.5 12/25/26 Beta Two cap;language -1;outer L=1031 R=;');
        Observer.Verify();
    end;

    [Test]
    procedure OuterExecute_2067_InnerLanguage()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.StartOuter('Language', 2067);
        Report.Execute(Report::"LT RVS Outer Proc", '');
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=2067 R=;Ja 1,234.5 12/25/26 Beta Two cap;language -1;outer L=2067 R=;');
        Observer.Verify();
    end;

    [Test]
    procedure OuterSaveAs_1031_InnerRunModal()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Mode.StartOuter('RunModal', 1031);
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        Report.SaveAs(Report::"LT RVS Outer Data", '', ReportFormat::Xml, OutS);
        Mode.Note(Mode.Dataset(TempBlob));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1031 R=;Ja 1,234.5 12/25/26 Beta Two cap;pre L=1031 R=;outer L=1031 R=;dataset language="de-DE" formatRegion="en-US"> <DataItem language="de-DE" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Number">1</Column> ;');
        Observer.Verify();
    end;

    [Test]
    procedure OuterSaveAs_2067_InnerRunModal()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Mode.StartOuter('RunModal', 2067);
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        Report.SaveAs(Report::"LT RVS Outer Data", '', ReportFormat::Xml, OutS);
        Mode.Note(Mode.Dataset(TempBlob));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=2067 R=;Ja 1,234.5 12/25/26 Beta Two cap;pre L=2067 R=;outer L=2067 R=;dataset language="nl-BE" formatRegion="en-US"> <DataItem language="nl-BE" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Number">1</Column> ;');
        Observer.Verify();
    end;

    [Test]
    procedure OuterSaveAs_1031_InnerSaveAs()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Mode.StartOuter('SaveAs', 1031);
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        Report.SaveAs(Report::"LT RVS Outer Data", '', ReportFormat::Xml, OutS);
        Mode.Note(Mode.Dataset(TempBlob));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1031 R=;Ja 1,234.5 12/25/26 Beta Two cap;pre L=1031 R=;dataset language="de-DE" formatRegion="en-US"> <DataItem language="de-DE" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Number">1</Column> ;outer L=1031 R=;dataset language="de-DE" formatRegion="en-US"> <DataItem language="de-DE" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Number">1</Column> ;');
        Observer.Verify();
    end;

    [Test]
    procedure OuterSaveAs_2067_InnerSaveAs()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Mode.StartOuter('SaveAs', 2067);
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        Report.SaveAs(Report::"LT RVS Outer Data", '', ReportFormat::Xml, OutS);
        Mode.Note(Mode.Dataset(TempBlob));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=2067 R=;Ja 1,234.5 12/25/26 Beta Two cap;pre L=2067 R=;dataset language="nl-BE" formatRegion="en-US"> <DataItem language="nl-BE" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Number">1</Column> ;outer L=2067 R=;dataset language="nl-BE" formatRegion="en-US"> <DataItem language="nl-BE" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Number">1</Column> ;');
        Observer.Verify();
    end;

    [Test]
    procedure OuterSaveAs_1031_InnerProcedure()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Mode.StartOuter('Procedure', 1031);
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        Report.SaveAs(Report::"LT RVS Outer Data", '', ReportFormat::Xml, OutS);
        Mode.Note(Mode.Dataset(TempBlob));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1031 R=;Ja 1,234.5 12/25/26 Beta Two cap;touch;outer L=1031 R=;dataset language="de-DE" formatRegion="en-US"> <DataItem language="de-DE" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Number">1</Column> ;');
        Observer.Verify();
    end;

    [Test]
    procedure OuterSaveAs_2067_InnerProcedure()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Mode.StartOuter('Procedure', 2067);
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        Report.SaveAs(Report::"LT RVS Outer Data", '', ReportFormat::Xml, OutS);
        Mode.Note(Mode.Dataset(TempBlob));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=2067 R=;Ja 1,234.5 12/25/26 Beta Two cap;touch;outer L=2067 R=;dataset language="nl-BE" formatRegion="en-US"> <DataItem language="nl-BE" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Number">1</Column> ;');
        Observer.Verify();
    end;

    [Test]
    procedure OuterSaveAs_1031_InnerLanguage()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Mode.StartOuter('Language', 1031);
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        Report.SaveAs(Report::"LT RVS Outer Data", '', ReportFormat::Xml, OutS);
        Mode.Note(Mode.Dataset(TempBlob));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=1031 R=;Ja 1,234.5 12/25/26 Beta Two cap;language -1;outer L=1031 R=;dataset language="de-DE" formatRegion="en-US"> <DataItem language="de-DE" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Number">1</Column> ;');
        Observer.Verify();
    end;

    [Test]
    procedure OuterSaveAs_2067_InnerLanguage()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Mode.StartOuter('Language', 2067);
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        Report.SaveAs(Report::"LT RVS Outer Data", '', ReportFormat::Xml, OutS);
        Mode.Note(Mode.Dataset(TempBlob));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'init L=2067 R=;Ja 1,234.5 12/25/26 Beta Two cap;language -1;outer L=2067 R=;dataset language="nl-BE" formatRegion="en-US"> <DataItem language="nl-BE" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Number">1</Column> ;');
        Observer.Verify();
    end;

    [Test]
    procedure Label_GlobalLanguage1031InPreReport_SaveAs()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Mode.Start('', '');
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        Report.SaveAs(Report::"LT RVS Label Rpt", '', ReportFormat::Xml, OutS);
        GlobalLanguage(1033);
        Mode.Note(Mode.Dataset(TempBlob));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'dataset language="de-DE" formatRegion="en-US"> <Labels> <Label name="PageLbl">Page</Label> <Label name="MlLbl">Total</Label> <DataItem language="de-DE" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Number">1</Column> ;');
        Observer.Verify();
    end;

    [Test]
    procedure Caption_GlobalLanguage1031InPreReport_SaveAs()
    var
        Observer: Codeunit "Probe Observer";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        Mode.Start('', '');
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        Report.SaveAs(Report::"LT RVS Caption Rpt", '', ReportFormat::Xml, OutS);
        GlobalLanguage(1033);
        Mode.Note(Mode.Dataset(TempBlob));
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('seen', 'dataset language="de-DE" formatRegion="en-US"> <Labels> <Label name="NumberCaption">Anzahl</Label> <DataItem language="de-DE" formatRegion="en-US" name="Loop" tableId="2000000026"> <Column name="Number">1</Column> ;');
        Observer.Verify();
    end;

    [Test]
    procedure RegionFr_SetLanguageThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RVS Name Rpt";
    begin
        Mode.StartOuter('fr', 0);
        asserterror Rpt.Language := 1031;
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'An unsupported language was selected (''fr'' - ''Requested culture is not supported by the current platform'').');
        Observer.Expect('seen', '');
        Observer.Verify();
    end;

    [Test]
    procedure RegionFr_ReadRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RVS Name Rpt";
    begin
        Mode.StartOuter('fr', 0);
        asserterror Mode.Note('region ' + Rpt.FormatRegion);
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'An unsupported language was selected (''fr'' - ''Requested culture is not supported by the current platform'').');
        Observer.Expect('seen', '');
        Observer.Verify();
    end;

    [Test]
    procedure RegionXxYY_SetLanguageThenRead()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RVS Name Rpt";
    begin
        Mode.StartOuter('xx-YY', 0);
        asserterror Rpt.Language := 1031;
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'An unsupported language was selected (''xx-YY'' - ''Requested culture is not supported by the current platform'').');
        Observer.Expect('seen', '');
        Observer.Verify();
    end;

    [Test]
    procedure RegionXxYY_ReadRegion()
    var
        Observer: Codeunit "Probe Observer";
        Rpt: Report "LT RVS Name Rpt";
    begin
        Mode.StartOuter('xx-YY', 0);
        asserterror Mode.Note('region ' + Rpt.FormatRegion);
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('seen', Mode.GetSeen());
        Observer.Expect('error', 'An unsupported language was selected (''xx-YY'' - ''Requested culture is not supported by the current platform'').');
        Observer.Expect('seen', '');
        Observer.Verify();
    end;
}
