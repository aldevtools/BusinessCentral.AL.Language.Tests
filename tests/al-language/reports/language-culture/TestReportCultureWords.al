// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/reportinstance-formatregion-method
// Scope: in-scope
// Fixtures used: local table, log and reports 52420..52423
// local object: the reports run the steps a test gives, so each test reads exactly one report run.
// Facts, for a report with CurrReport.Language and CurrReport.FormatRegion set in OnPreReport (no Enum column, no Enum caption):
//   Format(true) and Format(false) give the words of the report language: 2060 and 4108 Oui/Non, 2055 Ja/Nein, 2067 Ja/Nee.
//   2067 gives maart and dinsdag in Run, SaveAs and Execute, with no region, with nl-BE and with de-DE.
//   After 1033, 1031 or 1036 and then FormatRegion := 'en-US', the region reads back as en-US and a Decimal formats the en-US way.
//   A change of the language to 1031 keeps the separators of the region, in Format(Decimal) and in format strings.
//   Format strings 1 and 2 are refused on an Integer.
//   Evaluate reads the region's short date back as 5 March, and returns false for the region's decimal text.
// The session language is 1033. Not measured: format strings on an Integer with only <Integer Thousand>, a region set
// before any language followed by a language change, Evaluate of a DateTime, a session language other than 1033.

table 52420 "LT RPC Row"
{
    fields
    {
        field(1; K; Integer) { }
        field(2; D; Decimal) { }
        field(3; B; Blob) { }
    }

    keys
    {
        key(PK; K) { }
    }
}

codeunit 52421 "LT RPC Log"
{
    SingleInstance = true;

    var
        Script: Text;
        Seen: Text;

    procedure Start(NewScript: Text)
    begin
        Script := NewScript;
        Seen := '';
    end;

    procedure Take(): Text
    begin
        exit(Script);
    end;

    procedure Add(Entry: Text)
    begin
        Seen += Entry + ';';
    end;

    procedure Result(): Text
    begin
        exit(Seen);
    end;
}

// Steps are split at blanks: L<id> sets the language, R<name> sets the region, G reads the region back, T is Format(true),
// F is Format(false), M the month text, W the weekday text, Dec is Format(Decimal), X<string><kind> a format string
// (string 1..4; kind d Decimal variable, i Integer variable, f Decimal field), ED and EA evaluate a Decimal and a Date.
report 52422 "LT RPC Run"
{
    UsageCategory = None;
    UseRequestPage = false;
    ProcessingOnly = true;

    trigger OnPreReport()
    var
        TempRow: Record "LT RPC Row" temporary;
        Log: Codeunit "LT RPC Log";
        Step: Text;
        Fmt: Text;
        Txt: Text;
        LanguageId: Integer;
        I: Integer;
        Dec: Decimal;
        Back: Decimal;
        D: Date;
        DBack: Date;
        Ok: Boolean;
    begin
        D := DMY2Date(5, 3, 2024);
        Dec := 1234.5;
        I := 1234567;
        TempRow.D := 1234.5;
        foreach Step in Log.Take().Split(' ') do
            case true of
                Step = 'G':
                    Log.Add('[' + CurrReport.FormatRegion + ']');
                Step = 'T':
                    Log.Add(Format(true));
                Step = 'F':
                    Log.Add(Format(false));
                Step = 'M':
                    Log.Add(Format(D, 0, '<Month Text>'));
                Step = 'W':
                    Log.Add(Format(D, 0, '<Weekday Text>'));
                Step = 'Dec':
                    Log.Add(Format(Dec));
                Step = 'ED':
                    begin
                        Txt := Format(Dec);
                        Ok := Evaluate(Back, Txt);
                        Log.Add(Txt + '|' + Format(Ok, 0, 9) + '|' + Format(Back, 0, 9));
                    end;
                Step = 'EA':
                    begin
                        Txt := Format(D);
                        Ok := Evaluate(DBack, Txt);
                        Log.Add(Txt + '|' + Format(Ok, 0, 9) + '|' + Format(DBack, 0, 9));
                    end;
                Step.StartsWith('X'):
                    begin
                        case Step.Substring(2, 1) of
                            '1':
                                Fmt := '<Integer Thousand><Decimals>';
                            '2':
                                Fmt := '<Integer Thousand><Decimals><Comma,.>';
                            '3':
                                Fmt := '<Standard Format,0>';
                            '4':
                                Fmt := '<Precision,2:2><Standard Format,0>';
                        end;
                        case Step.Substring(3, 1) of
                            'd':
                                Log.Add(Format(Dec, 0, Fmt));
                            'i':
                                Log.Add(Format(I, 0, Fmt));
                            'f':
                                Log.Add(Format(TempRow.D, 0, Fmt));
                        end;
                    end;
                Step.StartsWith('L'):
                    begin
                        Evaluate(LanguageId, Step.Substring(2));
                        CurrReport.Language := LanguageId;
                    end;
                Step.StartsWith('R'):
                    CurrReport.FormatRegion := Step.Substring(2);
            end;
    end;
}

report 52423 "LT RPC Save"
{
    UsageCategory = None;
    UseRequestPage = false;

    dataset
    {
        dataitem(Doc; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(N; Number) { }
        }
    }

    trigger OnPreReport()
    var
        Log: Codeunit "LT RPC Log";
        Step: Text;
        LanguageId: Integer;
        D: Date;
    begin
        D := DMY2Date(5, 3, 2024);
        foreach Step in Log.Take().Split(' ') do
            case true of
                Step = 'M':
                    Log.Add(Format(D, 0, '<Month Text>'));
                Step = 'W':
                    Log.Add(Format(D, 0, '<Weekday Text>'));
                Step.StartsWith('L'):
                    begin
                        Evaluate(LanguageId, Step.Substring(2));
                        CurrReport.Language := LanguageId;
                    end;
                Step.StartsWith('R'):
                    CurrReport.FormatRegion := Step.Substring(2);
            end;
    end;
}

codeunit 52424 "Test Report Culture Words"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT RPC Log";

    [Test]
    procedure Run_2060_frBE_True()
    begin
        CheckRun('L2060 Rfr-BE T', 'Oui;');
    end;

    [Test]
    procedure Run_2060_frBE_False()
    begin
        CheckRun('L2060 Rfr-BE F', 'Non;');
    end;

    [Test]
    procedure Run_2060_nlBE_True()
    begin
        CheckRun('L2060 Rnl-BE T', 'Oui;');
    end;

    [Test]
    procedure Run_2060_nlBE_False()
    begin
        CheckRun('L2060 Rnl-BE F', 'Non;');
    end;

    [Test]
    procedure Run_2055_deCH_True()
    begin
        CheckRun('L2055 Rde-CH T', 'Ja;');
    end;

    [Test]
    procedure Run_2055_deCH_False()
    begin
        CheckRun('L2055 Rde-CH F', 'Nein;');
    end;

    [Test]
    procedure Run_4108_frCH_True()
    begin
        CheckRun('L4108 Rfr-CH T', 'Oui;');
    end;

    [Test]
    procedure Run_4108_frCH_False()
    begin
        CheckRun('L4108 Rfr-CH F', 'Non;');
    end;

    [Test]
    procedure Run_2067_nlBE_True()
    begin
        CheckRun('L2067 Rnl-BE T', 'Ja;');
    end;

    [Test]
    procedure Run_2067_nlBE_False()
    begin
        CheckRun('L2067 Rnl-BE F', 'Nee;');
    end;

    [Test]
    procedure Run_2067_NoRegion_MonthAndWeekday()
    begin
        CheckRun('L2067 M W', 'maart;dinsdag;');
    end;

    [Test]
    procedure Run_2067_nlBE_MonthAndWeekday()
    begin
        CheckRun('L2067 Rnl-BE M W', 'maart;dinsdag;');
    end;

    [Test]
    procedure Run_2067_deDE_MonthAndWeekday()
    begin
        CheckRun('L2067 Rde-DE M W', 'maart;dinsdag;');
    end;

    [Test]
    procedure Run_2067_deDEBeforeLanguage_MonthAndWeekday()
    begin
        CheckRun('Rde-DE L2067 M W', 'maart;dinsdag;');
    end;

    [Test]
    procedure SaveAs_2067_NoRegion_MonthAndWeekday()
    begin
        CheckSaveAs('L2067 M W', 'maart;dinsdag;');
    end;

    [Test]
    procedure SaveAs_2067_nlBE_MonthAndWeekday()
    begin
        CheckSaveAs('L2067 Rnl-BE M W', 'maart;dinsdag;');
    end;

    [Test]
    procedure SaveAs_2067_deDE_MonthAndWeekday()
    begin
        CheckSaveAs('L2067 Rde-DE M W', 'maart;dinsdag;');
    end;

    [Test]
    procedure SaveAsVariable_2067_NoRegion_MonthAndWeekday()
    begin
        CheckSaveAsVariable('L2067 M W', 'maart;dinsdag;');
    end;

    [Test]
    procedure SaveAsVariable_2067_nlBE_MonthAndWeekday()
    begin
        CheckSaveAsVariable('L2067 Rnl-BE M W', 'maart;dinsdag;');
    end;

    [Test]
    procedure SaveAsVariable_2067_deDE_MonthAndWeekday()
    begin
        CheckSaveAsVariable('L2067 Rde-DE M W', 'maart;dinsdag;');
    end;

    [Test]
    procedure Execute_2067_NoRegion_MonthAndWeekday()
    begin
        CheckExecute('L2067 M W', 'maart;dinsdag;');
    end;

    [Test]
    procedure Execute_2067_nlBE_MonthAndWeekday()
    begin
        CheckExecute('L2067 Rnl-BE M W', 'maart;dinsdag;');
    end;

    [Test]
    procedure Execute_2067_deDE_MonthAndWeekday()
    begin
        CheckExecute('L2067 Rde-DE M W', 'maart;dinsdag;');
    end;

    [Test]
    procedure Run_2067_nlBE_Then1033_enUS_ReadsBack()
    begin
        CheckRun('L2067 Rnl-BE L1033 Ren-US G', '[en-US];');
    end;

    [Test]
    procedure Run_2067_nlBE_Then1031_enUS_ReadsBack()
    begin
        CheckRun('L2067 Rnl-BE L1031 Ren-US G', '[en-US];');
    end;

    [Test]
    procedure Run_2067_nlBE_Then1036_enUS_ReadsBack()
    begin
        CheckRun('L2067 Rnl-BE L1036 Ren-US G', '[en-US];');
    end;

    [Test]
    procedure Run_2060_frBE_Then1033_enUS_ReadsBack()
    begin
        CheckRun('L2060 Rfr-BE L1033 Ren-US G', '[en-US];');
    end;

    [Test]
    procedure Run_2060_frBE_Then1031_enUS_ReadsBack()
    begin
        CheckRun('L2060 Rfr-BE L1031 Ren-US G', '[en-US];');
    end;

    [Test]
    procedure Run_2060_frBE_Then1036_enUS_ReadsBack()
    begin
        CheckRun('L2060 Rfr-BE L1036 Ren-US G', '[en-US];');
    end;

    [Test]
    procedure Run_4108_frCH_Then1033_enUS_ReadsBack()
    begin
        CheckRun('L4108 Rfr-CH L1033 Ren-US G', '[en-US];');
    end;

    [Test]
    procedure Run_4108_frCH_Then1031_enUS_ReadsBack()
    begin
        CheckRun('L4108 Rfr-CH L1031 Ren-US G', '[en-US];');
    end;

    [Test]
    procedure Run_4108_frCH_Then1036_enUS_ReadsBack()
    begin
        CheckRun('L4108 Rfr-CH L1036 Ren-US G', '[en-US];');
    end;

    [Test]
    procedure Run_2055_deCH_Then1033_enUS_ReadsBack()
    begin
        CheckRun('L2055 Rde-CH L1033 Ren-US G', '[en-US];');
    end;

    [Test]
    procedure Run_2055_deCH_Then1031_enUS_ReadsBack()
    begin
        CheckRun('L2055 Rde-CH L1031 Ren-US G', '[en-US];');
    end;

    [Test]
    procedure Run_2055_deCH_Then1036_enUS_ReadsBack()
    begin
        CheckRun('L2055 Rde-CH L1036 Ren-US G', '[en-US];');
    end;

    [Test]
    procedure Run_2067_nlBE_Then1033_enUS_FormatDecimal()
    begin
        CheckRun('L2067 Rnl-BE L1033 Ren-US Dec', '1,234.5;');
    end;

    [Test]
    procedure Run_2067_nlBE_Then1031_enUS_FormatDecimal()
    begin
        CheckRun('L2067 Rnl-BE L1031 Ren-US Dec', '1,234.5;');
    end;

    [Test]
    procedure Run_2067_nlBE_Then1036_enUS_FormatDecimal()
    begin
        CheckRun('L2067 Rnl-BE L1036 Ren-US Dec', '1,234.5;');
    end;

    [Test]
    procedure Run_2060_frBE_Then1033_enUS_FormatDecimal()
    begin
        CheckRun('L2060 Rfr-BE L1033 Ren-US Dec', '1,234.5;');
    end;

    [Test]
    procedure Run_2060_frBE_Then1031_enUS_FormatDecimal()
    begin
        CheckRun('L2060 Rfr-BE L1031 Ren-US Dec', '1,234.5;');
    end;

    [Test]
    procedure Run_2060_frBE_Then1036_enUS_FormatDecimal()
    begin
        CheckRun('L2060 Rfr-BE L1036 Ren-US Dec', '1,234.5;');
    end;

    [Test]
    procedure Run_4108_frCH_Then1033_enUS_FormatDecimal()
    begin
        CheckRun('L4108 Rfr-CH L1033 Ren-US Dec', '1,234.5;');
    end;

    [Test]
    procedure Run_4108_frCH_Then1031_enUS_FormatDecimal()
    begin
        CheckRun('L4108 Rfr-CH L1031 Ren-US Dec', '1,234.5;');
    end;

    [Test]
    procedure Run_4108_frCH_Then1036_enUS_FormatDecimal()
    begin
        CheckRun('L4108 Rfr-CH L1036 Ren-US Dec', '1,234.5;');
    end;

    [Test]
    procedure Run_2055_deCH_Then1033_enUS_FormatDecimal()
    begin
        CheckRun('L2055 Rde-CH L1033 Ren-US Dec', '1,234.5;');
    end;

    [Test]
    procedure Run_2055_deCH_Then1031_enUS_FormatDecimal()
    begin
        CheckRun('L2055 Rde-CH L1031 Ren-US Dec', '1,234.5;');
    end;

    [Test]
    procedure Run_2055_deCH_Then1036_enUS_FormatDecimal()
    begin
        CheckRun('L2055 Rde-CH L1036 Ren-US Dec', '1,234.5;');
    end;

    [Test]
    procedure Run_2067_nlBE_EvaluateDecimal()
    begin
        CheckRun('L2067 Rnl-BE ED', '1.234,5|false|0;');
    end;

    [Test]
    procedure Run_2067_nlBE_EvaluateDate()
    begin
        CheckRun('L2067 Rnl-BE EA', '05/03/24|true|2024-03-05;');
    end;

    [Test]
    procedure Run_2060_frBE_EvaluateDecimal()
    begin
        CheckRun('L2060 Rfr-BE ED', '1' + NarrowSpace() + '234,5|false|0;');
    end;

    [Test]
    procedure Run_2060_frBE_EvaluateDate()
    begin
        CheckRun('L2060 Rfr-BE EA', '05/03/24|true|2024-03-05;');
    end;

    [Test]
    procedure Run_2055_deCH_EvaluateDecimal()
    begin
        CheckRun('L2055 Rde-CH ED', '1' + CurlyApostrophe() + '234.5|false|0;');
    end;

    [Test]
    procedure Run_2055_deCH_EvaluateDate()
    begin
        CheckRun('L2055 Rde-CH EA', '05.03.24|true|2024-03-05;');
    end;

    [Test]
    procedure Run_4108_frCH_EvaluateDecimal()
    begin
        CheckRun('L4108 Rfr-CH ED', '1' + NoBreakSpace() + '234,5|false|0;');
    end;

    [Test]
    procedure Run_4108_frCH_EvaluateDate()
    begin
        CheckRun('L4108 Rfr-CH EA', '05.03.24|true|2024-03-05;');
    end;

    [Test]
    procedure Run_2067_nlBE_FormatDecimal()
    begin
        CheckRun('L2067 Rnl-BE Dec', '1.234,5;');
    end;

    [Test]
    procedure Run_2067_nlBE_Then1031_FormatDecimal()
    begin
        CheckRun('L2067 Rnl-BE L1031 Dec', '1.234,5;');
    end;

    [Test]
    procedure Run_2060_frBE_FormatDecimal()
    begin
        CheckRun('L2060 Rfr-BE Dec', '1' + NarrowSpace() + '234,5;');
    end;

    [Test]
    procedure Run_2060_frBE_Then1031_FormatDecimal()
    begin
        CheckRun('L2060 Rfr-BE L1031 Dec', '1' + NarrowSpace() + '234,5;');
    end;

    [Test]
    procedure Run_2055_deCH_FormatDecimal()
    begin
        CheckRun('L2055 Rde-CH Dec', '1' + CurlyApostrophe() + '234.5;');
    end;

    [Test]
    procedure Run_2055_deCH_Then1031_FormatDecimal()
    begin
        CheckRun('L2055 Rde-CH L1031 Dec', '1' + CurlyApostrophe() + '234.5;');
    end;

    [Test]
    procedure Run_4108_frCH_FormatDecimal()
    begin
        CheckRun('L4108 Rfr-CH Dec', '1' + NoBreakSpace() + '234,5;');
    end;

    [Test]
    procedure Run_4108_frCH_Then1031_FormatDecimal()
    begin
        CheckRun('L4108 Rfr-CH L1031 Dec', '1' + NoBreakSpace() + '234,5;');
    end;

    // The values are format strings 1 to 4 on the Decimal variable, 3 and 4 on the Integer, 1 to 4 on the Decimal field.

    [Test]
    procedure Run_2067_nlBE_FormatStrings()
    begin
        CheckRun('L2067 Rnl-BE X1d X2d X3d X4d X3i X4i X1f X2f X3f X4f',
            '1.234,5;1.234.5;1.234,5;1.234,50;1234567;1234567;1.234,5;1.234.5;1.234,5;1.234,50;');
    end;

    [Test]
    procedure Run_2067_nlBE_Then1031_FormatStrings()
    begin
        CheckRun('L2067 Rnl-BE L1031 X1d X2d X3d X4d X3i X4i X1f X2f X3f X4f',
            '1.234,5;1.234.5;1.234,5;1.234,50;1234567;1234567;1.234,5;1.234.5;1.234,5;1.234,50;');
    end;

    [Test]
    procedure Run_2060_frBE_FormatStrings()
    var
        S: Text;
    begin
        S := NarrowSpace();
        CheckRun('L2060 Rfr-BE X1d X2d X3d X4d X3i X4i X1f X2f X3f X4f',
            '1' + S + '234,5;1' + S + '234.5;1' + S + '234,5;1' + S + '234,50;1234567;1234567;1' + S + '234,5;1' + S + '234.5;1' + S + '234,5;1' + S + '234,50;');
    end;

    [Test]
    procedure Run_2060_frBE_Then1031_FormatStrings()
    var
        S: Text;
    begin
        S := NarrowSpace();
        CheckRun('L2060 Rfr-BE L1031 X1d X2d X3d X4d X3i X4i X1f X2f X3f X4f',
            '1' + S + '234,5;1' + S + '234.5;1' + S + '234,5;1' + S + '234,50;1234567;1234567;1' + S + '234,5;1' + S + '234.5;1' + S + '234,5;1' + S + '234,50;');
    end;

    [Test]
    procedure Run_2055_deCH_FormatStrings()
    var
        S: Text;
    begin
        S := CurlyApostrophe();
        CheckRun('L2055 Rde-CH X1d X2d X3d X4d X3i X4i X1f X2f X3f X4f',
            '1' + S + '234.5;1' + S + '234.5;1' + S + '234.5;1' + S + '234.50;1234567;1234567;1' + S + '234.5;1' + S + '234.5;1' + S + '234.5;1' + S + '234.50;');
    end;

    [Test]
    procedure Run_2055_deCH_Then1031_FormatStrings()
    var
        S: Text;
    begin
        S := CurlyApostrophe();
        CheckRun('L2055 Rde-CH L1031 X1d X2d X3d X4d X3i X4i X1f X2f X3f X4f',
            '1' + S + '234.5;1' + S + '234.5;1' + S + '234.5;1' + S + '234.50;1234567;1234567;1' + S + '234.5;1' + S + '234.5;1' + S + '234.5;1' + S + '234.50;');
    end;

    [Test]
    procedure Run_4108_frCH_FormatStrings()
    var
        S: Text;
    begin
        S := NoBreakSpace();
        CheckRun('L4108 Rfr-CH X1d X2d X3d X4d X3i X4i X1f X2f X3f X4f',
            '1' + S + '234,5;1' + S + '234.5;1' + S + '234,5;1' + S + '234,50;1234567;1234567;1' + S + '234,5;1' + S + '234.5;1' + S + '234,5;1' + S + '234,50;');
    end;

    [Test]
    procedure Run_4108_frCH_Then1031_FormatStrings()
    var
        S: Text;
    begin
        S := NoBreakSpace();
        CheckRun('L4108 Rfr-CH L1031 X1d X2d X3d X4d X3i X4i X1f X2f X3f X4f',
            '1' + S + '234,5;1' + S + '234.5;1' + S + '234,5;1' + S + '234,50;1234567;1234567;1' + S + '234,5;1' + S + '234.5;1' + S + '234,5;1' + S + '234,50;');
    end;

    [Test]
    procedure Run_2067_nlBE_InvalidFormatStringsOnInteger()
    begin
        CheckInvalidOnInteger('L2067 Rnl-BE');
    end;

    [Test]
    procedure Run_2067_nlBE_Then1031_InvalidFormatStringsOnInteger()
    begin
        CheckInvalidOnInteger('L2067 Rnl-BE L1031');
    end;

    [Test]
    procedure Run_2060_frBE_InvalidFormatStringsOnInteger()
    begin
        CheckInvalidOnInteger('L2060 Rfr-BE');
    end;

    [Test]
    procedure Run_2060_frBE_Then1031_InvalidFormatStringsOnInteger()
    begin
        CheckInvalidOnInteger('L2060 Rfr-BE L1031');
    end;

    [Test]
    procedure Run_2055_deCH_InvalidFormatStringsOnInteger()
    begin
        CheckInvalidOnInteger('L2055 Rde-CH');
    end;

    [Test]
    procedure Run_2055_deCH_Then1031_InvalidFormatStringsOnInteger()
    begin
        CheckInvalidOnInteger('L2055 Rde-CH L1031');
    end;

    [Test]
    procedure Run_4108_frCH_InvalidFormatStringsOnInteger()
    begin
        CheckInvalidOnInteger('L4108 Rfr-CH');
    end;

    [Test]
    procedure Run_4108_frCH_Then1031_InvalidFormatStringsOnInteger()
    begin
        CheckInvalidOnInteger('L4108 Rfr-CH L1031');
    end;

    local procedure CheckRun(Script: Text; Expected: Text)
    begin
        Log.Start(Script);
        Report.Run(Report::"LT RPC Run", false);
        Assert.AreEqual(Expected, Log.Result(), Script);
    end;

    local procedure CheckExecute(Script: Text; Expected: Text)
    begin
        Log.Start(Script);
        Report.Execute(Report::"LT RPC Run", '');
        Assert.AreEqual(Expected, Log.Result(), Script);
    end;

    local procedure CheckSaveAs(Script: Text; Expected: Text)
    var
        TempRow: Record "LT RPC Row" temporary;
        OutStr: OutStream;
    begin
        Log.Start(Script);
        TempRow.B.CreateOutStream(OutStr);
        Report.SaveAs(Report::"LT RPC Save", '', ReportFormat::Xml, OutStr);
        Assert.AreEqual(Expected, Log.Result(), Script);
    end;

    local procedure CheckSaveAsVariable(Script: Text; Expected: Text)
    var
        TempRow: Record "LT RPC Row" temporary;
        SaveReport: Report "LT RPC Save";
        OutStr: OutStream;
    begin
        Log.Start(Script);
        TempRow.B.CreateOutStream(OutStr);
        SaveReport.SaveAs('', ReportFormat::Xml, OutStr);
        Assert.AreEqual(Expected, Log.Result(), Script);
    end;

    local procedure CheckInvalidOnInteger(Pair: Text)
    begin
        Log.Start(Pair + ' X1i');
        asserterror Report.Run(Report::"LT RPC Run", false);
        Assert.AreEqual('An invalid field or attribute has been specified for the ''Format'' property.\\<Integer Thousand><Decimals>', GetLastErrorText(), Pair);

        Log.Start(Pair + ' X2i');
        asserterror Report.Run(Report::"LT RPC Run", false);
        Assert.AreEqual('An invalid field or attribute has been specified for the ''Format'' property.\\<Integer Thousand><Decimals><Comma,.>', GetLastErrorText(), Pair);
    end;

    local procedure NarrowSpace(): Text
    var
        C: Char;
    begin
        C := 8239;
        exit(Format(C));
    end;

    local procedure NoBreakSpace(): Text
    var
        C: Char;
    begin
        C := 160;
        exit(Format(C));
    end;

    local procedure CurlyApostrophe(): Text
    var
        C: Char;
    begin
        C := 8217;
        exit(Format(C));
    end;
}
