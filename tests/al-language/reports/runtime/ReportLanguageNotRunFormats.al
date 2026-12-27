// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/reportinstance-language-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); Temp Blob (System Application); own reports 96770, 96771, 67900 and 67901, codeunits 96772, 96775 and 69997.
// Probe: the area table of al-runner reports ("Format after CurrReport.Language in a report not started by Run"). reports/
//   W3ReportObjectIdPreviewLanguage.al:599 Language_Set1031_FormatAndColumns shows that Format changes after CurrReport.Language := 1031 in a
//   SaveAs (Format of a Boolean writes Ja) but not which texts change. This file sets CurrReport.Language := 2067 (Dutch, Belgium) and records
//   the Format texts of Date, Decimal, Boolean, Time, DateTime, Integer and the Month Text / Weekday Text parts, in OnPreReport, OnAfterGetRecord
//   and OnPostReport and after the report ends, for each way a report is started: variable and static SaveAs (Xml), variable and static Execute,
//   variable Run and static RunModal (control: started by Run), a procedure of a report variable that is not running, the Language of the report
//   variable before SaveAs, and Language with FormatRegion nl-BE.
//   Added (al-runner 8094): CurrReport.Language set alone, no FormatRegion, to 1033, 2057, 1031 and 3079 in OnInitReport, OnPreReport and OnAfterGetRecord (and a
//   control with none), started by SaveAs (Xml) and by Run and RunModal with a request page handler. Report 67900 has a Date, a Decimal with and without DecimalPlaces,
//   an Integer, a Boolean and an Option column; the tests record the dataset columns, the DataItem language and formatRegion attributes and the Format texts.
//   The tests set the session language themselves (1033; 1031 in the six Language1033 cells, so that setting 1033 has to change the texts) and put it back, so the
//   texts do not depend on the session the suite runs in.
// Area: reports/runtime, CurrReport.Language and Format.
// BC versions: 27.5, 28.5, 29.0. The expected values are what the corpus CI legs returned (BC28PLUS where 27.5 differs).

codeunit 96772 "LT RLN Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        ModeValue: Text;

    procedure SetMode(NewMode: Text)
    begin
        ModeValue := NewMode;
        Entries := '';
    end;

    procedure Mode(): Text
    begin
        exit(ModeValue);
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Entries;
        Entries := '';
        exit(Result);
    end;

    // The Format texts the probe compares, in a short form.
    procedure Formats(): Text
    var
        D: Date;
    begin
        D := DMY2Date(25, 12, 2024);
        exit('d=' + Format(D) + ' d4=' + Format(D, 0, 4) + ' mw=' + Format(D, 0, '<Month Text> <Weekday Text>') +
            ' n=' + Format(1234567.891) + ' p=' + Format(1234.5, 0, '<Precision,2:2><Standard Format,0>') + ' i=' + Format(1234567) +
            ' b=' + Format(true) + '/' + Format(false) + ' t=' + Format(143005T) + ' dt=' + Format(CreateDateTime(D, 143005T)) +
            ' gl=' + Format(GlobalLanguage()));
    end;
}

report 96770 "LT RLN Data Rpt"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(DecC; DecVar)
            {
            }
            column(DateC; DateVar)
            {
            }
            column(TimeC; TimeVar)
            {
            }
            column(BoolC; BoolVar)
            {
            }
            column(TextC; TextVar)
            {
            }

            trigger OnAfterGetRecord()
            begin
                DecVar := 1234.5;
                DateVar := DMY2Date(25, 12, 2024);
                TimeVar := 143005T;
                BoolVar := true;
                TextVar := Format(DateVar) + ' ' + Format(DecVar) + ' ' + Format(BoolVar);
                L.Add('row ' + L.Formats());
            end;
        }
    }

    var
        L: Codeunit "LT RLN Log";
        DecVar: Decimal;
        DateVar: Date;
        TimeVar: Time;
        BoolVar: Boolean;
        TextVar: Text;

    trigger OnPreReport()
    begin
        case L.Mode() of
            'lang':
                CurrReport.Language := 2067;
            'lang region':
                begin
                    CurrReport.Language := 2067;
                    CurrReport.FormatRegion := 'nl-BE';
                end;
        end;
        L.Add('pre lang=' + Format(CurrReport.Language) + ' region=[' + CurrReport.FormatRegion + '] ' + L.Formats());
    end;

    trigger OnPostReport()
    begin
        L.Add('post ' + L.Formats());
    end;
}

report 96771 "LT RLN Proc Rpt"
{
    UsageCategory = None;
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                L.Add('row ' + L.Formats());
            end;
        }
    }

    var
        L: Codeunit "LT RLN Log";

    trigger OnPreReport()
    begin
        CurrReport.Language := 2067;
        L.Add('pre lang=' + Format(CurrReport.Language) + ' ' + L.Formats());
    end;

    trigger OnPostReport()
    begin
        L.Add('post ' + L.Formats());
    end;

    // Called on a report variable that is not running.
    procedure SetLanguageAndFormat(): Text
    begin
        CurrReport.Language := 2067;
        exit('lang=' + Format(CurrReport.Language) + ' ' + L.Formats());
    end;

    procedure FormatsOnly(): Text
    begin
        exit('lang=' + Format(CurrReport.Language) + ' ' + L.Formats());
    end;
}

codeunit 96775 "LT RLN Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        L: Codeunit "LT RLN Log";

    local procedure Lines(Xml: Text; Marker: Text): Text
    var
        Line: Text;
        Lf: Text[1];
        Result: Text;
    begin
        Lf[1] := 10;
        foreach Line in Xml.Split(Lf) do
            if Line.Contains(Marker) then
                Result += Line.Trim() + '|';
        exit(Result);
    end;

    local procedure Dataset(var TempBlob: Codeunit "Temp Blob"; var Observer: Codeunit "Probe Observer")
    var
        InS: InStream;
        Xml: Text;
        Part: Text;
        Lf: Text[1];
    begin
        Lf[1] := 10;
        TempBlob.CreateInStream(InS);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            Xml += Part + Lf;
        end;
        Observer.Observe('columns', Lines(Xml, '<Column '));
        Observer.Observe('items', Lines(Xml, '<DataItem '));
    end;

    [TryFunction]
    local procedure TryProcedure(var Rpt: Report "LT RLN Proc Rpt"; var Result: Text)
    begin
        Result := Rpt.SetLanguageAndFormat();
    end;

    [TryFunction]
    local procedure TryExecuteVar(var Rpt: Report "LT RLN Proc Rpt")
    begin
        Rpt.Execute('');
    end;

    [TryFunction]
    local procedure TryExecuteStatic()
    begin
        Report.Execute(Report::"LT RLN Proc Rpt", '');
    end;

    [Test]
    procedure RLN_SaveAsVariable_Language2067()
    var
        Rpt: Report "LT RLN Data Rpt";
        TempBlob: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        OutS: OutStream;
    begin
        L.SetMode('lang');
        TempBlob.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Rpt.SaveAs('', ReportFormat::Xml, OutS)));
        Observer.Observe('log', L.Take());
        Dataset(TempBlob, Observer);
        Observer.Observe('after', L.Formats());
        Observer.Expect('saved', 'Yes');
        Observer.Expect('log', 'pre lang=2067 region=[] d=12/25/24 d4=december 25, 2024 mw=december woensdag n=1,234,567.891 p=1,234.50 i=1234567 b=Ja/Nee t= 2:30:05 PM dt=12/25/24 02:30 PM gl=1033;row d=12/25/24 d4=december 25, 2024 mw=december woensdag n=1,234,567.891 p=1,234.50 i=1234567 b=Ja/Nee t= 2:30:05 PM dt=12/25/24 02:30 PM gl=1033;post d=12/25/24 d4=december 25, 2024 mw=december woensdag n=1,234,567.891 p=1,234.50 i=1234567 b=Ja/Nee t= 2:30:05 PM dt=12/25/24 02:30 PM gl=1033;');
        Observer.Expect('columns', '<Column name="DecC" decimalformatter="#,##0.00">1234.5</Column>|<Column name="DateC">12/25/2024</Column>|<Column name="TimeC">2:30:05 PM</Column>|<Column name="BoolC">True</Column>|<Column name="TextC">12/25/24 1,234.5 Ja</Column>|');
#if BC28PLUS
        Observer.Expect('items', '<DataItem language="nl-BE" formatRegion="en-US" name="Row" tableId="2000000026">|');
#else
        Observer.Expect('items', '<DataItem language="nl-BE" formatRegion="en-US" name="Row">|');
#endif
        Observer.Expect('after', 'd=12/25/24 d4=December 25, 2024 mw=December Wednesday n=1,234,567.891 p=1,234.50 i=1234567 b=Yes/No t= 2:30:05 PM dt=12/25/24 02:30 PM gl=1033');
        Observer.Verify();
    end;

    [Test]
    procedure RLN_SaveAsStatic_Language2067()
    var
        TempBlob: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        OutS: OutStream;
    begin
        L.SetMode('lang');
        TempBlob.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Report.SaveAs(Report::"LT RLN Data Rpt", '', ReportFormat::Xml, OutS)));
        Observer.Observe('log', L.Take());
        Dataset(TempBlob, Observer);
        Observer.Observe('after', L.Formats());
        Observer.Expect('saved', 'Yes');
        Observer.Expect('log', 'pre lang=2067 region=[] d=12/25/24 d4=december 25, 2024 mw=december woensdag n=1,234,567.891 p=1,234.50 i=1234567 b=Ja/Nee t= 2:30:05 PM dt=12/25/24 02:30 PM gl=1033;row d=12/25/24 d4=december 25, 2024 mw=december woensdag n=1,234,567.891 p=1,234.50 i=1234567 b=Ja/Nee t= 2:30:05 PM dt=12/25/24 02:30 PM gl=1033;post d=12/25/24 d4=december 25, 2024 mw=december woensdag n=1,234,567.891 p=1,234.50 i=1234567 b=Ja/Nee t= 2:30:05 PM dt=12/25/24 02:30 PM gl=1033;');
        Observer.Expect('columns', '<Column name="DecC" decimalformatter="#,##0.00">1234.5</Column>|<Column name="DateC">12/25/2024</Column>|<Column name="TimeC">2:30:05 PM</Column>|<Column name="BoolC">True</Column>|<Column name="TextC">12/25/24 1,234.5 Ja</Column>|');
#if BC28PLUS
        Observer.Expect('items', '<DataItem language="nl-BE" formatRegion="en-US" name="Row" tableId="2000000026">|');
#else
        Observer.Expect('items', '<DataItem language="nl-BE" formatRegion="en-US" name="Row">|');
#endif
        Observer.Expect('after', 'd=12/25/24 d4=December 25, 2024 mw=December Wednesday n=1,234,567.891 p=1,234.50 i=1234567 b=Yes/No t= 2:30:05 PM dt=12/25/24 02:30 PM gl=1033');
        Observer.Verify();
    end;

    [Test]
    procedure RLN_SaveAsVariable_Language2067AndRegionNlBE()
    var
        Rpt: Report "LT RLN Data Rpt";
        TempBlob: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        OutS: OutStream;
    begin
        L.SetMode('lang region');
        TempBlob.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Rpt.SaveAs('', ReportFormat::Xml, OutS)));
        Observer.Observe('log', L.Take());
        Dataset(TempBlob, Observer);
        Observer.Expect('saved', 'Yes');
        Observer.Expect('log', 'pre lang=2067 region=[nl-BE] d=25/12/24 d4=25 december 2024 mw=december woensdag n=1.234.567,891 p=1.234,50 i=1234567 b=Ja/Nee t=14:30:05 dt=25/12/24 14:30 gl=1033;row d=25/12/24 d4=25 december 2024 mw=december woensdag n=1.234.567,891 p=1.234,50 i=1234567 b=Ja/Nee t=14:30:05 dt=25/12/24 14:30 gl=1033;post d=25/12/24 d4=25 december 2024 mw=december woensdag n=1.234.567,891 p=1.234,50 i=1234567 b=Ja/Nee t=14:30:05 dt=25/12/24 14:30 gl=1033;');
        Observer.Expect('columns', '<Column name="DecC" decimalformatter="#,##0.00">1234,5</Column>|<Column name="DateC">25/12/2024</Column>|<Column name="TimeC">14:30:05</Column>|<Column name="BoolC">True</Column>|<Column name="TextC">25/12/24 1.234,5 Ja</Column>|');
#if BC28PLUS
        Observer.Expect('items', '<DataItem language="nl-BE" formatRegion="nl-BE" name="Row" tableId="2000000026">|');
#else
        Observer.Expect('items', '<DataItem language="nl-BE" formatRegion="nl-BE" name="Row">|');
#endif
        Observer.Verify();
    end;

    // The Language of the report variable set before SaveAs; nothing is set in the report.
    [Test]
    procedure RLN_SaveAsVariable_VariableLanguage2067()
    var
        Rpt: Report "LT RLN Data Rpt";
        TempBlob: Codeunit "Temp Blob";
        Observer: Codeunit "Probe Observer";
        OutS: OutStream;
    begin
        L.SetMode('');
        Rpt.Language := 2067;
        TempBlob.CreateOutStream(OutS);
        Observer.Observe('saved', Format(Rpt.SaveAs('', ReportFormat::Xml, OutS)));
        Observer.Observe('log', L.Take());
        Dataset(TempBlob, Observer);
        Observer.Observe('after', L.Formats());
        Observer.Expect('saved', 'Yes');
        Observer.Expect('log', 'pre lang=2067 region=[] d=12/25/24 d4=december 25, 2024 mw=december woensdag n=1,234,567.891 p=1,234.50 i=1234567 b=Ja/Nee t= 2:30:05 PM dt=12/25/24 02:30 PM gl=1033;row d=12/25/24 d4=december 25, 2024 mw=december woensdag n=1,234,567.891 p=1,234.50 i=1234567 b=Ja/Nee t= 2:30:05 PM dt=12/25/24 02:30 PM gl=1033;post d=12/25/24 d4=december 25, 2024 mw=december woensdag n=1,234,567.891 p=1,234.50 i=1234567 b=Ja/Nee t= 2:30:05 PM dt=12/25/24 02:30 PM gl=1033;');
        Observer.Expect('columns', '<Column name="DecC" decimalformatter="#,##0.00">1234.5</Column>|<Column name="DateC">12/25/2024</Column>|<Column name="TimeC">2:30:05 PM</Column>|<Column name="BoolC">True</Column>|<Column name="TextC">12/25/24 1,234.5 Ja</Column>|');
#if BC28PLUS
        Observer.Expect('items', '<DataItem language="nl-BE" formatRegion="en-US" name="Row" tableId="2000000026">|');
#else
        Observer.Expect('items', '<DataItem language="nl-BE" formatRegion="en-US" name="Row">|');
#endif
        Observer.Expect('after', 'd=12/25/24 d4=December 25, 2024 mw=December Wednesday n=1,234,567.891 p=1,234.50 i=1234567 b=Yes/No t= 2:30:05 PM dt=12/25/24 02:30 PM gl=1033');
        Observer.Verify();
    end;

    [Test]
    procedure RLN_Execute_VariableAndStatic_Language2067()
    var
        Rpt: Report "LT RLN Proc Rpt";
        Observer: Codeunit "Probe Observer";
    begin
        L.SetMode('');
        Observer.Observe('var ok', Format(TryExecuteVar(Rpt)));
        Observer.ObserveError('var');
        Observer.Observe('var log', L.Take());
        Observer.Observe('var after', L.Formats());
        Observer.Observe('static ok', Format(TryExecuteStatic()));
        Observer.ObserveError('static');
        Observer.Observe('static log', L.Take());
        Observer.Expect('var ok', 'Yes');
        Observer.Expect('var|text', '');
        Observer.Expect('var|code', '');
        Observer.Expect('var log', 'pre lang=2067 d=12/25/24 d4=december 25, 2024 mw=december woensdag n=1,234,567.891 p=1,234.50 i=1234567 b=Ja/Nee t= 2:30:05 PM dt=12/25/24 02:30 PM gl=1033;row d=12/25/24 d4=december 25, 2024 mw=december woensdag n=1,234,567.891 p=1,234.50 i=1234567 b=Ja/Nee t= 2:30:05 PM dt=12/25/24 02:30 PM gl=1033;post d=12/25/24 d4=december 25, 2024 mw=december woensdag n=1,234,567.891 p=1,234.50 i=1234567 b=Ja/Nee t= 2:30:05 PM dt=12/25/24 02:30 PM gl=1033;');
        Observer.Expect('var after', 'd=12/25/24 d4=December 25, 2024 mw=December Wednesday n=1,234,567.891 p=1,234.50 i=1234567 b=Yes/No t= 2:30:05 PM dt=12/25/24 02:30 PM gl=1033');
        Observer.Expect('static ok', 'Yes');
        Observer.Expect('static|text', '');
        Observer.Expect('static|code', '');
        Observer.Expect('static log', 'pre lang=2067 d=12/25/24 d4=december 25, 2024 mw=december woensdag n=1,234,567.891 p=1,234.50 i=1234567 b=Ja/Nee t= 2:30:05 PM dt=12/25/24 02:30 PM gl=1033;row d=12/25/24 d4=december 25, 2024 mw=december woensdag n=1,234,567.891 p=1,234.50 i=1234567 b=Ja/Nee t= 2:30:05 PM dt=12/25/24 02:30 PM gl=1033;post d=12/25/24 d4=december 25, 2024 mw=december woensdag n=1,234,567.891 p=1,234.50 i=1234567 b=Ja/Nee t= 2:30:05 PM dt=12/25/24 02:30 PM gl=1033;');
        Observer.Verify();
    end;

    // Control: a report started by Run (variable) and RunModal (static).
    [Test]
    procedure RLN_RunVariable_RunModalStatic_Language2067()
    var
        Rpt: Report "LT RLN Proc Rpt";
        Observer: Codeunit "Probe Observer";
    begin
        L.SetMode('');
        Rpt.UseRequestPage(false);
        Rpt.Run();
        Observer.Observe('run log', L.Take());
        Observer.Observe('run after', L.Formats());
        Report.RunModal(Report::"LT RLN Proc Rpt", false);
        Observer.Observe('runmodal log', L.Take());
        Observer.Expect('run log', 'pre lang=2067 d=12/25/24 d4=december 25, 2024 mw=december woensdag n=1,234,567.891 p=1,234.50 i=1234567 b=Ja/Nee t= 2:30:05 PM dt=12/25/24 02:30 PM gl=1033;row d=12/25/24 d4=december 25, 2024 mw=december woensdag n=1,234,567.891 p=1,234.50 i=1234567 b=Ja/Nee t= 2:30:05 PM dt=12/25/24 02:30 PM gl=1033;post d=12/25/24 d4=december 25, 2024 mw=december woensdag n=1,234,567.891 p=1,234.50 i=1234567 b=Ja/Nee t= 2:30:05 PM dt=12/25/24 02:30 PM gl=1033;');
        Observer.Expect('run after', 'd=12/25/24 d4=December 25, 2024 mw=December Wednesday n=1,234,567.891 p=1,234.50 i=1234567 b=Yes/No t= 2:30:05 PM dt=12/25/24 02:30 PM gl=1033');
        Observer.Expect('runmodal log', 'pre lang=2067 d=12/25/24 d4=december 25, 2024 mw=december woensdag n=1,234,567.891 p=1,234.50 i=1234567 b=Ja/Nee t= 2:30:05 PM dt=12/25/24 02:30 PM gl=1033;row d=12/25/24 d4=december 25, 2024 mw=december woensdag n=1,234,567.891 p=1,234.50 i=1234567 b=Ja/Nee t= 2:30:05 PM dt=12/25/24 02:30 PM gl=1033;post d=12/25/24 d4=december 25, 2024 mw=december woensdag n=1,234,567.891 p=1,234.50 i=1234567 b=Ja/Nee t= 2:30:05 PM dt=12/25/24 02:30 PM gl=1033;');
        Observer.Verify();
    end;

    // CurrReport.Language := 2067 in a procedure of a report variable that is not running, then Format there, in a second procedure of the
    // same variable, and in the test.
    [Test]
    procedure RLN_ProcedureOfAReportNotRunning_Language2067()
    var
        Rpt: Report "LT RLN Proc Rpt";
        Observer: Codeunit "Probe Observer";
        Result: Text;
    begin
        L.SetMode('');
        Observer.Observe('set ok', Format(TryProcedure(Rpt, Result)));
        Observer.ObserveError('set');
        Observer.Observe('set result', Result);
        Observer.Observe('second procedure', Rpt.FormatsOnly());
        Observer.Observe('test', L.Formats());
        Observer.Expect('set ok', 'Yes');
        Observer.Expect('set|text', '');
        Observer.Expect('set|code', '');
        Observer.Expect('set result', 'lang=2067 d=12/25/24 d4=december 25, 2024 mw=december woensdag n=1,234,567.891 p=1,234.50 i=1234567 b=Ja/Nee t= 2:30:05 PM dt=12/25/24 02:30 PM gl=1033');
        Observer.Expect('second procedure', 'lang=2067 d=12/25/24 d4=december 25, 2024 mw=december woensdag n=1,234,567.891 p=1,234.50 i=1234567 b=Ja/Nee t= 2:30:05 PM dt=12/25/24 02:30 PM gl=1033');
        Observer.Expect('test', 'd=12/25/24 d4=December 25, 2024 mw=December Wednesday n=1,234,567.891 p=1,234.50 i=1234567 b=Yes/No t= 2:30:05 PM dt=12/25/24 02:30 PM gl=1033');
        Observer.Verify();
    end;

    // Control: the report sets no language.
    [Test]
    procedure RLN_AloneSaveAs_NoLanguage()
    // CLAIM: the report sets no language, so month, weekday and Boolean texts follow the session language (English at 1033) and the DataItem language attribute is en-US; this is the control for the cells below.
    var
        Observer: Codeunit "Probe Observer";
    begin
        AloneSaveAs(1033, 0, 'none', Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', '');
        Observer.Expect('saved', 'Yes');
        Observer.Expect('log', 'init lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;pre lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;row lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;');
        Observer.Expect('columns', '<Column name="DateC">12/25/2024</Column>|<Column name="DecC" decimalformatter="#,##0.00">1234567.891</Column>|<Column name="DecPlacesC" decimalformatter="#,##0.00">1234567.891</Column>|<Column name="IntC">1234567</Column>|<Column name="BoolC">True</Column>|<Column name="OptC">Second</Column>|');
        Observer.Expect('item', '<DataItem language="en-US" formatRegion="en-US" name="Row">|');
        Observer.Verify();
    end;

    // CurrReport.Language := 1033 in OnInitReport while the session language is 1031, no FormatRegion.
    [Test]
    procedure RLN_AloneSaveAs_OnInitReport_Language1033()
    // CLAIM: CurrReport.Language := 1033 (English, en-US) set alone in OnInitReport while the session language is 1031 makes the month, weekday and Boolean Format texts English (December Wednesday, January, Yes) in all three triggers; the DataItem language attribute is en-US, formatRegion stays en-US, and Date, Decimal, Integer, Option and the dataset columns do not change.
    var
        Observer: Codeunit "Probe Observer";
    begin
        AloneSaveAs(1031, 1033, 'init', Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', '');
        Observer.Expect('saved', 'Yes');
        Observer.Expect('log', 'init lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1031;pre lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1031;row lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1031;');
        Observer.Expect('columns', '<Column name="DateC">12/25/2024</Column>|<Column name="DecC" decimalformatter="#,##0.00">1234567.891</Column>|<Column name="DecPlacesC" decimalformatter="#,##0.00">1234567.891</Column>|<Column name="IntC">1234567</Column>|<Column name="BoolC">True</Column>|<Column name="OptC">Second</Column>|');
        Observer.Expect('item', '<DataItem language="en-US" formatRegion="en-US" name="Row">|');
        Observer.Verify();
    end;

    // CurrReport.Language := 1033 in OnPreReport while the session language is 1031, no FormatRegion.
    [Test]
    procedure RLN_AloneSaveAs_OnPreReport_Language1033()
    // CLAIM: CurrReport.Language := 1033 (English, en-US) set alone in OnPreReport while the session language is 1031 makes the month, weekday and Boolean Format texts English (December Wednesday, January, Yes) in OnPreReport and OnAfterGetRecord, while OnInitReport still reads the session German (Dezember Mittwoch, Januar, Ja); the DataItem language attribute is en-US, formatRegion stays en-US, and Date, Decimal, Integer, Option and the dataset columns do not change.
    var
        Observer: Codeunit "Probe Observer";
    begin
        AloneSaveAs(1031, 1033, 'pre', Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', '');
        Observer.Expect('saved', 'Yes');
        Observer.Expect('log', 'init lang=1031 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Januar n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1031;pre lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1031;row lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1031;');
        Observer.Expect('columns', '<Column name="DateC">12/25/2024</Column>|<Column name="DecC" decimalformatter="#,##0.00">1234567.891</Column>|<Column name="DecPlacesC" decimalformatter="#,##0.00">1234567.891</Column>|<Column name="IntC">1234567</Column>|<Column name="BoolC">True</Column>|<Column name="OptC">Second</Column>|');
        Observer.Expect('item', '<DataItem language="en-US" formatRegion="en-US" name="Row">|');
        Observer.Verify();
    end;

    // CurrReport.Language := 1033 in OnAfterGetRecord while the session language is 1031, no FormatRegion.
    [Test]
    procedure RLN_AloneSaveAs_OnAfterGetRecord_Language1033()
    // CLAIM: CurrReport.Language := 1033 (English, en-US) set alone in OnAfterGetRecord while the session language is 1031 makes the month, weekday and Boolean Format texts English (December Wednesday, January, Yes) in OnAfterGetRecord only, while OnInitReport and OnPreReport still read the session German (Dezember Mittwoch, Januar, Ja); the DataItem language attribute is en-US, formatRegion stays en-US, and Date, Decimal, Integer, Option and the dataset columns do not change.
    var
        Observer: Codeunit "Probe Observer";
    begin
        AloneSaveAs(1031, 1033, 'row', Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', '');
        Observer.Expect('saved', 'Yes');
        Observer.Expect('log', 'init lang=1031 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Januar n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1031;pre lang=1031 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Januar n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1031;row lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1031;');
        Observer.Expect('columns', '<Column name="DateC">12/25/2024</Column>|<Column name="DecC" decimalformatter="#,##0.00">1234567.891</Column>|<Column name="DecPlacesC" decimalformatter="#,##0.00">1234567.891</Column>|<Column name="IntC">1234567</Column>|<Column name="BoolC">True</Column>|<Column name="OptC">Second</Column>|');
        Observer.Expect('item', '<DataItem language="en-US" formatRegion="en-US" name="Row">|');
        Observer.Verify();
    end;

    // CurrReport.Language := 2057 in OnInitReport, no FormatRegion.
    [Test]
    procedure RLN_AloneSaveAs_OnInitReport_Language2057()
    // CLAIM: CurrReport.Language := 2057 (English, en-GB) set alone in OnInitReport makes the month, weekday and Boolean Format texts English (December Wednesday, January, Yes) in all three triggers; the DataItem language attribute is en-GB, formatRegion stays en-US, and Date, Decimal, Integer, Option and the dataset columns do not change.
    var
        Observer: Codeunit "Probe Observer";
    begin
        AloneSaveAs(1033, 2057, 'init', Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', '');
        Observer.Expect('saved', 'Yes');
        Observer.Expect('log', 'init lang=2057 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;pre lang=2057 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;row lang=2057 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;');
        Observer.Expect('columns', '<Column name="DateC">12/25/2024</Column>|<Column name="DecC" decimalformatter="#,##0.00">1234567.891</Column>|<Column name="DecPlacesC" decimalformatter="#,##0.00">1234567.891</Column>|<Column name="IntC">1234567</Column>|<Column name="BoolC">True</Column>|<Column name="OptC">Second</Column>|');
        Observer.Expect('item', '<DataItem language="en-GB" formatRegion="en-US" name="Row">|');
        Observer.Verify();
    end;

    // CurrReport.Language := 2057 in OnPreReport, no FormatRegion.
    [Test]
    procedure RLN_AloneSaveAs_OnPreReport_Language2057()
    // CLAIM: CurrReport.Language := 2057 (English, en-GB) set alone in OnPreReport makes the month, weekday and Boolean Format texts English (December Wednesday, January, Yes) in OnPreReport and OnAfterGetRecord, while OnInitReport still reads the session language; the DataItem language attribute is en-GB, formatRegion stays en-US, and Date, Decimal, Integer, Option and the dataset columns do not change.
    var
        Observer: Codeunit "Probe Observer";
    begin
        AloneSaveAs(1033, 2057, 'pre', Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', '');
        Observer.Expect('saved', 'Yes');
        Observer.Expect('log', 'init lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;pre lang=2057 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;row lang=2057 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;');
        Observer.Expect('columns', '<Column name="DateC">12/25/2024</Column>|<Column name="DecC" decimalformatter="#,##0.00">1234567.891</Column>|<Column name="DecPlacesC" decimalformatter="#,##0.00">1234567.891</Column>|<Column name="IntC">1234567</Column>|<Column name="BoolC">True</Column>|<Column name="OptC">Second</Column>|');
        Observer.Expect('item', '<DataItem language="en-GB" formatRegion="en-US" name="Row">|');
        Observer.Verify();
    end;

    // CurrReport.Language := 2057 in OnAfterGetRecord, no FormatRegion.
    [Test]
    procedure RLN_AloneSaveAs_OnAfterGetRecord_Language2057()
    // CLAIM: CurrReport.Language := 2057 (English, en-GB) set alone in OnAfterGetRecord makes the month, weekday and Boolean Format texts English (December Wednesday, January, Yes) in OnAfterGetRecord only, while OnInitReport and OnPreReport still read the session language; the DataItem language attribute is en-GB, formatRegion stays en-US, and Date, Decimal, Integer, Option and the dataset columns do not change.
    var
        Observer: Codeunit "Probe Observer";
    begin
        AloneSaveAs(1033, 2057, 'row', Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', '');
        Observer.Expect('saved', 'Yes');
        Observer.Expect('log', 'init lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;pre lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;row lang=2057 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;');
        Observer.Expect('columns', '<Column name="DateC">12/25/2024</Column>|<Column name="DecC" decimalformatter="#,##0.00">1234567.891</Column>|<Column name="DecPlacesC" decimalformatter="#,##0.00">1234567.891</Column>|<Column name="IntC">1234567</Column>|<Column name="BoolC">True</Column>|<Column name="OptC">Second</Column>|');
        Observer.Expect('item', '<DataItem language="en-GB" formatRegion="en-US" name="Row">|');
        Observer.Verify();
    end;

    // CurrReport.Language := 1031 in OnInitReport, no FormatRegion.
    [Test]
    procedure RLN_AloneSaveAs_OnInitReport_Language1031()
    // CLAIM: CurrReport.Language := 1031 (German, de-DE) set alone in OnInitReport makes the month, weekday and Boolean Format texts German (Dezember Mittwoch, Januar, Ja) in all three triggers; the DataItem language attribute is de-DE, formatRegion stays en-US, and Date, Decimal, Integer, Option and the dataset columns do not change.
    var
        Observer: Codeunit "Probe Observer";
    begin
        AloneSaveAs(1033, 1031, 'init', Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', '');
        Observer.Expect('saved', 'Yes');
        Observer.Expect('log', 'init lang=1031 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Januar n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;pre lang=1031 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Januar n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;row lang=1031 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Januar n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;');
        Observer.Expect('columns', '<Column name="DateC">12/25/2024</Column>|<Column name="DecC" decimalformatter="#,##0.00">1234567.891</Column>|<Column name="DecPlacesC" decimalformatter="#,##0.00">1234567.891</Column>|<Column name="IntC">1234567</Column>|<Column name="BoolC">True</Column>|<Column name="OptC">Second</Column>|');
        Observer.Expect('item', '<DataItem language="de-DE" formatRegion="en-US" name="Row">|');
        Observer.Verify();
    end;

    // CurrReport.Language := 1031 in OnPreReport, no FormatRegion.
    [Test]
    procedure RLN_AloneSaveAs_OnPreReport_Language1031()
    // CLAIM: CurrReport.Language := 1031 (German, de-DE) set alone in OnPreReport makes the month, weekday and Boolean Format texts German (Dezember Mittwoch, Januar, Ja) in OnPreReport and OnAfterGetRecord, while OnInitReport still reads the session language; the DataItem language attribute is de-DE, formatRegion stays en-US, and Date, Decimal, Integer, Option and the dataset columns do not change.
    var
        Observer: Codeunit "Probe Observer";
    begin
        AloneSaveAs(1033, 1031, 'pre', Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', '');
        Observer.Expect('saved', 'Yes');
        Observer.Expect('log', 'init lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;pre lang=1031 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Januar n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;row lang=1031 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Januar n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;');
        Observer.Expect('columns', '<Column name="DateC">12/25/2024</Column>|<Column name="DecC" decimalformatter="#,##0.00">1234567.891</Column>|<Column name="DecPlacesC" decimalformatter="#,##0.00">1234567.891</Column>|<Column name="IntC">1234567</Column>|<Column name="BoolC">True</Column>|<Column name="OptC">Second</Column>|');
        Observer.Expect('item', '<DataItem language="de-DE" formatRegion="en-US" name="Row">|');
        Observer.Verify();
    end;

    // CurrReport.Language := 1031 in OnAfterGetRecord, no FormatRegion.
    [Test]
    procedure RLN_AloneSaveAs_OnAfterGetRecord_Language1031()
    // CLAIM: CurrReport.Language := 1031 (German, de-DE) set alone in OnAfterGetRecord makes the month, weekday and Boolean Format texts German (Dezember Mittwoch, Januar, Ja) in OnAfterGetRecord only, while OnInitReport and OnPreReport still read the session language; the DataItem language attribute is de-DE, formatRegion stays en-US, and Date, Decimal, Integer, Option and the dataset columns do not change.
    var
        Observer: Codeunit "Probe Observer";
    begin
        AloneSaveAs(1033, 1031, 'row', Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', '');
        Observer.Expect('saved', 'Yes');
        Observer.Expect('log', 'init lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;pre lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;row lang=1031 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Januar n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;');
        Observer.Expect('columns', '<Column name="DateC">12/25/2024</Column>|<Column name="DecC" decimalformatter="#,##0.00">1234567.891</Column>|<Column name="DecPlacesC" decimalformatter="#,##0.00">1234567.891</Column>|<Column name="IntC">1234567</Column>|<Column name="BoolC">True</Column>|<Column name="OptC">Second</Column>|');
        Observer.Expect('item', '<DataItem language="de-DE" formatRegion="en-US" name="Row">|');
        Observer.Verify();
    end;

    // CurrReport.Language := 3079 in OnInitReport, no FormatRegion.
    [Test]
    procedure RLN_AloneSaveAs_OnInitReport_Language3079()
    // CLAIM: CurrReport.Language := 3079 (German, Austria, de-AT) set alone in OnInitReport makes the month, weekday and Boolean Format texts Austrian German (Dezember Mittwoch, Jänner, Ja) in all three triggers; the DataItem language attribute is de-AT, formatRegion stays en-US, and Date, Decimal, Integer, Option and the dataset columns do not change.
    var
        Observer: Codeunit "Probe Observer";
    begin
        AloneSaveAs(1033, 3079, 'init', Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', '');
        Observer.Expect('saved', 'Yes');
        Observer.Expect('log', 'init lang=3079 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Jänner n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;pre lang=3079 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Jänner n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;row lang=3079 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Jänner n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;');
        Observer.Expect('columns', '<Column name="DateC">12/25/2024</Column>|<Column name="DecC" decimalformatter="#,##0.00">1234567.891</Column>|<Column name="DecPlacesC" decimalformatter="#,##0.00">1234567.891</Column>|<Column name="IntC">1234567</Column>|<Column name="BoolC">True</Column>|<Column name="OptC">Second</Column>|');
        Observer.Expect('item', '<DataItem language="de-AT" formatRegion="en-US" name="Row">|');
        Observer.Verify();
    end;

    // CurrReport.Language := 3079 in OnPreReport, no FormatRegion.
    [Test]
    procedure RLN_AloneSaveAs_OnPreReport_Language3079()
    // CLAIM: CurrReport.Language := 3079 (German, Austria, de-AT) set alone in OnPreReport makes the month, weekday and Boolean Format texts Austrian German (Dezember Mittwoch, Jänner, Ja) in OnPreReport and OnAfterGetRecord, while OnInitReport still reads the session language; the DataItem language attribute is de-AT, formatRegion stays en-US, and Date, Decimal, Integer, Option and the dataset columns do not change.
    var
        Observer: Codeunit "Probe Observer";
    begin
        AloneSaveAs(1033, 3079, 'pre', Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', '');
        Observer.Expect('saved', 'Yes');
        Observer.Expect('log', 'init lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;pre lang=3079 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Jänner n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;row lang=3079 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Jänner n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;');
        Observer.Expect('columns', '<Column name="DateC">12/25/2024</Column>|<Column name="DecC" decimalformatter="#,##0.00">1234567.891</Column>|<Column name="DecPlacesC" decimalformatter="#,##0.00">1234567.891</Column>|<Column name="IntC">1234567</Column>|<Column name="BoolC">True</Column>|<Column name="OptC">Second</Column>|');
        Observer.Expect('item', '<DataItem language="de-AT" formatRegion="en-US" name="Row">|');
        Observer.Verify();
    end;

    // CurrReport.Language := 3079 in OnAfterGetRecord, no FormatRegion.
    [Test]
    procedure RLN_AloneSaveAs_OnAfterGetRecord_Language3079()
    // CLAIM: CurrReport.Language := 3079 (German, Austria, de-AT) set alone in OnAfterGetRecord makes the month, weekday and Boolean Format texts Austrian German (Dezember Mittwoch, Jänner, Ja) in OnAfterGetRecord only, while OnInitReport and OnPreReport still read the session language; the DataItem language attribute is de-AT, formatRegion stays en-US, and Date, Decimal, Integer, Option and the dataset columns do not change.
    var
        Observer: Codeunit "Probe Observer";
    begin
        AloneSaveAs(1033, 3079, 'row', Observer);
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', '');
        Observer.Expect('saved', 'Yes');
        Observer.Expect('log', 'init lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;pre lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;row lang=3079 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Jänner n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;');
        Observer.Expect('columns', '<Column name="DateC">12/25/2024</Column>|<Column name="DecC" decimalformatter="#,##0.00">1234567.891</Column>|<Column name="DecPlacesC" decimalformatter="#,##0.00">1234567.891</Column>|<Column name="IntC">1234567</Column>|<Column name="BoolC">True</Column>|<Column name="OptC">Second</Column>|');
        Observer.Expect('item', '<DataItem language="de-AT" formatRegion="en-US" name="Row">|');
        Observer.Verify();
    end;

    // Control: the report sets no language.
    [Test]
    [HandlerFunctions('AloneRequestPageHandler')]
    procedure RLN_AloneRun_NoLanguage()
    // CLAIM: the report sets no language, so month, weekday and Boolean texts follow the session language (English at 1033) in every trigger, for Run and RunModal; this is the control for the cells below.
    var
        Observer: Codeunit "Probe Observer";
    begin
        AloneRun(1033, 0, 'none', Observer);
        Observer.Expect('run error|text', '');
        Observer.Expect('run error|code', '');
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run log', 'init lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;pre lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;row lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;');
        Observer.Expect('runmodal ok', 'Yes');
        Observer.Expect('runmodal error|text', '');
        Observer.Expect('runmodal error|code', '');
        Observer.Expect('runmodal log', 'init lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;pre lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;row lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;');
        Observer.Verify();
    end;

    // CurrReport.Language := 1033 in OnInitReport while the session language is 1031, no FormatRegion.
    [Test]
    [HandlerFunctions('AloneRequestPageHandler')]
    procedure RLN_AloneRun_OnInitReport_Language1033()
    // CLAIM: CurrReport.Language := 1033 (English, en-US) set alone in OnInitReport while the session language is 1031 makes the month, weekday and Boolean Format texts English (December Wednesday, January, Yes) in all three triggers; Date, Decimal, Integer and Option texts do not change, for Run and RunModal.
    var
        Observer: Codeunit "Probe Observer";
    begin
        AloneRun(1031, 1033, 'init', Observer);
        Observer.Expect('run error|text', '');
        Observer.Expect('run error|code', '');
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run log', 'init lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1031;pre lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1031;row lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1031;');
        Observer.Expect('runmodal ok', 'Yes');
        Observer.Expect('runmodal error|text', '');
        Observer.Expect('runmodal error|code', '');
        Observer.Expect('runmodal log', 'init lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1031;pre lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1031;row lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1031;');
        Observer.Verify();
    end;

    // CurrReport.Language := 1033 in OnPreReport while the session language is 1031, no FormatRegion.
    [Test]
    [HandlerFunctions('AloneRequestPageHandler')]
    procedure RLN_AloneRun_OnPreReport_Language1033()
    // CLAIM: CurrReport.Language := 1033 (English, en-US) set alone in OnPreReport while the session language is 1031 makes the month, weekday and Boolean Format texts English (December Wednesday, January, Yes) in OnPreReport and OnAfterGetRecord, while OnInitReport still reads the session German (Dezember Mittwoch, Januar, Ja); Date, Decimal, Integer and Option texts do not change, for Run and RunModal.
    var
        Observer: Codeunit "Probe Observer";
    begin
        AloneRun(1031, 1033, 'pre', Observer);
        Observer.Expect('run error|text', '');
        Observer.Expect('run error|code', '');
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run log', 'init lang=1031 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Januar n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1031;pre lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1031;row lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1031;');
        Observer.Expect('runmodal ok', 'Yes');
        Observer.Expect('runmodal error|text', '');
        Observer.Expect('runmodal error|code', '');
        Observer.Expect('runmodal log', 'init lang=1031 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Januar n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1031;pre lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1031;row lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1031;');
        Observer.Verify();
    end;

    // CurrReport.Language := 1033 in OnAfterGetRecord while the session language is 1031, no FormatRegion.
    [Test]
    [HandlerFunctions('AloneRequestPageHandler')]
    procedure RLN_AloneRun_OnAfterGetRecord_Language1033()
    // CLAIM: CurrReport.Language := 1033 (English, en-US) set alone in OnAfterGetRecord while the session language is 1031 makes the month, weekday and Boolean Format texts English (December Wednesday, January, Yes) in OnAfterGetRecord only, while OnInitReport and OnPreReport still read the session German (Dezember Mittwoch, Januar, Ja); Date, Decimal, Integer and Option texts do not change, for Run and RunModal.
    var
        Observer: Codeunit "Probe Observer";
    begin
        AloneRun(1031, 1033, 'row', Observer);
        Observer.Expect('run error|text', '');
        Observer.Expect('run error|code', '');
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run log', 'init lang=1031 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Januar n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1031;pre lang=1031 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Januar n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1031;row lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1031;');
        Observer.Expect('runmodal ok', 'Yes');
        Observer.Expect('runmodal error|text', '');
        Observer.Expect('runmodal error|code', '');
        Observer.Expect('runmodal log', 'init lang=1031 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Januar n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1031;pre lang=1031 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Januar n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1031;row lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1031;');
        Observer.Verify();
    end;

    // CurrReport.Language := 2057 in OnInitReport, no FormatRegion.
    [Test]
    [HandlerFunctions('AloneRequestPageHandler')]
    procedure RLN_AloneRun_OnInitReport_Language2057()
    // CLAIM: CurrReport.Language := 2057 (English, en-GB) set alone in OnInitReport makes the month, weekday and Boolean Format texts English (December Wednesday, January, Yes) in all three triggers; Date, Decimal, Integer and Option texts do not change, for Run and RunModal.
    var
        Observer: Codeunit "Probe Observer";
    begin
        AloneRun(1033, 2057, 'init', Observer);
        Observer.Expect('run error|text', '');
        Observer.Expect('run error|code', '');
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run log', 'init lang=2057 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;pre lang=2057 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;row lang=2057 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;');
        Observer.Expect('runmodal ok', 'Yes');
        Observer.Expect('runmodal error|text', '');
        Observer.Expect('runmodal error|code', '');
        Observer.Expect('runmodal log', 'init lang=2057 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;pre lang=2057 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;row lang=2057 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;');
        Observer.Verify();
    end;

    // CurrReport.Language := 2057 in OnPreReport, no FormatRegion.
    [Test]
    [HandlerFunctions('AloneRequestPageHandler')]
    procedure RLN_AloneRun_OnPreReport_Language2057()
    // CLAIM: CurrReport.Language := 2057 (English, en-GB) set alone in OnPreReport makes the month, weekday and Boolean Format texts English (December Wednesday, January, Yes) in OnPreReport and OnAfterGetRecord, while OnInitReport still reads the session language; Date, Decimal, Integer and Option texts do not change, for Run and RunModal.
    var
        Observer: Codeunit "Probe Observer";
    begin
        AloneRun(1033, 2057, 'pre', Observer);
        Observer.Expect('run error|text', '');
        Observer.Expect('run error|code', '');
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run log', 'init lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;pre lang=2057 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;row lang=2057 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;');
        Observer.Expect('runmodal ok', 'Yes');
        Observer.Expect('runmodal error|text', '');
        Observer.Expect('runmodal error|code', '');
        Observer.Expect('runmodal log', 'init lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;pre lang=2057 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;row lang=2057 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;');
        Observer.Verify();
    end;

    // CurrReport.Language := 2057 in OnAfterGetRecord, no FormatRegion.
    [Test]
    [HandlerFunctions('AloneRequestPageHandler')]
    procedure RLN_AloneRun_OnAfterGetRecord_Language2057()
    // CLAIM: CurrReport.Language := 2057 (English, en-GB) set alone in OnAfterGetRecord makes the month, weekday and Boolean Format texts English (December Wednesday, January, Yes) in OnAfterGetRecord only, while OnInitReport and OnPreReport still read the session language; Date, Decimal, Integer and Option texts do not change, for Run and RunModal.
    var
        Observer: Codeunit "Probe Observer";
    begin
        AloneRun(1033, 2057, 'row', Observer);
        Observer.Expect('run error|text', '');
        Observer.Expect('run error|code', '');
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run log', 'init lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;pre lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;row lang=2057 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;');
        Observer.Expect('runmodal ok', 'Yes');
        Observer.Expect('runmodal error|text', '');
        Observer.Expect('runmodal error|code', '');
        Observer.Expect('runmodal log', 'init lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;pre lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;row lang=2057 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;');
        Observer.Verify();
    end;

    // CurrReport.Language := 1031 in OnInitReport, no FormatRegion.
    [Test]
    [HandlerFunctions('AloneRequestPageHandler')]
    procedure RLN_AloneRun_OnInitReport_Language1031()
    // CLAIM: CurrReport.Language := 1031 (German, de-DE) set alone in OnInitReport makes the month, weekday and Boolean Format texts German (Dezember Mittwoch, Januar, Ja) in all three triggers; Date, Decimal, Integer and Option texts do not change, for Run and RunModal.
    var
        Observer: Codeunit "Probe Observer";
    begin
        AloneRun(1033, 1031, 'init', Observer);
        Observer.Expect('run error|text', '');
        Observer.Expect('run error|code', '');
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run log', 'init lang=1031 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Januar n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;pre lang=1031 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Januar n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;row lang=1031 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Januar n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;');
        Observer.Expect('runmodal ok', 'Yes');
        Observer.Expect('runmodal error|text', '');
        Observer.Expect('runmodal error|code', '');
        Observer.Expect('runmodal log', 'init lang=1031 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Januar n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;pre lang=1031 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Januar n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;row lang=1031 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Januar n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;');
        Observer.Verify();
    end;

    // CurrReport.Language := 1031 in OnPreReport, no FormatRegion.
    [Test]
    [HandlerFunctions('AloneRequestPageHandler')]
    procedure RLN_AloneRun_OnPreReport_Language1031()
    // CLAIM: CurrReport.Language := 1031 (German, de-DE) set alone in OnPreReport makes the month, weekday and Boolean Format texts German (Dezember Mittwoch, Januar, Ja) in OnPreReport and OnAfterGetRecord, while OnInitReport still reads the session language; Date, Decimal, Integer and Option texts do not change, for Run and RunModal.
    var
        Observer: Codeunit "Probe Observer";
    begin
        AloneRun(1033, 1031, 'pre', Observer);
        Observer.Expect('run error|text', '');
        Observer.Expect('run error|code', '');
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run log', 'init lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;pre lang=1031 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Januar n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;row lang=1031 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Januar n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;');
        Observer.Expect('runmodal ok', 'Yes');
        Observer.Expect('runmodal error|text', '');
        Observer.Expect('runmodal error|code', '');
        Observer.Expect('runmodal log', 'init lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;pre lang=1031 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Januar n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;row lang=1031 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Januar n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;');
        Observer.Verify();
    end;

    // CurrReport.Language := 1031 in OnAfterGetRecord, no FormatRegion.
    [Test]
    [HandlerFunctions('AloneRequestPageHandler')]
    procedure RLN_AloneRun_OnAfterGetRecord_Language1031()
    // CLAIM: CurrReport.Language := 1031 (German, de-DE) set alone in OnAfterGetRecord makes the month, weekday and Boolean Format texts German (Dezember Mittwoch, Januar, Ja) in OnAfterGetRecord only, while OnInitReport and OnPreReport still read the session language; Date, Decimal, Integer and Option texts do not change, for Run and RunModal.
    var
        Observer: Codeunit "Probe Observer";
    begin
        AloneRun(1033, 1031, 'row', Observer);
        Observer.Expect('run error|text', '');
        Observer.Expect('run error|code', '');
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run log', 'init lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;pre lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;row lang=1031 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Januar n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;');
        Observer.Expect('runmodal ok', 'Yes');
        Observer.Expect('runmodal error|text', '');
        Observer.Expect('runmodal error|code', '');
        Observer.Expect('runmodal log', 'init lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;pre lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;row lang=1031 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Januar n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;');
        Observer.Verify();
    end;

    // CurrReport.Language := 3079 in OnInitReport, no FormatRegion.
    [Test]
    [HandlerFunctions('AloneRequestPageHandler')]
    procedure RLN_AloneRun_OnInitReport_Language3079()
    // CLAIM: CurrReport.Language := 3079 (German, Austria, de-AT) set alone in OnInitReport makes the month, weekday and Boolean Format texts Austrian German (Dezember Mittwoch, Jänner, Ja) in all three triggers; Date, Decimal, Integer and Option texts do not change, for Run and RunModal.
    var
        Observer: Codeunit "Probe Observer";
    begin
        AloneRun(1033, 3079, 'init', Observer);
        Observer.Expect('run error|text', '');
        Observer.Expect('run error|code', '');
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run log', 'init lang=3079 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Jänner n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;pre lang=3079 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Jänner n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;row lang=3079 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Jänner n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;');
        Observer.Expect('runmodal ok', 'Yes');
        Observer.Expect('runmodal error|text', '');
        Observer.Expect('runmodal error|code', '');
        Observer.Expect('runmodal log', 'init lang=3079 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Jänner n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;pre lang=3079 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Jänner n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;row lang=3079 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Jänner n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;');
        Observer.Verify();
    end;

    // CurrReport.Language := 3079 in OnPreReport, no FormatRegion.
    [Test]
    [HandlerFunctions('AloneRequestPageHandler')]
    procedure RLN_AloneRun_OnPreReport_Language3079()
    // CLAIM: CurrReport.Language := 3079 (German, Austria, de-AT) set alone in OnPreReport makes the month, weekday and Boolean Format texts Austrian German (Dezember Mittwoch, Jänner, Ja) in OnPreReport and OnAfterGetRecord, while OnInitReport still reads the session language; Date, Decimal, Integer and Option texts do not change, for Run and RunModal.
    var
        Observer: Codeunit "Probe Observer";
    begin
        AloneRun(1033, 3079, 'pre', Observer);
        Observer.Expect('run error|text', '');
        Observer.Expect('run error|code', '');
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run log', 'init lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;pre lang=3079 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Jänner n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;row lang=3079 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Jänner n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;');
        Observer.Expect('runmodal ok', 'Yes');
        Observer.Expect('runmodal error|text', '');
        Observer.Expect('runmodal error|code', '');
        Observer.Expect('runmodal log', 'init lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;pre lang=3079 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Jänner n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;row lang=3079 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Jänner n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;');
        Observer.Verify();
    end;

    // CurrReport.Language := 3079 in OnAfterGetRecord, no FormatRegion.
    [Test]
    [HandlerFunctions('AloneRequestPageHandler')]
    procedure RLN_AloneRun_OnAfterGetRecord_Language3079()
    // CLAIM: CurrReport.Language := 3079 (German, Austria, de-AT) set alone in OnAfterGetRecord makes the month, weekday and Boolean Format texts Austrian German (Dezember Mittwoch, Jänner, Ja) in OnAfterGetRecord only, while OnInitReport and OnPreReport still read the session language; Date, Decimal, Integer and Option texts do not change, for Run and RunModal.
    var
        Observer: Codeunit "Probe Observer";
    begin
        AloneRun(1033, 3079, 'row', Observer);
        Observer.Expect('run error|text', '');
        Observer.Expect('run error|code', '');
        Observer.Expect('run ok', 'Yes');
        Observer.Expect('run log', 'init lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;pre lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;row lang=3079 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Jänner n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;');
        Observer.Expect('runmodal ok', 'Yes');
        Observer.Expect('runmodal error|text', '');
        Observer.Expect('runmodal error|code', '');
        Observer.Expect('runmodal log', 'init lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;pre lang=1033 d=12/25/24 d4=December 25, 2024 mt=December Wednesday jan=January n=1,234,567.891 p=1,234.50 i=1234567 b=Yes o=Second gl=1033;row lang=3079 d=12/25/24 d4=Dezember 25, 2024 mt=Dezember Mittwoch jan=Jänner n=1,234,567.891 p=1,234.50 i=1234567 b=Ja o=Second gl=1033;');
        Observer.Verify();
    end;

    // CurrReport.Language set alone (no FormatRegion). The test sets the session language itself (SessionId) and puts it back, so the Format texts do not depend on the session the test runs in.
    [TryFunction]
    local procedure TryAloneSaveAs(var TempBlob: Codeunit "Temp Blob"; var Saved: Boolean)
    var
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        Saved := Report.SaveAs(Report::"LT RLN Alone Data Rpt", '', ReportFormat::Xml, OutS);
    end;

    local procedure AloneSaveAs(SessionId: Integer; LanguageId: Integer; Place: Text; var Observer: Codeunit "Probe Observer")
    var
        Cfg: Codeunit "LT RLN Alone Cfg";
        TempBlob: Codeunit "Temp Blob";
        Saved: Boolean;
        Ok: Boolean;
        SessionLanguage: Integer;
    begin
        ClearLastError();
        SessionLanguage := GlobalLanguage();
        if SessionId <> 0 then
            GlobalLanguage(SessionId);
        Cfg.Configure(LanguageId, Place);
        Ok := TryAloneSaveAs(TempBlob, Saved);
        GlobalLanguage(SessionLanguage);
        Observer.Observe('ok', Format(Ok));
        Observer.ObserveError('error');
        Observer.Observe('saved', Format(Saved));
        Observer.Observe('log', Cfg.Take());
        AloneDataset(TempBlob, Observer);
    end;

    local procedure AloneDataset(var TempBlob: Codeunit "Temp Blob"; var Observer: Codeunit "Probe Observer")
    var
        InS: InStream;
        Xml: Text;
        Part: Text;
        Lf: Text[1];
    begin
        Lf[1] := 10;
        TempBlob.CreateInStream(InS);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            Xml += Part + Lf;
        end;
        Observer.Observe('columns', Lines(Xml, '<Column '));
        Observer.Observe('item', Lines(Xml, '<DataItem ').Replace(' tableId="2000000026"', ''));
    end;

    [TryFunction]
    local procedure TryAloneRun(var Rpt: Report "LT RLN Alone Run Rpt")
    begin
        Rpt.Run();
    end;

    [TryFunction]
    local procedure TryAloneRunModal()
    begin
        Report.RunModal(Report::"LT RLN Alone Run Rpt");
    end;

    local procedure AloneRun(SessionId: Integer; LanguageId: Integer; Place: Text; var Observer: Codeunit "Probe Observer")
    var
        Cfg: Codeunit "LT RLN Alone Cfg";
        Rpt: Report "LT RLN Alone Run Rpt";
        SessionLanguage: Integer;
        RunOk: Boolean;
        ModalOk: Boolean;
        RunLog: Text;
    begin
        ClearLastError();
        SessionLanguage := GlobalLanguage();
        if SessionId <> 0 then
            GlobalLanguage(SessionId);
        Cfg.Configure(LanguageId, Place);
        RunOk := TryAloneRun(Rpt);
        Observer.ObserveError('run error');
        RunLog := Cfg.Take();
        ModalOk := TryAloneRunModal();
        GlobalLanguage(SessionLanguage);
        Observer.Observe('run ok', Format(RunOk));
        Observer.Observe('run log', RunLog);
        Observer.Observe('runmodal ok', Format(ModalOk));
        Observer.ObserveError('runmodal error');
        Observer.Observe('runmodal log', Cfg.Take());
    end;

    [RequestPageHandler]
    procedure AloneRequestPageHandler(var RequestPage: TestRequestPage "LT RLN Alone Run Rpt")
    begin
        RequestPage.OK().Invoke();
    end;
}

// local object: no shared fixture lets a report set CurrReport.Language in a chosen trigger and holds one column of each value type (Date, Decimal with and without DecimalPlaces, Integer, Boolean, Option).
codeunit 69997 "LT RLN Alone Cfg"
{
    SingleInstance = true;

    var
        LanguageValue: Integer;
        PlaceValue: Text;
        Entries: Text;

    procedure Configure(NewLanguage: Integer; NewPlace: Text)
    begin
        LanguageValue := NewLanguage;
        PlaceValue := NewPlace;
        Entries := '';
    end;

    // The language the report sets, 0 = none.
    procedure Language(): Integer
    begin
        exit(LanguageValue);
    end;

    // Where the report sets it: 'init' (OnInitReport), 'pre' (OnPreReport) or 'row' (OnAfterGetRecord of the data item).
    procedure Place(): Text
    begin
        exit(PlaceValue);
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Entries;
        Entries := '';
        exit(Result);
    end;

    // The Format texts of one Date, Decimal, Integer, Boolean and Option, and the session language.
    procedure Formats(): Text
    var
        D: Date;
        Opt: Option First,Second,Third;
    begin
        D := DMY2Date(25, 12, 2024);
        Opt := Opt::Second;
        exit('d=' + Format(D) + ' d4=' + Format(D, 0, 4) + ' mt=' + Format(D, 0, '<Month Text> <Weekday Text>') + ' jan=' + Format(DMY2Date(17, 1, 2026), 0, '<Month Text>') +
            ' n=' + Format(1234567.891) + ' p=' + Format(1234.5, 0, '<Precision,2:2><Standard Format,0>') + ' i=' + Format(1234567) +
            ' b=' + Format(true) + ' o=' + Format(Opt) + ' gl=' + Format(GlobalLanguage()));
    end;
}

// local object: see "LT RLN Alone Cfg". The report with a dataset; started by SaveAs.
report 67900 "LT RLN Alone Data Rpt"
{
    UsageCategory = None;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(DateC; DateVar)
            {
            }
            column(DecC; DecVar)
            {
            }
            column(DecPlacesC; DecVar)
            {
                DecimalPlaces = 2 : 2;
            }
            column(IntC; IntVar)
            {
            }
            column(BoolC; BoolVar)
            {
            }
            column(OptC; OptVar)
            {
            }

            trigger OnAfterGetRecord()
            begin
                DateVar := DMY2Date(25, 12, 2024);
                DecVar := 1234567.891;
                IntVar := 1234567;
                BoolVar := true;
                OptVar := OptVar::Second;
                if C.Place() = 'row' then
                    CurrReport.Language := C.Language();
                C.Add('row lang=' + Format(CurrReport.Language) + ' ' + C.Formats());
            end;
        }
    }

    var
        C: Codeunit "LT RLN Alone Cfg";
        DateVar: Date;
        DecVar: Decimal;
        IntVar: Integer;
        BoolVar: Boolean;
        OptVar: Option First,Second,Third;

    trigger OnInitReport()
    begin
        if C.Place() = 'init' then
            CurrReport.Language := C.Language();
        C.Add('init lang=' + Format(CurrReport.Language) + ' ' + C.Formats());
    end;

    trigger OnPreReport()
    begin
        if C.Place() = 'pre' then
            CurrReport.Language := C.Language();
        C.Add('pre lang=' + Format(CurrReport.Language) + ' ' + C.Formats());
    end;
}

// local object: see "LT RLN Alone Cfg". The same triggers in a processing-only report with a request page; started by Run and RunModal.
report 67901 "LT RLN Alone Run Rpt"
{
    UsageCategory = None;
    ProcessingOnly = true;

    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                if C.Place() = 'row' then
                    CurrReport.Language := C.Language();
                C.Add('row lang=' + Format(CurrReport.Language) + ' ' + C.Formats());
            end;
        }
    }

    requestpage
    {
        layout
        {
        }
    }

    var
        C: Codeunit "LT RLN Alone Cfg";

    trigger OnInitReport()
    begin
        if C.Place() = 'init' then
            CurrReport.Language := C.Language();
        C.Add('init lang=' + Format(CurrReport.Language) + ' ' + C.Formats());
    end;

    trigger OnPreReport()
    begin
        if C.Place() = 'pre' then
            CurrReport.Language := C.Language();
        C.Add('pre lang=' + Format(CurrReport.Language) + ' ' + C.Formats());
    end;
}
