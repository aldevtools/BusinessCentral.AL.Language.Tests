// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-format-property
// Scope: in-scope. <1000Character,x> beside <Integer>, and <Comma,.> strings on a Decimal variable under a report format region.
// Fixtures used: Assert (60021); own codeunits 69887, 69888 and report 69887 (this file)
// <1000Character,x> directly after <Integer> groups the thousands with x; in front of <Integer> the number is written without a thousands
// separator. The <Integer Thousand> places are in FmtThousandsCharPlaces.al.
// A region call sets CurrReport.FormatRegion in a report and formats there. The values are 1234567.5, -1234.5 and 12, joined by ~.
// The groups of fr-CH are separated by a no-break space, written _ in the expected text.
// The session language is set to 1033 for each test and restored.
// BC versions: 27, 28, 29

// local object: CurrReport.FormatRegion needs a report, and the report needs the region and the format string from the test
codeunit 69888 "FMTC Int Region State"
{
    SingleInstance = true;

    var
        Region: Text;
        Spec: Text;
        Output: Text;

    procedure Reset()
    begin
        Region := '';
        Spec := '';
        Output := '';
    end;

    procedure Call(NewRegion: Text; NewSpec: Text): Text
    begin
        Region := NewRegion;
        Spec := NewSpec;
        Output := '';
        if Region = '' then
            Compute()
        else
            Report.Run(Report::"FMTC Int Region Report", false);
        exit(Output);
    end;

    procedure GetRegion(): Text
    begin
        exit(Region);
    end;

    procedure Compute()
    var
        Values: List of [Decimal];
        Value: Decimal;
    begin
        Values.Add(1234567.5);
        Values.Add(-1234.5);
        Values.Add(12);
        foreach Value in Values do begin
            if Output <> '' then
                Output += '~';
            Output += Format(Value, 0, Spec);
        end;
    end;
}

// local object: CurrReport.FormatRegion can only be set inside a report
report 69887 "FMTC Int Region Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    trigger OnPreReport()
    var
        State: Codeunit "FMTC Int Region State";
    begin
        CurrReport.FormatRegion := State.GetRegion();
        State.Compute();
    end;
}

codeunit 69887 "FMTC Integer Thousands Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        State: Codeunit "FMTC Int Region State";

    local procedure Initialize()
    begin
        State.Reset();
    end;

    local procedure NoBreak(Expected: Text): Text
    var
        Space: Text[1];
    begin
        Space[1] := 160;
        exit(Expected.Replace('_', Space));
    end;

    [Test]
    procedure Format_Decimal_1000CharacterBeforeInteger_WritesNoThousandsSeparator()
    // CLAIM: a <1000Character,x> in front of <Integer>, also with <Sign> between them, writes no thousands separator; directly after <Integer> it writes x.
    var
        Saved: Integer;
        Before: Text;
        BeforeSign: Text;
        After: Text;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Before := State.Call('', '<1000Character,x><Integer><Decimals>');
        BeforeSign := State.Call('', '<1000Character,x><Sign><Integer><Decimals>');
        After := State.Call('', '<Integer><1000Character,x><Decimals>');
        GlobalLanguage(Saved);
        Assert.AreEqual('1234567.5~1234.5~12', Before, '<1000Character,x><Integer><Decimals>');
        Assert.AreEqual('1234567.5~-1234.5~12', BeforeSign, '<1000Character,x><Sign><Integer><Decimals>');
        // Control: the same character after <Integer> is used.
        Assert.AreEqual('1x234x567.5~1x234.5~12', After, '<Integer><1000Character,x><Decimals>');
    end;

    [Test]
    procedure Format_Decimal_CommaFirstWithPrecision_UnderReportRegion_WritesTheRegionsSeparators()
    // CLAIM: <Comma,.> in front of <Precision,0:3>, followed by <Integer> without <Sign> or by <Sign><Integer Thousand>, writes the separators of the
    // report's region (de-DE, fr-CH), and those of the session language without a region. FormatPrecision03Comma.al has <Comma,.> behind these codes.
    var
        Saved: Integer;
        Plain: Text;
        PlainDE: Text;
        PlainCH: Text;
        Grouped: Text;
        GroupedDE: Text;
        GroupedCH: Text;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Plain := State.Call('', '<Comma,.><Precision,0:3><Integer><Decimals>');
        PlainDE := State.Call('de-DE', '<Comma,.><Precision,0:3><Integer><Decimals>');
        PlainCH := State.Call('fr-CH', '<Comma,.><Precision,0:3><Integer><Decimals>');
        Grouped := State.Call('', '<Comma,.><Precision,0:3><Sign><Integer Thousand><Decimals>');
        GroupedDE := State.Call('de-DE', '<Comma,.><Precision,0:3><Sign><Integer Thousand><Decimals>');
        GroupedCH := State.Call('fr-CH', '<Comma,.><Precision,0:3><Sign><Integer Thousand><Decimals>');
        GlobalLanguage(Saved);
        Assert.AreEqual('1234567.5~1234.5~12', Plain, '<Integer>, no region');
        Assert.AreEqual('1234567,5~1234,5~12', PlainDE, '<Integer>, de-DE');
        Assert.AreEqual('1234567,5~1234,5~12', PlainCH, '<Integer>, fr-CH');
        Assert.AreEqual('1,234,567.5~-1,234.5~12', Grouped, '<Integer Thousand>, no region');
        Assert.AreEqual('1.234.567,5~-1.234,5~12', GroupedDE, '<Integer Thousand>, de-DE');
        Assert.AreEqual(NoBreak('1_234_567,5~-1_234,5~12'), GroupedCH, '<Integer Thousand>, fr-CH');
    end;

    [Test]
    procedure Format_Decimal_IntegerThousandCommaPoint_UnderReportRegion_WritesTheRegionsSeparators()
    // CLAIM: <Integer Thousand><Comma,.><Decimals> on a Decimal variable writes the thousands and decimal separators of the report's region (de-DE, fr-CH).
    var
        Saved: Integer;
        NoRegion: Text;
        DE: Text;
        CH: Text;
    begin
        Initialize();
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        NoRegion := State.Call('', '<Integer Thousand><Comma,.><Decimals>');
        DE := State.Call('de-DE', '<Integer Thousand><Comma,.><Decimals>');
        CH := State.Call('fr-CH', '<Integer Thousand><Comma,.><Decimals>');
        GlobalLanguage(Saved);
        Assert.AreEqual('1,234,567.5~1,234.5~12', NoRegion, 'no region');
        Assert.AreEqual('1.234.567,5~1.234,5~12', DE, 'de-DE');
        Assert.AreEqual(NoBreak('1_234_567,5~1_234,5~12'), CH, 'fr-CH');
    end;
}
