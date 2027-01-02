// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-format-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); table 95082 (LTDecimalFieldFmtStrings); codeunits 95084, 95086; report 95085
// Probe: observed on BC 27.5 and 28.5 service tiers (standalone app); every literal below is what they produced.
// Facts: a field's places apply to every format string; a report format region changes separators only (not in
// <Standard Format,2|9>); FieldRef formats like a variable; on BC 27 an AutoFormatType 1 field does too.
// Each result lists the fields 2:2, 0:5, AutoFormatType 2, expression, AutoFormatType 1, then the FieldRefs, separated by ' / ';
// each for 12, 1234.5678912, -0.000001 and 1234567.5, separated by '|'.
// Not measured: BC 29 (the corpus CI runs it).
// BC versions: 27, 28, 29

codeunit 95084 "LT Dec Field Fmt Region State"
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
            Report.Run(Report::"LT Dec Field Fmt Region", false);
        exit(Out);
    end;

    procedure ReportRegion(): Text
    begin
        exit(Region);
    end;

    procedure Compute()
    var
        Stored: Text;
        Other: Text;
        FieldNo: Integer;
    begin
        Out := Row(5, false) + ' / ' + Row(4, false) + ' / ' + Row(9, false) + ' / ' + Row(7, false) + ' / ' + Row(8, false);
        Stored := Row(5, true);
        Out += ' / ' + Stored;
        // Every other FieldRef gives the same text; a different one is appended and fails the comparison.
        foreach FieldNo in FieldNumbers() do begin
            Other := Row(FieldNo, true);
            if Other <> Stored then
                Out += ' / differs ' + Format(FieldNo) + ' ' + Other;
        end;
    end;

    local procedure FieldNumbers() Numbers: List of [Integer]
    begin
        Numbers.Add(4);
        Numbers.Add(7);
        Numbers.Add(8);
        Numbers.Add(9);
    end;

    local procedure Row(FieldNo: Integer; ByRef: Boolean) Result: Text
    var
        Rec: Record "LT Dec Field Fmt Str Row";
        RecRef: RecordRef;
        FRef: FieldRef;
        Value: Decimal;
        I: Integer;
    begin
        for I := 1 to 4 do begin
            case I of
                1:
                    Value := 12;
                2:
                    Value := 1234.5678912;
                3:
                    Value := -0.000001;
                4:
                    Value := 1234567.5;
            end;
            Clear(Rec);
            RecRef.GetTable(Rec);
            FRef := RecRef.Field(FieldNo);
            FRef.Value := Value;
            RecRef.SetTable(Rec);
            RecRef.GetTable(Rec);
            FRef := RecRef.Field(FieldNo);
            if I > 1 then
                Result += '|';
            if ByRef then
                Result += Format(FRef, 0, Spec)
            else
                case FieldNo of
                    4:
                        Result += Format(Rec.D05, 0, Spec);
                    5:
                        Result += Format(Rec.D22, 0, Spec);
                    7:
                        Result += Format(Rec.AFX, 0, Spec);
                    8:
                        Result += Format(Rec.AF1, 0, Spec);
                    9:
                        Result += Format(Rec.AF2, 0, Spec);
                end;
        end;
    end;
}

report 95085 "LT Dec Field Fmt Region"
{
    UseRequestPage = false;
    ProcessingOnly = true;

    trigger OnPreReport()
    var
        State: Codeunit "LT Dec Field Fmt Region State";
    begin
        CurrReport.FormatRegion := State.ReportRegion();
        State.Compute();
    end;
}

codeunit 95086 "LT Dec Field Fmt Region Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure LoneStandardFormats0And3And4_UnderAReportRegion_ChangeSeparatorsOnly()
    begin
        Regions('<Standard Format,0>', true,
          '12.00|1,234.57|-0.00|1,234,567.50', '12|1,234.56789|-0|1,234,567.5', '12.00|1,234.56789|-0.00|1,234,567.50',
          '12.000|1,234.568|-0.000|1,234,567.500', '12|1,234.5678912|-0.000001|1,234,567.5');
        Regions('<Standard Format,3>', true,
          '12.00 |1,234.57 |0.00-|1,234,567.50 ', '12 |1,234.56789 |0-|1,234,567.5 ', '12.00 |1,234.56789 |0.00-|1,234,567.50 ',
          '12.000 |1,234.568 |0.000-|1,234,567.500 ', '12 |1,234.5678912 |0.000001-|1,234,567.5 ');
        Regions('<Standard Format,4>', true,
          '12.00 |1234.57 |0.00-|1234567.50 ', '12 |1234.56789 |0-|1234567.5 ', '12.00 |1234.56789 |0.00-|1234567.50 ',
          '12.000 |1234.568 |0.000-|1234567.500 ', '12 |1234.5678912 |0.000001-|1234567.5 ');
        Observer.Verify();
    end;

    [Test]
    procedure StandardFormats2And9_UnderAReportRegion_DoNotChange()
    begin
        Regions('<Standard Format,2>', false,
          '12.00|1234.57|-0.00|1234567.50', '12|1234.56789|-0|1234567.5', '12.00|1234.56789|-0.00|1234567.50',
          '12.000|1234.568|-0.000|1234567.500', '12|1234.5678912|-0.000001|1234567.5');
        Regions('<Standard Format,9>', false,
          '12.00|1234.57|-0.00|1234567.50', '12|1234.56789|-0|1234567.5', '12.00|1234.56789|-0.00|1234567.50',
          '12.000|1234.568|-0.000|1234567.500', '12|1234.5678912|-0.000001|1234567.5');
        Observer.Verify();
    end;

    [Test]
    procedure CommaAnd1000Character_UnderAReportRegion()
    begin
        Regions('<Integer><Comma,.><Decimals>', true,
          '12.00|1234.57|0.00|1234567.50', '12|1234.56789|0|1234567.5', '12.00|1234.56789|0.00|1234567.50',
          '12.000|1234.568|0.000|1234567.500', '12|1234.5678912|0.000001|1234567.5');
        Regions('<Sign><Integer Thousand><Decimals><Comma,!>', true,
          '12!00|1,234!57|-0!00|1,234,567!50', '12|1,234!56789|-0|1,234,567!5', '12!00|1,234!56789|-0!00|1,234,567!50',
          '12!000|1,234!568|-0!000|1,234,567!500', '12|1,234!5678912|-0!000001|1,234,567!5');
        Regions('<1000Character,.><Integer Thousand><Decimals>', true,
          '12.00|1,234.57|0.00|1,234,567.50', '12|1,234.56789|0|1,234,567.5', '12.00|1,234.56789|0.00|1,234,567.50',
          '12.000|1,234.568|0.000|1,234,567.500', '12|1,234.5678912|0.000001|1,234,567.5');
        Regions('<1000Character, ><Integer Thousand><Decimals>', true,
          '12.00|1,234.57|0.00|1,234,567.50', '12|1,234.56789|0|1,234,567.5', '12.00|1,234.56789|0.00|1,234,567.50',
          '12.000|1,234.568|0.000|1,234,567.500', '12|1,234.5678912|0.000001|1,234,567.5');
        Observer.Verify();
    end;

    [Test]
    procedure CompositesWithStandardFormats3And4_UnderAReportRegion()
    begin
        Regions('<Standard Format,3> X', true,
          '12.00  X|1,234.57  X|0.00- X|1,234,567.50  X', '12  X|1,234.56789  X|0- X|1,234,567.5  X',
          '12.00  X|1,234.56789  X|0.00- X|1,234,567.50  X', '12.000  X|1,234.568  X|0.000- X|1,234,567.500  X',
          '12  X|1,234.5678912  X|0.000001- X|1,234,567.5  X');
        Regions('A<Standard Format,4>', true,
          'A12.00 |A1234.57 |A0.00-|A1234567.50 ', 'A12 |A1234.56789 |A0-|A1234567.5 ', 'A12.00 |A1234.56789 |A0.00-|A1234567.50 ',
          'A12.000 |A1234.568 |A0.000-|A1234567.500 ', 'A12 |A1234.5678912 |A0.000001-|A1234567.5 ');
        Observer.Verify();
    end;

    local procedure Regions(Fmt: Text; Regional: Boolean; D22: Text; D05: Text; AF2: Text; AFX: Text; Stored: Text)
    var
        Expected: Text;
    begin
#if BC28PLUS
        Expected := D22 + ' / ' + D05 + ' / ' + AF2 + ' / ' + AFX + ' / ' + D22 + ' / ' + Stored;
#else
        Expected := D22 + ' / ' + D05 + ' / ' + AF2 + ' / ' + AFX + ' / ' + Stored + ' / ' + Stored;
#endif
        One('', Fmt, Expected);
        One('en-US', Fmt, Expected);
        if Regional then begin
            One('de-DE', Fmt, Expected.Replace(',', '#').Replace('.', ',').Replace('#', '.'));
            One('fr-CH', Fmt, Expected.Replace(',', NoBreakSpace()).Replace('.', ','));
        end else begin
            One('de-DE', Fmt, Expected);
            One('fr-CH', Fmt, Expected);
        end;
    end;

    local procedure One(Region: Text; Fmt: Text; Expected: Text)
    var
        State: Codeunit "LT Dec Field Fmt Region State";
        Tag: Text;
    begin
        Tag := Region + ' ' + Fmt;
        Observer.Observe(Tag, State.Call(Region, Fmt));
        Observer.Expect(Tag, Expected);
    end;

    local procedure NoBreakSpace() Result: Text
    var
        C: Char;
    begin
        C := 160;
        Result := Format(C);
    end;
}
