// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-setfilter-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: ALT Universal (60000), ALT Status (60009), Probe Observer (69160), ALT Parent (60004); own table "REC FRef Convert Row"
// BC versions: 27.5+
// Area: the conversions of "REC FRef Convert Number Tests" at the places next to a plain call on a fresh RecordRef.
//   FilterTexts_: eight filter texts with one value, three with two values, and SetRange with two values.
//   ValueCount_: SetFilter with three, ten and a hundred values, the value that raises at each place, a text for a Guid field in
//   two, three and ten Variants and beside a typed text, other filter texts, values the text does not name. BC converts the values in the order the filter text names them. On BC 27.5 only the readings of
//   ValueCount_TwoRaise with a Guid and a text show the order: there the error of a text names no text.
//   State_: a new, a temporary and a stored record, GetTable, filter groups -1, 1, 2 and 6, a FieldRef of a KeyRef, the primary key
//   field, a Count and a Lookup FlowField, a FlowFilter and a field of a table extension.
//   RecordCalls_: Record.SetRange, Record.SetFilter and Record.Validate with a Variant.
//   TextInto_Guid_: a text for a Guid field from a literal, a Label, a function, a field, FieldRef.Value and a Variant.
// Not covered: a Sum FlowField, where Validate writes a row, which a TryFunction does not allow.
// Measured on BC 28.5 (build 28.5.54976.60507) and BC 27.5 (build 27.5.54899.60456); every reading is asserted verbatim.
//   ValueCount_ on build 28.5.54976.60678 and build 27.5.54899.60456.
// BC 27.5 raises other error texts for the same cells (#else branches); which cells raise an error, and every value, are the same.

// local object: helper codeunit "REC FRef Convert Cells" holds the calls all four test codeunits share.
codeunit 96108 "REC FRef Convert Call Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cells: Codeunit "REC FRef Convert Cells";

    local procedure Initialize()
    var
        Cleanup: Codeunit "ALTFixtureCleanup";
    begin
        Cleanup.Initialize();
    end;

    [TryFunction]
    local procedure TrySetFilter(var F: FieldRef; FilterText: Text; V: Variant)
    begin
        F.SetFilter(FilterText, V);
    end;

    [TryFunction]
    local procedure TrySetFilterTwo(var F: FieldRef; FilterText: Text; V: Variant; W: Variant)
    begin
        F.SetFilter(FilterText, V, W);
    end;

    [TryFunction]
    local procedure TrySetRangeTwo(var F: FieldRef; V: Variant; W: Variant)
    begin
        F.SetRange(V, W);
    end;

    local procedure OneValue(FieldName: Text; FilterText: Text; V: Variant): Text
    var
        Rec: RecordRef;
        F: FieldRef;
        Ok: Boolean;
    begin
        Rec.Open(Database::"ALT Universal");
        F := Rec.Field(Cells.FieldNo(FieldName));
        ClearLastError();
        Ok := TrySetFilter(F, FilterText, V);
        exit(Cells.Outcome(F, 'f', Ok));
    end;

    local procedure TwoValues(FieldName: Text; FilterText: Text; V: Variant; W: Variant): Text
    var
        Rec: RecordRef;
        F: FieldRef;
        Ok: Boolean;
    begin
        Rec.Open(Database::"ALT Universal");
        F := Rec.Field(Cells.FieldNo(FieldName));
        ClearLastError();
        if FilterText = '' then
            Ok := TrySetRangeTwo(F, V, W)
        else
            Ok := TrySetFilterTwo(F, FilterText, V, W);
        exit(Cells.Outcome(F, 'f', Ok));
    end;

    [Test]
    procedure FilterTexts_TextDigits_IntoInteger()
    // CLAIM: a text of digits for an Integer field gives the same conversion or error under every filter text and in SetRange with
    //   two values.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('%1', OneValue('Integer', '%1', '5'));
        Observer.Observe('<>%1', OneValue('Integer', '<>%1', '5'));
        Observer.Observe('>%1', OneValue('Integer', '>%1', '5'));
        Observer.Observe('<%1', OneValue('Integer', '<%1', '5'));
        Observer.Observe('>=%1', OneValue('Integer', '>=%1', '5'));
        Observer.Observe('<=%1', OneValue('Integer', '<=%1', '5'));
        Observer.Observe('%1..', OneValue('Integer', '%1..', '5'));
        Observer.Observe('..%1', OneValue('Integer', '..%1', '5'));
        Observer.Observe('%1|%2', TwoValues('Integer', '%1|%2', '5', '7'));
        Observer.Observe('%1..%2', TwoValues('Integer', '%1..%2', '5', '7'));
        Observer.Observe('<>%1&<>%2', TwoValues('Integer', '<>%1&<>%2', '5', '7'));
        Observer.Observe('SetRange two', TwoValues('Integer', '', '5', '7'));
        Observer.Expect('%1', 'ok: 5');
        Observer.Expect('<>%1', 'ok: <>5');
        Observer.Expect('>%1', 'ok: >5');
        Observer.Expect('<%1', 'ok: <5');
        Observer.Expect('>=%1', 'ok: >=5');
        Observer.Expect('<=%1', 'ok: <=5');
        Observer.Expect('%1..', 'ok: 5..');
        Observer.Expect('..%1', 'ok: ..5');
        Observer.Expect('%1|%2', 'ok: 5|7');
        Observer.Expect('%1..%2', 'ok: 5..7');
        Observer.Expect('<>%1&<>%2', 'ok: <>5&<>7');
        Observer.Expect('SetRange two', 'ok: 5..7');
        Observer.Verify();
    end;

    [Test]
    procedure FilterTexts_TextNoNumber_IntoInteger()
    // CLAIM: a text that is no number for an Integer field gives the same conversion or error under every filter text and in
    //   SetRange with two values.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('%1', OneValue('Integer', '%1', 'XY'));
        Observer.Observe('<>%1', OneValue('Integer', '<>%1', 'XY'));
        Observer.Observe('>%1', OneValue('Integer', '>%1', 'XY'));
        Observer.Observe('<%1', OneValue('Integer', '<%1', 'XY'));
        Observer.Observe('>=%1', OneValue('Integer', '>=%1', 'XY'));
        Observer.Observe('<=%1', OneValue('Integer', '<=%1', 'XY'));
        Observer.Observe('%1..', OneValue('Integer', '%1..', 'XY'));
        Observer.Observe('..%1', OneValue('Integer', '..%1', 'XY'));
        Observer.Observe('%1|%2', TwoValues('Integer', '%1|%2', 'XY', '5'));
        Observer.Observe('%1..%2', TwoValues('Integer', '%1..%2', 'XY', '5'));
        Observer.Observe('<>%1&<>%2', TwoValues('Integer', '<>%1&<>%2', 'XY', '5'));
        Observer.Observe('SetRange two', TwoValues('Integer', '', 'XY', '5'));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('%1', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('<>%1', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('>%1', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('<%1', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('>=%1', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('<=%1', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('%1..', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('..%1', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('%1|%2', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('%1..%2', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('<>%1&<>%2', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('SetRange two', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
#else
        Observer.Expect('%1', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('<>%1', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('>%1', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('<%1', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('>=%1', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('<=%1', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('%1..', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('..%1', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('%1|%2', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('%1..%2', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('<>%1&<>%2', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('SetRange two', 'E: The type NavInteger is unknown. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure FilterTexts_SecondNoNumber_IntoInteger()
    // CLAIM: a second value that is no number for an Integer field gives the same conversion or error under every filter text and
    //   in SetRange with two values.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('%1', OneValue('Integer', '%1', '7'));
        Observer.Observe('<>%1', OneValue('Integer', '<>%1', '7'));
        Observer.Observe('>%1', OneValue('Integer', '>%1', '7'));
        Observer.Observe('<%1', OneValue('Integer', '<%1', '7'));
        Observer.Observe('>=%1', OneValue('Integer', '>=%1', '7'));
        Observer.Observe('<=%1', OneValue('Integer', '<=%1', '7'));
        Observer.Observe('%1..', OneValue('Integer', '%1..', '7'));
        Observer.Observe('..%1', OneValue('Integer', '..%1', '7'));
        Observer.Observe('%1|%2', TwoValues('Integer', '%1|%2', '7', 'XY'));
        Observer.Observe('%1..%2', TwoValues('Integer', '%1..%2', '7', 'XY'));
        Observer.Observe('<>%1&<>%2', TwoValues('Integer', '<>%1&<>%2', '7', 'XY'));
        Observer.Observe('SetRange two', TwoValues('Integer', '', '7', 'XY'));
        Observer.Expect('%1', 'ok: 7');
        Observer.Expect('<>%1', 'ok: <>7');
        Observer.Expect('>%1', 'ok: >7');
        Observer.Expect('<%1', 'ok: <7');
        Observer.Expect('>=%1', 'ok: >=7');
        Observer.Expect('<=%1', 'ok: <=7');
        Observer.Expect('%1..', 'ok: 7..');
        Observer.Expect('..%1', 'ok: ..7');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('%1|%2', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('%1..%2', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('<>%1&<>%2', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('SetRange two', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
#else
        Observer.Expect('%1|%2', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('%1..%2', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('<>%1&<>%2', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('SetRange two', 'E: The type NavInteger is unknown. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure FilterTexts_BigIntegerTooLarge_IntoInteger()
    // CLAIM: a BigInteger beyond Int32 for an Integer field gives the same conversion or error under every filter text and in
    //   SetRange with two values.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('%1', OneValue('Integer', '%1', 5000000000L));
        Observer.Observe('<>%1', OneValue('Integer', '<>%1', 5000000000L));
        Observer.Observe('>%1', OneValue('Integer', '>%1', 5000000000L));
        Observer.Observe('<%1', OneValue('Integer', '<%1', 5000000000L));
        Observer.Observe('>=%1', OneValue('Integer', '>=%1', 5000000000L));
        Observer.Observe('<=%1', OneValue('Integer', '<=%1', 5000000000L));
        Observer.Observe('%1..', OneValue('Integer', '%1..', 5000000000L));
        Observer.Observe('..%1', OneValue('Integer', '..%1', 5000000000L));
        Observer.Observe('%1|%2', TwoValues('Integer', '%1|%2', 5000000000L, 5));
        Observer.Observe('%1..%2', TwoValues('Integer', '%1..%2', 5000000000L, 5));
        Observer.Observe('<>%1&<>%2', TwoValues('Integer', '<>%1&<>%2', 5000000000L, 5));
        Observer.Observe('SetRange two', TwoValues('Integer', '', 5000000000L, 5));
        Observer.Expect('%1', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('<>%1', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('>%1', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('<%1', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('>=%1', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('<=%1', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('%1..', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('..%1', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('%1|%2', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('%1..%2', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('<>%1&<>%2', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('SetRange two', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Verify();
    end;

    [Test]
    procedure FilterTexts_Date_IntoDecimal()
    // CLAIM: a Date for a Decimal field gives the same conversion or error under every filter text and in SetRange with two values.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('%1', OneValue('Decimal', '%1', 20260117D));
        Observer.Observe('<>%1', OneValue('Decimal', '<>%1', 20260117D));
        Observer.Observe('>%1', OneValue('Decimal', '>%1', 20260117D));
        Observer.Observe('<%1', OneValue('Decimal', '<%1', 20260117D));
        Observer.Observe('>=%1', OneValue('Decimal', '>=%1', 20260117D));
        Observer.Observe('<=%1', OneValue('Decimal', '<=%1', 20260117D));
        Observer.Observe('%1..', OneValue('Decimal', '%1..', 20260117D));
        Observer.Observe('..%1', OneValue('Decimal', '..%1', 20260117D));
        Observer.Observe('%1|%2', TwoValues('Decimal', '%1|%2', 20260117D, 20260118D));
        Observer.Observe('%1..%2', TwoValues('Decimal', '%1..%2', 20260117D, 20260118D));
        Observer.Observe('<>%1&<>%2', TwoValues('Decimal', '<>%1&<>%2', 20260117D, 20260118D));
        Observer.Observe('SetRange two', TwoValues('Decimal', '', 20260117D, 20260118D));
        Observer.Expect('%1', 'ok: 1,479,997');
        Observer.Expect('<>%1', 'ok: <>1,479,997');
        Observer.Expect('>%1', 'ok: >1,479,997');
        Observer.Expect('<%1', 'ok: <1,479,997');
        Observer.Expect('>=%1', 'ok: >=1,479,997');
        Observer.Expect('<=%1', 'ok: <=1,479,997');
        Observer.Expect('%1..', 'ok: 1,479,997..');
        Observer.Expect('..%1', 'ok: ..1,479,997');
        Observer.Expect('%1|%2', 'ok: 1,479,997|1,479,999');
        Observer.Expect('%1..%2', 'ok: 1,479,997..1,479,999');
        Observer.Expect('<>%1&<>%2', 'ok: <>1,479,997&<>1,479,999');
        Observer.Expect('SetRange two', 'ok: 1,479,997..1,479,999');
        Observer.Verify();
    end;

    [Test]
    procedure FilterTexts_Integer_IntoDate()
    // CLAIM: an Integer for a Date field gives the same conversion or error under every filter text and in SetRange with two
    //   values.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('%1', OneValue('Date', '%1', 5));
        Observer.Observe('<>%1', OneValue('Date', '<>%1', 5));
        Observer.Observe('>%1', OneValue('Date', '>%1', 5));
        Observer.Observe('<%1', OneValue('Date', '<%1', 5));
        Observer.Observe('>=%1', OneValue('Date', '>=%1', 5));
        Observer.Observe('<=%1', OneValue('Date', '<=%1', 5));
        Observer.Observe('%1..', OneValue('Date', '%1..', 5));
        Observer.Observe('..%1', OneValue('Date', '..%1', 5));
        Observer.Observe('%1|%2', TwoValues('Date', '%1|%2', 5, 7));
        Observer.Observe('%1..%2', TwoValues('Date', '%1..%2', 5, 7));
        Observer.Observe('<>%1&<>%2', TwoValues('Date', '<>%1&<>%2', 5, 7));
        Observer.Observe('SetRange two', TwoValues('Date', '', 5, 7));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('%1', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('<>%1', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('>%1', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('<%1', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('>=%1', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('<=%1', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('%1..', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('..%1', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('%1|%2', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('%1..%2', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('<>%1&<>%2', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('SetRange two', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else
        Observer.Expect('%1', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('<>%1', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('>%1', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('<%1', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('>=%1', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('<=%1', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('%1..', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('..%1', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('%1|%2', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('%1..%2', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('<>%1&<>%2', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('SetRange two', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure FilterTexts_TextDigits_IntoOption()
    // CLAIM: a text of digits for an Option field gives the same conversion or error under every filter text and in SetRange with
    //   two values.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('%1', OneValue('Option', '%1', '2'));
        Observer.Observe('<>%1', OneValue('Option', '<>%1', '2'));
        Observer.Observe('>%1', OneValue('Option', '>%1', '2'));
        Observer.Observe('<%1', OneValue('Option', '<%1', '2'));
        Observer.Observe('>=%1', OneValue('Option', '>=%1', '2'));
        Observer.Observe('<=%1', OneValue('Option', '<=%1', '2'));
        Observer.Observe('%1..', OneValue('Option', '%1..', '2'));
        Observer.Observe('..%1', OneValue('Option', '..%1', '2'));
        Observer.Observe('%1|%2', TwoValues('Option', '%1|%2', '2', '3'));
        Observer.Observe('%1..%2', TwoValues('Option', '%1..%2', '2', '3'));
        Observer.Observe('<>%1&<>%2', TwoValues('Option', '<>%1&<>%2', '2', '3'));
        Observer.Observe('SetRange two', TwoValues('Option', '', '2', '3'));
        Observer.Expect('%1', 'ok: Active');
        Observer.Expect('<>%1', 'ok: <>Active');
        Observer.Expect('>%1', 'ok: >Active');
        Observer.Expect('<%1', 'ok: <Active');
        Observer.Expect('>=%1', 'ok: >=Active');
        Observer.Expect('<=%1', 'ok: <=Active');
        Observer.Expect('%1..', 'ok: Active..');
        Observer.Expect('..%1', 'ok: ..Active');
        Observer.Expect('%1|%2', 'ok: Active|Closed');
        Observer.Expect('%1..%2', 'ok: Active..Closed');
        Observer.Expect('<>%1&<>%2', 'ok: <>Active&<>Closed');
        Observer.Expect('SetRange two', 'ok: Active..Closed');
        Observer.Verify();
    end;

    [Test]
    procedure FilterTexts_MemberName_IntoEnum()
    // CLAIM: a text that names a member for an Enum field gives the same conversion or error under every filter text and in
    //   SetRange with two values.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('%1', OneValue('Enum', '%1', 'Active'));
        Observer.Observe('<>%1', OneValue('Enum', '<>%1', 'Active'));
        Observer.Observe('>%1', OneValue('Enum', '>%1', 'Active'));
        Observer.Observe('<%1', OneValue('Enum', '<%1', 'Active'));
        Observer.Observe('>=%1', OneValue('Enum', '>=%1', 'Active'));
        Observer.Observe('<=%1', OneValue('Enum', '<=%1', 'Active'));
        Observer.Observe('%1..', OneValue('Enum', '%1..', 'Active'));
        Observer.Observe('..%1', OneValue('Enum', '..%1', 'Active'));
        Observer.Observe('%1|%2', TwoValues('Enum', '%1|%2', 'Active', '1'));
        Observer.Observe('%1..%2', TwoValues('Enum', '%1..%2', 'Active', '1'));
        Observer.Observe('<>%1&<>%2', TwoValues('Enum', '<>%1&<>%2', 'Active', '1'));
        Observer.Observe('SetRange two', TwoValues('Enum', '', 'Active', '1'));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('%1', 'E: The value "Active" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('<>%1', 'E: The value "Active" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('>%1', 'E: The value "Active" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('<%1', 'E: The value "Active" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('>=%1', 'E: The value "Active" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('<=%1', 'E: The value "Active" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('%1..', 'E: The value "Active" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('..%1', 'E: The value "Active" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('%1|%2', 'E: The value "Active" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('%1..%2', 'E: The value "Active" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('<>%1&<>%2', 'E: The value "Active" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('SetRange two', 'E: The value "Active" can''t be evaluated into type Option. | Evaluate:Format');
#else
        Observer.Expect('%1', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('<>%1', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('>%1', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('<%1', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('>=%1', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('<=%1', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('%1..', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('..%1', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('%1|%2', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('%1..%2', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('<>%1&<>%2', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('SetRange two', 'E: The type NavOption is unknown. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure FilterTexts_TextDigits_IntoDuration()
    // CLAIM: a text of digits for a Duration field gives the same conversion or error under every filter text and in SetRange with
    //   two values.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('%1', OneValue('Duration', '%1', '7'));
        Observer.Observe('<>%1', OneValue('Duration', '<>%1', '7'));
        Observer.Observe('>%1', OneValue('Duration', '>%1', '7'));
        Observer.Observe('<%1', OneValue('Duration', '<%1', '7'));
        Observer.Observe('>=%1', OneValue('Duration', '>=%1', '7'));
        Observer.Observe('<=%1', OneValue('Duration', '<=%1', '7'));
        Observer.Observe('%1..', OneValue('Duration', '%1..', '7'));
        Observer.Observe('..%1', OneValue('Duration', '..%1', '7'));
        Observer.Observe('%1|%2', TwoValues('Duration', '%1|%2', '7', '9'));
        Observer.Observe('%1..%2', TwoValues('Duration', '%1..%2', '7', '9'));
        Observer.Observe('<>%1&<>%2', TwoValues('Duration', '<>%1&<>%2', '7', '9'));
        Observer.Observe('SetRange two', TwoValues('Duration', '', '7', '9'));
        Observer.Expect('%1', 'ok: 7 milliseconds');
        Observer.Expect('<>%1', 'ok: <>7 milliseconds');
        Observer.Expect('>%1', 'ok: >7 milliseconds');
        Observer.Expect('<%1', 'ok: <7 milliseconds');
        Observer.Expect('>=%1', 'ok: >=7 milliseconds');
        Observer.Expect('<=%1', 'ok: <=7 milliseconds');
        Observer.Expect('%1..', 'ok: 7 milliseconds..');
        Observer.Expect('..%1', 'ok: ..7 milliseconds');
        Observer.Expect('%1|%2', 'ok: 7 milliseconds|9 milliseconds');
        Observer.Expect('%1..%2', 'ok: 7 milliseconds..9 milliseconds');
        Observer.Expect('<>%1&<>%2', 'ok: <>7 milliseconds&<>9 milliseconds');
        Observer.Expect('SetRange two', 'ok: 7 milliseconds..9 milliseconds');
        Observer.Verify();
    end;

    [Test]
    procedure FilterTexts_Date_IntoTime()
    // CLAIM: a Date for a Time field gives the same conversion or error under every filter text and in SetRange with two values.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('%1', OneValue('Time', '%1', 20260117D));
        Observer.Observe('<>%1', OneValue('Time', '<>%1', 20260117D));
        Observer.Observe('>%1', OneValue('Time', '>%1', 20260117D));
        Observer.Observe('<%1', OneValue('Time', '<%1', 20260117D));
        Observer.Observe('>=%1', OneValue('Time', '>=%1', 20260117D));
        Observer.Observe('<=%1', OneValue('Time', '<=%1', 20260117D));
        Observer.Observe('%1..', OneValue('Time', '%1..', 20260117D));
        Observer.Observe('..%1', OneValue('Time', '..%1', 20260117D));
        Observer.Observe('%1|%2', TwoValues('Time', '%1|%2', 20260117D, 20260117D));
        Observer.Observe('%1..%2', TwoValues('Time', '%1..%2', 20260117D, 20260117D));
        Observer.Observe('<>%1&<>%2', TwoValues('Time', '<>%1&<>%2', 20260117D, 20260117D));
        Observer.Observe('SetRange two', TwoValues('Time', '', 20260117D, 20260117D));
        Observer.Expect('%1', 'E: The time is not valid. | InvalidTime');
        Observer.Expect('<>%1', 'E: The time is not valid. | InvalidTime');
        Observer.Expect('>%1', 'E: The time is not valid. | InvalidTime');
        Observer.Expect('<%1', 'E: The time is not valid. | InvalidTime');
        Observer.Expect('>=%1', 'E: The time is not valid. | InvalidTime');
        Observer.Expect('<=%1', 'E: The time is not valid. | InvalidTime');
        Observer.Expect('%1..', 'E: The time is not valid. | InvalidTime');
        Observer.Expect('..%1', 'E: The time is not valid. | InvalidTime');
        Observer.Expect('%1|%2', 'E: The time is not valid. | InvalidTime');
        Observer.Expect('%1..%2', 'E: The time is not valid. | InvalidTime');
        Observer.Expect('<>%1&<>%2', 'E: The time is not valid. | InvalidTime');
        Observer.Expect('SetRange two', 'E: The time is not valid. | InvalidTime');
        Observer.Verify();
    end;

    [Test]
    procedure FilterTexts_Date_IntoDateTime()
    // CLAIM: a Date for a DateTime field gives the same conversion or error under every filter text and in SetRange with two
    //   values.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('%1', OneValue('DateTime', '%1', 20260117D));
        Observer.Observe('<>%1', OneValue('DateTime', '<>%1', 20260117D));
        Observer.Observe('>%1', OneValue('DateTime', '>%1', 20260117D));
        Observer.Observe('<%1', OneValue('DateTime', '<%1', 20260117D));
        Observer.Observe('>=%1', OneValue('DateTime', '>=%1', 20260117D));
        Observer.Observe('<=%1', OneValue('DateTime', '<=%1', 20260117D));
        Observer.Observe('%1..', OneValue('DateTime', '%1..', 20260117D));
        Observer.Observe('..%1', OneValue('DateTime', '..%1', 20260117D));
        Observer.Observe('%1|%2', TwoValues('DateTime', '%1|%2', 20260117D, 20260118D));
        Observer.Observe('%1..%2', TwoValues('DateTime', '%1..%2', 20260117D, 20260118D));
        Observer.Observe('<>%1&<>%2', TwoValues('DateTime', '<>%1&<>%2', 20260117D, 20260118D));
        Observer.Observe('SetRange two', TwoValues('DateTime', '', 20260117D, 20260118D));
        Observer.Expect('%1', 'ok: 01/17/26 12:00 AM');
        Observer.Expect('<>%1', 'ok: <>01/17/26 12:00 AM');
        Observer.Expect('>%1', 'ok: >01/17/26 12:00 AM');
        Observer.Expect('<%1', 'ok: <01/17/26 12:00 AM');
        Observer.Expect('>=%1', 'ok: >=01/17/26 12:00 AM');
        Observer.Expect('<=%1', 'ok: <=01/17/26 12:00 AM');
        Observer.Expect('%1..', 'ok: 01/17/26 12:00 AM..');
        Observer.Expect('..%1', 'ok: ..01/17/26 11:59:59 PM');
        Observer.Expect('%1|%2', 'ok: 01/17/26 12:00 AM|01/18/26 12:00 AM');
        Observer.Expect('%1..%2', 'ok: 01/17/26 12:00 AM..01/18/26 11:59:59 PM');
        Observer.Expect('<>%1&<>%2', 'ok: <>01/17/26 12:00 AM&<>01/18/26 12:00 AM');
        Observer.Expect('SetRange two', 'ok: 01/17/26 12:00 AM..01/18/26 12:00 AM');
        Observer.Verify();
    end;

    [Test]
    procedure FilterTexts_TextNoGuid_IntoGuid()
    // CLAIM: a text that is no Guid for a Guid field gives the same conversion or error under every filter text and in SetRange
    //   with two values.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('%1', OneValue('Guid', '%1', 'XY'));
        Observer.Observe('<>%1', OneValue('Guid', '<>%1', 'XY'));
        Observer.Observe('>%1', OneValue('Guid', '>%1', 'XY'));
        Observer.Observe('<%1', OneValue('Guid', '<%1', 'XY'));
        Observer.Observe('>=%1', OneValue('Guid', '>=%1', 'XY'));
        Observer.Observe('<=%1', OneValue('Guid', '<=%1', 'XY'));
        Observer.Observe('%1..', OneValue('Guid', '%1..', 'XY'));
        Observer.Observe('..%1', OneValue('Guid', '..%1', 'XY'));
        Observer.Observe('%1|%2', TwoValues('Guid', '%1|%2', 'XY', 'XY'));
        Observer.Observe('%1..%2', TwoValues('Guid', '%1..%2', 'XY', 'XY'));
        Observer.Observe('<>%1&<>%2', TwoValues('Guid', '<>%1&<>%2', 'XY', 'XY'));
        Observer.Observe('SetRange two', TwoValues('Guid', '', 'XY', 'XY'));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('%1', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('<>%1', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('>%1', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('<%1', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('>=%1', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('<=%1', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('%1..', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('..%1', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('%1|%2', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('%1..%2', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('<>%1&<>%2', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SetRange two', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('%1', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('<>%1', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('>%1', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('<%1', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('>=%1', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('<=%1', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('%1..', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('..%1', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('%1|%2', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('%1..%2', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('<>%1&<>%2', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SetRange two', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure State_NewRecord()
    // CLAIM: on a new record the sample cells give the answers of the value tables.
    var
        Observer: Codeunit "Probe Observer";
        Rec: RecordRef;
    begin
        Initialize();
        Rec.Open(Database::"ALT Universal");
        Observer.Observe('samples', Cells.Samples(Rec));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('samples', 'Integer ok: 5 ; Integer E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format ; Integer E: Arithmetic operation resulted in an overflow. | AL:Overflow ; Decimal ok: 1,479,997 / ok: 1479997 ; Duration ok: 7 milliseconds / ok: P0DT0H0M0.007S ; Option ok: Active / ok: 2 ; Enum E: The value "Active" can''t be evaluated into type Option. | Evaluate:Format ; Boolean E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1.5 to System.Int32. | ConversionCast ; Time E: The time is not valid. | InvalidTime ; DateTime ok: 01/17/26 12:00 AM / ok: 2026-01-17T00:00:00Z ; Guid E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument ; Code ok: ACTIVE ; ');
#else
        Observer.Expect('samples', 'Integer ok: 5 ; Integer E: The type NavInteger is unknown. | NotSupportedType ; Integer E: Arithmetic operation resulted in an overflow. | AL:Overflow ; Decimal ok: 1,479,997 / ok: 1479997 ; Duration ok: 7 milliseconds / ok: P0DT0H0M0.007S ; Option ok: Active / ok: 2 ; Enum E: The type NavOption is unknown. | NotSupportedType ; Boolean E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1.5 to System.Int32. | ConversionCast ; Time E: The time is not valid. | InvalidTime ; DateTime ok: 01/17/26 12:00 AM / ok: 2026-01-17T00:00:00Z ; Guid E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ; Code ok: ACTIVE ; ');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure State_Temporary()
    // CLAIM: a temporary record changes no answer.
    var
        Observer: Codeunit "Probe Observer";
        Rec: RecordRef;
    begin
        Initialize();
        Rec.Open(Database::"ALT Universal", true);
        Observer.Observe('samples', Cells.Samples(Rec));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('samples', 'Integer ok: 5 ; Integer E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format ; Integer E: Arithmetic operation resulted in an overflow. | AL:Overflow ; Decimal ok: 1,479,997 / ok: 1479997 ; Duration ok: 7 milliseconds / ok: P0DT0H0M0.007S ; Option ok: Active / ok: 2 ; Enum E: The value "Active" can''t be evaluated into type Option. | Evaluate:Format ; Boolean E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1.5 to System.Int32. | ConversionCast ; Time E: The time is not valid. | InvalidTime ; DateTime ok: 01/17/26 12:00 AM / ok: 2026-01-17T00:00:00Z ; Guid E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument ; Code ok: ACTIVE ; ');
#else
        Observer.Expect('samples', 'Integer ok: 5 ; Integer E: The type NavInteger is unknown. | NotSupportedType ; Integer E: Arithmetic operation resulted in an overflow. | AL:Overflow ; Decimal ok: 1,479,997 / ok: 1479997 ; Duration ok: 7 milliseconds / ok: P0DT0H0M0.007S ; Option ok: Active / ok: 2 ; Enum E: The type NavOption is unknown. | NotSupportedType ; Boolean E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1.5 to System.Int32. | ConversionCast ; Time E: The time is not valid. | InvalidTime ; DateTime ok: 01/17/26 12:00 AM / ok: 2026-01-17T00:00:00Z ; Guid E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ; Code ok: ACTIVE ; ');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure State_FilterGroup1()
    // CLAIM: filter group 1 changes no answer.
    var
        Observer: Codeunit "Probe Observer";
        Rec: RecordRef;
    begin
        Initialize();
        Rec.Open(Database::"ALT Universal");
        Rec.FilterGroup(1);
        Observer.Observe('samples', Cells.Samples(Rec));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('samples', 'Integer ok: 5 ; Integer E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format ; Integer E: Arithmetic operation resulted in an overflow. | AL:Overflow ; Decimal ok: 1,479,997 / ok: 1479997 ; Duration ok: 7 milliseconds / ok: P0DT0H0M0.007S ; Option ok: Active / ok: 2 ; Enum E: The value "Active" can''t be evaluated into type Option. | Evaluate:Format ; Boolean E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1.5 to System.Int32. | ConversionCast ; Time E: The time is not valid. | InvalidTime ; DateTime ok: 01/17/26 12:00 AM / ok: 2026-01-17T00:00:00Z ; Guid E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument ; Code ok: ACTIVE ; ');
#else
        Observer.Expect('samples', 'Integer ok: 5 ; Integer E: The type NavInteger is unknown. | NotSupportedType ; Integer E: Arithmetic operation resulted in an overflow. | AL:Overflow ; Decimal ok: 1,479,997 / ok: 1479997 ; Duration ok: 7 milliseconds / ok: P0DT0H0M0.007S ; Option ok: Active / ok: 2 ; Enum E: The type NavOption is unknown. | NotSupportedType ; Boolean E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1.5 to System.Int32. | ConversionCast ; Time E: The time is not valid. | InvalidTime ; DateTime ok: 01/17/26 12:00 AM / ok: 2026-01-17T00:00:00Z ; Guid E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ; Code ok: ACTIVE ; ');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure State_FilterGroup2()
    // CLAIM: filter group 2 changes no answer.
    var
        Observer: Codeunit "Probe Observer";
        Rec: RecordRef;
    begin
        Initialize();
        Rec.Open(Database::"ALT Universal");
        Rec.FilterGroup(2);
        Observer.Observe('samples', Cells.Samples(Rec));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('samples', 'Integer ok: 5 ; Integer E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format ; Integer E: Arithmetic operation resulted in an overflow. | AL:Overflow ; Decimal ok: 1,479,997 / ok: 1479997 ; Duration ok: 7 milliseconds / ok: P0DT0H0M0.007S ; Option ok: Active / ok: 2 ; Enum E: The value "Active" can''t be evaluated into type Option. | Evaluate:Format ; Boolean E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1.5 to System.Int32. | ConversionCast ; Time E: The time is not valid. | InvalidTime ; DateTime ok: 01/17/26 12:00 AM / ok: 2026-01-17T00:00:00Z ; Guid E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument ; Code ok: ACTIVE ; ');
#else
        Observer.Expect('samples', 'Integer ok: 5 ; Integer E: The type NavInteger is unknown. | NotSupportedType ; Integer E: Arithmetic operation resulted in an overflow. | AL:Overflow ; Decimal ok: 1,479,997 / ok: 1479997 ; Duration ok: 7 milliseconds / ok: P0DT0H0M0.007S ; Option ok: Active / ok: 2 ; Enum E: The type NavOption is unknown. | NotSupportedType ; Boolean E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1.5 to System.Int32. | ConversionCast ; Time E: The time is not valid. | InvalidTime ; DateTime ok: 01/17/26 12:00 AM / ok: 2026-01-17T00:00:00Z ; Guid E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ; Code ok: ACTIVE ; ');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure State_FilterGroupMinus1()
    // CLAIM: filter group -1 changes no answer.
    var
        Observer: Codeunit "Probe Observer";
        Rec: RecordRef;
    begin
        Initialize();
        Rec.Open(Database::"ALT Universal");
        Rec.FilterGroup(-1);
        Observer.Observe('samples', Cells.Samples(Rec));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('samples', 'Integer ok: 5 ; Integer E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format ; Integer E: Arithmetic operation resulted in an overflow. | AL:Overflow ; Decimal ok: 1,479,997 / ok: 1479997 ; Duration ok: 7 milliseconds / ok: P0DT0H0M0.007S ; Option ok: Active / ok: 2 ; Enum E: The value "Active" can''t be evaluated into type Option. | Evaluate:Format ; Boolean E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1.5 to System.Int32. | ConversionCast ; Time E: The time is not valid. | InvalidTime ; DateTime ok: 01/17/26 12:00 AM / ok: 2026-01-17T00:00:00Z ; Guid E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument ; Code ok: ACTIVE ; ');
#else
        Observer.Expect('samples', 'Integer ok: 5 ; Integer E: The type NavInteger is unknown. | NotSupportedType ; Integer E: Arithmetic operation resulted in an overflow. | AL:Overflow ; Decimal ok: 1,479,997 / ok: 1479997 ; Duration ok: 7 milliseconds / ok: P0DT0H0M0.007S ; Option ok: Active / ok: 2 ; Enum E: The type NavOption is unknown. | NotSupportedType ; Boolean E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1.5 to System.Int32. | ConversionCast ; Time E: The time is not valid. | InvalidTime ; DateTime ok: 01/17/26 12:00 AM / ok: 2026-01-17T00:00:00Z ; Guid E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ; Code ok: ACTIVE ; ');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure State_FilterGroup6()
    // CLAIM: filter group 6 changes no answer.
    var
        Observer: Codeunit "Probe Observer";
        Rec: RecordRef;
    begin
        Initialize();
        Rec.Open(Database::"ALT Universal");
        Rec.FilterGroup(6);
        Observer.Observe('samples', Cells.Samples(Rec));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('samples', 'Integer ok: 5 ; Integer E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format ; Integer E: Arithmetic operation resulted in an overflow. | AL:Overflow ; Decimal ok: 1,479,997 / ok: 1479997 ; Duration ok: 7 milliseconds / ok: P0DT0H0M0.007S ; Option ok: Active / ok: 2 ; Enum E: The value "Active" can''t be evaluated into type Option. | Evaluate:Format ; Boolean E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1.5 to System.Int32. | ConversionCast ; Time E: The time is not valid. | InvalidTime ; DateTime ok: 01/17/26 12:00 AM / ok: 2026-01-17T00:00:00Z ; Guid E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument ; Code ok: ACTIVE ; ');
#else
        Observer.Expect('samples', 'Integer ok: 5 ; Integer E: The type NavInteger is unknown. | NotSupportedType ; Integer E: Arithmetic operation resulted in an overflow. | AL:Overflow ; Decimal ok: 1,479,997 / ok: 1479997 ; Duration ok: 7 milliseconds / ok: P0DT0H0M0.007S ; Option ok: Active / ok: 2 ; Enum E: The type NavOption is unknown. | NotSupportedType ; Boolean E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1.5 to System.Int32. | ConversionCast ; Time E: The time is not valid. | InvalidTime ; DateTime ok: 01/17/26 12:00 AM / ok: 2026-01-17T00:00:00Z ; Guid E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ; Code ok: ACTIVE ; ');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure State_StoredRow()
    // CLAIM: a stored row that was read changes no answer.
    var
        Observer: Codeunit "Probe Observer";
        Rec: RecordRef;
        Row: Record "ALT Universal";
    begin
        Initialize();
        Row."Entry No." := 1;
        Row."Integer Field" := 3;
        Row."Date Field" := 20250101D;
        Row.Insert();
        Rec.Open(Database::"ALT Universal");
        Rec.FindFirst();
        Observer.Observe('samples', Cells.Samples(Rec));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('samples', 'Integer ok: 5 ; Integer E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format ; Integer E: Arithmetic operation resulted in an overflow. | AL:Overflow ; Decimal ok: 1,479,997 / ok: 1479997 ; Duration ok: 7 milliseconds / ok: P0DT0H0M0.007S ; Option ok: Active / ok: 2 ; Enum E: The value "Active" can''t be evaluated into type Option. | Evaluate:Format ; Boolean E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1.5 to System.Int32. | ConversionCast ; Time E: The time is not valid. | InvalidTime ; DateTime ok: 01/17/26 12:00 AM / ok: 2026-01-17T00:00:00Z ; Guid E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument ; Code ok: ACTIVE ; ');
#else
        Observer.Expect('samples', 'Integer ok: 5 ; Integer E: The type NavInteger is unknown. | NotSupportedType ; Integer E: Arithmetic operation resulted in an overflow. | AL:Overflow ; Decimal ok: 1,479,997 / ok: 1479997 ; Duration ok: 7 milliseconds / ok: P0DT0H0M0.007S ; Option ok: Active / ok: 2 ; Enum E: The type NavOption is unknown. | NotSupportedType ; Boolean E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1.5 to System.Int32. | ConversionCast ; Time E: The time is not valid. | InvalidTime ; DateTime ok: 01/17/26 12:00 AM / ok: 2026-01-17T00:00:00Z ; Guid E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ; Code ok: ACTIVE ; ');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure State_GetTable()
    // CLAIM: a RecordRef from GetTable changes no answer.
    var
        Observer: Codeunit "Probe Observer";
        Rec: RecordRef;
        Row: Record "ALT Universal";
    begin
        Initialize();
        Row."Entry No." := 1;
        Row."Decimal Field" := 3;
        Rec.GetTable(Row);
        Observer.Observe('samples', Cells.Samples(Rec));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('samples', 'Integer ok: 5 ; Integer E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format ; Integer E: Arithmetic operation resulted in an overflow. | AL:Overflow ; Decimal ok: 1,479,997 / ok: 1479997 ; Duration ok: 7 milliseconds / ok: P0DT0H0M0.007S ; Option ok: Active / ok: 2 ; Enum E: The value "Active" can''t be evaluated into type Option. | Evaluate:Format ; Boolean E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1.5 to System.Int32. | ConversionCast ; Time E: The time is not valid. | InvalidTime ; DateTime ok: 01/17/26 12:00 AM / ok: 2026-01-17T00:00:00Z ; Guid E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument ; Code ok: ACTIVE ; ');
#else
        Observer.Expect('samples', 'Integer ok: 5 ; Integer E: The type NavInteger is unknown. | NotSupportedType ; Integer E: Arithmetic operation resulted in an overflow. | AL:Overflow ; Decimal ok: 1,479,997 / ok: 1479997 ; Duration ok: 7 milliseconds / ok: P0DT0H0M0.007S ; Option ok: Active / ok: 2 ; Enum E: The type NavOption is unknown. | NotSupportedType ; Boolean E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1.5 to System.Int32. | ConversionCast ; Time E: The time is not valid. | InvalidTime ; DateTime ok: 01/17/26 12:00 AM / ok: 2026-01-17T00:00:00Z ; Guid E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ; Code ok: ACTIVE ; ');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure State_KeyRefField()
    // CLAIM: a FieldRef from KeyRef.FieldIndex converts as one from RecordRef.Field.
    var
        Observer: Codeunit "Probe Observer";
        Rec: RecordRef;
        Keys: KeyRef;
        F: FieldRef;
    begin
        Initialize();
        Rec.Open(Database::"ALT Universal");
        Keys := Rec.KeyIndex(1);
        F := Keys.FieldIndex(1);
        Observer.Observe('text digits', Cells.OnFieldRef(F, '5'));
        Observer.Observe('text no number', Cells.OnFieldRef(F, 'XY'));
        Observer.Observe('BigInteger too large', Cells.OnFieldRef(F, 5000000000L));
        Observer.Observe('Date', Cells.OnFieldRef(F, 20260117D));
        Observer.Observe('Decimal', Cells.OnFieldRef(F, 1.5));
        Observer.Observe('DateTime', Cells.OnFieldRef(F, CreateDateTime(20260117D, 120000T)));
        Observer.Expect('text digits', 'ok: 5');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('text no number', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
#else
        Observer.Expect('text no number', 'E: The type NavInteger is unknown. | NotSupportedType');
#endif
        Observer.Expect('BigInteger too large', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('Date', 'ok: 1479997');
        Observer.Expect('Decimal', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1.5 to System.Int32. | ConversionCast');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('DateTime', 'E: The value "01/17/26 12:00 PM" can''t be evaluated into type Integer. | Evaluate:Conversion');
#else
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateTime to System.Int32. | Conversion');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure State_PrimaryKeyField()
    // CLAIM: the primary key field converts as any other Integer field.
    var
        Observer: Codeunit "Probe Observer";
        Rec: RecordRef;
        F: FieldRef;
    begin
        Initialize();
        Rec.Open(Database::"ALT Universal");
        F := Rec.Field(1);
        Observer.Observe('text digits', Cells.OnFieldRef(F, '5'));
        Observer.Observe('text no number', Cells.OnFieldRef(F, 'XY'));
        Observer.Observe('BigInteger too large', Cells.OnFieldRef(F, 5000000000L));
        Observer.Observe('Date', Cells.OnFieldRef(F, 20260117D));
        Observer.Observe('Decimal', Cells.OnFieldRef(F, 1.5));
        Observer.Observe('DateTime', Cells.OnFieldRef(F, CreateDateTime(20260117D, 120000T)));
        Observer.Expect('text digits', 'ok: 5');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('text no number', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
#else
        Observer.Expect('text no number', 'E: The type NavInteger is unknown. | NotSupportedType');
#endif
        Observer.Expect('BigInteger too large', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('Date', 'ok: 1479997');
        Observer.Expect('Decimal', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1.5 to System.Int32. | ConversionCast');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('DateTime', 'E: The value "01/17/26 12:00 PM" can''t be evaluated into type Integer. | Evaluate:Conversion');
#else
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateTime to System.Int32. | Conversion');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure State_FlowFieldCount()
    // CLAIM: a Count FlowField converts as a stored field, but Validate raises FlowFieldValidation where the value converts.
    var
        Observer: Codeunit "Probe Observer";
        Rec: RecordRef;
        F: FieldRef;
    begin
        Initialize();
        Rec.Open(Database::"ALT Parent");
        F := Rec.Field(3);
        Observer.Observe('text digits', Cells.OnFieldRef(F, '5'));
        Observer.Observe('text no number', Cells.OnFieldRef(F, 'XY'));
        Observer.Observe('BigInteger too large', Cells.OnFieldRef(F, 5000000000L));
        Observer.Observe('Date', Cells.OnFieldRef(F, 20260117D));
        Observer.Observe('Decimal', Cells.OnFieldRef(F, 1.5));
        Observer.Observe('DateTime', Cells.OnFieldRef(F, CreateDateTime(20260117D, 120000T)));
        Observer.Expect('text digits', 'ok: 5 ~ dt E: The type of the Child Count FlowField in the ALT Parent table must be Decimal. | FlowFieldValidation ~ dv E: The type of the Child Count FlowField in the ALT Parent table must be Decimal. | FlowFieldValidation');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('text no number', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
#else
        Observer.Expect('text no number', 'E: The type NavInteger is unknown. | NotSupportedType');
#endif
        Observer.Expect('BigInteger too large', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('Date', 'ok: 1479997 ~ dt E: The type of the Child Count FlowField in the ALT Parent table must be Decimal. | FlowFieldValidation ~ dv E: The type of the Child Count FlowField in the ALT Parent table must be Decimal. | FlowFieldValidation');
        Observer.Expect('Decimal', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1.5 to System.Int32. | ConversionCast');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('DateTime', 'E: The value "01/17/26 12:00 PM" can''t be evaluated into type Integer. | Evaluate:Conversion');
#else
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateTime to System.Int32. | Conversion');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure State_FlowFieldLookup()
    // CLAIM: a Lookup FlowField converts as a stored field, but Validate raises FlowFieldValidation where the value converts.
    var
        Observer: Codeunit "Probe Observer";
        Rec: RecordRef;
        F: FieldRef;
    begin
        Initialize();
        Rec.Open(Database::"ALT Parent");
        F := Rec.Field(5);
        Observer.Observe('text digits', Cells.OnFieldRef(F, '5'));
        Observer.Observe('text no number', Cells.OnFieldRef(F, 'XY'));
        Observer.Observe('BigInteger too large', Cells.OnFieldRef(F, 5000000000L));
        Observer.Observe('Date', Cells.OnFieldRef(F, 20260117D));
        Observer.Observe('Decimal', Cells.OnFieldRef(F, 1.5));
        Observer.Observe('DateTime', Cells.OnFieldRef(F, CreateDateTime(20260117D, 120000T)));
        Observer.Expect('text digits', 'ok: 5 ~ dt E: The type of the First Child Code FlowField in the ALT Parent table must be Decimal. | FlowFieldValidation ~ dv E: The type of the First Child Code FlowField in the ALT Parent table must be Decimal. | FlowFieldValidation');
        Observer.Expect('text no number', 'ok: XY ~ dt E: The type of the First Child Code FlowField in the ALT Parent table must be Decimal. | FlowFieldValidation ~ dv E: The type of the First Child Code FlowField in the ALT Parent table must be Decimal. | FlowFieldValidation');
        Observer.Expect('BigInteger too large', 'ok: 5000000000 ~ dt E: The type of the First Child Code FlowField in the ALT Parent table must be Decimal. | FlowFieldValidation ~ dv E: The type of the First Child Code FlowField in the ALT Parent table must be Decimal. | FlowFieldValidation');
        Observer.Expect('Date', 'ok: 01/17/26 ~ dt E: The type of the First Child Code FlowField in the ALT Parent table must be Decimal. | FlowFieldValidation ~ dv E: The type of the First Child Code FlowField in the ALT Parent table must be Decimal. | FlowFieldValidation');
        Observer.Expect('Decimal', 'ok: 1.5 ~ dt E: The type of the First Child Code FlowField in the ALT Parent table must be Decimal. | FlowFieldValidation ~ dv E: The type of the First Child Code FlowField in the ALT Parent table must be Decimal. | FlowFieldValidation');
        Observer.Expect('DateTime', 'ok: 01/17/26 12:00 PM ~ dt E: The type of the First Child Code FlowField in the ALT Parent table must be Decimal. | FlowFieldValidation ~ dv E: The type of the First Child Code FlowField in the ALT Parent table must be Decimal. | FlowFieldValidation');
        Observer.Verify();
    end;

    [Test]
    procedure State_FlowFilterField()
    // CLAIM: a FlowFilter field converts as a stored field.
    var
        Observer: Codeunit "Probe Observer";
        Rec: RecordRef;
        F: FieldRef;
    begin
        Initialize();
        Rec.Open(Database::"REC FRef Convert Row");
        F := Rec.Field(2);
        Observer.Observe('Integer text digits', Cells.OnFieldRef(F, '5'));
        Observer.Observe('Integer text no number', Cells.OnFieldRef(F, 'XY'));
        Observer.Observe('Integer BigInteger too large', Cells.OnFieldRef(F, 5000000000L));
        Observer.Observe('Integer Date', Cells.OnFieldRef(F, 20260117D));
        Observer.Observe('Integer Decimal', Cells.OnFieldRef(F, 1.5));
        Observer.Observe('Integer DateTime', Cells.OnFieldRef(F, CreateDateTime(20260117D, 120000T)));
        F := Rec.Field(3);
        Observer.Observe('Date text digits', Cells.OnFieldRef(F, '5'));
        Observer.Observe('Date text no number', Cells.OnFieldRef(F, 'XY'));
        Observer.Observe('Date BigInteger too large', Cells.OnFieldRef(F, 5000000000L));
        Observer.Observe('Date Date', Cells.OnFieldRef(F, 20260117D));
        Observer.Observe('Date Decimal', Cells.OnFieldRef(F, 1.5));
        Observer.Observe('Date DateTime', Cells.OnFieldRef(F, CreateDateTime(20260117D, 120000T)));
        F := Rec.Field(4);
        Observer.Observe('Code text digits', Cells.OnFieldRef(F, '5'));
        Observer.Observe('Code text no number', Cells.OnFieldRef(F, 'XY'));
        Observer.Observe('Code BigInteger too large', Cells.OnFieldRef(F, 5000000000L));
        Observer.Observe('Code Date', Cells.OnFieldRef(F, 20260117D));
        Observer.Observe('Code Decimal', Cells.OnFieldRef(F, 1.5));
        Observer.Observe('Code DateTime', Cells.OnFieldRef(F, CreateDateTime(20260117D, 120000T)));
        Observer.Expect('Integer text digits', 'ok: 5');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer text no number', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
#else
        Observer.Expect('Integer text no number', 'E: The type NavInteger is unknown. | NotSupportedType');
#endif
        Observer.Expect('Integer BigInteger too large', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('Integer Date', 'ok: 1479997');
        Observer.Expect('Integer Decimal', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1.5 to System.Int32. | ConversionCast');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer DateTime', 'E: The value "01/17/26 12:00 PM" can''t be evaluated into type Integer. | Evaluate:Conversion');
        Observer.Expect('Date text digits', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Date text no number', 'E: The format of the Date ''XY'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Date BigInteger too large', 'E: The format of the Date ''5000000000'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else
        Observer.Expect('Integer DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateTime to System.Int32. | Conversion');
        Observer.Expect('Date text digits', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Date text no number', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Date BigInteger too large', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('Date Date', 'ok: 01/17/26 / ok: 2026-01-17');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date Decimal', 'E: The format of the Date ''1.5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else
        Observer.Expect('Date Decimal', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
#endif
        Observer.Expect('Date DateTime', 'E: The date is not valid. | DateInvalid');
        Observer.Expect('Code text digits', 'ok: 5');
        Observer.Expect('Code text no number', 'ok: XY');
        Observer.Expect('Code BigInteger too large', 'ok: 5000000000');
        Observer.Expect('Code Date', 'ok: 01/17/26');
        Observer.Expect('Code Decimal', 'ok: 1.5');
        Observer.Expect('Code DateTime', 'ok: 01/17/26 12:00 PM');
        Observer.Verify();
    end;

    [Test]
    procedure State_ExtensionField()
    // CLAIM: a field of a table extension converts as a field of the table.
    var
        Observer: Codeunit "Probe Observer";
        Rec: RecordRef;
        F: FieldRef;
    begin
        Initialize();
        Rec.Open(Database::"REC FRef Convert Row");
        F := Rec.Field(96105);
        Observer.Observe('Integer text digits', Cells.OnFieldRef(F, '5'));
        Observer.Observe('Integer text no number', Cells.OnFieldRef(F, 'XY'));
        Observer.Observe('Integer BigInteger too large', Cells.OnFieldRef(F, 5000000000L));
        Observer.Observe('Integer Date', Cells.OnFieldRef(F, 20260117D));
        Observer.Observe('Integer Decimal', Cells.OnFieldRef(F, 1.5));
        Observer.Observe('Integer DateTime', Cells.OnFieldRef(F, CreateDateTime(20260117D, 120000T)));
        F := Rec.Field(96106);
        Observer.Observe('Date text digits', Cells.OnFieldRef(F, '5'));
        Observer.Observe('Date text no number', Cells.OnFieldRef(F, 'XY'));
        Observer.Observe('Date BigInteger too large', Cells.OnFieldRef(F, 5000000000L));
        Observer.Observe('Date Date', Cells.OnFieldRef(F, 20260117D));
        Observer.Observe('Date Decimal', Cells.OnFieldRef(F, 1.5));
        Observer.Observe('Date DateTime', Cells.OnFieldRef(F, CreateDateTime(20260117D, 120000T)));
        F := Rec.Field(96107);
        Observer.Observe('Code text digits', Cells.OnFieldRef(F, '5'));
        Observer.Observe('Code text no number', Cells.OnFieldRef(F, 'XY'));
        Observer.Observe('Code BigInteger too large', Cells.OnFieldRef(F, 5000000000L));
        Observer.Observe('Code Date', Cells.OnFieldRef(F, 20260117D));
        Observer.Observe('Code Decimal', Cells.OnFieldRef(F, 1.5));
        Observer.Observe('Code DateTime', Cells.OnFieldRef(F, CreateDateTime(20260117D, 120000T)));
        Observer.Expect('Integer text digits', 'ok: 5');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer text no number', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
#else
        Observer.Expect('Integer text no number', 'E: The type NavInteger is unknown. | NotSupportedType');
#endif
        Observer.Expect('Integer BigInteger too large', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('Integer Date', 'ok: 1479997');
        Observer.Expect('Integer Decimal', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1.5 to System.Int32. | ConversionCast');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer DateTime', 'E: The value "01/17/26 12:00 PM" can''t be evaluated into type Integer. | Evaluate:Conversion');
        Observer.Expect('Date text digits', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Date text no number', 'E: The format of the Date ''XY'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Date BigInteger too large', 'E: The format of the Date ''5000000000'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else
        Observer.Expect('Integer DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateTime to System.Int32. | Conversion');
        Observer.Expect('Date text digits', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Date text no number', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Date BigInteger too large', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('Date Date', 'ok: 01/17/26 / ok: 2026-01-17');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date Decimal', 'E: The format of the Date ''1.5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else
        Observer.Expect('Date Decimal', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
#endif
        Observer.Expect('Date DateTime', 'E: The date is not valid. | DateInvalid');
        Observer.Expect('Code text digits', 'ok: 5');
        Observer.Expect('Code text no number', 'ok: XY');
        Observer.Expect('Code BigInteger too large', 'ok: 5000000000');
        Observer.Expect('Code Date', 'ok: 01/17/26');
        Observer.Expect('Code Decimal', 'ok: 1.5');
        Observer.Expect('Code DateTime', 'ok: 01/17/26 12:00 PM');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRecordInteger(var Row: Record "ALT Universal"; M: Text; V: Variant)
    begin
        case M of
            'r':
                Row.SetRange("Integer Field", V);
            'f':
                Row.SetFilter("Integer Field", '%1', V);
            'n':
                Row.SetFilter("Integer Field", '<>%1', V);
            'rr':
                Row.SetRange("Integer Field", V, V);
            'ff':
                Row.SetFilter("Integer Field", '%1|%2', V, V);
            'd':
                Row.Validate("Integer Field", V);
        end;
    end;

    local procedure RecordInteger(M: Text; V: Variant): Text
    var
        Row: Record "ALT Universal";
        Ok: Boolean;
    begin
        ClearLastError();
        Ok := TryRecordInteger(Row, M, V);
        if not Ok then
            exit('E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
        if M = 'd' then
            exit('ok: ' + Format(Row."Integer Field", 0, 9));
        exit('ok: ' + Row.GetFilter("Integer Field"));
    end;

    [TryFunction]
    local procedure TryRecordDecimal(var Row: Record "ALT Universal"; M: Text; V: Variant)
    begin
        case M of
            'r':
                Row.SetRange("Decimal Field", V);
            'f':
                Row.SetFilter("Decimal Field", '%1', V);
            'n':
                Row.SetFilter("Decimal Field", '<>%1', V);
            'rr':
                Row.SetRange("Decimal Field", V, V);
            'ff':
                Row.SetFilter("Decimal Field", '%1|%2', V, V);
            'd':
                Row.Validate("Decimal Field", V);
        end;
    end;

    local procedure RecordDecimal(M: Text; V: Variant): Text
    var
        Row: Record "ALT Universal";
        Ok: Boolean;
    begin
        ClearLastError();
        Ok := TryRecordDecimal(Row, M, V);
        if not Ok then
            exit('E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
        if M = 'd' then
            exit('ok: ' + Format(Row."Decimal Field", 0, 9));
        exit('ok: ' + Row.GetFilter("Decimal Field"));
    end;

    [TryFunction]
    local procedure TryRecordBoolean(var Row: Record "ALT Universal"; M: Text; V: Variant)
    begin
        case M of
            'r':
                Row.SetRange("Boolean Field", V);
            'f':
                Row.SetFilter("Boolean Field", '%1', V);
            'n':
                Row.SetFilter("Boolean Field", '<>%1', V);
            'rr':
                Row.SetRange("Boolean Field", V, V);
            'ff':
                Row.SetFilter("Boolean Field", '%1|%2', V, V);
            'd':
                Row.Validate("Boolean Field", V);
        end;
    end;

    local procedure RecordBoolean(M: Text; V: Variant): Text
    var
        Row: Record "ALT Universal";
        Ok: Boolean;
    begin
        ClearLastError();
        Ok := TryRecordBoolean(Row, M, V);
        if not Ok then
            exit('E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
        if M = 'd' then
            exit('ok: ' + Format(Row."Boolean Field", 0, 9));
        exit('ok: ' + Row.GetFilter("Boolean Field"));
    end;

    [TryFunction]
    local procedure TryRecordDate(var Row: Record "ALT Universal"; M: Text; V: Variant)
    begin
        case M of
            'r':
                Row.SetRange("Date Field", V);
            'f':
                Row.SetFilter("Date Field", '%1', V);
            'n':
                Row.SetFilter("Date Field", '<>%1', V);
            'rr':
                Row.SetRange("Date Field", V, V);
            'ff':
                Row.SetFilter("Date Field", '%1|%2', V, V);
            'd':
                Row.Validate("Date Field", V);
        end;
    end;

    local procedure RecordDate(M: Text; V: Variant): Text
    var
        Row: Record "ALT Universal";
        Ok: Boolean;
    begin
        ClearLastError();
        Ok := TryRecordDate(Row, M, V);
        if not Ok then
            exit('E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
        if M = 'd' then
            exit('ok: ' + Format(Row."Date Field", 0, 9));
        exit('ok: ' + Row.GetFilter("Date Field"));
    end;

    [TryFunction]
    local procedure TryRecordTime(var Row: Record "ALT Universal"; M: Text; V: Variant)
    begin
        case M of
            'r':
                Row.SetRange("Time Field", V);
            'f':
                Row.SetFilter("Time Field", '%1', V);
            'n':
                Row.SetFilter("Time Field", '<>%1', V);
            'rr':
                Row.SetRange("Time Field", V, V);
            'ff':
                Row.SetFilter("Time Field", '%1|%2', V, V);
            'd':
                Row.Validate("Time Field", V);
        end;
    end;

    local procedure RecordTime(M: Text; V: Variant): Text
    var
        Row: Record "ALT Universal";
        Ok: Boolean;
    begin
        ClearLastError();
        Ok := TryRecordTime(Row, M, V);
        if not Ok then
            exit('E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
        if M = 'd' then
            exit('ok: ' + Format(Row."Time Field", 0, 9));
        exit('ok: ' + Row.GetFilter("Time Field"));
    end;

    [TryFunction]
    local procedure TryRecordDateTime(var Row: Record "ALT Universal"; M: Text; V: Variant)
    begin
        case M of
            'r':
                Row.SetRange("DateTime Field", V);
            'f':
                Row.SetFilter("DateTime Field", '%1', V);
            'n':
                Row.SetFilter("DateTime Field", '<>%1', V);
            'rr':
                Row.SetRange("DateTime Field", V, V);
            'ff':
                Row.SetFilter("DateTime Field", '%1|%2', V, V);
            'd':
                Row.Validate("DateTime Field", V);
        end;
    end;

    local procedure RecordDateTime(M: Text; V: Variant): Text
    var
        Row: Record "ALT Universal";
        Ok: Boolean;
    begin
        ClearLastError();
        Ok := TryRecordDateTime(Row, M, V);
        if not Ok then
            exit('E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
        if M = 'd' then
            exit('ok: ' + Format(Row."DateTime Field", 0, 9));
        exit('ok: ' + Row.GetFilter("DateTime Field"));
    end;

    [TryFunction]
    local procedure TryRecordDuration(var Row: Record "ALT Universal"; M: Text; V: Variant)
    begin
        case M of
            'r':
                Row.SetRange("Duration Field", V);
            'f':
                Row.SetFilter("Duration Field", '%1', V);
            'n':
                Row.SetFilter("Duration Field", '<>%1', V);
            'rr':
                Row.SetRange("Duration Field", V, V);
            'ff':
                Row.SetFilter("Duration Field", '%1|%2', V, V);
            'd':
                Row.Validate("Duration Field", V);
        end;
    end;

    local procedure RecordDuration(M: Text; V: Variant): Text
    var
        Row: Record "ALT Universal";
        Ok: Boolean;
    begin
        ClearLastError();
        Ok := TryRecordDuration(Row, M, V);
        if not Ok then
            exit('E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
        if M = 'd' then
            exit('ok: ' + Format(Row."Duration Field", 0, 9));
        exit('ok: ' + Row.GetFilter("Duration Field"));
    end;

    [TryFunction]
    local procedure TryRecordGuid(var Row: Record "ALT Universal"; M: Text; V: Variant)
    begin
        case M of
            'r':
                Row.SetRange("Guid Field", V);
            'f':
                Row.SetFilter("Guid Field", '%1', V);
            'n':
                Row.SetFilter("Guid Field", '<>%1', V);
            'rr':
                Row.SetRange("Guid Field", V, V);
            'ff':
                Row.SetFilter("Guid Field", '%1|%2', V, V);
            'd':
                Row.Validate("Guid Field", V);
        end;
    end;

    local procedure RecordGuid(M: Text; V: Variant): Text
    var
        Row: Record "ALT Universal";
        Ok: Boolean;
    begin
        ClearLastError();
        Ok := TryRecordGuid(Row, M, V);
        if not Ok then
            exit('E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
        if M = 'd' then
            exit('ok: ' + Format(Row."Guid Field", 0, 9));
        exit('ok: ' + Row.GetFilter("Guid Field"));
    end;

    [TryFunction]
    local procedure TryRecordOption(var Row: Record "ALT Universal"; M: Text; V: Variant)
    begin
        case M of
            'r':
                Row.SetRange("Option Field", V);
            'f':
                Row.SetFilter("Option Field", '%1', V);
            'n':
                Row.SetFilter("Option Field", '<>%1', V);
            'rr':
                Row.SetRange("Option Field", V, V);
            'ff':
                Row.SetFilter("Option Field", '%1|%2', V, V);
            'd':
                Row.Validate("Option Field", V);
        end;
    end;

    local procedure RecordOption(M: Text; V: Variant): Text
    var
        Row: Record "ALT Universal";
        Ok: Boolean;
    begin
        ClearLastError();
        Ok := TryRecordOption(Row, M, V);
        if not Ok then
            exit('E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
        if M = 'd' then
            exit('ok: ' + Format(Row."Option Field", 0, 9));
        exit('ok: ' + Row.GetFilter("Option Field"));
    end;

    [TryFunction]
    local procedure TryRecordCode(var Row: Record "ALT Universal"; M: Text; V: Variant)
    begin
        case M of
            'r':
                Row.SetRange("Code Field", V);
            'f':
                Row.SetFilter("Code Field", '%1', V);
            'n':
                Row.SetFilter("Code Field", '<>%1', V);
            'rr':
                Row.SetRange("Code Field", V, V);
            'ff':
                Row.SetFilter("Code Field", '%1|%2', V, V);
            'd':
                Row.Validate("Code Field", V);
        end;
    end;

    local procedure RecordCode(M: Text; V: Variant): Text
    var
        Row: Record "ALT Universal";
        Ok: Boolean;
    begin
        ClearLastError();
        Ok := TryRecordCode(Row, M, V);
        if not Ok then
            exit('E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
        if M = 'd' then
            exit('ok: ' + Format(Row."Code Field", 0, 9));
        exit('ok: ' + Row.GetFilter("Code Field"));
    end;

    [Test]
    procedure RecordCalls_Variant_IntoInteger()
    // CLAIM: a Variant given to an Integer field by Record.SetRange, SetFilter and Validate converts or raises as through a
    //   FieldRef.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('SetRange 5', RecordInteger('r', '5'));
        Observer.Observe('SetFilter 5', RecordInteger('f', '5'));
        Observer.Observe('SetFilter not equal 5', RecordInteger('n', '5'));
        Observer.Observe('SetRange two 5', RecordInteger('rr', '5'));
        Observer.Observe('SetFilter two 5', RecordInteger('ff', '5'));
        Observer.Observe('Validate 5', RecordInteger('d', '5'));
        Observer.Observe('SetRange XY', RecordInteger('r', 'XY'));
        Observer.Observe('SetFilter XY', RecordInteger('f', 'XY'));
        Observer.Observe('SetFilter not equal XY', RecordInteger('n', 'XY'));
        Observer.Observe('SetRange two XY', RecordInteger('rr', 'XY'));
        Observer.Observe('SetFilter two XY', RecordInteger('ff', 'XY'));
        Observer.Observe('Validate XY', RecordInteger('d', 'XY'));
        Observer.Observe('SetRange 20260117D', RecordInteger('r', 20260117D));
        Observer.Observe('SetFilter 20260117D', RecordInteger('f', 20260117D));
        Observer.Observe('SetFilter not equal 20260117D', RecordInteger('n', 20260117D));
        Observer.Observe('SetRange two 20260117D', RecordInteger('rr', 20260117D));
        Observer.Observe('SetFilter two 20260117D', RecordInteger('ff', 20260117D));
        Observer.Observe('Validate 20260117D', RecordInteger('d', 20260117D));
        Observer.Expect('SetRange 5', 'ok: 5');
        Observer.Expect('SetFilter 5', 'ok: 5');
        Observer.Expect('SetFilter not equal 5', 'ok: <>5');
        Observer.Expect('SetRange two 5', 'ok: 5');
        Observer.Expect('SetFilter two 5', 'ok: 5|5');
        Observer.Expect('Validate 5', 'ok: 5');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SetRange XY', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('SetFilter XY', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('SetFilter not equal XY', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('SetRange two XY', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('SetFilter two XY', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('Validate XY', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
#else
        Observer.Expect('SetRange XY', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('SetFilter XY', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('SetFilter not equal XY', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('SetRange two XY', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('SetFilter two XY', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('Validate XY', 'E: The type NavInteger is unknown. | NotSupportedType');
#endif
        Observer.Expect('SetRange 20260117D', 'ok: 1479997');
        Observer.Expect('SetFilter 20260117D', 'ok: 1479997');
        Observer.Expect('SetFilter not equal 20260117D', 'ok: <>1479997');
        Observer.Expect('SetRange two 20260117D', 'ok: 1479997');
        Observer.Expect('SetFilter two 20260117D', 'ok: 1479997|1479997');
        Observer.Expect('Validate 20260117D', 'ok: 1479997');
        Observer.Verify();
    end;

    [Test]
    procedure RecordCalls_Variant_IntoDecimal()
    // CLAIM: a Variant given to a Decimal field by Record.SetRange, SetFilter and Validate converts or raises as through a
    //   FieldRef.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('SetRange 1,000', RecordDecimal('r', '1,000'));
        Observer.Observe('SetFilter 1,000', RecordDecimal('f', '1,000'));
        Observer.Observe('SetFilter not equal 1,000', RecordDecimal('n', '1,000'));
        Observer.Observe('SetRange two 1,000', RecordDecimal('rr', '1,000'));
        Observer.Observe('SetFilter two 1,000', RecordDecimal('ff', '1,000'));
        Observer.Observe('Validate 1,000', RecordDecimal('d', '1,000'));
        Observer.Observe('SetRange true', RecordDecimal('r', true));
        Observer.Observe('SetFilter true', RecordDecimal('f', true));
        Observer.Observe('SetFilter not equal true', RecordDecimal('n', true));
        Observer.Observe('SetRange two true', RecordDecimal('rr', true));
        Observer.Observe('SetFilter two true', RecordDecimal('ff', true));
        Observer.Observe('Validate true', RecordDecimal('d', true));
        Observer.Expect('SetRange 1,000', 'ok: 1,000');
        Observer.Expect('SetFilter 1,000', 'ok: 1,000');
        Observer.Expect('SetFilter not equal 1,000', 'ok: <>1,000');
        Observer.Expect('SetRange two 1,000', 'ok: 1,000');
        Observer.Expect('SetFilter two 1,000', 'ok: 1,000|1,000');
        Observer.Expect('Validate 1,000', 'ok: 1000');
        Observer.Expect('SetRange true', 'ok: 1');
        Observer.Expect('SetFilter true', 'ok: 1');
        Observer.Expect('SetFilter not equal true', 'ok: <>1');
        Observer.Expect('SetRange two true', 'ok: 1');
        Observer.Expect('SetFilter two true', 'ok: 1|1');
        Observer.Expect('Validate true', 'ok: 1');
        Observer.Verify();
    end;

    [Test]
    procedure RecordCalls_Variant_IntoBoolean()
    // CLAIM: a Variant given to a Boolean field by Record.SetRange, SetFilter and Validate converts or raises as through a
    //   FieldRef.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('SetRange Text 5', RecordBoolean('r', '5'));
        Observer.Observe('SetFilter Text 5', RecordBoolean('f', '5'));
        Observer.Observe('SetFilter not equal Text 5', RecordBoolean('n', '5'));
        Observer.Observe('SetRange two Text 5', RecordBoolean('rr', '5'));
        Observer.Observe('SetFilter two Text 5', RecordBoolean('ff', '5'));
        Observer.Observe('Validate Text 5', RecordBoolean('d', '5'));
        Observer.Observe('SetRange Integer 5', RecordBoolean('r', 5));
        Observer.Observe('SetFilter Integer 5', RecordBoolean('f', 5));
        Observer.Observe('SetFilter not equal Integer 5', RecordBoolean('n', 5));
        Observer.Observe('SetRange two Integer 5', RecordBoolean('rr', 5));
        Observer.Observe('SetFilter two Integer 5', RecordBoolean('ff', 5));
        Observer.Observe('Validate Integer 5', RecordBoolean('d', 5));
        Observer.Expect('SetRange Text 5', 'ok: Yes');
        Observer.Expect('SetFilter Text 5', 'ok: Yes');
        Observer.Expect('SetFilter not equal Text 5', 'ok: <>Yes');
        Observer.Expect('SetRange two Text 5', 'ok: Yes');
        Observer.Expect('SetFilter two Text 5', 'ok: Yes|Yes');
        Observer.Expect('Validate Text 5', 'ok: true');
        Observer.Expect('SetRange Integer 5', 'ok: Yes');
        Observer.Expect('SetFilter Integer 5', 'ok: Yes');
        Observer.Expect('SetFilter not equal Integer 5', 'ok: <>Yes');
        Observer.Expect('SetRange two Integer 5', 'ok: Yes');
        Observer.Expect('SetFilter two Integer 5', 'ok: Yes|Yes');
        Observer.Expect('Validate Integer 5', 'ok: true');
        Observer.Verify();
    end;

    [Test]
    procedure RecordCalls_Variant_IntoDate()
    // CLAIM: a Variant given to a Date field by Record.SetRange, SetFilter and Validate converts or raises as through a FieldRef.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('SetRange 5', RecordDate('r', 5));
        Observer.Observe('SetFilter 5', RecordDate('f', 5));
        Observer.Observe('SetFilter not equal 5', RecordDate('n', 5));
        Observer.Observe('SetRange two 5', RecordDate('rr', 5));
        Observer.Observe('SetFilter two 5', RecordDate('ff', 5));
        Observer.Observe('Validate 5', RecordDate('d', 5));
        Observer.Observe('SetRange 2026-01-17', RecordDate('r', '2026-01-17'));
        Observer.Observe('SetFilter 2026-01-17', RecordDate('f', '2026-01-17'));
        Observer.Observe('SetFilter not equal 2026-01-17', RecordDate('n', '2026-01-17'));
        Observer.Observe('SetRange two 2026-01-17', RecordDate('rr', '2026-01-17'));
        Observer.Observe('SetFilter two 2026-01-17', RecordDate('ff', '2026-01-17'));
        Observer.Observe('Validate 2026-01-17', RecordDate('d', '2026-01-17'));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SetRange 5', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('SetFilter 5', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('SetFilter not equal 5', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('SetRange two 5', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('SetFilter two 5', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Validate 5', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('SetRange 2026-01-17', 'E: The format of the Date ''2026-01-17'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('SetFilter 2026-01-17', 'E: The format of the Date ''2026-01-17'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('SetFilter not equal 2026-01-17', 'E: The format of the Date ''2026-01-17'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('SetRange two 2026-01-17', 'E: The format of the Date ''2026-01-17'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('SetFilter two 2026-01-17', 'E: The format of the Date ''2026-01-17'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Validate 2026-01-17', 'E: The format of the Date ''2026-01-17'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else
        Observer.Expect('SetRange 5', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('SetFilter 5', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('SetFilter not equal 5', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('SetRange two 5', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('SetFilter two 5', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('Validate 5', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('SetRange 2026-01-17', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('SetFilter 2026-01-17', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('SetFilter not equal 2026-01-17', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('SetRange two 2026-01-17', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('SetFilter two 2026-01-17', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Validate 2026-01-17', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure RecordCalls_Variant_IntoTime()
    // CLAIM: a Variant given to a Time field by Record.SetRange, SetFilter and Validate converts or raises as through a FieldRef.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('SetRange CreateDateTime(20260117D, 120000T)', RecordTime('r', CreateDateTime(20260117D, 120000T)));
        Observer.Observe('SetFilter CreateDateTime(20260117D, 120000T)', RecordTime('f', CreateDateTime(20260117D, 120000T)));
        Observer.Observe('SetFilter not equal CreateDateTime(20260117D, 120000T)', RecordTime('n', CreateDateTime(20260117D, 120000T)));
        Observer.Observe('SetRange two CreateDateTime(20260117D, 120000T)', RecordTime('rr', CreateDateTime(20260117D, 120000T)));
        Observer.Observe('SetFilter two CreateDateTime(20260117D, 120000T)', RecordTime('ff', CreateDateTime(20260117D, 120000T)));
        Observer.Observe('Validate CreateDateTime(20260117D, 120000T)', RecordTime('d', CreateDateTime(20260117D, 120000T)));
        Observer.Expect('SetRange CreateDateTime(20260117D, 120000T)', 'E: The time is not valid. | InvalidTime');
        Observer.Expect('SetFilter CreateDateTime(20260117D, 120000T)', 'E: The time is not valid. | InvalidTime');
        Observer.Expect('SetFilter not equal CreateDateTime(20260117D, 120000T)', 'E: The time is not valid. | InvalidTime');
        Observer.Expect('SetRange two CreateDateTime(20260117D, 120000T)', 'E: The time is not valid. | InvalidTime');
        Observer.Expect('SetFilter two CreateDateTime(20260117D, 120000T)', 'E: The time is not valid. | InvalidTime');
        Observer.Expect('Validate CreateDateTime(20260117D, 120000T)', 'E: The time is not valid. | InvalidTime');
        Observer.Verify();
    end;

    [Test]
    procedure RecordCalls_Variant_IntoDateTime()
    // CLAIM: a Variant given to a DateTime field by Record.SetRange, SetFilter and Validate converts or raises as through a
    //   FieldRef.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('SetRange 20260117D', RecordDateTime('r', 20260117D));
        Observer.Observe('SetFilter 20260117D', RecordDateTime('f', 20260117D));
        Observer.Observe('SetFilter not equal 20260117D', RecordDateTime('n', 20260117D));
        Observer.Observe('SetRange two 20260117D', RecordDateTime('rr', 20260117D));
        Observer.Observe('SetFilter two 20260117D', RecordDateTime('ff', 20260117D));
        Observer.Observe('Validate 20260117D', RecordDateTime('d', 20260117D));
        Observer.Expect('SetRange 20260117D', 'ok: 01/17/26 12:00 AM');
        Observer.Expect('SetFilter 20260117D', 'ok: 01/17/26 12:00 AM');
        Observer.Expect('SetFilter not equal 20260117D', 'ok: <>01/17/26 12:00 AM');
        Observer.Expect('SetRange two 20260117D', 'ok: 01/17/26 12:00 AM');
        Observer.Expect('SetFilter two 20260117D', 'ok: 01/17/26 12:00 AM|01/17/26 12:00 AM');
        Observer.Expect('Validate 20260117D', 'ok: 2026-01-17T00:00:00Z');
        Observer.Verify();
    end;

    [Test]
    procedure RecordCalls_Variant_IntoDuration()
    // CLAIM: a Variant given to a Duration field by Record.SetRange, SetFilter and Validate converts or raises as through a
    //   FieldRef.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('SetRange 7', RecordDuration('r', '7'));
        Observer.Observe('SetFilter 7', RecordDuration('f', '7'));
        Observer.Observe('SetFilter not equal 7', RecordDuration('n', '7'));
        Observer.Observe('SetRange two 7', RecordDuration('rr', '7'));
        Observer.Observe('SetFilter two 7', RecordDuration('ff', '7'));
        Observer.Observe('Validate 7', RecordDuration('d', '7'));
        Observer.Expect('SetRange 7', 'ok: 7 milliseconds');
        Observer.Expect('SetFilter 7', 'ok: 7 milliseconds');
        Observer.Expect('SetFilter not equal 7', 'ok: <>7 milliseconds');
        Observer.Expect('SetRange two 7', 'ok: 7 milliseconds');
        Observer.Expect('SetFilter two 7', 'ok: 7 milliseconds|7 milliseconds');
        Observer.Expect('Validate 7', 'ok: P0DT0H0M0.007S');
        Observer.Verify();
    end;

    [Test]
    procedure RecordCalls_Variant_IntoGuid()
    // CLAIM: a Variant given to a Guid field by Record.SetRange, SetFilter and Validate converts or raises as through a FieldRef.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('SetRange {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', RecordGuid('r', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Observer.Observe('SetFilter {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', RecordGuid('f', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Observer.Observe('SetFilter not equal {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', RecordGuid('n', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Observer.Observe('SetRange two {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', RecordGuid('rr', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Observer.Observe('SetFilter two {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', RecordGuid('ff', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Observer.Observe('Validate {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', RecordGuid('d', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Observer.Observe('SetRange XY', RecordGuid('r', 'XY'));
        Observer.Observe('SetFilter XY', RecordGuid('f', 'XY'));
        Observer.Observe('SetFilter not equal XY', RecordGuid('n', 'XY'));
        Observer.Observe('SetRange two XY', RecordGuid('rr', 'XY'));
        Observer.Observe('SetFilter two XY', RecordGuid('ff', 'XY'));
        Observer.Observe('Validate XY', RecordGuid('d', 'XY'));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SetRange {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SetFilter {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SetFilter not equal {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SetRange two {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SetFilter two {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('Validate {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SetRange XY', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SetFilter XY', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SetFilter not equal XY', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SetRange two XY', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SetFilter two XY', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('Validate XY', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SetRange {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SetFilter {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SetFilter not equal {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SetRange two {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SetFilter two {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('Validate {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SetRange XY', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SetFilter XY', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SetFilter not equal XY', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SetRange two XY', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SetFilter two XY', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('Validate XY', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure RecordCalls_Variant_IntoOption()
    // CLAIM: a Variant given to an Option field by Record.SetRange, SetFilter and Validate converts or raises as through a
    //   FieldRef.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('SetRange 2', RecordOption('r', '2'));
        Observer.Observe('SetFilter 2', RecordOption('f', '2'));
        Observer.Observe('SetFilter not equal 2', RecordOption('n', '2'));
        Observer.Observe('SetRange two 2', RecordOption('rr', '2'));
        Observer.Observe('SetFilter two 2', RecordOption('ff', '2'));
        Observer.Observe('Validate 2', RecordOption('d', '2'));
        Observer.Observe('SetRange Active', RecordOption('r', 'Active'));
        Observer.Observe('SetFilter Active', RecordOption('f', 'Active'));
        Observer.Observe('SetFilter not equal Active', RecordOption('n', 'Active'));
        Observer.Observe('SetRange two Active', RecordOption('rr', 'Active'));
        Observer.Observe('SetFilter two Active', RecordOption('ff', 'Active'));
        Observer.Observe('Validate Active', RecordOption('d', 'Active'));
        Observer.Expect('SetRange 2', 'ok: Active');
        Observer.Expect('SetFilter 2', 'ok: Active');
        Observer.Expect('SetFilter not equal 2', 'ok: <>Active');
        Observer.Expect('SetRange two 2', 'ok: Active');
        Observer.Expect('SetFilter two 2', 'ok: Active|Active');
        Observer.Expect('Validate 2', 'ok: 2');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SetRange Active', 'E: The value "Active" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('SetFilter Active', 'E: The value "Active" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('SetFilter not equal Active', 'E: The value "Active" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('SetRange two Active', 'E: The value "Active" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('SetFilter two Active', 'E: The value "Active" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Validate Active', 'E: The value "Active" can''t be evaluated into type Option. | Evaluate:Format');
#else
        Observer.Expect('SetRange Active', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('SetFilter Active', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('SetFilter not equal Active', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('SetRange two Active', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('SetFilter two Active', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Validate Active', 'E: The type NavOption is unknown. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure RecordCalls_Variant_IntoCode()
    // CLAIM: a Variant given to a Code field by Record.SetRange, SetFilter and Validate converts or raises as through a FieldRef.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('SetRange 20260117D', RecordCode('r', 20260117D));
        Observer.Observe('SetFilter 20260117D', RecordCode('f', 20260117D));
        Observer.Observe('SetFilter not equal 20260117D', RecordCode('n', 20260117D));
        Observer.Observe('SetRange two 20260117D', RecordCode('rr', 20260117D));
        Observer.Observe('SetFilter two 20260117D', RecordCode('ff', 20260117D));
        Observer.Observe('Validate 20260117D', RecordCode('d', 20260117D));
        Observer.Observe('SetRange 1.5', RecordCode('r', 1.5));
        Observer.Observe('SetFilter 1.5', RecordCode('f', 1.5));
        Observer.Observe('SetFilter not equal 1.5', RecordCode('n', 1.5));
        Observer.Observe('SetRange two 1.5', RecordCode('rr', 1.5));
        Observer.Observe('SetFilter two 1.5', RecordCode('ff', 1.5));
        Observer.Observe('Validate 1.5', RecordCode('d', 1.5));
        Observer.Expect('SetRange 20260117D', 'ok: 01/17/26');
        Observer.Expect('SetFilter 20260117D', 'ok: 01/17/26');
        Observer.Expect('SetFilter not equal 20260117D', 'ok: <>01/17/26');
        Observer.Expect('SetRange two 20260117D', 'ok: 01/17/26');
        Observer.Expect('SetFilter two 20260117D', 'ok: 01/17/26|01/17/26');
        Observer.Expect('Validate 20260117D', 'ok: 01/17/26');
        Observer.Expect('SetRange 1.5', 'ok: 1.5');
        Observer.Expect('SetFilter 1.5', 'ok: 1.5');
        Observer.Expect('SetFilter not equal 1.5', 'ok: <>1.5');
        Observer.Expect('SetRange two 1.5', 'ok: 1.5');
        Observer.Expect('SetFilter two 1.5', 'ok: 1.5|1.5');
        Observer.Expect('Validate 1.5', 'ok: 1.5');
        Observer.Verify();
    end;

    local procedure Same(T: Text): Text
    begin
        exit(T);
    end;

    [TryFunction]
    local procedure TryLiteral_Guid(var F: FieldRef; var Source: FieldRef; Row: Record "ALT Universal"; V: Variant; M: Text)
    begin
        case M of
            'SetRange':
                F.SetRange('{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
            'SetFilter':
                F.SetFilter('%1', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
            'Assign':
                F.Value := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
            'Value':
                F.Value('{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
            'Validate':
                F.Validate('{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        end;
    end;

    [TryFunction]
    local procedure TryLabel_Guid(var F: FieldRef; var Source: FieldRef; Row: Record "ALT Universal"; V: Variant; M: Text)
    var
        Lbl: Label '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', Locked = true;
    begin
        case M of
            'SetRange':
                F.SetRange(Lbl);
            'SetFilter':
                F.SetFilter('%1', Lbl);
            'Assign':
                F.Value := Lbl;
            'Value':
                F.Value(Lbl);
            'Validate':
                F.Validate(Lbl);
        end;
    end;

    [TryFunction]
    local procedure TryFunction_Guid(var F: FieldRef; var Source: FieldRef; Row: Record "ALT Universal"; V: Variant; M: Text)
    begin
        case M of
            'SetRange':
                F.SetRange(Same('{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
            'SetFilter':
                F.SetFilter('%1', Same('{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
            'Assign':
                F.Value := Same('{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
            'Value':
                F.Value(Same('{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
            'Validate':
                F.Validate(Same('{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        end;
    end;

    [TryFunction]
    local procedure TryField_Guid(var F: FieldRef; var Source: FieldRef; Row: Record "ALT Universal"; V: Variant; M: Text)
    begin
        case M of
            'SetRange':
                F.SetRange(Row."Text Field");
            'SetFilter':
                F.SetFilter('%1', Row."Text Field");
            'Assign':
                F.Value := Row."Text Field";
            'Value':
                F.Value(Row."Text Field");
            'Validate':
                F.Validate(Row."Text Field");
        end;
    end;

    [TryFunction]
    local procedure TryFieldRefValue_Guid(var F: FieldRef; var Source: FieldRef; Row: Record "ALT Universal"; V: Variant; M: Text)
    begin
        case M of
            'SetRange':
                F.SetRange(Source.Value);
            'SetFilter':
                F.SetFilter('%1', Source.Value);
            'Assign':
                F.Value := Source.Value;
            'Value':
                F.Value(Source.Value);
            'Validate':
                F.Validate(Source.Value);
        end;
    end;

    [TryFunction]
    local procedure TryVariant_Guid(var F: FieldRef; var Source: FieldRef; Row: Record "ALT Universal"; V: Variant; M: Text)
    begin
        case M of
            'SetRange':
                F.SetRange(V);
            'SetFilter':
                F.SetFilter('%1', V);
            'Assign':
                F.Value := V;
            'Value':
                F.Value(V);
            'Validate':
                F.Validate(V);
        end;
    end;

    [Test]
    procedure TextInto_Guid_Literal_Guid()
    // CLAIM: a Guid text with braces and hyphens from a literal is read as a Guid for a Guid field, in all five calls.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Rec: RecordRef;
        F: FieldRef;
        Source: FieldRef;
        V: Variant;
        Null: Guid;
        Ok: Boolean;
    begin
        Initialize();
        Row."Text Field" := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        V := Row."Text Field";
        Rec.GetTable(Row);
        Source := Rec.Field(6);
        F := Rec.Field(12);
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLiteral_Guid(F, Source, Row, V, 'SetRange');
        Observer.Observe('SetRange', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLiteral_Guid(F, Source, Row, V, 'SetFilter');
        Observer.Observe('SetFilter', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLiteral_Guid(F, Source, Row, V, 'Assign');
        Observer.Observe('Assign', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLiteral_Guid(F, Source, Row, V, 'Value');
        Observer.Observe('Value', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLiteral_Guid(F, Source, Row, V, 'Validate');
        Observer.Observe('Validate', Cells.Outcome(F, 'v', Ok));
        Observer.Expect('SetRange', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('SetFilter', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Assign', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Value', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Validate', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Verify();
    end;

    [Test]
    procedure TextInto_Guid_Label_Guid()
    // CLAIM: a Guid text with braces and hyphens from a Label is read as a Guid for a Guid field, in all five calls.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Rec: RecordRef;
        F: FieldRef;
        Source: FieldRef;
        V: Variant;
        Null: Guid;
        Ok: Boolean;
    begin
        Initialize();
        Row."Text Field" := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        V := Row."Text Field";
        Rec.GetTable(Row);
        Source := Rec.Field(6);
        F := Rec.Field(12);
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLabel_Guid(F, Source, Row, V, 'SetRange');
        Observer.Observe('SetRange', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLabel_Guid(F, Source, Row, V, 'SetFilter');
        Observer.Observe('SetFilter', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLabel_Guid(F, Source, Row, V, 'Assign');
        Observer.Observe('Assign', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLabel_Guid(F, Source, Row, V, 'Value');
        Observer.Observe('Value', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLabel_Guid(F, Source, Row, V, 'Validate');
        Observer.Observe('Validate', Cells.Outcome(F, 'v', Ok));
        Observer.Expect('SetRange', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('SetFilter', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Assign', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Value', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Validate', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Verify();
    end;

    [Test]
    procedure TextInto_Guid_Function_Guid()
    // CLAIM: a Guid text with braces and hyphens from a function is read as a Guid for a Guid field, in all five calls.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Rec: RecordRef;
        F: FieldRef;
        Source: FieldRef;
        V: Variant;
        Null: Guid;
        Ok: Boolean;
    begin
        Initialize();
        Row."Text Field" := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        V := Row."Text Field";
        Rec.GetTable(Row);
        Source := Rec.Field(6);
        F := Rec.Field(12);
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFunction_Guid(F, Source, Row, V, 'SetRange');
        Observer.Observe('SetRange', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFunction_Guid(F, Source, Row, V, 'SetFilter');
        Observer.Observe('SetFilter', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFunction_Guid(F, Source, Row, V, 'Assign');
        Observer.Observe('Assign', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFunction_Guid(F, Source, Row, V, 'Value');
        Observer.Observe('Value', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFunction_Guid(F, Source, Row, V, 'Validate');
        Observer.Observe('Validate', Cells.Outcome(F, 'v', Ok));
        Observer.Expect('SetRange', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('SetFilter', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Assign', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Value', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Validate', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Verify();
    end;

    [Test]
    procedure TextInto_Guid_Field_Guid()
    // CLAIM: a Guid text with braces and hyphens from a Text field is read as a Guid for a Guid field, in all five calls.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Rec: RecordRef;
        F: FieldRef;
        Source: FieldRef;
        V: Variant;
        Null: Guid;
        Ok: Boolean;
    begin
        Initialize();
        Row."Text Field" := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        V := Row."Text Field";
        Rec.GetTable(Row);
        Source := Rec.Field(6);
        F := Rec.Field(12);
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryField_Guid(F, Source, Row, V, 'SetRange');
        Observer.Observe('SetRange', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryField_Guid(F, Source, Row, V, 'SetFilter');
        Observer.Observe('SetFilter', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryField_Guid(F, Source, Row, V, 'Assign');
        Observer.Observe('Assign', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryField_Guid(F, Source, Row, V, 'Value');
        Observer.Observe('Value', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryField_Guid(F, Source, Row, V, 'Validate');
        Observer.Observe('Validate', Cells.Outcome(F, 'v', Ok));
        Observer.Expect('SetRange', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('SetFilter', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Assign', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Value', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Validate', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Verify();
    end;

    [Test]
    procedure TextInto_Guid_FieldRefValue_Guid()
    // CLAIM: a Guid text with braces and hyphens from FieldRef.Value is read as a Guid for a Guid field, in all five calls.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Rec: RecordRef;
        F: FieldRef;
        Source: FieldRef;
        V: Variant;
        Null: Guid;
        Ok: Boolean;
    begin
        Initialize();
        Row."Text Field" := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        V := Row."Text Field";
        Rec.GetTable(Row);
        Source := Rec.Field(6);
        F := Rec.Field(12);
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFieldRefValue_Guid(F, Source, Row, V, 'SetRange');
        Observer.Observe('SetRange', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFieldRefValue_Guid(F, Source, Row, V, 'SetFilter');
        Observer.Observe('SetFilter', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFieldRefValue_Guid(F, Source, Row, V, 'Assign');
        Observer.Observe('Assign', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFieldRefValue_Guid(F, Source, Row, V, 'Value');
        Observer.Observe('Value', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFieldRefValue_Guid(F, Source, Row, V, 'Validate');
        Observer.Observe('Validate', Cells.Outcome(F, 'v', Ok));
        Observer.Expect('SetRange', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('SetFilter', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Assign', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Value', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Validate', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Verify();
    end;

    [Test]
    procedure TextInto_Guid_Variant_Guid()
    // CLAIM: a Guid text with braces and hyphens from a Variant raises for a Guid field, in all five calls.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Rec: RecordRef;
        F: FieldRef;
        Source: FieldRef;
        V: Variant;
        Null: Guid;
        Ok: Boolean;
    begin
        Initialize();
        Row."Text Field" := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        V := Row."Text Field";
        Rec.GetTable(Row);
        Source := Rec.Field(6);
        F := Rec.Field(12);
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryVariant_Guid(F, Source, Row, V, 'SetRange');
        Observer.Observe('SetRange', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryVariant_Guid(F, Source, Row, V, 'SetFilter');
        Observer.Observe('SetFilter', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryVariant_Guid(F, Source, Row, V, 'Assign');
        Observer.Observe('Assign', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryVariant_Guid(F, Source, Row, V, 'Value');
        Observer.Observe('Value', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryVariant_Guid(F, Source, Row, V, 'Validate');
        Observer.Observe('Validate', Cells.Outcome(F, 'v', Ok));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SetRange', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SetFilter', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('Assign', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('Value', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('Validate', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SetRange', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SetFilter', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('Assign', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('Value', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('Validate', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryLiteral_Guid32(var F: FieldRef; var Source: FieldRef; Row: Record "ALT Universal"; V: Variant; M: Text)
    begin
        case M of
            'SetRange':
                F.SetRange('1F2E3D4C5B6A49788695A4B3C2D1E0F9');
            'SetFilter':
                F.SetFilter('%1', '1F2E3D4C5B6A49788695A4B3C2D1E0F9');
            'Assign':
                F.Value := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
            'Value':
                F.Value('1F2E3D4C5B6A49788695A4B3C2D1E0F9');
            'Validate':
                F.Validate('1F2E3D4C5B6A49788695A4B3C2D1E0F9');
        end;
    end;

    [TryFunction]
    local procedure TryLabel_Guid32(var F: FieldRef; var Source: FieldRef; Row: Record "ALT Universal"; V: Variant; M: Text)
    var
        Lbl: Label '1F2E3D4C5B6A49788695A4B3C2D1E0F9', Locked = true;
    begin
        case M of
            'SetRange':
                F.SetRange(Lbl);
            'SetFilter':
                F.SetFilter('%1', Lbl);
            'Assign':
                F.Value := Lbl;
            'Value':
                F.Value(Lbl);
            'Validate':
                F.Validate(Lbl);
        end;
    end;

    [TryFunction]
    local procedure TryFunction_Guid32(var F: FieldRef; var Source: FieldRef; Row: Record "ALT Universal"; V: Variant; M: Text)
    begin
        case M of
            'SetRange':
                F.SetRange(Same('1F2E3D4C5B6A49788695A4B3C2D1E0F9'));
            'SetFilter':
                F.SetFilter('%1', Same('1F2E3D4C5B6A49788695A4B3C2D1E0F9'));
            'Assign':
                F.Value := Same('1F2E3D4C5B6A49788695A4B3C2D1E0F9');
            'Value':
                F.Value(Same('1F2E3D4C5B6A49788695A4B3C2D1E0F9'));
            'Validate':
                F.Validate(Same('1F2E3D4C5B6A49788695A4B3C2D1E0F9'));
        end;
    end;

    [TryFunction]
    local procedure TryField_Guid32(var F: FieldRef; var Source: FieldRef; Row: Record "ALT Universal"; V: Variant; M: Text)
    begin
        case M of
            'SetRange':
                F.SetRange(Row."Text Field");
            'SetFilter':
                F.SetFilter('%1', Row."Text Field");
            'Assign':
                F.Value := Row."Text Field";
            'Value':
                F.Value(Row."Text Field");
            'Validate':
                F.Validate(Row."Text Field");
        end;
    end;

    [TryFunction]
    local procedure TryFieldRefValue_Guid32(var F: FieldRef; var Source: FieldRef; Row: Record "ALT Universal"; V: Variant; M: Text)
    begin
        case M of
            'SetRange':
                F.SetRange(Source.Value);
            'SetFilter':
                F.SetFilter('%1', Source.Value);
            'Assign':
                F.Value := Source.Value;
            'Value':
                F.Value(Source.Value);
            'Validate':
                F.Validate(Source.Value);
        end;
    end;

    [TryFunction]
    local procedure TryVariant_Guid32(var F: FieldRef; var Source: FieldRef; Row: Record "ALT Universal"; V: Variant; M: Text)
    begin
        case M of
            'SetRange':
                F.SetRange(V);
            'SetFilter':
                F.SetFilter('%1', V);
            'Assign':
                F.Value := V;
            'Value':
                F.Value(V);
            'Validate':
                F.Validate(V);
        end;
    end;

    [Test]
    procedure TextInto_Guid_Literal_Guid32()
    // CLAIM: a Guid text of 32 digits from a literal is read as a Guid for a Guid field, in all five calls.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Rec: RecordRef;
        F: FieldRef;
        Source: FieldRef;
        V: Variant;
        Null: Guid;
        Ok: Boolean;
    begin
        Initialize();
        Row."Text Field" := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        V := Row."Text Field";
        Rec.GetTable(Row);
        Source := Rec.Field(6);
        F := Rec.Field(12);
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLiteral_Guid32(F, Source, Row, V, 'SetRange');
        Observer.Observe('SetRange', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLiteral_Guid32(F, Source, Row, V, 'SetFilter');
        Observer.Observe('SetFilter', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLiteral_Guid32(F, Source, Row, V, 'Assign');
        Observer.Observe('Assign', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLiteral_Guid32(F, Source, Row, V, 'Value');
        Observer.Observe('Value', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLiteral_Guid32(F, Source, Row, V, 'Validate');
        Observer.Observe('Validate', Cells.Outcome(F, 'v', Ok));
        Observer.Expect('SetRange', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('SetFilter', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Assign', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Value', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Validate', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Verify();
    end;

    [Test]
    procedure TextInto_Guid_Label_Guid32()
    // CLAIM: a Guid text of 32 digits from a Label is read as a Guid for a Guid field, in all five calls.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Rec: RecordRef;
        F: FieldRef;
        Source: FieldRef;
        V: Variant;
        Null: Guid;
        Ok: Boolean;
    begin
        Initialize();
        Row."Text Field" := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        V := Row."Text Field";
        Rec.GetTable(Row);
        Source := Rec.Field(6);
        F := Rec.Field(12);
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLabel_Guid32(F, Source, Row, V, 'SetRange');
        Observer.Observe('SetRange', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLabel_Guid32(F, Source, Row, V, 'SetFilter');
        Observer.Observe('SetFilter', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLabel_Guid32(F, Source, Row, V, 'Assign');
        Observer.Observe('Assign', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLabel_Guid32(F, Source, Row, V, 'Value');
        Observer.Observe('Value', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLabel_Guid32(F, Source, Row, V, 'Validate');
        Observer.Observe('Validate', Cells.Outcome(F, 'v', Ok));
        Observer.Expect('SetRange', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('SetFilter', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Assign', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Value', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Validate', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Verify();
    end;

    [Test]
    procedure TextInto_Guid_Function_Guid32()
    // CLAIM: a Guid text of 32 digits from a function is read as a Guid for a Guid field, in all five calls.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Rec: RecordRef;
        F: FieldRef;
        Source: FieldRef;
        V: Variant;
        Null: Guid;
        Ok: Boolean;
    begin
        Initialize();
        Row."Text Field" := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        V := Row."Text Field";
        Rec.GetTable(Row);
        Source := Rec.Field(6);
        F := Rec.Field(12);
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFunction_Guid32(F, Source, Row, V, 'SetRange');
        Observer.Observe('SetRange', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFunction_Guid32(F, Source, Row, V, 'SetFilter');
        Observer.Observe('SetFilter', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFunction_Guid32(F, Source, Row, V, 'Assign');
        Observer.Observe('Assign', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFunction_Guid32(F, Source, Row, V, 'Value');
        Observer.Observe('Value', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFunction_Guid32(F, Source, Row, V, 'Validate');
        Observer.Observe('Validate', Cells.Outcome(F, 'v', Ok));
        Observer.Expect('SetRange', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('SetFilter', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Assign', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Value', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Validate', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Verify();
    end;

    [Test]
    procedure TextInto_Guid_Field_Guid32()
    // CLAIM: a Guid text of 32 digits from a Text field is read as a Guid for a Guid field, in all five calls.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Rec: RecordRef;
        F: FieldRef;
        Source: FieldRef;
        V: Variant;
        Null: Guid;
        Ok: Boolean;
    begin
        Initialize();
        Row."Text Field" := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        V := Row."Text Field";
        Rec.GetTable(Row);
        Source := Rec.Field(6);
        F := Rec.Field(12);
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryField_Guid32(F, Source, Row, V, 'SetRange');
        Observer.Observe('SetRange', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryField_Guid32(F, Source, Row, V, 'SetFilter');
        Observer.Observe('SetFilter', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryField_Guid32(F, Source, Row, V, 'Assign');
        Observer.Observe('Assign', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryField_Guid32(F, Source, Row, V, 'Value');
        Observer.Observe('Value', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryField_Guid32(F, Source, Row, V, 'Validate');
        Observer.Observe('Validate', Cells.Outcome(F, 'v', Ok));
        Observer.Expect('SetRange', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('SetFilter', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Assign', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Value', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Validate', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Verify();
    end;

    [Test]
    procedure TextInto_Guid_FieldRefValue_Guid32()
    // CLAIM: a Guid text of 32 digits from FieldRef.Value is read as a Guid for a Guid field, in all five calls.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Rec: RecordRef;
        F: FieldRef;
        Source: FieldRef;
        V: Variant;
        Null: Guid;
        Ok: Boolean;
    begin
        Initialize();
        Row."Text Field" := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        V := Row."Text Field";
        Rec.GetTable(Row);
        Source := Rec.Field(6);
        F := Rec.Field(12);
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFieldRefValue_Guid32(F, Source, Row, V, 'SetRange');
        Observer.Observe('SetRange', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFieldRefValue_Guid32(F, Source, Row, V, 'SetFilter');
        Observer.Observe('SetFilter', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFieldRefValue_Guid32(F, Source, Row, V, 'Assign');
        Observer.Observe('Assign', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFieldRefValue_Guid32(F, Source, Row, V, 'Value');
        Observer.Observe('Value', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFieldRefValue_Guid32(F, Source, Row, V, 'Validate');
        Observer.Observe('Validate', Cells.Outcome(F, 'v', Ok));
        Observer.Expect('SetRange', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('SetFilter', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Assign', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Value', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Validate', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Verify();
    end;

    [Test]
    procedure TextInto_Guid_Variant_Guid32()
    // CLAIM: a Guid text of 32 digits from a Variant raises for a Guid field, in all five calls.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Rec: RecordRef;
        F: FieldRef;
        Source: FieldRef;
        V: Variant;
        Null: Guid;
        Ok: Boolean;
    begin
        Initialize();
        Row."Text Field" := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        V := Row."Text Field";
        Rec.GetTable(Row);
        Source := Rec.Field(6);
        F := Rec.Field(12);
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryVariant_Guid32(F, Source, Row, V, 'SetRange');
        Observer.Observe('SetRange', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryVariant_Guid32(F, Source, Row, V, 'SetFilter');
        Observer.Observe('SetFilter', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryVariant_Guid32(F, Source, Row, V, 'Assign');
        Observer.Observe('Assign', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryVariant_Guid32(F, Source, Row, V, 'Value');
        Observer.Observe('Value', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryVariant_Guid32(F, Source, Row, V, 'Validate');
        Observer.Observe('Validate', Cells.Outcome(F, 'v', Ok));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SetRange', 'E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SetFilter', 'E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('Assign', 'E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('Value', 'E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('Validate', 'E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SetRange', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SetFilter', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('Assign', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('Value', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('Validate', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryLiteral_NoGuid(var F: FieldRef; var Source: FieldRef; Row: Record "ALT Universal"; V: Variant; M: Text)
    begin
        case M of
            'SetRange':
                F.SetRange('XY');
            'SetFilter':
                F.SetFilter('%1', 'XY');
            'Assign':
                F.Value := 'XY';
            'Value':
                F.Value('XY');
            'Validate':
                F.Validate('XY');
        end;
    end;

    [TryFunction]
    local procedure TryLabel_NoGuid(var F: FieldRef; var Source: FieldRef; Row: Record "ALT Universal"; V: Variant; M: Text)
    var
        Lbl: Label 'XY', Locked = true;
    begin
        case M of
            'SetRange':
                F.SetRange(Lbl);
            'SetFilter':
                F.SetFilter('%1', Lbl);
            'Assign':
                F.Value := Lbl;
            'Value':
                F.Value(Lbl);
            'Validate':
                F.Validate(Lbl);
        end;
    end;

    [TryFunction]
    local procedure TryFunction_NoGuid(var F: FieldRef; var Source: FieldRef; Row: Record "ALT Universal"; V: Variant; M: Text)
    begin
        case M of
            'SetRange':
                F.SetRange(Same('XY'));
            'SetFilter':
                F.SetFilter('%1', Same('XY'));
            'Assign':
                F.Value := Same('XY');
            'Value':
                F.Value(Same('XY'));
            'Validate':
                F.Validate(Same('XY'));
        end;
    end;

    [TryFunction]
    local procedure TryField_NoGuid(var F: FieldRef; var Source: FieldRef; Row: Record "ALT Universal"; V: Variant; M: Text)
    begin
        case M of
            'SetRange':
                F.SetRange(Row."Text Field");
            'SetFilter':
                F.SetFilter('%1', Row."Text Field");
            'Assign':
                F.Value := Row."Text Field";
            'Value':
                F.Value(Row."Text Field");
            'Validate':
                F.Validate(Row."Text Field");
        end;
    end;

    [TryFunction]
    local procedure TryFieldRefValue_NoGuid(var F: FieldRef; var Source: FieldRef; Row: Record "ALT Universal"; V: Variant; M: Text)
    begin
        case M of
            'SetRange':
                F.SetRange(Source.Value);
            'SetFilter':
                F.SetFilter('%1', Source.Value);
            'Assign':
                F.Value := Source.Value;
            'Value':
                F.Value(Source.Value);
            'Validate':
                F.Validate(Source.Value);
        end;
    end;

    [TryFunction]
    local procedure TryVariant_NoGuid(var F: FieldRef; var Source: FieldRef; Row: Record "ALT Universal"; V: Variant; M: Text)
    begin
        case M of
            'SetRange':
                F.SetRange(V);
            'SetFilter':
                F.SetFilter('%1', V);
            'Assign':
                F.Value := V;
            'Value':
                F.Value(V);
            'Validate':
                F.Validate(V);
        end;
    end;

    [Test]
    procedure TextInto_Guid_Literal_NoGuid()
    // CLAIM: a text that is no Guid from a literal raises for a Guid field, in all five calls.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Rec: RecordRef;
        F: FieldRef;
        Source: FieldRef;
        V: Variant;
        Null: Guid;
        Ok: Boolean;
    begin
        Initialize();
        Row."Text Field" := 'XY';
        V := Row."Text Field";
        Rec.GetTable(Row);
        Source := Rec.Field(6);
        F := Rec.Field(12);
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLiteral_NoGuid(F, Source, Row, V, 'SetRange');
        Observer.Observe('SetRange', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLiteral_NoGuid(F, Source, Row, V, 'SetFilter');
        Observer.Observe('SetFilter', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLiteral_NoGuid(F, Source, Row, V, 'Assign');
        Observer.Observe('Assign', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLiteral_NoGuid(F, Source, Row, V, 'Value');
        Observer.Observe('Value', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLiteral_NoGuid(F, Source, Row, V, 'Validate');
        Observer.Observe('Validate', Cells.Outcome(F, 'v', Ok));
        Observer.Expect('SetRange', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('SetFilter', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('Assign', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('Value', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('Validate', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Verify();
    end;

    [Test]
    procedure TextInto_Guid_Label_NoGuid()
    // CLAIM: a text that is no Guid from a Label raises for a Guid field, in all five calls.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Rec: RecordRef;
        F: FieldRef;
        Source: FieldRef;
        V: Variant;
        Null: Guid;
        Ok: Boolean;
    begin
        Initialize();
        Row."Text Field" := 'XY';
        V := Row."Text Field";
        Rec.GetTable(Row);
        Source := Rec.Field(6);
        F := Rec.Field(12);
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLabel_NoGuid(F, Source, Row, V, 'SetRange');
        Observer.Observe('SetRange', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLabel_NoGuid(F, Source, Row, V, 'SetFilter');
        Observer.Observe('SetFilter', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLabel_NoGuid(F, Source, Row, V, 'Assign');
        Observer.Observe('Assign', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLabel_NoGuid(F, Source, Row, V, 'Value');
        Observer.Observe('Value', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLabel_NoGuid(F, Source, Row, V, 'Validate');
        Observer.Observe('Validate', Cells.Outcome(F, 'v', Ok));
        Observer.Expect('SetRange', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('SetFilter', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('Assign', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('Value', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('Validate', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Verify();
    end;

    [Test]
    procedure TextInto_Guid_Function_NoGuid()
    // CLAIM: a text that is no Guid from a function raises for a Guid field, in all five calls.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Rec: RecordRef;
        F: FieldRef;
        Source: FieldRef;
        V: Variant;
        Null: Guid;
        Ok: Boolean;
    begin
        Initialize();
        Row."Text Field" := 'XY';
        V := Row."Text Field";
        Rec.GetTable(Row);
        Source := Rec.Field(6);
        F := Rec.Field(12);
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFunction_NoGuid(F, Source, Row, V, 'SetRange');
        Observer.Observe('SetRange', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFunction_NoGuid(F, Source, Row, V, 'SetFilter');
        Observer.Observe('SetFilter', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFunction_NoGuid(F, Source, Row, V, 'Assign');
        Observer.Observe('Assign', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFunction_NoGuid(F, Source, Row, V, 'Value');
        Observer.Observe('Value', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFunction_NoGuid(F, Source, Row, V, 'Validate');
        Observer.Observe('Validate', Cells.Outcome(F, 'v', Ok));
        Observer.Expect('SetRange', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('SetFilter', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('Assign', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('Value', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('Validate', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Verify();
    end;

    [Test]
    procedure TextInto_Guid_Field_NoGuid()
    // CLAIM: a text that is no Guid from a Text field raises for a Guid field, in all five calls.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Rec: RecordRef;
        F: FieldRef;
        Source: FieldRef;
        V: Variant;
        Null: Guid;
        Ok: Boolean;
    begin
        Initialize();
        Row."Text Field" := 'XY';
        V := Row."Text Field";
        Rec.GetTable(Row);
        Source := Rec.Field(6);
        F := Rec.Field(12);
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryField_NoGuid(F, Source, Row, V, 'SetRange');
        Observer.Observe('SetRange', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryField_NoGuid(F, Source, Row, V, 'SetFilter');
        Observer.Observe('SetFilter', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryField_NoGuid(F, Source, Row, V, 'Assign');
        Observer.Observe('Assign', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryField_NoGuid(F, Source, Row, V, 'Value');
        Observer.Observe('Value', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryField_NoGuid(F, Source, Row, V, 'Validate');
        Observer.Observe('Validate', Cells.Outcome(F, 'v', Ok));
        Observer.Expect('SetRange', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('SetFilter', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('Assign', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('Value', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('Validate', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Verify();
    end;

    [Test]
    procedure TextInto_Guid_FieldRefValue_NoGuid()
    // CLAIM: a text that is no Guid from FieldRef.Value raises for a Guid field, in all five calls.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Rec: RecordRef;
        F: FieldRef;
        Source: FieldRef;
        V: Variant;
        Null: Guid;
        Ok: Boolean;
    begin
        Initialize();
        Row."Text Field" := 'XY';
        V := Row."Text Field";
        Rec.GetTable(Row);
        Source := Rec.Field(6);
        F := Rec.Field(12);
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFieldRefValue_NoGuid(F, Source, Row, V, 'SetRange');
        Observer.Observe('SetRange', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFieldRefValue_NoGuid(F, Source, Row, V, 'SetFilter');
        Observer.Observe('SetFilter', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFieldRefValue_NoGuid(F, Source, Row, V, 'Assign');
        Observer.Observe('Assign', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFieldRefValue_NoGuid(F, Source, Row, V, 'Value');
        Observer.Observe('Value', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFieldRefValue_NoGuid(F, Source, Row, V, 'Validate');
        Observer.Observe('Validate', Cells.Outcome(F, 'v', Ok));
        Observer.Expect('SetRange', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('SetFilter', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('Assign', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('Value', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('Validate', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Verify();
    end;

    [Test]
    procedure TextInto_Guid_Variant_NoGuid()
    // CLAIM: a text that is no Guid from a Variant raises for a Guid field, in all five calls.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Rec: RecordRef;
        F: FieldRef;
        Source: FieldRef;
        V: Variant;
        Null: Guid;
        Ok: Boolean;
    begin
        Initialize();
        Row."Text Field" := 'XY';
        V := Row."Text Field";
        Rec.GetTable(Row);
        Source := Rec.Field(6);
        F := Rec.Field(12);
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryVariant_NoGuid(F, Source, Row, V, 'SetRange');
        Observer.Observe('SetRange', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryVariant_NoGuid(F, Source, Row, V, 'SetFilter');
        Observer.Observe('SetFilter', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryVariant_NoGuid(F, Source, Row, V, 'Assign');
        Observer.Observe('Assign', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryVariant_NoGuid(F, Source, Row, V, 'Value');
        Observer.Observe('Value', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryVariant_NoGuid(F, Source, Row, V, 'Validate');
        Observer.Observe('Validate', Cells.Outcome(F, 'v', Ok));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SetRange', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SetFilter', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('Assign', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('Value', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('Validate', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SetRange', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SetFilter', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('Assign', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('Value', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('Validate', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryLiteral_Empty(var F: FieldRef; var Source: FieldRef; Row: Record "ALT Universal"; V: Variant; M: Text)
    begin
        case M of
            'SetRange':
                F.SetRange('');
            'SetFilter':
                F.SetFilter('%1', '');
            'Assign':
                F.Value := '';
            'Value':
                F.Value('');
            'Validate':
                F.Validate('');
        end;
    end;

    [TryFunction]
    local procedure TryLabel_Empty(var F: FieldRef; var Source: FieldRef; Row: Record "ALT Universal"; V: Variant; M: Text)
    var
        Lbl: Label '', Locked = true;
    begin
        case M of
            'SetRange':
                F.SetRange(Lbl);
            'SetFilter':
                F.SetFilter('%1', Lbl);
            'Assign':
                F.Value := Lbl;
            'Value':
                F.Value(Lbl);
            'Validate':
                F.Validate(Lbl);
        end;
    end;

    [TryFunction]
    local procedure TryFunction_Empty(var F: FieldRef; var Source: FieldRef; Row: Record "ALT Universal"; V: Variant; M: Text)
    begin
        case M of
            'SetRange':
                F.SetRange(Same(''));
            'SetFilter':
                F.SetFilter('%1', Same(''));
            'Assign':
                F.Value := Same('');
            'Value':
                F.Value(Same(''));
            'Validate':
                F.Validate(Same(''));
        end;
    end;

    [TryFunction]
    local procedure TryField_Empty(var F: FieldRef; var Source: FieldRef; Row: Record "ALT Universal"; V: Variant; M: Text)
    begin
        case M of
            'SetRange':
                F.SetRange(Row."Text Field");
            'SetFilter':
                F.SetFilter('%1', Row."Text Field");
            'Assign':
                F.Value := Row."Text Field";
            'Value':
                F.Value(Row."Text Field");
            'Validate':
                F.Validate(Row."Text Field");
        end;
    end;

    [TryFunction]
    local procedure TryFieldRefValue_Empty(var F: FieldRef; var Source: FieldRef; Row: Record "ALT Universal"; V: Variant; M: Text)
    begin
        case M of
            'SetRange':
                F.SetRange(Source.Value);
            'SetFilter':
                F.SetFilter('%1', Source.Value);
            'Assign':
                F.Value := Source.Value;
            'Value':
                F.Value(Source.Value);
            'Validate':
                F.Validate(Source.Value);
        end;
    end;

    [TryFunction]
    local procedure TryVariant_Empty(var F: FieldRef; var Source: FieldRef; Row: Record "ALT Universal"; V: Variant; M: Text)
    begin
        case M of
            'SetRange':
                F.SetRange(V);
            'SetFilter':
                F.SetFilter('%1', V);
            'Assign':
                F.Value := V;
            'Value':
                F.Value(V);
            'Validate':
                F.Validate(V);
        end;
    end;

    [Test]
    procedure TextInto_Guid_Literal_Empty()
    // CLAIM: an empty text from a literal raises for a Guid field, in all five calls.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Rec: RecordRef;
        F: FieldRef;
        Source: FieldRef;
        V: Variant;
        Null: Guid;
        Ok: Boolean;
    begin
        Initialize();
        Row."Text Field" := '';
        V := Row."Text Field";
        Rec.GetTable(Row);
        Source := Rec.Field(6);
        F := Rec.Field(12);
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLiteral_Empty(F, Source, Row, V, 'SetRange');
        Observer.Observe('SetRange', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLiteral_Empty(F, Source, Row, V, 'SetFilter');
        Observer.Observe('SetFilter', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLiteral_Empty(F, Source, Row, V, 'Assign');
        Observer.Observe('Assign', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLiteral_Empty(F, Source, Row, V, 'Value');
        Observer.Observe('Value', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLiteral_Empty(F, Source, Row, V, 'Validate');
        Observer.Observe('Validate', Cells.Outcome(F, 'v', Ok));
        Observer.Expect('SetRange', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('SetFilter', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('Assign', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('Value', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('Validate', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Verify();
    end;

    [Test]
    procedure TextInto_Guid_Label_Empty()
    // CLAIM: an empty text from a Label raises for a Guid field, in all five calls.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Rec: RecordRef;
        F: FieldRef;
        Source: FieldRef;
        V: Variant;
        Null: Guid;
        Ok: Boolean;
    begin
        Initialize();
        Row."Text Field" := '';
        V := Row."Text Field";
        Rec.GetTable(Row);
        Source := Rec.Field(6);
        F := Rec.Field(12);
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLabel_Empty(F, Source, Row, V, 'SetRange');
        Observer.Observe('SetRange', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLabel_Empty(F, Source, Row, V, 'SetFilter');
        Observer.Observe('SetFilter', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLabel_Empty(F, Source, Row, V, 'Assign');
        Observer.Observe('Assign', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLabel_Empty(F, Source, Row, V, 'Value');
        Observer.Observe('Value', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryLabel_Empty(F, Source, Row, V, 'Validate');
        Observer.Observe('Validate', Cells.Outcome(F, 'v', Ok));
        Observer.Expect('SetRange', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('SetFilter', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('Assign', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('Value', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('Validate', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Verify();
    end;

    [Test]
    procedure TextInto_Guid_Function_Empty()
    // CLAIM: an empty text from a function raises for a Guid field, in all five calls.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Rec: RecordRef;
        F: FieldRef;
        Source: FieldRef;
        V: Variant;
        Null: Guid;
        Ok: Boolean;
    begin
        Initialize();
        Row."Text Field" := '';
        V := Row."Text Field";
        Rec.GetTable(Row);
        Source := Rec.Field(6);
        F := Rec.Field(12);
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFunction_Empty(F, Source, Row, V, 'SetRange');
        Observer.Observe('SetRange', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFunction_Empty(F, Source, Row, V, 'SetFilter');
        Observer.Observe('SetFilter', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFunction_Empty(F, Source, Row, V, 'Assign');
        Observer.Observe('Assign', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFunction_Empty(F, Source, Row, V, 'Value');
        Observer.Observe('Value', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFunction_Empty(F, Source, Row, V, 'Validate');
        Observer.Observe('Validate', Cells.Outcome(F, 'v', Ok));
        Observer.Expect('SetRange', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('SetFilter', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('Assign', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('Value', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('Validate', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Verify();
    end;

    [Test]
    procedure TextInto_Guid_Field_Empty()
    // CLAIM: an empty text from a Text field raises for a Guid field, in all five calls.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Rec: RecordRef;
        F: FieldRef;
        Source: FieldRef;
        V: Variant;
        Null: Guid;
        Ok: Boolean;
    begin
        Initialize();
        Row."Text Field" := '';
        V := Row."Text Field";
        Rec.GetTable(Row);
        Source := Rec.Field(6);
        F := Rec.Field(12);
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryField_Empty(F, Source, Row, V, 'SetRange');
        Observer.Observe('SetRange', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryField_Empty(F, Source, Row, V, 'SetFilter');
        Observer.Observe('SetFilter', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryField_Empty(F, Source, Row, V, 'Assign');
        Observer.Observe('Assign', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryField_Empty(F, Source, Row, V, 'Value');
        Observer.Observe('Value', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryField_Empty(F, Source, Row, V, 'Validate');
        Observer.Observe('Validate', Cells.Outcome(F, 'v', Ok));
        Observer.Expect('SetRange', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('SetFilter', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('Assign', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('Value', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('Validate', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Verify();
    end;

    [Test]
    procedure TextInto_Guid_FieldRefValue_Empty()
    // CLAIM: an empty text from FieldRef.Value raises for a Guid field, in all five calls.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Rec: RecordRef;
        F: FieldRef;
        Source: FieldRef;
        V: Variant;
        Null: Guid;
        Ok: Boolean;
    begin
        Initialize();
        Row."Text Field" := '';
        V := Row."Text Field";
        Rec.GetTable(Row);
        Source := Rec.Field(6);
        F := Rec.Field(12);
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFieldRefValue_Empty(F, Source, Row, V, 'SetRange');
        Observer.Observe('SetRange', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFieldRefValue_Empty(F, Source, Row, V, 'SetFilter');
        Observer.Observe('SetFilter', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFieldRefValue_Empty(F, Source, Row, V, 'Assign');
        Observer.Observe('Assign', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFieldRefValue_Empty(F, Source, Row, V, 'Value');
        Observer.Observe('Value', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryFieldRefValue_Empty(F, Source, Row, V, 'Validate');
        Observer.Observe('Validate', Cells.Outcome(F, 'v', Ok));
        Observer.Expect('SetRange', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('SetFilter', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('Assign', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('Value', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('Validate', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Verify();
    end;

    [Test]
    procedure TextInto_Guid_Variant_Empty()
    // CLAIM: an empty text from a Variant raises for a Guid field, in all five calls.
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Rec: RecordRef;
        F: FieldRef;
        Source: FieldRef;
        V: Variant;
        Null: Guid;
        Ok: Boolean;
    begin
        Initialize();
        Row."Text Field" := '';
        V := Row."Text Field";
        Rec.GetTable(Row);
        Source := Rec.Field(6);
        F := Rec.Field(12);
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryVariant_Empty(F, Source, Row, V, 'SetRange');
        Observer.Observe('SetRange', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryVariant_Empty(F, Source, Row, V, 'SetFilter');
        Observer.Observe('SetFilter', Cells.Outcome(F, 'f', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryVariant_Empty(F, Source, Row, V, 'Assign');
        Observer.Observe('Assign', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryVariant_Empty(F, Source, Row, V, 'Value');
        Observer.Observe('Value', Cells.Outcome(F, 'v', Ok));
        F.SetRange();
        F.Value := Null;
        ClearLastError();
        Ok := TryVariant_Empty(F, Source, Row, V, 'Validate');
        Observer.Observe('Validate', Cells.Outcome(F, 'v', Ok));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SetRange', 'E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SetFilter', 'E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('Assign', 'E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('Value', 'E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('Validate', 'E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SetRange', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SetFilter', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('Assign', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('Value', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('Validate', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TrySetFilterThree(var F: FieldRef; FilterText: Text; A: Variant; B: Variant; C: Variant)
    begin
        F.SetFilter(FilterText, A, B, C);
    end;

    [TryFunction]
    local procedure TrySetFilterTen(var F: FieldRef; FilterText: Text; V: array[10] of Variant)
    begin
        F.SetFilter(FilterText, V[1], V[2], V[3], V[4], V[5], V[6], V[7], V[8], V[9], V[10]);
    end;

    [TryFunction]
    local procedure TryThreeTexts(var F: FieldRef; FilterText: Text; A: Text; B: Text; C: Text)
    begin
        F.SetFilter(FilterText, A, B, C);
    end;

    [TryFunction]
    local procedure TryTenTexts(var F: FieldRef; FilterText: Text; X: array[10] of Text)
    begin
        F.SetFilter(FilterText, X[1], X[2], X[3], X[4], X[5], X[6], X[7], X[8], X[9], X[10]);
    end;

    [TryFunction]
    local procedure TryThreeDecimals(var F: FieldRef; FilterText: Text; A: Decimal; B: Decimal; C: Decimal)
    begin
        F.SetFilter(FilterText, A, B, C);
    end;

    [TryFunction]
    local procedure TryIntegerAndDates(var F: FieldRef; FilterText: Text; Place: Integer; N: Integer; D: Date)
    begin
        case Place of
            1:
                F.SetFilter(FilterText, N, D, D);
            2:
                F.SetFilter(FilterText, D, N, D);
            3:
                F.SetFilter(FilterText, D, D, N);
        end;
    end;

    [TryFunction]
    local procedure TryRecordThree(var Row: Record "ALT Universal"; FilterText: Text; A: Variant; B: Variant; C: Variant)
    begin
        Row.SetFilter("Integer Field", FilterText, A, B, C);
    end;

    [TryFunction]
    local procedure TryRecordTen(var Row: Record "ALT Universal"; FilterText: Text; V: array[10] of Variant)
    begin
        Row.SetFilter("Integer Field", FilterText, V[1], V[2], V[3], V[4], V[5], V[6], V[7], V[8], V[9], V[10]);
    end;

    local procedure ThreeValues(FieldName: Text; FilterText: Text; A: Variant; B: Variant; C: Variant): Text
    var
        Rec: RecordRef;
        F: FieldRef;
        Ok: Boolean;
    begin
        Rec.Open(Database::"ALT Universal");
        F := Rec.Field(Cells.FieldNo(FieldName));
        ClearLastError();
        Ok := TrySetFilterThree(F, FilterText, A, B, C);
        exit(Cells.Outcome(F, 'f', Ok));
    end;

    // Ten values: Value at Place, Other at the nine other places.
    local procedure TenValues(FieldName: Text; FilterText: Text; Value: Variant; Place: Integer; Other: Variant): Text
    var
        Rec: RecordRef;
        F: FieldRef;
        V: array[10] of Variant;
        I: Integer;
        Ok: Boolean;
    begin
        for I := 1 to 10 do
            V[I] := Other;
        V[Place] := Value;
        Rec.Open(Database::"ALT Universal");
        F := Rec.Field(Cells.FieldNo(FieldName));
        ClearLastError();
        Ok := TrySetFilterTen(F, FilterText, V);
        exit(Cells.Outcome(F, 'f', Ok));
    end;

    local procedure TypedTexts(FieldName: Text; FilterText: Text; A: Text; B: Text; C: Text): Text
    var
        Rec: RecordRef;
        F: FieldRef;
        Ok: Boolean;
    begin
        Rec.Open(Database::"ALT Universal");
        F := Rec.Field(Cells.FieldNo(FieldName));
        ClearLastError();
        Ok := TryThreeTexts(F, FilterText, A, B, C);
        exit(Cells.Outcome(F, 'f', Ok));
    end;

    local procedure TenTypedTexts(FieldName: Text; FilterText: Text; Value: Text; Place: Integer; Other: Text): Text
    var
        Rec: RecordRef;
        F: FieldRef;
        X: array[10] of Text;
        I: Integer;
        Ok: Boolean;
    begin
        for I := 1 to 10 do
            X[I] := Other;
        X[Place] := Value;
        Rec.Open(Database::"ALT Universal");
        F := Rec.Field(Cells.FieldNo(FieldName));
        ClearLastError();
        Ok := TryTenTexts(F, FilterText, X);
        exit(Cells.Outcome(F, 'f', Ok));
    end;

    local procedure TypedIntegerAndDates(FilterText: Text; Place: Integer): Text
    var
        Rec: RecordRef;
        F: FieldRef;
        Ok: Boolean;
    begin
        Rec.Open(Database::"ALT Universal");
        F := Rec.Field(Cells.FieldNo('Date'));
        ClearLastError();
        Ok := TryIntegerAndDates(F, FilterText, Place, 5, 20260117D);
        exit(Cells.Outcome(F, 'f', Ok));
    end;

    local procedure TypedDecimals(FilterText: Text; A: Decimal; B: Decimal; C: Decimal): Text
    var
        Rec: RecordRef;
        F: FieldRef;
        Ok: Boolean;
    begin
        Rec.Open(Database::"ALT Universal");
        F := Rec.Field(Cells.FieldNo('Integer'));
        ClearLastError();
        Ok := TryThreeDecimals(F, FilterText, A, B, C);
        exit(Cells.Outcome(F, 'f', Ok));
    end;

    local procedure RecordThree(FilterText: Text; A: Variant; B: Variant; C: Variant): Text
    var
        Row: Record "ALT Universal";
    begin
        ClearLastError();
        if not TryRecordThree(Row, FilterText, A, B, C) then
            exit('E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
        exit('ok: ' + Row.GetFilter("Integer Field"));
    end;

    local procedure RecordTen(FilterText: Text; Value: Variant; Place: Integer; Other: Variant): Text
    var
        Row: Record "ALT Universal";
        V: array[10] of Variant;
        I: Integer;
    begin
        for I := 1 to 10 do
            V[I] := Other;
        V[Place] := Value;
        ClearLastError();
        if not TryRecordTen(Row, FilterText, V) then
            exit('E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
        exit('ok: ' + Row.GetFilter("Integer Field"));
    end;

    [TryFunction]
    local procedure TryTextAndVariant(var F: FieldRef; FilterText: Text; TextFirst: Boolean; T: Text; V: Variant)
    begin
        if TextFirst then
            F.SetFilter(FilterText, T, V)
        else
            F.SetFilter(FilterText, V, T);
    end;

    [TryFunction]
    local procedure TryHundred(var F: FieldRef; FilterText: Text; V: array[100] of Variant)
    begin
        F.SetFilter(FilterText,
            V[1], V[2], V[3], V[4], V[5], V[6], V[7], V[8], V[9], V[10],
            V[11], V[12], V[13], V[14], V[15], V[16], V[17], V[18], V[19], V[20],
            V[21], V[22], V[23], V[24], V[25], V[26], V[27], V[28], V[29], V[30],
            V[31], V[32], V[33], V[34], V[35], V[36], V[37], V[38], V[39], V[40],
            V[41], V[42], V[43], V[44], V[45], V[46], V[47], V[48], V[49], V[50],
            V[51], V[52], V[53], V[54], V[55], V[56], V[57], V[58], V[59], V[60],
            V[61], V[62], V[63], V[64], V[65], V[66], V[67], V[68], V[69], V[70],
            V[71], V[72], V[73], V[74], V[75], V[76], V[77], V[78], V[79], V[80],
            V[81], V[82], V[83], V[84], V[85], V[86], V[87], V[88], V[89], V[90],
            V[91], V[92], V[93], V[94], V[95], V[96], V[97], V[98], V[99], V[100]);
    end;

    // On a Guid field: a typed text T and a Variant V, T the first or the second value.
    local procedure TextAndVariant(FilterText: Text; TextFirst: Boolean; T: Text; V: Variant): Text
    var
        Rec: RecordRef;
        F: FieldRef;
        Ok: Boolean;
    begin
        Rec.Open(Database::"ALT Universal");
        F := Rec.Field(Cells.FieldNo('Guid'));
        ClearLastError();
        Ok := TryTextAndVariant(F, FilterText, TextFirst, T, V);
        exit(Cells.Outcome(F, 'f', Ok));
    end;

    // On an Integer field: a hundred values, Value at Place, Other at the other places.
    local procedure HundredValues(FilterText: Text; Place: Integer; Value: Variant; Other: Variant): Text
    var
        Rec: RecordRef;
        F: FieldRef;
        V: array[100] of Variant;
        I: Integer;
        Ok: Boolean;
    begin
        for I := 1 to 100 do
            V[I] := Other;
        V[Place] := Value;
        Rec.Open(Database::"ALT Universal");
        F := Rec.Field(Cells.FieldNo('Integer'));
        ClearLastError();
        Ok := TryHundred(F, FilterText, V);
        exit(Cells.Outcome(F, 'f', Ok));
    end;

    [Test]
    procedure ValueCount_Three_Text_IntoInteger()
    // CLAIM: a text that is no number for an Integer field, as the first, the second or the third of three values of SetFilter,
    //   raises as a single value does.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('or, first', ThreeValues('Integer', '%1|%2|%3', 'XY', '5', '5'));
        Observer.Observe('or, middle', ThreeValues('Integer', '%1|%2|%3', '5', 'XY', '5'));
        Observer.Observe('or, last', ThreeValues('Integer', '%1|%2|%3', '5', '5', 'XY'));
        Observer.Observe('not equal, first', ThreeValues('Integer', '<>%1&<>%2&<>%3', 'XY', '5', '5'));
        Observer.Observe('not equal, middle', ThreeValues('Integer', '<>%1&<>%2&<>%3', '5', 'XY', '5'));
        Observer.Observe('not equal, last', ThreeValues('Integer', '<>%1&<>%2&<>%3', '5', '5', 'XY'));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('or, first', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('or, middle', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('or, last', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('not equal, first', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('not equal, middle', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('not equal, last', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
#else
        Observer.Expect('or, first', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('or, middle', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('or, last', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('not equal, first', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('not equal, middle', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('not equal, last', 'E: The type NavInteger is unknown. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_Ten_Text_IntoInteger()
    // CLAIM: a text that is no number for an Integer field, as the first, the fifth or the last of ten values of SetFilter, raises
    //   as a single value does.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('or, first', TenValues('Integer', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 'XY', 1, '5'));
        Observer.Observe('or, fifth', TenValues('Integer', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 'XY', 5, '5'));
        Observer.Observe('or, last', TenValues('Integer', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 'XY', 10, '5'));
        Observer.Observe('not equal, last', TenValues('Integer', '<>%1&<>%2&<>%3&<>%4&<>%5&<>%6&<>%7&<>%8&<>%9&<>%10', 'XY', 10, '5'));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('or, first', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('or, fifth', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('or, last', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('not equal, last', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
#else
        Observer.Expect('or, first', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('or, fifth', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('or, last', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('not equal, last', 'E: The type NavInteger is unknown. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_Three_Text_IntoDecimal()
    // CLAIM: a text that is no number for a Decimal field, as the first, the second or the third of three values of SetFilter,
    //   raises as a single value does.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('or, first', ThreeValues('Decimal', '%1|%2|%3', 'XY', '5', '5'));
        Observer.Observe('or, middle', ThreeValues('Decimal', '%1|%2|%3', '5', 'XY', '5'));
        Observer.Observe('or, last', ThreeValues('Decimal', '%1|%2|%3', '5', '5', 'XY'));
        Observer.Observe('not equal, first', ThreeValues('Decimal', '<>%1&<>%2&<>%3', 'XY', '5', '5'));
        Observer.Observe('not equal, middle', ThreeValues('Decimal', '<>%1&<>%2&<>%3', '5', 'XY', '5'));
        Observer.Observe('not equal, last', ThreeValues('Decimal', '<>%1&<>%2&<>%3', '5', '5', 'XY'));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('or, first', 'E: The value "XY" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('or, middle', 'E: The value "XY" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('or, last', 'E: The value "XY" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('not equal, first', 'E: The value "XY" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('not equal, middle', 'E: The value "XY" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('not equal, last', 'E: The value "XY" can''t be evaluated into type Decimal. | Evaluate:Format');
#else
        Observer.Expect('or, first', 'E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('or, middle', 'E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('or, last', 'E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('not equal, first', 'E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('not equal, middle', 'E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('not equal, last', 'E: The type NavDecimal is unknown. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_Ten_Text_IntoDecimal()
    // CLAIM: a text that is no number for a Decimal field, as the first, the fifth or the last of ten values of SetFilter, raises
    //   as a single value does.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('or, first', TenValues('Decimal', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 'XY', 1, '5'));
        Observer.Observe('or, fifth', TenValues('Decimal', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 'XY', 5, '5'));
        Observer.Observe('or, last', TenValues('Decimal', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 'XY', 10, '5'));
        Observer.Observe('not equal, last', TenValues('Decimal', '<>%1&<>%2&<>%3&<>%4&<>%5&<>%6&<>%7&<>%8&<>%9&<>%10', 'XY', 10, '5'));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('or, first', 'E: The value "XY" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('or, fifth', 'E: The value "XY" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('or, last', 'E: The value "XY" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('not equal, last', 'E: The value "XY" can''t be evaluated into type Decimal. | Evaluate:Format');
#else
        Observer.Expect('or, first', 'E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('or, fifth', 'E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('or, last', 'E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('not equal, last', 'E: The type NavDecimal is unknown. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_Three_Text_IntoOption()
    // CLAIM: a text that is no number for an Option field, as the first, the second or the third of three values of SetFilter,
    //   raises as a single value does.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('or, first', ThreeValues('Option', '%1|%2|%3', 'XY', '1', '1'));
        Observer.Observe('or, middle', ThreeValues('Option', '%1|%2|%3', '1', 'XY', '1'));
        Observer.Observe('or, last', ThreeValues('Option', '%1|%2|%3', '1', '1', 'XY'));
        Observer.Observe('not equal, first', ThreeValues('Option', '<>%1&<>%2&<>%3', 'XY', '1', '1'));
        Observer.Observe('not equal, middle', ThreeValues('Option', '<>%1&<>%2&<>%3', '1', 'XY', '1'));
        Observer.Observe('not equal, last', ThreeValues('Option', '<>%1&<>%2&<>%3', '1', '1', 'XY'));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('or, first', 'E: The value "XY" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('or, middle', 'E: The value "XY" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('or, last', 'E: The value "XY" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('not equal, first', 'E: The value "XY" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('not equal, middle', 'E: The value "XY" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('not equal, last', 'E: The value "XY" can''t be evaluated into type Option. | Evaluate:Format');
#else
        Observer.Expect('or, first', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('or, middle', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('or, last', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('not equal, first', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('not equal, middle', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('not equal, last', 'E: The type NavOption is unknown. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_Ten_Text_IntoOption()
    // CLAIM: a text that is no number for an Option field, as the first, the fifth or the last of ten values of SetFilter, raises
    //   as a single value does.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('or, first', TenValues('Option', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 'XY', 1, '1'));
        Observer.Observe('or, fifth', TenValues('Option', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 'XY', 5, '1'));
        Observer.Observe('or, last', TenValues('Option', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 'XY', 10, '1'));
        Observer.Observe('not equal, last', TenValues('Option', '<>%1&<>%2&<>%3&<>%4&<>%5&<>%6&<>%7&<>%8&<>%9&<>%10', 'XY', 10, '1'));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('or, first', 'E: The value "XY" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('or, fifth', 'E: The value "XY" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('or, last', 'E: The value "XY" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('not equal, last', 'E: The value "XY" can''t be evaluated into type Option. | Evaluate:Format');
#else
        Observer.Expect('or, first', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('or, fifth', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('or, last', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('not equal, last', 'E: The type NavOption is unknown. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_Three_Text_IntoEnum()
    // CLAIM: a text that is no number for an Enum field, as the first, the second or the third of three values of SetFilter,
    //   raises as a single value does.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('or, first', ThreeValues('Enum', '%1|%2|%3', 'XY', '1', '1'));
        Observer.Observe('or, middle', ThreeValues('Enum', '%1|%2|%3', '1', 'XY', '1'));
        Observer.Observe('or, last', ThreeValues('Enum', '%1|%2|%3', '1', '1', 'XY'));
        Observer.Observe('not equal, first', ThreeValues('Enum', '<>%1&<>%2&<>%3', 'XY', '1', '1'));
        Observer.Observe('not equal, middle', ThreeValues('Enum', '<>%1&<>%2&<>%3', '1', 'XY', '1'));
        Observer.Observe('not equal, last', ThreeValues('Enum', '<>%1&<>%2&<>%3', '1', '1', 'XY'));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('or, first', 'E: The value "XY" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('or, middle', 'E: The value "XY" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('or, last', 'E: The value "XY" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('not equal, first', 'E: The value "XY" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('not equal, middle', 'E: The value "XY" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('not equal, last', 'E: The value "XY" can''t be evaluated into type Option. | Evaluate:Format');
#else
        Observer.Expect('or, first', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('or, middle', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('or, last', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('not equal, first', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('not equal, middle', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('not equal, last', 'E: The type NavOption is unknown. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_Ten_Text_IntoEnum()
    // CLAIM: a text that is no number for an Enum field, as the first, the fifth or the last of ten values of SetFilter, raises as
    //   a single value does.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('or, first', TenValues('Enum', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 'XY', 1, '1'));
        Observer.Observe('or, fifth', TenValues('Enum', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 'XY', 5, '1'));
        Observer.Observe('or, last', TenValues('Enum', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 'XY', 10, '1'));
        Observer.Observe('not equal, last', TenValues('Enum', '<>%1&<>%2&<>%3&<>%4&<>%5&<>%6&<>%7&<>%8&<>%9&<>%10', 'XY', 10, '1'));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('or, first', 'E: The value "XY" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('or, fifth', 'E: The value "XY" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('or, last', 'E: The value "XY" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('not equal, last', 'E: The value "XY" can''t be evaluated into type Option. | Evaluate:Format');
#else
        Observer.Expect('or, first', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('or, fifth', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('or, last', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('not equal, last', 'E: The type NavOption is unknown. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_Three_Integer_IntoDate()
    // CLAIM: an Integer for a Date field, as the first, the second or the third of three values of SetFilter, raises as a single
    //   value does.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('or, first', ThreeValues('Date', '%1|%2|%3', 5, 20260117D, 20260117D));
        Observer.Observe('or, middle', ThreeValues('Date', '%1|%2|%3', 20260117D, 5, 20260117D));
        Observer.Observe('or, last', ThreeValues('Date', '%1|%2|%3', 20260117D, 20260117D, 5));
        Observer.Observe('not equal, first', ThreeValues('Date', '<>%1&<>%2&<>%3', 5, 20260117D, 20260117D));
        Observer.Observe('not equal, middle', ThreeValues('Date', '<>%1&<>%2&<>%3', 20260117D, 5, 20260117D));
        Observer.Observe('not equal, last', ThreeValues('Date', '<>%1&<>%2&<>%3', 20260117D, 20260117D, 5));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('or, first', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('or, middle', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('or, last', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('not equal, first', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('not equal, middle', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('not equal, last', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else
        Observer.Expect('or, first', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('or, middle', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('or, last', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('not equal, first', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('not equal, middle', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('not equal, last', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_Ten_Integer_IntoDate()
    // CLAIM: an Integer for a Date field, as the first, the fifth or the last of ten values of SetFilter, raises as a single value
    //   does.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('or, first', TenValues('Date', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 5, 1, 20260117D));
        Observer.Observe('or, fifth', TenValues('Date', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 5, 5, 20260117D));
        Observer.Observe('or, last', TenValues('Date', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 5, 10, 20260117D));
        Observer.Observe('not equal, last', TenValues('Date', '<>%1&<>%2&<>%3&<>%4&<>%5&<>%6&<>%7&<>%8&<>%9&<>%10', 5, 10, 20260117D));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('or, first', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('or, fifth', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('or, last', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('not equal, last', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else
        Observer.Expect('or, first', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('or, fifth', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('or, last', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('not equal, last', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_Three_Integer_IntoGuid()
    // CLAIM: an Integer for a Guid field, as the first, the second or the third of three values of SetFilter, raises as a single
    //   value does.
    var
        Observer: Codeunit "Probe Observer";
        G: Guid;
    begin
        Initialize();
        G := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        Observer.Observe('or, first', ThreeValues('Guid', '%1|%2|%3', 5, G, G));
        Observer.Observe('or, middle', ThreeValues('Guid', '%1|%2|%3', G, 5, G));
        Observer.Observe('or, last', ThreeValues('Guid', '%1|%2|%3', G, G, 5));
        Observer.Observe('not equal, first', ThreeValues('Guid', '<>%1&<>%2&<>%3', 5, G, G));
        Observer.Observe('not equal, middle', ThreeValues('Guid', '<>%1&<>%2&<>%3', G, 5, G));
        Observer.Observe('not equal, last', ThreeValues('Guid', '<>%1&<>%2&<>%3', G, G, 5));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('or, first', 'E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('or, middle', 'E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('or, last', 'E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('not equal, first', 'E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('not equal, middle', 'E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('not equal, last', 'E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('or, first', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('or, middle', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('or, last', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('not equal, first', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('not equal, middle', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('not equal, last', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_Ten_Integer_IntoGuid()
    // CLAIM: an Integer for a Guid field, as the first, the fifth or the last of ten values of SetFilter, raises as a single value
    //   does.
    var
        Observer: Codeunit "Probe Observer";
        G: Guid;
    begin
        Initialize();
        G := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        Observer.Observe('or, first', TenValues('Guid', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 5, 1, G));
        Observer.Observe('or, fifth', TenValues('Guid', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 5, 5, G));
        Observer.Observe('or, last', TenValues('Guid', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 5, 10, G));
        Observer.Observe('not equal, last', TenValues('Guid', '<>%1&<>%2&<>%3&<>%4&<>%5&<>%6&<>%7&<>%8&<>%9&<>%10', 5, 10, G));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('or, first', 'E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('or, fifth', 'E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('or, last', 'E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('not equal, last', 'E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('or, first', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('or, fifth', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('or, last', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('not equal, last', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_Three_Text_IntoGuid()
    // CLAIM: a text that is no Guid for a Guid field, as the first, the second or the third of three values of SetFilter, raises
    //   as a single value does.
    var
        Observer: Codeunit "Probe Observer";
        G: Guid;
    begin
        Initialize();
        G := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        Observer.Observe('or, first', ThreeValues('Guid', '%1|%2|%3', 'XY', G, G));
        Observer.Observe('or, middle', ThreeValues('Guid', '%1|%2|%3', G, 'XY', G));
        Observer.Observe('or, last', ThreeValues('Guid', '%1|%2|%3', G, G, 'XY'));
        Observer.Observe('not equal, first', ThreeValues('Guid', '<>%1&<>%2&<>%3', 'XY', G, G));
        Observer.Observe('not equal, middle', ThreeValues('Guid', '<>%1&<>%2&<>%3', G, 'XY', G));
        Observer.Observe('not equal, last', ThreeValues('Guid', '<>%1&<>%2&<>%3', G, G, 'XY'));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('or, first', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('or, middle', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('or, last', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('not equal, first', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('not equal, middle', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('not equal, last', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('or, first', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('or, middle', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('or, last', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('not equal, first', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('not equal, middle', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('not equal, last', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_Ten_Text_IntoGuid()
    // CLAIM: a text that is no Guid for a Guid field, as the first, the fifth or the last of ten values of SetFilter, raises as a
    //   single value does.
    var
        Observer: Codeunit "Probe Observer";
        G: Guid;
    begin
        Initialize();
        G := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        Observer.Observe('or, first', TenValues('Guid', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 'XY', 1, G));
        Observer.Observe('or, fifth', TenValues('Guid', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 'XY', 5, G));
        Observer.Observe('or, last', TenValues('Guid', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 'XY', 10, G));
        Observer.Observe('not equal, last', TenValues('Guid', '<>%1&<>%2&<>%3&<>%4&<>%5&<>%6&<>%7&<>%8&<>%9&<>%10', 'XY', 10, G));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('or, first', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('or, fifth', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('or, last', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('not equal, last', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('or, first', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('or, fifth', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('or, last', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('not equal, last', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_Three_Decimal_IntoInteger()
    // CLAIM: a Decimal beyond Int32 for an Integer field, as the first, the second or the third of three values of SetFilter,
    //   raises as a single value does.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('or, first', ThreeValues('Integer', '%1|%2|%3', 3000000000.0, 5.0, 5.0));
        Observer.Observe('or, middle', ThreeValues('Integer', '%1|%2|%3', 5.0, 3000000000.0, 5.0));
        Observer.Observe('or, last', ThreeValues('Integer', '%1|%2|%3', 5.0, 5.0, 3000000000.0));
        Observer.Observe('not equal, first', ThreeValues('Integer', '<>%1&<>%2&<>%3', 3000000000.0, 5.0, 5.0));
        Observer.Observe('not equal, middle', ThreeValues('Integer', '<>%1&<>%2&<>%3', 5.0, 3000000000.0, 5.0));
        Observer.Observe('not equal, last', ThreeValues('Integer', '<>%1&<>%2&<>%3', 5.0, 5.0, 3000000000.0));
        Observer.Expect('or, first', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32. | ConversionCast');
        Observer.Expect('or, middle', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32. | ConversionCast');
        Observer.Expect('or, last', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32. | ConversionCast');
        Observer.Expect('not equal, first', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32. | ConversionCast');
        Observer.Expect('not equal, middle', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32. | ConversionCast');
        Observer.Expect('not equal, last', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32. | ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_Ten_Decimal_IntoInteger()
    // CLAIM: a Decimal beyond Int32 for an Integer field, as the first, the fifth or the last of ten values of SetFilter, raises
    //   as a single value does.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('or, first', TenValues('Integer', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 3000000000.0, 1, 5.0));
        Observer.Observe('or, fifth', TenValues('Integer', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 3000000000.0, 5, 5.0));
        Observer.Observe('or, last', TenValues('Integer', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 3000000000.0, 10, 5.0));
        Observer.Observe('not equal, last', TenValues('Integer', '<>%1&<>%2&<>%3&<>%4&<>%5&<>%6&<>%7&<>%8&<>%9&<>%10', 3000000000.0, 10, 5.0));
        Observer.Expect('or, first', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32. | ConversionCast');
        Observer.Expect('or, fifth', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32. | ConversionCast');
        Observer.Expect('or, last', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32. | ConversionCast');
        Observer.Expect('not equal, last', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32. | ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_Three_BigInteger_IntoOption()
    // CLAIM: a BigInteger beyond Int32 for an Option field, as the first, the second or the third of three values of SetFilter,
    //   raises as a single value does.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('or, first', ThreeValues('Option', '%1|%2|%3', 5000000000L, 1, 1));
        Observer.Observe('or, middle', ThreeValues('Option', '%1|%2|%3', 1, 5000000000L, 1));
        Observer.Observe('or, last', ThreeValues('Option', '%1|%2|%3', 1, 1, 5000000000L));
        Observer.Observe('not equal, first', ThreeValues('Option', '<>%1&<>%2&<>%3', 5000000000L, 1, 1));
        Observer.Observe('not equal, middle', ThreeValues('Option', '<>%1&<>%2&<>%3', 1, 5000000000L, 1));
        Observer.Observe('not equal, last', ThreeValues('Option', '<>%1&<>%2&<>%3', 1, 1, 5000000000L));
        Observer.Expect('or, first', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('or, middle', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('or, last', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('not equal, first', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('not equal, middle', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('not equal, last', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_Ten_BigInteger_IntoOption()
    // CLAIM: a BigInteger beyond Int32 for an Option field, as the first, the fifth or the last of ten values of SetFilter, raises
    //   as a single value does.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('or, first', TenValues('Option', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 5000000000L, 1, 1));
        Observer.Observe('or, fifth', TenValues('Option', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 5000000000L, 5, 1));
        Observer.Observe('or, last', TenValues('Option', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 5000000000L, 10, 1));
        Observer.Observe('not equal, last', TenValues('Option', '<>%1&<>%2&<>%3&<>%4&<>%5&<>%6&<>%7&<>%8&<>%9&<>%10', 5000000000L, 10, 1));
        Observer.Expect('or, first', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('or, fifth', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('or, last', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('not equal, last', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_Converts_Date_IntoDecimal()
    // CLAIM: a Date for a Decimal field converts at every place of three and of ten values of SetFilter.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('three', ThreeValues('Decimal', '%1|%2|%3', 20260117D, 20260117D, 20260117D));
        Observer.Observe('three, not equal', ThreeValues('Decimal', '<>%1&<>%2&<>%3', 20260117D, 20260117D, 20260117D));
        Observer.Observe('ten', TenValues('Decimal', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 20260117D, 1, 20260117D));
        Observer.Expect('three', 'ok: 1,479,997|1,479,997|1,479,997');
        Observer.Expect('three, not equal', 'ok: <>1,479,997&<>1,479,997&<>1,479,997');
        Observer.Expect('ten', 'ok: 1,479,997|1,479,997|1,479,997|1,479,997|1,479,997|1,479,997|1,479,997|1,479,997|1,479,997|1,479,997');
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_Converts_Boolean_IntoCode()
    // CLAIM: a Boolean for a Code field converts at every place of three and of ten values of SetFilter.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('three', ThreeValues('Code', '%1|%2|%3', true, true, true));
        Observer.Observe('three, not equal', ThreeValues('Code', '<>%1&<>%2&<>%3', true, true, true));
        Observer.Observe('ten', TenValues('Code', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', true, 1, true));
        Observer.Expect('three', 'ok: YES|YES|YES');
        Observer.Expect('three, not equal', 'ok: <>YES&<>YES&<>YES');
        Observer.Expect('ten', 'ok: YES|YES|YES|YES|YES|YES|YES|YES|YES|YES');
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_Converts_Integer_IntoBoolean()
    // CLAIM: an Integer for a Boolean field converts at every place of three and of ten values of SetFilter.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('three', ThreeValues('Boolean', '%1|%2|%3', 5, 5, 5));
        Observer.Observe('three, not equal', ThreeValues('Boolean', '<>%1&<>%2&<>%3', 5, 5, 5));
        Observer.Observe('ten', TenValues('Boolean', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 5, 1, 5));
        Observer.Expect('three', 'ok: Yes|Yes|Yes');
        Observer.Expect('three, not equal', 'ok: <>Yes&<>Yes&<>Yes');
        Observer.Expect('ten', 'ok: Yes|Yes|Yes|Yes|Yes|Yes|Yes|Yes|Yes|Yes');
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_Converts_Text_IntoInteger()
    // CLAIM: a text of digits for an Integer field converts at every place of three and of ten values of SetFilter.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('three', ThreeValues('Integer', '%1|%2|%3', '7', '7', '7'));
        Observer.Observe('three, not equal', ThreeValues('Integer', '<>%1&<>%2&<>%3', '7', '7', '7'));
        Observer.Observe('ten', TenValues('Integer', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', '7', 1, '7'));
        Observer.Expect('three', 'ok: 7|7|7');
        Observer.Expect('three, not equal', 'ok: <>7&<>7&<>7');
        Observer.Expect('ten', 'ok: 7|7|7|7|7|7|7|7|7|7');
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_Converts_Date_IntoInteger()
    // CLAIM: a Date for an Integer field converts at every place of three and of ten values of SetFilter.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('three', ThreeValues('Integer', '%1|%2|%3', 20260117D, 20260117D, 20260117D));
        Observer.Observe('three, not equal', ThreeValues('Integer', '<>%1&<>%2&<>%3', 20260117D, 20260117D, 20260117D));
        Observer.Observe('ten', TenValues('Integer', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 20260117D, 1, 20260117D));
        Observer.Expect('three', 'ok: 1479997|1479997|1479997');
        Observer.Expect('three, not equal', 'ok: <>1479997&<>1479997&<>1479997');
        Observer.Expect('ten', 'ok: 1479997|1479997|1479997|1479997|1479997|1479997|1479997|1479997|1479997|1479997');
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_Converts_Boolean_IntoOption()
    // CLAIM: a Boolean for an Option field converts at every place of three and of ten values of SetFilter.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('three', ThreeValues('Option', '%1|%2|%3', true, true, true));
        Observer.Observe('three, not equal', ThreeValues('Option', '<>%1&<>%2&<>%3', true, true, true));
        Observer.Observe('ten', TenValues('Option', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', true, 1, true));
        Observer.Expect('three', 'ok: Draft|Draft|Draft');
        Observer.Expect('three, not equal', 'ok: <>Draft&<>Draft&<>Draft');
        Observer.Expect('ten', 'ok: Draft|Draft|Draft|Draft|Draft|Draft|Draft|Draft|Draft|Draft');
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_Converts_Enum_IntoText()
    // CLAIM: an Enum value for a Text field converts at every place of three and of ten values of SetFilter.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('three', ThreeValues('Text', '%1|%2|%3', "ALT Status"::Active, "ALT Status"::Active, "ALT Status"::Active));
        Observer.Observe('three, not equal', ThreeValues('Text', '<>%1&<>%2&<>%3', "ALT Status"::Active, "ALT Status"::Active, "ALT Status"::Active));
        Observer.Observe('ten', TenValues('Text', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', "ALT Status"::Active, 1, "ALT Status"::Active));
        Observer.Expect('three', 'ok: Active|Active|Active');
        Observer.Expect('three, not equal', 'ok: <>Active&<>Active&<>Active');
        Observer.Expect('ten', 'ok: Active|Active|Active|Active|Active|Active|Active|Active|Active|Active');
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_Converts_Text_IntoOption()
    // CLAIM: a text of digits for an Option field converts at every place of three and of ten values of SetFilter.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('three', ThreeValues('Option', '%1|%2|%3', '2', '2', '2'));
        Observer.Observe('three, not equal', ThreeValues('Option', '<>%1&<>%2&<>%3', '2', '2', '2'));
        Observer.Observe('ten', TenValues('Option', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', '2', 1, '2'));
        Observer.Expect('three', 'ok: Active|Active|Active');
        Observer.Expect('three, not equal', 'ok: <>Active&<>Active&<>Active');
        Observer.Expect('ten', 'ok: Active|Active|Active|Active|Active|Active|Active|Active|Active|Active');
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_FilterText_RangeOr()
    // CLAIM: under the filter text %1..%2|%3 a text that is no number raises at every place of three values; digits convert.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('all digits', ThreeValues('Integer', '%1..%2|%3', '5', '7', '9'));
        Observer.Observe('first', ThreeValues('Integer', '%1..%2|%3', 'XY', '7', '9'));
        Observer.Observe('middle', ThreeValues('Integer', '%1..%2|%3', '5', 'XY', '9'));
        Observer.Observe('last', ThreeValues('Integer', '%1..%2|%3', '5', '7', 'XY'));
        Observer.Expect('all digits', 'ok: 5..7|9');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('first', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('middle', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('last', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
#else
        Observer.Expect('first', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('middle', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('last', 'E: The type NavInteger is unknown. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_FilterText_SignsOr()
    // CLAIM: under the filter text >%1&<%2|%3 a text that is no number raises at every place of three values; digits convert.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('all digits', ThreeValues('Integer', '>%1&<%2|%3', '5', '7', '9'));
        Observer.Observe('first', ThreeValues('Integer', '>%1&<%2|%3', 'XY', '7', '9'));
        Observer.Observe('middle', ThreeValues('Integer', '>%1&<%2|%3', '5', 'XY', '9'));
        Observer.Observe('last', ThreeValues('Integer', '>%1&<%2|%3', '5', '7', 'XY'));
        Observer.Expect('all digits', 'ok: >5&<7|9');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('first', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('middle', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('last', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
#else
        Observer.Expect('first', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('middle', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('last', 'E: The type NavInteger is unknown. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_FilterText_SignsAnd()
    // CLAIM: under the filter text >=%1&<=%2&<>%3 a text that is no number raises at every place of three values; digits convert.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('all digits', ThreeValues('Integer', '>=%1&<=%2&<>%3', '5', '7', '9'));
        Observer.Observe('first', ThreeValues('Integer', '>=%1&<=%2&<>%3', 'XY', '7', '9'));
        Observer.Observe('middle', ThreeValues('Integer', '>=%1&<=%2&<>%3', '5', 'XY', '9'));
        Observer.Observe('last', ThreeValues('Integer', '>=%1&<=%2&<>%3', '5', '7', 'XY'));
        Observer.Expect('all digits', 'ok: >=5&<=7&<>9');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('first', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('middle', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('last', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
#else
        Observer.Expect('first', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('middle', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('last', 'E: The type NavInteger is unknown. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_FilterText_OrAnd()
    // CLAIM: under the filter text %1|%2&%3 a text that is no number raises at every place of three values; digits convert.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('all digits', ThreeValues('Integer', '%1|%2&%3', '5', '7', '9'));
        Observer.Observe('first', ThreeValues('Integer', '%1|%2&%3', 'XY', '7', '9'));
        Observer.Observe('middle', ThreeValues('Integer', '%1|%2&%3', '5', 'XY', '9'));
        Observer.Observe('last', ThreeValues('Integer', '%1|%2&%3', '5', '7', 'XY'));
        Observer.Expect('all digits', 'ok: 5|7&9');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('first', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('middle', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('last', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
#else
        Observer.Expect('first', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('middle', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('last', 'E: The type NavInteger is unknown. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_FilterText_OpenRanges()
    // CLAIM: under the filter text ..%1|%2|%3.. a text that is no number raises at every place of three values; digits convert.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('all digits', ThreeValues('Integer', '..%1|%2|%3..', '5', '7', '9'));
        Observer.Observe('first', ThreeValues('Integer', '..%1|%2|%3..', 'XY', '7', '9'));
        Observer.Observe('middle', ThreeValues('Integer', '..%1|%2|%3..', '5', 'XY', '9'));
        Observer.Observe('last', ThreeValues('Integer', '..%1|%2|%3..', '5', '7', 'XY'));
        Observer.Expect('all digits', 'ok: ..5|7|9..');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('first', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('middle', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('last', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
#else
        Observer.Expect('first', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('middle', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('last', 'E: The type NavInteger is unknown. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_FilterText_Reversed()
    // CLAIM: under the filter text %3|%2|%1 a text that is no number raises at every place of three values; digits convert.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('all digits', ThreeValues('Integer', '%3|%2|%1', '5', '7', '9'));
        Observer.Observe('first', ThreeValues('Integer', '%3|%2|%1', 'XY', '7', '9'));
        Observer.Observe('middle', ThreeValues('Integer', '%3|%2|%1', '5', 'XY', '9'));
        Observer.Observe('last', ThreeValues('Integer', '%3|%2|%1', '5', '7', 'XY'));
        Observer.Expect('all digits', 'ok: 9|7|5');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('first', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('middle', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('last', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
#else
        Observer.Expect('first', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('middle', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('last', 'E: The type NavInteger is unknown. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_NotNamed()
    // CLAIM: a value that the filter text does not name is not converted, so it raises nothing.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('%1 of three, all digits', ThreeValues('Integer', '%1', '5', '7', '9'));
        Observer.Observe('%1 of three, second', ThreeValues('Integer', '%1', '5', 'XY', '9'));
        Observer.Observe('%1 of three, third', ThreeValues('Integer', '%1', '5', '7', 'XY'));
        Observer.Observe('%3 of three, first', ThreeValues('Integer', '%3', 'XY', '7', '9'));
        Observer.Observe('%1|%1|%2, third', ThreeValues('Integer', '%1|%1|%2', '5', '7', 'XY'));
        Observer.Observe('%1 of two, second', TwoValues('Integer', '%1', '5', 'XY'));
        Observer.Observe('%2 of two, first', TwoValues('Integer', '%2', 'XY', '5'));
        Observer.Observe('no placeholder', ThreeValues('Integer', '4', 'XY', '7', '9'));
        Observer.Expect('%1 of three, all digits', 'ok: 5');
        Observer.Expect('%1 of three, second', 'ok: 5');
        Observer.Expect('%1 of three, third', 'ok: 5');
        Observer.Expect('%3 of three, first', 'ok: 9');
        Observer.Expect('%1|%1|%2, third', 'ok: 5|5|7');
        Observer.Expect('%1 of two, second', 'ok: 5');
        Observer.Expect('%2 of two, first', 'ok: 5');
        Observer.Expect('no placeholder', 'ok: 4');
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_TwoRaise()
    // CLAIM: of two values that do not convert, the one whose placeholder comes first in the filter text raises. On BC 27.5 the
    //   error of a text names no text; there the readings with a Guid and a text show the order.
    var
        Observer: Codeunit "Probe Observer";
        G: Guid;
    begin
        Initialize();
        G := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        Observer.Observe('%1|%2|%3', ThreeValues('Integer', '%1|%2|%3', 'XY', 'AB', '5'));
        Observer.Observe('%2|%1|%3', ThreeValues('Integer', '%2|%1|%3', 'XY', 'AB', '5'));
        Observer.Observe('%3|%2|%1', ThreeValues('Integer', '%3|%2|%1', 'XY', 'AB', '5'));
        Observer.Observe('second and third', ThreeValues('Integer', '%1|%2|%3', '5', 'AB', 'XY'));
        Observer.Observe('%1|%2|%3, Guid and text', ThreeValues('Integer', '%1|%2|%3', G, 'XY', '5'));
        Observer.Observe('%2|%1|%3, Guid and text', ThreeValues('Integer', '%2|%1|%3', G, 'XY', '5'));
        Observer.Observe('%3|%2|%1, Guid and text', ThreeValues('Integer', '%3|%2|%1', G, 'XY', '5'));
        Observer.Observe('%1|%2|%3, text and Guid', ThreeValues('Integer', '%1|%2|%3', 'XY', G, '5'));
        Observer.Observe('%2|%1|%3, text and Guid', ThreeValues('Integer', '%2|%1|%3', 'XY', G, '5'));
        Observer.Observe('Record, %1|%2|%3, Guid and text', RecordThree('%1|%2|%3', G, 'XY', '5'));
        Observer.Observe('Record, %2|%1|%3, Guid and text', RecordThree('%2|%1|%3', G, 'XY', '5'));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('%1|%2|%3', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('%2|%1|%3', 'E: The value "AB" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('%3|%2|%1', 'E: The value "AB" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('second and third', 'E: The value "AB" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('%1|%2|%3, Guid and text', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type Integer. | Evaluate:Conversion');
        Observer.Expect('%2|%1|%3, Guid and text', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('%3|%2|%1, Guid and text', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('%1|%2|%3, text and Guid', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('%2|%1|%3, text and Guid', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type Integer. | Evaluate:Conversion');
        Observer.Expect('Record, %1|%2|%3, Guid and text', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type Integer. | Evaluate:Conversion');
        Observer.Expect('Record, %2|%1|%3, Guid and text', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
#else
        Observer.Expect('%1|%2|%3', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('%2|%1|%3', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('%3|%2|%1', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('second and third', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('%1|%2|%3, Guid and text', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.Int32. | Conversion');
        Observer.Expect('%2|%1|%3, Guid and text', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('%3|%2|%1, Guid and text', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('%1|%2|%3, text and Guid', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('%2|%1|%3, text and Guid', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.Int32. | Conversion');
        Observer.Expect('Record, %1|%2|%3, Guid and text', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.Int32. | Conversion');
        Observer.Expect('Record, %2|%1|%3, Guid and text', 'E: The type NavInteger is unknown. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_MixedTypes()
    // CLAIM: three values of three types for one field convert each by its own type.
    var
        Observer: Codeunit "Probe Observer";
        G: Guid;
    begin
        Initialize();
        G := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        Observer.Observe('Integer', ThreeValues('Integer', '%1|%2|%3', '5', 20260117D, true));
        Observer.Observe('Decimal', ThreeValues('Decimal', '%1|%2|%3', '1.5', 20260117D, 7));
        Observer.Observe('Integer, the Guid raises', ThreeValues('Integer', '%1|%2|%3', '5', 20260117D, G));
        Observer.Expect('Integer', 'ok: 5|1479997|1');
        Observer.Expect('Decimal', 'ok: 1.5|1,479,997|7');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer, the Guid raises', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type Integer. | Evaluate:Conversion');
#else
        Observer.Expect('Integer, the Guid raises', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.Int32. | Conversion');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_Typed_TextIntoInteger()
    // CLAIM: typed texts for an Integer field, not in a Variant, convert or raise at every place of three values and at the first
    //   and the last of ten.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('three, digits', TypedTexts('Integer', '%1|%2|%3', '5', '5', '5'));
        Observer.Observe('three, first', TypedTexts('Integer', '%1|%2|%3', 'XY', '5', '5'));
        Observer.Observe('three, middle', TypedTexts('Integer', '%1|%2|%3', '5', 'XY', '5'));
        Observer.Observe('three, last', TypedTexts('Integer', '%1|%2|%3', '5', '5', 'XY'));
        Observer.Observe('ten, digits', TenTypedTexts('Integer', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', '5', 1, '5'));
        Observer.Observe('ten, first', TenTypedTexts('Integer', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 'XY', 1, '5'));
        Observer.Observe('ten, last', TenTypedTexts('Integer', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 'XY', 10, '5'));
        Observer.Expect('three, digits', 'ok: 5|5|5');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('three, first', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('three, middle', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('three, last', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
#else
        Observer.Expect('three, first', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('three, middle', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('three, last', 'E: The type NavInteger is unknown. | NotSupportedType');
#endif
        Observer.Expect('ten, digits', 'ok: 5|5|5|5|5|5|5|5|5|5');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('ten, first', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('ten, last', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
#else
        Observer.Expect('ten, first', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('ten, last', 'E: The type NavInteger is unknown. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_Typed_TextIntoOption()
    // CLAIM: typed texts for an Option field, not in a Variant, convert or raise at every place of three values and at the first
    //   and the last of ten.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('three, digits', TypedTexts('Option', '%1|%2|%3', '1', '1', '1'));
        Observer.Observe('three, first', TypedTexts('Option', '%1|%2|%3', 'XY', '1', '1'));
        Observer.Observe('three, middle', TypedTexts('Option', '%1|%2|%3', '1', 'XY', '1'));
        Observer.Observe('three, last', TypedTexts('Option', '%1|%2|%3', '1', '1', 'XY'));
        Observer.Observe('ten, digits', TenTypedTexts('Option', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', '1', 1, '1'));
        Observer.Observe('ten, first', TenTypedTexts('Option', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 'XY', 1, '1'));
        Observer.Observe('ten, last', TenTypedTexts('Option', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 'XY', 10, '1'));
        Observer.Expect('three, digits', 'ok: Draft|Draft|Draft');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('three, first', 'E: The value "XY" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('three, middle', 'E: The value "XY" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('three, last', 'E: The value "XY" can''t be evaluated into type Option. | Evaluate:Format');
#else
        Observer.Expect('three, first', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('three, middle', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('three, last', 'E: The type NavOption is unknown. | NotSupportedType');
#endif
        Observer.Expect('ten, digits', 'ok: Draft|Draft|Draft|Draft|Draft|Draft|Draft|Draft|Draft|Draft');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('ten, first', 'E: The value "XY" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('ten, last', 'E: The value "XY" can''t be evaluated into type Option. | Evaluate:Format');
#else
        Observer.Expect('ten, first', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('ten, last', 'E: The type NavOption is unknown. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_Typed_IntegerIntoDate()
    // CLAIM: a typed Integer for a Date field raises at every place of three values.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('first', TypedIntegerAndDates('%1|%2|%3', 1));
        Observer.Observe('middle', TypedIntegerAndDates('%1|%2|%3', 2));
        Observer.Observe('last', TypedIntegerAndDates('%1|%2|%3', 3));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('first', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('middle', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('last', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else
        Observer.Expect('first', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('middle', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('last', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_Typed_DecimalIntoInteger()
    // CLAIM: a typed Decimal beyond Int32 for an Integer field raises at every place of three values; 5.0 converts.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('converts', TypedDecimals('%1|%2|%3', 5.0, 5.0, 5.0));
        Observer.Observe('first', TypedDecimals('%1|%2|%3', 3000000000.0, 5.0, 5.0));
        Observer.Observe('middle', TypedDecimals('%1|%2|%3', 5.0, 3000000000.0, 5.0));
        Observer.Observe('last', TypedDecimals('%1|%2|%3', 5.0, 5.0, 3000000000.0));
        Observer.Expect('converts', 'ok: 5|5|5');
        Observer.Expect('first', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32. | ConversionCast');
        Observer.Expect('middle', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32. | ConversionCast');
        Observer.Expect('last', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32. | ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_Record_IntoInteger()
    // CLAIM: Record.SetFilter with three and with ten Variants converts or raises as FieldRef.SetFilter does.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('three, digits', RecordThree('%1|%2|%3', '5', '7', '9'));
        Observer.Observe('three, dates', RecordThree('%1|%2|%3', 20260117D, 20260118D, 20260119D));
        Observer.Observe('three, first', RecordThree('%1|%2|%3', 'XY', '7', '9'));
        Observer.Observe('three, middle', RecordThree('%1|%2|%3', '5', 'XY', '9'));
        Observer.Observe('three, last', RecordThree('%1|%2|%3', '5', '7', 'XY'));
        Observer.Observe('ten, digits', RecordTen('%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', '7', 1, '5'));
        Observer.Observe('ten, first', RecordTen('%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 'XY', 1, '5'));
        Observer.Observe('ten, last', RecordTen('%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 'XY', 10, '5'));
        Observer.Expect('three, digits', 'ok: 5|7|9');
        Observer.Expect('three, dates', 'ok: 1479997|1479999|1480001');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('three, first', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('three, middle', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('three, last', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
#else
        Observer.Expect('three, first', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('three, middle', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('three, last', 'E: The type NavInteger is unknown. | NotSupportedType');
#endif
        Observer.Expect('ten, digits', 'ok: 7|5|5|5|5|5|5|5|5|5');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('ten, first', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('ten, last', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
#else
        Observer.Expect('ten, first', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('ten, last', 'E: The type NavInteger is unknown. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_TextOfGuid()
    // CLAIM: the text of a Guid in a Variant raises for a Guid field at every place of two, three and ten values of SetFilter.
    var
        Observer: Codeunit "Probe Observer";
        G: Guid;
    begin
        Initialize();
        G := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        Observer.Observe('two, first', TwoValues('Guid', '%1|%2', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', G));
        Observer.Observe('two, last', TwoValues('Guid', '%1|%2', G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Observer.Observe('two, both', TwoValues('Guid', '%1|%2', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Observer.Observe('three, first', ThreeValues('Guid', '%1|%2|%3', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', G, G));
        Observer.Observe('three, middle', ThreeValues('Guid', '%1|%2|%3', G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', G));
        Observer.Observe('three, last', ThreeValues('Guid', '%1|%2|%3', G, G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Observer.Observe('three, not equal', ThreeValues('Guid', '<>%1&<>%2&<>%3', G, G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Observer.Observe('ten, first', TenValues('Guid', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', 1, G));
        Observer.Observe('ten, last', TenValues('Guid', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', 10, G));
        Observer.Observe('not named', ThreeValues('Guid', '%1', G, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', 'XY'));
        Observer.Observe('Guids', ThreeValues('Guid', '%1|%2|%3', G, G, G));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('two, first', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('two, last', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('two, both', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('three, first', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('three, middle', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('three, last', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('three, not equal', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('ten, first', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('ten, last', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('two, first', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('two, last', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('two, both', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('three, first', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('three, middle', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('three, last', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('three, not equal', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('ten, first', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('ten, last', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('not named', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Guids', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_Typed_TextIntoGuid()
    // CLAIM: a typed text for a Guid field is read as a Guid at every place of three and of ten values; a text that is no Guid
    //   raises.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('three, Guids', TypedTexts('Guid', '%1|%2|%3', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Observer.Observe('three, first', TypedTexts('Guid', '%1|%2|%3', 'XY', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Observer.Observe('three, last', TypedTexts('Guid', '%1|%2|%3', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', 'XY'));
        Observer.Observe('ten, Guids', TenTypedTexts('Guid', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', 1, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Observer.Observe('ten, last', TenTypedTexts('Guid', '%1|%2|%3|%4|%5|%6|%7|%8|%9|%10', 'XY', 10, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Observer.Expect('three, Guids', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('three, first', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('three, last', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Expect('ten, Guids', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('ten, last', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_TypedAndVariant_TextIntoGuid()
    // CLAIM: of a typed text and a text in a Variant for a Guid field, the typed one is read as a Guid and the one in the Variant
    //   raises.
    var
        Observer: Codeunit "Probe Observer";
        G: Guid;
    begin
        Initialize();
        G := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        Observer.Observe('text first, Guid texts', TextAndVariant('%1|%2', true, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Observer.Observe('text first, a Guid text and a Guid', TextAndVariant('%1|%2', true, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', G));
        Observer.Observe('text first, no Guid and a Guid', TextAndVariant('%1|%2', true, 'XY', G));
        Observer.Observe('text first, range, Guid texts', TextAndVariant('%1..%2', true, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Observer.Observe('Variant first, Guid texts', TextAndVariant('%1|%2', false, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Observer.Observe('Variant first, a Guid text and a Guid', TextAndVariant('%1|%2', false, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', G));
        Observer.Observe('Variant first, no Guid and a Guid', TextAndVariant('%1|%2', false, 'XY', G));
        Observer.Observe('Variant first, range, Guid texts', TextAndVariant('%1..%2', false, '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('text first, Guid texts', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('text first, Guid texts', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('text first, a Guid text and a Guid', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('text first, no Guid and a Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('text first, range, Guid texts', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('Variant first, Guid texts', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('text first, range, Guid texts', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('Variant first, Guid texts', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Variant first, a Guid text and a Guid', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Variant first, no Guid and a Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Variant first, range, Guid texts', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Variant first, range, Guid texts', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure ValueCount_Hundred()
    // CLAIM: SetFilter with a hundred values: %100 is the hundredth value and %10 the tenth.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('%100', HundredValues('%100', 100, '7', '5'));
        Observer.Observe('%10', HundredValues('%10', 10, '7', '5'));
        Observer.Observe('%1 and %100', HundredValues('%1|%100', 100, '7', '5'));
        Observer.Observe('%100 and %1', HundredValues('%100|%1', 1, '7', '5'));
        Observer.Observe('%99', HundredValues('<>%99', 99, '7', '5'));
        Observer.Observe('%100 raises', HundredValues('%1|%100', 100, 'XY', '5'));
        Observer.Observe('%100 not named', HundredValues('%1|%10', 100, 'XY', '5'));
        Observer.Expect('%100', 'ok: 7');
        Observer.Expect('%10', 'ok: 7');
        Observer.Expect('%1 and %100', 'ok: 5|7');
        Observer.Expect('%100 and %1', 'ok: 5|7');
        Observer.Expect('%99', 'ok: <>7');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('%100 raises', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
#else
        Observer.Expect('%100 raises', 'E: The type NavInteger is unknown. | NotSupportedType');
#endif
        Observer.Expect('%100 not named', 'ok: 5|5');
        Observer.Verify();
    end;
}
