// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-format-property
// Scope: in-scope. <1000Character,x> in other places beside <Integer Thousand>, and <Sign><Standard Format,1>.
// Fixtures used: Probe Observer (codeunit 69160); codeunit 68988 (this file)
// <1000Character,x> directly after <Integer Thousand> replaces the thousands separator (and in a negative value too); anywhere else beside
// <Integer Thousand> the string keeps the language's separator. <Integer><1000Character,.><Decimals> is in FMNumeric.al.
// <Sign><Standard Format,1> writes the control character 1 in place of the number; characters outside 32..126 are shown as {code}.
// The session language is set to 1033 for each test and restored.
// BC versions: 27, 28, 29

codeunit 68988 "FMTC Thousands Place Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryFormat(Value: Decimal; Fmt: Text; var Result: Text)
    begin
        Result := Format(Value, 0, Fmt);
    end;

    local procedure Cell(var Observer: Codeunit "Probe Observer"; Fmt: Text)
    var
        Values: List of [Decimal];
        Value: Decimal;
        Result: Text;
        All: Text;
    begin
        Values.Add(1234567.5);
        Values.Add(-1234.5);
        Values.Add(12);
        foreach Value in Values do begin
            if TryFormat(Value, Fmt, Result) then
                All += Visible(Result)
            else
                All += 'err:' + GetLastErrorCode();
            All += '|';
        end;
        Observer.Observe(Fmt, All);
    end;

    local procedure Visible(Value: Text) Result: Text
    var
        Code: Integer;
        I: Integer;
    begin
        for I := 1 to StrLen(Value) do begin
            Code := Value[I];
            if (Code < 32) or (Code > 126) then
                Result += '{' + Format(Code) + '}'
            else
                Result += CopyStr(Value, I, 1);
        end;
    end;

    [Test]
    procedure Format_Decimal_1000CharacterBeforeIntegerThousand_KeepsTheSeparator()
    // CLAIM: a <1000Character,x> that stands before <Integer Thousand> leaves the 1033 thousands separator, also with <Sign> between them.
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Cell(Observer, '<1000Character,x><Integer Thousand><Decimals>');
        Cell(Observer, '<1000Character,,><Integer Thousand><Decimals>');
        Cell(Observer, '<1000Character,x><Sign><Integer Thousand><Decimals>');
        Cell(Observer, '<1000Character,x><Integer Thousand>');
        GlobalLanguage(Saved);
        Observer.Expect('<1000Character,x><Integer Thousand><Decimals>', '1,234,567.5|1,234.5|12|');
        Observer.Expect('<1000Character,,><Integer Thousand><Decimals>', '1,234,567.5|1,234.5|12|');
        Observer.Expect('<1000Character,x><Sign><Integer Thousand><Decimals>', '1,234,567.5|-1,234.5|12|');
        Observer.Expect('<1000Character,x><Integer Thousand>', '1,234,567|1,234|12|');
        Observer.Verify();
    end;

    [Test]
    procedure Format_Decimal_1000CharacterAfterIntegerThousand_ReplacesTheSeparator()
    // CLAIM: a <1000Character,x> directly after <Integer Thousand> is the thousands separator of that code; after <Decimals> it changes nothing.
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Cell(Observer, '<Integer Thousand><1000Character,x>');
        Cell(Observer, '<Integer Thousand><1000Character,x><Decimals>');
        Cell(Observer, '<Sign><Integer Thousand><1000Character,x><Decimals>');
        Cell(Observer, '<Integer Thousand><Decimals><1000Character,x>');
        GlobalLanguage(Saved);
        Observer.Expect('<Integer Thousand><1000Character,x>', '1x234x567|1x234|12|');
        Observer.Expect('<Integer Thousand><1000Character,x><Decimals>', '1x234x567.5|1x234.5|12|');
        Observer.Expect('<Sign><Integer Thousand><1000Character,x><Decimals>', '1x234x567.5|-1x234.5|12|');
        Observer.Expect('<Integer Thousand><Decimals><1000Character,x>', '1,234,567.5|1,234.5|12|');
        Observer.Verify();
    end;

    [Test]
    procedure Format_Decimal_SignStandardFormat1_WritesControlCharacter1()
    // CLAIM: <Sign><Standard Format,1> gives the character 1, preceded by "-" for a negative value, and no digits.
    var
        Observer: Codeunit "Probe Observer";
        Saved: Integer;
    begin
        Saved := GlobalLanguage();
        GlobalLanguage(1033);
        Cell(Observer, '<Sign><Standard Format,1>');
        Cell(Observer, '<Sign,1><Standard Format,1>');
        GlobalLanguage(Saved);
        Observer.Expect('<Sign><Standard Format,1>', '{1}|-{1}|{1}|');
        Observer.Expect('<Sign,1><Standard Format,1>', ' {1}|-{1}| {1}|');
        Observer.Verify();
    end;
}
