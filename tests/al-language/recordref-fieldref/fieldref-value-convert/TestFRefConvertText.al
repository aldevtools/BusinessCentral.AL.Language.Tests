// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: ALT Universal (60000), ALT Status (60009), Probe Observer (69160)
// BC versions: 27.5+
// Area: Text and Code values given to a field of another type through a FieldRef: numbers with signs, separators and blanks, dates and
//   times, member names and Guid forms. The header of "REC FRef Convert Number Tests" says which fields and calls, and how to read it.
// Not covered: the text 9223372036854775808 into a Decimal field raises a range error that a TryFunction does not catch.
// Measured on BC 28.5 (build 28.5.54976.60507) and BC 27.5 (build 27.5.54899.60456); every reading is asserted verbatim.
// BC 27.5 raises other error texts for the same cells (#else branches); which cells raise an error, and every value, are the same.

// local object: helper codeunit "REC FRef Convert Cells" holds the calls all four test codeunits share.
codeunit 96107 "REC FRef Convert Text Tests"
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
    procedure TxtEmpty_IntoEveryFieldType()
    // CLAIM: the Text '' converts into Code, Text; it raises for Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum,
    //   Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "" can''t be evaluated into type BigInteger. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: The value "" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('Duration', 'E: The value "" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date '''' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
        Observer.Expect('Decimal', 'E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('Duration', 'E: The type NavDuration is unknown. | NotSupportedType');
        Observer.Expect('Boolean', 'E: The type NavBoolean is unknown. | NotSupportedType');
        Observer.Expect('Option', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Enum', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: '''' / ok: ');
        Observer.Expect('Text', 'ok: '''' / ok: ');
        Observer.Verify();
    end;

    [Test]
    procedure TxtBlank_IntoEveryFieldType()
    // CLAIM: the Text ' ' converts into Code, Text; it raises for Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum,
    //   Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := ' ';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value " " can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value " " can''t be evaluated into type BigInteger. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: The value " " can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('Duration', 'E: The value " " can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value " " can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value " " can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value " " can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date '' '' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value " " can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value " " can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value " " can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value " " can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value " " can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value " " can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
        Observer.Expect('Decimal', 'E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('Duration', 'E: The type NavDuration is unknown. | NotSupportedType');
        Observer.Expect('Boolean', 'E: The type NavBoolean is unknown. | NotSupportedType');
        Observer.Expect('Option', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Enum', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: '''' / ok: ');
        Observer.Expect('Text', 'ok: '' '' / ok:  ');
        Observer.Verify();
    end;

    [Test]
    procedure TxtXY_IntoEveryFieldType()
    // CLAIM: the Text 'XY' converts into Code, Text; it raises for Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum,
    //   Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := 'XY';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "XY" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "XY" can''t be evaluated into type BigInteger. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: The value "XY" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('Duration', 'E: The value "XY" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "XY" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "XY" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "XY" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''XY'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "XY" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "XY" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
        Observer.Expect('Decimal', 'E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('Duration', 'E: The type NavDuration is unknown. | NotSupportedType');
        Observer.Expect('Boolean', 'E: The type NavBoolean is unknown. | NotSupportedType');
        Observer.Expect('Option', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Enum', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: XY');
        Observer.Expect('Text', 'ok: XY');
        Observer.Verify();
    end;

    [Test]
    procedure TxtYes_IntoEveryFieldType()
    // CLAIM: the Text 'Yes' converts into Code, Text; it raises for Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum,
    //   Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := 'Yes';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "Yes" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "Yes" can''t be evaluated into type BigInteger. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: The value "Yes" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('Duration', 'E: The value "Yes" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "Yes" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "Yes" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "Yes" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''Yes'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "Yes" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "Yes" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "Yes" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "Yes" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "Yes" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "Yes" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
        Observer.Expect('Decimal', 'E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('Duration', 'E: The type NavDuration is unknown. | NotSupportedType');
        Observer.Expect('Boolean', 'E: The type NavBoolean is unknown. | NotSupportedType');
        Observer.Expect('Option', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Enum', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: YES');
        Observer.Expect('Text', 'ok: Yes');
        Observer.Verify();
    end;

    [Test]
    procedure TxtLowerTrue_IntoEveryFieldType()
    // CLAIM: the Text 'true' converts into Code, Text; it raises for Integer, BigInteger, Decimal, Duration, Boolean, Option,
    //   Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := 'true';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "true" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "true" can''t be evaluated into type BigInteger. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: The value "true" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('Duration', 'E: The value "true" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "true" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "true" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "true" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''true'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "true" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "true" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "true" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "true" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "true" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "true" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
        Observer.Expect('Decimal', 'E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('Duration', 'E: The type NavDuration is unknown. | NotSupportedType');
        Observer.Expect('Boolean', 'E: The type NavBoolean is unknown. | NotSupportedType');
        Observer.Expect('Option', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Enum', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: TRUE');
        Observer.Expect('Text', 'ok: true');
        Observer.Verify();
    end;

    [Test]
    procedure TxtMember_IntoEveryFieldType()
    // CLAIM: the Text 'Active' converts into Code, Text; it raises for Integer, BigInteger, Decimal, Duration, Boolean, Option,
    //   Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := 'Active';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "Active" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "Active" can''t be evaluated into type BigInteger. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: The value "Active" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('Duration', 'E: The value "Active" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "Active" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "Active" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "Active" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''Active'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "Active" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "Active" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "Active" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "Active" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "Active" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "Active" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
        Observer.Expect('Decimal', 'E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('Duration', 'E: The type NavDuration is unknown. | NotSupportedType');
        Observer.Expect('Boolean', 'E: The type NavBoolean is unknown. | NotSupportedType');
        Observer.Expect('Option', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Enum', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: ACTIVE');
        Observer.Expect('Text', 'ok: Active');
        Observer.Verify();
    end;

    [Test]
    procedure TxtDigit0_IntoEveryFieldType()
    // CLAIM: the Text '0' converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises for
    //   Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '0';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
        Observer.Expect('Integer', 'ok: 0');
        Observer.Expect('BigInteger', 'ok: 0');
        Observer.Expect('Decimal', 'ok: 0');
        Observer.Expect('Duration', 'ok: '''' / ok: P0DT0H0M0.0S');
        Observer.Expect('Boolean', 'ok: No / ok: false');
        Observer.Expect('Option', 'ok: '' '' / ok: 0');
        Observer.Expect('Enum', 'ok: '' '' / ok: 0');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''0'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "0" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "0" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "0" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "0" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "0" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "0" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 0');
        Observer.Expect('Text', 'ok: 0');
        Observer.Verify();
    end;

    [Test]
    procedure TxtDigit5_IntoEveryFieldType()
    // CLAIM: the Text '5' converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises for
    //   Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '5';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
        Observer.Expect('Integer', 'ok: 5');
        Observer.Expect('BigInteger', 'ok: 5');
        Observer.Expect('Decimal', 'ok: 5');
        Observer.Expect('Duration', 'ok: 5 milliseconds / ok: P0DT0H0M0.005S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: 5');
        Observer.Expect('Enum', 'ok: 5');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "5" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "5" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 5');
        Observer.Expect('Text', 'ok: 5');
        Observer.Verify();
    end;

    [Test]
    procedure TxtDigits123_IntoEveryFieldType()
    // CLAIM: the Text '123' converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises for
    //   Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '123';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
        Observer.Expect('Integer', 'ok: 123');
        Observer.Expect('BigInteger', 'ok: 123');
        Observer.Expect('Decimal', 'ok: 123');
        Observer.Expect('Duration', 'ok: 123 milliseconds / ok: P0DT0H0M0.123S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: 123');
        Observer.Expect('Enum', 'ok: 123');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''123'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "123" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "123" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "123" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "123" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "123" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "123" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 123');
        Observer.Expect('Text', 'ok: 123');
        Observer.Verify();
    end;

    [Test]
    procedure TxtLeadingZero_IntoEveryFieldType()
    // CLAIM: the Text '01' converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises for
    //   Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '01';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
        Observer.Expect('Integer', 'ok: 1');
        Observer.Expect('BigInteger', 'ok: 1');
        Observer.Expect('Decimal', 'ok: 1');
        Observer.Expect('Duration', 'ok: 1 millisecond / ok: P0DT0H0M0.001S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: Draft / ok: 1');
        Observer.Expect('Enum', 'ok: Draft / ok: 1');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''01'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "01" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "01" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "01" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "01" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "01" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "01" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 01');
        Observer.Expect('Text', 'ok: 01');
        Observer.Verify();
    end;

    [Test]
    procedure TxtLeadingBlank_IntoEveryFieldType()
    // CLAIM: the Text ' 1' converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises for
    //   Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := ' 1';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
        Observer.Expect('Integer', 'ok: 1');
        Observer.Expect('BigInteger', 'ok: 1');
        Observer.Expect('Decimal', 'ok: 1');
        Observer.Expect('Duration', 'ok: 1 millisecond / ok: P0DT0H0M0.001S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: Draft / ok: 1');
        Observer.Expect('Enum', 'ok: Draft / ok: 1');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date '' 1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value " 1" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value " 1" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value " 1" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value " 1" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value " 1" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value " 1" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 1');
        Observer.Expect('Text', 'ok: '' 1'' / ok:  1');
        Observer.Verify();
    end;

    [Test]
    procedure TxtTrailingBlank_IntoEveryFieldType()
    // CLAIM: the Text '1 ' converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises for
    //   Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '1 ';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
        Observer.Expect('Integer', 'ok: 1');
        Observer.Expect('BigInteger', 'ok: 1');
        Observer.Expect('Decimal', 'ok: 1');
        Observer.Expect('Duration', 'ok: 1 millisecond / ok: P0DT0H0M0.001S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: Draft / ok: 1');
        Observer.Expect('Enum', 'ok: Draft / ok: 1');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''1 '' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "1 " can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "1 " can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "1 " can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "1 " can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "1 " can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "1 " can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 1');
        Observer.Expect('Text', 'ok: ''1 '' / ok: 1 ');
        Observer.Verify();
    end;

    [Test]
    procedure TxtMinus1_IntoEveryFieldType()
    // CLAIM: the Text '-1' converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises for
    //   Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '-1';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
        Observer.Expect('Integer', 'ok: -1');
        Observer.Expect('BigInteger', 'ok: -1');
        Observer.Expect('Decimal', 'ok: -1');
        Observer.Expect('Duration', 'ok: -1 millisecond / ok: -P0DT0H0M0.001S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: -1');
        Observer.Expect('Enum', 'ok: -1');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''-1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "-1" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "-1" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "-1" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "-1" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "-1" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "-1" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: -1');
        Observer.Expect('Text', 'ok: -1');
        Observer.Verify();
    end;

    [Test]
    procedure TxtPlus1_IntoEveryFieldType()
    // CLAIM: the Text '+1' converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises for
    //   Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '+1';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
        Observer.Expect('Integer', 'ok: 1');
        Observer.Expect('BigInteger', 'ok: 1');
        Observer.Expect('Decimal', 'ok: 1');
        Observer.Expect('Duration', 'ok: 1 millisecond / ok: P0DT0H0M0.001S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: Draft / ok: 1');
        Observer.Expect('Enum', 'ok: Draft / ok: 1');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''+1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "+1" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "+1" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "+1" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "+1" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "+1" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "+1" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: +1');
        Observer.Expect('Text', 'ok: +1');
        Observer.Verify();
    end;

    [Test]
    procedure TxtMinusBlank1_IntoEveryFieldType()
    // CLAIM: the Text '- 1' converts into Code, Text; it raises for Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum,
    //   Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '- 1';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "- 1" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "- 1" can''t be evaluated into type BigInteger. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: The value "- 1" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('Duration', 'E: The value "- 1" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "- 1" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "- 1" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "- 1" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''- 1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "- 1" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "- 1" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "- 1" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "- 1" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "- 1" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "- 1" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
        Observer.Expect('Decimal', 'E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('Duration', 'E: The type NavDuration is unknown. | NotSupportedType');
        Observer.Expect('Boolean', 'E: The type NavBoolean is unknown. | NotSupportedType');
        Observer.Expect('Option', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Enum', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: - 1');
        Observer.Expect('Text', 'ok: - 1');
        Observer.Verify();
    end;

    [Test]
    procedure TxtMinus_IntoEveryFieldType()
    // CLAIM: the Text '-' converts into Code, Text; it raises for Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum,
    //   Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '-';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "-" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "-" can''t be evaluated into type BigInteger. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: The value "-" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('Duration', 'E: The value "-" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "-" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "-" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "-" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''-'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "-" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "-" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "-" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "-" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "-" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "-" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
        Observer.Expect('Decimal', 'E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('Duration', 'E: The type NavDuration is unknown. | NotSupportedType');
        Observer.Expect('Boolean', 'E: The type NavBoolean is unknown. | NotSupportedType');
        Observer.Expect('Option', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Enum', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: -');
        Observer.Expect('Text', 'ok: -');
        Observer.Verify();
    end;

    [Test]
    procedure TxtTrailingMinus_IntoEveryFieldType()
    // CLAIM: the Text '1-' converts into Decimal, Code, Text; it raises for Integer, BigInteger, Duration, Boolean, Option, Enum,
    //   Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '1-';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "1-" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "1-" can''t be evaluated into type BigInteger. | Evaluate:Format');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
#endif
        Observer.Expect('Decimal', 'ok: -1');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Duration', 'E: The value "1-" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "1-" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "1-" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "1-" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''1-'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "1-" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "1-" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "1-" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "1-" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "1-" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "1-" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Duration', 'E: The type NavDuration is unknown. | NotSupportedType');
        Observer.Expect('Boolean', 'E: The type NavBoolean is unknown. | NotSupportedType');
        Observer.Expect('Option', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Enum', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 1-');
        Observer.Expect('Text', 'ok: 1-');
        Observer.Verify();
    end;

    [Test]
    procedure TxtPoint_IntoEveryFieldType()
    // CLAIM: the Text '1.5' converts into Decimal, Code, Text; it raises for Integer, BigInteger, Duration, Boolean, Option, Enum,
    //   Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '1.5';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "1.5" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "1.5" can''t be evaluated into type BigInteger. | Evaluate:Format');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
#endif
        Observer.Expect('Decimal', 'ok: 1.5');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Duration', 'E: The value "1.5" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "1.5" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "1.5" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "1.5" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''1.5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "1.5" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "1.5" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "1.5" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "1.5" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "1.5" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "1.5" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Duration', 'E: The type NavDuration is unknown. | NotSupportedType');
        Observer.Expect('Boolean', 'E: The type NavBoolean is unknown. | NotSupportedType');
        Observer.Expect('Option', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Enum', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 1.5');
        Observer.Expect('Text', 'ok: 1.5');
        Observer.Verify();
    end;

    [Test]
    procedure TxtPointFirst_IntoEveryFieldType()
    // CLAIM: the Text '.5' converts into Decimal, Code, Text; it raises for Integer, BigInteger, Duration, Boolean, Option, Enum,
    //   Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '.5';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value ".5" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value ".5" can''t be evaluated into type BigInteger. | Evaluate:Format');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
#endif
        Observer.Expect('Decimal', 'ok: 0.5');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Duration', 'E: The value ".5" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value ".5" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value ".5" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value ".5" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''.5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value ".5" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value ".5" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value ".5" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value ".5" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value ".5" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value ".5" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Duration', 'E: The type NavDuration is unknown. | NotSupportedType');
        Observer.Expect('Boolean', 'E: The type NavBoolean is unknown. | NotSupportedType');
        Observer.Expect('Option', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Enum', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: .5');
        Observer.Expect('Text', 'ok: .5');
        Observer.Verify();
    end;

    [Test]
    procedure TxtPointLast_IntoEveryFieldType()
    // CLAIM: the Text '5.' converts into Decimal, Code, Text; it raises for Integer, BigInteger, Duration, Boolean, Option, Enum,
    //   Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '5.';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "5." can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "5." can''t be evaluated into type BigInteger. | Evaluate:Format');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
#endif
        Observer.Expect('Decimal', 'ok: 5');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Duration', 'E: The value "5." can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "5." can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "5." can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "5." can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''5.'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "5." can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "5." can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "5." can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "5." can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "5." can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "5." can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Duration', 'E: The type NavDuration is unknown. | NotSupportedType');
        Observer.Expect('Boolean', 'E: The type NavBoolean is unknown. | NotSupportedType');
        Observer.Expect('Option', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Enum', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 5.');
        Observer.Expect('Text', 'ok: 5.');
        Observer.Verify();
    end;

    [Test]
    procedure TxtGroup_IntoEveryFieldType()
    // CLAIM: the Text '1,000' converts into Decimal, Code, Text; it raises for Integer, BigInteger, Duration, Boolean, Option,
    //   Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '1,000';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "1,000" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "1,000" can''t be evaluated into type BigInteger. | Evaluate:Format');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
#endif
        Observer.Expect('Decimal', 'ok: 1,000 / ok: 1000');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Duration', 'E: The value "1,000" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "1,000" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "1,000" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "1,000" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''1,000'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "1,000" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "1,000" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "1,000" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "1,000" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "1,000" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "1,000" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Duration', 'E: The type NavDuration is unknown. | NotSupportedType');
        Observer.Expect('Boolean', 'E: The type NavBoolean is unknown. | NotSupportedType');
        Observer.Expect('Option', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Enum', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 1,000');
        Observer.Expect('Text', 'ok: 1,000');
        Observer.Verify();
    end;

    [Test]
    procedure TxtOddGroup_IntoEveryFieldType()
    // CLAIM: the Text '1,5' converts into Decimal, Code, Text; it raises for Integer, BigInteger, Duration, Boolean, Option, Enum,
    //   Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '1,5';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "1,5" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "1,5" can''t be evaluated into type BigInteger. | Evaluate:Format');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
#endif
        Observer.Expect('Decimal', 'ok: 15');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Duration', 'E: The value "1,5" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "1,5" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "1,5" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "1,5" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''1,5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "1,5" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "1,5" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "1,5" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "1,5" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "1,5" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "1,5" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Duration', 'E: The type NavDuration is unknown. | NotSupportedType');
        Observer.Expect('Boolean', 'E: The type NavBoolean is unknown. | NotSupportedType');
        Observer.Expect('Option', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Enum', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 1,5');
        Observer.Expect('Text', 'ok: 1,5');
        Observer.Verify();
    end;

    [Test]
    procedure TxtBlankGroup_IntoEveryFieldType()
    // CLAIM: the Text '1 000' converts into Code, Text; it raises for Integer, BigInteger, Decimal, Duration, Boolean, Option,
    //   Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '1 000';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "1 000" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "1 000" can''t be evaluated into type BigInteger. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: The value "1 000" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('Duration', 'E: The value "1 000" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "1 000" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "1 000" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "1 000" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''1 000'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "1 000" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "1 000" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "1 000" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "1 000" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "1 000" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "1 000" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
        Observer.Expect('Decimal', 'E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('Duration', 'E: The type NavDuration is unknown. | NotSupportedType');
        Observer.Expect('Boolean', 'E: The type NavBoolean is unknown. | NotSupportedType');
        Observer.Expect('Option', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Enum', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 1 000');
        Observer.Expect('Text', 'ok: 1 000');
        Observer.Verify();
    end;

    [Test]
    procedure TxtParentheses_IntoEveryFieldType()
    // CLAIM: the Text '(1)' converts into Code, Text; it raises for Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum,
    //   Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '(1)';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "(1)" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "(1)" can''t be evaluated into type BigInteger. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: The value "(1)" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('Duration', 'E: The value "(1)" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "(1)" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "(1)" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "(1)" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''(1)'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "(1)" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "(1)" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "(1)" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "(1)" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "(1)" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "(1)" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
        Observer.Expect('Decimal', 'E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('Duration', 'E: The type NavDuration is unknown. | NotSupportedType');
        Observer.Expect('Boolean', 'E: The type NavBoolean is unknown. | NotSupportedType');
        Observer.Expect('Option', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Enum', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: ''(1)'' / ok: (1)');
        Observer.Expect('Text', 'ok: ''(1)'' / ok: (1)');
        Observer.Verify();
    end;

    [Test]
    procedure TxtExponent_IntoEveryFieldType()
    // CLAIM: the Text '1e3' converts into Code, Text; it raises for Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum,
    //   Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '1e3';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "1e3" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "1e3" can''t be evaluated into type BigInteger. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: The value "1e3" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('Duration', 'E: The value "1e3" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "1e3" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "1e3" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "1e3" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''1e3'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "1e3" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "1e3" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "1e3" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "1e3" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "1e3" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "1e3" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
        Observer.Expect('Decimal', 'E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('Duration', 'E: The type NavDuration is unknown. | NotSupportedType');
        Observer.Expect('Boolean', 'E: The type NavBoolean is unknown. | NotSupportedType');
        Observer.Expect('Option', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Enum', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 1E3');
        Observer.Expect('Text', 'ok: 1e3');
        Observer.Verify();
    end;

    [Test]
    procedure TxtMaxInt_IntoEveryFieldType()
    // CLAIM: the Text '2147483647' converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it
    //   raises for Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '2147483647';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
        Observer.Expect('Integer', 'ok: 2147483647');
        Observer.Expect('BigInteger', 'ok: 2147483647');
        Observer.Expect('Decimal', 'ok: 2,147,483,647 / ok: 2147483647');
        Observer.Expect('Duration', 'ok: 24 days 20 hours 31 minutes 23 seconds 647 milliseconds / ok: P24DT20H31M23.647S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: 2147483647');
        Observer.Expect('Enum', 'ok: 2147483647');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''2147483647'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "2147483647" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "2147483647" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "2147483647" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "2147483647" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "2147483647" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "2147483647" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 2147483647');
        Observer.Expect('Text', 'ok: 2147483647');
        Observer.Verify();
    end;

    [Test]
    procedure TxtOverInt_IntoEveryFieldType()
    // CLAIM: the Text '2147483648' converts into BigInteger, Decimal, Duration, Code, Text; it raises for Integer, Boolean,
    //   Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '2147483648';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
        Observer.Expect('Integer', 'E: Value was either too large or too small for an Int32. | AL:Overflow');
        Observer.Expect('BigInteger', 'ok: 2147483648');
        Observer.Expect('Decimal', 'ok: 2,147,483,648 / ok: 2147483648');
        Observer.Expect('Duration', 'ok: 24 days 20 hours 31 minutes 23 seconds 648 milliseconds / ok: P24DT20H31M23.648S');
        Observer.Expect('Boolean', 'E: Value was either too large or too small for an Int32. | AL:Overflow');
        Observer.Expect('Option', 'E: Value was either too large or too small for an Int32. | AL:Overflow');
        Observer.Expect('Enum', 'E: Value was either too large or too small for an Int32. | AL:Overflow');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''2147483648'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "2147483648" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "2147483648" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "2147483648" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "2147483648" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "2147483648" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "2147483648" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 2147483648');
        Observer.Expect('Text', 'ok: 2147483648');
        Observer.Verify();
    end;

    [Test]
    procedure TxtOverBig_IntoEveryFieldType()
    // CLAIM: the Text '9223372036854775808' converts into Code, Text; it raises for Integer, BigInteger, Duration, Boolean,
    //   Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '9223372036854775808';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
        Observer.Expect('Integer', 'E: Value was either too large or too small for an Int32. | AL:Overflow');
        Observer.Expect('BigInteger', 'E: Value was either too large or too small for an Int64. | AL:Overflow');
        Observer.Expect('Duration', 'E: Value was either too large or too small for an Int64. | AL:Overflow');
        Observer.Expect('Boolean', 'E: Value was either too large or too small for an Int32. | AL:Overflow');
        Observer.Expect('Option', 'E: Value was either too large or too small for an Int32. | AL:Overflow');
        Observer.Expect('Enum', 'E: Value was either too large or too small for an Int32. | AL:Overflow');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''9223372036854775808'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "9223372036854775808" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "9223372036854775808" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "9223372036854775808" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "9223372036854775808" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "9223372036854775808" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "9223372036854775808" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 9223372036854775808');
        Observer.Expect('Text', 'ok: 9223372036854775808');
        Observer.Verify();
    end;

    [Test]
    procedure TxtIsoDate_IntoEveryFieldType()
    // CLAIM: the Text '2026-01-17' converts into Code, Text; it raises for Integer, BigInteger, Decimal, Duration, Boolean,
    //   Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '2026-01-17';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "2026-01-17" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "2026-01-17" can''t be evaluated into type BigInteger. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: The value "2026-01-17" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('Duration', 'E: The value "2026-01-17" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "2026-01-17" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "2026-01-17" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "2026-01-17" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''2026-01-17'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "2026-01-17" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "2026-01-17" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "2026-01-17" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "2026-01-17" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "2026-01-17" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "2026-01-17" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
        Observer.Expect('Decimal', 'E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('Duration', 'E: The type NavDuration is unknown. | NotSupportedType');
        Observer.Expect('Boolean', 'E: The type NavBoolean is unknown. | NotSupportedType');
        Observer.Expect('Option', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Enum', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 2026-01-17');
        Observer.Expect('Text', 'ok: 2026-01-17');
        Observer.Verify();
    end;

    [Test]
    procedure TxtLocalDate_IntoEveryFieldType()
    // CLAIM: the Text '01/17/26' converts into Code, Text; it raises for Integer, BigInteger, Decimal, Duration, Boolean, Option,
    //   Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '01/17/26';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "01/17/26" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "01/17/26" can''t be evaluated into type BigInteger. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: The value "01/17/26" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('Duration', 'E: The value "01/17/26" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "01/17/26" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "01/17/26" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "01/17/26" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''01/17/26'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "01/17/26" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "01/17/26" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "01/17/26" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "01/17/26" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "01/17/26" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "01/17/26" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
        Observer.Expect('Decimal', 'E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('Duration', 'E: The type NavDuration is unknown. | NotSupportedType');
        Observer.Expect('Boolean', 'E: The type NavBoolean is unknown. | NotSupportedType');
        Observer.Expect('Option', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Enum', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 01/17/26');
        Observer.Expect('Text', 'ok: 01/17/26');
        Observer.Verify();
    end;

    [Test]
    procedure TxtWorkDateLetter_IntoEveryFieldType()
    // CLAIM: the Text 'w' converts into Code, Text; it raises for Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum,
    //   Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := 'w';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "w" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "w" can''t be evaluated into type BigInteger. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: The value "w" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('Duration', 'E: The value "w" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "w" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "w" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "w" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''w'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "w" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "w" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "w" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "w" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "w" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "w" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
        Observer.Expect('Decimal', 'E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('Duration', 'E: The type NavDuration is unknown. | NotSupportedType');
        Observer.Expect('Boolean', 'E: The type NavBoolean is unknown. | NotSupportedType');
        Observer.Expect('Option', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Enum', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: W');
        Observer.Expect('Text', 'ok: w');
        Observer.Verify();
    end;

    [Test]
    procedure TxtClockTime_IntoEveryFieldType()
    // CLAIM: the Text '12:00:00' converts into Code, Text; it raises for Integer, BigInteger, Decimal, Duration, Boolean, Option,
    //   Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '12:00:00';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "12:00:00" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "12:00:00" can''t be evaluated into type BigInteger. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: The value "12:00:00" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('Duration', 'E: The value "12:00:00" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "12:00:00" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "12:00:00" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "12:00:00" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''12:00:00'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "12:00:00" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "12:00:00" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "12:00:00" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "12:00:00" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "12:00:00" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "12:00:00" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
        Observer.Expect('Decimal', 'E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('Duration', 'E: The type NavDuration is unknown. | NotSupportedType');
        Observer.Expect('Boolean', 'E: The type NavBoolean is unknown. | NotSupportedType');
        Observer.Expect('Option', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Enum', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 12:00:00');
        Observer.Expect('Text', 'ok: 12:00:00');
        Observer.Verify();
    end;

    [Test]
    procedure TxtTimeDigits_IntoEveryFieldType()
    // CLAIM: the Text '120000' converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises
    //   for Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '120000';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
        Observer.Expect('Integer', 'ok: 120000');
        Observer.Expect('BigInteger', 'ok: 120000');
        Observer.Expect('Decimal', 'ok: 120,000 / ok: 120000');
        Observer.Expect('Duration', 'ok: 2 minutes / ok: P0DT0H2M0.0S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: 120000');
        Observer.Expect('Enum', 'ok: 120000');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''120000'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "120000" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "120000" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "120000" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "120000" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "120000" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "120000" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 120000');
        Observer.Expect('Text', 'ok: 120000');
        Observer.Verify();
    end;

    [Test]
    procedure TxtIsoDateTime_IntoEveryFieldType()
    // CLAIM: the Text '2026-01-17T12:00:00Z' converts into Code, Text; it raises for Integer, BigInteger, Decimal, Duration,
    //   Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '2026-01-17T12:00:00Z';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "2026-01-17T12:00:00Z" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "2026-01-17T12:00:00Z" can''t be evaluated into type BigInteger. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: The value "2026-01-17T12:00:00Z" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('Duration', 'E: The value "2026-01-17T12:00:00Z" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "2026-01-17T12:00:00Z" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "2026-01-17T12:00:00Z" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "2026-01-17T12:00:00Z" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''2026-01-17T12:00:00Z'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "2026-01-17T12:00:00Z" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "2026-01-17T12:00:00Z" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "2026-01-17T12:00:00Z" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "2026-01-17T12:00:00Z" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "2026-01-17T12:00:00Z" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "2026-01-17T12:00:00Z" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
        Observer.Expect('Decimal', 'E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('Duration', 'E: The type NavDuration is unknown. | NotSupportedType');
        Observer.Expect('Boolean', 'E: The type NavBoolean is unknown. | NotSupportedType');
        Observer.Expect('Option', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Enum', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 2026-01-17T12:00:00Z');
        Observer.Expect('Text', 'ok: 2026-01-17T12:00:00Z');
        Observer.Verify();
    end;

    [Test]
    procedure TxtFilterSigns_IntoEveryFieldType()
    // CLAIM: the Text '1..5' converts into Code, Text; it raises for Integer, BigInteger, Decimal, Duration, Boolean, Option,
    //   Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '1..5';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "1..5" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "1..5" can''t be evaluated into type BigInteger. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: The value "1..5" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('Duration', 'E: The value "1..5" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "1..5" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "1..5" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "1..5" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''1..5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "1..5" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "1..5" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "1..5" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "1..5" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "1..5" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "1..5" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
        Observer.Expect('Decimal', 'E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('Duration', 'E: The type NavDuration is unknown. | NotSupportedType');
        Observer.Expect('Boolean', 'E: The type NavBoolean is unknown. | NotSupportedType');
        Observer.Expect('Option', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Enum', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: ''1..5'' / ok: 1..5');
        Observer.Expect('Text', 'ok: ''1..5'' / ok: 1..5');
        Observer.Verify();
    end;

    [Test]
    procedure TxtGuid_IntoEveryFieldType()
    // CLAIM: the Text '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}' converts into Guid, Text; it raises for Integer, BigInteger,
    //   Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Code. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type BigInteger. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('Duration', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ~ rv E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
        Observer.Expect('Decimal', 'E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('Duration', 'E: The type NavDuration is unknown. | NotSupportedType');
        Observer.Expect('Boolean', 'E: The type NavBoolean is unknown. | NotSupportedType');
        Observer.Expect('Option', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Enum', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'E: The length of the string is 38, but it must be less than or equal to 20 characters. Value: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} | StringLengthExceeded');
        Observer.Expect('Text', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Verify();
    end;

    [Test]
    procedure TxtGuidNoBraces_IntoEveryFieldType()
    // CLAIM: the Text '1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9' converts into Guid, Text; it raises for Integer, BigInteger, Decimal,
    //   Duration, Boolean, Option, Enum, Date, Time, DateTime, Code. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9" can''t be evaluated into type BigInteger. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: The value "1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('Duration', 'E: The value "1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ~ rv E: The value "1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
        Observer.Expect('Decimal', 'E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('Duration', 'E: The type NavDuration is unknown. | NotSupportedType');
        Observer.Expect('Boolean', 'E: The type NavBoolean is unknown. | NotSupportedType');
        Observer.Expect('Option', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Enum', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'E: The length of the string is 36, but it must be less than or equal to 20 characters. Value: 1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9 | StringLengthExceeded');
        Observer.Expect('Text', 'ok: 1f2e3d4c-5b6a-4978-8695-a4b3c2d1e0f9');
        Observer.Verify();
    end;

    [Test]
    procedure TxtGuid32_IntoEveryFieldType()
    // CLAIM: the Text '1F2E3D4C5B6A49788695A4B3C2D1E0F9' converts into Guid, Text; it raises for Integer, BigInteger, Decimal,
    //   Duration, Boolean, Option, Enum, Date, Time, DateTime, Code. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        Observer.Observe('Integer', Cells.Txt('Integer', X));
        Observer.Observe('BigInteger', Cells.Txt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Txt('Decimal', X));
        Observer.Observe('Duration', Cells.Txt('Duration', X));
        Observer.Observe('Boolean', Cells.Txt('Boolean', X));
        Observer.Observe('Option', Cells.Txt('Option', X));
        Observer.Observe('Enum', Cells.Txt('Enum', X));
        Observer.Observe('Date', Cells.Txt('Date', X));
        Observer.Observe('Time', Cells.Txt('Time', X));
        Observer.Observe('DateTime', Cells.Txt('DateTime', X));
        Observer.Observe('Guid', Cells.Txt('Guid', X));
        Observer.Observe('Code', Cells.Txt('Code', X));
        Observer.Observe('Text', Cells.Txt('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type BigInteger. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('Duration', 'E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''1F2E3D4C5B6A49788695A4B3C2D1E0F9'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ~ rv E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
        Observer.Expect('Decimal', 'E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('Duration', 'E: The type NavDuration is unknown. | NotSupportedType');
        Observer.Expect('Boolean', 'E: The type NavBoolean is unknown. | NotSupportedType');
        Observer.Expect('Option', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Enum', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'E: The length of the string is 32, but it must be less than or equal to 20 characters. Value: 1F2E3D4C5B6A49788695A4B3C2D1E0F9 | StringLengthExceeded');
        Observer.Expect('Text', 'ok: 1F2E3D4C5B6A49788695A4B3C2D1E0F9');
        Observer.Verify();
    end;

    [Test]
    procedure CodEmpty_IntoEveryFieldType()
    // CLAIM: the Code '' converts into Code, Text; it raises for Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum,
    //   Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Code[50];
    begin
        Initialize();
        X := '';
        Observer.Observe('Integer', Cells.Cod('Integer', X));
        Observer.Observe('BigInteger', Cells.Cod('BigInteger', X));
        Observer.Observe('Decimal', Cells.Cod('Decimal', X));
        Observer.Observe('Duration', Cells.Cod('Duration', X));
        Observer.Observe('Boolean', Cells.Cod('Boolean', X));
        Observer.Observe('Option', Cells.Cod('Option', X));
        Observer.Observe('Enum', Cells.Cod('Enum', X));
        Observer.Observe('Date', Cells.Cod('Date', X));
        Observer.Observe('Time', Cells.Cod('Time', X));
        Observer.Observe('DateTime', Cells.Cod('DateTime', X));
        Observer.Observe('Guid', Cells.Cod('Guid', X));
        Observer.Observe('Code', Cells.Cod('Code', X));
        Observer.Observe('Text', Cells.Cod('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "" can''t be evaluated into type BigInteger. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: The value "" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('Duration', 'E: The value "" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date '''' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
        Observer.Expect('Decimal', 'E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('Duration', 'E: The type NavDuration is unknown. | NotSupportedType');
        Observer.Expect('Boolean', 'E: The type NavBoolean is unknown. | NotSupportedType');
        Observer.Expect('Option', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Enum', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: '''' / ok: ');
        Observer.Expect('Text', 'ok: '''' / ok: ');
        Observer.Verify();
    end;

    [Test]
    procedure CodABC_IntoEveryFieldType()
    // CLAIM: the Code 'ABC' converts into Code, Text; it raises for Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum,
    //   Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Code[50];
    begin
        Initialize();
        X := 'ABC';
        Observer.Observe('Integer', Cells.Cod('Integer', X));
        Observer.Observe('BigInteger', Cells.Cod('BigInteger', X));
        Observer.Observe('Decimal', Cells.Cod('Decimal', X));
        Observer.Observe('Duration', Cells.Cod('Duration', X));
        Observer.Observe('Boolean', Cells.Cod('Boolean', X));
        Observer.Observe('Option', Cells.Cod('Option', X));
        Observer.Observe('Enum', Cells.Cod('Enum', X));
        Observer.Observe('Date', Cells.Cod('Date', X));
        Observer.Observe('Time', Cells.Cod('Time', X));
        Observer.Observe('DateTime', Cells.Cod('DateTime', X));
        Observer.Observe('Guid', Cells.Cod('Guid', X));
        Observer.Observe('Code', Cells.Cod('Code', X));
        Observer.Observe('Text', Cells.Cod('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "ABC" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "ABC" can''t be evaluated into type BigInteger. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: The value "ABC" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('Duration', 'E: The value "ABC" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "ABC" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "ABC" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "ABC" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''ABC'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "ABC" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "ABC" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "ABC" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "ABC" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "ABC" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "ABC" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
        Observer.Expect('Decimal', 'E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('Duration', 'E: The type NavDuration is unknown. | NotSupportedType');
        Observer.Expect('Boolean', 'E: The type NavBoolean is unknown. | NotSupportedType');
        Observer.Expect('Option', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Enum', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: ABC');
        Observer.Expect('Text', 'ok: ABC');
        Observer.Verify();
    end;

    [Test]
    procedure CodDigits123_IntoEveryFieldType()
    // CLAIM: the Code '123' converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises for
    //   Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Code[50];
    begin
        Initialize();
        X := '123';
        Observer.Observe('Integer', Cells.Cod('Integer', X));
        Observer.Observe('BigInteger', Cells.Cod('BigInteger', X));
        Observer.Observe('Decimal', Cells.Cod('Decimal', X));
        Observer.Observe('Duration', Cells.Cod('Duration', X));
        Observer.Observe('Boolean', Cells.Cod('Boolean', X));
        Observer.Observe('Option', Cells.Cod('Option', X));
        Observer.Observe('Enum', Cells.Cod('Enum', X));
        Observer.Observe('Date', Cells.Cod('Date', X));
        Observer.Observe('Time', Cells.Cod('Time', X));
        Observer.Observe('DateTime', Cells.Cod('DateTime', X));
        Observer.Observe('Guid', Cells.Cod('Guid', X));
        Observer.Observe('Code', Cells.Cod('Code', X));
        Observer.Observe('Text', Cells.Cod('Text', X));
        Observer.Expect('Integer', 'ok: 123');
        Observer.Expect('BigInteger', 'ok: 123');
        Observer.Expect('Decimal', 'ok: 123');
        Observer.Expect('Duration', 'ok: 123 milliseconds / ok: P0DT0H0M0.123S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: 123');
        Observer.Expect('Enum', 'ok: 123');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''123'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "123" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "123" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "123" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "123" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "123" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "123" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 123');
        Observer.Expect('Text', 'ok: 123');
        Observer.Verify();
    end;

    [Test]
    procedure CodMinus1_IntoEveryFieldType()
    // CLAIM: the Code '-1' converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises for
    //   Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Code[50];
    begin
        Initialize();
        X := '-1';
        Observer.Observe('Integer', Cells.Cod('Integer', X));
        Observer.Observe('BigInteger', Cells.Cod('BigInteger', X));
        Observer.Observe('Decimal', Cells.Cod('Decimal', X));
        Observer.Observe('Duration', Cells.Cod('Duration', X));
        Observer.Observe('Boolean', Cells.Cod('Boolean', X));
        Observer.Observe('Option', Cells.Cod('Option', X));
        Observer.Observe('Enum', Cells.Cod('Enum', X));
        Observer.Observe('Date', Cells.Cod('Date', X));
        Observer.Observe('Time', Cells.Cod('Time', X));
        Observer.Observe('DateTime', Cells.Cod('DateTime', X));
        Observer.Observe('Guid', Cells.Cod('Guid', X));
        Observer.Observe('Code', Cells.Cod('Code', X));
        Observer.Observe('Text', Cells.Cod('Text', X));
        Observer.Expect('Integer', 'ok: -1');
        Observer.Expect('BigInteger', 'ok: -1');
        Observer.Expect('Decimal', 'ok: -1');
        Observer.Expect('Duration', 'ok: -1 millisecond / ok: -P0DT0H0M0.001S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: -1');
        Observer.Expect('Enum', 'ok: -1');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''-1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "-1" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "-1" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "-1" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "-1" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "-1" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "-1" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: -1');
        Observer.Expect('Text', 'ok: -1');
        Observer.Verify();
    end;

    [Test]
    procedure CodMixed_IntoEveryFieldType()
    // CLAIM: the Code 'A1' converts into Code, Text; it raises for Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum,
    //   Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Code[50];
    begin
        Initialize();
        X := 'A1';
        Observer.Observe('Integer', Cells.Cod('Integer', X));
        Observer.Observe('BigInteger', Cells.Cod('BigInteger', X));
        Observer.Observe('Decimal', Cells.Cod('Decimal', X));
        Observer.Observe('Duration', Cells.Cod('Duration', X));
        Observer.Observe('Boolean', Cells.Cod('Boolean', X));
        Observer.Observe('Option', Cells.Cod('Option', X));
        Observer.Observe('Enum', Cells.Cod('Enum', X));
        Observer.Observe('Date', Cells.Cod('Date', X));
        Observer.Observe('Time', Cells.Cod('Time', X));
        Observer.Observe('DateTime', Cells.Cod('DateTime', X));
        Observer.Observe('Guid', Cells.Cod('Guid', X));
        Observer.Observe('Code', Cells.Cod('Code', X));
        Observer.Observe('Text', Cells.Cod('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "A1" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "A1" can''t be evaluated into type BigInteger. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: The value "A1" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('Duration', 'E: The value "A1" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "A1" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "A1" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "A1" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''A1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "A1" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "A1" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "A1" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "A1" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "A1" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "A1" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
        Observer.Expect('Decimal', 'E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('Duration', 'E: The type NavDuration is unknown. | NotSupportedType');
        Observer.Expect('Boolean', 'E: The type NavBoolean is unknown. | NotSupportedType');
        Observer.Expect('Option', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Enum', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: A1');
        Observer.Expect('Text', 'ok: A1');
        Observer.Verify();
    end;

    [Test]
    procedure CodGuid32_IntoEveryFieldType()
    // CLAIM: the Code '1F2E3D4C5B6A49788695A4B3C2D1E0F9' converts into Guid, Text; it raises for Integer, BigInteger, Decimal,
    //   Duration, Boolean, Option, Enum, Date, Time, DateTime, Code. The calls differ for Guid, Code.
    var
        Observer: Codeunit "Probe Observer";
        X: Code[50];
    begin
        Initialize();
        X := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        Observer.Observe('Integer', Cells.Cod('Integer', X));
        Observer.Observe('BigInteger', Cells.Cod('BigInteger', X));
        Observer.Observe('Decimal', Cells.Cod('Decimal', X));
        Observer.Observe('Duration', Cells.Cod('Duration', X));
        Observer.Observe('Boolean', Cells.Cod('Boolean', X));
        Observer.Observe('Option', Cells.Cod('Option', X));
        Observer.Observe('Enum', Cells.Cod('Enum', X));
        Observer.Observe('Date', Cells.Cod('Date', X));
        Observer.Observe('Time', Cells.Cod('Time', X));
        Observer.Observe('DateTime', Cells.Cod('DateTime', X));
        Observer.Observe('Guid', Cells.Cod('Guid', X));
        Observer.Observe('Code', Cells.Cod('Code', X));
        Observer.Observe('Text', Cells.Cod('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type BigInteger. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('Duration', 'E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''1F2E3D4C5B6A49788695A4B3C2D1E0F9'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ~ rv E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
        Observer.Expect('Decimal', 'E: The type NavDecimal is unknown. | NotSupportedType');
        Observer.Expect('Duration', 'E: The type NavDuration is unknown. | NotSupportedType');
        Observer.Expect('Boolean', 'E: The type NavBoolean is unknown. | NotSupportedType');
        Observer.Expect('Option', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Enum', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'E: The length of the string is 32, but it must be less than or equal to 20 characters. Value: 1F2E3D4C5B6A49788695A4B3C2D1E0F9 | StringLengthExceeded ~ ft ok: 1F2E3D4C5B6A49788695A4B3C2D1E0F9');
        Observer.Expect('Text', 'ok: 1F2E3D4C5B6A49788695A4B3C2D1E0F9');
        Observer.Verify();
    end;
}
