// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-setfilter-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: ALT Universal (60000), ALT Status (60009), Probe Observer (69160)
// BC versions: 27.5+
// Area: a value of another type given to a FieldRef of a system field, and to Record.SetRange and Record.SetFilter in a Variant.
// An observation reads "<filter> / <value>": GetFilter() after the two filter calls, Format(Value, 0, 9) after the two writes. Only one
//   part means that all eight calls agree. " ~ " starts a call that differs: r SetRange, f SetFilter, v Value, d Validate; t typed,
//   v Variant. "E: " starts an error text, with its code behind " | ".
// Measured on BC 28.5 (build 28.5.54976.60678) and BC 27.5 (build 27.5.54899.60456); every reading is asserted verbatim.

// local object: helper codeunit "REC FRef Convert More Cells" holds the calls three test codeunits share.
codeunit 96151 "REC FRef Convert System Tests"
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
    procedure Into_BoolTrue()
    // CLAIM: the Boolean true given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt,
    //   SystemModifiedBy, SystemRowVersion: it converts for SystemRowVersion. It raises for SystemId, SystemCreatedAt,
    //   SystemCreatedBy, SystemModifiedAt, SystemModifiedBy.
    var
        Observer: Codeunit "Probe Observer";
        X: Boolean;
    begin
        Initialize();
        X := true;
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Bool', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Bool', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Bool', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Bool', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Bool', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Bool', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: The value "Yes" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemCreatedAt', 'E: The value "Yes" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemCreatedBy', 'E: The value "Yes" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemModifiedAt', 'E: The value "Yes" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemModifiedBy', 'E: The value "Yes" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemId', 'E: Invalid Conversion. Source: NavBoolean, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemCreatedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBoolean to System.DateTime. | Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid Conversion. Source: NavBoolean, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemModifiedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBoolean to System.DateTime. | Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid Conversion. Source: NavBoolean, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemRowVersion', 'ok: 1');
        Observer.Verify();
    end;

    [Test]
    procedure Into_Int5()
    // CLAIM: the Integer 5 given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt,
    //   SystemModifiedBy, SystemRowVersion: it converts for SystemRowVersion. It raises for SystemId, SystemCreatedAt,
    //   SystemCreatedBy, SystemModifiedAt, SystemModifiedBy.
    var
        Observer: Codeunit "Probe Observer";
        X: Integer;
    begin
        Initialize();
        X := 5;
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Int', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Int', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Int', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Int', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Int', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Int', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemCreatedAt', 'E: The value "5" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemCreatedBy', 'E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemModifiedAt', 'E: The value "5" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemModifiedBy', 'E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemId', 'E: Invalid Conversion. Source: NavInteger, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemCreatedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid Conversion. Source: NavInteger, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemModifiedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid Conversion. Source: NavInteger, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemRowVersion', 'ok: 5');
        Observer.Verify();
    end;

    [Test]
    procedure Into_IntMinus3()
    // CLAIM: the Integer -3 given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt,
    //   SystemModifiedBy, SystemRowVersion: it converts for SystemRowVersion. It raises for SystemId, SystemCreatedAt,
    //   SystemCreatedBy, SystemModifiedAt, SystemModifiedBy.
    var
        Observer: Codeunit "Probe Observer";
        X: Integer;
    begin
        Initialize();
        X := -3;
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Int', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Int', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Int', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Int', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Int', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Int', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: The value "-3" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemCreatedAt', 'E: The value "-3" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemCreatedBy', 'E: The value "-3" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemModifiedAt', 'E: The value "-3" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemModifiedBy', 'E: The value "-3" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemId', 'E: Invalid Conversion. Source: NavInteger, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemCreatedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid Conversion. Source: NavInteger, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemModifiedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid Conversion. Source: NavInteger, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemRowVersion', 'ok: -3');
        Observer.Verify();
    end;

    [Test]
    procedure Into_Big5Billion()
    // CLAIM: the BigInteger 5000000000L given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt,
    //   SystemModifiedBy, SystemRowVersion: it converts for SystemRowVersion. It raises for SystemId, SystemCreatedAt,
    //   SystemCreatedBy, SystemModifiedAt, SystemModifiedBy.
    var
        Observer: Codeunit "Probe Observer";
        X: BigInteger;
    begin
        Initialize();
        X := 5000000000L;
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Big', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Big', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Big', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Big', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Big', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Big', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: The value "5000000000" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemCreatedAt', 'E: The value "5000000000" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemCreatedBy', 'E: The value "5000000000" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemModifiedAt', 'E: The value "5000000000" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemModifiedBy', 'E: The value "5000000000" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemId', 'E: Invalid Conversion. Source: NavBigInteger, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemCreatedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid Conversion. Source: NavBigInteger, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemModifiedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBigInteger to System.DateTime. | Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid Conversion. Source: NavBigInteger, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemRowVersion', 'ok: 5000000000');
        Observer.Verify();
    end;

    [Test]
    procedure Into_Dec2Half()
    // CLAIM: the Decimal 2.5 given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt,
    //   SystemModifiedBy, SystemRowVersion: it raises in every case.
    var
        Observer: Codeunit "Probe Observer";
        X: Decimal;
    begin
        Initialize();
        X := 2.5;
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Dec', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Dec', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Dec', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Dec', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Dec', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Dec', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: The value "2.5" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemCreatedAt', 'E: The value "2.5" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemCreatedBy', 'E: The value "2.5" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemModifiedAt', 'E: The value "2.5" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemModifiedBy', 'E: The value "2.5" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemId', 'E: Invalid Conversion. Source: NavDecimal, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemCreatedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid Conversion. Source: NavDecimal, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemModifiedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid Conversion. Source: NavDecimal, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemRowVersion', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 2.5 to System.Int64. | ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure Into_Dec1000Half()
    // CLAIM: the Decimal 1000.5 given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt,
    //   SystemModifiedBy, SystemRowVersion: it raises in every case.
    var
        Observer: Codeunit "Probe Observer";
        X: Decimal;
    begin
        Initialize();
        X := 1000.5;
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Dec', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Dec', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Dec', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Dec', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Dec', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Dec', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: The value "1,000.5" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemCreatedAt', 'E: The value "1,000.5" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemCreatedBy', 'E: The value "1,000.5" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemModifiedAt', 'E: The value "1,000.5" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemModifiedBy', 'E: The value "1,000.5" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemId', 'E: Invalid Conversion. Source: NavDecimal, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemCreatedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid Conversion. Source: NavDecimal, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemModifiedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid Conversion. Source: NavDecimal, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemRowVersion', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1000.5 to System.Int64. | ConversionCast');
        Observer.Verify();
    end;

    [Test]
    procedure Into_Dec3Billion()
    // CLAIM: the Decimal 3000000000.0 given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt,
    //   SystemModifiedBy, SystemRowVersion: it converts for SystemRowVersion. It raises for SystemId, SystemCreatedAt,
    //   SystemCreatedBy, SystemModifiedAt, SystemModifiedBy.
    var
        Observer: Codeunit "Probe Observer";
        X: Decimal;
    begin
        Initialize();
        X := 3000000000.0;
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Dec', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Dec', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Dec', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Dec', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Dec', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Dec', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: The value "3,000,000,000" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemCreatedAt', 'E: The value "3,000,000,000" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemCreatedBy', 'E: The value "3,000,000,000" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemModifiedAt', 'E: The value "3,000,000,000" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemModifiedBy', 'E: The value "3,000,000,000" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemId', 'E: Invalid Conversion. Source: NavDecimal, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemCreatedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid Conversion. Source: NavDecimal, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemModifiedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid Conversion. Source: NavDecimal, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemRowVersion', 'ok: 3000000000');
        Observer.Verify();
    end;

    [Test]
    procedure Into_OptOne()
    // CLAIM: the Option One given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt,
    //   SystemModifiedBy, SystemRowVersion: it converts for SystemRowVersion. It raises for SystemId, SystemCreatedAt,
    //   SystemCreatedBy, SystemModifiedAt, SystemModifiedBy.
    var
        Observer: Codeunit "Probe Observer";
        X: Option " ",One,Two;
    begin
        Initialize();
        X := X::One;
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Opt', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Opt', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Opt', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Opt', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Opt', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Opt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: The value "One" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemCreatedAt', 'E: The value "One" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemCreatedBy', 'E: The value "One" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemModifiedAt', 'E: The value "One" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemModifiedBy', 'E: The value "One" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemId', 'E: Invalid Conversion. Source: NavOption, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemCreatedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavOption to System.DateTime. | Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid Conversion. Source: NavOption, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemModifiedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavOption to System.DateTime. | Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid Conversion. Source: NavOption, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemRowVersion', 'ok: 1');
        Observer.Verify();
    end;

    [Test]
    procedure Into_EnumActive()
    // CLAIM: the Enum value Active given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt,
    //   SystemModifiedBy, SystemRowVersion: it converts for SystemRowVersion. It raises for SystemId, SystemCreatedAt,
    //   SystemCreatedBy, SystemModifiedAt, SystemModifiedBy.
    var
        Observer: Codeunit "Probe Observer";
        X: Enum "ALT Status";
    begin
        Initialize();
        X := X::Active;
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Enum', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Enum', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Enum', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Enum', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Enum', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Enum', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: The value "Active" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemCreatedAt', 'E: The value "Active" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemCreatedBy', 'E: The value "Active" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemModifiedAt', 'E: The value "Active" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemModifiedBy', 'E: The value "Active" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemId', 'E: Invalid Conversion. Source: NavOption, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemCreatedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavOption to System.DateTime. | Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid Conversion. Source: NavOption, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemModifiedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavOption to System.DateTime. | Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid Conversion. Source: NavOption, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemRowVersion', 'ok: 2');
        Observer.Verify();
    end;

    [Test]
    procedure Into_ChrA()
    // CLAIM: the Char 'A' given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt, SystemModifiedBy,
    //   SystemRowVersion: it converts for SystemRowVersion. It raises for SystemId, SystemCreatedAt, SystemCreatedBy,
    //   SystemModifiedAt, SystemModifiedBy.
    var
        Observer: Codeunit "Probe Observer";
        X: Char;
    begin
        Initialize();
        X := 'A';
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Chr', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Chr', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Chr', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Chr', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Chr', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Chr', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: The value "A" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemCreatedAt', 'E: The value "A" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemCreatedBy', 'E: The value "A" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemModifiedAt', 'E: The value "A" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemModifiedBy', 'E: The value "A" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemId', 'E: Invalid Conversion. Source: NavChar, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemCreatedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavChar to System.DateTime. | Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid Conversion. Source: NavChar, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemModifiedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavChar to System.DateTime. | Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid Conversion. Source: NavChar, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemRowVersion', 'ok: 65');
        Observer.Verify();
    end;

    [Test]
    procedure Into_Byt5()
    // CLAIM: the Byte 5 given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt, SystemModifiedBy,
    //   SystemRowVersion: it converts for SystemRowVersion. It raises for SystemId, SystemCreatedAt, SystemCreatedBy,
    //   SystemModifiedAt, SystemModifiedBy.
    var
        Observer: Codeunit "Probe Observer";
        X: Byte;
    begin
        Initialize();
        X := 5;
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Byt', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Byt', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Byt', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Byt', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Byt', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Byt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: The value "\u0005" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemCreatedAt', 'E: The value "\u0005" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemCreatedBy', 'E: The value "\u0005" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemModifiedAt', 'E: The value "\u0005" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemModifiedBy', 'E: The value "\u0005" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemId', 'E: Invalid Conversion. Source: NavByte, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemCreatedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavByte to System.DateTime. | Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid Conversion. Source: NavByte, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemModifiedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavByte to System.DateTime. | Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid Conversion. Source: NavByte, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemRowVersion', 'ok: 5');
        Observer.Verify();
    end;

    [Test]
    procedure Into_DatDate()
    // CLAIM: the Date 20260117D given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt,
    //   SystemModifiedBy, SystemRowVersion: it converts for SystemCreatedAt, SystemModifiedAt, SystemRowVersion. It raises for
    //   SystemId, SystemCreatedBy, SystemModifiedBy.
    var
        Observer: Codeunit "Probe Observer";
        X: Date;
    begin
        Initialize();
        X := 20260117D;
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Dat', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Dat', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Dat', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Dat', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Dat', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Dat', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: The value "01/17/26" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemId', 'E: Invalid Conversion. Source: NavDate, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemCreatedAt', 'ok: 01/17/26 12:00 AM / ok: 2026-01-17T00:00:00Z');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemCreatedBy', 'E: The value "01/17/26" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemCreatedBy', 'E: Invalid Conversion. Source: NavDate, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemModifiedAt', 'ok: 01/17/26 12:00 AM / ok: 2026-01-17T00:00:00Z');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemModifiedBy', 'E: The value "01/17/26" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemModifiedBy', 'E: Invalid Conversion. Source: NavDate, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemRowVersion', 'ok: 1479997');
        Observer.Verify();
    end;

    [Test]
    procedure Into_DatClosing()
    // CLAIM: the Date ClosingDate(20260117D) given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy,
    //   SystemModifiedAt, SystemModifiedBy, SystemRowVersion: it converts for SystemCreatedAt, SystemModifiedAt, SystemRowVersion.
    //   It raises for SystemId, SystemCreatedBy, SystemModifiedBy.
    var
        Observer: Codeunit "Probe Observer";
        X: Date;
    begin
        Initialize();
        X := ClosingDate(20260117D);
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Dat', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Dat', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Dat', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Dat', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Dat', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Dat', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: The value "C01/17/26" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemId', 'E: Invalid Conversion. Source: NavDate, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemCreatedAt', 'ok: 01/17/26 11:59:59 PM / ok: 2026-01-17T23:59:59Z');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemCreatedBy', 'E: The value "C01/17/26" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemCreatedBy', 'E: Invalid Conversion. Source: NavDate, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemModifiedAt', 'ok: 01/17/26 11:59:59 PM / ok: 2026-01-17T23:59:59Z');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemModifiedBy', 'E: The value "C01/17/26" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemModifiedBy', 'E: Invalid Conversion. Source: NavDate, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemRowVersion', 'ok: 1479998');
        Observer.Verify();
    end;

    [Test]
    procedure Into_TimNoon()
    // CLAIM: the Time 120000T given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt,
    //   SystemModifiedBy, SystemRowVersion: it converts for SystemCreatedAt, SystemModifiedAt, SystemRowVersion. It raises for
    //   SystemId, SystemCreatedBy, SystemModifiedBy.
    var
        Observer: Codeunit "Probe Observer";
        X: Time;
    begin
        Initialize();
        X := 120000T;
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Tim', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Tim', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Tim', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Tim', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Tim', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Tim', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: The value "12:00:00 PM" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemId', 'E: Invalid Conversion. Source: NavTime, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemCreatedAt', 'ok: 01/02/0001 12:00 PM / ok: 0001-01-02T12:00:00Z');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemCreatedBy', 'E: The value "12:00:00 PM" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemCreatedBy', 'E: Invalid Conversion. Source: NavTime, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemModifiedAt', 'ok: 01/02/0001 12:00 PM / ok: 0001-01-02T12:00:00Z');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemModifiedBy', 'E: The value "12:00:00 PM" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemModifiedBy', 'E: Invalid Conversion. Source: NavTime, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemRowVersion', 'ok: 43200001');
        Observer.Verify();
    end;

    [Test]
    procedure Into_DTNoon()
    // CLAIM: the DateTime 17 January 2026 12:00 given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy,
    //   SystemModifiedAt, SystemModifiedBy, SystemRowVersion: it converts for SystemCreatedAt, SystemModifiedAt, SystemRowVersion.
    //   It raises for SystemId, SystemCreatedBy, SystemModifiedBy.
    var
        Observer: Codeunit "Probe Observer";
        X: DateTime;
    begin
        Initialize();
        X := CreateDateTime(20260117D, 120000T);
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'DT', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'DT', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'DT', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'DT', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'DT', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'DT', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: The value "01/17/26 12:00 PM" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemId', 'E: Invalid Conversion. Source: NavDateTime, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemCreatedAt', 'ok: 01/17/26 12:00 PM / ok: 2026-01-17T12:00:00Z');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemCreatedBy', 'E: The value "01/17/26 12:00 PM" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemCreatedBy', 'E: Invalid Conversion. Source: NavDateTime, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemModifiedAt', 'ok: 01/17/26 12:00 PM / ok: 2026-01-17T12:00:00Z');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemModifiedBy', 'E: The value "01/17/26 12:00 PM" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemModifiedBy', 'E: Invalid Conversion. Source: NavDateTime, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemRowVersion', 'ok: 63935870400001');
        Observer.Verify();
    end;

    [Test]
    procedure Into_Dur1500()
    // CLAIM: the Duration 1500 given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt,
    //   SystemModifiedBy, SystemRowVersion: it converts for SystemRowVersion. It raises for SystemId, SystemCreatedAt,
    //   SystemCreatedBy, SystemModifiedAt, SystemModifiedBy.
    var
        Observer: Codeunit "Probe Observer";
        X: Duration;
    begin
        Initialize();
        X := 1500;
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Dur', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Dur', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Dur', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Dur', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Dur', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Dur', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: The value "1 second 500 milliseconds" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemCreatedAt', 'E: The value "1 second 500 milliseconds" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemCreatedBy', 'E: The value "1 second 500 milliseconds" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemModifiedAt', 'E: The value "1 second 500 milliseconds" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemModifiedBy', 'E: The value "1 second 500 milliseconds" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemId', 'E: Invalid Conversion. Source: NavDuration, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemCreatedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDuration to System.DateTime. | Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid Conversion. Source: NavDuration, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemModifiedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDuration to System.DateTime. | Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid Conversion. Source: NavDuration, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemRowVersion', 'ok: 1500');
        Observer.Verify();
    end;

    [Test]
    procedure Into_GuiGuid()
    // CLAIM: the Guid '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}' given to a system field: SystemId, SystemCreatedAt,
    //   SystemCreatedBy, SystemModifiedAt, SystemModifiedBy, SystemRowVersion: it converts for SystemId, SystemCreatedBy,
    //   SystemModifiedBy. It raises for SystemCreatedAt, SystemModifiedAt, SystemRowVersion.
    var
        Observer: Codeunit "Probe Observer";
        X: Guid;
    begin
        Initialize();
        X := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Gui', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Gui', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Gui', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Gui', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Gui', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Gui', X));
        Observer.Expect('SystemId', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemCreatedAt', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type DateTime. | Evaluate:Conversion');
#else
        Observer.Expect('SystemCreatedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.DateTime. | Conversion');
#endif
        Observer.Expect('SystemCreatedBy', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemModifiedAt', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type DateTime. | Evaluate:Conversion');
#else
        Observer.Expect('SystemModifiedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.DateTime. | Conversion');
#endif
        Observer.Expect('SystemModifiedBy', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemRowVersion', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type BigInteger. | Evaluate:Conversion / E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.Int32. | Conversion');
#else
        Observer.Expect('SystemRowVersion', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.Int32. | Conversion');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Into_TxtEmpty()
    // CLAIM: the text '' given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt, SystemModifiedBy,
    //   SystemRowVersion: it raises in every case. The calls differ for SystemId, SystemCreatedBy, SystemModifiedBy.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '';
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Txt', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Txt', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Txt', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Txt', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Txt', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemCreatedAt', 'E: The value "" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemModifiedAt', 'E: The value "" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemRowVersion', 'E: The value "" can''t be evaluated into type BigInteger. | Evaluate:Format / E: The input string '''' was not in a correct format. | AL:Format');
#else
        Observer.Expect('SystemId', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemCreatedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemModifiedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemRowVersion', 'E: The type NavBigInteger is unknown. | NotSupportedType / E: The input string '''' was not in a correct format. | AL:Format');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Into_TxtXY()
    // CLAIM: the text 'XY' given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt,
    //   SystemModifiedBy, SystemRowVersion: it raises in every case. The calls differ for SystemId, SystemCreatedBy,
    //   SystemModifiedBy.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := 'XY';
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Txt', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Txt', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Txt', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Txt', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Txt', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemCreatedAt', 'E: The value "XY" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemModifiedAt', 'E: The value "XY" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemRowVersion', 'E: The value "XY" can''t be evaluated into type BigInteger. | Evaluate:Format / E: The input string ''XY'' was not in a correct format. | AL:Format');
#else
        Observer.Expect('SystemId', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemCreatedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemModifiedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemRowVersion', 'E: The type NavBigInteger is unknown. | NotSupportedType / E: The input string ''XY'' was not in a correct format. | AL:Format');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Into_Txt5()
    // CLAIM: the text '5' given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt, SystemModifiedBy,
    //   SystemRowVersion: it converts for SystemRowVersion. It raises for SystemId, SystemCreatedAt, SystemCreatedBy,
    //   SystemModifiedAt, SystemModifiedBy. The calls differ for SystemId, SystemCreatedBy, SystemModifiedBy.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '5';
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Txt', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Txt', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Txt', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Txt', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Txt', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemCreatedAt', 'E: The value "5" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemModifiedAt', 'E: The value "5" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemId', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemCreatedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemModifiedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemRowVersion', 'ok: 5');
        Observer.Verify();
    end;

    [Test]
    procedure Into_CodABC()
    // CLAIM: the Code 'ABC' given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt,
    //   SystemModifiedBy, SystemRowVersion: it raises in every case. The calls differ for SystemId, SystemCreatedBy,
    //   SystemModifiedBy.
    var
        Observer: Codeunit "Probe Observer";
        X: Code[50];
    begin
        Initialize();
        X := 'ABC';
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Cod', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Cod', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Cod', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Cod', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Cod', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Cod', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "ABC" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "ABC" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "ABC" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "ABC" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemCreatedAt', 'E: The value "ABC" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "ABC" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "ABC" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "ABC" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "ABC" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemModifiedAt', 'E: The value "ABC" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "ABC" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "ABC" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "ABC" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "ABC" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemRowVersion', 'E: The value "ABC" can''t be evaluated into type BigInteger. | Evaluate:Format / E: The input string ''ABC'' was not in a correct format. | AL:Format');
#else
        Observer.Expect('SystemId', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemCreatedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.DateTime. | Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemModifiedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.DateTime. | Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemRowVersion', 'E: The type NavBigInteger is unknown. | NotSupportedType / E: The input string ''ABC'' was not in a correct format. | AL:Format');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Into_BoolFalse()
    // CLAIM: the Boolean false given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt,
    //   SystemModifiedBy, SystemRowVersion: it converts for SystemRowVersion. It raises for SystemId, SystemCreatedAt,
    //   SystemCreatedBy, SystemModifiedAt, SystemModifiedBy.
    var
        Observer: Codeunit "Probe Observer";
        X: Boolean;
    begin
        Initialize();
        X := false;
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Bool', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Bool', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Bool', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Bool', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Bool', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Bool', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: The value "No" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemCreatedAt', 'E: The value "No" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemCreatedBy', 'E: The value "No" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemModifiedAt', 'E: The value "No" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemModifiedBy', 'E: The value "No" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemId', 'E: Invalid Conversion. Source: NavBoolean, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemCreatedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBoolean to System.DateTime. | Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid Conversion. Source: NavBoolean, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemModifiedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBoolean to System.DateTime. | Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid Conversion. Source: NavBoolean, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemRowVersion', 'ok: 0');
        Observer.Verify();
    end;

    [Test]
    procedure Into_Int0()
    // CLAIM: the Integer 0 given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt,
    //   SystemModifiedBy, SystemRowVersion: it converts for SystemRowVersion. It raises for SystemId, SystemCreatedAt,
    //   SystemCreatedBy, SystemModifiedAt, SystemModifiedBy.
    var
        Observer: Codeunit "Probe Observer";
        X: Integer;
    begin
        Initialize();
        X := 0;
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Int', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Int', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Int', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Int', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Int', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Int', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: The value "0" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemCreatedAt', 'E: The value "0" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemCreatedBy', 'E: The value "0" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemModifiedAt', 'E: The value "0" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemModifiedBy', 'E: The value "0" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemId', 'E: Invalid Conversion. Source: NavInteger, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemCreatedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid Conversion. Source: NavInteger, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemModifiedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid Conversion. Source: NavInteger, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemRowVersion', 'ok: 0');
        Observer.Verify();
    end;

    [Test]
    procedure Into_DatUndefined()
    // CLAIM: the Date 0D given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt, SystemModifiedBy,
    //   SystemRowVersion: it converts for SystemCreatedAt, SystemModifiedAt, SystemRowVersion. It raises for SystemId,
    //   SystemCreatedBy, SystemModifiedBy.
    var
        Observer: Codeunit "Probe Observer";
        X: Date;
    begin
        Initialize();
        X := 0D;
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Dat', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Dat', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Dat', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Dat', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Dat', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Dat', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemId', 'E: Invalid Conversion. Source: NavDate, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemCreatedAt', 'ok: '''' / ok: ');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemCreatedBy', 'E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemCreatedBy', 'E: Invalid Conversion. Source: NavDate, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemModifiedAt', 'ok: '''' / ok: ');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemModifiedBy', 'E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemModifiedBy', 'E: Invalid Conversion. Source: NavDate, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemRowVersion', 'ok: 0');
        Observer.Verify();
    end;

    [Test]
    procedure Into_TimMidnight()
    // CLAIM: the Time 000000T given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt,
    //   SystemModifiedBy, SystemRowVersion: it converts for SystemCreatedAt, SystemModifiedAt, SystemRowVersion. It raises for
    //   SystemId, SystemCreatedBy, SystemModifiedBy.
    var
        Observer: Codeunit "Probe Observer";
        X: Time;
    begin
        Initialize();
        X := 000000T;
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Tim', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Tim', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Tim', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Tim', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Tim', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Tim', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: The value "12:00:00 AM" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemId', 'E: Invalid Conversion. Source: NavTime, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemCreatedAt', 'ok: 01/01/0000 12:00 AM / ok: 0000-01-01T00:00:00Z');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemCreatedBy', 'E: The value "12:00:00 AM" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemCreatedBy', 'E: Invalid Conversion. Source: NavTime, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemModifiedAt', 'ok: 01/01/0000 12:00 AM / ok: 0000-01-01T00:00:00Z');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemModifiedBy', 'E: The value "12:00:00 AM" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemModifiedBy', 'E: Invalid Conversion. Source: NavTime, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemRowVersion', 'ok: 1');
        Observer.Verify();
    end;

    [Test]
    procedure Into_DTUndefined()
    // CLAIM: the DateTime 0DT given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt,
    //   SystemModifiedBy, SystemRowVersion: it converts for SystemCreatedAt, SystemModifiedAt, SystemRowVersion. It raises for
    //   SystemId, SystemCreatedBy, SystemModifiedBy.
    var
        Observer: Codeunit "Probe Observer";
        X: DateTime;
    begin
        Initialize();
        X := 0DT;
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'DT', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'DT', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'DT', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'DT', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'DT', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'DT', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemId', 'E: Invalid Conversion. Source: NavDateTime, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemCreatedAt', 'ok: '''' / ok: ');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemCreatedBy', 'E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemCreatedBy', 'E: Invalid Conversion. Source: NavDateTime, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemModifiedAt', 'ok: '''' / ok: ');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemModifiedBy', 'E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemModifiedBy', 'E: Invalid Conversion. Source: NavDateTime, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemRowVersion', 'ok: 0');
        Observer.Verify();
    end;

    [Test]
    procedure Into_GuiNull()
    // CLAIM: the Guid '{00000000-0000-0000-0000-000000000000}' given to a system field: SystemId, SystemCreatedAt,
    //   SystemCreatedBy, SystemModifiedAt, SystemModifiedBy, SystemRowVersion: it converts for SystemId, SystemCreatedBy,
    //   SystemModifiedBy. It raises for SystemCreatedAt, SystemModifiedAt, SystemRowVersion.
    var
        Observer: Codeunit "Probe Observer";
        X: Guid;
    begin
        Initialize();
        X := '{00000000-0000-0000-0000-000000000000}';
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Gui', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Gui', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Gui', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Gui', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Gui', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Gui', X));
        Observer.Expect('SystemId', 'ok: {00000000-0000-0000-0000-000000000000}');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemCreatedAt', 'E: The value "{00000000-0000-0000-0000-000000000000}" can''t be evaluated into type DateTime. | Evaluate:Conversion');
#else
        Observer.Expect('SystemCreatedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.DateTime. | Conversion');
#endif
        Observer.Expect('SystemCreatedBy', 'ok: {00000000-0000-0000-0000-000000000000}');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemModifiedAt', 'E: The value "{00000000-0000-0000-0000-000000000000}" can''t be evaluated into type DateTime. | Evaluate:Conversion');
#else
        Observer.Expect('SystemModifiedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.DateTime. | Conversion');
#endif
        Observer.Expect('SystemModifiedBy', 'ok: {00000000-0000-0000-0000-000000000000}');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemRowVersion', 'E: The value "{00000000-0000-0000-0000-000000000000}" can''t be evaluated into type BigInteger. | Evaluate:Conversion / E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.Int32. | Conversion');
#else
        Observer.Expect('SystemRowVersion', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.Int32. | Conversion');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Into_TxtGuid()
    // CLAIM: the text '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}' given to a system field: SystemId, SystemCreatedAt,
    //   SystemCreatedBy, SystemModifiedAt, SystemModifiedBy, SystemRowVersion: it raises for SystemCreatedAt, SystemModifiedAt,
    //   SystemRowVersion. It converts in some calls and raises in others for SystemId, SystemCreatedBy, SystemModifiedBy. The
    //   calls differ for SystemId, SystemCreatedBy, SystemModifiedBy.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Txt', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Txt', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Txt', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Txt', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Txt', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ~ rv E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemCreatedAt', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemCreatedBy', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ~ rv E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemModifiedAt', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemModifiedBy', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ~ rv E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemRowVersion', 'E: The value "{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}" can''t be evaluated into type BigInteger. | Evaluate:Format / E: The input string ''{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'' was not in a correct format. | AL:Format');
#else
        Observer.Expect('SystemId', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemCreatedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('SystemCreatedBy', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemModifiedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('SystemModifiedBy', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemRowVersion', 'E: The type NavBigInteger is unknown. | NotSupportedType / E: The input string ''{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}'' was not in a correct format. | AL:Format');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Into_TxtIsoDateTime()
    // CLAIM: the text '2026-01-17T12:00:00Z' given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy,
    //   SystemModifiedAt, SystemModifiedBy, SystemRowVersion: it raises in every case. The calls differ for SystemId,
    //   SystemCreatedBy, SystemModifiedBy.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '2026-01-17T12:00:00Z';
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Txt', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Txt', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Txt', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Txt', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Txt', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "2026-01-17T12:00:00Z" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "2026-01-17T12:00:00Z" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "2026-01-17T12:00:00Z" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "2026-01-17T12:00:00Z" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemCreatedAt', 'E: The value "2026-01-17T12:00:00Z" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "2026-01-17T12:00:00Z" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "2026-01-17T12:00:00Z" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "2026-01-17T12:00:00Z" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "2026-01-17T12:00:00Z" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemModifiedAt', 'E: The value "2026-01-17T12:00:00Z" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "2026-01-17T12:00:00Z" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "2026-01-17T12:00:00Z" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "2026-01-17T12:00:00Z" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "2026-01-17T12:00:00Z" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemRowVersion', 'E: The value "2026-01-17T12:00:00Z" can''t be evaluated into type BigInteger. | Evaluate:Format / E: The input string ''2026-01-17T12:00:00Z'' was not in a correct format. | AL:Format');
#else
        Observer.Expect('SystemId', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemCreatedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemModifiedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemRowVersion', 'E: The type NavBigInteger is unknown. | NotSupportedType / E: The input string ''2026-01-17T12:00:00Z'' was not in a correct format. | AL:Format');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Into_TxtDate()
    // CLAIM: the text '01/17/26' given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt,
    //   SystemModifiedBy, SystemRowVersion: it raises in every case. The calls differ for SystemId, SystemCreatedBy,
    //   SystemModifiedBy.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '01/17/26';
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Txt', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Txt', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Txt', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Txt', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Txt', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "01/17/26" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "01/17/26" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "01/17/26" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "01/17/26" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemCreatedAt', 'E: The value "01/17/26" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "01/17/26" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "01/17/26" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "01/17/26" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "01/17/26" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemModifiedAt', 'E: The value "01/17/26" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "01/17/26" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "01/17/26" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "01/17/26" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "01/17/26" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemRowVersion', 'E: The value "01/17/26" can''t be evaluated into type BigInteger. | Evaluate:Format / E: The input string ''01/17/26'' was not in a correct format. | AL:Format');
#else
        Observer.Expect('SystemId', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemCreatedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemModifiedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemRowVersion', 'E: The type NavBigInteger is unknown. | NotSupportedType / E: The input string ''01/17/26'' was not in a correct format. | AL:Format');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Into_TxtMinus1()
    // CLAIM: the text '-1' given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt,
    //   SystemModifiedBy, SystemRowVersion: it converts for SystemRowVersion. It raises for SystemId, SystemCreatedAt,
    //   SystemCreatedBy, SystemModifiedAt, SystemModifiedBy. The calls differ for SystemId, SystemCreatedBy, SystemModifiedBy.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '-1';
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Txt', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Txt', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Txt', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Txt', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Txt', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "-1" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "-1" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "-1" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "-1" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemCreatedAt', 'E: The value "-1" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "-1" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "-1" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "-1" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "-1" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemModifiedAt', 'E: The value "-1" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "-1" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "-1" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "-1" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "-1" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemId', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemCreatedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemModifiedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemRowVersion', 'ok: -1');
        Observer.Verify();
    end;

    [Test]
    procedure Into_TxtPoint()
    // CLAIM: the text '1.5' given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt,
    //   SystemModifiedBy, SystemRowVersion: it raises in every case. The calls differ for SystemId, SystemCreatedBy,
    //   SystemModifiedBy.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '1.5';
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Txt', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Txt', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Txt', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Txt', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Txt', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "1.5" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "1.5" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "1.5" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "1.5" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemCreatedAt', 'E: The value "1.5" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "1.5" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "1.5" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "1.5" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "1.5" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemModifiedAt', 'E: The value "1.5" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "1.5" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "1.5" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "1.5" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "1.5" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemRowVersion', 'E: The value "1.5" can''t be evaluated into type BigInteger. | Evaluate:Format / E: The input string ''1.5'' was not in a correct format. | AL:Format');
#else
        Observer.Expect('SystemId', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemCreatedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemModifiedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemRowVersion', 'E: The type NavBigInteger is unknown. | NotSupportedType / E: The input string ''1.5'' was not in a correct format. | AL:Format');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Into_CodGuid32()
    // CLAIM: the Code '1F2E3D4C5B6A49788695A4B3C2D1E0F9' given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy,
    //   SystemModifiedAt, SystemModifiedBy, SystemRowVersion: it raises for SystemCreatedAt, SystemModifiedAt, SystemRowVersion.
    //   It converts in some calls and raises in others for SystemId, SystemCreatedBy, SystemModifiedBy. The calls differ for
    //   SystemId, SystemCreatedBy, SystemModifiedBy.
    var
        Observer: Codeunit "Probe Observer";
        X: Code[50];
    begin
        Initialize();
        X := '1F2E3D4C5B6A49788695A4B3C2D1E0F9';
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Cod', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Cod', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Cod', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Cod', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Cod', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Cod', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ~ rv E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemCreatedAt', 'E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemCreatedBy', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ~ rv E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemModifiedAt', 'E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemModifiedBy', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ~ rv E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemRowVersion', 'E: The value "1F2E3D4C5B6A49788695A4B3C2D1E0F9" can''t be evaluated into type BigInteger. | Evaluate:Format / E: The input string ''1F2E3D4C5B6A49788695A4B3C2D1E0F9'' was not in a correct format. | AL:Format');
#else
        Observer.Expect('SystemId', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemCreatedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.DateTime. | Conversion');
        Observer.Expect('SystemCreatedBy', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemModifiedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.DateTime. | Conversion');
        Observer.Expect('SystemModifiedBy', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemRowVersion', 'E: The type NavBigInteger is unknown. | NotSupportedType / E: The input string ''1F2E3D4C5B6A49788695A4B3C2D1E0F9'' was not in a correct format. | AL:Format');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Into_CodMixed()
    // CLAIM: the Code 'A1' given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt,
    //   SystemModifiedBy, SystemRowVersion: it raises in every case. The calls differ for SystemId, SystemCreatedBy,
    //   SystemModifiedBy.
    var
        Observer: Codeunit "Probe Observer";
        X: Code[50];
    begin
        Initialize();
        X := 'A1';
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Cod', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Cod', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Cod', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Cod', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Cod', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Cod', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "A1" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "A1" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "A1" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "A1" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemCreatedAt', 'E: The value "A1" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "A1" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "A1" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "A1" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "A1" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemModifiedAt', 'E: The value "A1" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "A1" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "A1" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "A1" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "A1" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemRowVersion', 'E: The value "A1" can''t be evaluated into type BigInteger. | Evaluate:Format / E: The input string ''A1'' was not in a correct format. | AL:Format');
#else
        Observer.Expect('SystemId', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemCreatedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.DateTime. | Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemModifiedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.DateTime. | Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemRowVersion', 'E: The type NavBigInteger is unknown. | NotSupportedType / E: The input string ''A1'' was not in a correct format. | AL:Format');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Into_Cod5()
    // CLAIM: the Code '5' given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt, SystemModifiedBy,
    //   SystemRowVersion: it converts for SystemRowVersion. It raises for SystemId, SystemCreatedAt, SystemCreatedBy,
    //   SystemModifiedAt, SystemModifiedBy. The calls differ for SystemId, SystemCreatedBy, SystemModifiedBy.
    var
        Observer: Codeunit "Probe Observer";
        X: Code[50];
    begin
        Initialize();
        X := '5';
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Cod', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Cod', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Cod', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Cod', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Cod', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Cod', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemCreatedAt', 'E: The value "5" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemModifiedAt', 'E: The value "5" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('SystemId', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemCreatedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.DateTime. | Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemModifiedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.DateTime. | Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Expect('SystemRowVersion', 'ok: 5');
        Observer.Verify();
    end;

    [Test]
    procedure Into_DfmOneDay()
    // CLAIM: the DateFormula <1D> given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy, SystemModifiedAt,
    //   SystemModifiedBy, SystemRowVersion: it raises in every case. The calls differ for SystemId, SystemCreatedBy,
    //   SystemModifiedBy.
    var
        Observer: Codeunit "Probe Observer";
        X: DateFormula;
    begin
        Initialize();
        Evaluate(X, '<1D>');
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Dfm', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Dfm', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Dfm', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Dfm', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Dfm', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Dfm', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "1D" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "1D" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "1D" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "1D" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemCreatedAt', 'E: The value "1D" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "1D" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "1D" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "1D" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "1D" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemModifiedAt', 'E: The value "1D" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: The value "1D" can''t be evaluated into type GUID. | Evaluate:Argument ~ fv E: The value "1D" can''t be evaluated into type GUID. | Evaluate:Argument ~ vv E: The value "1D" can''t be evaluated into type GUID. | Evaluate:Argument ~ dv E: The value "1D" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemRowVersion', 'E: The value "1D" can''t be evaluated into type BigInteger. | Evaluate:Conversion / E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.Int32. | Conversion');
#else
        Observer.Expect('SystemId', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemCreatedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.DateTime. | Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemModifiedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.DateTime. | Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid format of GUID string. The correct format of the GUID string is: CDEF7890-ABCD-0123-1234-567890ABCDEF where 0-9, A-F symbolizes hexadecimal digits. | InvalidGuidFormat ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemRowVersion', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDateFormula to System.Int32. | Conversion');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure Into_RidRow()
    // CLAIM: the RecordId of a row of ALT Universal given to a system field: SystemId, SystemCreatedAt, SystemCreatedBy,
    //   SystemModifiedAt, SystemModifiedBy, SystemRowVersion: it raises in every case.
    var
        Observer: Codeunit "Probe Observer";
        X: RecordId;
    begin
        Initialize();
        X := Cells.RowId();
        Observer.Observe('SystemId', Cells.Cell('SystemId', 'Rid', X));
        Observer.Observe('SystemCreatedAt', Cells.Cell('SystemCreatedAt', 'Rid', X));
        Observer.Observe('SystemCreatedBy', Cells.Cell('SystemCreatedBy', 'Rid', X));
        Observer.Observe('SystemModifiedAt', Cells.Cell('SystemModifiedAt', 'Rid', X));
        Observer.Observe('SystemModifiedBy', Cells.Cell('SystemModifiedBy', 'Rid', X));
        Observer.Observe('SystemRowVersion', Cells.Cell('SystemRowVersion', 'Rid', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('SystemId', 'E: The value "ALT Universal: 7" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemCreatedAt', 'E: The value "ALT Universal: 7" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemCreatedBy', 'E: The value "ALT Universal: 7" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemModifiedAt', 'E: The value "ALT Universal: 7" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('SystemModifiedBy', 'E: The value "ALT Universal: 7" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('SystemRowVersion', 'E: The value "ALT Universal: 7" can''t be evaluated into type BigInteger. | Evaluate:Conversion / E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.Int32. | Conversion');
#else
        Observer.Expect('SystemId', 'E: Invalid Conversion. Source: NavRecordId, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemCreatedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.DateTime. | Conversion');
        Observer.Expect('SystemCreatedBy', 'E: Invalid Conversion. Source: NavRecordId, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemModifiedAt', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.DateTime. | Conversion');
        Observer.Expect('SystemModifiedBy', 'E: Invalid Conversion. Source: NavRecordId, Destination: NavGuid. | Argument ~ rv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ fv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ vv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument ~ dv E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('SystemRowVersion', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavRecordId to System.Int32. | Conversion');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure RecordCalls_SystemId()
    // CLAIM: Record.SetRange and Record.SetFilter with a Variant on SystemId: it raises in every case.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('XY', Cells.RecordCalls('SystemId', 'XY'));
        Observer.Observe('A1', Cells.RecordCalls('SystemId', 'A1'));
        Observer.Observe('5', Cells.RecordCalls('SystemId', '5'));
        Observer.Observe('empty text', Cells.RecordCalls('SystemId', ''));
        Observer.Observe('Integer 5', Cells.RecordCalls('SystemId', 5));
        Observer.Observe('Date', Cells.RecordCalls('SystemId', 20260117D));
        Observer.Observe('true', Cells.RecordCalls('SystemId', true));
        Observer.Observe('Decimal', Cells.RecordCalls('SystemId', 2.5));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('XY', 'E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument / E: The value "XY" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('A1', 'E: The value "A1" can''t be evaluated into type GUID. | Evaluate:Argument / E: The value "A1" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('5', 'E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument / E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('empty text', 'E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument / E: The value "" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('Integer 5', 'E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument / E: The value "5" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('Date', 'E: The value "01/17/26" can''t be evaluated into type GUID. | Evaluate:Argument / E: The value "01/17/26" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('true', 'E: The value "Yes" can''t be evaluated into type GUID. | Evaluate:Argument / E: The value "Yes" can''t be evaluated into type GUID. | Evaluate:Argument');
        Observer.Expect('Decimal', 'E: The value "2.5" can''t be evaluated into type GUID. | Evaluate:Argument / E: The value "2.5" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        Observer.Expect('XY', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument / E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('A1', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument / E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('5', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument / E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('empty text', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument / E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('Integer 5', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument / E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('Date', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument / E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('true', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument / E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
        Observer.Expect('Decimal', 'E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument / E: Invalid Conversion. Source: NavVariant, Destination: NavGuid. | Argument');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure RecordCalls_SystemCreatedAt()
    // CLAIM: Record.SetRange and Record.SetFilter with a Variant on SystemCreatedAt: it converts for Date. It raises for XY, A1,
    //   5, empty text, Integer 5, true, Decimal.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('XY', Cells.RecordCalls('SystemCreatedAt', 'XY'));
        Observer.Observe('A1', Cells.RecordCalls('SystemCreatedAt', 'A1'));
        Observer.Observe('5', Cells.RecordCalls('SystemCreatedAt', '5'));
        Observer.Observe('empty text', Cells.RecordCalls('SystemCreatedAt', ''));
        Observer.Observe('Integer 5', Cells.RecordCalls('SystemCreatedAt', 5));
        Observer.Observe('Date', Cells.RecordCalls('SystemCreatedAt', 20260117D));
        Observer.Observe('true', Cells.RecordCalls('SystemCreatedAt', true));
        Observer.Observe('Decimal', Cells.RecordCalls('SystemCreatedAt', 2.5));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('XY', 'E: The value "XY" can''t be evaluated into type DateTime. | Evaluate:Conversion / E: The value "XY" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('A1', 'E: The value "A1" can''t be evaluated into type DateTime. | Evaluate:Conversion / E: The value "A1" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('5', 'E: The value "5" can''t be evaluated into type DateTime. | Evaluate:Conversion / E: The value "5" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('empty text', 'E: The value "" can''t be evaluated into type DateTime. | Evaluate:Conversion / E: The value "" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Integer 5', 'E: The value "5" can''t be evaluated into type DateTime. | Evaluate:Conversion / E: The value "5" can''t be evaluated into type DateTime. | Evaluate:Conversion');
#else
        Observer.Expect('XY', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion / E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('A1', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion / E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('5', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion / E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('empty text', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion / E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.DateTime. | Conversion');
        Observer.Expect('Integer 5', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion / E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavInteger to System.DateTime. | Conversion');
#endif
        Observer.Expect('Date', 'ok: 01/17/26 12:00 AM / ok: 01/17/26 12:00 AM');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('true', 'E: The value "Yes" can''t be evaluated into type DateTime. | Evaluate:Conversion / E: The value "Yes" can''t be evaluated into type DateTime. | Evaluate:Conversion');
        Observer.Expect('Decimal', 'E: The value "2.5" can''t be evaluated into type DateTime. | Evaluate:Conversion / E: The value "2.5" can''t be evaluated into type DateTime. | Evaluate:Conversion');
#else
        Observer.Expect('true', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBoolean to System.DateTime. | Conversion / E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBoolean to System.DateTime. | Conversion');
        Observer.Expect('Decimal', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion / E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDecimal to System.DateTime. | Conversion');
#endif
        Observer.Verify();
    end;

    [Test]
    procedure RecordCalls_SystemRowVersion()
    // CLAIM: Record.SetRange and Record.SetFilter with a Variant on SystemRowVersion: it converts for 5, Integer 5, Date, true. It
    //   raises for XY, A1, empty text, Decimal.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Observer.Observe('XY', Cells.RecordCalls('SystemRowVersion', 'XY'));
        Observer.Observe('A1', Cells.RecordCalls('SystemRowVersion', 'A1'));
        Observer.Observe('5', Cells.RecordCalls('SystemRowVersion', '5'));
        Observer.Observe('empty text', Cells.RecordCalls('SystemRowVersion', ''));
        Observer.Observe('Integer 5', Cells.RecordCalls('SystemRowVersion', 5));
        Observer.Observe('Date', Cells.RecordCalls('SystemRowVersion', 20260117D));
        Observer.Observe('true', Cells.RecordCalls('SystemRowVersion', true));
        Observer.Observe('Decimal', Cells.RecordCalls('SystemRowVersion', 2.5));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('XY', 'E: The value "XY" can''t be evaluated into type BigInteger. | Evaluate:Format / E: The value "XY" can''t be evaluated into type BigInteger. | Evaluate:Format');
        Observer.Expect('A1', 'E: The value "A1" can''t be evaluated into type BigInteger. | Evaluate:Format / E: The value "A1" can''t be evaluated into type BigInteger. | Evaluate:Format');
#else
        Observer.Expect('XY', 'E: The type NavBigInteger is unknown. | NotSupportedType / E: The type NavBigInteger is unknown. | NotSupportedType');
        Observer.Expect('A1', 'E: The type NavBigInteger is unknown. | NotSupportedType / E: The type NavBigInteger is unknown. | NotSupportedType');
#endif
        Observer.Expect('5', 'ok: 5 / ok: 5');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('empty text', 'E: The value "" can''t be evaluated into type BigInteger. | Evaluate:Format / E: The value "" can''t be evaluated into type BigInteger. | Evaluate:Format');
#else
        Observer.Expect('empty text', 'E: The type NavBigInteger is unknown. | NotSupportedType / E: The type NavBigInteger is unknown. | NotSupportedType');
#endif
        Observer.Expect('Integer 5', 'ok: 5 / ok: 5');
        Observer.Expect('Date', 'ok: 1479997 / ok: 1479997');
        Observer.Expect('true', 'ok: 1 / ok: 1');
        Observer.Expect('Decimal', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 2.5 to System.Int64. | ConversionCast / E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 2.5 to System.Int64. | ConversionCast');
        Observer.Verify();
    end;
}
