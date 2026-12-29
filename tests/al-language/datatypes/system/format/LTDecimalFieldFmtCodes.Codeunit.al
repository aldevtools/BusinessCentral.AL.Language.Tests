// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-format-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); table 95082 (LTDecimalFieldFmtStrings); codeunits 95087, 95088; report 95087
// Probe: observed on BC 27.5 and 28.5 service tiers (standalone app); every literal below is what they produced.
// Facts: <Precision,..> in any spelling formats the stored value, not the value rounded to the field's places. <Sign> before
// <Standard Format,2> gives the control character 2 in place of the number; before formats 0, 3, 4 and 9 it raises an error.
// A field with AutoFormatType 2 keeps its places in every string that holds <Standard Format,2|3|4> and other text.
// Results list the values separated by '&' and the sources by '|'; a character outside 32..126 is written as {code}.
// Not measured: BC 29 (the corpus CI runs it).
// BC versions: 27, 28, 29

codeunit 95087 "LT Dec Field Fmt Codes State"
{
    SingleInstance = true;

    var
        Part: Integer;
        Template: Text;
        Region: Text;
        Out: Text;

    // Region 'plain' runs without a report; every other value runs inside a report and '' sets no format region there.
    procedure Call(NewPart: Integer; NewRegion: Text; NewTemplate: Text): Text
    begin
        Part := NewPart;
        Region := NewRegion;
        Template := NewTemplate;
        Out := '';
        if Region = 'plain' then
            Compute()
        else
            Report.Run(Report::"LT Dec Field Fmt Codes", false);
        exit(Out);
    end;

    procedure ReportRegion(): Text
    begin
        exit(Region);
    end;

    // Part 1: fields D22, AF1, AFX, their FieldRefs, a variable, a variable rounded to two places.
    // Parts 2 and 3: field, FieldRef, variable (part 2 on D22, part 3 on AF2).
    procedure Compute()
    var
        Source: Integer;
        ValueNo: Integer;
        Result: Text;
    begin
        for Source := 1 to NoOfSources() do begin
            if Source > 1 then
                Out += '|';
            for ValueNo := 1 to NoOfValues() do begin
                if not TryFormat(Source, Value(ValueNo), Result) then
                    Result := '!' + GetLastErrorText();
                if ValueNo > 1 then
                    Out += '&';
                Out += Encode(Result);
            end;
        end;
    end;

    local procedure NoOfSources(): Integer
    begin
        if Part = 1 then
            exit(8);
        exit(3);
    end;

    local procedure NoOfValues(): Integer
    begin
        if Part = 2 then
            exit(3);
        exit(2);
    end;

    local procedure Value(ValueNo: Integer): Decimal
    begin
        case Part of
            1:
                if ValueNo = 1 then
                    exit(1234.5678912)
                else
                    exit(1234.5);
            2:
                case ValueNo of
                    1:
                        exit(1234.5);
                    2:
                        exit(-1234.5);
                    3:
                        exit(0);
                end;
            3:
                if ValueNo = 1 then
                    exit(12)
                else
                    exit(1234.5678912);
        end;
    end;

    [TryFunction]
    local procedure TryFormat(Source: Integer; V: Decimal; var Result: Text)
    var
        Row: Record "LT Dec Field Fmt Str Row";
        RecRef: RecordRef;
        FRef: FieldRef;
        Variable: Decimal;
    begin
        Row.D22 := V;
        Row.AF1 := V;
        Row.AFX := V;
        Row.AF2 := V;
        Variable := V;
        RecRef.GetTable(Row);
        case Part of
            1:
                case Source of
                    1:
                        Result := Format(Row.D22, 0, Template);
                    2:
                        Result := Format(Row.AF1, 0, Template);
                    3:
                        Result := Format(Row.AFX, 0, Template);
                    4:
                        begin
                            FRef := RecRef.Field(Row.FieldNo(D22));
                            Result := Format(FRef, 0, Template);
                        end;
                    5:
                        begin
                            FRef := RecRef.Field(Row.FieldNo(AF1));
                            Result := Format(FRef, 0, Template);
                        end;
                    6:
                        begin
                            FRef := RecRef.Field(Row.FieldNo(AFX));
                            Result := Format(FRef, 0, Template);
                        end;
                    7:
                        Result := Format(Variable, 0, Template);
                    8:
                        begin
                            Variable := Round(V, 0.01);
                            Result := Format(Variable, 0, Template);
                        end;
                end;
            2:
                case Source of
                    1:
                        Result := Format(Row.D22, 0, Template);
                    2:
                        begin
                            FRef := RecRef.Field(Row.FieldNo(D22));
                            Result := Format(FRef, 0, Template);
                        end;
                    3:
                        Result := Format(Variable, 0, Template);
                end;
            3:
                case Source of
                    1:
                        Result := Format(Row.AF2, 0, Template);
                    2:
                        begin
                            FRef := RecRef.Field(Row.FieldNo(AF2));
                            Result := Format(FRef, 0, Template);
                        end;
                    3:
                        Result := Format(Variable, 0, Template);
                end;
        end;
    end;

    local procedure Encode(Text: Text) Result: Text
    var
        I: Integer;
        Code: Integer;
    begin
        for I := 1 to StrLen(Text) do begin
            Code := Text[I];
            if (Code >= 32) and (Code <= 126) then
                Result += CopyStr(Text, I, 1)
            else
                Result += '{' + Format(Code) + '}';
        end;
    end;
}

report 95087 "LT Dec Field Fmt Codes"
{
    UseRequestPage = false;
    ProcessingOnly = true;

    trigger OnPreReport()
    var
        State: Codeunit "LT Dec Field Fmt Codes State";
    begin
        if State.ReportRegion() <> '' then
            CurrReport.FormatRegion := State.ReportRegion();
        State.Compute();
    end;
}

codeunit 95088 "LT Dec Field Fmt Codes Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure PrecisionCodeInAnySpelling_FormatsTheStoredValue()
    begin
        Precision('<precision,0:3><Integer><Decimals>', '', '1234.568&1234.5', '1234.57&1234.5');
        Precision('<PRECISION,0:3><Integer><Decimals>', '', '1234.568&1234.5', '1234.57&1234.5');
        Precision('<Precision,0:3><Integer><Decimals>', '', '1234.568&1234.5', '1234.57&1234.5');
        Precision('<precision,2:2><Standard Format,0>', '', '1,234.57&1,234.50', '1,234.57&1,234.50');
        Precision('<PRECISION,2:2><Standard Format,0>', '', '1,234.57&1,234.50', '1,234.57&1,234.50');
        Precision('<precision,0:3><Integer><Decimals>', 'de-DE', '1234,568&1234,5', '1234,57&1234,5');
        Precision('<PRECISION,0:3><Integer><Decimals>', 'de-DE', '1234,568&1234,5', '1234,57&1234,5');
        Precision('<Precision,0:3><Integer><Decimals>', 'de-DE', '1234,568&1234,5', '1234,57&1234,5');
        Precision('<precision,2:2><Standard Format,0>', 'de-DE', '1.234,57&1.234,50', '1.234,57&1.234,50');
        Precision('<PRECISION,2:2><Standard Format,0>', 'de-DE', '1.234,57&1.234,50', '1.234,57&1.234,50');
        Observer.Verify();
    end;

    // The same digit codes without <Precision>: the field's places apply to the field, not to a FieldRef.
    [Test]
    procedure DigitCodesWithoutPrecision_FieldPlacesOnlyOnTheField()
    begin
        Digits('', '1234.57&1234.50', '1234.568&1234.500', '1234.5678912&1234.5', '1234.57&1234.5');
        Digits('de-DE', '1234,57&1234,50', '1234,568&1234,500', '1234,5678912&1234,5', '1234,57&1234,5');
        Observer.Verify();
    end;

    [Test]
    procedure SignBeforeStandardFormat2_GivesControlCharacter2()
    begin
        Sign('<Sign,1><Standard Format,2>', ' {2}&-{2}& {2}');
        Sign('<Sign,3><Standard Format,2>', '   {2}&  -{2}&   {2}');
        Sign('<Sign><Standard Format,2>', '{2}&-{2}&{2}');
        Sign('<sign,1><Standard Format,2>', ' {2}&-{2}& {2}');
        Sign('<Sign,1><standard format,2>', ' {2}&-{2}& {2}');
        Observer.Verify();
    end;

    [Test]
    procedure SignBeforeStandardFormats0And3And4And9_RaisesIndexError()
    var
        Error: Text;
        Errors: Text;
    begin
        Error := '!Index was outside the bounds of the array.';
        Errors := Error + '&' + Error + '&' + Error;
        Sign('<Sign,1><Standard Format,0>', Errors);
        Sign('<Sign,1><Standard Format,3>', Errors);
        Sign('<Sign,1><Standard Format,4>', Errors);
        Sign('<Sign,1><Standard Format,9>', Errors);
        Sign('<Sign,3><Standard Format,0>', Errors);
        Sign('<Sign,3><Standard Format,3>', Errors);
        Sign('<Sign,3><Standard Format,4>', Errors);
        Sign('<Sign,3><Standard Format,9>', Errors);
        Sign('<Sign><Standard Format,0>', Errors);
        Sign('<Sign><Standard Format,3>', Errors);
        Sign('<Sign><Standard Format,4>', Errors);
        Sign('<Sign><Standard Format,9>', Errors);
        Observer.Verify();
    end;

    [Test]
    procedure UnitAmountFieldWithFormat2AndText_KeepsItsPlacesInEveryRegion()
    begin
        NoRegion('<Standard Format,2>', '12.00&1234.56789', '12&1234.5678912');
        Unit('de-DE', '<Standard Format,2>', '12.00&1234.56789', '12&1234.5678912');
        Unit('fr-CH', '<Standard Format,2>', '12.00&1234.56789', '12&1234.5678912');
        NoRegion('<Standard Format,2> Y', '12.00 Y&1234.56789 Y', '12 Y&1234.5678912 Y');
        Unit('de-DE', '<Standard Format,2> Y', '12.00 Y&1234.56789 Y', '12 Y&1234.5678912 Y');
        Unit('fr-CH', '<Standard Format,2> Y', '12.00 Y&1234.56789 Y', '12 Y&1234.5678912 Y');
        NoRegion('<Standard Format,2> X', '12.00 X&1234.56789 X', '12 X&1234.5678912 X');
        Unit('de-DE', '<Standard Format,2> X', '12.00 X&1234.56789 X', '12 X&1234.5678912 X');
        Unit('fr-CH', '<Standard Format,2> X', '12.00 X&1234.56789 X', '12 X&1234.5678912 X');
        NoRegion('A <Standard Format,2>', 'A 12.00&A 1234.56789', 'A 12&A 1234.5678912');
        Unit('de-DE', 'A <Standard Format,2>', 'A 12.00&A 1234.56789', 'A 12&A 1234.5678912');
        Unit('fr-CH', 'A <Standard Format,2>', 'A 12.00&A 1234.56789', 'A 12&A 1234.5678912');
        NoRegion('A <Standard Format,2> Y', 'A 12.00 Y&A 1234.56789 Y', 'A 12 Y&A 1234.5678912 Y');
        Unit('de-DE', 'A <Standard Format,2> Y', 'A 12.00 Y&A 1234.56789 Y', 'A 12 Y&A 1234.5678912 Y');
        Unit('fr-CH', 'A <Standard Format,2> Y', 'A 12.00 Y&A 1234.56789 Y', 'A 12 Y&A 1234.5678912 Y');
        Observer.Verify();
    end;

    [Test]
    procedure UnitAmountFieldWithFormat3AndText_KeepsItsPlacesInEveryRegion()
    begin
        NoRegion('<Standard Format,3>', '12.00 &1,234.56789 ', '12 &1,234.5678912 ');
        Unit('de-DE', '<Standard Format,3>', '12,00 &1.234,56789 ', '12 &1.234,5678912 ');
        Unit('fr-CH', '<Standard Format,3>', '12,00 &1{160}234,56789 ', '12 &1{160}234,5678912 ');
        NoRegion('<Standard Format,3> Y', '12.00  Y&1,234.56789  Y', '12  Y&1,234.5678912  Y');
        Unit('de-DE', '<Standard Format,3> Y', '12,00  Y&1.234,56789  Y', '12  Y&1.234,5678912  Y');
        Unit('fr-CH', '<Standard Format,3> Y', '12,00  Y&1{160}234,56789  Y', '12  Y&1{160}234,5678912  Y');
        NoRegion('<Standard Format,3> X', '12.00  X&1,234.56789  X', '12  X&1,234.5678912  X');
        Unit('de-DE', '<Standard Format,3> X', '12,00  X&1.234,56789  X', '12  X&1.234,5678912  X');
        Unit('fr-CH', '<Standard Format,3> X', '12,00  X&1{160}234,56789  X', '12  X&1{160}234,5678912  X');
        NoRegion('A <Standard Format,3>', 'A 12.00 &A 1,234.56789 ', 'A 12 &A 1,234.5678912 ');
        Unit('de-DE', 'A <Standard Format,3>', 'A 12,00 &A 1.234,56789 ', 'A 12 &A 1.234,5678912 ');
        Unit('fr-CH', 'A <Standard Format,3>', 'A 12,00 &A 1{160}234,56789 ', 'A 12 &A 1{160}234,5678912 ');
        NoRegion('A <Standard Format,3> Y', 'A 12.00  Y&A 1,234.56789  Y', 'A 12  Y&A 1,234.5678912  Y');
        Unit('de-DE', 'A <Standard Format,3> Y', 'A 12,00  Y&A 1.234,56789  Y', 'A 12  Y&A 1.234,5678912  Y');
        Unit('fr-CH', 'A <Standard Format,3> Y', 'A 12,00  Y&A 1{160}234,56789  Y', 'A 12  Y&A 1{160}234,5678912  Y');
        Observer.Verify();
    end;

    [Test]
    procedure UnitAmountFieldWithFormat4AndText_KeepsItsPlacesInEveryRegion()
    begin
        NoRegion('<Standard Format,4>', '12.00 &1234.56789 ', '12 &1234.5678912 ');
        Unit('de-DE', '<Standard Format,4>', '12,00 &1234,56789 ', '12 &1234,5678912 ');
        Unit('fr-CH', '<Standard Format,4>', '12,00 &1234,56789 ', '12 &1234,5678912 ');
        NoRegion('<Standard Format,4> Y', '12.00  Y&1234.56789  Y', '12  Y&1234.5678912  Y');
        Unit('de-DE', '<Standard Format,4> Y', '12,00  Y&1234,56789  Y', '12  Y&1234,5678912  Y');
        Unit('fr-CH', '<Standard Format,4> Y', '12,00  Y&1234,56789  Y', '12  Y&1234,5678912  Y');
        NoRegion('<Standard Format,4> X', '12.00  X&1234.56789  X', '12  X&1234.5678912  X');
        Unit('de-DE', '<Standard Format,4> X', '12,00  X&1234,56789  X', '12  X&1234,5678912  X');
        Unit('fr-CH', '<Standard Format,4> X', '12,00  X&1234,56789  X', '12  X&1234,5678912  X');
        NoRegion('A <Standard Format,4>', 'A 12.00 &A 1234.56789 ', 'A 12 &A 1234.5678912 ');
        Unit('de-DE', 'A <Standard Format,4>', 'A 12,00 &A 1234,56789 ', 'A 12 &A 1234,5678912 ');
        Unit('fr-CH', 'A <Standard Format,4>', 'A 12,00 &A 1234,56789 ', 'A 12 &A 1234,5678912 ');
        NoRegion('A <Standard Format,4> Y', 'A 12.00  Y&A 1234.56789  Y', 'A 12  Y&A 1234.5678912  Y');
        Unit('de-DE', 'A <Standard Format,4> Y', 'A 12,00  Y&A 1234,56789  Y', 'A 12  Y&A 1234,5678912  Y');
        Unit('fr-CH', 'A <Standard Format,4> Y', 'A 12,00  Y&A 1234,56789  Y', 'A 12  Y&A 1234,5678912  Y');
        Observer.Verify();
    end;

    // Every source but the rounded variable gives Stored.
    local procedure Precision(Template: Text; Region: Text; Stored: Text; Rounded: Text)
    var
        Expected: Text;
        Source: Integer;
    begin
        for Source := 1 to 7 do
            Expected += Stored + '|';
        Check(1, Region, Template, Expected + Rounded);
    end;

    local procedure Digits(Region: Text; D22: Text; AFX: Text; Stored: Text; Rounded: Text)
    var
        AF1: Text;
    begin
#if BC28PLUS
        AF1 := D22;
#else
        AF1 := Stored;
#endif
        Check(1, Region, '<Integer><Decimals>',
          D22 + '|' + AF1 + '|' + AFX + '|' + Stored + '|' + Stored + '|' + Stored + '|' + Stored + '|' + Rounded);
    end;

    // Field, FieldRef and variable give the same text, with no region and under de-DE.
    local procedure Sign(Template: Text; OneSource: Text)
    begin
        Check(2, '', Template, OneSource + '|' + OneSource + '|' + OneSource);
        Check(2, 'de-DE', Template, OneSource + '|' + OneSource + '|' + OneSource);
    end;

    // Plain code, a report with no format region and en-US give the same text.
    local procedure NoRegion(Template: Text; FieldText: Text; VariableText: Text)
    begin
        Unit('plain', Template, FieldText, VariableText);
        Unit('', Template, FieldText, VariableText);
        Unit('en-US', Template, FieldText, VariableText);
    end;

    // The FieldRef formats like the variable.
    local procedure Unit(Region: Text; Template: Text; FieldText: Text; VariableText: Text)
    begin
        Check(3, Region, Template, FieldText + '|' + VariableText + '|' + VariableText);
    end;

    local procedure Check(Part: Integer; Region: Text; Template: Text; Expected: Text)
    var
        State: Codeunit "LT Dec Field Fmt Codes State";
        Name: Text;
    begin
        Name := Region + ' ' + Template;
        Observer.Observe(Name, State.Call(Part, Region, Template));
        Observer.Expect(Name, Expected);
    end;
}
