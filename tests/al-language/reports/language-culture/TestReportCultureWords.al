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
// (string 1..4; kind d Decimal variable, i Integer variable, f Decimal field), ED and EA evaluate a Decimal and a Date,
// EW a DateTime. TL, TU and TM are a grouped Integer in lower case, title case and upper case.
// Evaluate of a text into a Decimal that starts as 7: K<text> and P<text> use the result (without a format number and with 9),
// Z<text> and Q<text> are the statement form; H, V, J and Y do the same as K, P, Z and Q into a record field. EN, ES and EQ
// take the text Format(Decimal) writes: used with 9, statement without a format number, statement with 9.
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
        TempBack: Record "LT RPC Row" temporary;
        DTBack: DateTime;
    begin
        D := DMY2Date(5, 3, 2024);
        Dec := 1234.5;
        I := 1234567;
        TempRow.D := 1234.5;
        foreach Step in Log.Take().Split(' ') do begin
            Back := 7;
            TempBack.D := 7;
            case true of
                Step = 'TL':
                    Log.Add(Format(I, 0, '<integer thousand>'));
                Step = 'TU':
                    Log.Add(Format(I, 0, '<Integer Thousand>'));
                Step = 'TM':
                    Log.Add(Format(I, 0, '<INTEGER THOUSAND>'));
                Step = 'EW':
                    begin
                        Txt := Format(CreateDateTime(D, 143000T));
                        Ok := Evaluate(DTBack, Txt);
                        Log.Add(Txt + '|' + Format(Ok, 0, 9) + '|' + Format(DTBack, 0, '<Day,2>.<Month,2>.<Year4> <Hours24,2>:<Minutes,2>'));
                    end;
                Step = 'EN':
                    begin
                        Ok := Evaluate(Back, Format(Dec), 9);
                        Log.Add(Outcome(Ok, Back));
                    end;
                Step = 'ES':
                    begin
                        Evaluate(Back, Format(Dec));
                        Log.Add(Name(Back));
                    end;
                Step = 'EQ':
                    begin
                        Evaluate(Back, Format(Dec), 9);
                        Log.Add(Name(Back));
                    end;
                Step.StartsWith('K'):
                    begin
                        Ok := Evaluate(Back, Step.Substring(2));
                        Log.Add(Outcome(Ok, Back));
                    end;
                Step.StartsWith('P'):
                    begin
                        Ok := Evaluate(Back, Step.Substring(2), 9);
                        Log.Add(Outcome(Ok, Back));
                    end;
                Step.StartsWith('Z'):
                    begin
                        Evaluate(Back, Step.Substring(2));
                        Log.Add(Name(Back));
                    end;
                Step.StartsWith('Q'):
                    begin
                        Evaluate(Back, Step.Substring(2), 9);
                        Log.Add(Name(Back));
                    end;
                Step.StartsWith('H'):
                    begin
                        Ok := Evaluate(TempBack.D, Step.Substring(2));
                        Log.Add(Outcome(Ok, TempBack.D));
                    end;
                Step.StartsWith('V'):
                    begin
                        Ok := Evaluate(TempBack.D, Step.Substring(2), 9);
                        Log.Add(Outcome(Ok, TempBack.D));
                    end;
                Step.StartsWith('J'):
                    begin
                        Evaluate(TempBack.D, Step.Substring(2));
                        Log.Add(Name(TempBack.D));
                    end;
                Step.StartsWith('Y'):
                    begin
                        Evaluate(TempBack.D, Step.Substring(2), 9);
                        Log.Add(Name(TempBack.D));
                    end;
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
    end;

    local procedure Outcome(Ok: Boolean; Value: Decimal): Text
    begin
        if Ok then
            exit('true|' + Name(Value));
        exit('false|' + Name(Value));
    end;

    // The value by name, so no Format of it goes into the expected text.
    local procedure Name(Value: Decimal): Text
    begin
        case Value of
            7:
                exit('7');
            1234.5:
                exit('1234.5');
            12345:
                exit('12345');
            1:
                exit('1');
        end;
        exit('other');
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

    [Test]
    procedure Run_2067_nlBE_enUS_ReadsBackEveryTime()
    begin
        CheckEnUSThreeTimes('L2067 Rnl-BE L1033');
    end;

    [Test]
    procedure Run_2060_frBE_enUS_ReadsBackEveryTime()
    begin
        CheckEnUSThreeTimes('L2060 Rfr-BE L1033');
    end;

    [Test]
    procedure Run_2055_deCH_Then1031_enUS_ReadsBackEveryTime()
    begin
        CheckEnUSThreeTimes('L2055 Rde-CH L1031');
    end;

    [Test]
    procedure Run_4108_frCH_enUS_ReadsBackEveryTime()
    begin
        CheckEnUSThreeTimes('L4108 Rfr-CH L1033');
    end;

    [Test]
    procedure Run_1031_deDE_enUS_ReadsBackEveryTime()
    begin
        CheckRun('L1031 Rde-DE G Ren-US G Dec Ren-US G Dec', '[de-DE];[en-US];1,234.5;[en-US];1,234.5;');
    end;

    [Test]
    procedure Run_2067_nlBE_GroupedInteger()
    begin
        CheckRun('L2067 Rnl-BE TL TU TM L1030 Dec TL TU TM', '1.234.567;1.234.567;1.234.567;1.234,5;1.234.567;1.234.567;1.234.567;');
    end;

    [Test]
    procedure Run_2060_frBE_GroupedInteger()
    begin
        CheckGroupedInteger('L2060 Rfr-BE', NarrowSpace());
    end;

    [Test]
    procedure Run_2055_deCH_GroupedInteger()
    begin
        CheckGroupedInteger('L2055 Rde-CH', CurlyApostrophe());
    end;

    [Test]
    procedure Run_2067_nlBE_EvaluateDecimal_Texts()
    begin
        CheckDecimalTexts('L2067 Rnl-BE');
    end;

    [Test]
    procedure Run_2060_frBE_EvaluateDecimal_Texts()
    begin
        CheckDecimalTexts('L2060 Rfr-BE');
    end;

    [Test]
    procedure Run_2055_deCH_EvaluateDecimal_Texts()
    begin
        CheckDecimalTexts('L2055 Rde-CH');
    end;

    [Test]
    procedure Run_4108_frCH_EvaluateDecimal_Texts()
    begin
        CheckDecimalTexts('L4108 Rfr-CH');
    end;

    [Test]
    procedure Run_2067_nlBE_EvaluateDecimal_StatementErrors()
    begin
        CheckDecimalErrors('L2067 Rnl-BE', '1.234,5');
    end;

    [Test]
    procedure Run_2060_frBE_EvaluateDecimal_StatementErrors()
    begin
        CheckDecimalErrors('L2060 Rfr-BE', '1' + NarrowSpace() + '234,5');
    end;

    [Test]
    procedure Run_2055_deCH_EvaluateDecimal_StatementErrors()
    begin
        CheckDecimalErrors('L2055 Rde-CH', '1' + CurlyApostrophe() + '234.5');
    end;

    [Test]
    procedure Run_4108_frCH_EvaluateDecimal_StatementErrors()
    begin
        CheckDecimalErrors('L4108 Rfr-CH', '1' + NoBreakSpace() + '234,5');
    end;

    [Test]
    procedure Run_2067_nlBE_EvaluateDecimal_Grouped()
    begin
        CheckGroupedDecimals('L2067 Rnl-BE', '.', ',');
    end;

    [Test]
    procedure Run_2060_frBE_EvaluateDecimal_Grouped()
    begin
        CheckGroupedDecimals('L2060 Rfr-BE', NarrowSpace(), ',');
    end;

    [Test]
    procedure Run_2055_deCH_EvaluateDecimal_Grouped()
    begin
        CheckGroupedDecimals('L2055 Rde-CH', CurlyApostrophe(), '.');
        CheckGroupedDecimals('L2055 Rde-CH L1031', CurlyApostrophe(), '.');
        CheckGroupedDecimalField('L2055 Rde-CH', CurlyApostrophe(), '.');
    end;

    [Test]
    procedure Run_4108_frCH_EvaluateDecimal_Grouped()
    begin
        CheckGroupedDecimals('L4108 Rfr-CH', NoBreakSpace(), ',');
        CheckGroupedDecimals('L4108 Rfr-CH L1031', NoBreakSpace(), ',');
        CheckGroupedDecimalField('L4108 Rfr-CH', NoBreakSpace(), ',');
    end;

    [Test]
    procedure Run_2067_nlBE_EvaluateDecimal_Field()
    begin
        CheckDecimalField('L2067 Rnl-BE', '1.234,5');
    end;

    [Test]
    procedure Run_2055_deCH_EvaluateDecimal_Field()
    begin
        CheckDecimalField('L2055 Rde-CH', '1' + CurlyApostrophe() + '234.5');
    end;

    [Test]
    procedure Run_2067_nlBE_RegionFirst_EvaluateDateAndDateTime()
    begin
        CheckRun('Rnl-BE L2067 EA EW', '05/03/24|true|2024-03-05;05/03/24 14:30|true|05.03.2024 14:30;');
    end;

    [Test]
    procedure Run_1031_deDE_RegionFirst_EvaluateDateAndDateTime()
    begin
        CheckRun('Rde-DE L1031 EA EW', '05.03.24|true|2024-03-05;05.03.24 14:30|true|05.03.2024 14:30;');
    end;

    [Test]
    procedure Run_deDE_NoLanguage_EvaluateDateAndDateTime()
    begin
        CheckRun('Rde-DE EA EW', '05.03.24|true|2024-03-05;05.03.24 14:30|true|05.03.2024 14:30;');
    end;

    [Test]
    procedure Run_1033_enUS_RegionFirst_EvaluateDateAndDateTime()
    begin
        CheckRun('Ren-US L1033 EA EW', '03/05/24|true|2024-03-05;03/05/24 02:30 PM|true|05.03.2024 14:30;');
    end;

    local procedure CheckEnUSThreeTimes(Pair: Text)
    begin
        CheckRun(Pair + ' Ren-US G Dec Ren-US G Dec Ren-US G Dec', '[en-US];1,234.5;[en-US];1,234.5;[en-US];1,234.5;');
    end;

    local procedure CheckGroupedInteger(Pair: Text; Group: Text)
    var
        Grouped: Text;
    begin
        Grouped := '1' + Group + '234' + Group + '567;';
        CheckRun(Pair + ' TL TU TM L1031 TL TU', Grouped + Grouped + Grouped + Grouped + Grouped);
    end;

    // The same texts before and after a later trigger changed the language to 1031.
    local procedure CheckDecimalTexts(Pair: Text)
    var
        Curly: Text;
        Script: Text;
        Expected: Text;
    begin
        Curly := '1' + CurlyApostrophe() + '234.5';
        Script := ' K1234.5 K1234,5 K1,234.5 K' + Curly + ' P1234.5 P1234,5 P1,234.5 P' + Curly + ' EN Z1234.5 Z1234,5 Z1,234.5 Q1234.5';
        Expected := 'true|1234.5;true|12345;true|1234.5;false|7;true|1234.5;false|7;false|7;false|7;false|7;1234.5;12345;1234.5;1234.5;';
        CheckRun(Pair + Script, Expected);
        CheckRun(Pair + ' L1031' + Script, Expected);
    end;

    local procedure CheckDecimalErrors(Pair: Text; Own: Text)
    var
        Curly: Text;
    begin
        Curly := '1' + CurlyApostrophe() + '234.5';
        CheckRunError(Pair + ' ES', Own);
        CheckRunError(Pair + ' EQ', Own);
        CheckRunError(Pair + ' Z' + Curly, Curly);
        CheckRunError(Pair + ' Q' + Curly, Curly);
        CheckRunError(Pair + ' Q1234,5', '1234,5');
        CheckRunError(Pair + ' Q1,234.5', '1,234.5');
    end;

    local procedure CheckDecimalField(Pair: Text; Own: Text)
    var
        Curly: Text;
    begin
        Curly := '1' + CurlyApostrophe() + '234.5';
        CheckRun(Pair + ' H1234.5 H1234,5 H1,234.5 H' + Curly + ' V1234.5 V1234,5 J1234,5 Y1234.5',
            'true|1234.5;true|12345;true|1234.5;false|7;true|1234.5;false|7;12345;1234.5;');
        CheckRunError(Pair + ' J' + Curly, Curly);
        CheckRunError(Pair + ' Y1234,5', '1234,5');
        CheckRunError(Pair + ' J' + Own, Own);
    end;

    // Numbers grouped with U+2019 and with the region's own separator. None is read, except 1.000 in nl-BE, where the
    // point is the decimal separator.
    local procedure CheckGroupedDecimals(Pair: Text; Group: Text; Decimal: Text)
    var
        Index: Integer;
        Source: Text;
    begin
        for Index := 1 to 12 do begin
            Source := GroupedText(Index, Group, Decimal);
            if Source = '1.000' then
                CheckRun(Pair + ' K1.000 P1.000 Z1.000 Q1.000', 'true|1;true|1;1;1;')
            else begin
                CheckRun(Pair + ' K' + Source + ' P' + Source, 'false|7;false|7;');
                CheckRunError(Pair + ' Z' + Source, Source);
                CheckRunError(Pair + ' Q' + Source, Source);
            end;
        end;
    end;

    local procedure CheckGroupedDecimalField(Pair: Text; Group: Text; Decimal: Text)
    var
        Index: Integer;
        Source: Text;
    begin
        for Index := 1 to 12 do begin
            Source := GroupedText(Index, Group, Decimal);
            CheckRun(Pair + ' H' + Source + ' V' + Source, 'false|7;false|7;');
            CheckRunError(Pair + ' J' + Source, Source);
            CheckRunError(Pair + ' Y' + Source, Source);
        end;
    end;

    local procedure GroupedText(Index: Integer; Group: Text; Decimal: Text): Text
    var
        Curly: Text;
    begin
        Curly := CurlyApostrophe();
        case Index of
            1:
                exit('1' + Curly + '000');
            2:
                exit('12' + Curly + '345.5');
            3:
                exit('1' + Curly + '234' + Curly + '567.5');
            4:
                exit('-1' + Curly + '234.5');
            5:
                exit('1' + Curly + '23.5');
            6:
                exit('1' + Group + '000');
            7:
                exit('12' + Group + '345' + Decimal + '5');
            8:
                exit('1' + Group + '234' + Group + '567' + Decimal + '5');
            9:
                exit('-1' + Group + '234' + Decimal + '5');
            10:
                exit('1' + Group + '23' + Decimal + '5');
            11:
                exit('1' + Group + '234' + Decimal + '5');
            12:
                exit('1' + Group + '234' + Group + '567');
        end;
    end;

    local procedure CheckRunError(Script: Text; Rejected: Text)
    begin
        // A step ends at a blank; the fr-BE and fr-CH group separators are no blanks.
        Log.Start(Script);
        asserterror Report.Run(Report::"LT RPC Run", false);
        Assert.AreEqual('The value "' + Rejected + '" can''t be evaluated into type Decimal.', GetLastErrorText(), Script);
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
