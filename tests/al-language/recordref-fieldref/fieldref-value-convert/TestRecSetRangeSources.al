// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setrange-joker-joker-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: ALT Universal (60000), ALT Status (60009), Probe Observer (69160)
// BC versions: 27.5+
// Area: Record.SetRange and Record.SetFilter whose values come from FieldRef.Value, from a Variant, or mixed with a typed value.
//   FR is FieldRef.Value of a field that holds the value, V a Variant with the same value, T a value of the field's own type. An
//   observation lists the outcomes in the order of the calls; calls with the same outcome share one entry, and
//   "every call" stands for all of them.
// Measured on BC 28.5 (build 28.5.54976.60678) and BC 27.5 (build 27.5.54899.60456); every reading is asserted verbatim.

codeunit 96169 "REC FRef Convert Source Tests"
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

    [Test]
    procedure Mixed_TextXY()
    // CLAIM: Record.SetRange and Record.SetFilter on a field of each type, with the text XY from FieldRef.Value, in a Variant, or
    //   one of them beside a value of the field's own type: it converts for Code, Text. It raises for Integer, Decimal, Boolean,
    //   Option, Date, Guid.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('Integer', MixedCalls('Integer', 'Text', 'XY'));
        Observer.Observe('Decimal', MixedCalls('Decimal', 'Text', 'XY'));
        Observer.Observe('Boolean', MixedCalls('Boolean', 'Text', 'XY'));
        Observer.Observe('Option', MixedCalls('Option', 'Text', 'XY'));
        Observer.Observe('Date', MixedCalls('Date', 'Text', 'XY'));
        Observer.Observe('Guid', MixedCalls('Guid', 'Text', 'XY'));
        Observer.Observe('Code', MixedCalls('Code', 'Text', 'XY'));
        Observer.Observe('Text', MixedCalls('Text', 'Text', 'XY'));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'every call = E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('Decimal', 'every call = E: The value "XY" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('Boolean', 'every call = E: The value "XY" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'every call = E: The value "XY" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'every call = E: The format of the Date ''XY'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Guid', 'SetRange(FR); SetRange(FR, V); SetRange(T, FR); SetRange(FR, T); SetRange(FR, FR); SetFilter(One; FR); SetFilter(Range; FR, V); SetFilter(Range; T, FR); SetFilter(Range; FR, T); SetFilter(Or; FR, V); SetFilter(Or; T, FR); SetFilter(Or; FR, T) = E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ SetRange(V, FR); SetRange(V, T); SetRange(T, V); SetFilter(Range; V, FR); SetFilter(Range; V, T); SetFilter(Range; T, V); SetFilter(Or; V, FR); SetFilter(Or; V, T); SetFilter(Or; T, V) = E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'every call = E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('Decimal', 'every call = E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('Boolean', 'every call = E: The type NavBoolean is unknown. | NotSupportedType');
        Observer.Expect('Option', 'every call = E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Date', 'every call = E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'SetRange(FR); SetRange(FR, V); SetRange(T, FR); SetRange(FR, T); SetRange(FR, FR); SetFilter(One; FR); SetFilter(Range; FR, V); SetFilter(Range; T, FR); SetFilter(Range; FR, T); SetFilter(Or; FR, V); SetFilter(Or; T, FR); SetFilter(Or; FR, T) = E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ SetRange(V, FR); SetRange(V, T); SetRange(T, V); SetFilter(Range; V, FR); SetFilter(Range; V, T); SetFilter(Range; T, V); SetFilter(Or; V, FR); SetFilter(Or; V, T); SetFilter(Or; T, V) = E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Code Field: XY ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Code Field: XY..B ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Code Field: B..XY ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Code Field: XY..XY ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Code Field: XY|XY ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Code Field: XY|B ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Code Field: B|XY');
        Observer.Expect('Text', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Text Field: XY ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Text Field: XY..b ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Text Field: b..XY ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Text Field: XY..XY ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Text Field: XY|XY ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Text Field: XY|b ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Text Field: b|XY');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_Text5()
    // CLAIM: Record.SetRange and Record.SetFilter on a field of each type, with the text 5 from FieldRef.Value, in a Variant, or
    //   one of them beside a value of the field's own type: it converts for Integer, Decimal, Boolean, Option, Code, Text. It
    //   raises for Date, Guid.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('Integer', MixedCalls('Integer', 'Text', '5'));
        Observer.Observe('Decimal', MixedCalls('Decimal', 'Text', '5'));
        Observer.Observe('Boolean', MixedCalls('Boolean', 'Text', '5'));
        Observer.Observe('Option', MixedCalls('Option', 'Text', '5'));
        Observer.Observe('Date', MixedCalls('Date', 'Text', '5'));
        Observer.Observe('Guid', MixedCalls('Guid', 'Text', '5'));
        Observer.Observe('Code', MixedCalls('Code', 'Text', '5'));
        Observer.Observe('Text', MixedCalls('Text', 'Text', '5'));
        Observer.Expect('Integer', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Integer Field: 5 ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Integer Field: 5..7 ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Integer Field: 7..5 ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Integer Field: 5..5 ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Integer Field: 5|5 ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Integer Field: 5|7 ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Integer Field: 7|5');
        Observer.Expect('Decimal', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Decimal Field: 5 ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Decimal Field: 5..7.25 ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Decimal Field: 7.25..5 ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Decimal Field: 5..5 ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Decimal Field: 5|5 ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Decimal Field: 5|7.25 ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Decimal Field: 7.25|5');
        Observer.Expect('Boolean', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Boolean Field: Yes ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Boolean Field: Yes..No ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Boolean Field: No..Yes ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Boolean Field: Yes..Yes ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Boolean Field: Yes|Yes ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Boolean Field: Yes|No ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Boolean Field: No|Yes');
        Observer.Expect('Option', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Option Field: 5 ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Option Field: 5..Active ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Option Field: Active..5 ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Option Field: 5..5 ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Option Field: 5|5 ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Option Field: 5|Active ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Option Field: Active|5');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'every call = E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Guid', 'SetRange(FR); SetRange(FR, V); SetRange(T, FR); SetRange(FR, T); SetRange(FR, FR); SetFilter(One; FR); SetFilter(Range; FR, V); SetFilter(Range; T, FR); SetFilter(Range; FR, T); SetFilter(Or; FR, V); SetFilter(Or; T, FR); SetFilter(Or; FR, T) = E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ SetRange(V, FR); SetRange(V, T); SetRange(T, V); SetFilter(Range; V, FR); SetFilter(Range; V, T); SetFilter(Range; T, V); SetFilter(Or; V, FR); SetFilter(Or; V, T); SetFilter(Or; T, V) = E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'every call = E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'SetRange(FR); SetRange(FR, V); SetRange(T, FR); SetRange(FR, T); SetRange(FR, FR); SetFilter(One; FR); SetFilter(Range; FR, V); SetFilter(Range; T, FR); SetFilter(Range; FR, T); SetFilter(Or; FR, V); SetFilter(Or; T, FR); SetFilter(Or; FR, T) = E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ SetRange(V, FR); SetRange(V, T); SetRange(T, V); SetFilter(Range; V, FR); SetFilter(Range; V, T); SetFilter(Range; T, V); SetFilter(Or; V, FR); SetFilter(Or; V, T); SetFilter(Or; T, V) = E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Code Field: 5 ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Code Field: 5..B ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Code Field: B..5 ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Code Field: 5..5 ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Code Field: 5|5 ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Code Field: 5|B ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Code Field: B|5');
        Observer.Expect('Text', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Text Field: 5 ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Text Field: 5..b ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Text Field: b..5 ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Text Field: 5..5 ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Text Field: 5|5 ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Text Field: 5|b ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Text Field: b|5');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_Integer5()
    // CLAIM: Record.SetRange and Record.SetFilter on a field of each type, with the Integer 5 from FieldRef.Value, in a Variant,
    //   or one of them beside a value of the field's own type: it converts for Integer, Decimal, Boolean, Option, Code, Text. It
    //   raises for Date, Guid.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('Integer', MixedCalls('Integer', 'Integer', '5'));
        Observer.Observe('Decimal', MixedCalls('Decimal', 'Integer', '5'));
        Observer.Observe('Boolean', MixedCalls('Boolean', 'Integer', '5'));
        Observer.Observe('Option', MixedCalls('Option', 'Integer', '5'));
        Observer.Observe('Date', MixedCalls('Date', 'Integer', '5'));
        Observer.Observe('Guid', MixedCalls('Guid', 'Integer', '5'));
        Observer.Observe('Code', MixedCalls('Code', 'Integer', '5'));
        Observer.Observe('Text', MixedCalls('Text', 'Integer', '5'));
        Observer.Expect('Integer', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Integer Field: 5 ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Integer Field: 5..7 ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Integer Field: 7..5 ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Integer Field: 5..5 ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Integer Field: 5|5 ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Integer Field: 5|7 ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Integer Field: 7|5');
        Observer.Expect('Decimal', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Decimal Field: 5 ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Decimal Field: 5..7.25 ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Decimal Field: 7.25..5 ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Decimal Field: 5..5 ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Decimal Field: 5|5 ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Decimal Field: 5|7.25 ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Decimal Field: 7.25|5');
        Observer.Expect('Boolean', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Boolean Field: Yes ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Boolean Field: Yes..No ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Boolean Field: No..Yes ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Boolean Field: Yes..Yes ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Boolean Field: Yes|Yes ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Boolean Field: Yes|No ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Boolean Field: No|Yes');
        Observer.Expect('Option', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Option Field: 5 ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Option Field: 5..Active ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Option Field: Active..5 ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Option Field: 5..5 ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Option Field: 5|5 ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Option Field: 5|Active ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Option Field: Active|5');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'every call = E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Guid', 'every call = E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'every call = E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'SetRange(FR); SetRange(FR, V); SetRange(T, FR); SetRange(FR, T); SetRange(FR, FR); SetFilter(One; FR); SetFilter(Range; FR, V); SetFilter(Range; T, FR); SetFilter(Range; FR, T); SetFilter(Or; FR, V); SetFilter(Or; T, FR); SetFilter(Or; FR, T) = E: Invalid Conversion. Source: NavInteger, Destination: NavGuid. | Argument ~ SetRange(V, FR); SetRange(V, T); SetRange(T, V); SetFilter(Range; V, FR); SetFilter(Range; V, T); SetFilter(Range; T, V); SetFilter(Or; V, FR); SetFilter(Or; V, T); SetFilter(Or; T, V) = E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Code Field: 5 ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Code Field: 5..B ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Code Field: B..5 ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Code Field: 5..5 ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Code Field: 5|5 ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Code Field: 5|B ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Code Field: B|5');
        Observer.Expect('Text', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Text Field: 5 ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Text Field: 5..b ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Text Field: b..5 ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Text Field: 5..5 ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Text Field: 5|5 ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Text Field: 5|b ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Text Field: b|5');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_Decimal2Half()
    // CLAIM: Record.SetRange and Record.SetFilter on a field of each type, with the Decimal 2.5 from FieldRef.Value, in a Variant,
    //   or one of them beside a value of the field's own type: it converts for Decimal, Code, Text. It raises for Integer,
    //   Boolean, Option, Date, Guid.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('Integer', MixedCalls('Integer', 'Decimal', '2.5'));
        Observer.Observe('Decimal', MixedCalls('Decimal', 'Decimal', '2.5'));
        Observer.Observe('Boolean', MixedCalls('Boolean', 'Decimal', '2.5'));
        Observer.Observe('Option', MixedCalls('Option', 'Decimal', '2.5'));
        Observer.Observe('Date', MixedCalls('Date', 'Decimal', '2.5'));
        Observer.Observe('Guid', MixedCalls('Guid', 'Decimal', '2.5'));
        Observer.Observe('Code', MixedCalls('Code', 'Decimal', '2.5'));
        Observer.Observe('Text', MixedCalls('Text', 'Decimal', '2.5'));
        Observer.Expect('Integer', 'every call = E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 2.5 to System.Int32. | ConversionCast');
        Observer.Expect('Decimal', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Decimal Field: 2.5 ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Decimal Field: 2.5..7.25 ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Decimal Field: 7.25..2.5 ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Decimal Field: 2.5..2.5 ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Decimal Field: 2.5|2.5 ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Decimal Field: 2.5|7.25 ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Decimal Field: 7.25|2.5');
        Observer.Expect('Boolean', 'every call = E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 2.5 to System.Int32. | ConversionCast');
        Observer.Expect('Option', 'every call = E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 2.5 to System.Int32. | ConversionCast');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'every call = E: The format of the Date ''2.5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Guid', 'every call = E: The value "2.5" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'every call = E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'SetRange(FR); SetRange(FR, V); SetRange(T, FR); SetRange(FR, T); SetRange(FR, FR); SetFilter(One; FR); SetFilter(Range; FR, V); SetFilter(Range; T, FR); SetFilter(Range; FR, T); SetFilter(Or; FR, V); SetFilter(Or; T, FR); SetFilter(Or; FR, T) = E: Invalid Conversion. Source: NavDecimal, Destination: NavGuid. | Argument ~ SetRange(V, FR); SetRange(V, T); SetRange(T, V); SetFilter(Range; V, FR); SetFilter(Range; V, T); SetFilter(Range; T, V); SetFilter(Or; V, FR); SetFilter(Or; V, T); SetFilter(Or; T, V) = E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Code Field: 2.5 ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Code Field: 2.5..B ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Code Field: B..2.5 ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Code Field: 2.5..2.5 ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Code Field: 2.5|2.5 ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Code Field: 2.5|B ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Code Field: B|2.5');
        Observer.Expect('Text', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Text Field: 2.5 ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Text Field: 2.5..b ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Text Field: b..2.5 ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Text Field: 2.5..2.5 ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Text Field: 2.5|2.5 ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Text Field: 2.5|b ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Text Field: b|2.5');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_Date()
    // CLAIM: Record.SetRange and Record.SetFilter on a field of each type, with the Date 2026-01-17 from FieldRef.Value, in a
    //   Variant, or one of them beside a value of the field's own type: it converts for Integer, Decimal, Boolean, Option, Date,
    //   Code, Text. It raises for Guid.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('Integer', MixedCalls('Integer', 'Date', '2026-01-17'));
        Observer.Observe('Decimal', MixedCalls('Decimal', 'Date', '2026-01-17'));
        Observer.Observe('Boolean', MixedCalls('Boolean', 'Date', '2026-01-17'));
        Observer.Observe('Option', MixedCalls('Option', 'Date', '2026-01-17'));
        Observer.Observe('Date', MixedCalls('Date', 'Date', '2026-01-17'));
        Observer.Observe('Guid', MixedCalls('Guid', 'Date', '2026-01-17'));
        Observer.Observe('Code', MixedCalls('Code', 'Date', '2026-01-17'));
        Observer.Observe('Text', MixedCalls('Text', 'Date', '2026-01-17'));
        Observer.Expect('Integer', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Integer Field: 1479997 ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Integer Field: 1479997..7 ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Integer Field: 7..1479997 ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Integer Field: 1479997..1479997 ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Integer Field: 1479997|1479997 ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Integer Field: 1479997|7 ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Integer Field: 7|1479997');
        Observer.Expect('Decimal', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Decimal Field: 1,479,997 ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Decimal Field: 1,479,997..7.25 ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Decimal Field: 7.25..1,479,997 ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Decimal Field: 1,479,997..1,479,997 ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Decimal Field: 1,479,997|1,479,997 ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Decimal Field: 1,479,997|7.25 ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Decimal Field: 7.25|1,479,997');
        Observer.Expect('Boolean', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Boolean Field: Yes ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Boolean Field: Yes..No ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Boolean Field: No..Yes ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Boolean Field: Yes..Yes ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Boolean Field: Yes|Yes ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Boolean Field: Yes|No ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Boolean Field: No|Yes');
        Observer.Expect('Option', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Option Field: 1479997 ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Option Field: 1479997..Active ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Option Field: Active..1479997 ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Option Field: 1479997..1479997 ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Option Field: 1479997|1479997 ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Option Field: 1479997|Active ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Option Field: Active|1479997');
        Observer.Expect('Date', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Date Field: 01/17/26 ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Date Field: 01/17/26..01/31/26 ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Date Field: 01/31/26..01/17/26 ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Date Field: 01/17/26..01/17/26 ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Date Field: 01/17/26|01/17/26 ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Date Field: 01/17/26|01/31/26 ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Date Field: 01/31/26|01/17/26');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Guid', 'every call = E: The value "01/17/26" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Guid', 'SetRange(FR); SetRange(FR, V); SetRange(T, FR); SetRange(FR, T); SetRange(FR, FR); SetFilter(One; FR); SetFilter(Range; FR, V); SetFilter(Range; T, FR); SetFilter(Range; FR, T); SetFilter(Or; FR, V); SetFilter(Or; T, FR); SetFilter(Or; FR, T) = E: Invalid Conversion. Source: NavDate, Destination: NavGuid. | Argument ~ SetRange(V, FR); SetRange(V, T); SetRange(T, V); SetFilter(Range; V, FR); SetFilter(Range; V, T); SetFilter(Range; T, V); SetFilter(Or; V, FR); SetFilter(Or; V, T); SetFilter(Or; T, V) = E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Code Field: 01/17/26 ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Code Field: 01/17/26..B ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Code Field: B..01/17/26 ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Code Field: 01/17/26..01/17/26 ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Code Field: 01/17/26|01/17/26 ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Code Field: 01/17/26|B ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Code Field: B|01/17/26');
        Observer.Expect('Text', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Text Field: 01/17/26 ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Text Field: 01/17/26..b ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Text Field: b..01/17/26 ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Text Field: 01/17/26..01/17/26 ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Text Field: 01/17/26|01/17/26 ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Text Field: 01/17/26|b ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Text Field: b|01/17/26');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_CodeA1()
    // CLAIM: Record.SetRange and Record.SetFilter on a field of each type, with the Code A1 from FieldRef.Value, in a Variant, or
    //   one of them beside a value of the field's own type: it converts for Code, Text. It raises for Integer, Decimal, Boolean,
    //   Option, Date, Guid.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('Integer', MixedCalls('Integer', 'Code', 'A1'));
        Observer.Observe('Decimal', MixedCalls('Decimal', 'Code', 'A1'));
        Observer.Observe('Boolean', MixedCalls('Boolean', 'Code', 'A1'));
        Observer.Observe('Option', MixedCalls('Option', 'Code', 'A1'));
        Observer.Observe('Date', MixedCalls('Date', 'Code', 'A1'));
        Observer.Observe('Guid', MixedCalls('Guid', 'Code', 'A1'));
        Observer.Observe('Code', MixedCalls('Code', 'Code', 'A1'));
        Observer.Observe('Text', MixedCalls('Text', 'Code', 'A1'));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'every call = E: The value "A1" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('Decimal', 'every call = E: The value "A1" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('Boolean', 'every call = E: The value "A1" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'every call = E: The value "A1" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'every call = E: The format of the Date ''A1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Guid', 'SetRange(FR); SetRange(FR, V); SetRange(T, FR); SetRange(FR, T); SetRange(FR, FR); SetFilter(One; FR); SetFilter(Range; FR, V); SetFilter(Range; T, FR); SetFilter(Range; FR, T); SetFilter(Or; FR, V); SetFilter(Or; T, FR); SetFilter(Or; FR, T) = E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ SetRange(V, FR); SetRange(V, T); SetRange(T, V); SetFilter(Range; V, FR); SetFilter(Range; V, T); SetFilter(Range; T, V); SetFilter(Or; V, FR); SetFilter(Or; V, T); SetFilter(Or; T, V) = E: The value "A1" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'every call = E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('Decimal', 'every call = E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('Boolean', 'every call = E: The type NavBoolean is unknown. | NotSupportedType');
        Observer.Expect('Option', 'every call = E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Date', 'every call = E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'SetRange(FR); SetRange(FR, V); SetRange(T, FR); SetRange(FR, T); SetRange(FR, FR); SetFilter(One; FR); SetFilter(Range; FR, V); SetFilter(Range; T, FR); SetFilter(Range; FR, T); SetFilter(Or; FR, V); SetFilter(Or; T, FR); SetFilter(Or; FR, T) = E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ SetRange(V, FR); SetRange(V, T); SetRange(T, V); SetFilter(Range; V, FR); SetFilter(Range; V, T); SetFilter(Range; T, V); SetFilter(Or; V, FR); SetFilter(Or; V, T); SetFilter(Or; T, V) = E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Code Field: A1 ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Code Field: A1..B ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Code Field: B..A1 ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Code Field: A1..A1 ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Code Field: A1|A1 ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Code Field: A1|B ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Code Field: B|A1');
        Observer.Expect('Text', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Text Field: A1 ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Text Field: A1..b ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Text Field: b..A1 ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Text Field: A1..A1 ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Text Field: A1|A1 ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Text Field: A1|b ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Text Field: b|A1');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_Guid()
    // CLAIM: Record.SetRange and Record.SetFilter on a field of each type, with the Guid {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}
    //   from FieldRef.Value, in a Variant, or one of them beside a value of the field's own type: it converts for Guid, Text. It
    //   raises for Integer, Decimal, Boolean, Option, Date, Code.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('Integer', MixedCalls('Integer', 'Guid', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Observer.Observe('Decimal', MixedCalls('Decimal', 'Guid', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Observer.Observe('Boolean', MixedCalls('Boolean', 'Guid', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Observer.Observe('Option', MixedCalls('Option', 'Guid', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Observer.Observe('Date', MixedCalls('Date', 'Guid', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Observer.Observe('Guid', MixedCalls('Guid', 'Guid', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Observer.Observe('Code', MixedCalls('Code', 'Guid', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
        Observer.Observe('Text', MixedCalls('Text', 'Guid', '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'every call = E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type Integer. | Evaluate:Conversion');
        Observer.Expect('Decimal', 'every call = E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type Decimal. | Evaluate:Conversion');
        Observer.Expect('Boolean', 'every call = E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type Boolean. | Evaluate:Conversion');
        Observer.Expect('Option', 'every call = E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type Option. | Evaluate:Conversion');
        Observer.Expect('Date', 'every call = E: The format of the Date ''{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else
        Observer.Expect('Integer', 'every call = E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.Int32. | Conversion');
        Observer.Expect('Decimal', 'every call = E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.Int32. | Conversion');
        Observer.Expect('Boolean', 'every call = E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.Int32. | Conversion');
        Observer.Expect('Option', 'every call = E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.Int32. | Conversion');
        Observer.Expect('Date', 'every call = E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.DateTime. | Conversion');
#endif
        Observer.Expect('Guid', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Guid Field: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Guid Field: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}..{77777777-7777-7777-7777-777777777777} ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Guid Field: {77777777-7777-7777-7777-777777777777}..{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Guid Field: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}..{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Guid Field: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Guid Field: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}|{77777777-7777-7777-7777-777777777777} ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Guid Field: {77777777-7777-7777-7777-777777777777}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Code', 'every call = E: The length of the string is 38, but it must be less than or equal to 20 characters. Value: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} | StringLengthExceeded');
        Observer.Expect('Text', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Text Field: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Text Field: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}..b ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Text Field: b..{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Text Field: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}..{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Text Field: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Text Field: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}|b ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Text Field: b|{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Verify();
    end;

    [Test]
    procedure Mixed_BooleanTrue()
    // CLAIM: Record.SetRange and Record.SetFilter on a field of each type, with true from FieldRef.Value, in a Variant, or one of
    //   them beside a value of the field's own type: it converts for Integer, Decimal, Boolean, Option, Code, Text. It raises for
    //   Date, Guid.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('Integer', MixedCalls('Integer', 'Boolean', 'true'));
        Observer.Observe('Decimal', MixedCalls('Decimal', 'Boolean', 'true'));
        Observer.Observe('Boolean', MixedCalls('Boolean', 'Boolean', 'true'));
        Observer.Observe('Option', MixedCalls('Option', 'Boolean', 'true'));
        Observer.Observe('Date', MixedCalls('Date', 'Boolean', 'true'));
        Observer.Observe('Guid', MixedCalls('Guid', 'Boolean', 'true'));
        Observer.Observe('Code', MixedCalls('Code', 'Boolean', 'true'));
        Observer.Observe('Text', MixedCalls('Text', 'Boolean', 'true'));
        Observer.Expect('Integer', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Integer Field: 1 ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Integer Field: 1..7 ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Integer Field: 7..1 ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Integer Field: 1..1 ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Integer Field: 1|1 ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Integer Field: 1|7 ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Integer Field: 7|1');
        Observer.Expect('Decimal', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Decimal Field: 1 ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Decimal Field: 1..7.25 ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Decimal Field: 7.25..1 ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Decimal Field: 1..1 ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Decimal Field: 1|1 ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Decimal Field: 1|7.25 ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Decimal Field: 7.25|1');
        Observer.Expect('Boolean', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Boolean Field: Yes ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Boolean Field: Yes..No ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Boolean Field: No..Yes ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Boolean Field: Yes..Yes ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Boolean Field: Yes|Yes ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Boolean Field: Yes|No ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Boolean Field: No|Yes');
        Observer.Expect('Option', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Option Field: Draft ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Option Field: Draft..Active ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Option Field: Active..Draft ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Option Field: Draft..Draft ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Option Field: Draft|Draft ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Option Field: Draft|Active ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Option Field: Active|Draft');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'every call = E: The format of the Date ''Yes'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Guid', 'every call = E: The value "Yes" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'every call = E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBoolean to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'SetRange(FR); SetRange(FR, V); SetRange(T, FR); SetRange(FR, T); SetRange(FR, FR); SetFilter(One; FR); SetFilter(Range; FR, V); SetFilter(Range; T, FR); SetFilter(Range; FR, T); SetFilter(Or; FR, V); SetFilter(Or; T, FR); SetFilter(Or; FR, T) = E: Invalid Conversion. Source: NavBoolean, Destination: NavGuid. | Argument ~ SetRange(V, FR); SetRange(V, T); SetRange(T, V); SetFilter(Range; V, FR); SetFilter(Range; V, T); SetFilter(Range; T, V); SetFilter(Or; V, FR); SetFilter(Or; V, T); SetFilter(Or; T, V) = E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Code Field: YES ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Code Field: YES..B ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Code Field: B..YES ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Code Field: YES..YES ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Code Field: YES|YES ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Code Field: YES|B ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Code Field: B|YES');
        Observer.Expect('Text', 'SetRange(FR); SetRange(FR, V); SetRange(V, FR); SetRange(FR, FR); SetFilter(One; FR) = ok: Text Field: Yes ~ SetRange(V, T); SetRange(FR, T); SetFilter(Range; V, T); SetFilter(Range; FR, T) = ok: Text Field: Yes..b ~ SetRange(T, V); SetRange(T, FR); SetFilter(Range; T, V); SetFilter(Range; T, FR) = ok: Text Field: b..Yes ~ SetFilter(Range; FR, V); SetFilter(Range; V, FR) = ok: Text Field: Yes..Yes ~ SetFilter(Or; FR, V); SetFilter(Or; V, FR) = ok: Text Field: Yes|Yes ~ SetFilter(Or; V, T); SetFilter(Or; FR, T) = ok: Text Field: Yes|b ~ SetFilter(Or; T, V); SetFilter(Or; T, FR) = ok: Text Field: b|Yes');
        Observer.Verify();
    end;

    // The source value L stands in the field Source of another record; every call runs on a new record.
    local procedure MixedCalls(Target: Text; Source: Text; L: Text) Result: Text
    var
        Row: Record "ALT Universal";
        Rec: RecordRef;
        FR: FieldRef;
        V: Variant;
        Names: array[21] of Text;
        Outcomes: array[21] of Text;
        All: Text;
        I: Integer;
        J: Integer;
    begin
        Rec.Open(Database::"ALT Universal");
        FR := Rec.Field(Cells.FieldNo(Source));
        SetSource(FR, Source, L);
        V := FR.Value();
        for I := 1 to ArrayLen(Names) do begin
            Clear(Row);
            ClearLastError();
            if TryMixed(Row, Target, I, FR, V) then
                Outcomes[I] := 'ok: ' + Row.GetFilters()
            else
                Outcomes[I] := 'E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode();
            Names[I] := CallName(I);
            if I > 1 then
                All += '; ';
            All += Names[I];
        end;
        for I := 1 to ArrayLen(Names) do
            if Names[I] <> '' then begin
                for J := I + 1 to ArrayLen(Names) do
                    if (Names[J] <> '') and (Outcomes[J] = Outcomes[I]) then begin
                        Names[I] += '; ' + Names[J];
                        Names[J] := '';
                    end;
                if Result <> '' then
                    Result += ' ~ ';
                if Result + Names[I] = All then
                    exit('every call = ' + Outcomes[I]);
                Result += Names[I] + ' = ' + Outcomes[I];
            end;
    end;

    local procedure SetSource(var FR: FieldRef; Source: Text; L: Text)
    var
        N: Integer;
        D: Decimal;
        Day: Date;
        G: Guid;
    begin
        case Source of
            'Integer':
                begin
                    Evaluate(N, L, 9);
                    FR.Value := N;
                end;
            'Decimal':
                begin
                    Evaluate(D, L, 9);
                    FR.Value := D;
                end;
            'Date':
                begin
                    Evaluate(Day, L, 9);
                    FR.Value := Day;
                end;
            'Guid':
                begin
                    Evaluate(G, L);
                    FR.Value := G;
                end;
            'Boolean':
                FR.Value := true;
            else
                FR.Value := L;
        end;
    end;

    local procedure CallName(I: Integer): Text
    begin
        case I of
            1:
                exit('SetRange(FR)');
            2:
                exit('SetRange(FR, V)');
            3:
                exit('SetRange(V, FR)');
            4:
                exit('SetRange(V, T)');
            5:
                exit('SetRange(T, V)');
            6:
                exit('SetRange(T, FR)');
            7:
                exit('SetRange(FR, T)');
            8:
                exit('SetRange(FR, FR)');
            9:
                exit('SetFilter(One; FR)');
            10:
                exit('SetFilter(Range; FR, V)');
            11:
                exit('SetFilter(Range; V, FR)');
            12:
                exit('SetFilter(Range; V, T)');
            13:
                exit('SetFilter(Range; T, V)');
            14:
                exit('SetFilter(Range; T, FR)');
            15:
                exit('SetFilter(Range; FR, T)');
            16:
                exit('SetFilter(Or; FR, V)');
            17:
                exit('SetFilter(Or; V, FR)');
            18:
                exit('SetFilter(Or; V, T)');
            19:
                exit('SetFilter(Or; T, V)');
            20:
                exit('SetFilter(Or; T, FR)');
            21:
                exit('SetFilter(Or; FR, T)');
        end;
    end;

    [TryFunction]
    local procedure TryMixed(var Row: Record "ALT Universal"; Target: Text; I: Integer; var FR: FieldRef; V: Variant)
    begin
        case Target of
            'Integer':
                MixedInteger(Row, I, FR, V);
            'Decimal':
                MixedDecimal(Row, I, FR, V);
            'Boolean':
                MixedBoolean(Row, I, FR, V);
            'Option':
                MixedOption(Row, I, FR, V);
            'Date':
                MixedDate(Row, I, FR, V);
            'Guid':
                MixedGuid(Row, I, FR, V);
            'Code':
                MixedCode(Row, I, FR, V);
            'Text':
                MixedText(Row, I, FR, V);
        end;
    end;

    local procedure MixedInteger(var Row: Record "ALT Universal"; I: Integer; var FR: FieldRef; V: Variant)
    begin
        case I of
            1:
                Row.SetRange("Integer Field", FR.Value());
            2:
                Row.SetRange("Integer Field", FR.Value(), V);
            3:
                Row.SetRange("Integer Field", V, FR.Value());
            4:
                Row.SetRange("Integer Field", V, 7);
            5:
                Row.SetRange("Integer Field", 7, V);
            6:
                Row.SetRange("Integer Field", 7, FR.Value());
            7:
                Row.SetRange("Integer Field", FR.Value(), 7);
            8:
                Row.SetRange("Integer Field", FR.Value(), FR.Value());
            9:
                Row.SetFilter("Integer Field", '%1', FR.Value());
            10:
                Row.SetFilter("Integer Field", '%1..%2', FR.Value(), V);
            11:
                Row.SetFilter("Integer Field", '%1..%2', V, FR.Value());
            12:
                Row.SetFilter("Integer Field", '%1..%2', V, 7);
            13:
                Row.SetFilter("Integer Field", '%1..%2', 7, V);
            14:
                Row.SetFilter("Integer Field", '%1..%2', 7, FR.Value());
            15:
                Row.SetFilter("Integer Field", '%1..%2', FR.Value(), 7);
            16:
                Row.SetFilter("Integer Field", '%1|%2', FR.Value(), V);
            17:
                Row.SetFilter("Integer Field", '%1|%2', V, FR.Value());
            18:
                Row.SetFilter("Integer Field", '%1|%2', V, 7);
            19:
                Row.SetFilter("Integer Field", '%1|%2', 7, V);
            20:
                Row.SetFilter("Integer Field", '%1|%2', 7, FR.Value());
            21:
                Row.SetFilter("Integer Field", '%1|%2', FR.Value(), 7);
        end;
    end;

    local procedure MixedDecimal(var Row: Record "ALT Universal"; I: Integer; var FR: FieldRef; V: Variant)
    begin
        case I of
            1:
                Row.SetRange("Decimal Field", FR.Value());
            2:
                Row.SetRange("Decimal Field", FR.Value(), V);
            3:
                Row.SetRange("Decimal Field", V, FR.Value());
            4:
                Row.SetRange("Decimal Field", V, 7.25);
            5:
                Row.SetRange("Decimal Field", 7.25, V);
            6:
                Row.SetRange("Decimal Field", 7.25, FR.Value());
            7:
                Row.SetRange("Decimal Field", FR.Value(), 7.25);
            8:
                Row.SetRange("Decimal Field", FR.Value(), FR.Value());
            9:
                Row.SetFilter("Decimal Field", '%1', FR.Value());
            10:
                Row.SetFilter("Decimal Field", '%1..%2', FR.Value(), V);
            11:
                Row.SetFilter("Decimal Field", '%1..%2', V, FR.Value());
            12:
                Row.SetFilter("Decimal Field", '%1..%2', V, 7.25);
            13:
                Row.SetFilter("Decimal Field", '%1..%2', 7.25, V);
            14:
                Row.SetFilter("Decimal Field", '%1..%2', 7.25, FR.Value());
            15:
                Row.SetFilter("Decimal Field", '%1..%2', FR.Value(), 7.25);
            16:
                Row.SetFilter("Decimal Field", '%1|%2', FR.Value(), V);
            17:
                Row.SetFilter("Decimal Field", '%1|%2', V, FR.Value());
            18:
                Row.SetFilter("Decimal Field", '%1|%2', V, 7.25);
            19:
                Row.SetFilter("Decimal Field", '%1|%2', 7.25, V);
            20:
                Row.SetFilter("Decimal Field", '%1|%2', 7.25, FR.Value());
            21:
                Row.SetFilter("Decimal Field", '%1|%2', FR.Value(), 7.25);
        end;
    end;

    local procedure MixedBoolean(var Row: Record "ALT Universal"; I: Integer; var FR: FieldRef; V: Variant)
    begin
        case I of
            1:
                Row.SetRange("Boolean Field", FR.Value());
            2:
                Row.SetRange("Boolean Field", FR.Value(), V);
            3:
                Row.SetRange("Boolean Field", V, FR.Value());
            4:
                Row.SetRange("Boolean Field", V, false);
            5:
                Row.SetRange("Boolean Field", false, V);
            6:
                Row.SetRange("Boolean Field", false, FR.Value());
            7:
                Row.SetRange("Boolean Field", FR.Value(), false);
            8:
                Row.SetRange("Boolean Field", FR.Value(), FR.Value());
            9:
                Row.SetFilter("Boolean Field", '%1', FR.Value());
            10:
                Row.SetFilter("Boolean Field", '%1..%2', FR.Value(), V);
            11:
                Row.SetFilter("Boolean Field", '%1..%2', V, FR.Value());
            12:
                Row.SetFilter("Boolean Field", '%1..%2', V, false);
            13:
                Row.SetFilter("Boolean Field", '%1..%2', false, V);
            14:
                Row.SetFilter("Boolean Field", '%1..%2', false, FR.Value());
            15:
                Row.SetFilter("Boolean Field", '%1..%2', FR.Value(), false);
            16:
                Row.SetFilter("Boolean Field", '%1|%2', FR.Value(), V);
            17:
                Row.SetFilter("Boolean Field", '%1|%2', V, FR.Value());
            18:
                Row.SetFilter("Boolean Field", '%1|%2', V, false);
            19:
                Row.SetFilter("Boolean Field", '%1|%2', false, V);
            20:
                Row.SetFilter("Boolean Field", '%1|%2', false, FR.Value());
            21:
                Row.SetFilter("Boolean Field", '%1|%2', FR.Value(), false);
        end;
    end;

    local procedure MixedOption(var Row: Record "ALT Universal"; I: Integer; var FR: FieldRef; V: Variant)
    begin
        case I of
            1:
                Row.SetRange("Option Field", FR.Value());
            2:
                Row.SetRange("Option Field", FR.Value(), V);
            3:
                Row.SetRange("Option Field", V, FR.Value());
            4:
                Row.SetRange("Option Field", V, Row."Option Field"::Active);
            5:
                Row.SetRange("Option Field", Row."Option Field"::Active, V);
            6:
                Row.SetRange("Option Field", Row."Option Field"::Active, FR.Value());
            7:
                Row.SetRange("Option Field", FR.Value(), Row."Option Field"::Active);
            8:
                Row.SetRange("Option Field", FR.Value(), FR.Value());
            9:
                Row.SetFilter("Option Field", '%1', FR.Value());
            10:
                Row.SetFilter("Option Field", '%1..%2', FR.Value(), V);
            11:
                Row.SetFilter("Option Field", '%1..%2', V, FR.Value());
            12:
                Row.SetFilter("Option Field", '%1..%2', V, Row."Option Field"::Active);
            13:
                Row.SetFilter("Option Field", '%1..%2', Row."Option Field"::Active, V);
            14:
                Row.SetFilter("Option Field", '%1..%2', Row."Option Field"::Active, FR.Value());
            15:
                Row.SetFilter("Option Field", '%1..%2', FR.Value(), Row."Option Field"::Active);
            16:
                Row.SetFilter("Option Field", '%1|%2', FR.Value(), V);
            17:
                Row.SetFilter("Option Field", '%1|%2', V, FR.Value());
            18:
                Row.SetFilter("Option Field", '%1|%2', V, Row."Option Field"::Active);
            19:
                Row.SetFilter("Option Field", '%1|%2', Row."Option Field"::Active, V);
            20:
                Row.SetFilter("Option Field", '%1|%2', Row."Option Field"::Active, FR.Value());
            21:
                Row.SetFilter("Option Field", '%1|%2', FR.Value(), Row."Option Field"::Active);
        end;
    end;

    local procedure MixedDate(var Row: Record "ALT Universal"; I: Integer; var FR: FieldRef; V: Variant)
    begin
        case I of
            1:
                Row.SetRange("Date Field", FR.Value());
            2:
                Row.SetRange("Date Field", FR.Value(), V);
            3:
                Row.SetRange("Date Field", V, FR.Value());
            4:
                Row.SetRange("Date Field", V, 20260131D);
            5:
                Row.SetRange("Date Field", 20260131D, V);
            6:
                Row.SetRange("Date Field", 20260131D, FR.Value());
            7:
                Row.SetRange("Date Field", FR.Value(), 20260131D);
            8:
                Row.SetRange("Date Field", FR.Value(), FR.Value());
            9:
                Row.SetFilter("Date Field", '%1', FR.Value());
            10:
                Row.SetFilter("Date Field", '%1..%2', FR.Value(), V);
            11:
                Row.SetFilter("Date Field", '%1..%2', V, FR.Value());
            12:
                Row.SetFilter("Date Field", '%1..%2', V, 20260131D);
            13:
                Row.SetFilter("Date Field", '%1..%2', 20260131D, V);
            14:
                Row.SetFilter("Date Field", '%1..%2', 20260131D, FR.Value());
            15:
                Row.SetFilter("Date Field", '%1..%2', FR.Value(), 20260131D);
            16:
                Row.SetFilter("Date Field", '%1|%2', FR.Value(), V);
            17:
                Row.SetFilter("Date Field", '%1|%2', V, FR.Value());
            18:
                Row.SetFilter("Date Field", '%1|%2', V, 20260131D);
            19:
                Row.SetFilter("Date Field", '%1|%2', 20260131D, V);
            20:
                Row.SetFilter("Date Field", '%1|%2', 20260131D, FR.Value());
            21:
                Row.SetFilter("Date Field", '%1|%2', FR.Value(), 20260131D);
        end;
    end;

    local procedure MixedGuid(var Row: Record "ALT Universal"; I: Integer; var FR: FieldRef; V: Variant)
    var
        G: Guid;
    begin
        G := '{77777777-7777-7777-7777-777777777777}';
        case I of
            1:
                Row.SetRange("Guid Field", FR.Value());
            2:
                Row.SetRange("Guid Field", FR.Value(), V);
            3:
                Row.SetRange("Guid Field", V, FR.Value());
            4:
                Row.SetRange("Guid Field", V, G);
            5:
                Row.SetRange("Guid Field", G, V);
            6:
                Row.SetRange("Guid Field", G, FR.Value());
            7:
                Row.SetRange("Guid Field", FR.Value(), G);
            8:
                Row.SetRange("Guid Field", FR.Value(), FR.Value());
            9:
                Row.SetFilter("Guid Field", '%1', FR.Value());
            10:
                Row.SetFilter("Guid Field", '%1..%2', FR.Value(), V);
            11:
                Row.SetFilter("Guid Field", '%1..%2', V, FR.Value());
            12:
                Row.SetFilter("Guid Field", '%1..%2', V, G);
            13:
                Row.SetFilter("Guid Field", '%1..%2', G, V);
            14:
                Row.SetFilter("Guid Field", '%1..%2', G, FR.Value());
            15:
                Row.SetFilter("Guid Field", '%1..%2', FR.Value(), G);
            16:
                Row.SetFilter("Guid Field", '%1|%2', FR.Value(), V);
            17:
                Row.SetFilter("Guid Field", '%1|%2', V, FR.Value());
            18:
                Row.SetFilter("Guid Field", '%1|%2', V, G);
            19:
                Row.SetFilter("Guid Field", '%1|%2', G, V);
            20:
                Row.SetFilter("Guid Field", '%1|%2', G, FR.Value());
            21:
                Row.SetFilter("Guid Field", '%1|%2', FR.Value(), G);
        end;
    end;

    local procedure MixedCode(var Row: Record "ALT Universal"; I: Integer; var FR: FieldRef; V: Variant)
    begin
        case I of
            1:
                Row.SetRange("Code Field", FR.Value());
            2:
                Row.SetRange("Code Field", FR.Value(), V);
            3:
                Row.SetRange("Code Field", V, FR.Value());
            4:
                Row.SetRange("Code Field", V, 'B');
            5:
                Row.SetRange("Code Field", 'B', V);
            6:
                Row.SetRange("Code Field", 'B', FR.Value());
            7:
                Row.SetRange("Code Field", FR.Value(), 'B');
            8:
                Row.SetRange("Code Field", FR.Value(), FR.Value());
            9:
                Row.SetFilter("Code Field", '%1', FR.Value());
            10:
                Row.SetFilter("Code Field", '%1..%2', FR.Value(), V);
            11:
                Row.SetFilter("Code Field", '%1..%2', V, FR.Value());
            12:
                Row.SetFilter("Code Field", '%1..%2', V, 'B');
            13:
                Row.SetFilter("Code Field", '%1..%2', 'B', V);
            14:
                Row.SetFilter("Code Field", '%1..%2', 'B', FR.Value());
            15:
                Row.SetFilter("Code Field", '%1..%2', FR.Value(), 'B');
            16:
                Row.SetFilter("Code Field", '%1|%2', FR.Value(), V);
            17:
                Row.SetFilter("Code Field", '%1|%2', V, FR.Value());
            18:
                Row.SetFilter("Code Field", '%1|%2', V, 'B');
            19:
                Row.SetFilter("Code Field", '%1|%2', 'B', V);
            20:
                Row.SetFilter("Code Field", '%1|%2', 'B', FR.Value());
            21:
                Row.SetFilter("Code Field", '%1|%2', FR.Value(), 'B');
        end;
    end;

    local procedure MixedText(var Row: Record "ALT Universal"; I: Integer; var FR: FieldRef; V: Variant)
    begin
        case I of
            1:
                Row.SetRange("Text Field", FR.Value());
            2:
                Row.SetRange("Text Field", FR.Value(), V);
            3:
                Row.SetRange("Text Field", V, FR.Value());
            4:
                Row.SetRange("Text Field", V, 'b');
            5:
                Row.SetRange("Text Field", 'b', V);
            6:
                Row.SetRange("Text Field", 'b', FR.Value());
            7:
                Row.SetRange("Text Field", FR.Value(), 'b');
            8:
                Row.SetRange("Text Field", FR.Value(), FR.Value());
            9:
                Row.SetFilter("Text Field", '%1', FR.Value());
            10:
                Row.SetFilter("Text Field", '%1..%2', FR.Value(), V);
            11:
                Row.SetFilter("Text Field", '%1..%2', V, FR.Value());
            12:
                Row.SetFilter("Text Field", '%1..%2', V, 'b');
            13:
                Row.SetFilter("Text Field", '%1..%2', 'b', V);
            14:
                Row.SetFilter("Text Field", '%1..%2', 'b', FR.Value());
            15:
                Row.SetFilter("Text Field", '%1..%2', FR.Value(), 'b');
            16:
                Row.SetFilter("Text Field", '%1|%2', FR.Value(), V);
            17:
                Row.SetFilter("Text Field", '%1|%2', V, FR.Value());
            18:
                Row.SetFilter("Text Field", '%1|%2', V, 'b');
            19:
                Row.SetFilter("Text Field", '%1|%2', 'b', V);
            20:
                Row.SetFilter("Text Field", '%1|%2', 'b', FR.Value());
            21:
                Row.SetFilter("Text Field", '%1|%2', FR.Value(), 'b');
        end;
    end;
}
