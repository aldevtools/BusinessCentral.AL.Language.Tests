// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-formatregion-property
// Scope: in-scope
// Fixtures used: Assert (60021); own objects below
// Probe: measured on local BC 28.5; every literal is what it produced. Other versions by the corpus CI matrix.
// Facts: under the report format regions de-DE, de-de and fr-CH <Second dec> writes ',' as its point, with languages
// 1033 and 1031; without a region and under en-US it writes '.'. A <Comma,x> directly behind the code names the point
// in every region.
// A Cell result has one group per region: none, de-DE, de-de, fr-CH, en-US, separated by ' / '. A group has the text
// under language 1033, '#', the text under language 1031. A text joins with '~' the Time 12:34:56.789, the Time 12:05,
// a DateTime with 789 milliseconds and, in the FiveValues calls, a DateTime without milliseconds and 0T.
// A blank shows as '_'.
// BC versions: 27, 28, 29

codeunit 96497 "PKF SecDec Region State"
{
    SingleInstance = true;

    var
        Spec: Text;
        Region: Text;
        Out: Text;
        Length: Integer;
        FiveValues: Boolean;

    procedure Call(NewRegion: Text; NewLength: Integer; NewFiveValues: Boolean; NewSpec: Text): Text
    begin
        Region := NewRegion;
        Length := NewLength;
        FiveValues := NewFiveValues;
        Spec := NewSpec;
        Out := '';
        if Region = '' then
            Compute()
        else
            Report.Run(Report::"PKF SecDec Region", false);
        exit(Out);
    end;

    procedure ReportRegion(): Text
    begin
        exit(Region);
    end;

    procedure Compute()
    var
        Before: Integer;
    begin
        Before := GlobalLanguage();
        GlobalLanguage(1033);
        Out := Values();
        GlobalLanguage(1031);
        Out += '#' + Values();
        GlobalLanguage(Before);
    end;

    local procedure Values() Result: Text
    var
        NoTime: Time;
    begin
        Result := Fmt(123456.789T) + '~' + Fmt(120500T) + '~' + Fmt(CreateDateTime(20260315D, 123456.789T));
        if FiveValues then
            Result += '~' + Fmt(CreateDateTime(20260315D, 120500T)) + '~' + Fmt(NoTime);
    end;

    local procedure Fmt(V: Variant): Text
    var
        Result: Text;
    begin
        if not TryFmt(V, Result) then
            exit('err:' + GetLastErrorCode());
        exit(ConvertStr(Result, ' ', '_'));
    end;

    [TryFunction]
    local procedure TryFmt(V: Variant; var Result: Text)
    begin
        Result := Format(V, Length, Spec);
    end;
}

report 96497 "PKF SecDec Region"
{
    UseRequestPage = false;
    ProcessingOnly = true;

    trigger OnPreReport()
    var
        State: Codeunit "PKF SecDec Region State";
    begin
        CurrReport.FormatRegion := State.ReportRegion();
        State.Compute();
    end;
}

codeunit 96499 "PKF SecDec Number State"
{
    SingleInstance = true;

    var
        Spec: Text;
        Region: Text;
        Out: Text;

    procedure Call(NewRegion: Text; NewSpec: Text): Text
    begin
        Region := NewRegion;
        Spec := NewSpec;
        Out := '';
        if Region = '' then
            Compute()
        else
            Report.Run(Report::"PKF SecDec Number", false);
        exit(Out);
    end;

    procedure ReportRegion(): Text
    begin
        exit(Region);
    end;

    procedure Compute()
    var
        Value: Decimal;
    begin
        Value := 1234.5;
        Out := Format(Value, 0, Spec) + '~' + Format(-Value, 0, Spec);
    end;
}

report 96498 "PKF SecDec Number"
{
    UseRequestPage = false;
    ProcessingOnly = true;

    trigger OnPreReport()
    var
        State: Codeunit "PKF SecDec Number State";
    begin
        CurrReport.FormatRegion := State.ReportRegion();
        State.Compute();
    end;
}

codeunit 96498 "PKF SecDec Format Region"
{
    Subtype = Test;

    var
        Assert: Codeunit "Assert";

    [Test]
    procedure SecondDec_Alone_Region()
    begin
        Cell('<Second dec.>', '.789~~.789', ',789~~,789');
    end;

    [Test]
    procedure SecondDec_NoPeriod_Region()
    begin
        Cell('<Second dec>', '.789~~.789', ',789~~,789');
    end;

    [Test]
    procedure SecondDec_LowerCase_Region()
    begin
        Cell('<second dec.>', '.789~~.789', ',789~~,789');
    end;

    [Test]
    procedure SecondDec_Comma_Region()
    begin
        Cell('<Second dec.><Comma,,>', ',789~~,789', ',789~~,789');
    end;

    [Test]
    procedure SecondDec_Semicolon_Region()
    begin
        Cell('<Second dec.><Comma,;>', ';789~~;789', ';789~~;789');
    end;

    [Test]
    procedure SecondDec_LowerCaseComma_Region()
    begin
        Cell('<second dec.><Comma,,>', ',789~~,789', ',789~~,789');
    end;

    [Test]
    procedure SecondDec_LowerCaseSemicolon_Region()
    begin
        Cell('<second dec.><Comma,;>', ';789~~;789', ';789~~;789');
    end;

    [Test]
    procedure SecondDec_ThenSeconds_Region()
    begin
        Cell('<Second dec.>:<Seconds,2>', '.789:56~:00~.789:56', ',789:56~:00~,789:56');
    end;

    [Test]
    procedure SecondDec_LowerCaseThenSeconds_Region()
    begin
        Cell('<second dec.>:<Seconds,2>', '.789:56~:00~.789:56', ',789:56~:00~,789:56');
    end;

    [Test]
    procedure SecondDec_LiteralBehind_Region()
    begin
        Cell('<Second dec.> s.x', '.789_s.x~_s.x~.789_s.x', ',789_s.x~_s.x~,789_s.x');
    end;

    [Test]
    procedure SecondDec_CodeInFront_Region()
    begin
        Cell('<Seconds,2><Second dec.>', '56.789~00~56.789', '56,789~00~56,789');
    end;

    [Test]
    procedure SecondDec_Width_Region()
    begin
        Cell('<Second dec,5>', '.7890~00000~.7890', ',7890~00000~,7890');
    end;

    [Test]
    procedure SecondDec_Point_Region()
    begin
        FiveCell(0, '<Second dec.><Comma,.>', '.789~~.789~~', '.789~~.789~~');
    end;

    [Test]
    procedure SecondDec_LowerCasePoint_Region()
    begin
        FiveCell(0, '<second dec.><Comma,.>', '.789~~.789~~', '.789~~.789~~');
    end;

    [Test]
    procedure SecondDec_Alone_Empty_Region()
    begin
        FiveCell(0, '<Second dec.>', '.789~~.789~~', ',789~~,789~~');
    end;

    [Test]
    procedure SecondDec_Width_Empty_Region()
    begin
        FiveCell(0, '<Second dec,5>', '.7890~00000~.7890~.0000~00000', ',7890~00000~,7890~,0000~00000');
    end;

    [Test]
    procedure SecondDec_LongLength_Region()
    begin
        FiveCell(12, '<Second dec.>',
            '________.789~____________~________.789~____________~____________',
            '________,789~____________~________,789~____________~____________');
    end;

    [Test]
    procedure SecondDec_ShortLength_Region()
    begin
        FiveCell(2, '<Second dec.>', '.7~__~.7~__~__', ',7~__~,7~__~__');
    end;

    [Test]
    procedure SecondDec_LengthLowerCaseSemicolon_Region()
    begin
        FiveCell(12, '<second dec.><Comma,;>',
            '________;789~____________~________;789~____________~____________',
            '________;789~____________~________;789~____________~____________');
    end;

    [Test]
    procedure SecondDec_FillerBehind_Region()
    begin
        FiveCell(0, '<Second dec.><Filler Character,0>', '.789~~.789~~', ',789~~,789~~');
    end;

    [Test]
    procedure SecondDec_FillerInFront_Region()
    begin
        FiveCell(0, '<Filler Character,0><Second dec.>', '.789~~.789~~', ',789~~,789~~');
    end;

    [Test]
    procedure SecondDec_ElementNotDirectlyBehind_Region()
    begin
        FiveCell(0, '<Second dec.><Seconds,2><Comma,;>', '.78956~00~.78956~00~00', ',78956~00~,78956~00~00');
    end;

    [Test]
    procedure SecondDec_TwoElements_Region()
    begin
        FiveCell(0, '<second dec.><Comma,;><Comma,,>', ',789~~,789~~', ',789~~,789~~');
    end;

    [Test]
    procedure SecondDec_Twice_Region()
    begin
        FiveCell(0, '<Second dec.><Comma,;>-<Second dec.>', ';789-.789~-~;789-.789~-~-', ';789-,789~-~;789-,789~-~-');
    end;

    [Test]
    procedure PointFirstWithPrecision_Region()
    begin
        Number('<Comma,.><Precision,0:3><Sign><Integer><Decimals>', '1234.5~-1234.5', '1234,5~-1234,5');
    end;

    [Test]
    procedure PointBeforeDecimals_Region()
    begin
        Number('<Integer><Comma,.><Decimals>', '1234.5~1234.5', '1234,5~1234,5');
    end;

    local procedure Cell(F: Text; Plain: Text; Comma: Text)
    var
        State: Codeunit "PKF SecDec Region State";
        Region: Text;
        Actual: Text;
    begin
        foreach Region in Regions() do
            Actual += State.Call(Region, 0, false, F) + ' / ';
        Assert.AreEqual(Expected(Plain + '#' + Plain, Comma + '#' + Comma), Actual, F);
    end;

    local procedure FiveCell(Length: Integer; F: Text; Plain: Text; Comma: Text)
    var
        State: Codeunit "PKF SecDec Region State";
        Region: Text;
        Actual: Text;
    begin
        foreach Region in Regions() do
            Actual += State.Call(Region, Length, true, F) + ' / ';
        Assert.AreEqual(Expected(Plain + '#' + Plain, Comma + '#' + Comma), Actual, F);
    end;

    local procedure Number(F: Text; Plain: Text; Comma: Text)
    var
        State: Codeunit "PKF SecDec Number State";
        Region: Text;
        Actual: Text;
    begin
        foreach Region in Regions() do
            Actual += State.Call(Region, F) + ' / ';
        Assert.AreEqual(Expected(Plain, Comma), Actual, F);
    end;

    // The groups of none, de-DE, de-de, fr-CH and en-US.
    local procedure Expected(Plain: Text; Comma: Text): Text
    begin
        exit(Plain + ' / ' + Comma + ' / ' + Comma + ' / ' + Comma + ' / ' + Plain + ' / ');
    end;

    local procedure Regions() Result: List of [Text]
    begin
        Result.Add('');
        Result.Add('de-DE');
        Result.Add('de-de');
        Result.Add('fr-CH');
        Result.Add('en-US');
    end;
}
