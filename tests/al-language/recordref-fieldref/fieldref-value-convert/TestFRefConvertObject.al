// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: ALT Universal (60000), ALT Status (60009), Probe Observer (69160); own table "REC FRef Convert More Row"
// BC versions: 27.5+
// Area: what "REC FRef Convert Number/Kind/Text Tests" left open for a value given to a FieldRef of another type.
//   Object_: a DateFormula and a RecordId into every field type. IntoObject_: a value of every type into a DateFormula, a RecordId and
//   an Option field whose members are no plain words. Edge_: the Time 000000T and the largest numbers. Number_: number texts of more than
//   15 digits or with odd separators. Member_: texts beside the names of Option members, under 1033 and 1031. TwoValues_ and
//   RecordCalls_: the same values in calls with two values and in Record calls with a Variant.
// Not covered: the largest BigInteger and a text of 16 or more digits into a Decimal field, and the largest BigInteger into a Duration
//   field: BC ends the test with an error that a TryFunction does not catch. For a RecordId field, the DateFormula <1D>, the Decimal 2.5
//   and the Duration 1500: BC reads them as a table of the Base Application, which depends on the installed apps.
// An observation reads "<filter> / <value>": GetFilter() after the two filter calls, Format(Value, 0, 9) after the two writes. Only one
//   part means that all eight calls agree. " ~ " starts a call that differs: r SetRange, f SetFilter, v Value, d Validate; t typed,
//   v Variant. "E: " starts an error text, with its code behind " | ".
// Measured on BC 28.5 (build 28.5.54976.60678) and BC 27.5 (build 27.5.54899.60456); every reading is asserted verbatim.

// local object: helper codeunit "REC FRef Convert More Cells" holds the calls three test codeunits share.
codeunit 96166 "REC FRef Convert Object Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cells: Codeunit "REC FRef Convert More Cells";

    local procedure Initialize()
    var
        Cleanup: Codeunit "ALTFixtureCleanup";
    begin
        Cleanup.Initialize();
    end;

    [Test]
    procedure Object_DfmOneDay()
    // CLAIM: the DateFormula <1D> given to a field of every type: it converts for Code, Text, DateFormula. It raises for Integer,
    //   BigInteger, Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid, Members. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: DateFormula;
    begin
        Initialize();
        Evaluate(X, '<1D>');
        Observer.Observe('Integer', Cells.Cell('Integer', 'Dfm', X));
        Observer.Observe('BigInteger', Cells.Cell('BigInteger', 'Dfm', X));
        Observer.Observe('Decimal', Cells.Cell('Decimal', 'Dfm', X));
        Observer.Observe('Duration', Cells.Cell('Duration', 'Dfm', X));
        Observer.Observe('Boolean', Cells.Cell('Boolean', 'Dfm', X));
        Observer.Observe('Option', Cells.Cell('Option', 'Dfm', X));
        Observer.Observe('Enum', Cells.Cell('Enum', 'Dfm', X));
        Observer.Observe('Date', Cells.Cell('Date', 'Dfm', X));
        Observer.Observe('Time', Cells.Cell('Time', 'Dfm', X));
        Observer.Observe('DateTime', Cells.Cell('DateTime', 'Dfm', X));
        Observer.Observe('Guid', Cells.Cell('Guid', 'Dfm', X));
        Observer.Observe('Code', Cells.Cell('Code', 'Dfm', X));
        Observer.Observe('Text', Cells.Cell('Text', 'Dfm', X));
        Observer.Observe('DateFormula', Cells.Cell('DateFormula', 'Dfm', X));
        Observer.Observe('Members', Cells.Cell('Members', 'Dfm', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "1D" can''t be evaluated into type Integer. | Evaluate:Conversion');
        Observer.Expect('BigInteger', 'E: The value "1D" can''t be evaluated into type BigInteger. | Evaluate:Conversion');
        Observer.Expect('Decimal', 'E: The value "1D" can''t be evaluated into type Decimal. | Evaluate:Conversion');
        Observer.Expect('Duration', 'E: The value "1D" can''t be evaluated into type Duration. | Evaluate:Conversion');
        Observer.Expect('Boolean', 'E: The value "1D" can''t be evaluated into type Boolean. | Evaluate:Conversion');
        Observer.Expect('Option', 'E: The value "1D" can''t be evaluated into type Option. | Evaluate:Conversion');
        Observer.Expect('Enum', 'E: The value "1D" can''t be evaluated into type Option. | Evaluate:Conversion');
        Observer.Expect('Date', 'E: The format of the Date ''1D'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "1D" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "1D" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "1D" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "1D" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "1D" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "1D" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.Int32. | Conversion');
        Observer.Expect('BigInteger', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.Int32. | Conversion');
        Observer.Expect('Decimal', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.Int32. | Conversion');
        Observer.Expect('Duration', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.Int32. | Conversion');
        Observer.Expect('Boolean', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.Int32. | Conversion');
        Observer.Expect('Option', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.Int32. | Conversion');
        Observer.Expect('Enum', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.Int32. | Conversion');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 1D');
        Observer.Expect('Text', 'ok: 1D');
        Observer.Expect('DateFormula', 'ok: 1D');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Members', 'E: The value "1D" can''t be evaluated into type Option. | Evaluate:Conversion');
#else
        Observer.Expect('Members', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.Int32. | Conversion');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Object_DfmMonthEnd()
    // CLAIM: the DateFormula <CM+1M-1D> given to a field of every type: it converts for Code, Text, DateFormula. It raises for
    //   Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid, RecordId, Members. The calls
    //   differ for Guid, RecordId.
    var
        Observer: Codeunit "Probe Observer";
        X: DateFormula;
    begin
        Initialize();
        Evaluate(X, '<CM+1M-1D>');
        Observer.Observe('Integer', Cells.Cell('Integer', 'Dfm', X));
        Observer.Observe('BigInteger', Cells.Cell('BigInteger', 'Dfm', X));
        Observer.Observe('Decimal', Cells.Cell('Decimal', 'Dfm', X));
        Observer.Observe('Duration', Cells.Cell('Duration', 'Dfm', X));
        Observer.Observe('Boolean', Cells.Cell('Boolean', 'Dfm', X));
        Observer.Observe('Option', Cells.Cell('Option', 'Dfm', X));
        Observer.Observe('Enum', Cells.Cell('Enum', 'Dfm', X));
        Observer.Observe('Date', Cells.Cell('Date', 'Dfm', X));
        Observer.Observe('Time', Cells.Cell('Time', 'Dfm', X));
        Observer.Observe('DateTime', Cells.Cell('DateTime', 'Dfm', X));
        Observer.Observe('Guid', Cells.Cell('Guid', 'Dfm', X));
        Observer.Observe('Code', Cells.Cell('Code', 'Dfm', X));
        Observer.Observe('Text', Cells.Cell('Text', 'Dfm', X));
        Observer.Observe('DateFormula', Cells.Cell('DateFormula', 'Dfm', X));
        Observer.Observe('RecordId', Cells.Cell('RecordId', 'Dfm', X));
        Observer.Observe('Members', Cells.Cell('Members', 'Dfm', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "CM+1M-1D" can''t be evaluated into type Integer. | Evaluate:Conversion');
        Observer.Expect('BigInteger', 'E: The value "CM+1M-1D" can''t be evaluated into type BigInteger. | Evaluate:Conversion');
        Observer.Expect('Decimal', 'E: The value "CM+1M-1D" can''t be evaluated into type Decimal. | Evaluate:Conversion');
        Observer.Expect('Duration', 'E: The value "CM+1M-1D" can''t be evaluated into type Duration. | Evaluate:Conversion');
        Observer.Expect('Boolean', 'E: The value "CM+1M-1D" can''t be evaluated into type Boolean. | Evaluate:Conversion');
        Observer.Expect('Option', 'E: The value "CM+1M-1D" can''t be evaluated into type Option. | Evaluate:Conversion');
        Observer.Expect('Enum', 'E: The value "CM+1M-1D" can''t be evaluated into type Option. | Evaluate:Conversion');
        Observer.Expect('Date', 'E: The format of the Date ''CM+1M-1D'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "CM+1M-1D" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "CM+1M-1D" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "CM+1M-1D" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "CM+1M-1D" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "CM+1M-1D" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "CM+1M-1D" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.Int32. | Conversion');
        Observer.Expect('BigInteger', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.Int32. | Conversion');
        Observer.Expect('Decimal', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.Int32. | Conversion');
        Observer.Expect('Duration', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.Int32. | Conversion');
        Observer.Expect('Boolean', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.Int32. | Conversion');
        Observer.Expect('Option', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.Int32. | Conversion');
        Observer.Expect('Enum', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.Int32. | Conversion');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: CM+1M-1D');
        Observer.Expect('Text', 'ok: CM+1M-1D');
        Observer.Expect('DateFormula', 'ok: CM+1M-1D');
        Observer.Expect('RecordId', 'E: Cannot create the specified RecordId of length 32 for table 824902913 because it is invalid. | NDBCS:BadCSideData ~ ft E: Cannot create the specified RecordId of length 32 for table 824902913 because it is invalid. | Filter:CSideData ~ fv E: Cannot create the specified RecordId of length 32 for table 824902913 because it is invalid. | Filter:CSideData');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Members', 'E: The value "CM+1M-1D" can''t be evaluated into type Option. | Evaluate:Conversion');
#else
        Observer.Expect('Members', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.Int32. | Conversion');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Object_DfmBlank()
    // CLAIM: the DateFormula without a value given to a field of every type: it converts for Code, Text, DateFormula, RecordId. It
    //   raises for Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid, Members. The calls
    //   differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: DateFormula;
    begin
        Initialize();
        Observer.Observe('Integer', Cells.Cell('Integer', 'Dfm', X));
        Observer.Observe('BigInteger', Cells.Cell('BigInteger', 'Dfm', X));
        Observer.Observe('Decimal', Cells.Cell('Decimal', 'Dfm', X));
        Observer.Observe('Duration', Cells.Cell('Duration', 'Dfm', X));
        Observer.Observe('Boolean', Cells.Cell('Boolean', 'Dfm', X));
        Observer.Observe('Option', Cells.Cell('Option', 'Dfm', X));
        Observer.Observe('Enum', Cells.Cell('Enum', 'Dfm', X));
        Observer.Observe('Date', Cells.Cell('Date', 'Dfm', X));
        Observer.Observe('Time', Cells.Cell('Time', 'Dfm', X));
        Observer.Observe('DateTime', Cells.Cell('DateTime', 'Dfm', X));
        Observer.Observe('Guid', Cells.Cell('Guid', 'Dfm', X));
        Observer.Observe('Code', Cells.Cell('Code', 'Dfm', X));
        Observer.Observe('Text', Cells.Cell('Text', 'Dfm', X));
        Observer.Observe('DateFormula', Cells.Cell('DateFormula', 'Dfm', X));
        Observer.Observe('RecordId', Cells.Cell('RecordId', 'Dfm', X));
        Observer.Observe('Members', Cells.Cell('Members', 'Dfm', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "" can''t be evaluated into type Integer. | Evaluate:Conversion');
        Observer.Expect('BigInteger', 'E: The value "" can''t be evaluated into type BigInteger. | Evaluate:Conversion');
        Observer.Expect('Decimal', 'E: The value "" can''t be evaluated into type Decimal. | Evaluate:Conversion');
        Observer.Expect('Duration', 'E: The value "" can''t be evaluated into type Duration. | Evaluate:Conversion');
        Observer.Expect('Boolean', 'E: The value "" can''t be evaluated into type Boolean. | Evaluate:Conversion');
        Observer.Expect('Option', 'E: The value "" can''t be evaluated into type Option. | Evaluate:Conversion');
        Observer.Expect('Enum', 'E: The value "" can''t be evaluated into type Option. | Evaluate:Conversion');
        Observer.Expect('Date', 'E: The format of the Date '''' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.Int32. | Conversion');
        Observer.Expect('BigInteger', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.Int32. | Conversion');
        Observer.Expect('Decimal', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.Int32. | Conversion');
        Observer.Expect('Duration', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.Int32. | Conversion');
        Observer.Expect('Boolean', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.Int32. | Conversion');
        Observer.Expect('Option', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.Int32. | Conversion');
        Observer.Expect('Enum', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.Int32. | Conversion');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: '''' / ok: ');
        Observer.Expect('Text', 'ok: '''' / ok: ');
        Observer.Expect('DateFormula', 'ok: '''' / ok: ');
        Observer.Expect('RecordId', 'ok: '''' / ok: ');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Members', 'E: The value "" can''t be evaluated into type Option. | Evaluate:Conversion');
#else
        Observer.Expect('Members', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.Int32. | Conversion');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Object_RidRow()
    // CLAIM: the RecordId of a row of ALT Universal given to a field of every type: it converts for Code, Text, DateFormula,
    //   RecordId. It raises for Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid,
    //   Members.
    var
        Observer: Codeunit "Probe Observer";
        X: RecordId;
    begin
        Initialize();
        X := Cells.RowId();
        Observer.Observe('Integer', Cells.Cell('Integer', 'Rid', X));
        Observer.Observe('BigInteger', Cells.Cell('BigInteger', 'Rid', X));
        Observer.Observe('Decimal', Cells.Cell('Decimal', 'Rid', X));
        Observer.Observe('Duration', Cells.Cell('Duration', 'Rid', X));
        Observer.Observe('Boolean', Cells.Cell('Boolean', 'Rid', X));
        Observer.Observe('Option', Cells.Cell('Option', 'Rid', X));
        Observer.Observe('Enum', Cells.Cell('Enum', 'Rid', X));
        Observer.Observe('Date', Cells.Cell('Date', 'Rid', X));
        Observer.Observe('Time', Cells.Cell('Time', 'Rid', X));
        Observer.Observe('DateTime', Cells.Cell('DateTime', 'Rid', X));
        Observer.Observe('Guid', Cells.Cell('Guid', 'Rid', X));
        Observer.Observe('Code', Cells.Cell('Code', 'Rid', X));
        Observer.Observe('Text', Cells.Cell('Text', 'Rid', X));
        Observer.Observe('DateFormula', Cells.Cell('DateFormula', 'Rid', X));
        Observer.Observe('RecordId', Cells.Cell('RecordId', 'Rid', X));
        Observer.Observe('Members', Cells.Cell('Members', 'Rid', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "ALT Universal: 7" can''t be evaluated into type Integer. | Evaluate:Conversion');
        Observer.Expect('BigInteger', 'E: The value "ALT Universal: 7" can''t be evaluated into type BigInteger. | Evaluate:Conversion');
        Observer.Expect('Decimal', 'E: The value "ALT Universal: 7" can''t be evaluated into type Decimal. | Evaluate:Conversion');
        Observer.Expect('Duration', 'E: The value "ALT Universal: 7" can''t be evaluated into type Duration. | Evaluate:Conversion');
        Observer.Expect('Boolean', 'E: The value "ALT Universal: 7" can''t be evaluated into type Boolean. | Evaluate:Conversion');
        Observer.Expect('Option', 'E: The value "ALT Universal: 7" can''t be evaluated into type Option. | Evaluate:Conversion');
        Observer.Expect('Enum', 'E: The value "ALT Universal: 7" can''t be evaluated into type Option. | Evaluate:Conversion');
        Observer.Expect('Date', 'E: The format of the Date ''ALT Universal: 7'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "ALT Universal: 7" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "ALT Universal: 7" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "ALT Universal: 7" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.Int32. | Conversion');
        Observer.Expect('BigInteger', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.Int32. | Conversion');
        Observer.Expect('Decimal', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.Int32. | Conversion');
        Observer.Expect('Duration', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.Int32. | Conversion');
        Observer.Expect('Boolean', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.Int32. | Conversion');
        Observer.Expect('Option', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.Int32. | Conversion');
        Observer.Expect('Enum', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.Int32. | Conversion');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavRecordId, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: ALT UNIVERSAL: 7');
        Observer.Expect('Text', 'ok: ALT Universal: 7');
        Observer.Expect('DateFormula', 'ok: `Ó');
        Observer.Expect('RecordId', 'ok: ALT Universal: 7');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Members', 'E: The value "ALT Universal: 7" can''t be evaluated into type Option. | Evaluate:Conversion');
#else
        Observer.Expect('Members', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.Int32. | Conversion');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Object_RidBlank()
    // CLAIM: the RecordId without a value given to a field of every type: it converts for Code, Text, DateFormula, RecordId. It
    //   raises for Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid, Members.
    var
        Observer: Codeunit "Probe Observer";
        X: RecordId;
    begin
        Initialize();
        Observer.Observe('Integer', Cells.Cell('Integer', 'Rid', X));
        Observer.Observe('BigInteger', Cells.Cell('BigInteger', 'Rid', X));
        Observer.Observe('Decimal', Cells.Cell('Decimal', 'Rid', X));
        Observer.Observe('Duration', Cells.Cell('Duration', 'Rid', X));
        Observer.Observe('Boolean', Cells.Cell('Boolean', 'Rid', X));
        Observer.Observe('Option', Cells.Cell('Option', 'Rid', X));
        Observer.Observe('Enum', Cells.Cell('Enum', 'Rid', X));
        Observer.Observe('Date', Cells.Cell('Date', 'Rid', X));
        Observer.Observe('Time', Cells.Cell('Time', 'Rid', X));
        Observer.Observe('DateTime', Cells.Cell('DateTime', 'Rid', X));
        Observer.Observe('Guid', Cells.Cell('Guid', 'Rid', X));
        Observer.Observe('Code', Cells.Cell('Code', 'Rid', X));
        Observer.Observe('Text', Cells.Cell('Text', 'Rid', X));
        Observer.Observe('DateFormula', Cells.Cell('DateFormula', 'Rid', X));
        Observer.Observe('RecordId', Cells.Cell('RecordId', 'Rid', X));
        Observer.Observe('Members', Cells.Cell('Members', 'Rid', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "" can''t be evaluated into type Integer. | Evaluate:Conversion');
        Observer.Expect('BigInteger', 'E: The value "" can''t be evaluated into type BigInteger. | Evaluate:Conversion');
        Observer.Expect('Decimal', 'E: The value "" can''t be evaluated into type Decimal. | Evaluate:Conversion');
        Observer.Expect('Duration', 'E: The value "" can''t be evaluated into type Duration. | Evaluate:Conversion');
        Observer.Expect('Boolean', 'E: The value "" can''t be evaluated into type Boolean. | Evaluate:Conversion');
        Observer.Expect('Option', 'E: The value "" can''t be evaluated into type Option. | Evaluate:Conversion');
        Observer.Expect('Enum', 'E: The value "" can''t be evaluated into type Option. | Evaluate:Conversion');
        Observer.Expect('Date', 'E: The format of the Date '''' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.Int32. | Conversion');
        Observer.Expect('BigInteger', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.Int32. | Conversion');
        Observer.Expect('Decimal', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.Int32. | Conversion');
        Observer.Expect('Duration', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.Int32. | Conversion');
        Observer.Expect('Boolean', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.Int32. | Conversion');
        Observer.Expect('Option', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.Int32. | Conversion');
        Observer.Expect('Enum', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.Int32. | Conversion');
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavRecordId, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: '''' / ok: ');
        Observer.Expect('Text', 'ok: '''' / ok: ');
        Observer.Expect('DateFormula', 'ok: '''' / ok: ');
        Observer.Expect('RecordId', 'ok: '''' / ok: ');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Members', 'E: The value "" can''t be evaluated into type Option. | Evaluate:Conversion');
#else
        Observer.Expect('Members', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.Int32. | Conversion');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure IntoObject_BoolTrue()
    // CLAIM: the Boolean true given to a DateFormula field, a RecordId field and an Option field with the members Größe, Level 1
    //   and A-1: it converts for DateFormula, Members. It raises for RecordId. The calls differ for RecordId.
    var
        Observer: Codeunit "Probe Observer";
        X: Boolean;
    begin
        Initialize();
        X := true;
        Observer.Observe('DateFormula', Cells.Cell('DateFormula', 'Bool', X));
        Observer.Observe('RecordId', Cells.Cell('RecordId', 'Bool', X));
        Observer.Observe('Members', Cells.Cell('Members', 'Bool', X));
        Observer.Expect('DateFormula', 'ok: C');
        Observer.Expect('RecordId', 'E: Cannot create the specified RecordId of length 1 for table -1 because it is invalid. | NDBCS:BadCSideData ~ ft E: Cannot create the specified RecordId of length 1 for table -1 because it is invalid. | Filter:CSideData ~ fv E: Cannot create the specified RecordId of length 1 for table -1 because it is invalid. | Filter:CSideData');
        Observer.Expect('Members', 'ok: Größe / ok: 1');
        Observer.Verify();
    end;

    [Test]
    procedure IntoObject_Int5()
    // CLAIM: the Integer 5 given to a DateFormula field, a RecordId field and an Option field with the members Größe, Level 1 and
    //   A-1: it converts for DateFormula, Members. It raises for RecordId. The calls differ for RecordId.
    var
        Observer: Codeunit "Probe Observer";
        X: Integer;
    begin
        Initialize();
        X := 5;
        Observer.Observe('DateFormula', Cells.Cell('DateFormula', 'Int', X));
        Observer.Observe('RecordId', Cells.Cell('RecordId', 'Int', X));
        Observer.Observe('Members', Cells.Cell('Members', 'Int', X));
        Observer.Expect('DateFormula', 'ok: M');
        Observer.Expect('RecordId', 'E: Cannot create the specified RecordId of length 4 for table -1 because it is invalid. | NDBCS:BadCSideData ~ ft E: Cannot create the specified RecordId of length 4 for table -1 because it is invalid. | Filter:CSideData ~ fv E: Cannot create the specified RecordId of length 4 for table -1 because it is invalid. | Filter:CSideData');
        Observer.Expect('Members', 'ok: 5');
        Observer.Verify();
    end;

    [Test]
    procedure IntoObject_IntMinus3()
    // CLAIM: the Integer -3 given to a DateFormula field, a RecordId field and an Option field with the members Größe, Level 1 and
    //   A-1: it converts for DateFormula, Members. It raises for RecordId. The calls differ for RecordId.
    var
        Observer: Codeunit "Probe Observer";
        X: Integer;
    begin
        Initialize();
        X := -3;
        Observer.Observe('DateFormula', Cells.Cell('DateFormula', 'Int', X));
        Observer.Observe('RecordId', Cells.Cell('RecordId', 'Int', X));
        Observer.Observe('Members', Cells.Cell('Members', 'Int', X));
        Observer.Expect('DateFormula', 'ok: ²   ');
        Observer.Expect('RecordId', 'E: Cannot create the specified RecordId of length 4 for table -1 because it is invalid. | NDBCS:BadCSideData ~ ft E: Cannot create the specified RecordId of length 4 for table -1 because it is invalid. | Filter:CSideData ~ fv E: Cannot create the specified RecordId of length 4 for table -1 because it is invalid. | Filter:CSideData');
        Observer.Expect('Members', 'ok: -3');
        Observer.Verify();
    end;

    [Test]
    procedure IntoObject_Big5Billion()
    // CLAIM: the BigInteger 5000000000L given to a DateFormula field, a RecordId field and an Option field with the members Größe,
    //   Level 1 and A-1: it converts for DateFormula. It raises for RecordId, Members. The calls differ for RecordId.
    var
        Observer: Codeunit "Probe Observer";
        X: BigInteger;
    begin
        Initialize();
        X := 5000000000L;
        Observer.Observe('DateFormula', Cells.Cell('DateFormula', 'Big', X));
        Observer.Observe('RecordId', Cells.Cell('RecordId', 'Big', X));
        Observer.Observe('Members', Cells.Cell('Members', 'Big', X));
        Observer.Expect('DateFormula', 'ok: '''' / ok: ');
        Observer.Expect('RecordId', 'E: Cannot create the specified RecordId of length 8 for table 705032704 because it is invalid. | NDBCS:BadCSideData ~ ft E: Cannot create the specified RecordId of length 8 for table 705032704 because it is invalid. | Filter:CSideData ~ fv E: Cannot create the specified RecordId of length 8 for table 705032704 because it is invalid. | Filter:CSideData');
        Observer.Expect('Members', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Verify();
    end;

    [Test]
    procedure IntoObject_Dec2Half()
    // CLAIM: the Decimal 2.5 given to a DateFormula field, a RecordId field and an Option field with the members Größe, Level 1
    //   and A-1: it converts for DateFormula. It raises for Members.
    var
        Observer: Codeunit "Probe Observer";
        X: Decimal;
    begin
        Initialize();
        X := 2.5;
        Observer.Observe('DateFormula', Cells.Cell('DateFormula', 'Dec', X));
        Observer.Observe('Members', Cells.Cell('Members', 'Dec', X));
        Observer.Expect('DateFormula', 'ok: @');
        Observer.Expect('Members', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 2.5 to System.Int32. | ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure IntoObject_Dec1000Half()
    // CLAIM: the Decimal 1000.5 given to a DateFormula field, a RecordId field and an Option field with the members Größe, Level 1
    //   and A-1: it converts for DateFormula, RecordId. It raises for Members.
    var
        Observer: Codeunit "Probe Observer";
        X: Decimal;
    begin
        Initialize();
        X := 1000.5;
        Observer.Observe('DateFormula', Cells.Cell('DateFormula', 'Dec', X));
        Observer.Observe('RecordId', Cells.Cell('RecordId', 'Dec', X));
        Observer.Observe('Members', Cells.Cell('Members', 'Dec', X));
        Observer.Expect('DateFormula', 'ok: C');
        Observer.Expect('RecordId', 'ok: Table 67');
        Observer.Expect('Members', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1000.5 to System.Int32. | ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure IntoObject_Dec3Billion()
    // CLAIM: the Decimal 3000000000.0 given to a DateFormula field, a RecordId field and an Option field with the members Größe,
    //   Level 1 and A-1: it converts for DateFormula, RecordId. It raises for Members.
    var
        Observer: Codeunit "Probe Observer";
        X: Decimal;
    begin
        Initialize();
        X := 3000000000.0;
        Observer.Observe('DateFormula', Cells.Cell('DateFormula', 'Dec', X));
        Observer.Observe('RecordId', Cells.Cell('RecordId', 'Dec', X));
        Observer.Observe('Members', Cells.Cell('Members', 'Dec', X));
        Observer.Expect('DateFormula', 'ok: I');
        Observer.Expect('RecordId', 'ok: Table 73');
        Observer.Expect('Members', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 3000000000.0 to System.Int32. | ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure IntoObject_OptOne()
    // CLAIM: the Option One given to a DateFormula field, a RecordId field and an Option field with the members Größe, Level 1 and
    //   A-1: it converts for DateFormula, Members. It raises for RecordId. The calls differ for RecordId, Members.
    var
        Observer: Codeunit "Probe Observer";
        X: Option " ",One,Two;
    begin
        Initialize();
        X := X::One;
        Observer.Observe('DateFormula', Cells.Cell('DateFormula', 'Opt', X));
        Observer.Observe('RecordId', Cells.Cell('RecordId', 'Opt', X));
        Observer.Observe('Members', Cells.Cell('Members', 'Opt', X));
        Observer.Expect('DateFormula', 'ok: C');
        Observer.Expect('RecordId', 'E: Cannot create the specified RecordId of length 4 for table -1 because it is invalid. | NDBCS:BadCSideData ~ ft E: Cannot create the specified RecordId of length 4 for table -1 because it is invalid. | Filter:CSideData ~ fv E: Cannot create the specified RecordId of length 4 for table -1 because it is invalid. | Filter:CSideData');
        Observer.Expect('Members', 'ok: Größe / ok: 1 ~ ft ok: One');
        Observer.Verify();
    end;

    [Test]
    procedure IntoObject_EnumActive()
    // CLAIM: the Enum value Active given to a DateFormula field, a RecordId field and an Option field with the members Größe,
    //   Level 1 and A-1: it converts for DateFormula, Members. It raises for RecordId. The calls differ for RecordId, Members.
    var
        Observer: Codeunit "Probe Observer";
        X: Enum "ALT Status";
    begin
        Initialize();
        X := X::Active;
        Observer.Observe('DateFormula', Cells.Cell('DateFormula', 'Enum', X));
        Observer.Observe('RecordId', Cells.Cell('RecordId', 'Enum', X));
        Observer.Observe('Members', Cells.Cell('Members', 'Enum', X));
        Observer.Expect('DateFormula', 'ok: D');
        Observer.Expect('RecordId', 'E: Cannot create the specified RecordId of length 4 for table -1 because it is invalid. | NDBCS:BadCSideData ~ ft E: Cannot create the specified RecordId of length 4 for table -1 because it is invalid. | Filter:CSideData ~ fv E: Cannot create the specified RecordId of length 4 for table -1 because it is invalid. | Filter:CSideData');
        Observer.Expect('Members', 'ok: Level 1 / ok: 2 ~ ft ok: Active');
        Observer.Verify();
    end;

    [Test]
    procedure IntoObject_ChrA()
    // CLAIM: the Char 'A' given to a DateFormula field, a RecordId field and an Option field with the members Größe, Level 1 and
    //   A-1: it converts for DateFormula, Members. It raises for RecordId. The calls differ for RecordId.
    var
        Observer: Codeunit "Probe Observer";
        X: Char;
    begin
        Initialize();
        X := 'A';
        Observer.Observe('DateFormula', Cells.Cell('DateFormula', 'Chr', X));
        Observer.Observe('RecordId', Cells.Cell('RecordId', 'Chr', X));
        Observer.Observe('Members', Cells.Cell('Members', 'Chr', X));
        Observer.Expect('DateFormula', 'ok: A');
        Observer.Expect('RecordId', 'E: Cannot create the specified RecordId of length 2 for table -1 because it is invalid. | NDBCS:BadCSideData ~ ft E: Cannot create the specified RecordId of length 2 for table -1 because it is invalid. | Filter:CSideData ~ fv E: Cannot create the specified RecordId of length 2 for table -1 because it is invalid. | Filter:CSideData');
        Observer.Expect('Members', 'ok: 65');
        Observer.Verify();
    end;

    [Test]
    procedure IntoObject_Byt5()
    // CLAIM: the Byte 5 given to a DateFormula field, a RecordId field and an Option field with the members Größe, Level 1 and
    //   A-1: it converts for DateFormula, Members. It raises for RecordId. The calls differ for RecordId.
    var
        Observer: Codeunit "Probe Observer";
        X: Byte;
    begin
        Initialize();
        X := 5;
        Observer.Observe('DateFormula', Cells.Cell('DateFormula', 'Byt', X));
        Observer.Observe('RecordId', Cells.Cell('RecordId', 'Byt', X));
        Observer.Observe('Members', Cells.Cell('Members', 'Byt', X));
        Observer.Expect('DateFormula', 'ok: M');
        Observer.Expect('RecordId', 'E: Cannot create the specified RecordId of length 1 for table -1 because it is invalid. | NDBCS:BadCSideData ~ ft E: Cannot create the specified RecordId of length 1 for table -1 because it is invalid. | Filter:CSideData ~ fv E: Cannot create the specified RecordId of length 1 for table -1 because it is invalid. | Filter:CSideData');
        Observer.Expect('Members', 'ok: 5');
        Observer.Verify();
    end;

    [Test]
    procedure IntoObject_DatDate()
    // CLAIM: the Date 20260117D given to a DateFormula field, a RecordId field and an Option field with the members Größe, Level 1
    //   and A-1: it converts for DateFormula, Members. It raises for RecordId. The calls differ for RecordId.
    var
        Observer: Codeunit "Probe Observer";
        X: Date;
    begin
        Initialize();
        X := 20260117D;
        Observer.Observe('DateFormula', Cells.Cell('DateFormula', 'Dat', X));
        Observer.Observe('RecordId', Cells.Cell('RecordId', 'Dat', X));
        Observer.Observe('Members', Cells.Cell('Members', 'Dat', X));
        Observer.Expect('DateFormula', 'ok: ''=ò\u0016'' / ok: =ò\u0016');
        Observer.Expect('RecordId', 'E: Cannot create the specified RecordId of length 4 for table -1 because it is invalid. | NDBCS:BadCSideData ~ ft E: Cannot create the specified RecordId of length 4 for table -1 because it is invalid. | Filter:CSideData ~ fv E: Cannot create the specified RecordId of length 4 for table -1 because it is invalid. | Filter:CSideData');
        Observer.Expect('Members', 'ok: 1479997');
        Observer.Verify();
    end;

    [Test]
    procedure IntoObject_DatClosing()
    // CLAIM: the Date ClosingDate(20260117D) given to a DateFormula field, a RecordId field and an Option field with the members
    //   Größe, Level 1 and A-1: it converts for DateFormula, Members. It raises for RecordId. The calls differ for RecordId.
    var
        Observer: Codeunit "Probe Observer";
        X: Date;
    begin
        Initialize();
        X := ClosingDate(20260117D);
        Observer.Observe('DateFormula', Cells.Cell('DateFormula', 'Dat', X));
        Observer.Observe('RecordId', Cells.Cell('RecordId', 'Dat', X));
        Observer.Observe('Members', Cells.Cell('Members', 'Dat', X));
        Observer.Expect('DateFormula', 'ok: ''>ò\u0016'' / ok: >ò\u0016');
        Observer.Expect('RecordId', 'E: Cannot create the specified RecordId of length 4 for table -1 because it is invalid. | NDBCS:BadCSideData ~ ft E: Cannot create the specified RecordId of length 4 for table -1 because it is invalid. | Filter:CSideData ~ fv E: Cannot create the specified RecordId of length 4 for table -1 because it is invalid. | Filter:CSideData');
        Observer.Expect('Members', 'ok: 1479998');
        Observer.Verify();
    end;

    [Test]
    procedure IntoObject_TimNoon()
    // CLAIM: the Time 120000T given to a DateFormula field, a RecordId field and an Option field with the members Größe, Level 1
    //   and A-1: it converts for DateFormula, Members. It raises for RecordId. The calls differ for RecordId.
    var
        Observer: Codeunit "Probe Observer";
        X: Time;
    begin
        Initialize();
        X := 120000T;
        Observer.Observe('DateFormula', Cells.Cell('DateFormula', 'Tim', X));
        Observer.Observe('RecordId', Cells.Cell('RecordId', 'Tim', X));
        Observer.Observe('Members', Cells.Cell('Members', 'Tim', X));
        Observer.Expect('DateFormula', 'ok: C.ôD');
        Observer.Expect('RecordId', 'E: Cannot create the specified RecordId of length 4 for table -1 because it is invalid. | NDBCS:BadCSideData ~ ft E: Cannot create the specified RecordId of length 4 for table -1 because it is invalid. | Filter:CSideData ~ fv E: Cannot create the specified RecordId of length 4 for table -1 because it is invalid. | Filter:CSideData');
        Observer.Expect('Members', 'ok: 43200001');
        Observer.Verify();
    end;

    [Test]
    procedure IntoObject_DTNoon()
    // CLAIM: the DateTime 17 January 2026 12:00 given to a DateFormula field, a RecordId field and an Option field with the
    //   members Größe, Level 1 and A-1: it converts for DateFormula. It raises for RecordId, Members. The calls differ for
    //   RecordId.
    var
        Observer: Codeunit "Probe Observer";
        X: DateTime;
    begin
        Initialize();
        X := CreateDateTime(20260117D, 120000T);
        Observer.Observe('DateFormula', Cells.Cell('DateFormula', 'DT', X));
        Observer.Observe('RecordId', Cells.Cell('RecordId', 'DT', X));
        Observer.Observe('Members', Cells.Cell('Members', 'DT', X));
        Observer.Expect('DateFormula', 'ok: ''C÷¸:&:'' / ok: C÷¸:&:');
        Observer.Expect('RecordId', 'E: Cannot create the specified RecordId of length 8 for table 987231745 because it is invalid. | NDBCS:BadCSideData ~ ft E: Cannot create the specified RecordId of length 8 for table 987231745 because it is invalid. | Filter:CSideData ~ fv E: Cannot create the specified RecordId of length 8 for table 987231745 because it is invalid. | Filter:CSideData');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Members', 'E: The value "01/17/26 12:00 PM" can''t be evaluated into type Option. | Evaluate:Conversion');
#else
        Observer.Expect('Members', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateTime to System.Int32. | Conversion');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure IntoObject_Dur1500()
    // CLAIM: the Duration 1500 given to a DateFormula field, a RecordId field and an Option field with the members Größe, Level 1
    //   and A-1: it converts in every case.
    var
        Observer: Codeunit "Probe Observer";
        X: Duration;
    begin
        Initialize();
        X := 1500;
        Observer.Observe('DateFormula', Cells.Cell('DateFormula', 'Dur', X));
        Observer.Observe('Members', Cells.Cell('Members', 'Dur', X));
        Observer.Expect('DateFormula', 'ok: ÂM');
        Observer.Expect('Members', 'ok: 1500');
        Observer.Verify();
    end;

    [Test]
    procedure IntoObject_GuiGuid()
    // CLAIM: the Guid '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}' given to a DateFormula field, a RecordId field and an Option field
    //   with the members Größe, Level 1 and A-1: it converts for DateFormula. It raises for RecordId, Members. The calls differ
    //   for RecordId.
    var
        Observer: Codeunit "Probe Observer";
        X: Guid;
    begin
        Initialize();
        X := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        Observer.Observe('DateFormula', Cells.Cell('DateFormula', 'Gui', X));
        Observer.Observe('RecordId', Cells.Cell('RecordId', 'Gui', X));
        Observer.Observe('Members', Cells.Cell('Members', 'Gui', X));
        Observer.Expect('DateFormula', 'ok: ''L=.\u001Fj[xIåòñ‚’©Êõ'' / ok: L=.\u001Fj[xIåòñ‚’©Êõ');
        Observer.Expect('RecordId', 'E: Cannot create the specified RecordId of length 16 for table 523124044 because it is invalid. | NDBCS:BadCSideData ~ ft E: Cannot create the specified RecordId of length 16 for table 523124044 because it is invalid. | Filter:CSideData ~ fv E: Cannot create the specified RecordId of length 16 for table 523124044 because it is invalid. | Filter:CSideData');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Members', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type Option. | Evaluate:Conversion');
#else
        Observer.Expect('Members', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.Int32. | Conversion');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure IntoObject_TxtEmpty()
    // CLAIM: the text '' given to a DateFormula field, a RecordId field and an Option field with the members Größe, Level 1 and
    //   A-1: it converts for DateFormula. It raises for RecordId, Members. The calls differ for RecordId.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '';
        Observer.Observe('DateFormula', Cells.Cell('DateFormula', 'Txt', X));
        Observer.Observe('RecordId', Cells.Cell('RecordId', 'Txt', X));
        Observer.Observe('Members', Cells.Cell('Members', 'Txt', X));
        Observer.Expect('DateFormula', 'ok: '''' / ok: ');
        Observer.Expect('RecordId', 'E: Cannot create the specified RecordId of length 2 for table -1 because it is invalid. | NDBCS:BadCSideData ~ ft E: Cannot create the specified RecordId of length 2 for table -1 because it is invalid. | Filter:CSideData ~ fv E: Cannot create the specified RecordId of length 2 for table -1 because it is invalid. | Filter:CSideData');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Members', 'E: The value "" can''t be evaluated into type Option. | Evaluate:Format');
#else
        Observer.Expect('Members', 'E: The type NavOption is unknown. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure IntoObject_TxtXY()
    // CLAIM: the text 'XY' given to a DateFormula field, a RecordId field and an Option field with the members Größe, Level 1 and
    //   A-1: it converts for DateFormula, RecordId. It raises for Members.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := 'XY';
        Observer.Observe('DateFormula', Cells.Cell('DateFormula', 'Txt', X));
        Observer.Observe('RecordId', Cells.Cell('RecordId', 'Txt', X));
        Observer.Observe('Members', Cells.Cell('Members', 'Txt', X));
        Observer.Expect('DateFormula', 'ok: X');
        Observer.Expect('RecordId', 'ok: Table 5832792');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Members', 'E: The value "XY" can''t be evaluated into type Option. | Evaluate:Format');
#else
        Observer.Expect('Members', 'E: The type NavOption is unknown. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure IntoObject_Txt5()
    // CLAIM: the text '5' given to a DateFormula field, a RecordId field and an Option field with the members Größe, Level 1 and
    //   A-1: it converts for DateFormula, Members. It raises for RecordId. The calls differ for RecordId.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '5';
        Observer.Observe('DateFormula', Cells.Cell('DateFormula', 'Txt', X));
        Observer.Observe('RecordId', Cells.Cell('RecordId', 'Txt', X));
        Observer.Observe('Members', Cells.Cell('Members', 'Txt', X));
        Observer.Expect('DateFormula', 'ok: 5');
        Observer.Expect('RecordId', 'E: Cannot create the specified RecordId of length 4 for table -1 because it is invalid. | NDBCS:BadCSideData ~ ft E: Cannot create the specified RecordId of length 4 for table -1 because it is invalid. | Filter:CSideData ~ fv E: Cannot create the specified RecordId of length 4 for table -1 because it is invalid. | Filter:CSideData');
        Observer.Expect('Members', 'ok: 5');
        Observer.Verify();
    end;

    [Test]
    procedure IntoObject_CodABC()
    // CLAIM: the Code 'ABC' given to a DateFormula field, a RecordId field and an Option field with the members Größe, Level 1 and
    //   A-1: it converts for DateFormula. It raises for RecordId, Members. The calls differ for RecordId.
    var
        Observer: Codeunit "Probe Observer";
        X: Code[50];
    begin
        Initialize();
        X := 'ABC';
        Observer.Observe('DateFormula', Cells.Cell('DateFormula', 'Cod', X));
        Observer.Observe('RecordId', Cells.Cell('RecordId', 'Cod', X));
        Observer.Observe('Members', Cells.Cell('Members', 'Cod', X));
        Observer.Expect('DateFormula', 'ok:  A');
        Observer.Expect('RecordId', 'E: Cannot create the specified RecordId of length 9 for table 1107313151 because it is invalid. | NDBCS:BadCSideData ~ ft E: Cannot create the specified RecordId of length 9 for table 1107313151 because it is invalid. | Filter:CSideData ~ fv E: Cannot create the specified RecordId of length 9 for table 1107313151 because it is invalid. | Filter:CSideData');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Members', 'E: The value "ABC" can''t be evaluated into type Option. | Evaluate:Format');
#else
        Observer.Expect('Members', 'E: The type NavOption is unknown. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure IntoObject_Int0()
    // CLAIM: the Integer 0 given to a DateFormula field, a RecordId field and an Option field with the members Größe, Level 1 and
    //   A-1: it converts in every case.
    var
        Observer: Codeunit "Probe Observer";
        X: Integer;
    begin
        Initialize();
        X := 0;
        Observer.Observe('DateFormula', Cells.Cell('DateFormula', 'Int', X));
        Observer.Observe('RecordId', Cells.Cell('RecordId', 'Int', X));
        Observer.Observe('Members', Cells.Cell('Members', 'Int', X));
        Observer.Expect('DateFormula', 'ok: '''' / ok: ');
        Observer.Expect('RecordId', 'ok: '''' / ok: ');
        Observer.Expect('Members', 'ok: None / ok: 0');
        Observer.Verify();
    end;

    [Test]
    procedure IntoObject_TimMidnight()
    // CLAIM: the Time 000000T given to a DateFormula field, a RecordId field and an Option field with the members Größe, Level 1
    //   and A-1: it converts for DateFormula, Members. It raises for RecordId. The calls differ for RecordId.
    var
        Observer: Codeunit "Probe Observer";
        X: Time;
    begin
        Initialize();
        X := 000000T;
        Observer.Observe('DateFormula', Cells.Cell('DateFormula', 'Tim', X));
        Observer.Observe('RecordId', Cells.Cell('RecordId', 'Tim', X));
        Observer.Observe('Members', Cells.Cell('Members', 'Tim', X));
        Observer.Expect('DateFormula', 'ok: C');
        Observer.Expect('RecordId', 'E: Cannot create the specified RecordId of length 4 for table -1 because it is invalid. | NDBCS:BadCSideData ~ ft E: Cannot create the specified RecordId of length 4 for table -1 because it is invalid. | Filter:CSideData ~ fv E: Cannot create the specified RecordId of length 4 for table -1 because it is invalid. | Filter:CSideData');
        Observer.Expect('Members', 'ok: Größe / ok: 1');
        Observer.Verify();
    end;

    [Test]
    procedure IntoObject_TxtFormula()
    // CLAIM: the text '1D' given to a DateFormula field, a RecordId field and an Option field with the members Größe, Level 1 and
    //   A-1: it converts for DateFormula, RecordId. It raises for Members.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '1D';
        Observer.Observe('DateFormula', Cells.Cell('DateFormula', 'Txt', X));
        Observer.Observe('RecordId', Cells.Cell('RecordId', 'Txt', X));
        Observer.Observe('Members', Cells.Cell('Members', 'Txt', X));
        Observer.Expect('DateFormula', 'ok: 1');
        Observer.Expect('RecordId', 'ok: Table 4456497');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Members', 'E: The value "1D" can''t be evaluated into type Option. | Evaluate:Format');
#else
        Observer.Expect('Members', 'E: The type NavOption is unknown. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure IntoObject_TxtFormulaSigns()
    // CLAIM: the text '<CM+1M>' given to a DateFormula field, a RecordId field and an Option field with the members Größe, Level 1
    //   and A-1: it converts for DateFormula. It raises for RecordId, Members. The calls differ for RecordId.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '<CM+1M>';
        Observer.Observe('DateFormula', Cells.Cell('DateFormula', 'Txt', X));
        Observer.Observe('RecordId', Cells.Cell('RecordId', 'Txt', X));
        Observer.Observe('Members', Cells.Cell('Members', 'Txt', X));
        Observer.Expect('DateFormula', 'ok: ''<'' / ok: <');
        Observer.Expect('RecordId', 'E: Cannot create the specified RecordId of length 16 for table 4390972 because it is invalid. | NDBCS:BadCSideData ~ ft E: Cannot create the specified RecordId of length 16 for table 4390972 because it is invalid. | Filter:CSideData ~ fv E: Cannot create the specified RecordId of length 16 for table 4390972 because it is invalid. | Filter:CSideData');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Members', 'E: The value "<CM+1M>" can''t be evaluated into type Option. | Evaluate:Format');
#else
        Observer.Expect('Members', 'E: The type NavOption is unknown. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure IntoObject_TxtRecordId()
    // CLAIM: the text 'ALT Universal: 7' given to a DateFormula field, a RecordId field and an Option field with the members
    //   Größe, Level 1 and A-1: it converts for DateFormula. It raises for RecordId, Members. The calls differ for RecordId.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := 'ALT Universal: 7';
        Observer.Observe('DateFormula', Cells.Cell('DateFormula', 'Txt', X));
        Observer.Observe('RecordId', Cells.Cell('RecordId', 'Txt', X));
        Observer.Observe('Members', Cells.Cell('Members', 'Txt', X));
        Observer.Expect('DateFormula', 'ok: A');
        Observer.Expect('RecordId', 'E: Cannot create the specified RecordId of length 34 for table 4980801 because it is invalid. | NDBCS:BadCSideData ~ ft E: Cannot create the specified RecordId of length 34 for table 4980801 because it is invalid. | Filter:CSideData ~ fv E: Cannot create the specified RecordId of length 34 for table 4980801 because it is invalid. | Filter:CSideData');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Members', 'E: The value "ALT Universal: 7" can''t be evaluated into type Option. | Evaluate:Format');
#else
        Observer.Expect('Members', 'E: The type NavOption is unknown. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure IntoObject_CodFormula()
    // CLAIM: the Code '1W' given to a DateFormula field, a RecordId field and an Option field with the members Größe, Level 1 and
    //   A-1: it converts for DateFormula, RecordId. It raises for Members.
    var
        Observer: Codeunit "Probe Observer";
        X: Code[50];
    begin
        Initialize();
        X := '1W';
        Observer.Observe('DateFormula', Cells.Cell('DateFormula', 'Cod', X));
        Observer.Observe('RecordId', Cells.Cell('RecordId', 'Cod', X));
        Observer.Observe('Members', Cells.Cell('Members', 'Cod', X));
        Observer.Expect('DateFormula', 'ok:  1');
        Observer.Expect('RecordId', 'ok: Table 1459630591');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Members', 'E: The value "1W" can''t be evaluated into type Option. | Evaluate:Format');
#else
        Observer.Expect('Members', 'E: The type NavOption is unknown. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Edge_TimMidnight()
    // CLAIM: the Time 000000T given to a field of every type: it converts for Integer, BigInteger, Decimal, Duration, Boolean,
    //   Option, Enum, Date, Time, DateTime, Code, Text. It raises for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Time;
    begin
        Initialize();
        X := 000000T;
        Observer.Observe('Integer', Cells.Cell('Integer', 'Tim', X));
        Observer.Observe('BigInteger', Cells.Cell('BigInteger', 'Tim', X));
        Observer.Observe('Decimal', Cells.Cell('Decimal', 'Tim', X));
        Observer.Observe('Duration', Cells.Cell('Duration', 'Tim', X));
        Observer.Observe('Boolean', Cells.Cell('Boolean', 'Tim', X));
        Observer.Observe('Option', Cells.Cell('Option', 'Tim', X));
        Observer.Observe('Enum', Cells.Cell('Enum', 'Tim', X));
        Observer.Observe('Date', Cells.Cell('Date', 'Tim', X));
        Observer.Observe('Time', Cells.Cell('Time', 'Tim', X));
        Observer.Observe('DateTime', Cells.Cell('DateTime', 'Tim', X));
        Observer.Observe('Guid', Cells.Cell('Guid', 'Tim', X));
        Observer.Observe('Code', Cells.Cell('Code', 'Tim', X));
        Observer.Observe('Text', Cells.Cell('Text', 'Tim', X));
        Observer.Expect('Integer', 'ok: 1');
        Observer.Expect('BigInteger', 'ok: 1');
        Observer.Expect('Decimal', 'ok: 1');
        Observer.Expect('Duration', 'ok: 1 millisecond / ok: P0DT0H0M0.001S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: Draft / ok: 1');
        Observer.Expect('Enum', 'ok: Draft / ok: 1');
        Observer.Expect('Date', 'ok: 01/01/0000 / ok: 0001-01-02');
        Observer.Expect('Time', 'ok: 12:00:00 AM / ok: 00:00:00');
        Observer.Expect('DateTime', 'ok: 01/01/0000 12:00 AM / ok: 0000-01-01T00:00:00Z');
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
    procedure Edge_BigMax()
    // CLAIM: the BigInteger 9223372036854775807L given to a field of every type: it converts for BigInteger, Code, Text. It raises
    //   for Integer, Boolean, Option, Enum, Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: BigInteger;
    begin
        Initialize();
        X := 9223372036854775807L;
        Observer.Observe('Integer', Cells.Cell('Integer', 'Big', X));
        Observer.Observe('BigInteger', Cells.Cell('BigInteger', 'Big', X));
        Observer.Observe('Boolean', Cells.Cell('Boolean', 'Big', X));
        Observer.Observe('Option', Cells.Cell('Option', 'Big', X));
        Observer.Observe('Enum', Cells.Cell('Enum', 'Big', X));
        Observer.Observe('Date', Cells.Cell('Date', 'Big', X));
        Observer.Observe('Time', Cells.Cell('Time', 'Big', X));
        Observer.Observe('DateTime', Cells.Cell('DateTime', 'Big', X));
        Observer.Observe('Guid', Cells.Cell('Guid', 'Big', X));
        Observer.Observe('Code', Cells.Cell('Code', 'Big', X));
        Observer.Observe('Text', Cells.Cell('Text', 'Big', X));
        Observer.Expect('Integer', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('BigInteger', 'ok: 9223372036854775807');
        Observer.Expect('Boolean', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('Option', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('Enum', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''9223372036854775807'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "9223372036854775807" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "9223372036854775807" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "9223372036854775807" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavBigInteger, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 9223372036854775807');
        Observer.Expect('Text', 'ok: 9223372036854775807');
        Observer.Verify();
    end;

    [Test]
    procedure Edge_BigMin()
    // CLAIM: the BigInteger -9223372036854775807L given to a field of every type: it converts for BigInteger, Code, Text. It
    //   raises for Integer, Boolean, Option, Enum, Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: BigInteger;
    begin
        Initialize();
        X := -9223372036854775807L;
        Observer.Observe('Integer', Cells.Cell('Integer', 'Big', X));
        Observer.Observe('BigInteger', Cells.Cell('BigInteger', 'Big', X));
        Observer.Observe('Boolean', Cells.Cell('Boolean', 'Big', X));
        Observer.Observe('Option', Cells.Cell('Option', 'Big', X));
        Observer.Observe('Enum', Cells.Cell('Enum', 'Big', X));
        Observer.Observe('Date', Cells.Cell('Date', 'Big', X));
        Observer.Observe('Time', Cells.Cell('Time', 'Big', X));
        Observer.Observe('DateTime', Cells.Cell('DateTime', 'Big', X));
        Observer.Observe('Guid', Cells.Cell('Guid', 'Big', X));
        Observer.Observe('Code', Cells.Cell('Code', 'Big', X));
        Observer.Observe('Text', Cells.Cell('Text', 'Big', X));
        Observer.Expect('Integer', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('BigInteger', 'ok: -9223372036854775807');
        Observer.Expect('Boolean', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('Option', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('Enum', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''-9223372036854775807'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "-9223372036854775807" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "-9223372036854775807" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "-9223372036854775807" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavBigInteger, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: -9223372036854775807');
        Observer.Expect('Text', 'ok: -9223372036854775807');
        Observer.Verify();
    end;

    [Test]
    procedure Edge_BigOverInt()
    // CLAIM: the BigInteger 2147483648L given to a field of every type: it converts for BigInteger, Decimal, Duration, Code, Text.
    //   It raises for Integer, Boolean, Option, Enum, Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: BigInteger;
    begin
        Initialize();
        X := 2147483648L;
        Observer.Observe('Integer', Cells.Cell('Integer', 'Big', X));
        Observer.Observe('BigInteger', Cells.Cell('BigInteger', 'Big', X));
        Observer.Observe('Decimal', Cells.Cell('Decimal', 'Big', X));
        Observer.Observe('Duration', Cells.Cell('Duration', 'Big', X));
        Observer.Observe('Boolean', Cells.Cell('Boolean', 'Big', X));
        Observer.Observe('Option', Cells.Cell('Option', 'Big', X));
        Observer.Observe('Enum', Cells.Cell('Enum', 'Big', X));
        Observer.Observe('Date', Cells.Cell('Date', 'Big', X));
        Observer.Observe('Time', Cells.Cell('Time', 'Big', X));
        Observer.Observe('DateTime', Cells.Cell('DateTime', 'Big', X));
        Observer.Observe('Guid', Cells.Cell('Guid', 'Big', X));
        Observer.Observe('Code', Cells.Cell('Code', 'Big', X));
        Observer.Observe('Text', Cells.Cell('Text', 'Big', X));
        Observer.Expect('Integer', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('BigInteger', 'ok: 2147483648');
        Observer.Expect('Decimal', 'ok: 2,147,483,648 / ok: 2147483648');
        Observer.Expect('Duration', 'ok: 24 days 20 hours 31 minutes 23 seconds 648 milliseconds / ok: P24DT20H31M23.648S');
        Observer.Expect('Boolean', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('Option', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('Enum', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''2147483648'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "2147483648" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "2147483648" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "2147483648" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavBigInteger, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 2147483648');
        Observer.Expect('Text', 'ok: 2147483648');
        Observer.Verify();
    end;

    [Test]
    procedure Edge_IntMin()
    // CLAIM: the Integer -2147483647 given to a field of every type: it converts for Integer, BigInteger, Decimal, Duration,
    //   Boolean, Option, Enum, Code, Text. It raises for Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Integer;
    begin
        Initialize();
        X := -2147483647;
        Observer.Observe('Integer', Cells.Cell('Integer', 'Int', X));
        Observer.Observe('BigInteger', Cells.Cell('BigInteger', 'Int', X));
        Observer.Observe('Decimal', Cells.Cell('Decimal', 'Int', X));
        Observer.Observe('Duration', Cells.Cell('Duration', 'Int', X));
        Observer.Observe('Boolean', Cells.Cell('Boolean', 'Int', X));
        Observer.Observe('Option', Cells.Cell('Option', 'Int', X));
        Observer.Observe('Enum', Cells.Cell('Enum', 'Int', X));
        Observer.Observe('Date', Cells.Cell('Date', 'Int', X));
        Observer.Observe('Time', Cells.Cell('Time', 'Int', X));
        Observer.Observe('DateTime', Cells.Cell('DateTime', 'Int', X));
        Observer.Observe('Guid', Cells.Cell('Guid', 'Int', X));
        Observer.Observe('Code', Cells.Cell('Code', 'Int', X));
        Observer.Observe('Text', Cells.Cell('Text', 'Int', X));
        Observer.Expect('Integer', 'ok: -2147483647');
        Observer.Expect('BigInteger', 'ok: -2147483647');
        Observer.Expect('Decimal', 'ok: -2,147,483,647 / ok: -2147483647');
        Observer.Expect('Duration', 'ok: -24 days 20 hours 31 minutes 23 seconds 647 milliseconds / ok: -P24DT20H31M23.647S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: -2147483647');
        Observer.Expect('Enum', 'ok: -2147483647');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''-2147483647'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "-2147483647" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "-2147483647" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: The value "-2147483647" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid Conversion. Source: NavInteger, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: -2147483647');
        Observer.Expect('Text', 'ok: -2147483647');
        Observer.Verify();
    end;

    [Test]
    procedure Number_Digits15()
    // CLAIM: the text 999999999999999 given to a field of every type: it converts for BigInteger, Decimal, Duration, Code, Text.
    //   It raises for Integer, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '999999999999999';
        Observer.Observe('Integer', Cells.Cell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.Cell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.Cell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.Cell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.Cell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.Cell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.Cell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.Cell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.Cell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.Cell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.Cell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.Cell('Text', 'Txt', X));
        Observer.Expect('Integer', 'E: Value was either too large or too small for an Int32. | AL:Overflow');
        Observer.Expect('BigInteger', 'ok: 999999999999999');
        Observer.Expect('Decimal', 'ok: 999,999,999,999,999 / ok: 999999999999999');
        Observer.Expect('Duration', 'ok: 11574074 days 1 hour 46 minutes 39 seconds 999 milliseconds / ok: P11574074DT1H46M39.999S');
        Observer.Expect('Boolean', 'E: Value was either too large or too small for an Int32. | AL:Overflow');
        Observer.Expect('Option', 'E: Value was either too large or too small for an Int32. | AL:Overflow');
        Observer.Expect('Enum', 'E: Value was either too large or too small for an Int32. | AL:Overflow');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''999999999999999'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "999999999999999" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "999999999999999" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "999999999999999" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "999999999999999" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "999999999999999" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "999999999999999" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 999999999999999');
        Observer.Expect('Text', 'ok: 999999999999999');
        Observer.Verify();
    end;

    [Test]
    procedure Number_Digits16()
    // CLAIM: the text 1234567890123456 given to a field of every type: it converts for BigInteger, Duration, Code, Text. It raises
    //   for Integer, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '1234567890123456';
        Observer.Observe('Integer', Cells.Cell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.Cell('BigInteger', 'Txt', X));
        Observer.Observe('Duration', Cells.Cell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.Cell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.Cell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.Cell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.Cell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.Cell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.Cell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.Cell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.Cell('Text', 'Txt', X));
        Observer.Expect('Integer', 'E: Value was either too large or too small for an Int32. | AL:Overflow');
        Observer.Expect('BigInteger', 'ok: 1234567890123456');
        Observer.Expect('Duration', 'ok: 14288980 days 5 hours 2 minutes 3 seconds 456 milliseconds / ok: P14288980DT5H2M3.456S');
        Observer.Expect('Boolean', 'E: Value was either too large or too small for an Int32. | AL:Overflow');
        Observer.Expect('Option', 'E: Value was either too large or too small for an Int32. | AL:Overflow');
        Observer.Expect('Enum', 'E: Value was either too large or too small for an Int32. | AL:Overflow');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''1234567890123456'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "1234567890123456" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "1234567890123456" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "1234567890123456" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "1234567890123456" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "1234567890123456" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "1234567890123456" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 1234567890123456');
        Observer.Expect('Text', 'ok: 1234567890123456');
        Observer.Verify();
    end;

    [Test]
    procedure Number_Digits17()
    // CLAIM: the text 12345678901234567 given to a field of every type: it converts for BigInteger, Duration, Code, Text. It
    //   raises for Integer, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '12345678901234567';
        Observer.Observe('Integer', Cells.Cell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.Cell('BigInteger', 'Txt', X));
        Observer.Observe('Duration', Cells.Cell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.Cell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.Cell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.Cell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.Cell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.Cell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.Cell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.Cell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.Cell('Text', 'Txt', X));
        Observer.Expect('Integer', 'E: Value was either too large or too small for an Int32. | AL:Overflow');
        Observer.Expect('BigInteger', 'ok: 12345678901234567');
        Observer.Expect('Duration', 'ok: 142889802 days 2 hours 20 minutes 34 seconds 567 milliseconds / ok: P142889802DT2H20M34.567S');
        Observer.Expect('Boolean', 'E: Value was either too large or too small for an Int32. | AL:Overflow');
        Observer.Expect('Option', 'E: Value was either too large or too small for an Int32. | AL:Overflow');
        Observer.Expect('Enum', 'E: Value was either too large or too small for an Int32. | AL:Overflow');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''12345678901234567'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "12345678901234567" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "12345678901234567" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "12345678901234567" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "12345678901234567" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "12345678901234567" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "12345678901234567" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 12345678901234567');
        Observer.Expect('Text', 'ok: 12345678901234567');
        Observer.Verify();
    end;

    [Test]
    procedure Number_Fraction16()
    // CLAIM: the text 1234567890.123456 given to a field of every type: it converts for Decimal, Code, Text. It raises for
    //   Integer, BigInteger, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '1234567890.123456';
        Observer.Observe('Integer', Cells.Cell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.Cell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.Cell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.Cell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.Cell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.Cell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.Cell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.Cell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.Cell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.Cell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.Cell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.Cell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "1234567890.123456" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "1234567890.123456" can''t be evaluated into type BigInteger. | Evaluate:Format');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
#endif
        Observer.Expect('Decimal', 'ok: 1,234,567,890.123456 / ok: 1234567890.123456');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Duration', 'E: The value "1234567890.123456" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "1234567890.123456" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "1234567890.123456" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "1234567890.123456" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''1234567890.123456'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "1234567890.123456" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "1234567890.123456" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "1234567890.123456" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "1234567890.123456" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "1234567890.123456" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "1234567890.123456" can''t be evaluated into type GUID. | Evaluate:Argument');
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
        Observer.Expect('Code', 'ok: 1234567890.123456');
        Observer.Expect('Text', 'ok: 1234567890.123456');
        Observer.Verify();
    end;

    [Test]
    procedure Number_Fraction17()
    // CLAIM: the text 12345678901234.567 given to a field of every type: it converts for Decimal, Code, Text. It raises for
    //   Integer, BigInteger, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '12345678901234.567';
        Observer.Observe('Integer', Cells.Cell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.Cell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.Cell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.Cell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.Cell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.Cell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.Cell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.Cell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.Cell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.Cell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.Cell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.Cell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "12345678901234.567" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "12345678901234.567" can''t be evaluated into type BigInteger. | Evaluate:Format');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
#endif
        Observer.Expect('Decimal', 'ok: 12,345,678,901,234.567 / ok: 12345678901234.567');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Duration', 'E: The value "12345678901234.567" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "12345678901234.567" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "12345678901234.567" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "12345678901234.567" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''12345678901234.567'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "12345678901234.567" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "12345678901234.567" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "12345678901234.567" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "12345678901234.567" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "12345678901234.567" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "12345678901234.567" can''t be evaluated into type GUID. | Evaluate:Argument');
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
        Observer.Expect('Code', 'ok: 12345678901234.567');
        Observer.Expect('Text', 'ok: 12345678901234.567');
        Observer.Verify();
    end;

    [Test]
    procedure Number_FractionLong()
    // CLAIM: the text 0.1234567890123456789 given to a field of every type: it converts for Decimal, Text. It raises for Integer,
    //   BigInteger, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid, Code. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '0.1234567890123456789';
        Observer.Observe('Integer', Cells.Cell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.Cell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.Cell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.Cell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.Cell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.Cell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.Cell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.Cell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.Cell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.Cell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.Cell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.Cell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "0.1234567890123456789" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "0.1234567890123456789" can''t be evaluated into type BigInteger. | Evaluate:Format');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
#endif
        Observer.Expect('Decimal', 'ok: 0.123456789012345679');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Duration', 'E: The value "0.1234567890123456789" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "0.1234567890123456789" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "0.1234567890123456789" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "0.1234567890123456789" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''0.1234567890123456789'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "0.1234567890123456789" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "0.1234567890123456789" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "0.1234567890123456789" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "0.1234567890123456789" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "0.1234567890123456789" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "0.1234567890123456789" can''t be evaluated into type GUID. | Evaluate:Argument');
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
        Observer.Expect('Code', 'E: The length of the string is 21, but it must be less than or equal to 20 characters. Value: 0.1234567890123456789 | StringLengthExceeded');
        Observer.Expect('Text', 'ok: 0.1234567890123456789');
        Observer.Verify();
    end;

    [Test]
    procedure Number_FractionTiny()
    // CLAIM: the text 0.000000000000000001 given to a field of every type: it converts for Decimal, Code, Text. It raises for
    //   Integer, BigInteger, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '0.000000000000000001';
        Observer.Observe('Integer', Cells.Cell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.Cell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.Cell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.Cell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.Cell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.Cell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.Cell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.Cell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.Cell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.Cell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.Cell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.Cell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "0.000000000000000001" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "0.000000000000000001" can''t be evaluated into type BigInteger. | Evaluate:Format');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
#endif
        Observer.Expect('Decimal', 'ok: 0.000000000000000001');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Duration', 'E: The value "0.000000000000000001" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "0.000000000000000001" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "0.000000000000000001" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "0.000000000000000001" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''0.000000000000000001'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "0.000000000000000001" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "0.000000000000000001" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "0.000000000000000001" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "0.000000000000000001" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "0.000000000000000001" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "0.000000000000000001" can''t be evaluated into type GUID. | Evaluate:Argument');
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
        Observer.Expect('Code', 'ok: 0.000000000000000001');
        Observer.Expect('Text', 'ok: 0.000000000000000001');
        Observer.Verify();
    end;

    [Test]
    procedure Number_FractionZeros()
    // CLAIM: the text 1234.50000000000000000000 given to a field of every type: it converts for Decimal, Text. It raises for
    //   Integer, BigInteger, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid, Code. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '1234.50000000000000000000';
        Observer.Observe('Integer', Cells.Cell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.Cell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.Cell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.Cell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.Cell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.Cell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.Cell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.Cell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.Cell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.Cell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.Cell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.Cell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "1234.50000000000000000000" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "1234.50000000000000000000" can''t be evaluated into type BigInteger. | Evaluate:Format');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
#endif
        Observer.Expect('Decimal', 'ok: 1,234.5 / ok: 1234.5');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Duration', 'E: The value "1234.50000000000000000000" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "1234.50000000000000000000" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "1234.50000000000000000000" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "1234.50000000000000000000" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''1234.50000000000000000000'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "1234.50000000000000000000" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "1234.50000000000000000000" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "1234.50000000000000000000" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "1234.50000000000000000000" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "1234.50000000000000000000" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "1234.50000000000000000000" can''t be evaluated into type GUID. | Evaluate:Argument');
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
        Observer.Expect('Code', 'E: The length of the string is 25, but it must be less than or equal to 20 characters. Value: 1234.50000000000000000000 | StringLengthExceeded');
        Observer.Expect('Text', 'ok: 1234.50000000000000000000');
        Observer.Verify();
    end;

    [Test]
    procedure Number_LeadingZeros()
    // CLAIM: the text 00000000000000000000005 given to a field of every type: it converts for Integer, BigInteger, Decimal,
    //   Duration, Boolean, Option, Enum, Text. It raises for Date, Time, DateTime, Guid, Code. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '00000000000000000000005';
        Observer.Observe('Integer', Cells.Cell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.Cell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.Cell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.Cell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.Cell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.Cell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.Cell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.Cell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.Cell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.Cell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.Cell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.Cell('Text', 'Txt', X));
        Observer.Expect('Integer', 'ok: 5');
        Observer.Expect('BigInteger', 'ok: 5');
        Observer.Expect('Decimal', 'ok: 5');
        Observer.Expect('Duration', 'ok: 5 milliseconds / ok: P0DT0H0M0.005S');
        Observer.Expect('Boolean', 'ok: Yes / ok: true');
        Observer.Expect('Option', 'ok: 5');
        Observer.Expect('Enum', 'ok: 5');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: The format of the Date ''00000000000000000000005'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "00000000000000000000005" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "00000000000000000000005" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "00000000000000000000005" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "00000000000000000000005" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "00000000000000000000005" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "00000000000000000000005" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Time', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('DateTime', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'E: The length of the string is 23, but it must be less than or equal to 20 characters. Value: 00000000000000000000005 | StringLengthExceeded');
        Observer.Expect('Text', 'ok: 00000000000000000000005');
        Observer.Verify();
    end;

    [Test]
    procedure Number_Groups3()
    // CLAIM: the text 1,234.5 given to a field of every type: it converts for Decimal, Code, Text. It raises for Integer,
    //   BigInteger, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '1,234.5';
        Observer.Observe('Integer', Cells.Cell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.Cell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.Cell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.Cell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.Cell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.Cell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.Cell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.Cell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.Cell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.Cell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.Cell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.Cell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "1,234.5" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "1,234.5" can''t be evaluated into type BigInteger. | Evaluate:Format');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
#endif
        Observer.Expect('Decimal', 'ok: 1,234.5 / ok: 1234.5');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Duration', 'E: The value "1,234.5" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "1,234.5" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "1,234.5" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "1,234.5" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''1,234.5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "1,234.5" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "1,234.5" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "1,234.5" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "1,234.5" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "1,234.5" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "1,234.5" can''t be evaluated into type GUID. | Evaluate:Argument');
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
        Observer.Expect('Code', 'ok: 1,234.5');
        Observer.Expect('Text', 'ok: 1,234.5');
        Observer.Verify();
    end;

    [Test]
    procedure Number_GroupOdd()
    // CLAIM: the text 1,2,3 given to a field of every type: it converts for Decimal, Code, Text. It raises for Integer,
    //   BigInteger, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '1,2,3';
        Observer.Observe('Integer', Cells.Cell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.Cell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.Cell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.Cell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.Cell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.Cell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.Cell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.Cell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.Cell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.Cell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.Cell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.Cell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "1,2,3" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "1,2,3" can''t be evaluated into type BigInteger. | Evaluate:Format');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
#endif
        Observer.Expect('Decimal', 'ok: 123');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Duration', 'E: The value "1,2,3" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "1,2,3" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "1,2,3" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "1,2,3" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''1,2,3'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "1,2,3" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "1,2,3" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "1,2,3" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "1,2,3" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "1,2,3" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "1,2,3" can''t be evaluated into type GUID. | Evaluate:Argument');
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
        Observer.Expect('Code', 'ok: 1,2,3');
        Observer.Expect('Text', 'ok: 1,2,3');
        Observer.Verify();
    end;

    [Test]
    procedure Number_GroupOddFraction()
    // CLAIM: the text 12,34.5 given to a field of every type: it converts for Decimal, Code, Text. It raises for Integer,
    //   BigInteger, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '12,34.5';
        Observer.Observe('Integer', Cells.Cell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.Cell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.Cell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.Cell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.Cell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.Cell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.Cell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.Cell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.Cell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.Cell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.Cell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.Cell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "12,34.5" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "12,34.5" can''t be evaluated into type BigInteger. | Evaluate:Format');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
#endif
        Observer.Expect('Decimal', 'ok: 1,234.5 / ok: 1234.5');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Duration', 'E: The value "12,34.5" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "12,34.5" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "12,34.5" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "12,34.5" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''12,34.5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "12,34.5" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "12,34.5" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "12,34.5" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "12,34.5" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "12,34.5" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "12,34.5" can''t be evaluated into type GUID. | Evaluate:Argument');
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
        Observer.Expect('Code', 'ok: 12,34.5');
        Observer.Expect('Text', 'ok: 12,34.5');
        Observer.Verify();
    end;

    [Test]
    procedure Number_GroupNoFraction()
    // CLAIM: the text 1234,567 given to a field of every type: it converts for Decimal, Code, Text. It raises for Integer,
    //   BigInteger, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '1234,567';
        Observer.Observe('Integer', Cells.Cell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.Cell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.Cell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.Cell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.Cell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.Cell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.Cell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.Cell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.Cell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.Cell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.Cell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.Cell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "1234,567" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "1234,567" can''t be evaluated into type BigInteger. | Evaluate:Format');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
#endif
        Observer.Expect('Decimal', 'ok: 1,234,567 / ok: 1234567');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Duration', 'E: The value "1234,567" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "1234,567" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "1234,567" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "1234,567" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''1234,567'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "1234,567" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "1234,567" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "1234,567" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "1234,567" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "1234,567" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "1234,567" can''t be evaluated into type GUID. | Evaluate:Argument');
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
        Observer.Expect('Code', 'ok: 1234,567');
        Observer.Expect('Text', 'ok: 1234,567');
        Observer.Verify();
    end;

    [Test]
    procedure Number_GermanGroup()
    // CLAIM: the text 1.234,5 given to a field of every type: it converts for Code, Text. It raises for Integer, BigInteger,
    //   Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '1.234,5';
        Observer.Observe('Integer', Cells.Cell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.Cell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.Cell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.Cell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.Cell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.Cell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.Cell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.Cell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.Cell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.Cell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.Cell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.Cell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "1.234,5" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "1.234,5" can''t be evaluated into type BigInteger. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: The value "1.234,5" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('Duration', 'E: The value "1.234,5" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "1.234,5" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "1.234,5" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "1.234,5" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''1.234,5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "1.234,5" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "1.234,5" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "1.234,5" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "1.234,5" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "1.234,5" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "1.234,5" can''t be evaluated into type GUID. | Evaluate:Argument');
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
        Observer.Expect('Code', 'ok: 1.234,5');
        Observer.Expect('Text', 'ok: 1.234,5');
        Observer.Verify();
    end;

    [Test]
    procedure Number_TwoPoints()
    // CLAIM: the text 1..5 given to a field of every type: it converts for Code, Text. It raises for Integer, BigInteger, Decimal,
    //   Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '1..5';
        Observer.Observe('Integer', Cells.Cell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.Cell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.Cell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.Cell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.Cell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.Cell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.Cell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.Cell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.Cell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.Cell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.Cell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.Cell('Text', 'Txt', X));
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
    procedure Number_PointsApart()
    // CLAIM: the text 1.2.3 given to a field of every type: it converts for Code, Text. It raises for Integer, BigInteger,
    //   Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '1.2.3';
        Observer.Observe('Integer', Cells.Cell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.Cell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.Cell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.Cell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.Cell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.Cell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.Cell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.Cell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.Cell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.Cell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.Cell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.Cell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "1.2.3" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "1.2.3" can''t be evaluated into type BigInteger. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: The value "1.2.3" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('Duration', 'E: The value "1.2.3" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "1.2.3" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "1.2.3" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "1.2.3" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''1.2.3'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "1.2.3" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "1.2.3" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "1.2.3" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "1.2.3" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "1.2.3" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "1.2.3" can''t be evaluated into type GUID. | Evaluate:Argument');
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
        Observer.Expect('Code', 'ok: 1.2.3');
        Observer.Expect('Text', 'ok: 1.2.3');
        Observer.Verify();
    end;

    [Test]
    procedure Number_CommaFirst()
    // CLAIM: the text ,5 given to a field of every type: it converts for Code, Text. It raises for Integer, BigInteger, Decimal,
    //   Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := ',5';
        Observer.Observe('Integer', Cells.Cell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.Cell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.Cell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.Cell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.Cell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.Cell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.Cell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.Cell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.Cell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.Cell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.Cell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.Cell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value ",5" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value ",5" can''t be evaluated into type BigInteger. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: The value ",5" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('Duration', 'E: The value ",5" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value ",5" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value ",5" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value ",5" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date '',5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value ",5" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value ",5" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value ",5" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value ",5" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value ",5" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value ",5" can''t be evaluated into type GUID. | Evaluate:Argument');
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
        Observer.Expect('Code', 'ok: ,5');
        Observer.Expect('Text', 'ok: ,5');
        Observer.Verify();
    end;

    [Test]
    procedure Number_CommaLast()
    // CLAIM: the text 5, given to a field of every type: it converts for Decimal, Code, Text. It raises for Integer, BigInteger,
    //   Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '5,';
        Observer.Observe('Integer', Cells.Cell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.Cell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.Cell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.Cell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.Cell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.Cell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.Cell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.Cell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.Cell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.Cell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.Cell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.Cell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "5," can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "5," can''t be evaluated into type BigInteger. | Evaluate:Format');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
#endif
        Observer.Expect('Decimal', 'ok: 5');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Duration', 'E: The value "5," can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "5," can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "5," can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "5," can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''5,'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "5," can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "5," can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "5," can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "5," can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "5," can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "5," can''t be evaluated into type GUID. | Evaluate:Argument');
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
        Observer.Expect('Code', 'ok: 5,');
        Observer.Expect('Text', 'ok: 5,');
        Observer.Verify();
    end;

    [Test]
    procedure Number_Apostrophe()
    // CLAIM: the text 1'234 given to a field of every type: it converts for Code, Text. It raises for Integer, BigInteger,
    //   Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '1''234';
        Observer.Observe('Integer', Cells.Cell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.Cell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.Cell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.Cell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.Cell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.Cell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.Cell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.Cell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.Cell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.Cell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.Cell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.Cell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "1''234" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "1''234" can''t be evaluated into type BigInteger. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: The value "1''234" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('Duration', 'E: The value "1''234" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "1''234" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "1''234" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "1''234" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''1''234'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "1''234" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "1''234" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "1''234" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "1''234" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "1''234" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "1''234" can''t be evaluated into type GUID. | Evaluate:Argument');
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
        Observer.Expect('Code', 'ok: 1''234');
        Observer.Expect('Text', 'ok: 1''234');
        Observer.Verify();
    end;

    [Test]
    procedure Number_BlankGroup()
    // CLAIM: the text 1 234,5 given to a field of every type: it converts for Code, Text. It raises for Integer, BigInteger,
    //   Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '1 234,5';
        Observer.Observe('Integer', Cells.Cell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.Cell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.Cell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.Cell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.Cell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.Cell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.Cell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.Cell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.Cell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.Cell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.Cell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.Cell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "1 234,5" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "1 234,5" can''t be evaluated into type BigInteger. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: The value "1 234,5" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('Duration', 'E: The value "1 234,5" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "1 234,5" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "1 234,5" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "1 234,5" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''1 234,5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "1 234,5" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "1 234,5" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "1 234,5" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "1 234,5" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "1 234,5" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "1 234,5" can''t be evaluated into type GUID. | Evaluate:Argument');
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
        Observer.Expect('Code', 'ok: 1 234,5');
        Observer.Expect('Text', 'ok: 1 234,5');
        Observer.Verify();
    end;

    [Test]
    procedure Number_MinusGroups()
    // CLAIM: the text -1,234.5 given to a field of every type: it converts for Decimal, Code, Text. It raises for Integer,
    //   BigInteger, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '-1,234.5';
        Observer.Observe('Integer', Cells.Cell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.Cell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.Cell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.Cell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.Cell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.Cell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.Cell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.Cell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.Cell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.Cell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.Cell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.Cell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "-1,234.5" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "-1,234.5" can''t be evaluated into type BigInteger. | Evaluate:Format');
#else
        Observer.Expect('Integer', 'E: The type NavInteger is unknown. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: The type NavBigInteger is unknown. | NotSupportedType');
#endif
        Observer.Expect('Decimal', 'ok: -1,234.5 / ok: -1234.5');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Duration', 'E: The value "-1,234.5" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "-1,234.5" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "-1,234.5" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "-1,234.5" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''-1,234.5'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "-1,234.5" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "-1,234.5" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "-1,234.5" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "-1,234.5" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "-1,234.5" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "-1,234.5" can''t be evaluated into type GUID. | Evaluate:Argument');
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
        Observer.Expect('Code', 'ok: -1,234.5');
        Observer.Expect('Text', 'ok: -1,234.5');
        Observer.Verify();
    end;

    [Test]
    procedure Number_GroupInFraction()
    // CLAIM: the text 1.234,567 given to a field of every type: it converts for Code, Text. It raises for Integer, BigInteger,
    //   Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '1.234,567';
        Observer.Observe('Integer', Cells.Cell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.Cell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.Cell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.Cell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.Cell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.Cell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.Cell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.Cell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.Cell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.Cell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.Cell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.Cell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: The value "1.234,567" can''t be evaluated into type Integer. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: The value "1.234,567" can''t be evaluated into type BigInteger. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: The value "1.234,567" can''t be evaluated into type Decimal. | Evaluate:Format');
        Observer.Expect('Duration', 'E: The value "1.234,567" can''t be evaluated into type Duration. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: The value "1.234,567" can''t be evaluated into type Boolean. | Evaluate:Format');
        Observer.Expect('Option', 'E: The value "1.234,567" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Enum', 'E: The value "1.234,567" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Date', 'E: The format of the Date ''1.234,567'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: The value "1.234,567" can''t be evaluated into type Time. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: The value "1.234,567" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "1.234,567" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "1.234,567" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "1.234,567" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "1.234,567" can''t be evaluated into type GUID. | Evaluate:Argument');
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
        Observer.Expect('Code', 'ok: 1.234,567');
        Observer.Expect('Text', 'ok: 1.234,567');
        Observer.Verify();
    end;

    [Test]
    procedure Member_Groesse()
    // CLAIM: the text 'Größe' given to an Option field that has the members Größe, Level 1 and A-1 (Members) and to one that has
    //   not (Option), under GlobalLanguage 1033 and 1031: it raises in every case.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
        Y: Code[50];
    begin
        Initialize();
        X := 'Größe';
        Y := 'Größe';
        Observer.Observe('Members, 1033', Cells.Cell('Members', 'Txt', X));
        Observer.Observe('Members, 1031', Cells.GermanCell('Members', 'Txt', X));
        Observer.Observe('Option, 1033', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Option, 1031', Cells.GermanCell('Option', 'Txt', X));
        Observer.Observe('Members, Code 1033', Cells.Cell('Members', 'Cod', Y));
        Observer.Observe('Members, Code 1031', Cells.GermanCell('Members', 'Cod', Y));
        Observer.Observe('Option, Code 1033', Cells.Cell('Option', 'Cod', Y));
        Observer.Observe('Option, Code 1031', Cells.GermanCell('Option', 'Cod', Y));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Members, 1033', 'E: The value "Größe" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Members, 1031', 'E: Der Wert „Größe“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option, 1033', 'E: The value "Größe" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Option, 1031', 'E: Der Wert „Größe“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Members, Code 1033', 'E: The value "GRÖßE" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Members, Code 1031', 'E: Der Wert „GRÖßE“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option, Code 1033', 'E: The value "GRÖßE" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Option, Code 1031', 'E: Der Wert „GRÖßE“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
#else
        Observer.Expect('Members, 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Members, 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Option, 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Option, 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Members, Code 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Members, Code 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Option, Code 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Option, Code 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Member_GroesseLower()
    // CLAIM: the text 'größe' given to an Option field that has the members Größe, Level 1 and A-1 (Members) and to one that has
    //   not (Option), under GlobalLanguage 1033 and 1031: it raises in every case.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
        Y: Code[50];
    begin
        Initialize();
        X := 'größe';
        Y := 'größe';
        Observer.Observe('Members, 1033', Cells.Cell('Members', 'Txt', X));
        Observer.Observe('Members, 1031', Cells.GermanCell('Members', 'Txt', X));
        Observer.Observe('Option, 1033', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Option, 1031', Cells.GermanCell('Option', 'Txt', X));
        Observer.Observe('Members, Code 1033', Cells.Cell('Members', 'Cod', Y));
        Observer.Observe('Members, Code 1031', Cells.GermanCell('Members', 'Cod', Y));
        Observer.Observe('Option, Code 1033', Cells.Cell('Option', 'Cod', Y));
        Observer.Observe('Option, Code 1031', Cells.GermanCell('Option', 'Cod', Y));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Members, 1033', 'E: The value "größe" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Members, 1031', 'E: Der Wert „größe“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option, 1033', 'E: The value "größe" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Option, 1031', 'E: Der Wert „größe“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Members, Code 1033', 'E: The value "GRÖßE" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Members, Code 1031', 'E: Der Wert „GRÖßE“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option, Code 1033', 'E: The value "GRÖßE" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Option, Code 1031', 'E: Der Wert „GRÖßE“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
#else
        Observer.Expect('Members, 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Members, 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Option, 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Option, 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Members, Code 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Members, Code 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Option, Code 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Option, Code 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Member_GroesseUpper()
    // CLAIM: the text 'GRÖßE' given to an Option field that has the members Größe, Level 1 and A-1 (Members) and to one that has
    //   not (Option), under GlobalLanguage 1033 and 1031: it raises in every case.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
        Y: Code[50];
    begin
        Initialize();
        X := 'GRÖßE';
        Y := 'GRÖßE';
        Observer.Observe('Members, 1033', Cells.Cell('Members', 'Txt', X));
        Observer.Observe('Members, 1031', Cells.GermanCell('Members', 'Txt', X));
        Observer.Observe('Option, 1033', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Option, 1031', Cells.GermanCell('Option', 'Txt', X));
        Observer.Observe('Members, Code 1033', Cells.Cell('Members', 'Cod', Y));
        Observer.Observe('Members, Code 1031', Cells.GermanCell('Members', 'Cod', Y));
        Observer.Observe('Option, Code 1033', Cells.Cell('Option', 'Cod', Y));
        Observer.Observe('Option, Code 1031', Cells.GermanCell('Option', 'Cod', Y));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Members, 1033', 'E: The value "GRÖßE" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Members, 1031', 'E: Der Wert „GRÖßE“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option, 1033', 'E: The value "GRÖßE" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Option, 1031', 'E: Der Wert „GRÖßE“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Members, Code 1033', 'E: The value "GRÖßE" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Members, Code 1031', 'E: Der Wert „GRÖßE“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option, Code 1033', 'E: The value "GRÖßE" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Option, Code 1031', 'E: Der Wert „GRÖßE“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
#else
        Observer.Expect('Members, 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Members, 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Option, 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Option, 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Members, Code 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Members, Code 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Option, Code 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Option, Code 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Member_Level1()
    // CLAIM: the text 'Level 1' given to an Option field that has the members Größe, Level 1 and A-1 (Members) and to one that has
    //   not (Option), under GlobalLanguage 1033 and 1031: it raises in every case.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
        Y: Code[50];
    begin
        Initialize();
        X := 'Level 1';
        Y := 'Level 1';
        Observer.Observe('Members, 1033', Cells.Cell('Members', 'Txt', X));
        Observer.Observe('Members, 1031', Cells.GermanCell('Members', 'Txt', X));
        Observer.Observe('Option, 1033', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Option, 1031', Cells.GermanCell('Option', 'Txt', X));
        Observer.Observe('Members, Code 1033', Cells.Cell('Members', 'Cod', Y));
        Observer.Observe('Members, Code 1031', Cells.GermanCell('Members', 'Cod', Y));
        Observer.Observe('Option, Code 1033', Cells.Cell('Option', 'Cod', Y));
        Observer.Observe('Option, Code 1031', Cells.GermanCell('Option', 'Cod', Y));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Members, 1033', 'E: The value "Level 1" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Members, 1031', 'E: Der Wert „Level 1“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option, 1033', 'E: The value "Level 1" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Option, 1031', 'E: Der Wert „Level 1“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Members, Code 1033', 'E: The value "LEVEL 1" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Members, Code 1031', 'E: Der Wert „LEVEL 1“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option, Code 1033', 'E: The value "LEVEL 1" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Option, Code 1031', 'E: Der Wert „LEVEL 1“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
#else
        Observer.Expect('Members, 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Members, 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Option, 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Option, 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Members, Code 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Members, Code 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Option, Code 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Option, Code 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Member_Level1Lower()
    // CLAIM: the text 'level 1' given to an Option field that has the members Größe, Level 1 and A-1 (Members) and to one that has
    //   not (Option), under GlobalLanguage 1033 and 1031: it raises in every case.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
        Y: Code[50];
    begin
        Initialize();
        X := 'level 1';
        Y := 'level 1';
        Observer.Observe('Members, 1033', Cells.Cell('Members', 'Txt', X));
        Observer.Observe('Members, 1031', Cells.GermanCell('Members', 'Txt', X));
        Observer.Observe('Option, 1033', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Option, 1031', Cells.GermanCell('Option', 'Txt', X));
        Observer.Observe('Members, Code 1033', Cells.Cell('Members', 'Cod', Y));
        Observer.Observe('Members, Code 1031', Cells.GermanCell('Members', 'Cod', Y));
        Observer.Observe('Option, Code 1033', Cells.Cell('Option', 'Cod', Y));
        Observer.Observe('Option, Code 1031', Cells.GermanCell('Option', 'Cod', Y));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Members, 1033', 'E: The value "level 1" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Members, 1031', 'E: Der Wert „level 1“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option, 1033', 'E: The value "level 1" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Option, 1031', 'E: Der Wert „level 1“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Members, Code 1033', 'E: The value "LEVEL 1" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Members, Code 1031', 'E: Der Wert „LEVEL 1“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option, Code 1033', 'E: The value "LEVEL 1" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Option, Code 1031', 'E: Der Wert „LEVEL 1“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
#else
        Observer.Expect('Members, 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Members, 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Option, 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Option, 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Members, Code 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Members, Code 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Option, Code 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Option, Code 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Member_Level()
    // CLAIM: the text 'Level' given to an Option field that has the members Größe, Level 1 and A-1 (Members) and to one that has
    //   not (Option), under GlobalLanguage 1033 and 1031: it raises in every case.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
        Y: Code[50];
    begin
        Initialize();
        X := 'Level';
        Y := 'Level';
        Observer.Observe('Members, 1033', Cells.Cell('Members', 'Txt', X));
        Observer.Observe('Members, 1031', Cells.GermanCell('Members', 'Txt', X));
        Observer.Observe('Option, 1033', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Option, 1031', Cells.GermanCell('Option', 'Txt', X));
        Observer.Observe('Members, Code 1033', Cells.Cell('Members', 'Cod', Y));
        Observer.Observe('Members, Code 1031', Cells.GermanCell('Members', 'Cod', Y));
        Observer.Observe('Option, Code 1033', Cells.Cell('Option', 'Cod', Y));
        Observer.Observe('Option, Code 1031', Cells.GermanCell('Option', 'Cod', Y));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Members, 1033', 'E: The value "Level" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Members, 1031', 'E: Der Wert „Level“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option, 1033', 'E: The value "Level" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Option, 1031', 'E: Der Wert „Level“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Members, Code 1033', 'E: The value "LEVEL" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Members, Code 1031', 'E: Der Wert „LEVEL“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option, Code 1033', 'E: The value "LEVEL" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Option, Code 1031', 'E: Der Wert „LEVEL“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
#else
        Observer.Expect('Members, 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Members, 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Option, 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Option, 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Members, Code 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Members, Code 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Option, Code 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Option, Code 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Member_A1()
    // CLAIM: the text 'A-1' given to an Option field that has the members Größe, Level 1 and A-1 (Members) and to one that has not
    //   (Option), under GlobalLanguage 1033 and 1031: it raises in every case.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
        Y: Code[50];
    begin
        Initialize();
        X := 'A-1';
        Y := 'A-1';
        Observer.Observe('Members, 1033', Cells.Cell('Members', 'Txt', X));
        Observer.Observe('Members, 1031', Cells.GermanCell('Members', 'Txt', X));
        Observer.Observe('Option, 1033', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Option, 1031', Cells.GermanCell('Option', 'Txt', X));
        Observer.Observe('Members, Code 1033', Cells.Cell('Members', 'Cod', Y));
        Observer.Observe('Members, Code 1031', Cells.GermanCell('Members', 'Cod', Y));
        Observer.Observe('Option, Code 1033', Cells.Cell('Option', 'Cod', Y));
        Observer.Observe('Option, Code 1031', Cells.GermanCell('Option', 'Cod', Y));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Members, 1033', 'E: The value "A-1" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Members, 1031', 'E: Der Wert „A-1“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option, 1033', 'E: The value "A-1" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Option, 1031', 'E: Der Wert „A-1“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Members, Code 1033', 'E: The value "A-1" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Members, Code 1031', 'E: Der Wert „A-1“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option, Code 1033', 'E: The value "A-1" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Option, Code 1031', 'E: Der Wert „A-1“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
#else
        Observer.Expect('Members, 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Members, 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Option, 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Option, 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Members, Code 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Members, Code 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Option, Code 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Option, Code 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Member_A()
    // CLAIM: the text 'A' given to an Option field that has the members Größe, Level 1 and A-1 (Members) and to one that has not
    //   (Option), under GlobalLanguage 1033 and 1031: it raises in every case.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
        Y: Code[50];
    begin
        Initialize();
        X := 'A';
        Y := 'A';
        Observer.Observe('Members, 1033', Cells.Cell('Members', 'Txt', X));
        Observer.Observe('Members, 1031', Cells.GermanCell('Members', 'Txt', X));
        Observer.Observe('Option, 1033', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Option, 1031', Cells.GermanCell('Option', 'Txt', X));
        Observer.Observe('Members, Code 1033', Cells.Cell('Members', 'Cod', Y));
        Observer.Observe('Members, Code 1031', Cells.GermanCell('Members', 'Cod', Y));
        Observer.Observe('Option, Code 1033', Cells.Cell('Option', 'Cod', Y));
        Observer.Observe('Option, Code 1031', Cells.GermanCell('Option', 'Cod', Y));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Members, 1033', 'E: The value "A" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Members, 1031', 'E: Der Wert „A“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option, 1033', 'E: The value "A" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Option, 1031', 'E: Der Wert „A“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Members, Code 1033', 'E: The value "A" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Members, Code 1031', 'E: Der Wert „A“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option, Code 1033', 'E: The value "A" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Option, Code 1031', 'E: Der Wert „A“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
#else
        Observer.Expect('Members, 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Members, 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Option, 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Option, 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Members, Code 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Members, Code 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Option, Code 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Option, Code 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Member_Two()
    // CLAIM: the text '2' given to an Option field that has the members Größe, Level 1 and A-1 (Members) and to one that has not
    //   (Option), under GlobalLanguage 1033 and 1031: it converts in every case.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
        Y: Code[50];
    begin
        Initialize();
        X := '2';
        Y := '2';
        Observer.Observe('Members, 1033', Cells.Cell('Members', 'Txt', X));
        Observer.Observe('Members, 1031', Cells.GermanCell('Members', 'Txt', X));
        Observer.Observe('Option, 1033', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Option, 1031', Cells.GermanCell('Option', 'Txt', X));
        Observer.Observe('Members, Code 1033', Cells.Cell('Members', 'Cod', Y));
        Observer.Observe('Members, Code 1031', Cells.GermanCell('Members', 'Cod', Y));
        Observer.Observe('Option, Code 1033', Cells.Cell('Option', 'Cod', Y));
        Observer.Observe('Option, Code 1031', Cells.GermanCell('Option', 'Cod', Y));
        Observer.Expect('Members, 1033', 'ok: Level 1 / ok: 2');
        Observer.Expect('Members, 1031', 'ok: Level 1 / ok: 2');
        Observer.Expect('Option, 1033', 'ok: Active / ok: 2');
        Observer.Expect('Option, 1031', 'ok: Active / ok: 2');
        Observer.Expect('Members, Code 1033', 'ok: Level 1 / ok: 2');
        Observer.Expect('Members, Code 1031', 'ok: Level 1 / ok: 2');
        Observer.Expect('Option, Code 1033', 'ok: Active / ok: 2');
        Observer.Expect('Option, Code 1031', 'ok: Active / ok: 2');
        Observer.Verify();
    end;

    [Test]
    procedure Member_Nine()
    // CLAIM: the text '9' given to an Option field that has the members Größe, Level 1 and A-1 (Members) and to one that has not
    //   (Option), under GlobalLanguage 1033 and 1031: it converts in every case.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
        Y: Code[50];
    begin
        Initialize();
        X := '9';
        Y := '9';
        Observer.Observe('Members, 1033', Cells.Cell('Members', 'Txt', X));
        Observer.Observe('Members, 1031', Cells.GermanCell('Members', 'Txt', X));
        Observer.Observe('Option, 1033', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Option, 1031', Cells.GermanCell('Option', 'Txt', X));
        Observer.Observe('Members, Code 1033', Cells.Cell('Members', 'Cod', Y));
        Observer.Observe('Members, Code 1031', Cells.GermanCell('Members', 'Cod', Y));
        Observer.Observe('Option, Code 1033', Cells.Cell('Option', 'Cod', Y));
        Observer.Observe('Option, Code 1031', Cells.GermanCell('Option', 'Cod', Y));
        Observer.Expect('Members, 1033', 'ok: 9');
        Observer.Expect('Members, 1031', 'ok: 9');
        Observer.Expect('Option, 1033', 'ok: 9');
        Observer.Expect('Option, 1031', 'ok: 9');
        Observer.Expect('Members, Code 1033', 'ok: 9');
        Observer.Expect('Members, Code 1031', 'ok: 9');
        Observer.Expect('Option, Code 1033', 'ok: 9');
        Observer.Expect('Option, Code 1031', 'ok: 9');
        Observer.Verify();
    end;

    [Test]
    procedure Member_Blank()
    // CLAIM: the text ' ' given to an Option field that has the members Größe, Level 1 and A-1 (Members) and to one that has not
    //   (Option), under GlobalLanguage 1033 and 1031: it raises in every case.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
        Y: Code[50];
    begin
        Initialize();
        X := ' ';
        Y := ' ';
        Observer.Observe('Members, 1033', Cells.Cell('Members', 'Txt', X));
        Observer.Observe('Members, 1031', Cells.GermanCell('Members', 'Txt', X));
        Observer.Observe('Option, 1033', Cells.Cell('Option', 'Txt', X));
        Observer.Observe('Option, 1031', Cells.GermanCell('Option', 'Txt', X));
        Observer.Observe('Members, Code 1033', Cells.Cell('Members', 'Cod', Y));
        Observer.Observe('Members, Code 1031', Cells.GermanCell('Members', 'Cod', Y));
        Observer.Observe('Option, Code 1033', Cells.Cell('Option', 'Cod', Y));
        Observer.Observe('Option, Code 1031', Cells.GermanCell('Option', 'Cod', Y));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Members, 1033', 'E: The value " " can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Members, 1031', 'E: Der Wert „ “ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option, 1033', 'E: The value " " can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Option, 1031', 'E: Der Wert „ “ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Members, Code 1033', 'E: The value "" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Members, Code 1031', 'E: Der Wert „“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option, Code 1033', 'E: The value "" can''t be evaluated into type Option. | Evaluate:Format');
        Observer.Expect('Option, Code 1031', 'E: Der Wert „“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
#else
        Observer.Expect('Members, 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Members, 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Option, 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Option, 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Members, Code 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Members, Code 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Option, Code 1033', 'E: The type NavOption is unknown. | NotSupportedType');
        Observer.Expect('Option, Code 1031', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure TwoValues_Midnight()
    // CLAIM: SetRange and SetFilter with two values, one or both of them the Time 000000T, on a Date and a DateTime field: it
    //   converts for Date, midnight, midnight; Date, midnight, a Date; Date, a Date, midnight; DateTime, midnight, midnight;
    //   DateTime, midnight, noon; DateTime, noon, midnight; DateTime, midnight, a Date; DateTime, a Date, midnight. It raises for
    //   Date, midnight, noon; Date, noon, midnight.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('Date, midnight, midnight', Cells.TwoValues('Date', 000000T, 000000T));
        Observer.Observe('Date, midnight, noon', Cells.TwoValues('Date', 000000T, 120000T));
        Observer.Observe('Date, noon, midnight', Cells.TwoValues('Date', 120000T, 000000T));
        Observer.Observe('Date, midnight, a Date', Cells.TwoValues('Date', 000000T, 20260117D));
        Observer.Observe('Date, a Date, midnight', Cells.TwoValues('Date', 20260117D, 000000T));
        Observer.Observe('DateTime, midnight, midnight', Cells.TwoValues('DateTime', 000000T, 000000T));
        Observer.Observe('DateTime, midnight, noon', Cells.TwoValues('DateTime', 000000T, 120000T));
        Observer.Observe('DateTime, noon, midnight', Cells.TwoValues('DateTime', 120000T, 000000T));
        Observer.Observe('DateTime, midnight, a Date', Cells.TwoValues('DateTime', 000000T, 20260117D));
        Observer.Observe('DateTime, a Date, midnight', Cells.TwoValues('DateTime', 20260117D, 000000T));
        Observer.Expect('Date, midnight, midnight', 'ok: 01/01/0000 / ok: 01/01/0000..01/01/0000 / ok: 01/01/0000|01/01/0000');
        Observer.Expect('Date, midnight, noon', 'E: The date is not valid. | DateInvalid / E: The date is not valid. | DateInvalid / E: The date is not valid. | DateInvalid');
        Observer.Expect('Date, noon, midnight', 'E: The date is not valid. | DateInvalid / E: The date is not valid. | DateInvalid / E: The date is not valid. | DateInvalid');
        Observer.Expect('Date, midnight, a Date', 'ok: 01/01/0000..01/17/26 / ok: 01/01/0000..01/17/26 / ok: 01/01/0000|01/17/26');
        Observer.Expect('Date, a Date, midnight', 'ok: 01/17/26..01/01/0000 / ok: 01/17/26..01/01/0000 / ok: 01/17/26|01/01/0000');
        Observer.Expect('DateTime, midnight, midnight', 'ok: 01/01/0000 12:00 AM / ok: 01/01/0000 12:00 AM..01/02/0001 11:59:59 PM / ok: 01/01/0000 12:00 AM|01/01/0000 12:00 AM');
        Observer.Expect('DateTime, midnight, noon', 'ok: 01/01/0000 12:00 AM..01/02/0001 12:00 PM / ok: 01/01/0000 12:00 AM..01/02/0001 12:00 PM / ok: 01/01/0000 12:00 AM|01/02/0001 12:00 PM');
        Observer.Expect('DateTime, noon, midnight', 'ok: 01/02/0001 12:00 PM..01/01/0000 12:00 AM / ok: 01/02/0001 12:00 PM..01/02/0001 11:59:59 PM / ok: 01/02/0001 12:00 PM|01/01/0000 12:00 AM');
        Observer.Expect('DateTime, midnight, a Date', 'ok: 01/01/0000 12:00 AM..01/17/26 12:00 AM / ok: 01/01/0000 12:00 AM..01/17/26 11:59:59 PM / ok: 01/01/0000 12:00 AM|01/17/26 12:00 AM');
        Observer.Expect('DateTime, a Date, midnight', 'ok: 01/17/26 12:00 AM..01/01/0000 12:00 AM / ok: 01/17/26 12:00 AM..01/02/0001 11:59:59 PM / ok: 01/17/26 12:00 AM|01/01/0000 12:00 AM');
        Observer.Verify();
    end;

    [Test]
    procedure TwoValues_LargestBigInteger()
    // CLAIM: SetRange and SetFilter with two values, one or both of them the largest BigInteger, on an Integer, an Option and an
    //   Enum field: it raises in every case.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('Integer, largest, largest', Cells.TwoValues('Integer', 9223372036854775807L, 9223372036854775807L));
        Observer.Observe('Integer, largest, 1', Cells.TwoValues('Integer', 9223372036854775807L, 1));
        Observer.Observe('Integer, 1, largest', Cells.TwoValues('Integer', 1, 9223372036854775807L));
        Observer.Observe('Option, largest, largest', Cells.TwoValues('Option', 9223372036854775807L, 9223372036854775807L));
        Observer.Observe('Option, largest, 1', Cells.TwoValues('Option', 9223372036854775807L, 1));
        Observer.Observe('Option, 1, largest', Cells.TwoValues('Option', 1, 9223372036854775807L));
        Observer.Observe('Enum, largest, largest', Cells.TwoValues('Enum', 9223372036854775807L, 9223372036854775807L));
        Observer.Observe('Enum, largest, 1', Cells.TwoValues('Enum', 9223372036854775807L, 1));
        Observer.Observe('Enum, 1, largest', Cells.TwoValues('Enum', 1, 9223372036854775807L));
        Observer.Expect('Integer, largest, largest', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow / E: Arithmetic operation resulted in an overflow. | AL:Overflow / E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('Integer, largest, 1', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow / E: Arithmetic operation resulted in an overflow. | AL:Overflow / E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('Integer, 1, largest', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow / E: Arithmetic operation resulted in an overflow. | AL:Overflow / E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('Option, largest, largest', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow / E: Arithmetic operation resulted in an overflow. | AL:Overflow / E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('Option, largest, 1', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow / E: Arithmetic operation resulted in an overflow. | AL:Overflow / E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('Option, 1, largest', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow / E: Arithmetic operation resulted in an overflow. | AL:Overflow / E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('Enum, largest, largest', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow / E: Arithmetic operation resulted in an overflow. | AL:Overflow / E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('Enum, largest, 1', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow / E: Arithmetic operation resulted in an overflow. | AL:Overflow / E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('Enum, 1, largest', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow / E: Arithmetic operation resulted in an overflow. | AL:Overflow / E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Verify();
    end;

    [Test]
    procedure RecordCalls_Variant()
    // CLAIM: Record.SetRange, Record.SetFilter and Record.Validate with a Variant that holds a DateFormula, a RecordId, the Time
    //   000000T or the largest BigInteger, on an Integer, Date, DateTime and Guid field: it converts for Integer, midnight; Date,
    //   midnight; DateTime, midnight. It raises for Integer, a DateFormula; Integer, a RecordId; Integer, the largest BigInteger;
    //   Date, a DateFormula; Date, a RecordId; Date, the largest BigInteger; DateTime, a DateFormula; DateTime, a RecordId;
    //   DateTime, the largest BigInteger; Guid, a DateFormula; Guid, a RecordId; Guid, midnight; Guid, the largest BigInteger.
    var
        Observer: Codeunit "Probe Observer";
        X: DateFormula;
        R: RecordId;
    begin
        Initialize();
        Evaluate(X, '<1D>');
        R := Cells.RowId();
        Observer.Observe('Integer, a DateFormula', Cells.RecordCalls('Integer', X));
        Observer.Observe('Integer, a RecordId', Cells.RecordCalls('Integer', R));
        Observer.Observe('Integer, midnight', Cells.RecordCalls('Integer', 000000T));
        Observer.Observe('Integer, the largest BigInteger', Cells.RecordCalls('Integer', 9223372036854775807L));
        Observer.Observe('Date, a DateFormula', Cells.RecordCalls('Date', X));
        Observer.Observe('Date, a RecordId', Cells.RecordCalls('Date', R));
        Observer.Observe('Date, midnight', Cells.RecordCalls('Date', 000000T));
        Observer.Observe('Date, the largest BigInteger', Cells.RecordCalls('Date', 9223372036854775807L));
        Observer.Observe('DateTime, a DateFormula', Cells.RecordCalls('DateTime', X));
        Observer.Observe('DateTime, a RecordId', Cells.RecordCalls('DateTime', R));
        Observer.Observe('DateTime, midnight', Cells.RecordCalls('DateTime', 000000T));
        Observer.Observe('DateTime, the largest BigInteger', Cells.RecordCalls('DateTime', 9223372036854775807L));
        Observer.Observe('Guid, a DateFormula', Cells.RecordCalls('Guid', X));
        Observer.Observe('Guid, a RecordId', Cells.RecordCalls('Guid', R));
        Observer.Observe('Guid, midnight', Cells.RecordCalls('Guid', 000000T));
        Observer.Observe('Guid, the largest BigInteger', Cells.RecordCalls('Guid', 9223372036854775807L));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer, a DateFormula', 'E: The value "1D" can''t be evaluated into type Integer. | Evaluate:Conversion / E: The value "1D" can''t be evaluated into type Integer. | Evaluate:Conversion / E: The value "1D" can''t be evaluated into type Integer. | Evaluate:Conversion');
        Observer.Expect('Integer, a RecordId', 'E: The value "ALT Universal: 7" can''t be evaluated into type Integer. | Evaluate:Conversion / E: The value "ALT Universal: 7" can''t be evaluated into type Integer. | Evaluate:Conversion / E: The value "ALT Universal: 7" can''t be evaluated into type Integer. | Evaluate:Conversion');
#else
        Observer.Expect('Integer, a DateFormula', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.Int32. | Conversion / E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.Int32. | Conversion / E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.Int32. | Conversion');
        Observer.Expect('Integer, a RecordId', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.Int32. | Conversion / E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.Int32. | Conversion / E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.Int32. | Conversion');
#endif
        Observer.Expect('Integer, midnight', 'ok: 1 / ok: 1 / ok: 1');
        Observer.Expect('Integer, the largest BigInteger', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow / E: Arithmetic operation resulted in an overflow. | AL:Overflow / E: Arithmetic operation resulted in an overflow. | AL:Overflow');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date, a DateFormula', 'E: The format of the Date ''1D'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion / E: The format of the Date ''1D'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion / E: The format of the Date ''1D'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('Date, a RecordId', 'E: The format of the Date ''ALT Universal: 7'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion / E: The format of the Date ''ALT Universal: 7'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion / E: The format of the Date ''ALT Universal: 7'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else
        Observer.Expect('Date, a DateFormula', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.DateTime. | Conversion / E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.DateTime. | Conversion / E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.DateTime. | Conversion');
        Observer.Expect('Date, a RecordId', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.DateTime. | Conversion / E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.DateTime. | Conversion / E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.DateTime. | Conversion');
#endif
        Observer.Expect('Date, midnight', 'ok: 01/01/0000 / ok: 01/01/0000 / ok: 0001-01-02');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date, the largest BigInteger', 'E: The format of the Date ''9223372036854775807'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion / E: The format of the Date ''9223372036854775807'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion / E: The format of the Date ''9223372036854775807'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
        Observer.Expect('DateTime, a DateFormula', 'E: The value "1D" can''t be evaluated into type DateTime. | Evaluate:Conversion / E: The value "1D" can''t be evaluated into type DateTime. | Evaluate:Conversion / E: The value "1D" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('DateTime, a RecordId', 'E: The value "ALT Universal: 7" can''t be evaluated into type DateTime. | Evaluate:Conversion / E: The value "ALT Universal: 7" can''t be evaluated into type DateTime. | Evaluate:Conversion / E: The value "ALT Universal: 7" can''t be evaluated into type DateTime. | Evaluate:Conversion');
#else
        Observer.Expect('Date, the largest BigInteger', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion / E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion / E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
        Observer.Expect('DateTime, a DateFormula', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.DateTime. | Conversion / E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.DateTime. | Conversion / E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.DateTime. | Conversion');
        Observer.Expect('DateTime, a RecordId', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.DateTime. | Conversion / E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.DateTime. | Conversion / E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.DateTime. | Conversion');
#endif
        Observer.Expect('DateTime, midnight', 'ok: 01/01/0000 12:00 AM / ok: 01/01/0000 12:00 AM / ok: 0000-01-01T00:00:00Z');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('DateTime, the largest BigInteger', 'E: The value "9223372036854775807" can''t be evaluated into type DateTime. | Evaluate:Conversion / E: The value "9223372036854775807" can''t be evaluated into type DateTime. | Evaluate:Conversion / E: The value "9223372036854775807" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Guid, a DateFormula', 'E: The value "1D" can''t be evaluated into type GUID. | Evaluate:Argument / E: The value "1D" can''t be evaluated into type GUID. | Evaluate:Argument / E: The value "1D" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('Guid, a RecordId', 'E: The value "ALT Universal: 7" can''t be evaluated into type GUID. | Evaluate:Argument / E: The value "ALT Universal: 7" can''t be evaluated into type GUID. | Evaluate:Argument / E: The value "ALT Universal: 7" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('Guid, midnight', 'E: The value "12:00:00 AM" can''t be evaluated into type GUID. | Evaluate:Argument / E: The value "12:00:00 AM" can''t be evaluated into type GUID. | Evaluate:Argument / E: The value "12:00:00 AM" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('Guid, the largest BigInteger', 'E: The value "9223372036854775807" can''t be evaluated into type GUID. | Evaluate:Argument / E: The value "9223372036854775807" can''t be evaluated into type GUID. | Evaluate:Argument / E: The value "9223372036854775807" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('DateTime, the largest BigInteger', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion / E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion / E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
        Observer.Expect('Guid, a DateFormula', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument / E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument / E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('Guid, a RecordId', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument / E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument / E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('Guid, midnight', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument / E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument / E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('Guid, the largest BigInteger', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument / E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument / E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Verify();
    end;
}
