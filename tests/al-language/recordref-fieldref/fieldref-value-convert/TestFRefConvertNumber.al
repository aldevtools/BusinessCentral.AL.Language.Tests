// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: ALT Universal (60000), ALT Status (60009), Probe Observer (69160)
// BC versions: 27.5+
// Area: a value of one type given to a field of another type through a FieldRef, as a table of value and field type.
//   Fields: Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid, Code[20], Text[100].
//   Calls: SetRange(X), SetFilter('%1', X), Value := X and Validate(X), each with the typed value and with a Variant that holds it.
//   This file: Boolean, Integer, BigInteger, Decimal and Duration values. "REC FRef Convert Kind Tests": Option, Enum, Char, Byte, Date,
//   Time, DateTime and Guid values. "REC FRef Convert Text Tests": Text and Code values. "REC FRef Convert Call Tests": other filter
//   texts, two values, states of the record, Record calls with a Variant and the sources of a text for a Guid field.
//   Each call runs on a new record and again on one whose field holds another value; both must agree (the helper reports it otherwise).
// Already pinned elsewhere, one or two values per type: "LT FRC Number Tests", "LT FRC Text Tests", "LT FRC More Tests",
//   "LT FRC Bool Date Tests", "LT FVR Value Tests" and "LT FVR Date Tests" (datatypes/fieldref/), and "LT Y67 FV Tests"
//   (recordref-fieldref/fieldref/). This table repeats those cells so that it is complete.
// An observation reads "<filter> / <value>": GetFilter() after the two filter calls, Format(Value, 0, 9) after the two writes. Only one
//   part means that all eight calls agree. " ~ " starts a call that differs: r SetRange, f SetFilter, v Value, d Validate; t typed,
//   v Variant. "E: " starts an error text, with its code behind " | ".
// Measured on BC 28.5 (build 28.5.54976.60507) and BC 27.5 (build 27.5.54899.60456); every reading is asserted verbatim.
// BC 27.5 raises other error texts for the same cells (#else branches); which cells raise an error, and every value, are the same.

// local object: helper codeunit "REC FRef Convert Cells" holds the calls all four test codeunits share.
codeunit 96105 "REC FRef Convert Number Tests"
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
    procedure BoolTrue_IntoEveryFieldType()
    // CLAIM: the Boolean true converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises
    //   for Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Boolean;
    begin
        Initialize();
        X := true;
        Observer.Observe('Integer', Cells.Bool('Integer', X));
        Observer.Observe('BigInteger', Cells.Bool('BigInteger', X));
        Observer.Observe('Decimal', Cells.Bool('Decimal', X));
        Observer.Observe('Duration', Cells.Bool('Duration', X));
        Observer.Observe('Boolean', Cells.Bool('Boolean', X));
        Observer.Observe('Option', Cells.Bool('Option', X));
        Observer.Observe('Enum', Cells.Bool('Enum', X));
        Observer.Observe('Date', Cells.Bool('Date', X));
        Observer.Observe('Time', Cells.Bool('Time', X));
        Observer.Observe('DateTime', Cells.Bool('DateTime', X));
        Observer.Observe('Guid', Cells.Bool('Guid', X));
        Observer.Observe('Code', Cells.Bool('Code', X));
        Observer.Observe('Text', Cells.Bool('Text', X));
        Observer.Expect('Integer', 'ok: 1');
        Observer.Expect('BigInteger', 'ok: 1');
        Observer.Expect('Decimal', 'ok: 1');
        Observer.Expect('Duration', 'ok: 1 millisecond / ok: P0DT0H0M0.001S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: Draft / ok: 1');
        Observer.Expect('Enum', 'ok: Draft / ok: 1');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''Yes'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "Yes" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "Yes" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "Yes" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBoolean to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBoolean to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBoolean to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavBoolean, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: YES');
        Observer.Expect('Text', 'ok: Yes');
        Observer.Verify();
    end;

    [Test]
    procedure BoolFalse_IntoEveryFieldType()
    // CLAIM: the Boolean false converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises
    //   for Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Boolean;
    begin
        Initialize();
        X := false;
        Observer.Observe('Integer', Cells.Bool('Integer', X));
        Observer.Observe('BigInteger', Cells.Bool('BigInteger', X));
        Observer.Observe('Decimal', Cells.Bool('Decimal', X));
        Observer.Observe('Duration', Cells.Bool('Duration', X));
        Observer.Observe('Boolean', Cells.Bool('Boolean', X));
        Observer.Observe('Option', Cells.Bool('Option', X));
        Observer.Observe('Enum', Cells.Bool('Enum', X));
        Observer.Observe('Date', Cells.Bool('Date', X));
        Observer.Observe('Time', Cells.Bool('Time', X));
        Observer.Observe('DateTime', Cells.Bool('DateTime', X));
        Observer.Observe('Guid', Cells.Bool('Guid', X));
        Observer.Observe('Code', Cells.Bool('Code', X));
        Observer.Observe('Text', Cells.Bool('Text', X));
        Observer.Expect('Integer', 'ok: 0');
        Observer.Expect('BigInteger', 'ok: 0');
        Observer.Expect('Decimal', 'ok: 0');
        Observer.Expect('Duration', 'ok: '''' / ok: P0DT0H0M0.0S');
        Observer.Expect('Boolean', 'ok: No / ok: false');
        Observer.Expect('Option', 'ok: '' '' / ok: 0');
        Observer.Expect('Enum', 'ok: '' '' / ok: 0');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''No'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "No" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "No" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "No" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBoolean to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBoolean to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBoolean to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavBoolean, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: NO');
        Observer.Expect('Text', 'ok: No');
        Observer.Verify();
    end;

    [Test]
    procedure Int0_IntoEveryFieldType()
    // CLAIM: the Integer 0 converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises for
    //   Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Integer;
    begin
        Initialize();
        X := 0;
        Observer.Observe('Integer', Cells.Int('Integer', X));
        Observer.Observe('BigInteger', Cells.Int('BigInteger', X));
        Observer.Observe('Decimal', Cells.Int('Decimal', X));
        Observer.Observe('Duration', Cells.Int('Duration', X));
        Observer.Observe('Boolean', Cells.Int('Boolean', X));
        Observer.Observe('Option', Cells.Int('Option', X));
        Observer.Observe('Enum', Cells.Int('Enum', X));
        Observer.Observe('Date', Cells.Int('Date', X));
        Observer.Observe('Time', Cells.Int('Time', X));
        Observer.Observe('DateTime', Cells.Int('DateTime', X));
        Observer.Observe('Guid', Cells.Int('Guid', X));
        Observer.Observe('Code', Cells.Int('Code', X));
        Observer.Observe('Text', Cells.Int('Text', X));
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
        Observer.Expect('Guid', 'E: The value "0" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavInteger, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 0');
        Observer.Expect('Text', 'ok: 0');
        Observer.Verify();
    end;

    [Test]
    procedure Int1_IntoEveryFieldType()
    // CLAIM: the Integer 1 converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises for
    //   Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Integer;
    begin
        Initialize();
        X := 1;
        Observer.Observe('Integer', Cells.Int('Integer', X));
        Observer.Observe('BigInteger', Cells.Int('BigInteger', X));
        Observer.Observe('Decimal', Cells.Int('Decimal', X));
        Observer.Observe('Duration', Cells.Int('Duration', X));
        Observer.Observe('Boolean', Cells.Int('Boolean', X));
        Observer.Observe('Option', Cells.Int('Option', X));
        Observer.Observe('Enum', Cells.Int('Enum', X));
        Observer.Observe('Date', Cells.Int('Date', X));
        Observer.Observe('Time', Cells.Int('Time', X));
        Observer.Observe('DateTime', Cells.Int('DateTime', X));
        Observer.Observe('Guid', Cells.Int('Guid', X));
        Observer.Observe('Code', Cells.Int('Code', X));
        Observer.Observe('Text', Cells.Int('Text', X));
        Observer.Expect('Integer', 'ok: 1');
        Observer.Expect('BigInteger', 'ok: 1');
        Observer.Expect('Decimal', 'ok: 1');
        Observer.Expect('Duration', 'ok: 1 millisecond / ok: P0DT0H0M0.001S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: Draft / ok: 1');
        Observer.Expect('Enum', 'ok: Draft / ok: 1');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''1'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "1" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "1" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "1" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavInteger, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 1');
        Observer.Expect('Text', 'ok: 1');
        Observer.Verify();
    end;

    [Test]
    procedure Int5_IntoEveryFieldType()
    // CLAIM: the Integer 5 converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises for
    //   Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Integer;
    begin
        Initialize();
        X := 5;
        Observer.Observe('Integer', Cells.Int('Integer', X));
        Observer.Observe('BigInteger', Cells.Int('BigInteger', X));
        Observer.Observe('Decimal', Cells.Int('Decimal', X));
        Observer.Observe('Duration', Cells.Int('Duration', X));
        Observer.Observe('Boolean', Cells.Int('Boolean', X));
        Observer.Observe('Option', Cells.Int('Option', X));
        Observer.Observe('Enum', Cells.Int('Enum', X));
        Observer.Observe('Date', Cells.Int('Date', X));
        Observer.Observe('Time', Cells.Int('Time', X));
        Observer.Observe('DateTime', Cells.Int('DateTime', X));
        Observer.Observe('Guid', Cells.Int('Guid', X));
        Observer.Observe('Code', Cells.Int('Code', X));
        Observer.Observe('Text', Cells.Int('Text', X));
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
        Observer.Expect('Guid', 'E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavInteger, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 5');
        Observer.Expect('Text', 'ok: 5');
        Observer.Verify();
    end;

    [Test]
    procedure Int12_IntoEveryFieldType()
    // CLAIM: the Integer 12 converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises for
    //   Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Integer;
    begin
        Initialize();
        X := 12;
        Observer.Observe('Integer', Cells.Int('Integer', X));
        Observer.Observe('BigInteger', Cells.Int('BigInteger', X));
        Observer.Observe('Decimal', Cells.Int('Decimal', X));
        Observer.Observe('Duration', Cells.Int('Duration', X));
        Observer.Observe('Boolean', Cells.Int('Boolean', X));
        Observer.Observe('Option', Cells.Int('Option', X));
        Observer.Observe('Enum', Cells.Int('Enum', X));
        Observer.Observe('Date', Cells.Int('Date', X));
        Observer.Observe('Time', Cells.Int('Time', X));
        Observer.Observe('DateTime', Cells.Int('DateTime', X));
        Observer.Observe('Guid', Cells.Int('Guid', X));
        Observer.Observe('Code', Cells.Int('Code', X));
        Observer.Observe('Text', Cells.Int('Text', X));
        Observer.Expect('Integer', 'ok: 12');
        Observer.Expect('BigInteger', 'ok: 12');
        Observer.Expect('Decimal', 'ok: 12');
        Observer.Expect('Duration', 'ok: 12 milliseconds / ok: P0DT0H0M0.012S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: 12');
        Observer.Expect('Enum', 'ok: 12');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''12'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "12" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "12" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "12" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavInteger, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 12');
        Observer.Expect('Text', 'ok: 12');
        Observer.Verify();
    end;

    [Test]
    procedure Int31_IntoEveryFieldType()
    // CLAIM: the Integer 31 converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises for
    //   Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Integer;
    begin
        Initialize();
        X := 31;
        Observer.Observe('Integer', Cells.Int('Integer', X));
        Observer.Observe('BigInteger', Cells.Int('BigInteger', X));
        Observer.Observe('Decimal', Cells.Int('Decimal', X));
        Observer.Observe('Duration', Cells.Int('Duration', X));
        Observer.Observe('Boolean', Cells.Int('Boolean', X));
        Observer.Observe('Option', Cells.Int('Option', X));
        Observer.Observe('Enum', Cells.Int('Enum', X));
        Observer.Observe('Date', Cells.Int('Date', X));
        Observer.Observe('Time', Cells.Int('Time', X));
        Observer.Observe('DateTime', Cells.Int('DateTime', X));
        Observer.Observe('Guid', Cells.Int('Guid', X));
        Observer.Observe('Code', Cells.Int('Code', X));
        Observer.Observe('Text', Cells.Int('Text', X));
        Observer.Expect('Integer', 'ok: 31');
        Observer.Expect('BigInteger', 'ok: 31');
        Observer.Expect('Decimal', 'ok: 31');
        Observer.Expect('Duration', 'ok: 31 milliseconds / ok: P0DT0H0M0.031S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: 31');
        Observer.Expect('Enum', 'ok: 31');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "31" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "31" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "31" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavInteger, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 31');
        Observer.Expect('Text', 'ok: 31');
        Observer.Verify();
    end;

    [Test]
    procedure IntMinus3_IntoEveryFieldType()
    // CLAIM: the Integer -3 converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises for
    //   Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Integer;
    begin
        Initialize();
        X := -3;
        Observer.Observe('Integer', Cells.Int('Integer', X));
        Observer.Observe('BigInteger', Cells.Int('BigInteger', X));
        Observer.Observe('Decimal', Cells.Int('Decimal', X));
        Observer.Observe('Duration', Cells.Int('Duration', X));
        Observer.Observe('Boolean', Cells.Int('Boolean', X));
        Observer.Observe('Option', Cells.Int('Option', X));
        Observer.Observe('Enum', Cells.Int('Enum', X));
        Observer.Observe('Date', Cells.Int('Date', X));
        Observer.Observe('Time', Cells.Int('Time', X));
        Observer.Observe('DateTime', Cells.Int('DateTime', X));
        Observer.Observe('Guid', Cells.Int('Guid', X));
        Observer.Observe('Code', Cells.Int('Code', X));
        Observer.Observe('Text', Cells.Int('Text', X));
        Observer.Expect('Integer', 'ok: -3');
        Observer.Expect('BigInteger', 'ok: -3');
        Observer.Expect('Decimal', 'ok: -3');
        Observer.Expect('Duration', 'ok: -3 milliseconds / ok: -P0DT0H0M0.003S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: -3');
        Observer.Expect('Enum', 'ok: -3');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''-3'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "-3" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "-3" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "-3" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavInteger, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: -3');
        Observer.Expect('Text', 'ok: -3');
        Observer.Verify();
    end;

    [Test]
    procedure Int20260115_IntoEveryFieldType()
    // CLAIM: the Integer 20260115 converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it
    //   raises for Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Integer;
    begin
        Initialize();
        X := 20260115;
        Observer.Observe('Integer', Cells.Int('Integer', X));
        Observer.Observe('BigInteger', Cells.Int('BigInteger', X));
        Observer.Observe('Decimal', Cells.Int('Decimal', X));
        Observer.Observe('Duration', Cells.Int('Duration', X));
        Observer.Observe('Boolean', Cells.Int('Boolean', X));
        Observer.Observe('Option', Cells.Int('Option', X));
        Observer.Observe('Enum', Cells.Int('Enum', X));
        Observer.Observe('Date', Cells.Int('Date', X));
        Observer.Observe('Time', Cells.Int('Time', X));
        Observer.Observe('DateTime', Cells.Int('DateTime', X));
        Observer.Observe('Guid', Cells.Int('Guid', X));
        Observer.Observe('Code', Cells.Int('Code', X));
        Observer.Observe('Text', Cells.Int('Text', X));
        Observer.Expect('Integer', 'ok: 20260115');
        Observer.Expect('BigInteger', 'ok: 20260115');
        Observer.Expect('Decimal', 'ok: 20,260,115 / ok: 20260115');
        Observer.Expect('Duration', 'ok: 5 hours 37 minutes 40 seconds 115 milliseconds / ok: P0DT5H37M40.115S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: 20260115');
        Observer.Expect('Enum', 'ok: 20260115');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''20260115'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "20260115" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "20260115" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "20260115" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavInteger, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 20260115');
        Observer.Expect('Text', 'ok: 20260115');
        Observer.Verify();
    end;

    [Test]
    procedure IntMax_IntoEveryFieldType()
    // CLAIM: the Integer 2147483647 converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it
    //   raises for Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Integer;
    begin
        Initialize();
        X := 2147483647;
        Observer.Observe('Integer', Cells.Int('Integer', X));
        Observer.Observe('BigInteger', Cells.Int('BigInteger', X));
        Observer.Observe('Decimal', Cells.Int('Decimal', X));
        Observer.Observe('Duration', Cells.Int('Duration', X));
        Observer.Observe('Boolean', Cells.Int('Boolean', X));
        Observer.Observe('Option', Cells.Int('Option', X));
        Observer.Observe('Enum', Cells.Int('Enum', X));
        Observer.Observe('Date', Cells.Int('Date', X));
        Observer.Observe('Time', Cells.Int('Time', X));
        Observer.Observe('DateTime', Cells.Int('DateTime', X));
        Observer.Observe('Guid', Cells.Int('Guid', X));
        Observer.Observe('Code', Cells.Int('Code', X));
        Observer.Observe('Text', Cells.Int('Text', X));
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
        Observer.Expect('Guid', 'E: The value "2147483647" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavInteger, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 2147483647');
        Observer.Expect('Text', 'ok: 2147483647');
        Observer.Verify();
    end;

    [Test]
    procedure Big0_IntoEveryFieldType()
    // CLAIM: the BigInteger 0 converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises
    //   for Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: BigInteger;
    begin
        Initialize();
        X := 0;
        Observer.Observe('Integer', Cells.Big('Integer', X));
        Observer.Observe('BigInteger', Cells.Big('BigInteger', X));
        Observer.Observe('Decimal', Cells.Big('Decimal', X));
        Observer.Observe('Duration', Cells.Big('Duration', X));
        Observer.Observe('Boolean', Cells.Big('Boolean', X));
        Observer.Observe('Option', Cells.Big('Option', X));
        Observer.Observe('Enum', Cells.Big('Enum', X));
        Observer.Observe('Date', Cells.Big('Date', X));
        Observer.Observe('Time', Cells.Big('Time', X));
        Observer.Observe('DateTime', Cells.Big('DateTime', X));
        Observer.Observe('Guid', Cells.Big('Guid', X));
        Observer.Observe('Code', Cells.Big('Code', X));
        Observer.Observe('Text', Cells.Big('Text', X));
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
        Observer.Expect('Guid', 'E: The value "0" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavBigInteger, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 0');
        Observer.Expect('Text', 'ok: 0');
        Observer.Verify();
    end;

    [Test]
    procedure Big5_IntoEveryFieldType()
    // CLAIM: the BigInteger 5 converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises
    //   for Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: BigInteger;
    begin
        Initialize();
        X := 5;
        Observer.Observe('Integer', Cells.Big('Integer', X));
        Observer.Observe('BigInteger', Cells.Big('BigInteger', X));
        Observer.Observe('Decimal', Cells.Big('Decimal', X));
        Observer.Observe('Duration', Cells.Big('Duration', X));
        Observer.Observe('Boolean', Cells.Big('Boolean', X));
        Observer.Observe('Option', Cells.Big('Option', X));
        Observer.Observe('Enum', Cells.Big('Enum', X));
        Observer.Observe('Date', Cells.Big('Date', X));
        Observer.Observe('Time', Cells.Big('Time', X));
        Observer.Observe('DateTime', Cells.Big('DateTime', X));
        Observer.Observe('Guid', Cells.Big('Guid', X));
        Observer.Observe('Code', Cells.Big('Code', X));
        Observer.Observe('Text', Cells.Big('Text', X));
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
        Observer.Expect('Guid', 'E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavBigInteger, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 5');
        Observer.Expect('Text', 'ok: 5');
        Observer.Verify();
    end;

    [Test]
    procedure Big31_IntoEveryFieldType()
    // CLAIM: the BigInteger 31 converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises
    //   for Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: BigInteger;
    begin
        Initialize();
        X := 31;
        Observer.Observe('Integer', Cells.Big('Integer', X));
        Observer.Observe('BigInteger', Cells.Big('BigInteger', X));
        Observer.Observe('Decimal', Cells.Big('Decimal', X));
        Observer.Observe('Duration', Cells.Big('Duration', X));
        Observer.Observe('Boolean', Cells.Big('Boolean', X));
        Observer.Observe('Option', Cells.Big('Option', X));
        Observer.Observe('Enum', Cells.Big('Enum', X));
        Observer.Observe('Date', Cells.Big('Date', X));
        Observer.Observe('Time', Cells.Big('Time', X));
        Observer.Observe('DateTime', Cells.Big('DateTime', X));
        Observer.Observe('Guid', Cells.Big('Guid', X));
        Observer.Observe('Code', Cells.Big('Code', X));
        Observer.Observe('Text', Cells.Big('Text', X));
        Observer.Expect('Integer', 'ok: 31');
        Observer.Expect('BigInteger', 'ok: 31');
        Observer.Expect('Decimal', 'ok: 31');
        Observer.Expect('Duration', 'ok: 31 milliseconds / ok: P0DT0H0M0.031S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: 31');
        Observer.Expect('Enum', 'ok: 31');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "31" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "31" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "31" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavBigInteger, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 31');
        Observer.Expect('Text', 'ok: 31');
        Observer.Verify();
    end;

    [Test]
    procedure Big32_IntoEveryFieldType()
    // CLAIM: the BigInteger 32 converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises
    //   for Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: BigInteger;
    begin
        Initialize();
        X := 32;
        Observer.Observe('Integer', Cells.Big('Integer', X));
        Observer.Observe('BigInteger', Cells.Big('BigInteger', X));
        Observer.Observe('Decimal', Cells.Big('Decimal', X));
        Observer.Observe('Duration', Cells.Big('Duration', X));
        Observer.Observe('Boolean', Cells.Big('Boolean', X));
        Observer.Observe('Option', Cells.Big('Option', X));
        Observer.Observe('Enum', Cells.Big('Enum', X));
        Observer.Observe('Date', Cells.Big('Date', X));
        Observer.Observe('Time', Cells.Big('Time', X));
        Observer.Observe('DateTime', Cells.Big('DateTime', X));
        Observer.Observe('Guid', Cells.Big('Guid', X));
        Observer.Observe('Code', Cells.Big('Code', X));
        Observer.Observe('Text', Cells.Big('Text', X));
        Observer.Expect('Integer', 'ok: 32');
        Observer.Expect('BigInteger', 'ok: 32');
        Observer.Expect('Decimal', 'ok: 32');
        Observer.Expect('Duration', 'ok: 32 milliseconds / ok: P0DT0H0M0.032S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: 32');
        Observer.Expect('Enum', 'ok: 32');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''32'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "32" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "32" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "32" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavBigInteger, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 32');
        Observer.Expect('Text', 'ok: 32');
        Observer.Verify();
    end;

    [Test]
    procedure BigMinus3_IntoEveryFieldType()
    // CLAIM: the BigInteger -3 converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises
    //   for Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: BigInteger;
    begin
        Initialize();
        X := -3;
        Observer.Observe('Integer', Cells.Big('Integer', X));
        Observer.Observe('BigInteger', Cells.Big('BigInteger', X));
        Observer.Observe('Decimal', Cells.Big('Decimal', X));
        Observer.Observe('Duration', Cells.Big('Duration', X));
        Observer.Observe('Boolean', Cells.Big('Boolean', X));
        Observer.Observe('Option', Cells.Big('Option', X));
        Observer.Observe('Enum', Cells.Big('Enum', X));
        Observer.Observe('Date', Cells.Big('Date', X));
        Observer.Observe('Time', Cells.Big('Time', X));
        Observer.Observe('DateTime', Cells.Big('DateTime', X));
        Observer.Observe('Guid', Cells.Big('Guid', X));
        Observer.Observe('Code', Cells.Big('Code', X));
        Observer.Observe('Text', Cells.Big('Text', X));
        Observer.Expect('Integer', 'ok: -3');
        Observer.Expect('BigInteger', 'ok: -3');
        Observer.Expect('Decimal', 'ok: -3');
        Observer.Expect('Duration', 'ok: -3 milliseconds / ok: -P0DT0H0M0.003S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: -3');
        Observer.Expect('Enum', 'ok: -3');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''-3'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "-3" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "-3" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "-3" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavBigInteger, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: -3');
        Observer.Expect('Text', 'ok: -3');
        Observer.Verify();
    end;

    [Test]
    procedure Big5000000000_IntoEveryFieldType()
    // CLAIM: the BigInteger 5000000000L converts into BigInteger, Decimal, Duration, Code, Text; it raises for Integer, Boolean,
    //   Option, Enum, Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: BigInteger;
    begin
        Initialize();
        X := 5000000000L;
        Observer.Observe('Integer', Cells.Big('Integer', X));
        Observer.Observe('BigInteger', Cells.Big('BigInteger', X));
        Observer.Observe('Decimal', Cells.Big('Decimal', X));
        Observer.Observe('Duration', Cells.Big('Duration', X));
        Observer.Observe('Boolean', Cells.Big('Boolean', X));
        Observer.Observe('Option', Cells.Big('Option', X));
        Observer.Observe('Enum', Cells.Big('Enum', X));
        Observer.Observe('Date', Cells.Big('Date', X));
        Observer.Observe('Time', Cells.Big('Time', X));
        Observer.Observe('DateTime', Cells.Big('DateTime', X));
        Observer.Observe('Guid', Cells.Big('Guid', X));
        Observer.Observe('Code', Cells.Big('Code', X));
        Observer.Observe('Text', Cells.Big('Text', X));
        Observer.Expect('Integer', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('BigInteger', 'ok: 5000000000');
        Observer.Expect('Decimal', 'ok: 5,000,000,000 / ok: 5000000000');
        Observer.Expect('Duration', 'ok: 57 days 20 hours 53 minutes 20 seconds / ok: P57DT20H53M20.0S');
        Observer.Expect('Boolean', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('Option', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('Enum', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''5000000000'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "5000000000" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "5000000000" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "5000000000" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavBigInteger, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 5000000000');
        Observer.Expect('Text', 'ok: 5000000000');
        Observer.Verify();
    end;

    [Test]
    procedure Dec0_IntoEveryFieldType()
    // CLAIM: the Decimal 0 converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises for
    //   Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Decimal;
    begin
        Initialize();
        X := 0;
        Observer.Observe('Integer', Cells.Dec('Integer', X));
        Observer.Observe('BigInteger', Cells.Dec('BigInteger', X));
        Observer.Observe('Decimal', Cells.Dec('Decimal', X));
        Observer.Observe('Duration', Cells.Dec('Duration', X));
        Observer.Observe('Boolean', Cells.Dec('Boolean', X));
        Observer.Observe('Option', Cells.Dec('Option', X));
        Observer.Observe('Enum', Cells.Dec('Enum', X));
        Observer.Observe('Date', Cells.Dec('Date', X));
        Observer.Observe('Time', Cells.Dec('Time', X));
        Observer.Observe('DateTime', Cells.Dec('DateTime', X));
        Observer.Observe('Guid', Cells.Dec('Guid', X));
        Observer.Observe('Code', Cells.Dec('Code', X));
        Observer.Observe('Text', Cells.Dec('Text', X));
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
        Observer.Expect('Guid', 'E: The value "0" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavDecimal, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 0');
        Observer.Expect('Text', 'ok: 0');
        Observer.Verify();
    end;

    [Test]
    procedure Dec2_IntoEveryFieldType()
    // CLAIM: the Decimal 2 converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises for
    //   Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Decimal;
    begin
        Initialize();
        X := 2;
        Observer.Observe('Integer', Cells.Dec('Integer', X));
        Observer.Observe('BigInteger', Cells.Dec('BigInteger', X));
        Observer.Observe('Decimal', Cells.Dec('Decimal', X));
        Observer.Observe('Duration', Cells.Dec('Duration', X));
        Observer.Observe('Boolean', Cells.Dec('Boolean', X));
        Observer.Observe('Option', Cells.Dec('Option', X));
        Observer.Observe('Enum', Cells.Dec('Enum', X));
        Observer.Observe('Date', Cells.Dec('Date', X));
        Observer.Observe('Time', Cells.Dec('Time', X));
        Observer.Observe('DateTime', Cells.Dec('DateTime', X));
        Observer.Observe('Guid', Cells.Dec('Guid', X));
        Observer.Observe('Code', Cells.Dec('Code', X));
        Observer.Observe('Text', Cells.Dec('Text', X));
        Observer.Expect('Integer', 'ok: 2');
        Observer.Expect('BigInteger', 'ok: 2');
        Observer.Expect('Decimal', 'ok: 2');
        Observer.Expect('Duration', 'ok: 2 milliseconds / ok: P0DT0H0M0.002S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: Active / ok: 2');
        Observer.Expect('Enum', 'ok: Active / ok: 2');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''2'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "2" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "2" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "2" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavDecimal, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 2');
        Observer.Expect('Text', 'ok: 2');
        Observer.Verify();
    end;

    [Test]
    procedure Dec31_IntoEveryFieldType()
    // CLAIM: the Decimal 31 converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises for
    //   Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Decimal;
    begin
        Initialize();
        X := 31;
        Observer.Observe('Integer', Cells.Dec('Integer', X));
        Observer.Observe('BigInteger', Cells.Dec('BigInteger', X));
        Observer.Observe('Decimal', Cells.Dec('Decimal', X));
        Observer.Observe('Duration', Cells.Dec('Duration', X));
        Observer.Observe('Boolean', Cells.Dec('Boolean', X));
        Observer.Observe('Option', Cells.Dec('Option', X));
        Observer.Observe('Enum', Cells.Dec('Enum', X));
        Observer.Observe('Date', Cells.Dec('Date', X));
        Observer.Observe('Time', Cells.Dec('Time', X));
        Observer.Observe('DateTime', Cells.Dec('DateTime', X));
        Observer.Observe('Guid', Cells.Dec('Guid', X));
        Observer.Observe('Code', Cells.Dec('Code', X));
        Observer.Observe('Text', Cells.Dec('Text', X));
        Observer.Expect('Integer', 'ok: 31');
        Observer.Expect('BigInteger', 'ok: 31');
        Observer.Expect('Decimal', 'ok: 31');
        Observer.Expect('Duration', 'ok: 31 milliseconds / ok: P0DT0H0M0.031S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: 31');
        Observer.Expect('Enum', 'ok: 31');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''31'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "31" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "31" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "31" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavDecimal, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 31');
        Observer.Expect('Text', 'ok: 31');
        Observer.Verify();
    end;

    [Test]
    procedure DecHalf_IntoEveryFieldType()
    // CLAIM: the Decimal 0.5 converts into Decimal, Code, Text; it raises for Integer, BigInteger, Duration, Boolean, Option,
    //   Enum, Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Decimal;
    begin
        Initialize();
        X := 0.5;
        Observer.Observe('Integer', Cells.Dec('Integer', X));
        Observer.Observe('BigInteger', Cells.Dec('BigInteger', X));
        Observer.Observe('Decimal', Cells.Dec('Decimal', X));
        Observer.Observe('Duration', Cells.Dec('Duration', X));
        Observer.Observe('Boolean', Cells.Dec('Boolean', X));
        Observer.Observe('Option', Cells.Dec('Option', X));
        Observer.Observe('Enum', Cells.Dec('Enum', X));
        Observer.Observe('Date', Cells.Dec('Date', X));
        Observer.Observe('Time', Cells.Dec('Time', X));
        Observer.Observe('DateTime', Cells.Dec('DateTime', X));
        Observer.Observe('Guid', Cells.Dec('Guid', X));
        Observer.Observe('Code', Cells.Dec('Code', X));
        Observer.Observe('Text', Cells.Dec('Text', X));
        Observer.Expect('Integer', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 0.5 to System.Int32. | ConversionCast');
        Observer.Expect('BigInteger', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 0.5 to System.Int64. | ConversionCast');
        Observer.Expect('Decimal', 'ok: 0.5');
        Observer.Expect('Duration', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 0.5 to System.Int64. | ConversionCast');
        Observer.Expect('Boolean', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 0.5 to System.Int32. | ConversionCast');
        Observer.Expect('Option', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 0.5 to System.Int32. | ConversionCast');
        Observer.Expect('Enum', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 0.5 to System.Int32. | ConversionCast');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''0.5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "0.5" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "0.5" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "0.5" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavDecimal, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 0.5');
        Observer.Expect('Text', 'ok: 0.5');
        Observer.Verify();
    end;

    [Test]
    procedure DecMinus1Half_IntoEveryFieldType()
    // CLAIM: the Decimal -1.5 converts into Decimal, Code, Text; it raises for Integer, BigInteger, Duration, Boolean, Option,
    //   Enum, Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Decimal;
    begin
        Initialize();
        X := -1.5;
        Observer.Observe('Integer', Cells.Dec('Integer', X));
        Observer.Observe('BigInteger', Cells.Dec('BigInteger', X));
        Observer.Observe('Decimal', Cells.Dec('Decimal', X));
        Observer.Observe('Duration', Cells.Dec('Duration', X));
        Observer.Observe('Boolean', Cells.Dec('Boolean', X));
        Observer.Observe('Option', Cells.Dec('Option', X));
        Observer.Observe('Enum', Cells.Dec('Enum', X));
        Observer.Observe('Date', Cells.Dec('Date', X));
        Observer.Observe('Time', Cells.Dec('Time', X));
        Observer.Observe('DateTime', Cells.Dec('DateTime', X));
        Observer.Observe('Guid', Cells.Dec('Guid', X));
        Observer.Observe('Code', Cells.Dec('Code', X));
        Observer.Observe('Text', Cells.Dec('Text', X));
        Observer.Expect('Integer', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value -1.5 to System.Int32. | ConversionCast');
        Observer.Expect('BigInteger', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value -1.5 to System.Int64. | ConversionCast');
        Observer.Expect('Decimal', 'ok: -1.5');
        Observer.Expect('Duration', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value -1.5 to System.Int64. | ConversionCast');
        Observer.Expect('Boolean', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value -1.5 to System.Int32. | ConversionCast');
        Observer.Expect('Option', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value -1.5 to System.Int32. | ConversionCast');
        Observer.Expect('Enum', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value -1.5 to System.Int32. | ConversionCast');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''-1.5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "-1.5" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "-1.5" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "-1.5" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavDecimal, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: -1.5');
        Observer.Expect('Text', 'ok: -1.5');
        Observer.Verify();
    end;

    [Test]
    procedure Dec1000_IntoEveryFieldType()
    // CLAIM: the Decimal 1000 converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises
    //   for Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Decimal;
    begin
        Initialize();
        X := 1000;
        Observer.Observe('Integer', Cells.Dec('Integer', X));
        Observer.Observe('BigInteger', Cells.Dec('BigInteger', X));
        Observer.Observe('Decimal', Cells.Dec('Decimal', X));
        Observer.Observe('Duration', Cells.Dec('Duration', X));
        Observer.Observe('Boolean', Cells.Dec('Boolean', X));
        Observer.Observe('Option', Cells.Dec('Option', X));
        Observer.Observe('Enum', Cells.Dec('Enum', X));
        Observer.Observe('Date', Cells.Dec('Date', X));
        Observer.Observe('Time', Cells.Dec('Time', X));
        Observer.Observe('DateTime', Cells.Dec('DateTime', X));
        Observer.Observe('Guid', Cells.Dec('Guid', X));
        Observer.Observe('Code', Cells.Dec('Code', X));
        Observer.Observe('Text', Cells.Dec('Text', X));
        Observer.Expect('Integer', 'ok: 1000');
        Observer.Expect('BigInteger', 'ok: 1000');
        Observer.Expect('Decimal', 'ok: 1,000 / ok: 1000');
        Observer.Expect('Duration', 'ok: 1 second / ok: P0DT0H0M1.0S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: 1000');
        Observer.Expect('Enum', 'ok: 1000');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''1,000'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "1,000" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "1,000" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "1,000" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavDecimal, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 1,000');
        Observer.Expect('Text', 'ok: 1,000');
        Observer.Verify();
    end;

    [Test]
    procedure Dec1000Half_IntoEveryFieldType()
    // CLAIM: the Decimal 1000.5 converts into Decimal, Code, Text; it raises for Integer, BigInteger, Duration, Boolean, Option,
    //   Enum, Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Decimal;
    begin
        Initialize();
        X := 1000.5;
        Observer.Observe('Integer', Cells.Dec('Integer', X));
        Observer.Observe('BigInteger', Cells.Dec('BigInteger', X));
        Observer.Observe('Decimal', Cells.Dec('Decimal', X));
        Observer.Observe('Duration', Cells.Dec('Duration', X));
        Observer.Observe('Boolean', Cells.Dec('Boolean', X));
        Observer.Observe('Option', Cells.Dec('Option', X));
        Observer.Observe('Enum', Cells.Dec('Enum', X));
        Observer.Observe('Date', Cells.Dec('Date', X));
        Observer.Observe('Time', Cells.Dec('Time', X));
        Observer.Observe('DateTime', Cells.Dec('DateTime', X));
        Observer.Observe('Guid', Cells.Dec('Guid', X));
        Observer.Observe('Code', Cells.Dec('Code', X));
        Observer.Observe('Text', Cells.Dec('Text', X));
        Observer.Expect('Integer', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1000.5 to System.Int32. | ConversionCast');
        Observer.Expect('BigInteger', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1000.5 to System.Int64. | ConversionCast');
        Observer.Expect('Decimal', 'ok: 1,000.5 / ok: 1000.5');
        Observer.Expect('Duration', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1000.5 to System.Int64. | ConversionCast');
        Observer.Expect('Boolean', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1000.5 to System.Int32. | ConversionCast');
        Observer.Expect('Option', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1000.5 to System.Int32. | ConversionCast');
        Observer.Expect('Enum', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1000.5 to System.Int32. | ConversionCast');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''1,000.5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "1,000.5" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "1,000.5" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "1,000.5" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavDecimal, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 1,000.5');
        Observer.Expect('Text', 'ok: 1,000.5');
        Observer.Verify();
    end;

    [Test]
    procedure DecTwoPoint50_IntoEveryFieldType()
    // CLAIM: the Decimal 2.50 converts into Decimal, Code, Text; it raises for Integer, BigInteger, Duration, Boolean, Option,
    //   Enum, Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Decimal;
    begin
        Initialize();
        X := 2.50;
        Observer.Observe('Integer', Cells.Dec('Integer', X));
        Observer.Observe('BigInteger', Cells.Dec('BigInteger', X));
        Observer.Observe('Decimal', Cells.Dec('Decimal', X));
        Observer.Observe('Duration', Cells.Dec('Duration', X));
        Observer.Observe('Boolean', Cells.Dec('Boolean', X));
        Observer.Observe('Option', Cells.Dec('Option', X));
        Observer.Observe('Enum', Cells.Dec('Enum', X));
        Observer.Observe('Date', Cells.Dec('Date', X));
        Observer.Observe('Time', Cells.Dec('Time', X));
        Observer.Observe('DateTime', Cells.Dec('DateTime', X));
        Observer.Observe('Guid', Cells.Dec('Guid', X));
        Observer.Observe('Code', Cells.Dec('Code', X));
        Observer.Observe('Text', Cells.Dec('Text', X));
        Observer.Expect('Integer', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 2.50 to System.Int32. | ConversionCast');
        Observer.Expect('BigInteger', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 2.50 to System.Int64. | ConversionCast');
        Observer.Expect('Decimal', 'ok: 2.5');
        Observer.Expect('Duration', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 2.50 to System.Int64. | ConversionCast');
        Observer.Expect('Boolean', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 2.50 to System.Int32. | ConversionCast');
        Observer.Expect('Option', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 2.50 to System.Int32. | ConversionCast');
        Observer.Expect('Enum', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 2.50 to System.Int32. | ConversionCast');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''2.5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "2.5" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "2.5" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "2.5" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavDecimal, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 2.5');
        Observer.Expect('Text', 'ok: 2.5');
        Observer.Verify();
    end;

    [Test]
    procedure Dec3Billion_IntoEveryFieldType()
    // CLAIM: the Decimal 3000000000.0 converts into BigInteger, Decimal, Duration, Code, Text; it raises for Integer, Boolean,
    //   Option, Enum, Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Decimal;
    begin
        Initialize();
        X := 3000000000.0;
        Observer.Observe('Integer', Cells.Dec('Integer', X));
        Observer.Observe('BigInteger', Cells.Dec('BigInteger', X));
        Observer.Observe('Decimal', Cells.Dec('Decimal', X));
        Observer.Observe('Duration', Cells.Dec('Duration', X));
        Observer.Observe('Boolean', Cells.Dec('Boolean', X));
        Observer.Observe('Option', Cells.Dec('Option', X));
        Observer.Observe('Enum', Cells.Dec('Enum', X));
        Observer.Observe('Date', Cells.Dec('Date', X));
        Observer.Observe('Time', Cells.Dec('Time', X));
        Observer.Observe('DateTime', Cells.Dec('DateTime', X));
        Observer.Observe('Guid', Cells.Dec('Guid', X));
        Observer.Observe('Code', Cells.Dec('Code', X));
        Observer.Observe('Text', Cells.Dec('Text', X));
        Observer.Expect('Integer', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32. | ConversionCast');
        Observer.Expect('BigInteger', 'ok: 3000000000');
        Observer.Expect('Decimal', 'ok: 3,000,000,000 / ok: 3000000000');
        Observer.Expect('Duration', 'ok: 34 days 17 hours 20 minutes / ok: P34DT17H20M0.0S');
        Observer.Expect('Boolean', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32. | ConversionCast');
        Observer.Expect('Option', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32. | ConversionCast');
        Observer.Expect('Enum', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32. | ConversionCast');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''3,000,000,000'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "3,000,000,000" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "3,000,000,000" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "3,000,000,000" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavDecimal, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 3,000,000,000');
        Observer.Expect('Text', 'ok: 3,000,000,000');
        Observer.Verify();
    end;

    [Test]
    procedure Dur1500_IntoEveryFieldType()
    // CLAIM: the Duration 1500 converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Text; it raises for
    //   Date, Time, DateTime, Guid, Code.
    var
        Observer: Codeunit "Probe Observer";
        X: Duration;
    begin
        Initialize();
        X := 1500;
        Observer.Observe('Integer', Cells.Dur('Integer', X));
        Observer.Observe('BigInteger', Cells.Dur('BigInteger', X));
        Observer.Observe('Decimal', Cells.Dur('Decimal', X));
        Observer.Observe('Duration', Cells.Dur('Duration', X));
        Observer.Observe('Boolean', Cells.Dur('Boolean', X));
        Observer.Observe('Option', Cells.Dur('Option', X));
        Observer.Observe('Enum', Cells.Dur('Enum', X));
        Observer.Observe('Date', Cells.Dur('Date', X));
        Observer.Observe('Time', Cells.Dur('Time', X));
        Observer.Observe('DateTime', Cells.Dur('DateTime', X));
        Observer.Observe('Guid', Cells.Dur('Guid', X));
        Observer.Observe('Code', Cells.Dur('Code', X));
        Observer.Observe('Text', Cells.Dur('Text', X));
        Observer.Expect('Integer', 'ok: 1500');
        Observer.Expect('BigInteger', 'ok: 1500');
        Observer.Expect('Decimal', 'ok: 1,500 / ok: 1500');
        Observer.Expect('Duration', 'ok: 1 second 500 milliseconds / ok: P0DT0H0M1.5S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: 1500');
        Observer.Expect('Enum', 'ok: 1500');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''1 second 500 milliseconds'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "1 second 500 milliseconds" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "1 second 500 milliseconds" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "1 second 500 milliseconds" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDuration to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDuration to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDuration to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavDuration, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'E: The length of the string is 25, but it must be less than or equal to 20 characters. Value: 1 second 500 milliseconds | StringLengthExceeded');
        Observer.Expect('Text', 'ok: 1 second 500 milliseconds');
        Observer.Verify();
    end;

    [Test]
    procedure Dur0_IntoEveryFieldType()
    // CLAIM: the Duration 0 converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises for
    //   Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Duration;
    begin
        Initialize();
        X := 0;
        Observer.Observe('Integer', Cells.Dur('Integer', X));
        Observer.Observe('BigInteger', Cells.Dur('BigInteger', X));
        Observer.Observe('Decimal', Cells.Dur('Decimal', X));
        Observer.Observe('Duration', Cells.Dur('Duration', X));
        Observer.Observe('Boolean', Cells.Dur('Boolean', X));
        Observer.Observe('Option', Cells.Dur('Option', X));
        Observer.Observe('Enum', Cells.Dur('Enum', X));
        Observer.Observe('Date', Cells.Dur('Date', X));
        Observer.Observe('Time', Cells.Dur('Time', X));
        Observer.Observe('DateTime', Cells.Dur('DateTime', X));
        Observer.Observe('Guid', Cells.Dur('Guid', X));
        Observer.Observe('Code', Cells.Dur('Code', X));
        Observer.Observe('Text', Cells.Dur('Text', X));
        Observer.Expect('Integer', 'ok: 0');
        Observer.Expect('BigInteger', 'ok: 0');
        Observer.Expect('Decimal', 'ok: 0');
        Observer.Expect('Duration', 'ok: '''' / ok: P0DT0H0M0.0S');
        Observer.Expect('Boolean', 'ok: No / ok: false');
        Observer.Expect('Option', 'ok: '' '' / ok: 0');
        Observer.Expect('Enum', 'ok: '' '' / ok: 0');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date '''' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDuration to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDuration to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDuration to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavDuration, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: '''' / ok: ');
        Observer.Expect('Text', 'ok: '''' / ok: ');
        Observer.Verify();
    end;

    [Test]
    procedure Dur31_IntoEveryFieldType()
    // CLAIM: the Duration 31 converts into Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text; it raises
    //   for Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Duration;
    begin
        Initialize();
        X := 31;
        Observer.Observe('Integer', Cells.Dur('Integer', X));
        Observer.Observe('BigInteger', Cells.Dur('BigInteger', X));
        Observer.Observe('Decimal', Cells.Dur('Decimal', X));
        Observer.Observe('Duration', Cells.Dur('Duration', X));
        Observer.Observe('Boolean', Cells.Dur('Boolean', X));
        Observer.Observe('Option', Cells.Dur('Option', X));
        Observer.Observe('Enum', Cells.Dur('Enum', X));
        Observer.Observe('Date', Cells.Dur('Date', X));
        Observer.Observe('Time', Cells.Dur('Time', X));
        Observer.Observe('DateTime', Cells.Dur('DateTime', X));
        Observer.Observe('Guid', Cells.Dur('Guid', X));
        Observer.Observe('Code', Cells.Dur('Code', X));
        Observer.Observe('Text', Cells.Dur('Text', X));
        Observer.Expect('Integer', 'ok: 31');
        Observer.Expect('BigInteger', 'ok: 31');
        Observer.Expect('Decimal', 'ok: 31');
        Observer.Expect('Duration', 'ok: 31 milliseconds / ok: P0DT0H0M0.031S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: 31');
        Observer.Expect('Enum', 'ok: 31');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''31 milliseconds'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "31 milliseconds" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "31 milliseconds" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "31 milliseconds" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDuration to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDuration to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDuration to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavDuration, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 31 MILLISECONDS');
        Observer.Expect('Text', 'ok: 31 milliseconds');
        Observer.Verify();
    end;

    [Test]
    procedure Dur5000000000_IntoEveryFieldType()
    // CLAIM: the Duration 5000000000L converts into BigInteger, Decimal, Duration, Text; it raises for Integer, Boolean, Option,
    //   Enum, Date, Time, DateTime, Guid, Code.
    var
        Observer: Codeunit "Probe Observer";
        X: Duration;
    begin
        Initialize();
        X := 5000000000L;
        Observer.Observe('Integer', Cells.Dur('Integer', X));
        Observer.Observe('BigInteger', Cells.Dur('BigInteger', X));
        Observer.Observe('Decimal', Cells.Dur('Decimal', X));
        Observer.Observe('Duration', Cells.Dur('Duration', X));
        Observer.Observe('Boolean', Cells.Dur('Boolean', X));
        Observer.Observe('Option', Cells.Dur('Option', X));
        Observer.Observe('Enum', Cells.Dur('Enum', X));
        Observer.Observe('Date', Cells.Dur('Date', X));
        Observer.Observe('Time', Cells.Dur('Time', X));
        Observer.Observe('DateTime', Cells.Dur('DateTime', X));
        Observer.Observe('Guid', Cells.Dur('Guid', X));
        Observer.Observe('Code', Cells.Dur('Code', X));
        Observer.Observe('Text', Cells.Dur('Text', X));
        Observer.Expect('Integer', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('BigInteger', 'ok: 5000000000');
        Observer.Expect('Decimal', 'ok: 5,000,000,000 / ok: 5000000000');
        Observer.Expect('Duration', 'ok: 57 days 20 hours 53 minutes 20 seconds / ok: P57DT20H53M20.0S');
        Observer.Expect('Boolean', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('Option', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('Enum', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''57 days 20 hours 53 minutes 20 seconds'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "57 days 20 hours 53 minutes 20 seconds" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "57 days 20 hours 53 minutes 20 seconds" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "57 days 20 hours 53 minutes 20 seconds" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDuration to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDuration to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDuration to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavDuration, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'E: The length of the string is 38, but it must be less than or equal to 20 characters. Value: 57 days 20 hours 53 minutes 20 seconds | StringLengthExceeded');
        Observer.Expect('Text', 'ok: 57 days 20 hours 53 minutes 20 seconds');
        Observer.Verify();
    end;

    [Test]
    procedure DecOverBig_IntoEveryNumberFieldType()
    // CLAIM: a whole Decimal beyond Int64 raises the ConversionCast error of the .NET type the field reads.
    var
        Observer: Codeunit "Probe Observer";
        X: Decimal;
    begin
        Initialize();
        X := 99999999999999999999.0;
        Observer.Observe('Integer', Cells.Dec('Integer', X));
        Observer.Observe('BigInteger', Cells.Dec('BigInteger', X));
        Observer.Observe('Duration', Cells.Dec('Duration', X));
        Observer.Observe('Boolean', Cells.Dec('Boolean', X));
        Observer.Observe('Option', Cells.Dec('Option', X));
        Observer.Observe('Enum', Cells.Dec('Enum', X));
        Observer.Expect('Integer', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 100000000000000000000 to System.Int32. | ConversionCast');
        Observer.Expect('BigInteger', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 100000000000000000000 to System.Int64. | ConversionCast');
        Observer.Expect('Duration', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 100000000000000000000 to System.Int64. | ConversionCast');
        Observer.Expect('Boolean', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 100000000000000000000 to System.Int32. | ConversionCast');
        Observer.Expect('Option', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 100000000000000000000 to System.Int32. | ConversionCast');
        Observer.Expect('Enum', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 100000000000000000000 to System.Int32. | ConversionCast');
        Observer.Verify();
    end;
}
