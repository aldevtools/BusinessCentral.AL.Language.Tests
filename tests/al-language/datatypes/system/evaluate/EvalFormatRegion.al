// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-evaluate-method
// Scope: in-scope
// Fixtures used: Assert (60021), report 62011 "Eval Fmt Region".
// Probe: Evaluate with format numbers 0, 1, 2 and 9 inside a report with CurrReport.FormatRegion and CurrReport.Language.
//   Measured on BC 28.5; every literal asserted is what that run produced.
// Contexts: no region (also with Language 1031), FormatRegion 'en-US' (alone, with Language 1031 and 1033, in both orders),
//   FormatRegion 'de-DE' (alone, with Language 1031 and 1033, in both orders). Session language 1033.
// A cell is 'T:' or 'F:' (the result of Evaluate) and the value after the call, printed with Format(x, 0, 9) after the report.
// Not measured: regions other than de-DE and en-US; session languages other than 1033.
// BC versions: 28.5 measured (27 and 29 by CI)

report 62011 "Eval Fmt Region"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(N; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                Header := 'lang=' + Format(CurrReport.Language()) + ' region=' + CurrReport.FormatRegion() + ' gl=' + Format(GlobalLanguage());
                case Kind of
                    'Decimal':
                        begin
                            DecValue := 7;
                            Ok := Evaluate(DecValue, Input, FormatNo);
                        end;
                    'Integer':
                        begin
                            IntValue := 7;
                            Ok := Evaluate(IntValue, Input, FormatNo);
                        end;
                    'Boolean':
                        begin
                            BoolValue := false;
                            Ok := Evaluate(BoolValue, Input, FormatNo);
                        end;
                    'Duration':
                        begin
                            DurValue := 7;
                            Ok := Evaluate(DurValue, Input, FormatNo);
                        end;
                    'Date':
                        begin
                            DateValue := 20200102D;
                            Ok := Evaluate(DateValue, Input, FormatNo);
                        end;
                    'Time':
                        begin
                            TimeValue := 010203T;
                            Ok := Evaluate(TimeValue, Input, FormatNo);
                        end;
                    'DateTime':
                        begin
                            StampValue := CreateDateTime(20200102D, 010203T);
                            Ok := Evaluate(StampValue, Input, FormatNo);
                        end;
                end;
            end;
        }
    }

    trigger OnPreReport()
    begin
        if RegionFirst then
            SetRegion();
        if Lang <> 0 then
            CurrReport.Language := Lang;
        if not RegionFirst then
            SetRegion();
    end;

    var
        Kind: Text;
        Input: Text;
        Region: Text;
        Header: Text;
        FormatNo: Integer;
        Lang: Integer;
        RegionFirst: Boolean;
        Ok: Boolean;
        DecValue: Decimal;
        IntValue: Integer;
        BoolValue: Boolean;
        DurValue: Duration;
        DateValue: Date;
        TimeValue: Time;
        StampValue: DateTime;

    local procedure SetRegion()
    begin
        if Region <> '' then
            CurrReport.FormatRegion := Region;
    end;

    procedure SetContext(NewRegion: Text; NewLang: Integer; NewRegionFirst: Boolean)
    begin
        Region := NewRegion;
        Lang := NewLang;
        RegionFirst := NewRegionFirst;
    end;

    procedure SetInput(NewKind: Text; NewInput: Text; NewFormatNo: Integer)
    begin
        Kind := NewKind;
        Input := NewInput;
        FormatNo := NewFormatNo;
    end;

    procedure GetHeader(): Text
    begin
        exit(Header);
    end;

    procedure GetCell(): Text
    var
        Result: Text;
        Big: BigInteger;
    begin
        if Ok then
            Result := 'T:'
        else
            Result := 'F:';
        case Kind of
            'Decimal':
                Result += Format(DecValue, 0, 9);
            'Integer':
                Result += Format(IntValue, 0, 9);
            'Boolean':
                Result += Format(BoolValue, 0, 9);
            'Duration':
                begin
                    Big := DurValue;
                    Result += Format(Big, 0, 9);
                end;
            'Date':
                Result += Format(DateValue, 0, 9);
            'Time':
                Result += Format(TimeValue, 0, 9);
            'DateTime':
                Result += Format(DT2Date(StampValue), 0, 9) + ' ' + Format(DT2Time(StampValue), 0, 9);
        end;
        exit(Result);
    end;
}

codeunit 62038 "Eval Format Region"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        SavedLanguage: Integer;

    [Test]
    procedure RegionReadsBackEmptyWithoutRegionAndForEnUs()
    begin
        BeginLanguage();
        CheckHeader('', 0, false, 'lang=1033 region= gl=1033');
        CheckHeader('en-US', 0, false, 'lang=1033 region= gl=1033');
        CheckHeader('en-US', 1033, true, 'lang=1033 region= gl=1033');
        CheckHeader('en-US', 1033, false, 'lang=1033 region= gl=1033');
        EndLanguage();
    end;

    [Test]
    procedure RegionDeDeReadsBack()
    begin
        BeginLanguage();
        CheckHeader('de-DE', 0, false, 'lang=1033 region=de-DE gl=1033');
        CheckHeader('de-DE', 1033, true, 'lang=1033 region=de-DE gl=1033');
        CheckHeader('de-DE', 1033, false, 'lang=1033 region=de-DE gl=1033');
        CheckHeader('de-DE', 1031, true, 'lang=1031 region=de-DE gl=1033');
        CheckHeader('de-DE', 1031, false, 'lang=1031 region=de-DE gl=1033');
        EndLanguage();
    end;

    [Test]
    procedure ReportLanguage1031ReadsBackAndKeepsGlobalLanguage()
    begin
        BeginLanguage();
        CheckHeader('', 1031, false, 'lang=1031 region= gl=1033');
        CheckHeader('en-US', 1031, true, 'lang=1031 region= gl=1033');
        CheckHeader('en-US', 1031, false, 'lang=1031 region= gl=1033');
        EndLanguage();
    end;

    [Test]
    procedure DecimalWithoutRegionReadsDotAsDecimalSeparator()
    begin
        BeginLanguage();
        CheckDecimal('NoRegion');
        EndLanguage();
    end;

    [Test]
    procedure DecimalIgnoresRegionDeDe()
    begin
        BeginLanguage();
        CheckDecimal('DeDe');
        EndLanguage();
    end;

    [Test]
    procedure IntegerWithoutRegionReadsCommaAsThousands()
    begin
        BeginLanguage();
        CheckInteger('NoRegion');
        EndLanguage();
    end;

    [Test]
    procedure IntegerIgnoresRegionDeDe()
    begin
        BeginLanguage();
        CheckInteger('DeDe');
        EndLanguage();
    end;

    [Test]
    procedure TimeWithoutRegion()
    begin
        BeginLanguage();
        CheckTime('NoRegion');
        EndLanguage();
    end;

    [Test]
    procedure TimeIgnoresRegionDeDe()
    begin
        BeginLanguage();
        CheckTime('DeDe');
        EndLanguage();
    end;

    [Test]
    procedure BooleanUnderLanguage1033ReadsEnglishWords()
    begin
        BeginLanguage();
        Check('Lang1033', 'Boolean', 'Yes', 'T:true');
        Check('Lang1033', 'Boolean', 'Ja', 'F:false');
        Check('Lang1033', 'Boolean', 'true', 'T:true');
        Check('Lang1033', 'Boolean', '1', 'T:true');
        Check('Lang1033', 'Boolean', 'Nein', 'F:false');
        EndLanguage();
    end;

    [Test]
    procedure BooleanUnderReportLanguage1031ReadsGermanWords()
    begin
        BeginLanguage();
        Check('Lang1031', 'Boolean', 'Yes', 'F:false');
        Check('Lang1031', 'Boolean', 'Ja', 'T:true');
        Check('Lang1031', 'Boolean', 'true', 'T:true');
        Check('Lang1031', 'Boolean', '1', 'T:true');
        Check('Lang1031', 'Boolean', 'Nein', 'T:false');
        EndLanguage();
    end;

    [Test]
    procedure DurationNumberWithoutRegionReadsDotAsDecimalSeparator()
    begin
        BeginLanguage();
        Check('NoRegion', 'Duration', '1,5', 'F:7');
        Check('NoRegion', 'Duration', '1.5', 'T:5400000');
        Check('NoRegion', 'Duration', '1.234', 'T:4442400');
        EndLanguage();
    end;

    [Test]
    procedure DurationNumberUnderRegionDeDeReadsCommaAsDecimalSeparator()
    begin
        BeginLanguage();
        Check('DeDe', 'Duration', '1,5', 'T:5400000');
        Check('DeDe', 'Duration', '1.5', 'F:7');
        Check('DeDe', 'Duration', '1.234', 'F:7');
        EndLanguage();
    end;

    [Test]
    procedure DurationWordsFormat0And1UnderLanguage1033()
    begin
        BeginLanguage();
        CheckFormats01('Lang1033', '2 hours', 'T:7200000');
        CheckFormats01('Lang1033', '2 Stunden', 'F:7');
        EndLanguage();
    end;

    [Test]
    procedure DurationWordsFormat2RejectedUnderLanguage1033()
    begin
        BeginLanguage();
        CheckContexts('Lang1033', 'Duration', '2 hours', 2, 'F:7');
        CheckContexts('Lang1033', 'Duration', '2 Stunden', 2, 'F:7');
        EndLanguage();
    end;

    [Test]
    procedure DurationWordsFormat0And1UnderReportLanguage1031()
    begin
        BeginLanguage();
        CheckFormats01('Lang1031', '2 hours', 'F:7');
        CheckFormats01('Lang1031', '2 Stunden', 'T:7200000');
        EndLanguage();
    end;

    [Test]
    procedure DurationWordsFormat2RejectedUnderReportLanguage1031()
    begin
        BeginLanguage();
        CheckContexts('Lang1031', 'Duration', '2 hours', 2, 'F:7');
        CheckContexts('Lang1031', 'Duration', '2 Stunden', 2, 'F:7');
        EndLanguage();
    end;

    [Test]
    procedure DurationPairsFormat0And1RejectedInEveryContext()
    begin
        BeginLanguage();
        CheckFormats01('NoRegion', '1 0 2 3', 'F:7');
        CheckFormats01('DeDe', '1 0 2 3', 'F:7');
        EndLanguage();
    end;

    [Test]
    procedure DurationPairsFormat2ReadInEveryContext()
    begin
        BeginLanguage();
        CheckContexts('NoRegion', 'Duration', '1 0 2 3', 2, 'T:93600000');
        CheckContexts('DeDe', 'Duration', '1 0 2 3', 2, 'T:93600000');
        EndLanguage();
    end;

    [Test]
    procedure DateTimeWithoutRegionReadsMonthFirst()
    begin
        BeginLanguage();
        Check('NoRegion', 'DateTime', '31.12.26 13:45:06', 'F:2020-01-02 01:02:03');
        Check('NoRegion', 'DateTime', '12/31/26 1:45:06 PM', 'T:2026-12-31 13:45:06');
        Check('NoRegion', 'DateTime', '05.04.26 13:45', 'T:2026-05-04 13:45:00');
        Check('NoRegion', 'DateTime', '04/05/26 13:45', 'T:2026-04-05 13:45:00');
        Check('NoRegion', 'DateTime', '2026-04-05T13:45:06', 'F:2020-01-02 01:02:03');
        EndLanguage();
    end;

    [Test]
    procedure DateTimeUnderRegionDeDeReadsDayFirst()
    begin
        BeginLanguage();
        Check('DeDe', 'DateTime', '31.12.26 13:45:06', 'T:2026-12-31 13:45:06');
        Check('DeDe', 'DateTime', '12/31/26 1:45:06 PM', 'T:2026-12-31 13:45:06');
        Check('DeDe', 'DateTime', '05.04.26 13:45', 'T:2026-04-05 13:45:00');
        Check('DeDe', 'DateTime', '04/05/26 13:45', 'T:2026-05-04 13:45:00');
        Check('DeDe', 'DateTime', '2026-04-05T13:45:06', 'F:2020-01-02 01:02:03');
        EndLanguage();
    end;

    [Test]
    procedure DateWithoutRegionReadsMonthFirst()
    begin
        BeginLanguage();
        Check('NoRegion', 'Date', '31.12.26', 'F:2020-01-02');
        Check('NoRegion', 'Date', '12/31/26', 'T:2026-12-31');
        Check('NoRegion', 'Date', '05.04.26', 'T:2026-05-04');
        Check('NoRegion', 'Date', '04/05/26', 'T:2026-04-05');
        Check('NoRegion', 'Date', '2026-04-05', 'T:2026-04-05');
        EndLanguage();
    end;

    [Test]
    procedure DateUnderRegionDeDeReadsDayFirst()
    begin
        BeginLanguage();
        Check('DeDe', 'Date', '31.12.26', 'T:2026-12-31');
        Check('DeDe', 'Date', '12/31/26', 'T:2026-12-31');
        Check('DeDe', 'Date', '05.04.26', 'T:2026-04-05');
        Check('DeDe', 'Date', '04/05/26', 'T:2026-05-04');
        Check('DeDe', 'Date', '2026-04-05', 'T:2026-04-05');
        EndLanguage();
    end;

    [Test]
    procedure DecimalFormat9SameInEveryContext()
    begin
        BeginLanguage();
        Check9('Decimal', '1.234,5', 'F:7');
        Check9('Decimal', '1,234.5', 'F:7');
        Check9('Decimal', '1,5', 'F:7');
        Check9('Decimal', '1.5', 'T:1.5');
        Check9('Decimal', '-1,5', 'F:7');
        EndLanguage();
    end;

    [Test]
    procedure IntegerFormat9SameInEveryContext()
    begin
        BeginLanguage();
        Check9('Integer', '1.234', 'F:7');
        Check9('Integer', '1,234', 'F:7');
        Check9('Integer', '5', 'T:5');
        EndLanguage();
    end;

    [Test]
    procedure BooleanFormat9SameInEveryContext()
    begin
        BeginLanguage();
        Check9('Boolean', 'Yes', 'F:false');
        Check9('Boolean', 'Ja', 'F:false');
        Check9('Boolean', 'true', 'T:true');
        Check9('Boolean', '1', 'T:true');
        Check9('Boolean', 'Nein', 'F:false');
        EndLanguage();
    end;

    [Test]
    procedure DurationFormat9SameInEveryContext()
    begin
        BeginLanguage();
        Check9('Duration', '1,5', 'F:7');
        Check9('Duration', '1.5', 'F:7');
        Check9('Duration', '2 hours', 'F:7');
        Check9('Duration', '2 Stunden', 'F:7');
        Check9('Duration', '1.234', 'F:7');
        Check9('Duration', '1 0 2 3', 'F:7');
        EndLanguage();
    end;

    [Test]
    procedure DateTimeFormat9SameInEveryContext()
    begin
        BeginLanguage();
        Check9('DateTime', '31.12.26 13:45:06', 'F:2020-01-02 01:02:03');
        Check9('DateTime', '12/31/26 1:45:06 PM', 'F:2020-01-02 01:02:03');
        Check9('DateTime', '05.04.26 13:45', 'F:2020-01-02 01:02:03');
        Check9('DateTime', '04/05/26 13:45', 'F:2020-01-02 01:02:03');
        Check9('DateTime', '2026-04-05T13:45:06', 'T:2026-04-05 13:45:06');
        EndLanguage();
    end;

    [Test]
    procedure DateFormat9SameInEveryContext()
    begin
        BeginLanguage();
        Check9('Date', '31.12.26', 'F:2020-01-02');
        Check9('Date', '12/31/26', 'F:2020-01-02');
        Check9('Date', '05.04.26', 'F:2020-01-02');
        Check9('Date', '04/05/26', 'F:2020-01-02');
        Check9('Date', '2026-04-05', 'T:2026-04-05');
        EndLanguage();
    end;

    [Test]
    procedure TimeFormat9SameInEveryContext()
    begin
        BeginLanguage();
        Check9('Time', '13:45:06', 'T:13:45:06');
        Check9('Time', '1:45:06 PM', 'F:01:02:03');
        Check9('Time', '13:45:06,5', 'F:01:02:03');
        Check9('Time', '13:45:06.5', 'T:13:45:06.5');
        EndLanguage();
    end;

    local procedure CheckDecimal(Group: Text)
    begin
        Check(Group, 'Decimal', '1.234,5', 'F:7');
        Check(Group, 'Decimal', '1,234.5', 'T:1234.5');
        Check(Group, 'Decimal', '1,5', 'T:15');
        Check(Group, 'Decimal', '1.5', 'T:1.5');
        Check(Group, 'Decimal', '-1,5', 'T:-15');
    end;

    local procedure CheckInteger(Group: Text)
    begin
        Check(Group, 'Integer', '1.234', 'F:7');
        Check(Group, 'Integer', '1,234', 'T:1234');
        Check(Group, 'Integer', '5', 'T:5');
    end;

    local procedure CheckTime(Group: Text)
    begin
        Check(Group, 'Time', '13:45:06', 'T:13:45:06');
        Check(Group, 'Time', '1:45:06 PM', 'T:13:45:06');
        Check(Group, 'Time', '13:45:06,5', 'T:13:45:06.5');
        Check(Group, 'Time', '13:45:06.5', 'T:13:45:06.5');
    end;

    // Format numbers 0, 1 and 2.
    local procedure Check(Group: Text; Kind: Text; Input: Text; Expected: Text)
    var
        FormatNo: Integer;
    begin
        for FormatNo := 0 to 2 do
            CheckContexts(Group, Kind, Input, FormatNo, Expected);
    end;

    local procedure CheckFormats01(Group: Text; Input: Text; Expected: Text)
    begin
        CheckContexts(Group, 'Duration', Input, 0, Expected);
        CheckContexts(Group, 'Duration', Input, 1, Expected);
    end;

    local procedure Check9(Kind: Text; Input: Text; Expected: Text)
    begin
        CheckContexts('NoRegion', Kind, Input, 9, Expected);
        CheckContexts('DeDe', Kind, Input, 9, Expected);
    end;

    local procedure CheckContexts(Group: Text; Kind: Text; Input: Text; FormatNo: Integer; Expected: Text)
    begin
        case Group of
            'NoRegion':
                begin
                    CheckCell('', 0, false, Kind, Input, FormatNo, Expected);
                    CheckCell('', 1031, false, Kind, Input, FormatNo, Expected);
                    CheckCell('en-US', 0, false, Kind, Input, FormatNo, Expected);
                    CheckCell('en-US', 1031, true, Kind, Input, FormatNo, Expected);
                    CheckCell('en-US', 1031, false, Kind, Input, FormatNo, Expected);
                    CheckCell('en-US', 1033, true, Kind, Input, FormatNo, Expected);
                    CheckCell('en-US', 1033, false, Kind, Input, FormatNo, Expected);
                end;
            'DeDe':
                begin
                    CheckCell('de-DE', 0, false, Kind, Input, FormatNo, Expected);
                    CheckCell('de-DE', 1031, true, Kind, Input, FormatNo, Expected);
                    CheckCell('de-DE', 1031, false, Kind, Input, FormatNo, Expected);
                    CheckCell('de-DE', 1033, true, Kind, Input, FormatNo, Expected);
                    CheckCell('de-DE', 1033, false, Kind, Input, FormatNo, Expected);
                end;
            'Lang1033':
                begin
                    CheckCell('', 0, false, Kind, Input, FormatNo, Expected);
                    CheckCell('en-US', 0, false, Kind, Input, FormatNo, Expected);
                    CheckCell('en-US', 1033, true, Kind, Input, FormatNo, Expected);
                    CheckCell('en-US', 1033, false, Kind, Input, FormatNo, Expected);
                    CheckCell('de-DE', 0, false, Kind, Input, FormatNo, Expected);
                    CheckCell('de-DE', 1033, true, Kind, Input, FormatNo, Expected);
                    CheckCell('de-DE', 1033, false, Kind, Input, FormatNo, Expected);
                end;
            'Lang1031':
                begin
                    CheckCell('', 1031, false, Kind, Input, FormatNo, Expected);
                    CheckCell('en-US', 1031, true, Kind, Input, FormatNo, Expected);
                    CheckCell('en-US', 1031, false, Kind, Input, FormatNo, Expected);
                    CheckCell('de-DE', 1031, true, Kind, Input, FormatNo, Expected);
                    CheckCell('de-DE', 1031, false, Kind, Input, FormatNo, Expected);
                end;
        end;
    end;

    local procedure CheckCell(Region: Text; Lang: Integer; RegionFirst: Boolean; Kind: Text; Input: Text; FormatNo: Integer; Expected: Text)
    var
        Rep: Report "Eval Fmt Region";
    begin
        Rep.SetContext(Region, Lang, RegionFirst);
        Rep.SetInput(Kind, Input, FormatNo);
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Assert.AreEqual(Expected, Rep.GetCell(),
            StrSubstNo('%1 %2 format %3 region %4 language %5 region first %6', Kind, Input, FormatNo, Region, Lang, RegionFirst));
    end;

    local procedure CheckHeader(Region: Text; Lang: Integer; RegionFirst: Boolean; Expected: Text)
    var
        Rep: Report "Eval Fmt Region";
    begin
        Rep.SetContext(Region, Lang, RegionFirst);
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Assert.AreEqual(Expected, Rep.GetHeader(), StrSubstNo('region %1 language %2 region first %3', Region, Lang, RegionFirst));
    end;

    local procedure BeginLanguage()
    begin
        SavedLanguage := GlobalLanguage();
        GlobalLanguage(1033);
    end;

    local procedure EndLanguage()
    begin
        GlobalLanguage(SavedLanguage);
    end;
}
