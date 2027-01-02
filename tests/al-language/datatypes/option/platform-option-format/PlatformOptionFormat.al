// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-format-joker-integer-string-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (codeunit 69160)
// BC versions: 27, 28, 29
// Area: Format with a format string on the option types of the platform, beyond the literals of "DTY Platform Option Tests":
//   - *_FormatString_EveryCode: every code and argument that "DTY Action Values Tests" measures on an Action, on a variable of the type;
//   - *_FormatString_Sources: where the value comes from (global, array element, result, parameter, Variant);
//   - the error texts in other languages, for all types;
//   - what is no value of such a type: an Option with the same member names, an Option column of a system table;
//   - PromptMode: Evaluate of more texts, conversions.
//   - plain standard format numbers on every type.
// Not here: PageStyle and HttpRequestType.

codeunit 89978 "DTY Platform Option Format"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ObjectType_FormatString_EveryCode()
    var
        Observer: Codeunit "Probe Observer";
        Value: ObjectType;
        Codes: Dictionary of [Text, Text];
        Code: Text;
        Number: Integer;
        Differences: Text;
    begin
        Initialize();
        Value := ObjectType::Page;
        Codes := ExpectedOfCodes();
        foreach Code in Codes.Keys() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Code));
            Differences += Difference(Code, Codes.Get(Code), Outcome(Code), 'Page', '8');
        end;
        Observer.Observe('differences', Differences);
        Observer.Observe('codes', Format(Codes.Count()));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Number>'));
        Observer.Observe('<Number> in 5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, -5, '<Number>'));
        Observer.Observe('<Number> in -5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Text>'));
        Observer.Observe('<Text> in 5', Outcome('<Text>'));
        foreach Number in NumbersWithoutAFormat() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Number));
            Observer.Observe('number ' + Format(Number), GetLastErrorCode() + '|' + GetLastErrorText());
        end;
        Observer.Observe('numbers 0, 1, 2, 9', Format(Value, 0, 0) + '/' + Format(Value, 0, 1) + '/' + Format(Value, 0, 2) + '/' + Format(Value, 0, 9));
        Observer.Expect('differences', '');
        Observer.Expect('codes', '150');
        Observer.Expect('<Number> in 5', 'invalid');
        Observer.Expect('<Number> in -5', 'invalid');
        Observer.Expect('<Text> in 5', 'invalid');
        Observer.Expect('number 3', 'InvalidStandardFormat|Standard format number 3 does not exist for the type ''ObjectType''.');
        Observer.Expect('number 4', 'InvalidStandardFormat|Standard format number 4 does not exist for the type ''ObjectType''.');
        Observer.Expect('number 5', 'InvalidStandardFormat|Standard format number 5 does not exist for the type ''ObjectType''.');
        Observer.Expect('number 6', 'InvalidStandardFormat|Standard format number 6 does not exist for the type ''ObjectType''.');
        Observer.Expect('number 7', 'InvalidStandardFormat|Standard format number 7 does not exist for the type ''ObjectType''.');
        Observer.Expect('number 8', 'InvalidStandardFormat|Standard format number 8 does not exist for the type ''ObjectType''.');
        Observer.Expect('number 10', 'InvalidStandardFormat|Standard format number 10 does not exist for the type ''ObjectType''.');
        Observer.Expect('number 11', 'InvalidStandardFormat|Standard format number 11 does not exist for the type ''ObjectType''.');
        Observer.Expect('number 100', 'InvalidStandardFormat|Standard format number 100 does not exist for the type ''ObjectType''.');
        Observer.Expect('numbers 0, 1, 2, 9', 'Page/Page/8/8');
        Observer.Verify();
    end;

    [Test]
    procedure ObjectType_FormatString_Sources()
    var
        Observer: Codeunit "Probe Observer";
        Value: ObjectType;
        Values: array[2] of ObjectType;
        Held: Variant;
        Code: Text;
    begin
        Initialize();
        Value := ObjectType::Page;
        Values[2] := ObjectType::Page;
        ObjectTypeGlobal := ObjectType::Page;
        Held := Value;
        foreach Code in CodesOfSources() do begin
            asserterror Error('formatted [%1]', Format(ObjectTypeGlobal, 0, Code));
            Observer.Observe('global ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Values[2], 0, Code));
            Observer.Observe('array element ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(ObjectTypeResult(), 0, Code));
            Observer.Observe('result ' + Code, Outcome(Code));
            asserterror ObjectTypeParameter(Value, Code);
            Observer.Observe('parameter ' + Code, Outcome(Code));
            asserterror ObjectTypeVarParameter(Value, Code);
            Observer.Observe('var parameter ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Held, 0, Code));
            Observer.Observe('Variant ' + Code, Outcome(Code));
            asserterror VariantParameter(Value, Code);
            Observer.Observe('Variant parameter ' + Code, Outcome(Code));
            asserterror VariantParameter(ObjectType::Page, Code);
            Observer.Observe('Variant of the literal ' + Code, Outcome(Code));
        end;
        asserterror Error('formatted [%1]', Format(Held, 0, 3));
        Observer.Observe('Variant number 3', GetLastErrorText());
        Observer.Expect('global <Number>', 'invalid');
        Observer.Expect('array element <Number>', 'invalid');
        Observer.Expect('result <Number>', 'invalid');
        Observer.Expect('parameter <Number>', 'invalid');
        Observer.Expect('var parameter <Number>', 'invalid');
        Observer.Expect('Variant <Number>', 'invalid');
        Observer.Expect('Variant parameter <Number>', 'invalid');
        Observer.Expect('Variant of the literal <Number>', 'invalid');
        Observer.Expect('global <Standard Format,2>x', 'formatted [8x]');
        Observer.Expect('array element <Standard Format,2>x', 'formatted [8x]');
        Observer.Expect('result <Standard Format,2>x', 'formatted [8x]');
        Observer.Expect('parameter <Standard Format,2>x', 'formatted [8x]');
        Observer.Expect('var parameter <Standard Format,2>x', 'formatted [8x]');
        Observer.Expect('Variant <Standard Format,2>x', 'formatted [8x]');
        Observer.Expect('Variant parameter <Standard Format,2>x', 'formatted [8x]');
        Observer.Expect('Variant of the literal <Standard Format,2>x', 'formatted [8x]');
        Observer.Expect('Variant number 3', 'Standard format number 3 does not exist for the type ''Variant''.');
        Observer.Verify();
    end;

    [Test]
    procedure Verbosity_FormatString_EveryCode()
    var
        Observer: Codeunit "Probe Observer";
        Value: Verbosity;
        Codes: Dictionary of [Text, Text];
        Code: Text;
        Number: Integer;
        Differences: Text;
    begin
        Initialize();
        Value := Verbosity::Error;
        Codes := ExpectedOfCodes();
        foreach Code in Codes.Keys() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Code));
            Differences += Difference(Code, Codes.Get(Code), Outcome(Code), 'Error', '2');
        end;
        Observer.Observe('differences', Differences);
        Observer.Observe('codes', Format(Codes.Count()));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Number>'));
        Observer.Observe('<Number> in 5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, -5, '<Number>'));
        Observer.Observe('<Number> in -5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Text>'));
        Observer.Observe('<Text> in 5', Outcome('<Text>'));
        foreach Number in NumbersWithoutAFormat() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Number));
            Observer.Observe('number ' + Format(Number), GetLastErrorCode() + '|' + GetLastErrorText());
        end;
        Observer.Observe('numbers 0, 1, 2, 9', Format(Value, 0, 0) + '/' + Format(Value, 0, 1) + '/' + Format(Value, 0, 2) + '/' + Format(Value, 0, 9));
        Observer.Expect('differences', '');
        Observer.Expect('codes', '150');
        Observer.Expect('<Number> in 5', 'invalid');
        Observer.Expect('<Number> in -5', 'invalid');
        Observer.Expect('<Text> in 5', 'invalid');
        Observer.Expect('number 3', 'InvalidStandardFormat|Standard format number 3 does not exist for the type ''Verbosity''.');
        Observer.Expect('number 4', 'InvalidStandardFormat|Standard format number 4 does not exist for the type ''Verbosity''.');
        Observer.Expect('number 5', 'InvalidStandardFormat|Standard format number 5 does not exist for the type ''Verbosity''.');
        Observer.Expect('number 6', 'InvalidStandardFormat|Standard format number 6 does not exist for the type ''Verbosity''.');
        Observer.Expect('number 7', 'InvalidStandardFormat|Standard format number 7 does not exist for the type ''Verbosity''.');
        Observer.Expect('number 8', 'InvalidStandardFormat|Standard format number 8 does not exist for the type ''Verbosity''.');
        Observer.Expect('number 10', 'InvalidStandardFormat|Standard format number 10 does not exist for the type ''Verbosity''.');
        Observer.Expect('number 11', 'InvalidStandardFormat|Standard format number 11 does not exist for the type ''Verbosity''.');
        Observer.Expect('number 100', 'InvalidStandardFormat|Standard format number 100 does not exist for the type ''Verbosity''.');
        Observer.Expect('numbers 0, 1, 2, 9', 'Error/Error/2/2');
        Observer.Verify();
    end;

    [Test]
    procedure Verbosity_FormatString_Sources()
    var
        Observer: Codeunit "Probe Observer";
        Value: Verbosity;
        Values: array[2] of Verbosity;
        Held: Variant;
        Code: Text;
    begin
        Initialize();
        Value := Verbosity::Error;
        Values[2] := Verbosity::Error;
        VerbosityGlobal := Verbosity::Error;
        Held := Value;
        foreach Code in CodesOfSources() do begin
            asserterror Error('formatted [%1]', Format(VerbosityGlobal, 0, Code));
            Observer.Observe('global ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Values[2], 0, Code));
            Observer.Observe('array element ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(VerbosityResult(), 0, Code));
            Observer.Observe('result ' + Code, Outcome(Code));
            asserterror VerbosityParameter(Value, Code);
            Observer.Observe('parameter ' + Code, Outcome(Code));
            asserterror VerbosityVarParameter(Value, Code);
            Observer.Observe('var parameter ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Held, 0, Code));
            Observer.Observe('Variant ' + Code, Outcome(Code));
            asserterror VariantParameter(Value, Code);
            Observer.Observe('Variant parameter ' + Code, Outcome(Code));
            asserterror VariantParameter(Verbosity::Error, Code);
            Observer.Observe('Variant of the literal ' + Code, Outcome(Code));
        end;
        asserterror Error('formatted [%1]', Format(Held, 0, 3));
        Observer.Observe('Variant number 3', GetLastErrorText());
        Observer.Expect('global <Number>', 'invalid');
        Observer.Expect('array element <Number>', 'invalid');
        Observer.Expect('result <Number>', 'invalid');
        Observer.Expect('parameter <Number>', 'invalid');
        Observer.Expect('var parameter <Number>', 'invalid');
        Observer.Expect('Variant <Number>', 'invalid');
        Observer.Expect('Variant parameter <Number>', 'invalid');
        Observer.Expect('Variant of the literal <Number>', 'invalid');
        Observer.Expect('global <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('array element <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('result <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('parameter <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('var parameter <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('Variant <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('Variant parameter <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('Variant of the literal <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('Variant number 3', 'Standard format number 3 does not exist for the type ''Variant''.');
        Observer.Verify();
    end;

    [Test]
    procedure TelemetryScope_FormatString_EveryCode()
    var
        Observer: Codeunit "Probe Observer";
        Value: TelemetryScope;
        Codes: Dictionary of [Text, Text];
        Code: Text;
        Number: Integer;
        Differences: Text;
    begin
        Initialize();
        Value := TelemetryScope::All;
        Codes := ExpectedOfCodes();
        foreach Code in Codes.Keys() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Code));
            Differences += Difference(Code, Codes.Get(Code), Outcome(Code), 'All', '2');
        end;
        Observer.Observe('differences', Differences);
        Observer.Observe('codes', Format(Codes.Count()));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Number>'));
        Observer.Observe('<Number> in 5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, -5, '<Number>'));
        Observer.Observe('<Number> in -5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Text>'));
        Observer.Observe('<Text> in 5', Outcome('<Text>'));
        foreach Number in NumbersWithoutAFormat() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Number));
            Observer.Observe('number ' + Format(Number), GetLastErrorCode() + '|' + GetLastErrorText());
        end;
        Observer.Observe('numbers 0, 1, 2, 9', Format(Value, 0, 0) + '/' + Format(Value, 0, 1) + '/' + Format(Value, 0, 2) + '/' + Format(Value, 0, 9));
        Observer.Expect('differences', '');
        Observer.Expect('codes', '150');
        Observer.Expect('<Number> in 5', 'invalid');
        Observer.Expect('<Number> in -5', 'invalid');
        Observer.Expect('<Text> in 5', 'invalid');
        Observer.Expect('number 3', 'InvalidStandardFormat|Standard format number 3 does not exist for the type ''TelemetryScope''.');
        Observer.Expect('number 4', 'InvalidStandardFormat|Standard format number 4 does not exist for the type ''TelemetryScope''.');
        Observer.Expect('number 5', 'InvalidStandardFormat|Standard format number 5 does not exist for the type ''TelemetryScope''.');
        Observer.Expect('number 6', 'InvalidStandardFormat|Standard format number 6 does not exist for the type ''TelemetryScope''.');
        Observer.Expect('number 7', 'InvalidStandardFormat|Standard format number 7 does not exist for the type ''TelemetryScope''.');
        Observer.Expect('number 8', 'InvalidStandardFormat|Standard format number 8 does not exist for the type ''TelemetryScope''.');
        Observer.Expect('number 10', 'InvalidStandardFormat|Standard format number 10 does not exist for the type ''TelemetryScope''.');
        Observer.Expect('number 11', 'InvalidStandardFormat|Standard format number 11 does not exist for the type ''TelemetryScope''.');
        Observer.Expect('number 100', 'InvalidStandardFormat|Standard format number 100 does not exist for the type ''TelemetryScope''.');
        Observer.Expect('numbers 0, 1, 2, 9', 'All/All/2/2');
        Observer.Verify();
    end;

    [Test]
    procedure TelemetryScope_FormatString_Sources()
    var
        Observer: Codeunit "Probe Observer";
        Value: TelemetryScope;
        Values: array[2] of TelemetryScope;
        Held: Variant;
        Code: Text;
    begin
        Initialize();
        Value := TelemetryScope::All;
        Values[2] := TelemetryScope::All;
        TelemetryScopeGlobal := TelemetryScope::All;
        Held := Value;
        foreach Code in CodesOfSources() do begin
            asserterror Error('formatted [%1]', Format(TelemetryScopeGlobal, 0, Code));
            Observer.Observe('global ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Values[2], 0, Code));
            Observer.Observe('array element ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(TelemetryScopeResult(), 0, Code));
            Observer.Observe('result ' + Code, Outcome(Code));
            asserterror TelemetryScopeParameter(Value, Code);
            Observer.Observe('parameter ' + Code, Outcome(Code));
            asserterror TelemetryScopeVarParameter(Value, Code);
            Observer.Observe('var parameter ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Held, 0, Code));
            Observer.Observe('Variant ' + Code, Outcome(Code));
            asserterror VariantParameter(Value, Code);
            Observer.Observe('Variant parameter ' + Code, Outcome(Code));
            asserterror VariantParameter(TelemetryScope::All, Code);
            Observer.Observe('Variant of the literal ' + Code, Outcome(Code));
        end;
        asserterror Error('formatted [%1]', Format(Held, 0, 3));
        Observer.Observe('Variant number 3', GetLastErrorText());
        Observer.Expect('global <Number>', 'invalid');
        Observer.Expect('array element <Number>', 'invalid');
        Observer.Expect('result <Number>', 'invalid');
        Observer.Expect('parameter <Number>', 'invalid');
        Observer.Expect('var parameter <Number>', 'invalid');
        Observer.Expect('Variant <Number>', 'invalid');
        Observer.Expect('Variant parameter <Number>', 'invalid');
        Observer.Expect('Variant of the literal <Number>', 'invalid');
        Observer.Expect('global <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('array element <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('result <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('parameter <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('var parameter <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('Variant <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('Variant parameter <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('Variant of the literal <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('Variant number 3', 'Standard format number 3 does not exist for the type ''Variant''.');
        Observer.Verify();
    end;

    [Test]
    procedure DataClassification_FormatString_EveryCode()
    var
        Observer: Codeunit "Probe Observer";
        Value: DataClassification;
        Codes: Dictionary of [Text, Text];
        Code: Text;
        Number: Integer;
        Differences: Text;
    begin
        Initialize();
        Value := DataClassification::AccountData;
        Codes := ExpectedOfCodes();
        foreach Code in Codes.Keys() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Code));
            Differences += Difference(Code, Codes.Get(Code), Outcome(Code), 'AccountData', '3');
        end;
        Observer.Observe('differences', Differences);
        Observer.Observe('codes', Format(Codes.Count()));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Number>'));
        Observer.Observe('<Number> in 5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, -5, '<Number>'));
        Observer.Observe('<Number> in -5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Text>'));
        Observer.Observe('<Text> in 5', Outcome('<Text>'));
        foreach Number in NumbersWithoutAFormat() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Number));
            Observer.Observe('number ' + Format(Number), GetLastErrorCode() + '|' + GetLastErrorText());
        end;
        Observer.Observe('numbers 0, 1, 2, 9', Format(Value, 0, 0) + '/' + Format(Value, 0, 1) + '/' + Format(Value, 0, 2) + '/' + Format(Value, 0, 9));
        Observer.Expect('differences', '');
        Observer.Expect('codes', '150');
        Observer.Expect('<Number> in 5', 'invalid');
        Observer.Expect('<Number> in -5', 'invalid');
        Observer.Expect('<Text> in 5', 'invalid');
        Observer.Expect('number 3', 'InvalidStandardFormat|Standard format number 3 does not exist for the type ''DataClassification''.');
        Observer.Expect('number 4', 'InvalidStandardFormat|Standard format number 4 does not exist for the type ''DataClassification''.');
        Observer.Expect('number 5', 'InvalidStandardFormat|Standard format number 5 does not exist for the type ''DataClassification''.');
        Observer.Expect('number 6', 'InvalidStandardFormat|Standard format number 6 does not exist for the type ''DataClassification''.');
        Observer.Expect('number 7', 'InvalidStandardFormat|Standard format number 7 does not exist for the type ''DataClassification''.');
        Observer.Expect('number 8', 'InvalidStandardFormat|Standard format number 8 does not exist for the type ''DataClassification''.');
        Observer.Expect('number 10', 'InvalidStandardFormat|Standard format number 10 does not exist for the type ''DataClassification''.');
        Observer.Expect('number 11', 'InvalidStandardFormat|Standard format number 11 does not exist for the type ''DataClassification''.');
        Observer.Expect('number 100', 'InvalidStandardFormat|Standard format number 100 does not exist for the type ''DataClassification''.');
        Observer.Expect('numbers 0, 1, 2, 9', 'AccountData/AccountData/3/3');
        Observer.Verify();
    end;

    [Test]
    procedure DataClassification_FormatString_Sources()
    var
        Observer: Codeunit "Probe Observer";
        Value: DataClassification;
        Values: array[2] of DataClassification;
        Held: Variant;
        Code: Text;
    begin
        Initialize();
        Value := DataClassification::AccountData;
        Values[2] := DataClassification::AccountData;
        DataClassificationGlobal := DataClassification::AccountData;
        Held := Value;
        foreach Code in CodesOfSources() do begin
            asserterror Error('formatted [%1]', Format(DataClassificationGlobal, 0, Code));
            Observer.Observe('global ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Values[2], 0, Code));
            Observer.Observe('array element ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(DataClassificationResult(), 0, Code));
            Observer.Observe('result ' + Code, Outcome(Code));
            asserterror DataClassificationParameter(Value, Code);
            Observer.Observe('parameter ' + Code, Outcome(Code));
            asserterror DataClassificationVarParameter(Value, Code);
            Observer.Observe('var parameter ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Held, 0, Code));
            Observer.Observe('Variant ' + Code, Outcome(Code));
            asserterror VariantParameter(Value, Code);
            Observer.Observe('Variant parameter ' + Code, Outcome(Code));
            asserterror VariantParameter(DataClassification::AccountData, Code);
            Observer.Observe('Variant of the literal ' + Code, Outcome(Code));
        end;
        asserterror Error('formatted [%1]', Format(Held, 0, 3));
        Observer.Observe('Variant number 3', GetLastErrorText());
        Observer.Expect('global <Number>', 'invalid');
        Observer.Expect('array element <Number>', 'invalid');
        Observer.Expect('result <Number>', 'invalid');
        Observer.Expect('parameter <Number>', 'invalid');
        Observer.Expect('var parameter <Number>', 'invalid');
        Observer.Expect('Variant <Number>', 'invalid');
        Observer.Expect('Variant parameter <Number>', 'invalid');
        Observer.Expect('Variant of the literal <Number>', 'invalid');
        Observer.Expect('global <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('array element <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('result <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('parameter <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('var parameter <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('Variant <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('Variant parameter <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('Variant of the literal <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('Variant number 3', 'Standard format number 3 does not exist for the type ''Variant''.');
        Observer.Verify();
    end;

    [Test]
    procedure TransactionType_FormatString_EveryCode()
    var
        Observer: Codeunit "Probe Observer";
        Value: TransactionType;
        Codes: Dictionary of [Text, Text];
        Code: Text;
        Number: Integer;
        Differences: Text;
    begin
        Initialize();
        Value := TransactionType::Update;
        Codes := ExpectedOfCodes();
        foreach Code in Codes.Keys() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Code));
            Differences += Difference(Code, Codes.Get(Code), Outcome(Code), 'Update', '1');
        end;
        Observer.Observe('differences', Differences);
        Observer.Observe('codes', Format(Codes.Count()));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Number>'));
        Observer.Observe('<Number> in 5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, -5, '<Number>'));
        Observer.Observe('<Number> in -5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Text>'));
        Observer.Observe('<Text> in 5', Outcome('<Text>'));
        foreach Number in NumbersWithoutAFormat() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Number));
            Observer.Observe('number ' + Format(Number), GetLastErrorCode() + '|' + GetLastErrorText());
        end;
        Observer.Observe('numbers 0, 1, 2, 9', Format(Value, 0, 0) + '/' + Format(Value, 0, 1) + '/' + Format(Value, 0, 2) + '/' + Format(Value, 0, 9));
        Observer.Expect('differences', '');
        Observer.Expect('codes', '150');
        Observer.Expect('<Number> in 5', 'invalid');
        Observer.Expect('<Number> in -5', 'invalid');
        Observer.Expect('<Text> in 5', 'invalid');
        Observer.Expect('number 3', 'InvalidStandardFormat|Standard format number 3 does not exist for the type ''TransactionType''.');
        Observer.Expect('number 4', 'InvalidStandardFormat|Standard format number 4 does not exist for the type ''TransactionType''.');
        Observer.Expect('number 5', 'InvalidStandardFormat|Standard format number 5 does not exist for the type ''TransactionType''.');
        Observer.Expect('number 6', 'InvalidStandardFormat|Standard format number 6 does not exist for the type ''TransactionType''.');
        Observer.Expect('number 7', 'InvalidStandardFormat|Standard format number 7 does not exist for the type ''TransactionType''.');
        Observer.Expect('number 8', 'InvalidStandardFormat|Standard format number 8 does not exist for the type ''TransactionType''.');
        Observer.Expect('number 10', 'InvalidStandardFormat|Standard format number 10 does not exist for the type ''TransactionType''.');
        Observer.Expect('number 11', 'InvalidStandardFormat|Standard format number 11 does not exist for the type ''TransactionType''.');
        Observer.Expect('number 100', 'InvalidStandardFormat|Standard format number 100 does not exist for the type ''TransactionType''.');
        Observer.Expect('numbers 0, 1, 2, 9', 'Update/Update/1/1');
        Observer.Verify();
    end;

    [Test]
    procedure TransactionType_FormatString_Sources()
    var
        Observer: Codeunit "Probe Observer";
        Value: TransactionType;
        Values: array[2] of TransactionType;
        Held: Variant;
        Code: Text;
    begin
        Initialize();
        Value := TransactionType::Update;
        Values[2] := TransactionType::Update;
        TransactionTypeGlobal := TransactionType::Update;
        Held := Value;
        foreach Code in CodesOfSources() do begin
            asserterror Error('formatted [%1]', Format(TransactionTypeGlobal, 0, Code));
            Observer.Observe('global ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Values[2], 0, Code));
            Observer.Observe('array element ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(TransactionTypeResult(), 0, Code));
            Observer.Observe('result ' + Code, Outcome(Code));
            asserterror TransactionTypeParameter(Value, Code);
            Observer.Observe('parameter ' + Code, Outcome(Code));
            asserterror TransactionTypeVarParameter(Value, Code);
            Observer.Observe('var parameter ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Held, 0, Code));
            Observer.Observe('Variant ' + Code, Outcome(Code));
            asserterror VariantParameter(Value, Code);
            Observer.Observe('Variant parameter ' + Code, Outcome(Code));
            asserterror VariantParameter(TransactionType::Update, Code);
            Observer.Observe('Variant of the literal ' + Code, Outcome(Code));
        end;
        asserterror Error('formatted [%1]', Format(Held, 0, 3));
        Observer.Observe('Variant number 3', GetLastErrorText());
        Observer.Expect('global <Number>', 'invalid');
        Observer.Expect('array element <Number>', 'invalid');
        Observer.Expect('result <Number>', 'invalid');
        Observer.Expect('parameter <Number>', 'invalid');
        Observer.Expect('var parameter <Number>', 'invalid');
        Observer.Expect('Variant <Number>', 'invalid');
        Observer.Expect('Variant parameter <Number>', 'invalid');
        Observer.Expect('Variant of the literal <Number>', 'invalid');
        Observer.Expect('global <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('array element <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('result <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('parameter <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('var parameter <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('Variant <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('Variant parameter <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('Variant of the literal <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('Variant number 3', 'Standard format number 3 does not exist for the type ''Variant''.');
        Observer.Verify();
    end;

    [Test]
    procedure ReportFormat_FormatString_EveryCode()
    var
        Observer: Codeunit "Probe Observer";
        Value: ReportFormat;
        Codes: Dictionary of [Text, Text];
        Code: Text;
        Number: Integer;
        Differences: Text;
    begin
        Initialize();
        Value := ReportFormat::Pdf;
        Codes := ExpectedOfCodes();
        foreach Code in Codes.Keys() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Code));
            Differences += Difference(Code, Codes.Get(Code), Outcome(Code), 'Pdf', '2');
        end;
        Observer.Observe('differences', Differences);
        Observer.Observe('codes', Format(Codes.Count()));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Number>'));
        Observer.Observe('<Number> in 5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, -5, '<Number>'));
        Observer.Observe('<Number> in -5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Text>'));
        Observer.Observe('<Text> in 5', Outcome('<Text>'));
        foreach Number in NumbersWithoutAFormat() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Number));
            Observer.Observe('number ' + Format(Number), GetLastErrorCode() + '|' + GetLastErrorText());
        end;
        Observer.Observe('numbers 0, 1, 2, 9', Format(Value, 0, 0) + '/' + Format(Value, 0, 1) + '/' + Format(Value, 0, 2) + '/' + Format(Value, 0, 9));
        Observer.Expect('differences', '');
        Observer.Expect('codes', '150');
        Observer.Expect('<Number> in 5', 'invalid');
        Observer.Expect('<Number> in -5', 'invalid');
        Observer.Expect('<Text> in 5', 'invalid');
        Observer.Expect('number 3', 'InvalidStandardFormat|Standard format number 3 does not exist for the type ''ReportFormat''.');
        Observer.Expect('number 4', 'InvalidStandardFormat|Standard format number 4 does not exist for the type ''ReportFormat''.');
        Observer.Expect('number 5', 'InvalidStandardFormat|Standard format number 5 does not exist for the type ''ReportFormat''.');
        Observer.Expect('number 6', 'InvalidStandardFormat|Standard format number 6 does not exist for the type ''ReportFormat''.');
        Observer.Expect('number 7', 'InvalidStandardFormat|Standard format number 7 does not exist for the type ''ReportFormat''.');
        Observer.Expect('number 8', 'InvalidStandardFormat|Standard format number 8 does not exist for the type ''ReportFormat''.');
        Observer.Expect('number 10', 'InvalidStandardFormat|Standard format number 10 does not exist for the type ''ReportFormat''.');
        Observer.Expect('number 11', 'InvalidStandardFormat|Standard format number 11 does not exist for the type ''ReportFormat''.');
        Observer.Expect('number 100', 'InvalidStandardFormat|Standard format number 100 does not exist for the type ''ReportFormat''.');
        Observer.Expect('numbers 0, 1, 2, 9', 'Pdf/Pdf/2/2');
        Observer.Verify();
    end;

    [Test]
    procedure ReportFormat_FormatString_Sources()
    var
        Observer: Codeunit "Probe Observer";
        Value: ReportFormat;
        Values: array[2] of ReportFormat;
        Held: Variant;
        Code: Text;
    begin
        Initialize();
        Value := ReportFormat::Pdf;
        Values[2] := ReportFormat::Pdf;
        ReportFormatGlobal := ReportFormat::Pdf;
        Held := Value;
        foreach Code in CodesOfSources() do begin
            asserterror Error('formatted [%1]', Format(ReportFormatGlobal, 0, Code));
            Observer.Observe('global ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Values[2], 0, Code));
            Observer.Observe('array element ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(ReportFormatResult(), 0, Code));
            Observer.Observe('result ' + Code, Outcome(Code));
            asserterror ReportFormatParameter(Value, Code);
            Observer.Observe('parameter ' + Code, Outcome(Code));
            asserterror ReportFormatVarParameter(Value, Code);
            Observer.Observe('var parameter ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Held, 0, Code));
            Observer.Observe('Variant ' + Code, Outcome(Code));
            asserterror VariantParameter(Value, Code);
            Observer.Observe('Variant parameter ' + Code, Outcome(Code));
            asserterror VariantParameter(ReportFormat::Pdf, Code);
            Observer.Observe('Variant of the literal ' + Code, Outcome(Code));
        end;
        asserterror Error('formatted [%1]', Format(Held, 0, 3));
        Observer.Observe('Variant number 3', GetLastErrorText());
        Observer.Expect('global <Number>', 'invalid');
        Observer.Expect('array element <Number>', 'invalid');
        Observer.Expect('result <Number>', 'invalid');
        Observer.Expect('parameter <Number>', 'invalid');
        Observer.Expect('var parameter <Number>', 'invalid');
        Observer.Expect('Variant <Number>', 'invalid');
        Observer.Expect('Variant parameter <Number>', 'invalid');
        Observer.Expect('Variant of the literal <Number>', 'invalid');
        Observer.Expect('global <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('array element <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('result <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('parameter <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('var parameter <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('Variant <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('Variant parameter <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('Variant of the literal <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('Variant number 3', 'Standard format number 3 does not exist for the type ''Variant''.');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorType_FormatString_EveryCode()
    var
        Observer: Codeunit "Probe Observer";
        Value: ErrorType;
        Codes: Dictionary of [Text, Text];
        Code: Text;
        Number: Integer;
        Differences: Text;
    begin
        Initialize();
        Value := ErrorType::Internal;
        Codes := ExpectedOfCodes();
        foreach Code in Codes.Keys() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Code));
            Differences += Difference(Code, Codes.Get(Code), Outcome(Code), 'Internal', '1');
        end;
        Observer.Observe('differences', Differences);
        Observer.Observe('codes', Format(Codes.Count()));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Number>'));
        Observer.Observe('<Number> in 5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, -5, '<Number>'));
        Observer.Observe('<Number> in -5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Text>'));
        Observer.Observe('<Text> in 5', Outcome('<Text>'));
        foreach Number in NumbersWithoutAFormat() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Number));
            Observer.Observe('number ' + Format(Number), GetLastErrorCode() + '|' + GetLastErrorText());
        end;
        Observer.Observe('numbers 0, 1, 2, 9', Format(Value, 0, 0) + '/' + Format(Value, 0, 1) + '/' + Format(Value, 0, 2) + '/' + Format(Value, 0, 9));
        Observer.Expect('differences', '');
        Observer.Expect('codes', '150');
        Observer.Expect('<Number> in 5', 'invalid');
        Observer.Expect('<Number> in -5', 'invalid');
        Observer.Expect('<Text> in 5', 'invalid');
        Observer.Expect('number 3', 'InvalidStandardFormat|Standard format number 3 does not exist for the type ''ALErrorType''.');
        Observer.Expect('number 4', 'InvalidStandardFormat|Standard format number 4 does not exist for the type ''ALErrorType''.');
        Observer.Expect('number 5', 'InvalidStandardFormat|Standard format number 5 does not exist for the type ''ALErrorType''.');
        Observer.Expect('number 6', 'InvalidStandardFormat|Standard format number 6 does not exist for the type ''ALErrorType''.');
        Observer.Expect('number 7', 'InvalidStandardFormat|Standard format number 7 does not exist for the type ''ALErrorType''.');
        Observer.Expect('number 8', 'InvalidStandardFormat|Standard format number 8 does not exist for the type ''ALErrorType''.');
        Observer.Expect('number 10', 'InvalidStandardFormat|Standard format number 10 does not exist for the type ''ALErrorType''.');
        Observer.Expect('number 11', 'InvalidStandardFormat|Standard format number 11 does not exist for the type ''ALErrorType''.');
        Observer.Expect('number 100', 'InvalidStandardFormat|Standard format number 100 does not exist for the type ''ALErrorType''.');
        Observer.Expect('numbers 0, 1, 2, 9', 'Internal/Internal/1/1');
        Observer.Verify();
    end;

    [Test]
    procedure ErrorType_FormatString_Sources()
    var
        Observer: Codeunit "Probe Observer";
        Value: ErrorType;
        Values: array[2] of ErrorType;
        Code: Text;
    begin
        Initialize();
        Value := ErrorType::Internal;
        Values[2] := ErrorType::Internal;
        ErrorTypeGlobal := ErrorType::Internal;
        foreach Code in CodesOfSources() do begin
            asserterror Error('formatted [%1]', Format(ErrorTypeGlobal, 0, Code));
            Observer.Observe('global ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Values[2], 0, Code));
            Observer.Observe('array element ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(ErrorTypeResult(), 0, Code));
            Observer.Observe('result ' + Code, Outcome(Code));
            asserterror ErrorTypeParameter(Value, Code);
            Observer.Observe('parameter ' + Code, Outcome(Code));
            asserterror ErrorTypeVarParameter(Value, Code);
            Observer.Observe('var parameter ' + Code, Outcome(Code));
        end;
        Observer.Expect('global <Number>', 'invalid');
        Observer.Expect('array element <Number>', 'invalid');
        Observer.Expect('result <Number>', 'invalid');
        Observer.Expect('parameter <Number>', 'invalid');
        Observer.Expect('var parameter <Number>', 'invalid');
        Observer.Expect('global <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('array element <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('result <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('parameter <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('var parameter <Standard Format,2>x', 'formatted [1x]');
        Observer.Verify();
    end;

    [Test]
    procedure DefaultLayout_FormatString_EveryCode()
    var
        Observer: Codeunit "Probe Observer";
        Value: DefaultLayout;
        Codes: Dictionary of [Text, Text];
        Code: Text;
        Number: Integer;
        Differences: Text;
    begin
        Initialize();
        Value := DefaultLayout::Word;
        Codes := ExpectedOfCodes();
        foreach Code in Codes.Keys() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Code));
            Differences += Difference(Code, Codes.Get(Code), Outcome(Code), 'Word', '2');
        end;
        Observer.Observe('differences', Differences);
        Observer.Observe('codes', Format(Codes.Count()));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Number>'));
        Observer.Observe('<Number> in 5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, -5, '<Number>'));
        Observer.Observe('<Number> in -5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Text>'));
        Observer.Observe('<Text> in 5', Outcome('<Text>'));
        foreach Number in NumbersWithoutAFormat() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Number));
            Observer.Observe('number ' + Format(Number), GetLastErrorCode() + '|' + GetLastErrorText());
        end;
        Observer.Observe('numbers 0, 1, 2, 9', Format(Value, 0, 0) + '/' + Format(Value, 0, 1) + '/' + Format(Value, 0, 2) + '/' + Format(Value, 0, 9));
        Observer.Expect('differences', '');
        Observer.Expect('codes', '150');
        Observer.Expect('<Number> in 5', 'invalid');
        Observer.Expect('<Number> in -5', 'invalid');
        Observer.Expect('<Text> in 5', 'invalid');
        Observer.Expect('number 3', 'InvalidStandardFormat|Standard format number 3 does not exist for the type ''DefaultLayout''.');
        Observer.Expect('number 4', 'InvalidStandardFormat|Standard format number 4 does not exist for the type ''DefaultLayout''.');
        Observer.Expect('number 5', 'InvalidStandardFormat|Standard format number 5 does not exist for the type ''DefaultLayout''.');
        Observer.Expect('number 6', 'InvalidStandardFormat|Standard format number 6 does not exist for the type ''DefaultLayout''.');
        Observer.Expect('number 7', 'InvalidStandardFormat|Standard format number 7 does not exist for the type ''DefaultLayout''.');
        Observer.Expect('number 8', 'InvalidStandardFormat|Standard format number 8 does not exist for the type ''DefaultLayout''.');
        Observer.Expect('number 10', 'InvalidStandardFormat|Standard format number 10 does not exist for the type ''DefaultLayout''.');
        Observer.Expect('number 11', 'InvalidStandardFormat|Standard format number 11 does not exist for the type ''DefaultLayout''.');
        Observer.Expect('number 100', 'InvalidStandardFormat|Standard format number 100 does not exist for the type ''DefaultLayout''.');
        Observer.Expect('numbers 0, 1, 2, 9', 'Word/Word/2/2');
        Observer.Verify();
    end;

    [Test]
    procedure DefaultLayout_FormatString_Sources()
    var
        Observer: Codeunit "Probe Observer";
        Value: DefaultLayout;
        Values: array[2] of DefaultLayout;
        Held: Variant;
        Code: Text;
    begin
        Initialize();
        Value := DefaultLayout::Word;
        Values[2] := DefaultLayout::Word;
        DefaultLayoutGlobal := DefaultLayout::Word;
        Held := Value;
        foreach Code in CodesOfSources() do begin
            asserterror Error('formatted [%1]', Format(DefaultLayoutGlobal, 0, Code));
            Observer.Observe('global ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Values[2], 0, Code));
            Observer.Observe('array element ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(DefaultLayoutResult(), 0, Code));
            Observer.Observe('result ' + Code, Outcome(Code));
            asserterror DefaultLayoutParameter(Value, Code);
            Observer.Observe('parameter ' + Code, Outcome(Code));
            asserterror DefaultLayoutVarParameter(Value, Code);
            Observer.Observe('var parameter ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Held, 0, Code));
            Observer.Observe('Variant ' + Code, Outcome(Code));
            asserterror VariantParameter(Value, Code);
            Observer.Observe('Variant parameter ' + Code, Outcome(Code));
            asserterror VariantParameter(DefaultLayout::Word, Code);
            Observer.Observe('Variant of the literal ' + Code, Outcome(Code));
        end;
        asserterror Error('formatted [%1]', Format(Held, 0, 3));
        Observer.Observe('Variant number 3', GetLastErrorText());
        Observer.Expect('global <Number>', 'invalid');
        Observer.Expect('array element <Number>', 'invalid');
        Observer.Expect('result <Number>', 'invalid');
        Observer.Expect('parameter <Number>', 'invalid');
        Observer.Expect('var parameter <Number>', 'invalid');
        Observer.Expect('Variant <Number>', 'invalid');
        Observer.Expect('Variant parameter <Number>', 'invalid');
        Observer.Expect('Variant of the literal <Number>', 'invalid');
        Observer.Expect('global <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('array element <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('result <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('parameter <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('var parameter <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('Variant <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('Variant parameter <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('Variant of the literal <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('Variant number 3', 'Standard format number 3 does not exist for the type ''Variant''.');
        Observer.Verify();
    end;

    [Test]
    procedure TestPermissions_FormatString_EveryCode()
    var
        Observer: Codeunit "Probe Observer";
        Value: TestPermissions;
        Codes: Dictionary of [Text, Text];
        Code: Text;
        Number: Integer;
        Differences: Text;
    begin
        Initialize();
        Value := TestPermissions::Disabled;
        Codes := ExpectedOfCodes();
        foreach Code in Codes.Keys() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Code));
            Differences += Difference(Code, Codes.Get(Code), Outcome(Code), 'Disabled', '3');
        end;
        Observer.Observe('differences', Differences);
        Observer.Observe('codes', Format(Codes.Count()));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Number>'));
        Observer.Observe('<Number> in 5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, -5, '<Number>'));
        Observer.Observe('<Number> in -5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Text>'));
        Observer.Observe('<Text> in 5', Outcome('<Text>'));
        foreach Number in NumbersWithoutAFormat() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Number));
            Observer.Observe('number ' + Format(Number), GetLastErrorCode() + '|' + GetLastErrorText());
        end;
        Observer.Observe('numbers 0, 1, 2, 9', Format(Value, 0, 0) + '/' + Format(Value, 0, 1) + '/' + Format(Value, 0, 2) + '/' + Format(Value, 0, 9));
        Observer.Expect('differences', '');
        Observer.Expect('codes', '150');
        Observer.Expect('<Number> in 5', 'invalid');
        Observer.Expect('<Number> in -5', 'invalid');
        Observer.Expect('<Text> in 5', 'invalid');
        Observer.Expect('number 3', 'InvalidStandardFormat|Standard format number 3 does not exist for the type ''TestPermissions''.');
        Observer.Expect('number 4', 'InvalidStandardFormat|Standard format number 4 does not exist for the type ''TestPermissions''.');
        Observer.Expect('number 5', 'InvalidStandardFormat|Standard format number 5 does not exist for the type ''TestPermissions''.');
        Observer.Expect('number 6', 'InvalidStandardFormat|Standard format number 6 does not exist for the type ''TestPermissions''.');
        Observer.Expect('number 7', 'InvalidStandardFormat|Standard format number 7 does not exist for the type ''TestPermissions''.');
        Observer.Expect('number 8', 'InvalidStandardFormat|Standard format number 8 does not exist for the type ''TestPermissions''.');
        Observer.Expect('number 10', 'InvalidStandardFormat|Standard format number 10 does not exist for the type ''TestPermissions''.');
        Observer.Expect('number 11', 'InvalidStandardFormat|Standard format number 11 does not exist for the type ''TestPermissions''.');
        Observer.Expect('number 100', 'InvalidStandardFormat|Standard format number 100 does not exist for the type ''TestPermissions''.');
        Observer.Expect('numbers 0, 1, 2, 9', 'Disabled/Disabled/3/3');
        Observer.Verify();
    end;

    [Test]
    procedure TestPermissions_FormatString_Sources()
    var
        Observer: Codeunit "Probe Observer";
        Value: TestPermissions;
        Values: array[2] of TestPermissions;
        Held: Variant;
        Code: Text;
    begin
        Initialize();
        Value := TestPermissions::Disabled;
        Values[2] := TestPermissions::Disabled;
        TestPermissionsGlobal := TestPermissions::Disabled;
        Held := Value;
        foreach Code in CodesOfSources() do begin
            asserterror Error('formatted [%1]', Format(TestPermissionsGlobal, 0, Code));
            Observer.Observe('global ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Values[2], 0, Code));
            Observer.Observe('array element ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(TestPermissionsResult(), 0, Code));
            Observer.Observe('result ' + Code, Outcome(Code));
            asserterror TestPermissionsParameter(Value, Code);
            Observer.Observe('parameter ' + Code, Outcome(Code));
            asserterror TestPermissionsVarParameter(Value, Code);
            Observer.Observe('var parameter ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Held, 0, Code));
            Observer.Observe('Variant ' + Code, Outcome(Code));
            asserterror VariantParameter(Value, Code);
            Observer.Observe('Variant parameter ' + Code, Outcome(Code));
            asserterror VariantParameter(TestPermissions::Disabled, Code);
            Observer.Observe('Variant of the literal ' + Code, Outcome(Code));
        end;
        asserterror Error('formatted [%1]', Format(Held, 0, 3));
        Observer.Observe('Variant number 3', GetLastErrorText());
        Observer.Expect('global <Number>', 'invalid');
        Observer.Expect('array element <Number>', 'invalid');
        Observer.Expect('result <Number>', 'invalid');
        Observer.Expect('parameter <Number>', 'invalid');
        Observer.Expect('var parameter <Number>', 'invalid');
        Observer.Expect('Variant <Number>', 'invalid');
        Observer.Expect('Variant parameter <Number>', 'invalid');
        Observer.Expect('Variant of the literal <Number>', 'invalid');
        Observer.Expect('global <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('array element <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('result <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('parameter <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('var parameter <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('Variant <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('Variant parameter <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('Variant of the literal <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('Variant number 3', 'Standard format number 3 does not exist for the type ''Variant''.');
        Observer.Verify();
    end;

    [Test]
    procedure DataScope_FormatString_EveryCode()
    var
        Observer: Codeunit "Probe Observer";
        Value: DataScope;
        Codes: Dictionary of [Text, Text];
        Code: Text;
        Number: Integer;
        Differences: Text;
    begin
        Initialize();
        Value := DataScope::User;
        Codes := ExpectedOfCodes();
        foreach Code in Codes.Keys() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Code));
            Differences += Difference(Code, Codes.Get(Code), Outcome(Code), 'User', '2');
        end;
        Observer.Observe('differences', Differences);
        Observer.Observe('codes', Format(Codes.Count()));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Number>'));
        Observer.Observe('<Number> in 5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, -5, '<Number>'));
        Observer.Observe('<Number> in -5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Text>'));
        Observer.Observe('<Text> in 5', Outcome('<Text>'));
        foreach Number in NumbersWithoutAFormat() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Number));
            Observer.Observe('number ' + Format(Number), GetLastErrorCode() + '|' + GetLastErrorText());
        end;
        Observer.Observe('numbers 0, 1, 2, 9', Format(Value, 0, 0) + '/' + Format(Value, 0, 1) + '/' + Format(Value, 0, 2) + '/' + Format(Value, 0, 9));
        Observer.Expect('differences', '');
        Observer.Expect('codes', '150');
        Observer.Expect('<Number> in 5', 'invalid');
        Observer.Expect('<Number> in -5', 'invalid');
        Observer.Expect('<Text> in 5', 'invalid');
        Observer.Expect('number 3', 'InvalidStandardFormat|Standard format number 3 does not exist for the type ''DataScope''.');
        Observer.Expect('number 4', 'InvalidStandardFormat|Standard format number 4 does not exist for the type ''DataScope''.');
        Observer.Expect('number 5', 'InvalidStandardFormat|Standard format number 5 does not exist for the type ''DataScope''.');
        Observer.Expect('number 6', 'InvalidStandardFormat|Standard format number 6 does not exist for the type ''DataScope''.');
        Observer.Expect('number 7', 'InvalidStandardFormat|Standard format number 7 does not exist for the type ''DataScope''.');
        Observer.Expect('number 8', 'InvalidStandardFormat|Standard format number 8 does not exist for the type ''DataScope''.');
        Observer.Expect('number 10', 'InvalidStandardFormat|Standard format number 10 does not exist for the type ''DataScope''.');
        Observer.Expect('number 11', 'InvalidStandardFormat|Standard format number 11 does not exist for the type ''DataScope''.');
        Observer.Expect('number 100', 'InvalidStandardFormat|Standard format number 100 does not exist for the type ''DataScope''.');
        Observer.Expect('numbers 0, 1, 2, 9', 'User/User/2/2');
        Observer.Verify();
    end;

    [Test]
    procedure DataScope_FormatString_Sources()
    var
        Observer: Codeunit "Probe Observer";
        Value: DataScope;
        Values: array[2] of DataScope;
        Code: Text;
    begin
        Initialize();
        Value := DataScope::User;
        Values[2] := DataScope::User;
        DataScopeGlobal := DataScope::User;
        foreach Code in CodesOfSources() do begin
            asserterror Error('formatted [%1]', Format(DataScopeGlobal, 0, Code));
            Observer.Observe('global ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Values[2], 0, Code));
            Observer.Observe('array element ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(DataScopeResult(), 0, Code));
            Observer.Observe('result ' + Code, Outcome(Code));
            asserterror DataScopeParameter(Value, Code);
            Observer.Observe('parameter ' + Code, Outcome(Code));
            asserterror DataScopeVarParameter(Value, Code);
            Observer.Observe('var parameter ' + Code, Outcome(Code));
        end;
        Observer.Expect('global <Number>', 'invalid');
        Observer.Expect('array element <Number>', 'invalid');
        Observer.Expect('result <Number>', 'invalid');
        Observer.Expect('parameter <Number>', 'invalid');
        Observer.Expect('var parameter <Number>', 'invalid');
        Observer.Expect('global <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('array element <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('result <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('parameter <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('var parameter <Standard Format,2>x', 'formatted [2x]');
        Observer.Verify();
    end;

    [Test]
    procedure ExecutionContext_FormatString_EveryCode()
    var
        Observer: Codeunit "Probe Observer";
        Value: ExecutionContext;
        Codes: Dictionary of [Text, Text];
        Code: Text;
        Number: Integer;
        Differences: Text;
    begin
        Initialize();
        Value := ExecutionContext::Install;
        Codes := ExpectedOfCodes();
        foreach Code in Codes.Keys() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Code));
            Differences += Difference(Code, Codes.Get(Code), Outcome(Code), 'Install', '1');
        end;
        Observer.Observe('differences', Differences);
        Observer.Observe('codes', Format(Codes.Count()));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Number>'));
        Observer.Observe('<Number> in 5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, -5, '<Number>'));
        Observer.Observe('<Number> in -5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Text>'));
        Observer.Observe('<Text> in 5', Outcome('<Text>'));
        foreach Number in NumbersWithoutAFormat() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Number));
            Observer.Observe('number ' + Format(Number), GetLastErrorCode() + '|' + GetLastErrorText());
        end;
        Observer.Observe('numbers 0, 1, 2, 9', Format(Value, 0, 0) + '/' + Format(Value, 0, 1) + '/' + Format(Value, 0, 2) + '/' + Format(Value, 0, 9));
        Observer.Expect('differences', '');
        Observer.Expect('codes', '150');
        Observer.Expect('<Number> in 5', 'invalid');
        Observer.Expect('<Number> in -5', 'invalid');
        Observer.Expect('<Text> in 5', 'invalid');
        Observer.Expect('number 3', 'InvalidStandardFormat|Standard format number 3 does not exist for the type ''ExecutionContext''.');
        Observer.Expect('number 4', 'InvalidStandardFormat|Standard format number 4 does not exist for the type ''ExecutionContext''.');
        Observer.Expect('number 5', 'InvalidStandardFormat|Standard format number 5 does not exist for the type ''ExecutionContext''.');
        Observer.Expect('number 6', 'InvalidStandardFormat|Standard format number 6 does not exist for the type ''ExecutionContext''.');
        Observer.Expect('number 7', 'InvalidStandardFormat|Standard format number 7 does not exist for the type ''ExecutionContext''.');
        Observer.Expect('number 8', 'InvalidStandardFormat|Standard format number 8 does not exist for the type ''ExecutionContext''.');
        Observer.Expect('number 10', 'InvalidStandardFormat|Standard format number 10 does not exist for the type ''ExecutionContext''.');
        Observer.Expect('number 11', 'InvalidStandardFormat|Standard format number 11 does not exist for the type ''ExecutionContext''.');
        Observer.Expect('number 100', 'InvalidStandardFormat|Standard format number 100 does not exist for the type ''ExecutionContext''.');
        Observer.Expect('numbers 0, 1, 2, 9', 'Install/Install/1/1');
        Observer.Verify();
    end;

    [Test]
    procedure ExecutionContext_FormatString_Sources()
    var
        Observer: Codeunit "Probe Observer";
        Value: ExecutionContext;
        Values: array[2] of ExecutionContext;
        Held: Variant;
        Code: Text;
    begin
        Initialize();
        Value := ExecutionContext::Install;
        Values[2] := ExecutionContext::Install;
        ExecutionContextGlobal := ExecutionContext::Install;
        Held := Value;
        foreach Code in CodesOfSources() do begin
            asserterror Error('formatted [%1]', Format(ExecutionContextGlobal, 0, Code));
            Observer.Observe('global ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Values[2], 0, Code));
            Observer.Observe('array element ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(ExecutionContextResult(), 0, Code));
            Observer.Observe('result ' + Code, Outcome(Code));
            asserterror ExecutionContextParameter(Value, Code);
            Observer.Observe('parameter ' + Code, Outcome(Code));
            asserterror ExecutionContextVarParameter(Value, Code);
            Observer.Observe('var parameter ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Held, 0, Code));
            Observer.Observe('Variant ' + Code, Outcome(Code));
            asserterror VariantParameter(Value, Code);
            Observer.Observe('Variant parameter ' + Code, Outcome(Code));
            asserterror VariantParameter(ExecutionContext::Install, Code);
            Observer.Observe('Variant of the literal ' + Code, Outcome(Code));
        end;
        asserterror Error('formatted [%1]', Format(Held, 0, 3));
        Observer.Observe('Variant number 3', GetLastErrorText());
        Observer.Expect('global <Number>', 'invalid');
        Observer.Expect('array element <Number>', 'invalid');
        Observer.Expect('result <Number>', 'invalid');
        Observer.Expect('parameter <Number>', 'invalid');
        Observer.Expect('var parameter <Number>', 'invalid');
        Observer.Expect('Variant <Number>', 'invalid');
        Observer.Expect('Variant parameter <Number>', 'invalid');
        Observer.Expect('Variant of the literal <Number>', 'invalid');
        Observer.Expect('global <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('array element <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('result <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('parameter <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('var parameter <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('Variant <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('Variant parameter <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('Variant of the literal <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('Variant number 3', 'Standard format number 3 does not exist for the type ''Variant''.');
        Observer.Verify();
    end;

    [Test]
    procedure NotificationScope_FormatString_EveryCode()
    var
        Observer: Codeunit "Probe Observer";
        Value: NotificationScope;
        Codes: Dictionary of [Text, Text];
        Code: Text;
        Number: Integer;
        Differences: Text;
    begin
        Initialize();
        Value := NotificationScope::LocalScope;
        Codes := ExpectedOfCodes();
        foreach Code in Codes.Keys() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Code));
            Differences += Difference(Code, Codes.Get(Code), Outcome(Code), 'LocalScope', '0');
        end;
        Observer.Observe('differences', Differences);
        Observer.Observe('codes', Format(Codes.Count()));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Number>'));
        Observer.Observe('<Number> in 5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, -5, '<Number>'));
        Observer.Observe('<Number> in -5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Text>'));
        Observer.Observe('<Text> in 5', Outcome('<Text>'));
        foreach Number in NumbersWithoutAFormat() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Number));
            Observer.Observe('number ' + Format(Number), GetLastErrorCode() + '|' + GetLastErrorText());
        end;
        Observer.Observe('numbers 0, 1, 2, 9', Format(Value, 0, 0) + '/' + Format(Value, 0, 1) + '/' + Format(Value, 0, 2) + '/' + Format(Value, 0, 9));
        Observer.Expect('differences', '');
        Observer.Expect('codes', '150');
        Observer.Expect('<Number> in 5', 'invalid');
        Observer.Expect('<Number> in -5', 'invalid');
        Observer.Expect('<Text> in 5', 'invalid');
        Observer.Expect('number 3', 'InvalidStandardFormat|Standard format number 3 does not exist for the type ''NotificationScope''.');
        Observer.Expect('number 4', 'InvalidStandardFormat|Standard format number 4 does not exist for the type ''NotificationScope''.');
        Observer.Expect('number 5', 'InvalidStandardFormat|Standard format number 5 does not exist for the type ''NotificationScope''.');
        Observer.Expect('number 6', 'InvalidStandardFormat|Standard format number 6 does not exist for the type ''NotificationScope''.');
        Observer.Expect('number 7', 'InvalidStandardFormat|Standard format number 7 does not exist for the type ''NotificationScope''.');
        Observer.Expect('number 8', 'InvalidStandardFormat|Standard format number 8 does not exist for the type ''NotificationScope''.');
        Observer.Expect('number 10', 'InvalidStandardFormat|Standard format number 10 does not exist for the type ''NotificationScope''.');
        Observer.Expect('number 11', 'InvalidStandardFormat|Standard format number 11 does not exist for the type ''NotificationScope''.');
        Observer.Expect('number 100', 'InvalidStandardFormat|Standard format number 100 does not exist for the type ''NotificationScope''.');
        Observer.Expect('numbers 0, 1, 2, 9', 'LocalScope/LocalScope/0/0');
        Observer.Verify();
    end;

    [Test]
    procedure NotificationScope_FormatString_Sources()
    var
        Observer: Codeunit "Probe Observer";
        Value: NotificationScope;
        Values: array[2] of NotificationScope;
        Held: Variant;
        Code: Text;
    begin
        Initialize();
        Value := NotificationScope::LocalScope;
        Values[2] := NotificationScope::LocalScope;
        NotificationScopeGlobal := NotificationScope::LocalScope;
        Held := Value;
        foreach Code in CodesOfSources() do begin
            asserterror Error('formatted [%1]', Format(NotificationScopeGlobal, 0, Code));
            Observer.Observe('global ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Values[2], 0, Code));
            Observer.Observe('array element ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(NotificationScopeResult(), 0, Code));
            Observer.Observe('result ' + Code, Outcome(Code));
            asserterror NotificationScopeParameter(Value, Code);
            Observer.Observe('parameter ' + Code, Outcome(Code));
            asserterror NotificationScopeVarParameter(Value, Code);
            Observer.Observe('var parameter ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Held, 0, Code));
            Observer.Observe('Variant ' + Code, Outcome(Code));
            asserterror VariantParameter(Value, Code);
            Observer.Observe('Variant parameter ' + Code, Outcome(Code));
            asserterror VariantParameter(NotificationScope::LocalScope, Code);
            Observer.Observe('Variant of the literal ' + Code, Outcome(Code));
        end;
        asserterror Error('formatted [%1]', Format(Held, 0, 3));
        Observer.Observe('Variant number 3', GetLastErrorText());
        Observer.Expect('global <Number>', 'invalid');
        Observer.Expect('array element <Number>', 'invalid');
        Observer.Expect('result <Number>', 'invalid');
        Observer.Expect('parameter <Number>', 'invalid');
        Observer.Expect('var parameter <Number>', 'invalid');
        Observer.Expect('Variant <Number>', 'invalid');
        Observer.Expect('Variant parameter <Number>', 'invalid');
        Observer.Expect('Variant of the literal <Number>', 'invalid');
        Observer.Expect('global <Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('array element <Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('result <Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('parameter <Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('var parameter <Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('Variant <Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('Variant parameter <Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('Variant of the literal <Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('Variant number 3', 'Standard format number 3 does not exist for the type ''Variant''.');
        Observer.Verify();
    end;

    [Test]
    procedure FieldClass_FormatString_EveryCode()
    var
        Observer: Codeunit "Probe Observer";
        Value: FieldClass;
        Codes: Dictionary of [Text, Text];
        Code: Text;
        Number: Integer;
        Differences: Text;
    begin
        Initialize();
        Value := FieldClass::FlowField;
        Codes := ExpectedOfCodes();
        foreach Code in Codes.Keys() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Code));
            Differences += Difference(Code, Codes.Get(Code), Outcome(Code), 'FlowField', 'FlowField');
        end;
        Observer.Observe('differences', Differences);
        Observer.Observe('codes', Format(Codes.Count()));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Number>'));
        Observer.Observe('<Number> in 5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, -5, '<Number>'));
        Observer.Observe('<Number> in -5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Text>'));
        Observer.Observe('<Text> in 5', Outcome('<Text>'));
        foreach Number in NumbersWithoutAFormat() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Number));
            Observer.Observe('number ' + Format(Number), GetLastErrorCode() + '|' + GetLastErrorText());
        end;
        Observer.Observe('numbers 0, 1, 2, 9', Format(Value, 0, 0) + '/' + Format(Value, 0, 1) + '/' + Format(Value, 0, 2) + '/' + Format(Value, 0, 9));
        Observer.Expect('differences', '');
        Observer.Expect('codes', '150');
        Observer.Expect('<Number> in 5', 'invalid');
        Observer.Expect('<Number> in -5', 'invalid');
        Observer.Expect('<Text> in 5', 'invalid');
        Observer.Expect('number 3', 'InvalidStandardFormat|Standard format number 3 does not exist for the type ''FieldClass''.');
        Observer.Expect('number 4', 'InvalidStandardFormat|Standard format number 4 does not exist for the type ''FieldClass''.');
        Observer.Expect('number 5', 'InvalidStandardFormat|Standard format number 5 does not exist for the type ''FieldClass''.');
        Observer.Expect('number 6', 'InvalidStandardFormat|Standard format number 6 does not exist for the type ''FieldClass''.');
        Observer.Expect('number 7', 'InvalidStandardFormat|Standard format number 7 does not exist for the type ''FieldClass''.');
        Observer.Expect('number 8', 'InvalidStandardFormat|Standard format number 8 does not exist for the type ''FieldClass''.');
        Observer.Expect('number 10', 'InvalidStandardFormat|Standard format number 10 does not exist for the type ''FieldClass''.');
        Observer.Expect('number 11', 'InvalidStandardFormat|Standard format number 11 does not exist for the type ''FieldClass''.');
        Observer.Expect('number 100', 'InvalidStandardFormat|Standard format number 100 does not exist for the type ''FieldClass''.');
        Observer.Expect('numbers 0, 1, 2, 9', 'FlowField/FlowField/FlowField/FlowField');
        Observer.Verify();
    end;

    [Test]
    procedure FieldClass_FormatString_Sources()
    var
        Observer: Codeunit "Probe Observer";
        Value: FieldClass;
        Values: array[2] of FieldClass;
        Held: Variant;
        Code: Text;
    begin
        Initialize();
        Value := FieldClass::FlowField;
        Values[2] := FieldClass::FlowField;
        FieldClassGlobal := FieldClass::FlowField;
        Held := Value;
        foreach Code in CodesOfSources() do begin
            asserterror Error('formatted [%1]', Format(FieldClassGlobal, 0, Code));
            Observer.Observe('global ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Values[2], 0, Code));
            Observer.Observe('array element ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(FieldClassResult(), 0, Code));
            Observer.Observe('result ' + Code, Outcome(Code));
            asserterror FieldClassParameter(Value, Code);
            Observer.Observe('parameter ' + Code, Outcome(Code));
            asserterror FieldClassVarParameter(Value, Code);
            Observer.Observe('var parameter ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Held, 0, Code));
            Observer.Observe('Variant ' + Code, Outcome(Code));
            asserterror VariantParameter(Value, Code);
            Observer.Observe('Variant parameter ' + Code, Outcome(Code));
            asserterror VariantParameter(FieldClass::FlowField, Code);
            Observer.Observe('Variant of the literal ' + Code, Outcome(Code));
        end;
        asserterror Error('formatted [%1]', Format(Held, 0, 3));
        Observer.Observe('Variant number 3', GetLastErrorText());
        Observer.Expect('global <Number>', 'invalid');
        Observer.Expect('array element <Number>', 'invalid');
        Observer.Expect('result <Number>', 'invalid');
        Observer.Expect('parameter <Number>', 'invalid');
        Observer.Expect('var parameter <Number>', 'invalid');
        Observer.Expect('Variant <Number>', 'invalid');
        Observer.Expect('Variant parameter <Number>', 'invalid');
        Observer.Expect('Variant of the literal <Number>', 'invalid');
        Observer.Expect('global <Standard Format,2>x', 'formatted [FlowFieldx]');
        Observer.Expect('array element <Standard Format,2>x', 'formatted [FlowFieldx]');
        Observer.Expect('result <Standard Format,2>x', 'formatted [FlowFieldx]');
        Observer.Expect('parameter <Standard Format,2>x', 'formatted [FlowFieldx]');
        Observer.Expect('var parameter <Standard Format,2>x', 'formatted [FlowFieldx]');
        Observer.Expect('Variant <Standard Format,2>x', 'formatted [FlowFieldx]');
        Observer.Expect('Variant parameter <Standard Format,2>x', 'formatted [FlowFieldx]');
        Observer.Expect('Variant of the literal <Standard Format,2>x', 'formatted [FlowFieldx]');
        Observer.Expect('Variant number 3', 'Standard format number 3 does not exist for the type ''Variant''.');
        Observer.Verify();
    end;

    [Test]
    procedure SecurityFilter_FormatString_EveryCode()
    var
        Observer: Codeunit "Probe Observer";
        Value: SecurityFilter;
        Codes: Dictionary of [Text, Text];
        Code: Text;
        Number: Integer;
        Differences: Text;
    begin
        Initialize();
        Value := SecurityFilter::Filtered;
        Codes := ExpectedOfCodes();
        foreach Code in Codes.Keys() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Code));
            Differences += Difference(Code, Codes.Get(Code), Outcome(Code), 'Filtered', '1');
        end;
        Observer.Observe('differences', Differences);
        Observer.Observe('codes', Format(Codes.Count()));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Number>'));
        Observer.Observe('<Number> in 5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, -5, '<Number>'));
        Observer.Observe('<Number> in -5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Text>'));
        Observer.Observe('<Text> in 5', Outcome('<Text>'));
        foreach Number in NumbersWithoutAFormat() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Number));
            Observer.Observe('number ' + Format(Number), GetLastErrorCode() + '|' + GetLastErrorText());
        end;
        Observer.Observe('numbers 0, 1, 2, 9', Format(Value, 0, 0) + '/' + Format(Value, 0, 1) + '/' + Format(Value, 0, 2) + '/' + Format(Value, 0, 9));
        Observer.Expect('differences', '');
        Observer.Expect('codes', '150');
        Observer.Expect('<Number> in 5', 'invalid');
        Observer.Expect('<Number> in -5', 'invalid');
        Observer.Expect('<Text> in 5', 'invalid');
        Observer.Expect('number 3', 'InvalidStandardFormat|Standard format number 3 does not exist for the type ''SecurityFiltering''.');
        Observer.Expect('number 4', 'InvalidStandardFormat|Standard format number 4 does not exist for the type ''SecurityFiltering''.');
        Observer.Expect('number 5', 'InvalidStandardFormat|Standard format number 5 does not exist for the type ''SecurityFiltering''.');
        Observer.Expect('number 6', 'InvalidStandardFormat|Standard format number 6 does not exist for the type ''SecurityFiltering''.');
        Observer.Expect('number 7', 'InvalidStandardFormat|Standard format number 7 does not exist for the type ''SecurityFiltering''.');
        Observer.Expect('number 8', 'InvalidStandardFormat|Standard format number 8 does not exist for the type ''SecurityFiltering''.');
        Observer.Expect('number 10', 'InvalidStandardFormat|Standard format number 10 does not exist for the type ''SecurityFiltering''.');
        Observer.Expect('number 11', 'InvalidStandardFormat|Standard format number 11 does not exist for the type ''SecurityFiltering''.');
        Observer.Expect('number 100', 'InvalidStandardFormat|Standard format number 100 does not exist for the type ''SecurityFiltering''.');
        Observer.Expect('numbers 0, 1, 2, 9', 'Filtered/Filtered/1/1');
        Observer.Verify();
    end;

    [Test]
    procedure SecurityFilter_FormatString_Sources()
    var
        Observer: Codeunit "Probe Observer";
        Value: SecurityFilter;
        Values: array[2] of SecurityFilter;
        Held: Variant;
        Code: Text;
    begin
        Initialize();
        Value := SecurityFilter::Filtered;
        Values[2] := SecurityFilter::Filtered;
        SecurityFilterGlobal := SecurityFilter::Filtered;
        Held := Value;
        foreach Code in CodesOfSources() do begin
            asserterror Error('formatted [%1]', Format(SecurityFilterGlobal, 0, Code));
            Observer.Observe('global ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Values[2], 0, Code));
            Observer.Observe('array element ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(SecurityFilterResult(), 0, Code));
            Observer.Observe('result ' + Code, Outcome(Code));
            asserterror SecurityFilterParameter(Value, Code);
            Observer.Observe('parameter ' + Code, Outcome(Code));
            asserterror SecurityFilterVarParameter(Value, Code);
            Observer.Observe('var parameter ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Held, 0, Code));
            Observer.Observe('Variant ' + Code, Outcome(Code));
            asserterror VariantParameter(Value, Code);
            Observer.Observe('Variant parameter ' + Code, Outcome(Code));
            asserterror VariantParameter(SecurityFilter::Filtered, Code);
            Observer.Observe('Variant of the literal ' + Code, Outcome(Code));
        end;
        asserterror Error('formatted [%1]', Format(Held, 0, 3));
        Observer.Observe('Variant number 3', GetLastErrorText());
        Observer.Expect('global <Number>', 'invalid');
        Observer.Expect('array element <Number>', 'invalid');
        Observer.Expect('result <Number>', 'invalid');
        Observer.Expect('parameter <Number>', 'invalid');
        Observer.Expect('var parameter <Number>', 'invalid');
        Observer.Expect('Variant <Number>', 'invalid');
        Observer.Expect('Variant parameter <Number>', 'invalid');
        Observer.Expect('Variant of the literal <Number>', 'invalid');
        Observer.Expect('global <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('array element <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('result <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('parameter <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('var parameter <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('Variant <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('Variant parameter <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('Variant of the literal <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('Variant number 3', 'Standard format number 3 does not exist for the type ''Variant''.');
        Observer.Verify();
    end;

    [Test]
    procedure ClientType_FormatString_EveryCode()
    var
        Observer: Codeunit "Probe Observer";
        Value: ClientType;
        Codes: Dictionary of [Text, Text];
        Code: Text;
        Number: Integer;
        Differences: Text;
    begin
        Initialize();
        Value := ClientType::Web;
        Codes := ExpectedOfCodes();
        foreach Code in Codes.Keys() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Code));
            Differences += Difference(Code, Codes.Get(Code), Outcome(Code), 'Web', '3');
        end;
        Observer.Observe('differences', Differences);
        Observer.Observe('codes', Format(Codes.Count()));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Number>'));
        Observer.Observe('<Number> in 5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, -5, '<Number>'));
        Observer.Observe('<Number> in -5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Text>'));
        Observer.Observe('<Text> in 5', Outcome('<Text>'));
        foreach Number in NumbersWithoutAFormat() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Number));
            Observer.Observe('number ' + Format(Number), GetLastErrorCode() + '|' + GetLastErrorText());
        end;
        Observer.Observe('numbers 0, 1, 2, 9', Format(Value, 0, 0) + '/' + Format(Value, 0, 1) + '/' + Format(Value, 0, 2) + '/' + Format(Value, 0, 9));
        Observer.Expect('differences', '');
        Observer.Expect('codes', '150');
        Observer.Expect('<Number> in 5', 'invalid');
        Observer.Expect('<Number> in -5', 'invalid');
        Observer.Expect('<Text> in 5', 'invalid');
        Observer.Expect('number 3', 'InvalidStandardFormat|Standard format number 3 does not exist for the type ''ClientType''.');
        Observer.Expect('number 4', 'InvalidStandardFormat|Standard format number 4 does not exist for the type ''ClientType''.');
        Observer.Expect('number 5', 'InvalidStandardFormat|Standard format number 5 does not exist for the type ''ClientType''.');
        Observer.Expect('number 6', 'InvalidStandardFormat|Standard format number 6 does not exist for the type ''ClientType''.');
        Observer.Expect('number 7', 'InvalidStandardFormat|Standard format number 7 does not exist for the type ''ClientType''.');
        Observer.Expect('number 8', 'InvalidStandardFormat|Standard format number 8 does not exist for the type ''ClientType''.');
        Observer.Expect('number 10', 'InvalidStandardFormat|Standard format number 10 does not exist for the type ''ClientType''.');
        Observer.Expect('number 11', 'InvalidStandardFormat|Standard format number 11 does not exist for the type ''ClientType''.');
        Observer.Expect('number 100', 'InvalidStandardFormat|Standard format number 100 does not exist for the type ''ClientType''.');
        Observer.Expect('numbers 0, 1, 2, 9', 'Web/Web/3/3');
        Observer.Verify();
    end;

    [Test]
    procedure ClientType_FormatString_Sources()
    var
        Observer: Codeunit "Probe Observer";
        Value: ClientType;
        Values: array[2] of ClientType;
        Held: Variant;
        Code: Text;
    begin
        Initialize();
        Value := ClientType::Web;
        Values[2] := ClientType::Web;
        ClientTypeGlobal := ClientType::Web;
        Held := Value;
        foreach Code in CodesOfSources() do begin
            asserterror Error('formatted [%1]', Format(ClientTypeGlobal, 0, Code));
            Observer.Observe('global ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Values[2], 0, Code));
            Observer.Observe('array element ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(ClientTypeResult(), 0, Code));
            Observer.Observe('result ' + Code, Outcome(Code));
            asserterror ClientTypeParameter(Value, Code);
            Observer.Observe('parameter ' + Code, Outcome(Code));
            asserterror ClientTypeVarParameter(Value, Code);
            Observer.Observe('var parameter ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Held, 0, Code));
            Observer.Observe('Variant ' + Code, Outcome(Code));
            asserterror VariantParameter(Value, Code);
            Observer.Observe('Variant parameter ' + Code, Outcome(Code));
            asserterror VariantParameter(ClientType::Web, Code);
            Observer.Observe('Variant of the literal ' + Code, Outcome(Code));
        end;
        asserterror Error('formatted [%1]', Format(Held, 0, 3));
        Observer.Observe('Variant number 3', GetLastErrorText());
        Observer.Expect('global <Number>', 'invalid');
        Observer.Expect('array element <Number>', 'invalid');
        Observer.Expect('result <Number>', 'invalid');
        Observer.Expect('parameter <Number>', 'invalid');
        Observer.Expect('var parameter <Number>', 'invalid');
        Observer.Expect('Variant <Number>', 'invalid');
        Observer.Expect('Variant parameter <Number>', 'invalid');
        Observer.Expect('Variant of the literal <Number>', 'invalid');
        Observer.Expect('global <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('array element <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('result <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('parameter <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('var parameter <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('Variant <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('Variant parameter <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('Variant of the literal <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('Variant number 3', 'Standard format number 3 does not exist for the type ''Variant''.');
        Observer.Verify();
    end;

    [Test]
    procedure ExecutionMode_FormatString_EveryCode()
    var
        Observer: Codeunit "Probe Observer";
        Value: ExecutionMode;
        Codes: Dictionary of [Text, Text];
        Code: Text;
        Number: Integer;
        Differences: Text;
    begin
        Initialize();
        Value := ExecutionMode::Standard;
        Codes := ExpectedOfCodes();
        foreach Code in Codes.Keys() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Code));
            Differences += Difference(Code, Codes.Get(Code), Outcome(Code), 'Standard', '0');
        end;
        Observer.Observe('differences', Differences);
        Observer.Observe('codes', Format(Codes.Count()));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Number>'));
        Observer.Observe('<Number> in 5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, -5, '<Number>'));
        Observer.Observe('<Number> in -5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Text>'));
        Observer.Observe('<Text> in 5', Outcome('<Text>'));
        foreach Number in NumbersWithoutAFormat() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Number));
            Observer.Observe('number ' + Format(Number), GetLastErrorCode() + '|' + GetLastErrorText());
        end;
        Observer.Observe('numbers 0, 1, 2, 9', Format(Value, 0, 0) + '/' + Format(Value, 0, 1) + '/' + Format(Value, 0, 2) + '/' + Format(Value, 0, 9));
        Observer.Expect('differences', '');
        Observer.Expect('codes', '150');
        Observer.Expect('<Number> in 5', 'invalid');
        Observer.Expect('<Number> in -5', 'invalid');
        Observer.Expect('<Text> in 5', 'invalid');
        Observer.Expect('number 3', 'InvalidStandardFormat|Standard format number 3 does not exist for the type ''ExecutionMode''.');
        Observer.Expect('number 4', 'InvalidStandardFormat|Standard format number 4 does not exist for the type ''ExecutionMode''.');
        Observer.Expect('number 5', 'InvalidStandardFormat|Standard format number 5 does not exist for the type ''ExecutionMode''.');
        Observer.Expect('number 6', 'InvalidStandardFormat|Standard format number 6 does not exist for the type ''ExecutionMode''.');
        Observer.Expect('number 7', 'InvalidStandardFormat|Standard format number 7 does not exist for the type ''ExecutionMode''.');
        Observer.Expect('number 8', 'InvalidStandardFormat|Standard format number 8 does not exist for the type ''ExecutionMode''.');
        Observer.Expect('number 10', 'InvalidStandardFormat|Standard format number 10 does not exist for the type ''ExecutionMode''.');
        Observer.Expect('number 11', 'InvalidStandardFormat|Standard format number 11 does not exist for the type ''ExecutionMode''.');
        Observer.Expect('number 100', 'InvalidStandardFormat|Standard format number 100 does not exist for the type ''ExecutionMode''.');
        Observer.Expect('numbers 0, 1, 2, 9', 'Standard/Standard/0/0');
        Observer.Verify();
    end;

    [Test]
    procedure ExecutionMode_FormatString_Sources()
    var
        Observer: Codeunit "Probe Observer";
        Value: ExecutionMode;
        Values: array[2] of ExecutionMode;
        Held: Variant;
        Code: Text;
    begin
        Initialize();
        Value := ExecutionMode::Standard;
        Values[2] := ExecutionMode::Standard;
        ExecutionModeGlobal := ExecutionMode::Standard;
        Held := Value;
        foreach Code in CodesOfSources() do begin
            asserterror Error('formatted [%1]', Format(ExecutionModeGlobal, 0, Code));
            Observer.Observe('global ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Values[2], 0, Code));
            Observer.Observe('array element ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(ExecutionModeResult(), 0, Code));
            Observer.Observe('result ' + Code, Outcome(Code));
            asserterror ExecutionModeParameter(Value, Code);
            Observer.Observe('parameter ' + Code, Outcome(Code));
            asserterror ExecutionModeVarParameter(Value, Code);
            Observer.Observe('var parameter ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Held, 0, Code));
            Observer.Observe('Variant ' + Code, Outcome(Code));
            asserterror VariantParameter(Value, Code);
            Observer.Observe('Variant parameter ' + Code, Outcome(Code));
            asserterror VariantParameter(ExecutionMode::Standard, Code);
            Observer.Observe('Variant of the literal ' + Code, Outcome(Code));
        end;
        asserterror Error('formatted [%1]', Format(Held, 0, 3));
        Observer.Observe('Variant number 3', GetLastErrorText());
        Observer.Expect('global <Number>', 'invalid');
        Observer.Expect('array element <Number>', 'invalid');
        Observer.Expect('result <Number>', 'invalid');
        Observer.Expect('parameter <Number>', 'invalid');
        Observer.Expect('var parameter <Number>', 'invalid');
        Observer.Expect('Variant <Number>', 'invalid');
        Observer.Expect('Variant parameter <Number>', 'invalid');
        Observer.Expect('Variant of the literal <Number>', 'invalid');
        Observer.Expect('global <Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('array element <Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('result <Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('parameter <Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('var parameter <Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('Variant <Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('Variant parameter <Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('Variant of the literal <Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('Variant number 3', 'Standard format number 3 does not exist for the type ''Variant''.');
        Observer.Verify();
    end;

    [Test]
    procedure TableConnectionType_FormatString_EveryCode()
    var
        Observer: Codeunit "Probe Observer";
        Value: TableConnectionType;
        Codes: Dictionary of [Text, Text];
        Code: Text;
        Number: Integer;
        Differences: Text;
    begin
        Initialize();
        Value := TableConnectionType::CRM;
        Codes := ExpectedOfCodes();
        foreach Code in Codes.Keys() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Code));
            Differences += Difference(Code, Codes.Get(Code), Outcome(Code), 'CRM', '0');
        end;
        Observer.Observe('differences', Differences);
        Observer.Observe('codes', Format(Codes.Count()));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Number>'));
        Observer.Observe('<Number> in 5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, -5, '<Number>'));
        Observer.Observe('<Number> in -5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Text>'));
        Observer.Observe('<Text> in 5', Outcome('<Text>'));
        foreach Number in NumbersWithoutAFormat() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Number));
            Observer.Observe('number ' + Format(Number), GetLastErrorCode() + '|' + GetLastErrorText());
        end;
        Observer.Observe('numbers 0, 1, 2, 9', Format(Value, 0, 0) + '/' + Format(Value, 0, 1) + '/' + Format(Value, 0, 2) + '/' + Format(Value, 0, 9));
        Observer.Expect('differences', '');
        Observer.Expect('codes', '150');
        Observer.Expect('<Number> in 5', 'invalid');
        Observer.Expect('<Number> in -5', 'invalid');
        Observer.Expect('<Text> in 5', 'invalid');
        Observer.Expect('number 3', 'InvalidStandardFormat|Standard format number 3 does not exist for the type ''TableConnectionType''.');
        Observer.Expect('number 4', 'InvalidStandardFormat|Standard format number 4 does not exist for the type ''TableConnectionType''.');
        Observer.Expect('number 5', 'InvalidStandardFormat|Standard format number 5 does not exist for the type ''TableConnectionType''.');
        Observer.Expect('number 6', 'InvalidStandardFormat|Standard format number 6 does not exist for the type ''TableConnectionType''.');
        Observer.Expect('number 7', 'InvalidStandardFormat|Standard format number 7 does not exist for the type ''TableConnectionType''.');
        Observer.Expect('number 8', 'InvalidStandardFormat|Standard format number 8 does not exist for the type ''TableConnectionType''.');
        Observer.Expect('number 10', 'InvalidStandardFormat|Standard format number 10 does not exist for the type ''TableConnectionType''.');
        Observer.Expect('number 11', 'InvalidStandardFormat|Standard format number 11 does not exist for the type ''TableConnectionType''.');
        Observer.Expect('number 100', 'InvalidStandardFormat|Standard format number 100 does not exist for the type ''TableConnectionType''.');
        Observer.Expect('numbers 0, 1, 2, 9', 'CRM/CRM/0/0');
        Observer.Verify();
    end;

    [Test]
    procedure TableConnectionType_FormatString_Sources()
    var
        Observer: Codeunit "Probe Observer";
        Value: TableConnectionType;
        Values: array[2] of TableConnectionType;
        Held: Variant;
        Code: Text;
    begin
        Initialize();
        Value := TableConnectionType::CRM;
        Values[2] := TableConnectionType::CRM;
        TableConnectionTypeGlobal := TableConnectionType::CRM;
        Held := Value;
        foreach Code in CodesOfSources() do begin
            asserterror Error('formatted [%1]', Format(TableConnectionTypeGlobal, 0, Code));
            Observer.Observe('global ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Values[2], 0, Code));
            Observer.Observe('array element ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(TableConnectionTypeResult(), 0, Code));
            Observer.Observe('result ' + Code, Outcome(Code));
            asserterror TableConnectionTypeParameter(Value, Code);
            Observer.Observe('parameter ' + Code, Outcome(Code));
            asserterror TableConnectionTypeVarParameter(Value, Code);
            Observer.Observe('var parameter ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Held, 0, Code));
            Observer.Observe('Variant ' + Code, Outcome(Code));
            asserterror VariantParameter(Value, Code);
            Observer.Observe('Variant parameter ' + Code, Outcome(Code));
            asserterror VariantParameter(TableConnectionType::CRM, Code);
            Observer.Observe('Variant of the literal ' + Code, Outcome(Code));
        end;
        asserterror Error('formatted [%1]', Format(Held, 0, 3));
        Observer.Observe('Variant number 3', GetLastErrorText());
        Observer.Expect('global <Number>', 'invalid');
        Observer.Expect('array element <Number>', 'invalid');
        Observer.Expect('result <Number>', 'invalid');
        Observer.Expect('parameter <Number>', 'invalid');
        Observer.Expect('var parameter <Number>', 'invalid');
        Observer.Expect('Variant <Number>', 'invalid');
        Observer.Expect('Variant parameter <Number>', 'invalid');
        Observer.Expect('Variant of the literal <Number>', 'invalid');
        Observer.Expect('global <Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('array element <Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('result <Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('parameter <Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('var parameter <Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('Variant <Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('Variant parameter <Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('Variant of the literal <Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('Variant number 3', 'Standard format number 3 does not exist for the type ''Variant''.');
        Observer.Verify();
    end;

    [Test]
    procedure FieldType_FormatString_EveryCode()
    var
        Observer: Codeunit "Probe Observer";
        Value: FieldType;
        Codes: Dictionary of [Text, Text];
        Code: Text;
        Number: Integer;
        Differences: Text;
    begin
        Initialize();
        Value := FieldType::Code;
        Codes := ExpectedOfCodes();
        foreach Code in Codes.Keys() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Code));
            Differences += Difference(Code, Codes.Get(Code), Outcome(Code), 'Code', 'Code');
        end;
        Observer.Observe('differences', Differences);
        Observer.Observe('codes', Format(Codes.Count()));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Number>'));
        Observer.Observe('<Number> in 5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, -5, '<Number>'));
        Observer.Observe('<Number> in -5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Text>'));
        Observer.Observe('<Text> in 5', Outcome('<Text>'));
        foreach Number in NumbersWithoutAFormat() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Number));
            Observer.Observe('number ' + Format(Number), GetLastErrorCode() + '|' + GetLastErrorText());
        end;
        Observer.Observe('numbers 0, 1, 2, 9', Format(Value, 0, 0) + '/' + Format(Value, 0, 1) + '/' + Format(Value, 0, 2) + '/' + Format(Value, 0, 9));
        Observer.Expect('differences', '');
        Observer.Expect('codes', '150');
        Observer.Expect('<Number> in 5', 'invalid');
        Observer.Expect('<Number> in -5', 'invalid');
        Observer.Expect('<Text> in 5', 'invalid');
        Observer.Expect('number 3', 'InvalidStandardFormat|Standard format number 3 does not exist for the type ''TypeId''.');
        Observer.Expect('number 4', 'InvalidStandardFormat|Standard format number 4 does not exist for the type ''TypeId''.');
        Observer.Expect('number 5', 'InvalidStandardFormat|Standard format number 5 does not exist for the type ''TypeId''.');
        Observer.Expect('number 6', 'InvalidStandardFormat|Standard format number 6 does not exist for the type ''TypeId''.');
        Observer.Expect('number 7', 'InvalidStandardFormat|Standard format number 7 does not exist for the type ''TypeId''.');
        Observer.Expect('number 8', 'InvalidStandardFormat|Standard format number 8 does not exist for the type ''TypeId''.');
        Observer.Expect('number 10', 'InvalidStandardFormat|Standard format number 10 does not exist for the type ''TypeId''.');
        Observer.Expect('number 11', 'InvalidStandardFormat|Standard format number 11 does not exist for the type ''TypeId''.');
        Observer.Expect('number 100', 'InvalidStandardFormat|Standard format number 100 does not exist for the type ''TypeId''.');
        Observer.Expect('numbers 0, 1, 2, 9', 'Code/Code/Code/Code');
        Observer.Verify();
    end;

    [Test]
    procedure FieldType_FormatString_Sources()
    var
        Observer: Codeunit "Probe Observer";
        Value: FieldType;
        Values: array[2] of FieldType;
        Held: Variant;
        Code: Text;
    begin
        Initialize();
        Value := FieldType::Code;
        Values[2] := FieldType::Code;
        FieldTypeGlobal := FieldType::Code;
        Held := Value;
        foreach Code in CodesOfSources() do begin
            asserterror Error('formatted [%1]', Format(FieldTypeGlobal, 0, Code));
            Observer.Observe('global ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Values[2], 0, Code));
            Observer.Observe('array element ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(FieldTypeResult(), 0, Code));
            Observer.Observe('result ' + Code, Outcome(Code));
            asserterror FieldTypeParameter(Value, Code);
            Observer.Observe('parameter ' + Code, Outcome(Code));
            asserterror FieldTypeVarParameter(Value, Code);
            Observer.Observe('var parameter ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Held, 0, Code));
            Observer.Observe('Variant ' + Code, Outcome(Code));
            asserterror VariantParameter(Value, Code);
            Observer.Observe('Variant parameter ' + Code, Outcome(Code));
            asserterror VariantParameter(FieldType::Code, Code);
            Observer.Observe('Variant of the literal ' + Code, Outcome(Code));
        end;
        asserterror Error('formatted [%1]', Format(Held, 0, 3));
        Observer.Observe('Variant number 3', GetLastErrorText());
        Observer.Expect('global <Number>', 'invalid');
        Observer.Expect('array element <Number>', 'invalid');
        Observer.Expect('result <Number>', 'invalid');
        Observer.Expect('parameter <Number>', 'invalid');
        Observer.Expect('var parameter <Number>', 'invalid');
        Observer.Expect('Variant <Number>', 'invalid');
        Observer.Expect('Variant parameter <Number>', 'invalid');
        Observer.Expect('Variant of the literal <Number>', 'invalid');
        Observer.Expect('global <Standard Format,2>x', 'formatted [Codex]');
        Observer.Expect('array element <Standard Format,2>x', 'formatted [Codex]');
        Observer.Expect('result <Standard Format,2>x', 'formatted [Codex]');
        Observer.Expect('parameter <Standard Format,2>x', 'formatted [Codex]');
        Observer.Expect('var parameter <Standard Format,2>x', 'formatted [Codex]');
        Observer.Expect('Variant <Standard Format,2>x', 'formatted [Codex]');
        Observer.Expect('Variant parameter <Standard Format,2>x', 'formatted [Codex]');
        Observer.Expect('Variant of the literal <Standard Format,2>x', 'formatted [Codex]');
        Observer.Expect('Variant number 3', 'Standard format number 3 does not exist for the type ''Variant''.');
        Observer.Verify();
    end;

    [Test]
    procedure IsolationLevel_FormatString_EveryCode()
    var
        Observer: Codeunit "Probe Observer";
        Value: IsolationLevel;
        Codes: Dictionary of [Text, Text];
        Code: Text;
        Number: Integer;
        Differences: Text;
    begin
        Initialize();
        Value := IsolationLevel::UpdLock;
        Codes := ExpectedOfCodes();
        foreach Code in Codes.Keys() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Code));
            Differences += Difference(Code, Codes.Get(Code), Outcome(Code), 'UpdLock', 'UpdLock');
        end;
        Observer.Observe('differences', Differences);
        Observer.Observe('codes', Format(Codes.Count()));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Number>'));
        Observer.Observe('<Number> in 5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, -5, '<Number>'));
        Observer.Observe('<Number> in -5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Text>'));
        Observer.Observe('<Text> in 5', Outcome('<Text>'));
        foreach Number in NumbersWithoutAFormat() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Number));
            Observer.Observe('number ' + Format(Number), GetLastErrorCode() + '|' + GetLastErrorText());
        end;
        Observer.Observe('numbers 0, 1, 2, 9', Format(Value, 0, 0) + '/' + Format(Value, 0, 1) + '/' + Format(Value, 0, 2) + '/' + Format(Value, 0, 9));
        Observer.Expect('differences', '');
        Observer.Expect('codes', '150');
        Observer.Expect('<Number> in 5', 'invalid');
        Observer.Expect('<Number> in -5', 'invalid');
        Observer.Expect('<Text> in 5', 'invalid');
        Observer.Expect('number 3', 'InvalidStandardFormat|Standard format number 3 does not exist for the type ''IsolationLevel''.');
        Observer.Expect('number 4', 'InvalidStandardFormat|Standard format number 4 does not exist for the type ''IsolationLevel''.');
        Observer.Expect('number 5', 'InvalidStandardFormat|Standard format number 5 does not exist for the type ''IsolationLevel''.');
        Observer.Expect('number 6', 'InvalidStandardFormat|Standard format number 6 does not exist for the type ''IsolationLevel''.');
        Observer.Expect('number 7', 'InvalidStandardFormat|Standard format number 7 does not exist for the type ''IsolationLevel''.');
        Observer.Expect('number 8', 'InvalidStandardFormat|Standard format number 8 does not exist for the type ''IsolationLevel''.');
        Observer.Expect('number 10', 'InvalidStandardFormat|Standard format number 10 does not exist for the type ''IsolationLevel''.');
        Observer.Expect('number 11', 'InvalidStandardFormat|Standard format number 11 does not exist for the type ''IsolationLevel''.');
        Observer.Expect('number 100', 'InvalidStandardFormat|Standard format number 100 does not exist for the type ''IsolationLevel''.');
        Observer.Expect('numbers 0, 1, 2, 9', 'UpdLock/UpdLock/UpdLock/UpdLock');
        Observer.Verify();
    end;

    [Test]
    procedure IsolationLevel_FormatString_Sources()
    var
        Observer: Codeunit "Probe Observer";
        Value: IsolationLevel;
        Values: array[2] of IsolationLevel;
        Code: Text;
    begin
        Initialize();
        Value := IsolationLevel::UpdLock;
        Values[2] := IsolationLevel::UpdLock;
        IsolationLevelGlobal := IsolationLevel::UpdLock;
        foreach Code in CodesOfSources() do begin
            asserterror Error('formatted [%1]', Format(IsolationLevelGlobal, 0, Code));
            Observer.Observe('global ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Values[2], 0, Code));
            Observer.Observe('array element ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(IsolationLevelResult(), 0, Code));
            Observer.Observe('result ' + Code, Outcome(Code));
            asserterror IsolationLevelParameter(Value, Code);
            Observer.Observe('parameter ' + Code, Outcome(Code));
            asserterror IsolationLevelVarParameter(Value, Code);
            Observer.Observe('var parameter ' + Code, Outcome(Code));
        end;
        Observer.Expect('global <Number>', 'invalid');
        Observer.Expect('array element <Number>', 'invalid');
        Observer.Expect('result <Number>', 'invalid');
        Observer.Expect('parameter <Number>', 'invalid');
        Observer.Expect('var parameter <Number>', 'invalid');
        Observer.Expect('global <Standard Format,2>x', 'formatted [UpdLockx]');
        Observer.Expect('array element <Standard Format,2>x', 'formatted [UpdLockx]');
        Observer.Expect('result <Standard Format,2>x', 'formatted [UpdLockx]');
        Observer.Expect('parameter <Standard Format,2>x', 'formatted [UpdLockx]');
        Observer.Expect('var parameter <Standard Format,2>x', 'formatted [UpdLockx]');
        Observer.Verify();
    end;

    [Test]
    procedure TextEncoding_FormatString_EveryCode()
    var
        Observer: Codeunit "Probe Observer";
        Value: TextEncoding;
        Codes: Dictionary of [Text, Text];
        Code: Text;
        Number: Integer;
        Differences: Text;
    begin
        Initialize();
        Value := TextEncoding::UTF8;
        Codes := ExpectedOfCodes();
        foreach Code in Codes.Keys() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Code));
            Differences += Difference(Code, Codes.Get(Code), Outcome(Code), 'UTF8', '1');
        end;
        Observer.Observe('differences', Differences);
        Observer.Observe('codes', Format(Codes.Count()));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Number>'));
        Observer.Observe('<Number> in 5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, -5, '<Number>'));
        Observer.Observe('<Number> in -5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Text>'));
        Observer.Observe('<Text> in 5', Outcome('<Text>'));
        foreach Number in NumbersWithoutAFormat() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Number));
            Observer.Observe('number ' + Format(Number), GetLastErrorCode() + '|' + GetLastErrorText());
        end;
        Observer.Observe('numbers 0, 1, 2, 9', Format(Value, 0, 0) + '/' + Format(Value, 0, 1) + '/' + Format(Value, 0, 2) + '/' + Format(Value, 0, 9));
        Observer.Expect('differences', '');
        Observer.Expect('codes', '150');
        Observer.Expect('<Number> in 5', 'invalid');
        Observer.Expect('<Number> in -5', 'invalid');
        Observer.Expect('<Text> in 5', 'invalid');
        Observer.Expect('number 3', 'InvalidStandardFormat|Standard format number 3 does not exist for the type ''TextEncoding''.');
        Observer.Expect('number 4', 'InvalidStandardFormat|Standard format number 4 does not exist for the type ''TextEncoding''.');
        Observer.Expect('number 5', 'InvalidStandardFormat|Standard format number 5 does not exist for the type ''TextEncoding''.');
        Observer.Expect('number 6', 'InvalidStandardFormat|Standard format number 6 does not exist for the type ''TextEncoding''.');
        Observer.Expect('number 7', 'InvalidStandardFormat|Standard format number 7 does not exist for the type ''TextEncoding''.');
        Observer.Expect('number 8', 'InvalidStandardFormat|Standard format number 8 does not exist for the type ''TextEncoding''.');
        Observer.Expect('number 10', 'InvalidStandardFormat|Standard format number 10 does not exist for the type ''TextEncoding''.');
        Observer.Expect('number 11', 'InvalidStandardFormat|Standard format number 11 does not exist for the type ''TextEncoding''.');
        Observer.Expect('number 100', 'InvalidStandardFormat|Standard format number 100 does not exist for the type ''TextEncoding''.');
        Observer.Expect('numbers 0, 1, 2, 9', 'UTF8/UTF8/1/1');
        Observer.Verify();
    end;

    [Test]
    procedure TextEncoding_FormatString_Sources()
    var
        Observer: Codeunit "Probe Observer";
        Value: TextEncoding;
        Values: array[2] of TextEncoding;
        Held: Variant;
        Code: Text;
    begin
        Initialize();
        Value := TextEncoding::UTF8;
        Values[2] := TextEncoding::UTF8;
        TextEncodingGlobal := TextEncoding::UTF8;
        Held := Value;
        foreach Code in CodesOfSources() do begin
            asserterror Error('formatted [%1]', Format(TextEncodingGlobal, 0, Code));
            Observer.Observe('global ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Values[2], 0, Code));
            Observer.Observe('array element ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(TextEncodingResult(), 0, Code));
            Observer.Observe('result ' + Code, Outcome(Code));
            asserterror TextEncodingParameter(Value, Code);
            Observer.Observe('parameter ' + Code, Outcome(Code));
            asserterror TextEncodingVarParameter(Value, Code);
            Observer.Observe('var parameter ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Held, 0, Code));
            Observer.Observe('Variant ' + Code, Outcome(Code));
            asserterror VariantParameter(Value, Code);
            Observer.Observe('Variant parameter ' + Code, Outcome(Code));
            asserterror VariantParameter(TextEncoding::UTF8, Code);
            Observer.Observe('Variant of the literal ' + Code, Outcome(Code));
        end;
        asserterror Error('formatted [%1]', Format(Held, 0, 3));
        Observer.Observe('Variant number 3', GetLastErrorText());
        Observer.Expect('global <Number>', 'invalid');
        Observer.Expect('array element <Number>', 'invalid');
        Observer.Expect('result <Number>', 'invalid');
        Observer.Expect('parameter <Number>', 'invalid');
        Observer.Expect('var parameter <Number>', 'invalid');
        Observer.Expect('Variant <Number>', 'invalid');
        Observer.Expect('Variant parameter <Number>', 'invalid');
        Observer.Expect('Variant of the literal <Number>', 'invalid');
        Observer.Expect('global <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('array element <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('result <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('parameter <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('var parameter <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('Variant <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('Variant parameter <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('Variant of the literal <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('Variant number 3', 'Standard format number 3 does not exist for the type ''Variant''.');
        Observer.Verify();
    end;

    [Test]
    procedure AuditCategory_FormatString_EveryCode()
    var
        Observer: Codeunit "Probe Observer";
        Value: AuditCategory;
        Codes: Dictionary of [Text, Text];
        Code: Text;
        Number: Integer;
        Differences: Text;
    begin
        Initialize();
        Value := AuditCategory::Other;
        Codes := ExpectedOfCodes();
        foreach Code in Codes.Keys() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Code));
            Differences += Difference(Code, Codes.Get(Code), Outcome(Code), 'Other', '0');
        end;
        Observer.Observe('differences', Differences);
        Observer.Observe('codes', Format(Codes.Count()));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Number>'));
        Observer.Observe('<Number> in 5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, -5, '<Number>'));
        Observer.Observe('<Number> in -5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Text>'));
        Observer.Observe('<Text> in 5', Outcome('<Text>'));
        foreach Number in NumbersWithoutAFormat() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Number));
            Observer.Observe('number ' + Format(Number), GetLastErrorCode() + '|' + GetLastErrorText());
        end;
        Observer.Observe('numbers 0, 1, 2, 9', Format(Value, 0, 0) + '/' + Format(Value, 0, 1) + '/' + Format(Value, 0, 2) + '/' + Format(Value, 0, 9));
        Observer.Expect('differences', '');
        Observer.Expect('codes', '150');
        Observer.Expect('<Number> in 5', 'invalid');
        Observer.Expect('<Number> in -5', 'invalid');
        Observer.Expect('<Text> in 5', 'invalid');
        Observer.Expect('number 3', 'InvalidStandardFormat|Standard format number 3 does not exist for the type ''AuditCategory''.');
        Observer.Expect('number 4', 'InvalidStandardFormat|Standard format number 4 does not exist for the type ''AuditCategory''.');
        Observer.Expect('number 5', 'InvalidStandardFormat|Standard format number 5 does not exist for the type ''AuditCategory''.');
        Observer.Expect('number 6', 'InvalidStandardFormat|Standard format number 6 does not exist for the type ''AuditCategory''.');
        Observer.Expect('number 7', 'InvalidStandardFormat|Standard format number 7 does not exist for the type ''AuditCategory''.');
        Observer.Expect('number 8', 'InvalidStandardFormat|Standard format number 8 does not exist for the type ''AuditCategory''.');
        Observer.Expect('number 10', 'InvalidStandardFormat|Standard format number 10 does not exist for the type ''AuditCategory''.');
        Observer.Expect('number 11', 'InvalidStandardFormat|Standard format number 11 does not exist for the type ''AuditCategory''.');
        Observer.Expect('number 100', 'InvalidStandardFormat|Standard format number 100 does not exist for the type ''AuditCategory''.');
        Observer.Expect('numbers 0, 1, 2, 9', 'Other/Other/0/0');
        Observer.Verify();
    end;

    [Test]
    procedure AuditCategory_FormatString_Sources()
    var
        Observer: Codeunit "Probe Observer";
        Value: AuditCategory;
        Values: array[2] of AuditCategory;
        Held: Variant;
        Code: Text;
    begin
        Initialize();
        Value := AuditCategory::Other;
        Values[2] := AuditCategory::Other;
        AuditCategoryGlobal := AuditCategory::Other;
        Held := Value;
        foreach Code in CodesOfSources() do begin
            asserterror Error('formatted [%1]', Format(AuditCategoryGlobal, 0, Code));
            Observer.Observe('global ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Values[2], 0, Code));
            Observer.Observe('array element ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(AuditCategoryResult(), 0, Code));
            Observer.Observe('result ' + Code, Outcome(Code));
            asserterror AuditCategoryParameter(Value, Code);
            Observer.Observe('parameter ' + Code, Outcome(Code));
            asserterror AuditCategoryVarParameter(Value, Code);
            Observer.Observe('var parameter ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Held, 0, Code));
            Observer.Observe('Variant ' + Code, Outcome(Code));
            asserterror VariantParameter(Value, Code);
            Observer.Observe('Variant parameter ' + Code, Outcome(Code));
            asserterror VariantParameter(AuditCategory::Other, Code);
            Observer.Observe('Variant of the literal ' + Code, Outcome(Code));
        end;
        asserterror Error('formatted [%1]', Format(Held, 0, 3));
        Observer.Observe('Variant number 3', GetLastErrorText());
        Observer.Expect('global <Number>', 'invalid');
        Observer.Expect('array element <Number>', 'invalid');
        Observer.Expect('result <Number>', 'invalid');
        Observer.Expect('parameter <Number>', 'invalid');
        Observer.Expect('var parameter <Number>', 'invalid');
        Observer.Expect('Variant <Number>', 'invalid');
        Observer.Expect('Variant parameter <Number>', 'invalid');
        Observer.Expect('Variant of the literal <Number>', 'invalid');
        Observer.Expect('global <Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('array element <Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('result <Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('parameter <Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('var parameter <Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('Variant <Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('Variant parameter <Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('Variant of the literal <Standard Format,2>x', 'formatted [0x]');
        Observer.Expect('Variant number 3', 'Standard format number 3 does not exist for the type ''Variant''.');
        Observer.Verify();
    end;

    [Test]
    procedure SecurityOperationResult_FormatString_EveryCode()
    var
        Observer: Codeunit "Probe Observer";
        Value: SecurityOperationResult;
        Codes: Dictionary of [Text, Text];
        Code: Text;
        Number: Integer;
        Differences: Text;
    begin
        Initialize();
        Value := SecurityOperationResult::Success;
        Codes := ExpectedOfCodes();
        foreach Code in Codes.Keys() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Code));
            Differences += Difference(Code, Codes.Get(Code), Outcome(Code), 'Success', '1');
        end;
        Observer.Observe('differences', Differences);
        Observer.Observe('codes', Format(Codes.Count()));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Number>'));
        Observer.Observe('<Number> in 5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, -5, '<Number>'));
        Observer.Observe('<Number> in -5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Text>'));
        Observer.Observe('<Text> in 5', Outcome('<Text>'));
        foreach Number in NumbersWithoutAFormat() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Number));
            Observer.Observe('number ' + Format(Number), GetLastErrorCode() + '|' + GetLastErrorText());
        end;
        Observer.Observe('numbers 0, 1, 2, 9', Format(Value, 0, 0) + '/' + Format(Value, 0, 1) + '/' + Format(Value, 0, 2) + '/' + Format(Value, 0, 9));
        Observer.Expect('differences', '');
        Observer.Expect('codes', '150');
        Observer.Expect('<Number> in 5', 'invalid');
        Observer.Expect('<Number> in -5', 'invalid');
        Observer.Expect('<Text> in 5', 'invalid');
        Observer.Expect('number 3', 'InvalidStandardFormat|Standard format number 3 does not exist for the type ''SecurityOperationResult''.');
        Observer.Expect('number 4', 'InvalidStandardFormat|Standard format number 4 does not exist for the type ''SecurityOperationResult''.');
        Observer.Expect('number 5', 'InvalidStandardFormat|Standard format number 5 does not exist for the type ''SecurityOperationResult''.');
        Observer.Expect('number 6', 'InvalidStandardFormat|Standard format number 6 does not exist for the type ''SecurityOperationResult''.');
        Observer.Expect('number 7', 'InvalidStandardFormat|Standard format number 7 does not exist for the type ''SecurityOperationResult''.');
        Observer.Expect('number 8', 'InvalidStandardFormat|Standard format number 8 does not exist for the type ''SecurityOperationResult''.');
        Observer.Expect('number 10', 'InvalidStandardFormat|Standard format number 10 does not exist for the type ''SecurityOperationResult''.');
        Observer.Expect('number 11', 'InvalidStandardFormat|Standard format number 11 does not exist for the type ''SecurityOperationResult''.');
        Observer.Expect('number 100', 'InvalidStandardFormat|Standard format number 100 does not exist for the type ''SecurityOperationResult''.');
        Observer.Expect('numbers 0, 1, 2, 9', 'Success/Success/1/1');
        Observer.Verify();
    end;

    [Test]
    procedure SecurityOperationResult_FormatString_Sources()
    var
        Observer: Codeunit "Probe Observer";
        Value: SecurityOperationResult;
        Values: array[2] of SecurityOperationResult;
        Held: Variant;
        Code: Text;
    begin
        Initialize();
        Value := SecurityOperationResult::Success;
        Values[2] := SecurityOperationResult::Success;
        SecurityOperationResultGlobal := SecurityOperationResult::Success;
        Held := Value;
        foreach Code in CodesOfSources() do begin
            asserterror Error('formatted [%1]', Format(SecurityOperationResultGlobal, 0, Code));
            Observer.Observe('global ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Values[2], 0, Code));
            Observer.Observe('array element ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(SecurityOperationResultResult(), 0, Code));
            Observer.Observe('result ' + Code, Outcome(Code));
            asserterror SecurityOperationResultParameter(Value, Code);
            Observer.Observe('parameter ' + Code, Outcome(Code));
            asserterror SecurityOperationResultVarParameter(Value, Code);
            Observer.Observe('var parameter ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Held, 0, Code));
            Observer.Observe('Variant ' + Code, Outcome(Code));
            asserterror VariantParameter(Value, Code);
            Observer.Observe('Variant parameter ' + Code, Outcome(Code));
            asserterror VariantParameter(SecurityOperationResult::Success, Code);
            Observer.Observe('Variant of the literal ' + Code, Outcome(Code));
        end;
        asserterror Error('formatted [%1]', Format(Held, 0, 3));
        Observer.Observe('Variant number 3', GetLastErrorText());
        Observer.Expect('global <Number>', 'invalid');
        Observer.Expect('array element <Number>', 'invalid');
        Observer.Expect('result <Number>', 'invalid');
        Observer.Expect('parameter <Number>', 'invalid');
        Observer.Expect('var parameter <Number>', 'invalid');
        Observer.Expect('Variant <Number>', 'invalid');
        Observer.Expect('Variant parameter <Number>', 'invalid');
        Observer.Expect('Variant of the literal <Number>', 'invalid');
        Observer.Expect('global <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('array element <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('result <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('parameter <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('var parameter <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('Variant <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('Variant parameter <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('Variant of the literal <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('Variant number 3', 'Standard format number 3 does not exist for the type ''Variant''.');
        Observer.Verify();
    end;

    [Test]
    procedure PromptMode_FormatString_EveryCode()
    var
        Observer: Codeunit "Probe Observer";
        Value: PromptMode;
        Codes: Dictionary of [Text, Text];
        Code: Text;
        Number: Integer;
        Differences: Text;
    begin
        Initialize();
        Value := PromptMode::Content;
        Codes := ExpectedOfCodes();
        foreach Code in Codes.Keys() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Code));
            Differences += Difference(Code, Codes.Get(Code), Outcome(Code), 'Content', '3');
        end;
        Observer.Observe('differences', Differences);
        Observer.Observe('codes', Format(Codes.Count()));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Number>'));
        Observer.Observe('<Number> in 5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, -5, '<Number>'));
        Observer.Observe('<Number> in -5', Outcome('<Number>'));
        asserterror Error('formatted [%1]', Format(Value, 5, '<Text>'));
        Observer.Observe('<Text> in 5', Outcome('<Text>'));
        foreach Number in NumbersWithoutAFormat() do begin
            asserterror Error('formatted [%1]', Format(Value, 0, Number));
            Observer.Observe('number ' + Format(Number), GetLastErrorCode() + '|' + GetLastErrorText());
        end;
        Observer.Observe('numbers 0, 1, 2, 9', Format(Value, 0, 0) + '/' + Format(Value, 0, 1) + '/' + Format(Value, 0, 2) + '/' + Format(Value, 0, 9));
        Observer.Expect('differences', '');
        Observer.Expect('codes', '150');
        Observer.Expect('<Number> in 5', 'invalid');
        Observer.Expect('<Number> in -5', 'invalid');
        Observer.Expect('<Text> in 5', 'invalid');
        Observer.Expect('number 3', 'InvalidStandardFormat|Standard format number 3 does not exist for the type ''PromptMode''.');
        Observer.Expect('number 4', 'InvalidStandardFormat|Standard format number 4 does not exist for the type ''PromptMode''.');
        Observer.Expect('number 5', 'InvalidStandardFormat|Standard format number 5 does not exist for the type ''PromptMode''.');
        Observer.Expect('number 6', 'InvalidStandardFormat|Standard format number 6 does not exist for the type ''PromptMode''.');
        Observer.Expect('number 7', 'InvalidStandardFormat|Standard format number 7 does not exist for the type ''PromptMode''.');
        Observer.Expect('number 8', 'InvalidStandardFormat|Standard format number 8 does not exist for the type ''PromptMode''.');
        Observer.Expect('number 10', 'InvalidStandardFormat|Standard format number 10 does not exist for the type ''PromptMode''.');
        Observer.Expect('number 11', 'InvalidStandardFormat|Standard format number 11 does not exist for the type ''PromptMode''.');
        Observer.Expect('number 100', 'InvalidStandardFormat|Standard format number 100 does not exist for the type ''PromptMode''.');
        Observer.Expect('numbers 0, 1, 2, 9', 'Content/Content/3/3');
        Observer.Verify();
    end;

    [Test]
    procedure PromptMode_FormatString_Sources()
    var
        Observer: Codeunit "Probe Observer";
        Value: PromptMode;
        Held: Variant;
        Code: Text;
    begin
        Initialize();
        Value := PromptMode::Content;
        PromptModeGlobal := PromptMode::Content;
        Held := Value;
        foreach Code in CodesOfSources() do begin
            asserterror Error('formatted [%1]', Format(PromptModeGlobal, 0, Code));
            Observer.Observe('global ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(PromptModeResult(), 0, Code));
            Observer.Observe('result ' + Code, Outcome(Code));
            asserterror PromptModeParameter(Value, Code);
            Observer.Observe('parameter ' + Code, Outcome(Code));
            asserterror PromptModeVarParameter(Value, Code);
            Observer.Observe('var parameter ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Held, 0, Code));
            Observer.Observe('Variant ' + Code, Outcome(Code));
            asserterror VariantParameter(Value, Code);
            Observer.Observe('Variant parameter ' + Code, Outcome(Code));
            asserterror VariantParameter(PromptMode::Content, Code);
            Observer.Observe('Variant of the literal ' + Code, Outcome(Code));
        end;
        asserterror Error('formatted [%1]', Format(Held, 0, 3));
        Observer.Observe('Variant number 3', GetLastErrorText());
        Observer.Expect('global <Number>', 'invalid');
        Observer.Expect('result <Number>', 'invalid');
        Observer.Expect('parameter <Number>', 'invalid');
        Observer.Expect('var parameter <Number>', 'invalid');
        Observer.Expect('Variant <Number>', 'invalid');
        Observer.Expect('Variant parameter <Number>', 'invalid');
        Observer.Expect('Variant of the literal <Number>', 'invalid');
        Observer.Expect('global <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('result <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('parameter <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('var parameter <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('Variant <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('Variant parameter <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('Variant of the literal <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('Variant number 3', 'Standard format number 3 does not exist for the type ''Variant''.');
        Observer.Verify();
    end;

    [Test]
    procedure AllTypes_FormatString_ErrorsInOtherLanguages()
    var
        Observer: Codeunit "Probe Observer";
        Language: Integer;
    begin
        Initialize();
        foreach Language in OtherLanguages() do begin
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(ObjectType::Page, 0, '<Text>'));
            InLanguage(Observer, Language, 'ObjectType', '<Text>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(ObjectType::Page, 0, '<Standard Format,3>'));
            InLanguage(Observer, Language, 'ObjectType', '<Standard Format,3>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(ObjectType::Page, 0, 3));
            InLanguage(Observer, Language, 'ObjectType', '3');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(Verbosity::Error, 0, '<Text>'));
            InLanguage(Observer, Language, 'Verbosity', '<Text>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(Verbosity::Error, 0, '<Standard Format,3>'));
            InLanguage(Observer, Language, 'Verbosity', '<Standard Format,3>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(Verbosity::Error, 0, 3));
            InLanguage(Observer, Language, 'Verbosity', '3');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(TelemetryScope::All, 0, '<Text>'));
            InLanguage(Observer, Language, 'TelemetryScope', '<Text>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(TelemetryScope::All, 0, '<Standard Format,3>'));
            InLanguage(Observer, Language, 'TelemetryScope', '<Standard Format,3>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(TelemetryScope::All, 0, 3));
            InLanguage(Observer, Language, 'TelemetryScope', '3');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(DataClassification::AccountData, 0, '<Text>'));
            InLanguage(Observer, Language, 'DataClassification', '<Text>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(DataClassification::AccountData, 0, '<Standard Format,3>'));
            InLanguage(Observer, Language, 'DataClassification', '<Standard Format,3>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(DataClassification::AccountData, 0, 3));
            InLanguage(Observer, Language, 'DataClassification', '3');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(TransactionType::Update, 0, '<Text>'));
            InLanguage(Observer, Language, 'TransactionType', '<Text>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(TransactionType::Update, 0, '<Standard Format,3>'));
            InLanguage(Observer, Language, 'TransactionType', '<Standard Format,3>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(TransactionType::Update, 0, 3));
            InLanguage(Observer, Language, 'TransactionType', '3');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(ReportFormat::Pdf, 0, '<Text>'));
            InLanguage(Observer, Language, 'ReportFormat', '<Text>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(ReportFormat::Pdf, 0, '<Standard Format,3>'));
            InLanguage(Observer, Language, 'ReportFormat', '<Standard Format,3>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(ReportFormat::Pdf, 0, 3));
            InLanguage(Observer, Language, 'ReportFormat', '3');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(ErrorType::Internal, 0, '<Text>'));
            InLanguage(Observer, Language, 'ALErrorType', '<Text>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(ErrorType::Internal, 0, '<Standard Format,3>'));
            InLanguage(Observer, Language, 'ALErrorType', '<Standard Format,3>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(ErrorType::Internal, 0, 3));
            InLanguage(Observer, Language, 'ALErrorType', '3');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(DefaultLayout::Word, 0, '<Text>'));
            InLanguage(Observer, Language, 'DefaultLayout', '<Text>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(DefaultLayout::Word, 0, '<Standard Format,3>'));
            InLanguage(Observer, Language, 'DefaultLayout', '<Standard Format,3>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(DefaultLayout::Word, 0, 3));
            InLanguage(Observer, Language, 'DefaultLayout', '3');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(TestPermissions::Disabled, 0, '<Text>'));
            InLanguage(Observer, Language, 'TestPermissions', '<Text>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(TestPermissions::Disabled, 0, '<Standard Format,3>'));
            InLanguage(Observer, Language, 'TestPermissions', '<Standard Format,3>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(TestPermissions::Disabled, 0, 3));
            InLanguage(Observer, Language, 'TestPermissions', '3');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(DataScope::User, 0, '<Text>'));
            InLanguage(Observer, Language, 'DataScope', '<Text>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(DataScope::User, 0, '<Standard Format,3>'));
            InLanguage(Observer, Language, 'DataScope', '<Standard Format,3>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(DataScope::User, 0, 3));
            InLanguage(Observer, Language, 'DataScope', '3');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(ExecutionContext::Install, 0, '<Text>'));
            InLanguage(Observer, Language, 'ExecutionContext', '<Text>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(ExecutionContext::Install, 0, '<Standard Format,3>'));
            InLanguage(Observer, Language, 'ExecutionContext', '<Standard Format,3>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(ExecutionContext::Install, 0, 3));
            InLanguage(Observer, Language, 'ExecutionContext', '3');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(NotificationScope::LocalScope, 0, '<Text>'));
            InLanguage(Observer, Language, 'NotificationScope', '<Text>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(NotificationScope::LocalScope, 0, '<Standard Format,3>'));
            InLanguage(Observer, Language, 'NotificationScope', '<Standard Format,3>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(NotificationScope::LocalScope, 0, 3));
            InLanguage(Observer, Language, 'NotificationScope', '3');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(FieldClass::FlowField, 0, '<Text>'));
            InLanguage(Observer, Language, 'FieldClass', '<Text>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(FieldClass::FlowField, 0, '<Standard Format,3>'));
            InLanguage(Observer, Language, 'FieldClass', '<Standard Format,3>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(FieldClass::FlowField, 0, 3));
            InLanguage(Observer, Language, 'FieldClass', '3');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(SecurityFilter::Filtered, 0, '<Text>'));
            InLanguage(Observer, Language, 'SecurityFiltering', '<Text>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(SecurityFilter::Filtered, 0, '<Standard Format,3>'));
            InLanguage(Observer, Language, 'SecurityFiltering', '<Standard Format,3>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(SecurityFilter::Filtered, 0, 3));
            InLanguage(Observer, Language, 'SecurityFiltering', '3');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(ClientType::Web, 0, '<Text>'));
            InLanguage(Observer, Language, 'ClientType', '<Text>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(ClientType::Web, 0, '<Standard Format,3>'));
            InLanguage(Observer, Language, 'ClientType', '<Standard Format,3>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(ClientType::Web, 0, 3));
            InLanguage(Observer, Language, 'ClientType', '3');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(ExecutionMode::Standard, 0, '<Text>'));
            InLanguage(Observer, Language, 'ExecutionMode', '<Text>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(ExecutionMode::Standard, 0, '<Standard Format,3>'));
            InLanguage(Observer, Language, 'ExecutionMode', '<Standard Format,3>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(ExecutionMode::Standard, 0, 3));
            InLanguage(Observer, Language, 'ExecutionMode', '3');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(TableConnectionType::CRM, 0, '<Text>'));
            InLanguage(Observer, Language, 'TableConnectionType', '<Text>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(TableConnectionType::CRM, 0, '<Standard Format,3>'));
            InLanguage(Observer, Language, 'TableConnectionType', '<Standard Format,3>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(TableConnectionType::CRM, 0, 3));
            InLanguage(Observer, Language, 'TableConnectionType', '3');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(FieldType::Code, 0, '<Text>'));
            InLanguage(Observer, Language, 'TypeId', '<Text>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(FieldType::Code, 0, '<Standard Format,3>'));
            InLanguage(Observer, Language, 'TypeId', '<Standard Format,3>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(FieldType::Code, 0, 3));
            InLanguage(Observer, Language, 'TypeId', '3');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(IsolationLevel::UpdLock, 0, '<Text>'));
            InLanguage(Observer, Language, 'IsolationLevel', '<Text>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(IsolationLevel::UpdLock, 0, '<Standard Format,3>'));
            InLanguage(Observer, Language, 'IsolationLevel', '<Standard Format,3>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(IsolationLevel::UpdLock, 0, 3));
            InLanguage(Observer, Language, 'IsolationLevel', '3');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(TextEncoding::UTF8, 0, '<Text>'));
            InLanguage(Observer, Language, 'TextEncoding', '<Text>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(TextEncoding::UTF8, 0, '<Standard Format,3>'));
            InLanguage(Observer, Language, 'TextEncoding', '<Standard Format,3>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(TextEncoding::UTF8, 0, 3));
            InLanguage(Observer, Language, 'TextEncoding', '3');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(AuditCategory::Other, 0, '<Text>'));
            InLanguage(Observer, Language, 'AuditCategory', '<Text>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(AuditCategory::Other, 0, '<Standard Format,3>'));
            InLanguage(Observer, Language, 'AuditCategory', '<Standard Format,3>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(AuditCategory::Other, 0, 3));
            InLanguage(Observer, Language, 'AuditCategory', '3');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(SecurityOperationResult::Success, 0, '<Text>'));
            InLanguage(Observer, Language, 'SecurityOperationResult', '<Text>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(SecurityOperationResult::Success, 0, '<Standard Format,3>'));
            InLanguage(Observer, Language, 'SecurityOperationResult', '<Standard Format,3>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(SecurityOperationResult::Success, 0, 3));
            InLanguage(Observer, Language, 'SecurityOperationResult', '3');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(PromptMode::Content, 0, '<Text>'));
            InLanguage(Observer, Language, 'PromptMode', '<Text>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(PromptMode::Content, 0, '<Standard Format,3>'));
            InLanguage(Observer, Language, 'PromptMode', '<Standard Format,3>');
            GlobalLanguage(Language);
            asserterror Error('formatted [%1]', Format(PromptMode::Content, 0, 3));
            InLanguage(Observer, Language, 'PromptMode', '3');
        end;
        Observer.Expect('1031 <Text>', 'Ein ungültiges Feld oder Attribut wurde für die Eigenschaft ''Format'' angegeben.\\<Text>');
        Observer.Expect('1031 <Standard Format,3>', 'Die Standardformatnummer 3 ist für den Typ ''None'' nicht vorhanden.');
        Observer.Expect('1031 3', 'Die Standardformatnummer 3 ist für den Typ ''ObjectType'' nicht vorhanden.');
        Observer.Expect('1036 <Text>', 'Un champ ou un attribut non valide a été spécifié pour la propriété « Format ».\\<Text>');
        Observer.Expect('1036 <Standard Format,3>', 'Le format standard numéro 3 n''existe pas pour le type « None ».');
        Observer.Expect('1036 3', 'Le format standard numéro 3 n''existe pas pour le type « ObjectType ».');
        Observer.Expect('1043 <Text>', 'Er is een ongeldig veld of kenmerk opgegeven voor de eigenschap Format.\\<Text>');
        Observer.Expect('1043 <Standard Format,3>', 'Het standaardformaatnummer 3 is niet toegestaan voor type None.');
        Observer.Expect('1043 3', 'Het standaardformaatnummer 3 is niet toegestaan voor type ObjectType.');
        Observer.Expect('1030 <Text>', 'Der er blevet angivet et ugyldigt felt eller en ugyldig attribut for egenskaben ''Format''.\\<Text>');
        Observer.Expect('1030 <Standard Format,3>', 'Standardformatnummeret 3 findes ikke for typen ''None''.');
        Observer.Expect('1030 3', 'Standardformatnummeret 3 findes ikke for typen ''ObjectType''.');
        Observer.Expect('types that differ', '');
        Observer.Verify();
    end;

    [Test]
    procedure TypesAVariantCannotHold()
    var
        Observer: Codeunit "Probe Observer";
        Held: Variant;
        AnErrorType: ErrorType;
        ADataScope: DataScope;
        ALevel: IsolationLevel;
    begin
        Initialize();
        asserterror Held := AnErrorType;
        Observer.ObserveError('ErrorType');
        asserterror Held := ADataScope;
        Observer.ObserveError('DataScope');
        asserterror Held := ALevel;
        Observer.ObserveError('IsolationLevel');
        Observer.Expect('ErrorType|text', 'The type NavALErrorType is unknown.');
        Observer.Expect('ErrorType|code', 'NotSupportedType');
        Observer.Expect('DataScope|text', 'The type NavDataScope is unknown.');
        Observer.Expect('DataScope|code', 'NotSupportedType');
        Observer.Expect('IsolationLevel|text', 'The type IsolationLevel is unknown.');
        Observer.Expect('IsolationLevel|code', 'NotSupportedType');
        Observer.Verify();
    end;

    [Test]
    procedure AppOption_WithTheMembersOfAType_FormatStrings()
    // An Option an app declares stays an Option, also with the member names of a platform type.
    var
        Observer: Codeunit "Probe Observer";
        Encoding: Option MSDos,UTF8,UTF16,Windows;
        Mode: Option Prompt,Content,Generate;
        ModeWithNone: Option None,Prompt,Generate,Content;
        Class: Option Normal,FlowField,FlowFilter;
        Kind: Option TableData,Table,,Report,,Codeunit,XmlPort,MenuSuite,Page,Query;
        Level: Option Critical,Error,Warning,Normal,Verbose;
        Scope: Option Module,Company,User,CompanyAndUser;
        Held: Variant;
        Code: Text;
    begin
        Initialize();
        Encoding := Encoding::UTF8;
        Mode := Mode::Content;
        ModeWithNone := ModeWithNone::Content;
        Class := Class::FlowField;
        Kind := Kind::Page;
        Level := Level::Error;
        Scope := Scope::User;
        foreach Code in CodesOfSources() do begin
            asserterror Error('formatted [%1]', Format(Encoding, 0, Code));
            Observer.Observe('Encoding ' + Code, Outcome(Code));
            Held := Encoding;
            asserterror Error('formatted [%1]', Format(Held, 0, Code));
            Observer.Observe('Variant of Encoding ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Mode, 0, Code));
            Observer.Observe('Mode ' + Code, Outcome(Code));
            Held := Mode;
            asserterror Error('formatted [%1]', Format(Held, 0, Code));
            Observer.Observe('Variant of Mode ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(ModeWithNone, 0, Code));
            Observer.Observe('ModeWithNone ' + Code, Outcome(Code));
            Held := ModeWithNone;
            asserterror Error('formatted [%1]', Format(Held, 0, Code));
            Observer.Observe('Variant of ModeWithNone ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Class, 0, Code));
            Observer.Observe('Class ' + Code, Outcome(Code));
            Held := Class;
            asserterror Error('formatted [%1]', Format(Held, 0, Code));
            Observer.Observe('Variant of Class ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Kind, 0, Code));
            Observer.Observe('Kind ' + Code, Outcome(Code));
            Held := Kind;
            asserterror Error('formatted [%1]', Format(Held, 0, Code));
            Observer.Observe('Variant of Kind ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Level, 0, Code));
            Observer.Observe('Level ' + Code, Outcome(Code));
            Held := Level;
            asserterror Error('formatted [%1]', Format(Held, 0, Code));
            Observer.Observe('Variant of Level ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Scope, 0, Code));
            Observer.Observe('Scope ' + Code, Outcome(Code));
            Held := Scope;
            asserterror Error('formatted [%1]', Format(Held, 0, Code));
            Observer.Observe('Variant of Scope ' + Code, Outcome(Code));
        end;
        Observer.Expect('Encoding <Number>', 'formatted [1]');
        Observer.Expect('Variant of Encoding <Number>', 'formatted [1]');
        Observer.Expect('Mode <Number>', 'formatted [1]');
        Observer.Expect('Variant of Mode <Number>', 'formatted [1]');
        Observer.Expect('ModeWithNone <Number>', 'formatted [3]');
        Observer.Expect('Variant of ModeWithNone <Number>', 'formatted [3]');
        Observer.Expect('Class <Number>', 'formatted [1]');
        Observer.Expect('Variant of Class <Number>', 'formatted [1]');
        Observer.Expect('Kind <Number>', 'formatted [8]');
        Observer.Expect('Variant of Kind <Number>', 'formatted [8]');
        Observer.Expect('Level <Number>', 'formatted [1]');
        Observer.Expect('Variant of Level <Number>', 'formatted [1]');
        Observer.Expect('Scope <Number>', 'formatted [2]');
        Observer.Expect('Variant of Scope <Number>', 'formatted [2]');
        Observer.Expect('Encoding <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('Variant of Encoding <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('Mode <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('Variant of Mode <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('ModeWithNone <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('Variant of ModeWithNone <Standard Format,2>x', 'formatted [3x]');
        Observer.Expect('Class <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('Variant of Class <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('Kind <Standard Format,2>x', 'formatted [8x]');
        Observer.Expect('Variant of Kind <Standard Format,2>x', 'formatted [8x]');
        Observer.Expect('Level <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('Variant of Level <Standard Format,2>x', 'formatted [1x]');
        Observer.Expect('Scope <Standard Format,2>x', 'formatted [2x]');
        Observer.Expect('Variant of Scope <Standard Format,2>x', 'formatted [2x]');
        Observer.Verify();
    end;

    [Test]
    procedure SystemTableColumns_FormatStrings()
    // An Option column of a system table is an Option field, whatever its member names.
    var
        AllObj: Record AllObj;
        Field: Record Field;
        Observer: Codeunit "Probe Observer";
        Code: Text;
    begin
        Initialize();
        AllObj.Get(AllObj."Object Type"::Codeunit, Codeunit::"DTY Platform Option Format");
        Field.Get(Database::AllObj, AllObj.FieldNo("Object ID"));
        foreach Code in CodesOfSources() do begin
            asserterror Error('formatted [%1]', Format(AllObj."Object Type", 0, Code));
            Observer.Observe('AllObj.Object Type ' + Code, Outcome(Code));
            asserterror Error('formatted [%1]', Format(Field.Class, 0, Code));
            Observer.Observe('Field.Class ' + Code, Outcome(Code));
        end;
        Observer.Expect('AllObj.Object Type <Number>', 'formatted [5]');
        Observer.Expect('Field.Class <Number>', 'formatted [0]');
        Observer.Expect('AllObj.Object Type <Standard Format,2>x', 'formatted [5x]');
        Observer.Expect('Field.Class <Standard Format,2>x', 'formatted [0x]');
        Observer.Verify();
    end;

    [Test]
    procedure FieldTypeColumn_FormatStrings()
    // An Option column of a system table is an Option field, whatever its member names.
    var
        Field: Record Field;
        Observer: Codeunit "Probe Observer";
        Code: Text;
    begin
        Initialize();
        Field.Get(Database::AllObj, 3);
        foreach Code in CodesOfSources() do begin
            asserterror Error('formatted [%1]', Format(Field.Type, 0, Code));
            Observer.Observe('Field.Type ' + Code, Outcome(Code));
        end;
        Observer.Expect('Field.Type <Number>', 'formatted [34559]');
        Observer.Expect('Field.Type <Standard Format,2>x', 'formatted [34559x]');
        Observer.Verify();
    end;

    [Test]
    procedure PromptMode_EvaluateTextsAndNumberForms()
    var
        Observer: Codeunit "Probe Observer";
        Mode: PromptMode;
        Txt: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach Txt in TextsOfPromptMode() do begin
            Mode := PromptMode::Generate;
            Ok := Evaluate(Mode, Txt);
            Observer.Observe('[' + Txt + ']', Format(Ok) + '/' + Format(Mode));
        end;
        Mode := PromptMode::Generate;
        Ok := Evaluate(Mode, Character(160) + 'Content' + Character(10));
        Observer.Observe('white space', Format(Ok) + '/' + Format(Mode));
        Ok := Evaluate(Mode, Character(8203) + '1');
        Observer.Observe('zero width space', Format(Ok) + '/' + Format(Mode));
        Ok := Evaluate(Mode, Character(31) + '1');
        Observer.Observe('unit separator', Format(Ok) + '/' + Format(Mode));
        Ok := Evaluate(Mode, Character(9) + ' 1 ' + Character(9), 9);
        Observer.Observe('format number 9', Format(Ok) + '/' + Format(Mode));
        Clear(Mode);
        Observer.Observe('cleared', Format(Mode) + '/' + Format(Mode, 0, 9));
        Observer.Expect('[PROMPT]', 'Yes/Prompt');
        Observer.Expect('[pro]', 'Yes/Prompt');
        Observer.Expect('[P]', 'Yes/Prompt');
        Observer.Expect('[C]', 'Yes/Content');
        Observer.Expect('[N]', 'Yes/None');
        Observer.Expect('[ ]', 'Yes/None');
        Observer.Expect('[ Content ]', 'Yes/Content');
        Observer.Expect('[Contents]', 'No/Generate');
        Observer.Expect('[Prompt Content]', 'No/Generate');
        Observer.Expect('[+1]', 'Yes/Prompt');
        Observer.Expect('[01]', 'Yes/Prompt');
        Observer.Expect('[-0]', 'Yes/None');
        Observer.Expect('[-1]', 'No/Generate');
        Observer.Expect('[1.0]', 'No/Generate');
        Observer.Expect('[99999999999]', 'No/Generate');
        Observer.Expect('[5]', 'No/Generate');
        Observer.Expect('white space', 'Yes/Content');
        Observer.Expect('zero width space', 'No/Content');
        Observer.Expect('unit separator', 'No/Content');
        Observer.Expect('format number 9', 'Yes/Prompt');
        Observer.Expect('cleared', 'None/0');
        Observer.Verify();
    end;

    [Test]
    procedure PromptMode_Evaluate_RejectedText_OtherLanguages()
    var
        Observer: Codeunit "Probe Observer";
        Mode: PromptMode;
        Language: Integer;
        Result: Text;
    begin
        Initialize();
        foreach Language in OtherLanguages() do begin
            GlobalLanguage(Language);
            asserterror Evaluate(Mode, 'bogus');
            GlobalLanguage(Language);
            Result := GetLastErrorText();
            GlobalLanguage(1033);
            Observer.Observe(Format(Language), Result);
        end;
        Observer.Expect('1031', '''bogus'' ist keine Option. Die vorhandenen Optionen sind: None, Prompt, Generate, Content');
        Observer.Expect('1036', 'bogus n''est pas une option. Les options possibles sont : None, Prompt, Generate, Content');
        Observer.Expect('1043', '''bogus'' is geen optie. De bestaande opties zijn: None, Prompt, Generate, Content');
        Observer.Expect('1030', '''bogus'' er ikke en indstilling. De tilgængelige indstillinger er: None, Prompt, Generate, Content');
        Observer.Verify();
    end;

    [Test]
    procedure PromptMode_IntoOtherTypes()
    var
        Observer: Codeunit "Probe Observer";
        Mode: PromptMode;
        Held: Variant;
        Flag: Boolean;
        Number: Integer;
        Txt: Text;
    begin
        Initialize();
        Held := PromptMode::Generate;
        Observer.Observe('Is', Format(Held.IsPromptMode()) + '/' + Format(Held.IsOption()) + '/' + Format(Held));
        Mode := PromptMode::Generate;
        Held := Mode;
        Number := Held;
        Observer.Observe('Variant of a variable into Integer', Format(Number));
        Observer.Observe('StrSubstNo', StrSubstNo('%1', Mode));
        Observer.Observe('equal', Format(Mode = PromptMode::Generate) + Format(Mode = PromptMode::Prompt));
        case Mode of
            PromptMode::Prompt:
                Txt := 'Prompt';
            PromptMode::Content:
                Txt := 'Content';
            PromptMode::Generate:
                Txt := 'Generate';
        end;
        Observer.Observe('case', Txt);
        Observer.Expect('Is', 'Yes/No/Generate');
        Observer.Expect('Variant of a variable into Integer', '2');
        Observer.Expect('StrSubstNo', 'Generate');
        Observer.Expect('equal', 'YesNo');
        Observer.Expect('case', 'Generate');
        Observer.Verify();
    end;

    local procedure ObjectTypeResult(): ObjectType
    begin
        exit(ObjectType::Page);
    end;

    local procedure ObjectTypeParameter(Value: ObjectType; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure ObjectTypeVarParameter(var Value: ObjectType; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure VerbosityResult(): Verbosity
    begin
        exit(Verbosity::Error);
    end;

    local procedure VerbosityParameter(Value: Verbosity; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure VerbosityVarParameter(var Value: Verbosity; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure TelemetryScopeResult(): TelemetryScope
    begin
        exit(TelemetryScope::All);
    end;

    local procedure TelemetryScopeParameter(Value: TelemetryScope; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure TelemetryScopeVarParameter(var Value: TelemetryScope; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure DataClassificationResult(): DataClassification
    begin
        exit(DataClassification::AccountData);
    end;

    local procedure DataClassificationParameter(Value: DataClassification; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure DataClassificationVarParameter(var Value: DataClassification; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure TransactionTypeResult(): TransactionType
    begin
        exit(TransactionType::Update);
    end;

    local procedure TransactionTypeParameter(Value: TransactionType; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure TransactionTypeVarParameter(var Value: TransactionType; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure ReportFormatResult(): ReportFormat
    begin
        exit(ReportFormat::Pdf);
    end;

    local procedure ReportFormatParameter(Value: ReportFormat; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure ReportFormatVarParameter(var Value: ReportFormat; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure ErrorTypeResult(): ErrorType
    begin
        exit(ErrorType::Internal);
    end;

    local procedure ErrorTypeParameter(Value: ErrorType; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure ErrorTypeVarParameter(var Value: ErrorType; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure DefaultLayoutResult(): DefaultLayout
    begin
        exit(DefaultLayout::Word);
    end;

    local procedure DefaultLayoutParameter(Value: DefaultLayout; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure DefaultLayoutVarParameter(var Value: DefaultLayout; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure TestPermissionsResult(): TestPermissions
    begin
        exit(TestPermissions::Disabled);
    end;

    local procedure TestPermissionsParameter(Value: TestPermissions; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure TestPermissionsVarParameter(var Value: TestPermissions; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure DataScopeResult(): DataScope
    begin
        exit(DataScope::User);
    end;

    local procedure DataScopeParameter(Value: DataScope; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure DataScopeVarParameter(var Value: DataScope; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure ExecutionContextResult(): ExecutionContext
    begin
        exit(ExecutionContext::Install);
    end;

    local procedure ExecutionContextParameter(Value: ExecutionContext; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure ExecutionContextVarParameter(var Value: ExecutionContext; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure NotificationScopeResult(): NotificationScope
    begin
        exit(NotificationScope::LocalScope);
    end;

    local procedure NotificationScopeParameter(Value: NotificationScope; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure NotificationScopeVarParameter(var Value: NotificationScope; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure FieldClassResult(): FieldClass
    begin
        exit(FieldClass::FlowField);
    end;

    local procedure FieldClassParameter(Value: FieldClass; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure FieldClassVarParameter(var Value: FieldClass; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure SecurityFilterResult(): SecurityFilter
    begin
        exit(SecurityFilter::Filtered);
    end;

    local procedure SecurityFilterParameter(Value: SecurityFilter; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure SecurityFilterVarParameter(var Value: SecurityFilter; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure ClientTypeResult(): ClientType
    begin
        exit(ClientType::Web);
    end;

    local procedure ClientTypeParameter(Value: ClientType; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure ClientTypeVarParameter(var Value: ClientType; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure ExecutionModeResult(): ExecutionMode
    begin
        exit(ExecutionMode::Standard);
    end;

    local procedure ExecutionModeParameter(Value: ExecutionMode; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure ExecutionModeVarParameter(var Value: ExecutionMode; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure TableConnectionTypeResult(): TableConnectionType
    begin
        exit(TableConnectionType::CRM);
    end;

    local procedure TableConnectionTypeParameter(Value: TableConnectionType; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure TableConnectionTypeVarParameter(var Value: TableConnectionType; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure FieldTypeResult(): FieldType
    begin
        exit(FieldType::Code);
    end;

    local procedure FieldTypeParameter(Value: FieldType; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure FieldTypeVarParameter(var Value: FieldType; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure IsolationLevelResult(): IsolationLevel
    begin
        exit(IsolationLevel::UpdLock);
    end;

    local procedure IsolationLevelParameter(Value: IsolationLevel; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure IsolationLevelVarParameter(var Value: IsolationLevel; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure TextEncodingResult(): TextEncoding
    begin
        exit(TextEncoding::UTF8);
    end;

    local procedure TextEncodingParameter(Value: TextEncoding; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure TextEncodingVarParameter(var Value: TextEncoding; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure AuditCategoryResult(): AuditCategory
    begin
        exit(AuditCategory::Other);
    end;

    local procedure AuditCategoryParameter(Value: AuditCategory; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure AuditCategoryVarParameter(var Value: AuditCategory; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure SecurityOperationResultResult(): SecurityOperationResult
    begin
        exit(SecurityOperationResult::Success);
    end;

    local procedure SecurityOperationResultParameter(Value: SecurityOperationResult; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure SecurityOperationResultVarParameter(var Value: SecurityOperationResult; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure PromptModeResult(): PromptMode
    begin
        exit(PromptMode::Content);
    end;

    local procedure PromptModeParameter(Value: PromptMode; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure PromptModeVarParameter(var Value: PromptMode; Code: Text)
    begin
        Error('formatted [%1]', Format(Value, 0, Code));
    end;

    local procedure VariantParameter(Held: Variant; Code: Text)
    begin
        Error('formatted [%1]', Format(Held, 0, Code));
    end;

    local procedure CodesOfSources() Codes: List of [Text]
    begin
        Codes.AddRange('<Number>', '<Standard Format,2>x');
    end;

    local procedure NumbersWithoutAFormat() Numbers: List of [Integer]
    begin
        Numbers.AddRange(3, 4, 5, 6, 7, 8, 10, 11, 100);
    end;

    local procedure OtherLanguages() Languages: List of [Integer]
    begin
        Languages.AddRange(1031, 1036, 1043, 1030);
    end;

    local procedure TextsOfPromptMode() Texts: List of [Text]
    begin
        Texts.Add('PROMPT');
        Texts.Add('pro');
        Texts.Add('P');
        Texts.Add('C');
        Texts.Add('N');
        Texts.Add(' ');
        Texts.Add(' Content ');
        Texts.Add('Contents');
        Texts.Add('Prompt Content');
        Texts.Add('+1');
        Texts.Add('01');
        Texts.Add('-0');
        Texts.Add('-1');
        Texts.Add('1.0');
        Texts.Add('99999999999');
        Texts.Add('5');
    end;

    local procedure InLanguage(var Observer: Codeunit "Probe Observer"; Language: Integer; TypeName: Text; Code: Text)
    var
        Name: Text;
        Result: Text;
    begin
        GlobalLanguage(Language);
        Result := GetLastErrorText();
        GlobalLanguage(1033);
        Name := Format(Language) + ' ' + Code;
        if TypeName = 'ObjectType' then begin
            TextOfObjectType.Set(Name, Result);
            Observer.Observe(Name, Result);
        end else
            if Result.Replace(TypeName, 'ObjectType') <> TextOfObjectType.Get(Name) then
                TypesThatDiffer += TypeName + ' ' + Name + ': ' + Result + ' ';
        if (TypeName = 'PromptMode') and (Language = 1030) and (Code = '3') then
            Observer.Observe('types that differ', TypesThatDiffer);
    end;

    // What a code gives: 'invalid', 'overflow' and 'none N' stand for the errors whose text Outcome compares in full.
    local procedure Outcome(Code: Text): Text
    var
        Invalid: Label 'An invalid field or attribute has been specified for the ''Format'' property.\\%1', Locked = true;
        Missing: Label 'Standard format number %1 does not exist for the type ''None''.', Locked = true;
        Number: Text;
    begin
        case GetLastErrorCode() of
            'Dialog':
                exit(GetLastErrorText());
            'InvalidFormatString':
                if GetLastErrorText() = StrSubstNo(Invalid, Code) then
                    exit('invalid');
            'AL:Overflow':
                if GetLastErrorText() = 'Value was either too large or too small for a character.' then
                    exit('overflow');
            'InvalidStandardFormat':
                begin
                    Number := CopyStr(GetLastErrorText(), 24);
                    Number := CopyStr(Number, 1, StrPos(Number, ' ') - 1);
                    if GetLastErrorText() = StrSubstNo(Missing, Number) then
                        exit('none ' + Number);
                end;
        end;
        exit(GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    local procedure Difference(Code: Text; Expected: Text; Actual: Text; Name: Text; Number: Text): Text
    begin
        Expected := Expected.Replace('{name}', Name).Replace('{number}', Number);
        if Actual <> Expected then
            exit(Code + ' gives ' + Actual + ', not ' + Expected + '; ');
    end;

    // {name} is the member's name, {number} its number, or the name where the type has no number for AL.
    local procedure ExpectedOfCodes() Codes: Dictionary of [Text, Text]
    begin
        Codes.Add('<Text>', 'invalid');
        Codes.Add('<Text,3>', 'invalid');
        Codes.Add('<Text,0>', 'invalid');
        Codes.Add('<Number>', 'invalid');
        Codes.Add('<Number,5>', 'invalid');
        Codes.Add('<Integer>', 'invalid');
        Codes.Add('<Sign>', 'invalid');
        Codes.Add('<Decimals>', 'invalid');
        Codes.Add('<Integer Thousand>', 'invalid');
        Codes.Add('<Char>', 'invalid');
        Codes.Add('<Day>', 'invalid');
        Codes.Add('<Year4>', 'invalid');
        Codes.Add('<Hours24>', 'invalid');
        Codes.Add('<AM/PM>', 'invalid');
        Codes.Add('<Value>', 'invalid');
        Codes.Add('<Name>', 'invalid');
        Codes.Add('<Foo>', 'invalid');
        Codes.Add('<>', 'invalid');
        Codes.Add('<1>', 'invalid');
        Codes.Add('<text>', 'invalid');
        Codes.Add('< Text>', 'invalid');
        Codes.Add('x<Text>', 'invalid');
        Codes.Add('<Text>x', 'invalid');
        Codes.Add('<Text><Text>', 'invalid');
        Codes.Add('<Number><Text>', 'invalid');
        Codes.Add('<Standard Format,0><Text>', 'invalid');
        Codes.Add('<Text><Standard Format,0>', 'invalid');
        Codes.Add('<Filler Character,*><Text>', 'invalid');
        Codes.Add('<Number,5><Filler Character,0>', 'invalid');
        Codes.Add('<Sign><Integer><Decimals>', 'invalid');
        Codes.Add('<Day,2>.<Month,2>', 'invalid');
        Codes.Add('a<b>c', 'invalid');
        Codes.Add('>abc<Text>', 'invalid');
        Codes.Add('<Text>>', 'invalid');
        Codes.Add('<<Text>>', 'invalid');
        Codes.Add('<', 'invalid');
        Codes.Add('<Text', 'invalid');
        Codes.Add('abc<', 'invalid');
        Codes.Add('<Text>abc<', 'invalid');
        Codes.Add('<Standard Format>', 'invalid');
        Codes.Add('<Standard Format,>', 'invalid');
        Codes.Add('<Standard Format,x>', 'invalid');
        Codes.Add('<Filler Character>', 'invalid');
        Codes.Add('<Precision>', 'invalid');
        Codes.Add('<Precision,x>', 'invalid');
        Codes.Add('<Comma>', 'invalid');
        Codes.Add('<Comma,>', 'invalid');
        Codes.Add('', 'formatted []');
        Codes.Add('abc', 'formatted [abc]');
        Codes.Add(' ', 'formatted [ ]');
        Codes.Add('>', 'formatted [>]');
        Codes.Add('%1', 'formatted [%1]');
        Codes.Add('11', 'formatted [11]');
        Codes.Add('#,##0', 'formatted [#,##0]');
        Codes.Add('<Standard Format,0>', 'formatted [{name}]');
        Codes.Add('<Standard Format,1>', 'formatted [{name}]');
        Codes.Add('<Standard Format,2>', 'formatted [{number}]');
        Codes.Add('<Standard Format,9>', 'formatted [{number}]');
        Codes.Add('<Standard Format, 1>', 'formatted [{name}]');
        Codes.Add('<standard format,0>', 'formatted [{name}]');
        Codes.Add('<Standard Format,0>x', 'formatted [{name}x]');
        Codes.Add('x<Standard Format,0>', 'formatted [x{name}]');
        Codes.Add('<Standard Format,0><Standard Format,1>', 'formatted [{name}{name}]');
        Codes.Add('<Filler Character,*>', 'formatted []');
        Codes.Add('a<Filler Character,0>b', 'formatted [ab]');
        Codes.Add('<Filler Character, >abc', 'formatted [abc]');
        Codes.Add('<Precision,2:2>', 'formatted []');
        Codes.Add('<Precision,2:2>x', 'formatted [x]');
        Codes.Add('<Precision,2:2><Standard Format,0>', 'formatted [{name}]');
        Codes.Add('<Comma,.>', 'formatted []');
        Codes.Add('<Comma,,>x', 'formatted [x]');
        Codes.Add('<1000Character,.>', 'formatted []');
        Codes.Add('<Standard Format,3>', 'none 3');
        Codes.Add('<Standard Format,10>', 'none 10');
        Codes.Add('<filler character,*>', 'formatted []');
        Codes.Add('<precision,2:2>x', 'formatted [x]');
        Codes.Add('<comma,.>x', 'formatted [x]');
        Codes.Add('<1000character,.>x', 'formatted [x]');
        Codes.Add('<STANDARD FORMAT,0>', 'formatted [{name}]');
        Codes.Add('<Standard,0>', 'formatted [{name}]');
        Codes.Add('<StandardFormat,0>', 'invalid');
        Codes.Add('< Standard Format,0>', 'invalid');
        Codes.Add('<Standard  Format,0>', 'invalid');
        Codes.Add('<Standard Format ,0>', 'invalid');
        Codes.Add('<Standard Format,0 >', 'formatted [{name}]');
        Codes.Add('<Standard Format,+1>', 'formatted [{name}]');
        Codes.Add('<Standard Format,01>', 'formatted [{name}]');
        Codes.Add('<Standard Format,1.0>', 'invalid');
        Codes.Add('<Standard Format,0,1>', 'invalid');
        Codes.Add('<Filler,*>x', 'formatted [x]');
        Codes.Add('<Filler Character,ab>x', 'invalid');
        Codes.Add('<Filler Character,>', 'invalid');
        Codes.Add('<Precision,2>x', 'formatted [x]');
        Codes.Add('<Precision,:2>x', 'formatted [x]');
        Codes.Add('<Precision,2:>x', 'formatted [x]');
        Codes.Add('<Precision,2:1>x', 'formatted [x]');
        Codes.Add('<Precision,0:30>x', 'formatted [x]');
        Codes.Add('<Precision, 1:2>x', 'formatted [x]');
        Codes.Add('<Precision,2:2:2>x', 'invalid');
        Codes.Add('<Comma,ab>x', 'invalid');
        Codes.Add('<1000Character>', 'invalid');
        Codes.Add('<1000Character,>', 'invalid');
        Codes.Add('<1000,.>x', 'formatted [x]');
        Codes.Add('<Stan,0>', 'formatted [{name}]');
        Codes.Add('<St,0>', 'formatted [{name}]');
        Codes.Add('<S,0>', 'formatted [{name}]');
        Codes.Add('<Standard F,0>', 'formatted [{name}]');
        Codes.Add('<Standard Forma,0>', 'formatted [{name}]');
        Codes.Add('<Std Format,0>', 'invalid');
        Codes.Add('<Fill,*>x', 'formatted [x]');
        Codes.Add('<F,*>x', 'formatted [x]');
        Codes.Add('<Filler Char,*>x', 'formatted [x]');
        Codes.Add('<Prec,2:2>x', 'formatted [x]');
        Codes.Add('<P,2:2>x', 'formatted [x]');
        Codes.Add('<Com,.>x', 'formatted [x]');
        Codes.Add('<C,.>x', 'formatted [x]');
        Codes.Add('<1000Char,.>x', 'formatted [x]');
        Codes.Add('<1,.>x', 'formatted [x]');
        Codes.Add('<Standard>', 'invalid');
        Codes.Add('<standard,2>', 'formatted [{number}]');
        Codes.Add('<T>', 'invalid');
        Codes.Add('<Num>', 'invalid');
        Codes.Add('<D>', 'invalid');
        Codes.Add('<,0>', 'formatted [{name}]');
        Codes.Add('< ,0>', 'invalid');
        Codes.Add('<Standard Format,11>', 'none 11');
        Codes.Add('<Standard Format,100>', 'none 100');
        Codes.Add('<Standard Format,3>x', 'none 3');
        Codes.Add('x<Standard Format,3>', 'none 3');
        Codes.Add('<Foo><Standard Format,3>', 'invalid');
        Codes.Add('<Standard Format,3><Foo>', 'invalid');
        Codes.Add('<Standard Format,3><Standard Format,4>', 'none 3');
        Codes.Add('<Standard Format,0><Standard Format,3>', 'none 3');
        Codes.Add('<Precision,:>', 'formatted []');
        Codes.Add('<Precision,:>x', 'formatted [x]');
        Codes.Add('<Precision, >', 'invalid');
        Codes.Add('<Standard Format,3', 'invalid');
        Codes.Add('<Standard Format,-0>', 'formatted [{name}]');
        Codes.Add('<Standard Format,-1>', 'overflow');
        Codes.Add('<Standard Format,-5>', 'overflow');
        Codes.Add('<Standard Format,65535>', 'none 65535');
        Codes.Add('<Standard Format,65536>', 'overflow');
        Codes.Add('<Standard Format,2147483647>', 'overflow');
        Codes.Add('<Standard Format,2147483648>', 'invalid');
        Codes.Add('<Standard Format,-2147483649>', 'invalid');
        Codes.Add('<Foo><Standard Format,-1>', 'invalid');
        Codes.Add('<Standard Format,3><Standard Format,-1>', 'overflow');
        Codes.Add('<Standard Format,-1><Standard Format,3>', 'overflow');
        Codes.Add('<Standard Format,-1><Foo>', 'overflow');
        Codes.Add('<Standard Format,-1><Text', 'overflow');
    end;

    local procedure Initialize()
    var
        FixtureCleanup: Codeunit ALTFixtureCleanup;
    begin
        FixtureCleanup.Initialize();
        Clear(TextOfObjectType);
        TypesThatDiffer := '';
    end;

    local procedure Character(Number: Integer): Text
    var
        Result: Text[1];
    begin
        Result[1] := Number;
        exit(Result);
    end;

    var
        ObjectTypeGlobal: ObjectType;
        VerbosityGlobal: Verbosity;
        TelemetryScopeGlobal: TelemetryScope;
        DataClassificationGlobal: DataClassification;
        TransactionTypeGlobal: TransactionType;
        ReportFormatGlobal: ReportFormat;
        ErrorTypeGlobal: ErrorType;
        DefaultLayoutGlobal: DefaultLayout;
        TestPermissionsGlobal: TestPermissions;
        DataScopeGlobal: DataScope;
        ExecutionContextGlobal: ExecutionContext;
        NotificationScopeGlobal: NotificationScope;
        FieldClassGlobal: FieldClass;
        SecurityFilterGlobal: SecurityFilter;
        ClientTypeGlobal: ClientType;
        ExecutionModeGlobal: ExecutionMode;
        TableConnectionTypeGlobal: TableConnectionType;
        FieldTypeGlobal: FieldType;
        IsolationLevelGlobal: IsolationLevel;
        TextEncodingGlobal: TextEncoding;
        AuditCategoryGlobal: AuditCategory;
        SecurityOperationResultGlobal: SecurityOperationResult;
        PromptModeGlobal: PromptMode;
        TextOfObjectType: Dictionary of [Text, Text];
        TypesThatDiffer: Text;
}
