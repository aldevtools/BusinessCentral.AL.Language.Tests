// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: ALT Universal (60000), ALT Status (60009), Probe Observer (69160)
// BC versions: 27.5+
// Area: Option, Enum, Char, Byte, Date, Time, DateTime and Guid values given to a field of another type through a FieldRef.
//   The header of "REC FRef Convert Number Tests" says which fields and calls, and how to read an observation.
// Measured on BC 28.5 (build 28.5.54976.60507) and BC 27.5 (build 27.5.54899.60456); every reading is asserted verbatim.
// BC 27.5 raises other error texts for the same cells (#else branches); which cells raise an error, and every value, are the same.

// local object: helper codeunit "REC FRef Convert Cells" holds the calls all four test codeunits share.
codeunit 96106 "REC FRef Convert Kind Tests"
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
    procedure OptOne_IntoEveryFieldType()
    // CLAIM: the Option One converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises
    //   for Date, Time, DateTime, Guid. The calls differ for Option, Enum.
    var
        Observer: Codeunit "Probe Observer";
        X: Option " ",One,Two;
    begin
        Initialize();
        X := X::One;
        Observer.Observe('Integer', Cells.Opt('Integer', X));
        Observer.Observe('BigInteger', Cells.Opt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Opt('Decimal', X));
        Observer.Observe('Duration', Cells.Opt('Duration', X));
        Observer.Observe('Boolean', Cells.Opt('Boolean', X));
        Observer.Observe('Option', Cells.Opt('Option', X));
        Observer.Observe('Enum', Cells.Opt('Enum', X));
        Observer.Observe('Date', Cells.Opt('Date', X));
        Observer.Observe('Time', Cells.Opt('Time', X));
        Observer.Observe('DateTime', Cells.Opt('DateTime', X));
        Observer.Observe('Guid', Cells.Opt('Guid', X));
        Observer.Observe('Code', Cells.Opt('Code', X));
        Observer.Observe('Text', Cells.Opt('Text', X));
        Observer.Expect('Integer', 'ok: 1');
        Observer.Expect('BigInteger', 'ok: 1');
        Observer.Expect('Decimal', 'ok: 1');
        Observer.Expect('Duration', 'ok: 1 millisecond / ok: P0DT0H0M0.001S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: Draft / ok: 1 ~ ft ok: One');
        Observer.Expect('Enum', 'ok: Draft / ok: 1 ~ ft ok: One');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''One'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "One" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "One" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "One" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavOption to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavOption to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavOption to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavOption, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: ONE');
        Observer.Expect('Text', 'ok: One');
        Observer.Verify();
    end;

    [Test]
    procedure OptBlank_IntoEveryFieldType()
    // CLAIM: the Option " " converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises
    //   for Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Option " ",One,Two;
    begin
        Initialize();
        X := X::" ";
        Observer.Observe('Integer', Cells.Opt('Integer', X));
        Observer.Observe('BigInteger', Cells.Opt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Opt('Decimal', X));
        Observer.Observe('Duration', Cells.Opt('Duration', X));
        Observer.Observe('Boolean', Cells.Opt('Boolean', X));
        Observer.Observe('Option', Cells.Opt('Option', X));
        Observer.Observe('Enum', Cells.Opt('Enum', X));
        Observer.Observe('Date', Cells.Opt('Date', X));
        Observer.Observe('Time', Cells.Opt('Time', X));
        Observer.Observe('DateTime', Cells.Opt('DateTime', X));
        Observer.Observe('Guid', Cells.Opt('Guid', X));
        Observer.Observe('Code', Cells.Opt('Code', X));
        Observer.Observe('Text', Cells.Opt('Text', X));
        Observer.Expect('Integer', 'ok: 0');
        Observer.Expect('BigInteger', 'ok: 0');
        Observer.Expect('Decimal', 'ok: 0');
        Observer.Expect('Duration', 'ok: '''' / ok: P0DT0H0M0.0S');
        Observer.Expect('Boolean', 'ok: No / ok: false');
        Observer.Expect('Option', 'ok: '' '' / ok: 0');
        Observer.Expect('Enum', 'ok: '' '' / ok: 0');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date '' '' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value " " can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value " " can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value " " can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavOption to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavOption to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavOption to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavOption, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: '''' / ok: ');
        Observer.Expect('Text', 'ok: '' '' / ok:  ');
        Observer.Verify();
    end;

    [Test]
    procedure OptOutOfRange_IntoEveryFieldType()
    // CLAIM: the Option 7 converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises for
    //   Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Option " ",One,Two;
    begin
        Initialize();
        X := 7;
        Observer.Observe('Integer', Cells.Opt('Integer', X));
        Observer.Observe('BigInteger', Cells.Opt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Opt('Decimal', X));
        Observer.Observe('Duration', Cells.Opt('Duration', X));
        Observer.Observe('Boolean', Cells.Opt('Boolean', X));
        Observer.Observe('Option', Cells.Opt('Option', X));
        Observer.Observe('Enum', Cells.Opt('Enum', X));
        Observer.Observe('Date', Cells.Opt('Date', X));
        Observer.Observe('Time', Cells.Opt('Time', X));
        Observer.Observe('DateTime', Cells.Opt('DateTime', X));
        Observer.Observe('Guid', Cells.Opt('Guid', X));
        Observer.Observe('Code', Cells.Opt('Code', X));
        Observer.Observe('Text', Cells.Opt('Text', X));
        Observer.Expect('Integer', 'ok: 7');
        Observer.Expect('BigInteger', 'ok: 7');
        Observer.Expect('Decimal', 'ok: 7');
        Observer.Expect('Duration', 'ok: 7 milliseconds / ok: P0DT0H0M0.007S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: 7');
        Observer.Expect('Enum', 'ok: 7');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''7'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "7" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "7" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "7" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavOption to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavOption to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavOption to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavOption, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 7');
        Observer.Expect('Text', 'ok: 7');
        Observer.Verify();
    end;

    [Test]
    procedure EnumActive_IntoEveryFieldType()
    // CLAIM: the Enum Active converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises
    //   for Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Enum "ALT Status";
    begin
        Initialize();
        X := X::Active;
        Observer.Observe('Integer', Cells.Enum('Integer', X));
        Observer.Observe('BigInteger', Cells.Enum('BigInteger', X));
        Observer.Observe('Decimal', Cells.Enum('Decimal', X));
        Observer.Observe('Duration', Cells.Enum('Duration', X));
        Observer.Observe('Boolean', Cells.Enum('Boolean', X));
        Observer.Observe('Option', Cells.Enum('Option', X));
        Observer.Observe('Enum', Cells.Enum('Enum', X));
        Observer.Observe('Date', Cells.Enum('Date', X));
        Observer.Observe('Time', Cells.Enum('Time', X));
        Observer.Observe('DateTime', Cells.Enum('DateTime', X));
        Observer.Observe('Guid', Cells.Enum('Guid', X));
        Observer.Observe('Code', Cells.Enum('Code', X));
        Observer.Observe('Text', Cells.Enum('Text', X));
        Observer.Expect('Integer', 'ok: 2');
        Observer.Expect('BigInteger', 'ok: 2');
        Observer.Expect('Decimal', 'ok: 2');
        Observer.Expect('Duration', 'ok: 2 milliseconds / ok: P0DT0H0M0.002S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: Active / ok: 2');
        Observer.Expect('Enum', 'ok: Active / ok: 2');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''Active'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "Active" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "Active" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "Active" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavOption to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavOption to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavOption to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavOption, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: ACTIVE');
        Observer.Expect('Text', 'ok: Active');
        Observer.Verify();
    end;

    [Test]
    procedure EnumFirst_IntoEveryFieldType()
    // CLAIM: the Enum "ALT Status".FromInteger(0) converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum,
    //   Code, Text; it raises for Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Enum "ALT Status";
    begin
        Initialize();
        X := "ALT Status".FromInteger(0);
        Observer.Observe('Integer', Cells.Enum('Integer', X));
        Observer.Observe('BigInteger', Cells.Enum('BigInteger', X));
        Observer.Observe('Decimal', Cells.Enum('Decimal', X));
        Observer.Observe('Duration', Cells.Enum('Duration', X));
        Observer.Observe('Boolean', Cells.Enum('Boolean', X));
        Observer.Observe('Option', Cells.Enum('Option', X));
        Observer.Observe('Enum', Cells.Enum('Enum', X));
        Observer.Observe('Date', Cells.Enum('Date', X));
        Observer.Observe('Time', Cells.Enum('Time', X));
        Observer.Observe('DateTime', Cells.Enum('DateTime', X));
        Observer.Observe('Guid', Cells.Enum('Guid', X));
        Observer.Observe('Code', Cells.Enum('Code', X));
        Observer.Observe('Text', Cells.Enum('Text', X));
        Observer.Expect('Integer', 'ok: 0');
        Observer.Expect('BigInteger', 'ok: 0');
        Observer.Expect('Decimal', 'ok: 0');
        Observer.Expect('Duration', 'ok: '''' / ok: P0DT0H0M0.0S');
        Observer.Expect('Boolean', 'ok: No / ok: false');
        Observer.Expect('Option', 'ok: '' '' / ok: 0');
        Observer.Expect('Enum', 'ok: '' '' / ok: 0');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date '' '' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value " " can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value " " can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value " " can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavOption to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavOption to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavOption to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavOption, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: '''' / ok: ');
        Observer.Expect('Text', 'ok: '' '' / ok:  ');
        Observer.Verify();
    end;

    [Test]
    procedure ChrLetterA_IntoEveryFieldType()
    // CLAIM: the Char 'A' converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises for
    //   Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Char;
    begin
        Initialize();
        X := 'A';
        Observer.Observe('Integer', Cells.Chr('Integer', X));
        Observer.Observe('BigInteger', Cells.Chr('BigInteger', X));
        Observer.Observe('Decimal', Cells.Chr('Decimal', X));
        Observer.Observe('Duration', Cells.Chr('Duration', X));
        Observer.Observe('Boolean', Cells.Chr('Boolean', X));
        Observer.Observe('Option', Cells.Chr('Option', X));
        Observer.Observe('Enum', Cells.Chr('Enum', X));
        Observer.Observe('Date', Cells.Chr('Date', X));
        Observer.Observe('Time', Cells.Chr('Time', X));
        Observer.Observe('DateTime', Cells.Chr('DateTime', X));
        Observer.Observe('Guid', Cells.Chr('Guid', X));
        Observer.Observe('Code', Cells.Chr('Code', X));
        Observer.Observe('Text', Cells.Chr('Text', X));
        Observer.Expect('Integer', 'ok: 65');
        Observer.Expect('BigInteger', 'ok: 65');
        Observer.Expect('Decimal', 'ok: 65');
        Observer.Expect('Duration', 'ok: 65 milliseconds / ok: P0DT0H0M0.065S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: 65');
        Observer.Expect('Enum', 'ok: 65');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''A'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "A" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "A" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "A" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavChar to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavChar to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavChar to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavChar, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: A');
        Observer.Expect('Text', 'ok: A');
        Observer.Verify();
    end;

    [Test]
    procedure ChrDigit5_IntoEveryFieldType()
    // CLAIM: the Char '5' converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises for
    //   Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Char;
    begin
        Initialize();
        X := '5';
        Observer.Observe('Integer', Cells.Chr('Integer', X));
        Observer.Observe('BigInteger', Cells.Chr('BigInteger', X));
        Observer.Observe('Decimal', Cells.Chr('Decimal', X));
        Observer.Observe('Duration', Cells.Chr('Duration', X));
        Observer.Observe('Boolean', Cells.Chr('Boolean', X));
        Observer.Observe('Option', Cells.Chr('Option', X));
        Observer.Observe('Enum', Cells.Chr('Enum', X));
        Observer.Observe('Date', Cells.Chr('Date', X));
        Observer.Observe('Time', Cells.Chr('Time', X));
        Observer.Observe('DateTime', Cells.Chr('DateTime', X));
        Observer.Observe('Guid', Cells.Chr('Guid', X));
        Observer.Observe('Code', Cells.Chr('Code', X));
        Observer.Observe('Text', Cells.Chr('Text', X));
        Observer.Expect('Integer', 'ok: 53');
        Observer.Expect('BigInteger', 'ok: 53');
        Observer.Expect('Decimal', 'ok: 53');
        Observer.Expect('Duration', 'ok: 53 milliseconds / ok: P0DT0H0M0.053S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: 53');
        Observer.Expect('Enum', 'ok: 53');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "5" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "5" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavChar to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavChar to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavChar to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavChar, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 5');
        Observer.Expect('Text', 'ok: 5');
        Observer.Verify();
    end;

    [Test]
    procedure Byt5_IntoEveryFieldType()
    // CLAIM: the Byte 5 converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises for
    //   Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Byte;
    begin
        Initialize();
        X := 5;
        Observer.Observe('Integer', Cells.Byt('Integer', X));
        Observer.Observe('BigInteger', Cells.Byt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Byt('Decimal', X));
        Observer.Observe('Duration', Cells.Byt('Duration', X));
        Observer.Observe('Boolean', Cells.Byt('Boolean', X));
        Observer.Observe('Option', Cells.Byt('Option', X));
        Observer.Observe('Enum', Cells.Byt('Enum', X));
        Observer.Observe('Date', Cells.Byt('Date', X));
        Observer.Observe('Time', Cells.Byt('Time', X));
        Observer.Observe('DateTime', Cells.Byt('DateTime', X));
        Observer.Observe('Guid', Cells.Byt('Guid', X));
        Observer.Observe('Code', Cells.Byt('Code', X));
        Observer.Observe('Text', Cells.Byt('Text', X));
        Observer.Expect('Integer', 'ok: 5');
        Observer.Expect('BigInteger', 'ok: 5');
        Observer.Expect('Decimal', 'ok: 5');
        Observer.Expect('Duration', 'ok: 5 milliseconds / ok: P0DT0H0M0.005S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: 5');
        Observer.Expect('Enum', 'ok: 5');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''\u0005'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "\u0005" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "\u0005" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "\u0005" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavByte to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavByte to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavByte to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavByte, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: \u0005');
        Observer.Expect('Text', 'ok: \u0005');
        Observer.Verify();
    end;

    [Test]
    procedure Byt65_IntoEveryFieldType()
    // CLAIM: the Byte 65 converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises for
    //   Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Byte;
    begin
        Initialize();
        X := 65;
        Observer.Observe('Integer', Cells.Byt('Integer', X));
        Observer.Observe('BigInteger', Cells.Byt('BigInteger', X));
        Observer.Observe('Decimal', Cells.Byt('Decimal', X));
        Observer.Observe('Duration', Cells.Byt('Duration', X));
        Observer.Observe('Boolean', Cells.Byt('Boolean', X));
        Observer.Observe('Option', Cells.Byt('Option', X));
        Observer.Observe('Enum', Cells.Byt('Enum', X));
        Observer.Observe('Date', Cells.Byt('Date', X));
        Observer.Observe('Time', Cells.Byt('Time', X));
        Observer.Observe('DateTime', Cells.Byt('DateTime', X));
        Observer.Observe('Guid', Cells.Byt('Guid', X));
        Observer.Observe('Code', Cells.Byt('Code', X));
        Observer.Observe('Text', Cells.Byt('Text', X));
        Observer.Expect('Integer', 'ok: 65');
        Observer.Expect('BigInteger', 'ok: 65');
        Observer.Expect('Decimal', 'ok: 65');
        Observer.Expect('Duration', 'ok: 65 milliseconds / ok: P0DT0H0M0.065S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: 65');
        Observer.Expect('Enum', 'ok: 65');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''A'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "A" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "A" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "A" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavByte to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavByte to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavByte to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavByte, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: A');
        Observer.Expect('Text', 'ok: A');
        Observer.Verify();
    end;

    [Test]
    procedure DatDate_IntoEveryFieldType()
    // CLAIM: the Date 20260117D converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Date, DateTime, Code,
    //   Text; it raises for Time, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Date;
    begin
        Initialize();
        X := 20260117D;
        Observer.Observe('Integer', Cells.Dat('Integer', X));
        Observer.Observe('BigInteger', Cells.Dat('BigInteger', X));
        Observer.Observe('Decimal', Cells.Dat('Decimal', X));
        Observer.Observe('Duration', Cells.Dat('Duration', X));
        Observer.Observe('Boolean', Cells.Dat('Boolean', X));
        Observer.Observe('Option', Cells.Dat('Option', X));
        Observer.Observe('Enum', Cells.Dat('Enum', X));
        Observer.Observe('Date', Cells.Dat('Date', X));
        Observer.Observe('Time', Cells.Dat('Time', X));
        Observer.Observe('DateTime', Cells.Dat('DateTime', X));
        Observer.Observe('Guid', Cells.Dat('Guid', X));
        Observer.Observe('Code', Cells.Dat('Code', X));
        Observer.Observe('Text', Cells.Dat('Text', X));
        Observer.Expect('Integer', 'ok: 1479997');
        Observer.Expect('BigInteger', 'ok: 1479997');
        Observer.Expect('Decimal', 'ok: 1,479,997 / ok: 1479997');
        Observer.Expect('Duration', 'ok: 24 minutes 39 seconds 997 milliseconds / ok: P0DT0H24M39.997S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: 1479997');
        Observer.Expect('Enum', 'ok: 1479997');
        Observer.Expect('Date', 'ok: 01/17/26 / ok: 2026-01-17');
        Observer.Expect('Time', 'E: The time is not valid. | InvalidTime');
        Observer.Expect('DateTime', 'ok: 01/17/26 12:00 AM / ok: 2026-01-17T00:00:00Z');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Guid', 'E: The value "01/17/26" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavDate, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 01/17/26');
        Observer.Expect('Text', 'ok: 01/17/26');
        Observer.Verify();
    end;

    [Test]
    procedure DatUndefined_IntoEveryFieldType()
    // CLAIM: the Date 0D converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Code,
    //   Text; it raises for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Date;
    begin
        Initialize();
        X := 0D;
        Observer.Observe('Integer', Cells.Dat('Integer', X));
        Observer.Observe('BigInteger', Cells.Dat('BigInteger', X));
        Observer.Observe('Decimal', Cells.Dat('Decimal', X));
        Observer.Observe('Duration', Cells.Dat('Duration', X));
        Observer.Observe('Boolean', Cells.Dat('Boolean', X));
        Observer.Observe('Option', Cells.Dat('Option', X));
        Observer.Observe('Enum', Cells.Dat('Enum', X));
        Observer.Observe('Date', Cells.Dat('Date', X));
        Observer.Observe('Time', Cells.Dat('Time', X));
        Observer.Observe('DateTime', Cells.Dat('DateTime', X));
        Observer.Observe('Guid', Cells.Dat('Guid', X));
        Observer.Observe('Code', Cells.Dat('Code', X));
        Observer.Observe('Text', Cells.Dat('Text', X));
        Observer.Expect('Integer', 'ok: 0');
        Observer.Expect('BigInteger', 'ok: 0');
        Observer.Expect('Decimal', 'ok: 0');
        Observer.Expect('Duration', 'ok: '''' / ok: P0DT0H0M0.0S');
        Observer.Expect('Boolean', 'ok: No / ok: false');
        Observer.Expect('Option', 'ok: '' '' / ok: 0');
        Observer.Expect('Enum', 'ok: '' '' / ok: 0');
        Observer.Expect('Date', 'ok: '''' / ok: ');
        Observer.Expect('Time', 'ok: '''' / ok: ');
        Observer.Expect('DateTime', 'ok: '''' / ok: ');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Guid', 'E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavDate, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: '''' / ok: ');
        Observer.Expect('Text', 'ok: '''' / ok: ');
        Observer.Verify();
    end;

    [Test]
    procedure DatClosing_IntoEveryFieldType()
    // CLAIM: the Date ClosingDate(20260117D) converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Date,
    //   DateTime, Code, Text; it raises for Time, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Date;
    begin
        Initialize();
        X := ClosingDate(20260117D);
        Observer.Observe('Integer', Cells.Dat('Integer', X));
        Observer.Observe('BigInteger', Cells.Dat('BigInteger', X));
        Observer.Observe('Decimal', Cells.Dat('Decimal', X));
        Observer.Observe('Duration', Cells.Dat('Duration', X));
        Observer.Observe('Boolean', Cells.Dat('Boolean', X));
        Observer.Observe('Option', Cells.Dat('Option', X));
        Observer.Observe('Enum', Cells.Dat('Enum', X));
        Observer.Observe('Date', Cells.Dat('Date', X));
        Observer.Observe('Time', Cells.Dat('Time', X));
        Observer.Observe('DateTime', Cells.Dat('DateTime', X));
        Observer.Observe('Guid', Cells.Dat('Guid', X));
        Observer.Observe('Code', Cells.Dat('Code', X));
        Observer.Observe('Text', Cells.Dat('Text', X));
        Observer.Expect('Integer', 'ok: 1479998');
        Observer.Expect('BigInteger', 'ok: 1479998');
        Observer.Expect('Decimal', 'ok: 1,479,998 / ok: 1479998');
        Observer.Expect('Duration', 'ok: 24 minutes 39 seconds 998 milliseconds / ok: P0DT0H24M39.998S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: 1479998');
        Observer.Expect('Enum', 'ok: 1479998');
        Observer.Expect('Date', 'ok: C01/17/26 / ok: 2026-01-17');
        Observer.Expect('Time', 'E: The time is not valid. | InvalidTime');
        Observer.Expect('DateTime', 'ok: 01/17/26 11:59:59 PM / ok: 2026-01-17T23:59:59Z');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Guid', 'E: The value "C01/17/26" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavDate, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: C01/17/26');
        Observer.Expect('Text', 'ok: C01/17/26');
        Observer.Verify();
    end;

    [Test]
    procedure DatFirst_IntoEveryFieldType()
    // CLAIM: the Date 17530101D converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Date, DateTime, Code,
    //   Text; it raises for Time, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Date;
    begin
        Initialize();
        X := 17530101D;
        Observer.Observe('Integer', Cells.Dat('Integer', X));
        Observer.Observe('BigInteger', Cells.Dat('BigInteger', X));
        Observer.Observe('Decimal', Cells.Dat('Decimal', X));
        Observer.Observe('Duration', Cells.Dat('Duration', X));
        Observer.Observe('Boolean', Cells.Dat('Boolean', X));
        Observer.Observe('Option', Cells.Dat('Option', X));
        Observer.Observe('Enum', Cells.Dat('Enum', X));
        Observer.Observe('Date', Cells.Dat('Date', X));
        Observer.Observe('Time', Cells.Dat('Time', X));
        Observer.Observe('DateTime', Cells.Dat('DateTime', X));
        Observer.Observe('Guid', Cells.Dat('Guid', X));
        Observer.Observe('Code', Cells.Dat('Code', X));
        Observer.Observe('Text', Cells.Dat('Text', X));
        Observer.Expect('Integer', 'ok: 1280543');
        Observer.Expect('BigInteger', 'ok: 1280543');
        Observer.Expect('Decimal', 'ok: 1,280,543 / ok: 1280543');
        Observer.Expect('Duration', 'ok: 21 minutes 20 seconds 543 milliseconds / ok: P0DT0H21M20.543S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: 1280543');
        Observer.Expect('Enum', 'ok: 1280543');
        Observer.Expect('Date', 'ok: 01/01/1753 / ok: 1753-01-01');
        Observer.Expect('Time', 'E: The time is not valid. | InvalidTime');
        Observer.Expect('DateTime', 'ok: 01/01/1753 12:00 AM / ok: 1753-01-01T00:00:00Z');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Guid', 'E: The value "01/01/1753" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavDate, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 01/01/1753');
        Observer.Expect('Text', 'ok: 01/01/1753');
        Observer.Verify();
    end;

    [Test]
    procedure TimNoon_IntoEveryFieldType()
    // CLAIM: the Time 120000T converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Time, DateTime, Code,
    //   Text; it raises for Date, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Time;
    begin
        Initialize();
        X := 120000T;
        Observer.Observe('Integer', Cells.Tim('Integer', X));
        Observer.Observe('BigInteger', Cells.Tim('BigInteger', X));
        Observer.Observe('Decimal', Cells.Tim('Decimal', X));
        Observer.Observe('Duration', Cells.Tim('Duration', X));
        Observer.Observe('Boolean', Cells.Tim('Boolean', X));
        Observer.Observe('Option', Cells.Tim('Option', X));
        Observer.Observe('Enum', Cells.Tim('Enum', X));
        Observer.Observe('Date', Cells.Tim('Date', X));
        Observer.Observe('Time', Cells.Tim('Time', X));
        Observer.Observe('DateTime', Cells.Tim('DateTime', X));
        Observer.Observe('Guid', Cells.Tim('Guid', X));
        Observer.Observe('Code', Cells.Tim('Code', X));
        Observer.Observe('Text', Cells.Tim('Text', X));
        Observer.Expect('Integer', 'ok: 43200001');
        Observer.Expect('BigInteger', 'ok: 43200001');
        Observer.Expect('Decimal', 'ok: 43,200,001 / ok: 43200001');
        Observer.Expect('Duration', 'ok: 12 hours 1 millisecond / ok: P0DT12H0M0.001S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: 43200001');
        Observer.Expect('Enum', 'ok: 43200001');
        Observer.Expect('Date', 'E: The date is not valid. | DateInvalid');
        Observer.Expect('Time', 'ok: 12:00:00 PM / ok: 12:00:00');
        Observer.Expect('DateTime', 'ok: 01/02/0001 12:00 PM / ok: 0001-01-02T12:00:00Z');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Guid', 'E: The value "12:00:00 PM" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavTime, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 12:00:00 PM');
        Observer.Expect('Text', 'ok: 12:00:00 PM');
        Observer.Verify();
    end;

    [Test]
    procedure TimUndefined_IntoEveryFieldType()
    // CLAIM: the Time 0T converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Code,
    //   Text; it raises for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Time;
    begin
        Initialize();
        X := 0T;
        Observer.Observe('Integer', Cells.Tim('Integer', X));
        Observer.Observe('BigInteger', Cells.Tim('BigInteger', X));
        Observer.Observe('Decimal', Cells.Tim('Decimal', X));
        Observer.Observe('Duration', Cells.Tim('Duration', X));
        Observer.Observe('Boolean', Cells.Tim('Boolean', X));
        Observer.Observe('Option', Cells.Tim('Option', X));
        Observer.Observe('Enum', Cells.Tim('Enum', X));
        Observer.Observe('Date', Cells.Tim('Date', X));
        Observer.Observe('Time', Cells.Tim('Time', X));
        Observer.Observe('DateTime', Cells.Tim('DateTime', X));
        Observer.Observe('Guid', Cells.Tim('Guid', X));
        Observer.Observe('Code', Cells.Tim('Code', X));
        Observer.Observe('Text', Cells.Tim('Text', X));
        Observer.Expect('Integer', 'ok: 0');
        Observer.Expect('BigInteger', 'ok: 0');
        Observer.Expect('Decimal', 'ok: 0');
        Observer.Expect('Duration', 'ok: '''' / ok: P0DT0H0M0.0S');
        Observer.Expect('Boolean', 'ok: No / ok: false');
        Observer.Expect('Option', 'ok: '' '' / ok: 0');
        Observer.Expect('Enum', 'ok: '' '' / ok: 0');
        Observer.Expect('Date', 'ok: '''' / ok: ');
        Observer.Expect('Time', 'ok: '''' / ok: ');
        Observer.Expect('DateTime', 'ok: '''' / ok: ');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Guid', 'E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavTime, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: '''' / ok: ');
        Observer.Expect('Text', 'ok: '''' / ok: ');
        Observer.Verify();
    end;

    [Test]
    procedure TimOneMs_IntoEveryFieldType()
    // CLAIM: the Time 000000.001T converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Time, DateTime,
    //   Code, Text; it raises for Date, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Time;
    begin
        Initialize();
        X := 000000.001T;
        Observer.Observe('Integer', Cells.Tim('Integer', X));
        Observer.Observe('BigInteger', Cells.Tim('BigInteger', X));
        Observer.Observe('Decimal', Cells.Tim('Decimal', X));
        Observer.Observe('Duration', Cells.Tim('Duration', X));
        Observer.Observe('Boolean', Cells.Tim('Boolean', X));
        Observer.Observe('Option', Cells.Tim('Option', X));
        Observer.Observe('Enum', Cells.Tim('Enum', X));
        Observer.Observe('Date', Cells.Tim('Date', X));
        Observer.Observe('Time', Cells.Tim('Time', X));
        Observer.Observe('DateTime', Cells.Tim('DateTime', X));
        Observer.Observe('Guid', Cells.Tim('Guid', X));
        Observer.Observe('Code', Cells.Tim('Code', X));
        Observer.Observe('Text', Cells.Tim('Text', X));
        Observer.Expect('Integer', 'ok: 2');
        Observer.Expect('BigInteger', 'ok: 2');
        Observer.Expect('Decimal', 'ok: 2');
        Observer.Expect('Duration', 'ok: 2 milliseconds / ok: P0DT0H0M0.002S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: Active / ok: 2');
        Observer.Expect('Enum', 'ok: Active / ok: 2');
        Observer.Expect('Date', 'E: The date is not valid. | DateInvalid');
        Observer.Expect('Time', 'ok: 12:00:00.001 AM / ok: 00:00:00.001');
        Observer.Expect('DateTime', 'ok: 01/02/0001 12:00:00.001 AM / ok: 0001-01-02T00:00:00.001Z');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Guid', 'E: The value "12:00:00 AM" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavTime, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 12:00:00 AM');
        Observer.Expect('Text', 'ok: 12:00:00 AM');
        Observer.Verify();
    end;

    [Test]
    procedure DTNoon_IntoEveryFieldType()
    // CLAIM: the DateTime CreateDateTime(20260117D, 120000T) converts into BigInteger, Decimal, Duration, DateTime, Code, Text; it
    //   raises for Integer, Boolean, Option, Enum, Date, Time, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: DateTime;
    begin
        Initialize();
        X := CreateDateTime(20260117D, 120000T);
        Observer.Observe('Integer', Cells.DT('Integer', X));
        Observer.Observe('BigInteger', Cells.DT('BigInteger', X));
        Observer.Observe('Decimal', Cells.DT('Decimal', X));
        Observer.Observe('Duration', Cells.DT('Duration', X));
        Observer.Observe('Boolean', Cells.DT('Boolean', X));
        Observer.Observe('Option', Cells.DT('Option', X));
        Observer.Observe('Enum', Cells.DT('Enum', X));
        Observer.Observe('Date', Cells.DT('Date', X));
        Observer.Observe('Time', Cells.DT('Time', X));
        Observer.Observe('DateTime', Cells.DT('DateTime', X));
        Observer.Observe('Guid', Cells.DT('Guid', X));
        Observer.Observe('Code', Cells.DT('Code', X));
        Observer.Observe('Text', Cells.DT('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "01/17/26 12:00 PM" can''t be evaluated into type Integer. | Evaluate:Conversion');
#else
        Observer.Expect('Integer', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateTime to System.Int32. | Conversion');
#endif
        Observer.Expect('BigInteger', 'ok: 63935870400001');
        Observer.Expect('Decimal', 'ok: 63,935,870,400,001 / ok: 63935870400001');
        Observer.Expect('Duration', 'ok: 739998 days 12 hours 1 millisecond / ok: P739998DT12H0M0.001S');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Boolean', 'E: The value "01/17/26 12:00 PM" can''t be evaluated into type Boolean. | Evaluate:Conversion');
        Observer.Expect('Option', 'E: The value "01/17/26 12:00 PM" can''t be evaluated into type Option. | Evaluate:Conversion');
        Observer.Expect('Enum', 'E: The value "01/17/26 12:00 PM" can''t be evaluated into type Option. | Evaluate:Conversion');
#else
        Observer.Expect('Boolean', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateTime to System.Int32. | Conversion');
        Observer.Expect('Option', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateTime to System.Int32. | Conversion');
        Observer.Expect('Enum', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateTime to System.Int32. | Conversion');
#endif
        Observer.Expect('Date', 'E: The date is not valid. | DateInvalid');
        Observer.Expect('Time', 'E: The time is not valid. | InvalidTime');
        Observer.Expect('DateTime', 'ok: 01/17/26 12:00 PM / ok: 2026-01-17T12:00:00Z');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Guid', 'E: The value "01/17/26 12:00 PM" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavDateTime, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 01/17/26 12:00 PM');
        Observer.Expect('Text', 'ok: 01/17/26 12:00 PM');
        Observer.Verify();
    end;

    [Test]
    procedure DTUndefined_IntoEveryFieldType()
    // CLAIM: the DateTime 0DT converts into BigInteger, Decimal, Duration, Date, Time, DateTime, Code, Text; it raises for
    //   Integer, Boolean, Option, Enum, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: DateTime;
    begin
        Initialize();
        X := 0DT;
        Observer.Observe('Integer', Cells.DT('Integer', X));
        Observer.Observe('BigInteger', Cells.DT('BigInteger', X));
        Observer.Observe('Decimal', Cells.DT('Decimal', X));
        Observer.Observe('Duration', Cells.DT('Duration', X));
        Observer.Observe('Boolean', Cells.DT('Boolean', X));
        Observer.Observe('Option', Cells.DT('Option', X));
        Observer.Observe('Enum', Cells.DT('Enum', X));
        Observer.Observe('Date', Cells.DT('Date', X));
        Observer.Observe('Time', Cells.DT('Time', X));
        Observer.Observe('DateTime', Cells.DT('DateTime', X));
        Observer.Observe('Guid', Cells.DT('Guid', X));
        Observer.Observe('Code', Cells.DT('Code', X));
        Observer.Observe('Text', Cells.DT('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "" can''t be evaluated into type Integer. | Evaluate:Conversion');
#else
        Observer.Expect('Integer', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateTime to System.Int32. | Conversion');
#endif
        Observer.Expect('BigInteger', 'ok: 0');
        Observer.Expect('Decimal', 'ok: 0');
        Observer.Expect('Duration', 'ok: '''' / ok: P0DT0H0M0.0S');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Boolean', 'E: The value "" can''t be evaluated into type Boolean. | Evaluate:Conversion');
        Observer.Expect('Option', 'E: The value "" can''t be evaluated into type Option. | Evaluate:Conversion');
        Observer.Expect('Enum', 'E: The value "" can''t be evaluated into type Option. | Evaluate:Conversion');
#else
        Observer.Expect('Boolean', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateTime to System.Int32. | Conversion');
        Observer.Expect('Option', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateTime to System.Int32. | Conversion');
        Observer.Expect('Enum', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateTime to System.Int32. | Conversion');
#endif
        Observer.Expect('Date', 'ok: '''' / ok: ');
        Observer.Expect('Time', 'ok: '''' / ok: ');
        Observer.Expect('DateTime', 'ok: '''' / ok: ');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Guid', 'E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavDateTime, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: '''' / ok: ');
        Observer.Expect('Text', 'ok: '''' / ok: ');
        Observer.Verify();
    end;

    [Test]
    procedure GuiGuid_IntoEveryFieldType()
    // CLAIM: the Guid '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}' converts into Guid, Text; it raises for Integer, BigInteger,
    //   Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Code.
    var
        Observer: Codeunit "Probe Observer";
        X: Guid;
    begin
        Initialize();
        X := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        Observer.Observe('Integer', Cells.Gui('Integer', X));
        Observer.Observe('BigInteger', Cells.Gui('BigInteger', X));
        Observer.Observe('Decimal', Cells.Gui('Decimal', X));
        Observer.Observe('Duration', Cells.Gui('Duration', X));
        Observer.Observe('Boolean', Cells.Gui('Boolean', X));
        Observer.Observe('Option', Cells.Gui('Option', X));
        Observer.Observe('Enum', Cells.Gui('Enum', X));
        Observer.Observe('Date', Cells.Gui('Date', X));
        Observer.Observe('Time', Cells.Gui('Time', X));
        Observer.Observe('DateTime', Cells.Gui('DateTime', X));
        Observer.Observe('Guid', Cells.Gui('Guid', X));
        Observer.Observe('Code', Cells.Gui('Code', X));
        Observer.Observe('Text', Cells.Gui('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type Integer. | Evaluate:Conversion');
        Observer.Expect('BigInteger', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type BigInteger. | Evaluate:Conversion');
        Observer.Expect('Decimal', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type Decimal. | Evaluate:Conversion');
        Observer.Expect('Duration', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type Duration. | Evaluate:Conversion');
        Observer.Expect('Boolean', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type Boolean. | Evaluate:Conversion');
        Observer.Expect('Option', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type Option. | Evaluate:Conversion');
        Observer.Expect('Enum', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type Option. | Evaluate:Conversion');
        Observer.Expect('Date', 'E: The format of the Date ''{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type DateTime. | Evaluate:Conversion');
#else
        Observer.Expect('Integer', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.Int32. | Conversion');
        Observer.Expect('BigInteger', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.Int32. | Conversion');
        Observer.Expect('Decimal', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.Int32. | Conversion');
        Observer.Expect('Duration', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.Int32. | Conversion');
        Observer.Expect('Boolean', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.Int32. | Conversion');
        Observer.Expect('Option', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.Int32. | Conversion');
        Observer.Expect('Enum', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.Int32. | Conversion');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.DateTime. | Conversion');
#endif
        Observer.Expect('Guid', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Code', 'E: The length of the string is 38, but it must be less than or equal to 20 characters. Value: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} | StringLengthExceeded');
        Observer.Expect('Text', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Verify();
    end;

    [Test]
    procedure GuiNull_IntoEveryFieldType()
    // CLAIM: the Guid '{00000000-0000-0000-0000-000000000000}' converts into Guid, Text; it raises for Integer, BigInteger,
    //   Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Code.
    var
        Observer: Codeunit "Probe Observer";
        X: Guid;
    begin
        Initialize();
        X := '{00000000-0000-0000-0000-000000000000}';
        Observer.Observe('Integer', Cells.Gui('Integer', X));
        Observer.Observe('BigInteger', Cells.Gui('BigInteger', X));
        Observer.Observe('Decimal', Cells.Gui('Decimal', X));
        Observer.Observe('Duration', Cells.Gui('Duration', X));
        Observer.Observe('Boolean', Cells.Gui('Boolean', X));
        Observer.Observe('Option', Cells.Gui('Option', X));
        Observer.Observe('Enum', Cells.Gui('Enum', X));
        Observer.Observe('Date', Cells.Gui('Date', X));
        Observer.Observe('Time', Cells.Gui('Time', X));
        Observer.Observe('DateTime', Cells.Gui('DateTime', X));
        Observer.Observe('Guid', Cells.Gui('Guid', X));
        Observer.Observe('Code', Cells.Gui('Code', X));
        Observer.Observe('Text', Cells.Gui('Text', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "{00000000-0000-0000-0000-000000000000}" can''t be evaluated into type Integer. | Evaluate:Conversion');
        Observer.Expect('BigInteger', 'E: The value "{00000000-0000-0000-0000-000000000000}" can''t be evaluated into type BigInteger. | Evaluate:Conversion');
        Observer.Expect('Decimal', 'E: The value "{00000000-0000-0000-0000-000000000000}" can''t be evaluated into type Decimal. | Evaluate:Conversion');
        Observer.Expect('Duration', 'E: The value "{00000000-0000-0000-0000-000000000000}" can''t be evaluated into type Duration. | Evaluate:Conversion');
        Observer.Expect('Boolean', 'E: The value "{00000000-0000-0000-0000-000000000000}" can''t be evaluated into type Boolean. | Evaluate:Conversion');
        Observer.Expect('Option', 'E: The value "{00000000-0000-0000-0000-000000000000}" can''t be evaluated into type Option. | Evaluate:Conversion');
        Observer.Expect('Enum', 'E: The value "{00000000-0000-0000-0000-000000000000}" can''t be evaluated into type Option. | Evaluate:Conversion');
        Observer.Expect('Date', 'E: The format of the Date ''{00000000-0000-0000-0000-000000000000}'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "{00000000-0000-0000-0000-000000000000}" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "{00000000-0000-0000-0000-000000000000}" can''t be evaluated into type DateTime. | Evaluate:Conversion');
#else
        Observer.Expect('Integer', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.Int32. | Conversion');
        Observer.Expect('BigInteger', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.Int32. | Conversion');
        Observer.Expect('Decimal', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.Int32. | Conversion');
        Observer.Expect('Duration', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.Int32. | Conversion');
        Observer.Expect('Boolean', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.Int32. | Conversion');
        Observer.Expect('Option', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.Int32. | Conversion');
        Observer.Expect('Enum', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.Int32. | Conversion');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.DateTime. | Conversion');
#endif
        Observer.Expect('Guid', 'ok: {00000000-0000-0000-0000-000000000000}');
        Observer.Expect('Code', 'E: The length of the string is 38, but it must be less than or equal to 20 characters. Value: {00000000-0000-0000-0000-000000000000} | StringLengthExceeded');
        Observer.Expect('Text', 'ok: {00000000-0000-0000-0000-000000000000}');
        Observer.Verify();
    end;
}
