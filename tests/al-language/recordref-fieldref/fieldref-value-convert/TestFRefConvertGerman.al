// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-validate-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: ALT Universal (60000), ALT Status (60009), Probe Observer (69160)
// BC versions: 27.5+
// Area: the conversions of "REC FRef Convert Number/Kind/Text Tests" under GlobalLanguage 1031: values, filters and error texts.
// An observation reads "<filter> / <value>": GetFilter() after the two filter calls, Format(Value, 0, 9) after the two writes. Only one
//   part means that all eight calls agree. " ~ " starts a call that differs: r SetRange, f SetFilter, v Value, d Validate; t typed,
//   v Variant. "E: " starts an error text, with its code behind " | ".
// Measured on BC 28.5 (build 28.5.54976.60678) and BC 27.5 (build 27.5.54899.60456); every reading is asserted verbatim.

// local object: helper codeunit "REC FRef Convert More Cells" holds the calls three test codeunits share.
codeunit 96152 "REC FRef Convert German Tests"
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
    procedure German_BoolTrue()
    // CLAIM: the Boolean true given to a field of every type under GlobalLanguage 1031: it converts for Integer, BigInteger,
    //   Decimal, Duration, Boolean, Option, Enum, Code, Text. It raises for Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Boolean;
    begin
        Initialize();
        X := true;
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Bool', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Bool', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Bool', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Bool', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Bool', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Bool', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Bool', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Bool', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Bool', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Bool', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Bool', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Bool', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Bool', X));
        Observer.Expect('Integer', 'ok: 1');
        Observer.Expect('BigInteger', 'ok: 1');
        Observer.Expect('Decimal', 'ok: 1');
        Observer.Expect('Duration', 'ok: 1 Millisekunde / ok: P0DT0H0M0.001S');
        Observer.Expect('Boolean', 'ok: Ja / ok: true');
        Observer.Expect('Option', 'ok: Draft / ok: 1');
        Observer.Expect('Enum', 'ok: Draft / ok: 1');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: Das Format Date „Ja“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „Ja“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „Ja“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Der Wert „Ja“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavBoolean in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavBoolean in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavBoolean in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültige Konvertierung. Quelle: NavBoolean, Ziel: NavGuid. | Argument ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: JA');
        Observer.Expect('Text', 'ok: Ja');
        Observer.Verify();
    end;

    [Test]
    procedure German_Int5()
    // CLAIM: the Integer 5 given to a field of every type under GlobalLanguage 1031: it converts for Integer, BigInteger, Decimal,
    //   Duration, Boolean, Option, Enum, Code, Text. It raises for Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Integer;
    begin
        Initialize();
        X := 5;
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Int', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Int', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Int', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Int', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Int', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Int', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Int', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Int', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Int', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Int', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Int', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Int', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Int', X));
        Observer.Expect('Integer', 'ok: 5');
        Observer.Expect('BigInteger', 'ok: 5');
        Observer.Expect('Decimal', 'ok: 5');
        Observer.Expect('Duration', 'ok: 5 Millisekunden / ok: P0DT0H0M0.005S');
        Observer.Expect('Boolean', 'ok: Ja / ok: true');
        Observer.Expect('Option', 'ok: 5');
        Observer.Expect('Enum', 'ok: 5');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: Das Format Date „5“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „5“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „5“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Der Wert „5“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavInteger in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavInteger in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavInteger in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültige Konvertierung. Quelle: NavInteger, Ziel: NavGuid. | Argument ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 5');
        Observer.Expect('Text', 'ok: 5');
        Observer.Verify();
    end;

    [Test]
    procedure German_IntMinus3()
    // CLAIM: the Integer -3 given to a field of every type under GlobalLanguage 1031: it converts for Integer, BigInteger,
    //   Decimal, Duration, Boolean, Option, Enum, Code, Text. It raises for Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Integer;
    begin
        Initialize();
        X := -3;
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Int', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Int', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Int', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Int', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Int', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Int', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Int', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Int', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Int', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Int', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Int', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Int', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Int', X));
        Observer.Expect('Integer', 'ok: -3');
        Observer.Expect('BigInteger', 'ok: -3');
        Observer.Expect('Decimal', 'ok: -3');
        Observer.Expect('Duration', 'ok: -3 Millisekunden / ok: -P0DT0H0M0.003S');
        Observer.Expect('Boolean', 'ok: Ja / ok: true');
        Observer.Expect('Option', 'ok: -3');
        Observer.Expect('Enum', 'ok: -3');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: Das Format Date „-3“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „-3“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „-3“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Der Wert „-3“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavInteger in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavInteger in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavInteger in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültige Konvertierung. Quelle: NavInteger, Ziel: NavGuid. | Argument ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: -3');
        Observer.Expect('Text', 'ok: -3');
        Observer.Verify();
    end;

    [Test]
    procedure German_Big5Billion()
    // CLAIM: the BigInteger 5000000000L given to a field of every type under GlobalLanguage 1031: it converts for BigInteger,
    //   Decimal, Duration, Code, Text. It raises for Integer, Boolean, Option, Enum, Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: BigInteger;
    begin
        Initialize();
        X := 5000000000L;
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Big', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Big', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Big', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Big', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Big', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Big', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Big', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Big', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Big', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Big', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Big', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Big', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Big', X));
        Observer.Expect('Integer', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('BigInteger', 'ok: 5000000000');
        Observer.Expect('Decimal', 'ok: 5,000,000,000 / ok: 5000000000');
        Observer.Expect('Duration', 'ok: 57 Tage 20 Stunden 53 Minuten 20 Sekunden / ok: P57DT20H53M20.0S');
        Observer.Expect('Boolean', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('Option', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
        Observer.Expect('Enum', 'E: Arithmetic operation resulted in an overflow. | AL:Overflow');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: Das Format Date „5000000000“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „5000000000“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „5000000000“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Der Wert „5000000000“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavBigInteger in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavBigInteger in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavBigInteger in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültige Konvertierung. Quelle: NavBigInteger, Ziel: NavGuid. | Argument ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 5000000000');
        Observer.Expect('Text', 'ok: 5000000000');
        Observer.Verify();
    end;

    [Test]
    procedure German_Dec2Half()
    // CLAIM: the Decimal 2.5 given to a field of every type under GlobalLanguage 1031: it converts for Decimal, Code, Text. It
    //   raises for Integer, BigInteger, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Decimal;
    begin
        Initialize();
        X := 2.5;
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Dec', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Dec', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Dec', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Dec', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Dec', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Dec', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Dec', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Dec', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Dec', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Dec', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Dec', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Dec', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Dec', X));
        Observer.Expect('Integer', 'E: Überlauf bei der Konvertierung des Werts 2.5 von Microsoft.Dynamics.Nav.Runtime.Decimal18 in System.Int32. | ConversionCast');
        Observer.Expect('BigInteger', 'E: Überlauf bei der Konvertierung des Werts 2.5 von Microsoft.Dynamics.Nav.Runtime.Decimal18 in System.Int64. | ConversionCast');
        Observer.Expect('Decimal', 'ok: 2.5');
        Observer.Expect('Duration', 'E: Überlauf bei der Konvertierung des Werts 2.5 von Microsoft.Dynamics.Nav.Runtime.Decimal18 in System.Int64. | ConversionCast');
        Observer.Expect('Boolean', 'E: Überlauf bei der Konvertierung des Werts 2.5 von Microsoft.Dynamics.Nav.Runtime.Decimal18 in System.Int32. | ConversionCast');
        Observer.Expect('Option', 'E: Überlauf bei der Konvertierung des Werts 2.5 von Microsoft.Dynamics.Nav.Runtime.Decimal18 in System.Int32. | ConversionCast');
        Observer.Expect('Enum', 'E: Überlauf bei der Konvertierung des Werts 2.5 von Microsoft.Dynamics.Nav.Runtime.Decimal18 in System.Int32. | ConversionCast');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: Das Format Date „2.5“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „2.5“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „2.5“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Der Wert „2.5“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavDecimal in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavDecimal in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavDecimal in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültige Konvertierung. Quelle: NavDecimal, Ziel: NavGuid. | Argument ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 2.5');
        Observer.Expect('Text', 'ok: 2.5');
        Observer.Verify();
    end;

    [Test]
    procedure German_Dec1000Half()
    // CLAIM: the Decimal 1000.5 given to a field of every type under GlobalLanguage 1031: it converts for Decimal, Code, Text. It
    //   raises for Integer, BigInteger, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Decimal;
    begin
        Initialize();
        X := 1000.5;
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Dec', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Dec', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Dec', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Dec', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Dec', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Dec', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Dec', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Dec', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Dec', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Dec', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Dec', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Dec', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Dec', X));
        Observer.Expect('Integer', 'E: Überlauf bei der Konvertierung des Werts 1000.5 von Microsoft.Dynamics.Nav.Runtime.Decimal18 in System.Int32. | ConversionCast');
        Observer.Expect('BigInteger', 'E: Überlauf bei der Konvertierung des Werts 1000.5 von Microsoft.Dynamics.Nav.Runtime.Decimal18 in System.Int64. | ConversionCast');
        Observer.Expect('Decimal', 'ok: 1,000.5 / ok: 1000.5');
        Observer.Expect('Duration', 'E: Überlauf bei der Konvertierung des Werts 1000.5 von Microsoft.Dynamics.Nav.Runtime.Decimal18 in System.Int64. | ConversionCast');
        Observer.Expect('Boolean', 'E: Überlauf bei der Konvertierung des Werts 1000.5 von Microsoft.Dynamics.Nav.Runtime.Decimal18 in System.Int32. | ConversionCast');
        Observer.Expect('Option', 'E: Überlauf bei der Konvertierung des Werts 1000.5 von Microsoft.Dynamics.Nav.Runtime.Decimal18 in System.Int32. | ConversionCast');
        Observer.Expect('Enum', 'E: Überlauf bei der Konvertierung des Werts 1000.5 von Microsoft.Dynamics.Nav.Runtime.Decimal18 in System.Int32. | ConversionCast');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: Das Format Date „1,000.5“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „1,000.5“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „1,000.5“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Der Wert „1,000.5“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavDecimal in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavDecimal in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavDecimal in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültige Konvertierung. Quelle: NavDecimal, Ziel: NavGuid. | Argument ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 1,000.5');
        Observer.Expect('Text', 'ok: 1,000.5');
        Observer.Verify();
    end;

    [Test]
    procedure German_Dec3Billion()
    // CLAIM: the Decimal 3000000000.0 given to a field of every type under GlobalLanguage 1031: it converts for BigInteger,
    //   Decimal, Duration, Code, Text. It raises for Integer, Boolean, Option, Enum, Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Decimal;
    begin
        Initialize();
        X := 3000000000.0;
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Dec', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Dec', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Dec', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Dec', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Dec', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Dec', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Dec', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Dec', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Dec', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Dec', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Dec', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Dec', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Dec', X));
        Observer.Expect('Integer', 'E: Überlauf bei der Konvertierung des Werts 3000000000.0 von Microsoft.Dynamics.Nav.Runtime.Decimal18 in System.Int32. | ConversionCast');
        Observer.Expect('BigInteger', 'ok: 3000000000');
        Observer.Expect('Decimal', 'ok: 3,000,000,000 / ok: 3000000000');
        Observer.Expect('Duration', 'ok: 34 Tage 17 Stunden 20 Minuten / ok: P34DT17H20M0.0S');
        Observer.Expect('Boolean', 'E: Überlauf bei der Konvertierung des Werts 3000000000.0 von Microsoft.Dynamics.Nav.Runtime.Decimal18 in System.Int32. | ConversionCast');
        Observer.Expect('Option', 'E: Überlauf bei der Konvertierung des Werts 3000000000.0 von Microsoft.Dynamics.Nav.Runtime.Decimal18 in System.Int32. | ConversionCast');
        Observer.Expect('Enum', 'E: Überlauf bei der Konvertierung des Werts 3000000000.0 von Microsoft.Dynamics.Nav.Runtime.Decimal18 in System.Int32. | ConversionCast');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: Das Format Date „3,000,000,000“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „3,000,000,000“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „3,000,000,000“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Der Wert „3,000,000,000“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavDecimal in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavDecimal in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavDecimal in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültige Konvertierung. Quelle: NavDecimal, Ziel: NavGuid. | Argument ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 3,000,000,000');
        Observer.Expect('Text', 'ok: 3,000,000,000');
        Observer.Verify();
    end;

    [Test]
    procedure German_OptOne()
    // CLAIM: the Option One given to a field of every type under GlobalLanguage 1031: it converts for Integer, BigInteger,
    //   Decimal, Duration, Boolean, Option, Enum, Code, Text. It raises for Date, Time, DateTime, Guid. The calls differ for
    //   Option, Enum.
    var
        Observer: Codeunit "Probe Observer";
        X: Option " ",One,Two;
    begin
        Initialize();
        X := X::One;
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Opt', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Opt', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Opt', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Opt', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Opt', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Opt', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Opt', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Opt', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Opt', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Opt', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Opt', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Opt', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Opt', X));
        Observer.Expect('Integer', 'ok: 1');
        Observer.Expect('BigInteger', 'ok: 1');
        Observer.Expect('Decimal', 'ok: 1');
        Observer.Expect('Duration', 'ok: 1 Millisekunde / ok: P0DT0H0M0.001S');
        Observer.Expect('Boolean', 'ok: Ja / ok: true');
        Observer.Expect('Option', 'ok: Draft / ok: 1 ~ ft ok: One');
        Observer.Expect('Enum', 'ok: Draft / ok: 1 ~ ft ok: One');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: Das Format Date „One“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „One“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „One“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Der Wert „One“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavOption in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavOption in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavOption in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültige Konvertierung. Quelle: NavOption, Ziel: NavGuid. | Argument ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: ONE');
        Observer.Expect('Text', 'ok: One');
        Observer.Verify();
    end;

    [Test]
    procedure German_EnumActive()
    // CLAIM: the Enum value Active given to a field of every type under GlobalLanguage 1031: it converts for Integer, BigInteger,
    //   Decimal, Duration, Boolean, Option, Enum, Code, Text. It raises for Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Enum "ALT Status";
    begin
        Initialize();
        X := X::Active;
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Enum', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Enum', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Enum', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Enum', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Enum', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Enum', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Enum', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Enum', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Enum', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Enum', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Enum', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Enum', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Enum', X));
        Observer.Expect('Integer', 'ok: 2');
        Observer.Expect('BigInteger', 'ok: 2');
        Observer.Expect('Decimal', 'ok: 2');
        Observer.Expect('Duration', 'ok: 2 Millisekunden / ok: P0DT0H0M0.002S');
        Observer.Expect('Boolean', 'ok: Ja / ok: true');
        Observer.Expect('Option', 'ok: Active / ok: 2');
        Observer.Expect('Enum', 'ok: Active / ok: 2');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: Das Format Date „Active“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „Active“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „Active“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Der Wert „Active“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavOption in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavOption in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavOption in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültige Konvertierung. Quelle: NavOption, Ziel: NavGuid. | Argument ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: ACTIVE');
        Observer.Expect('Text', 'ok: Active');
        Observer.Verify();
    end;

    [Test]
    procedure German_ChrA()
    // CLAIM: the Char 'A' given to a field of every type under GlobalLanguage 1031: it converts for Integer, BigInteger, Decimal,
    //   Duration, Boolean, Option, Enum, Code, Text. It raises for Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Char;
    begin
        Initialize();
        X := 'A';
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Chr', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Chr', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Chr', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Chr', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Chr', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Chr', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Chr', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Chr', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Chr', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Chr', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Chr', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Chr', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Chr', X));
        Observer.Expect('Integer', 'ok: 65');
        Observer.Expect('BigInteger', 'ok: 65');
        Observer.Expect('Decimal', 'ok: 65');
        Observer.Expect('Duration', 'ok: 65 Millisekunden / ok: P0DT0H0M0.065S');
        Observer.Expect('Boolean', 'ok: Ja / ok: true');
        Observer.Expect('Option', 'ok: 65');
        Observer.Expect('Enum', 'ok: 65');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: Das Format Date „A“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „A“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „A“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Der Wert „A“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavChar in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavChar in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavChar in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültige Konvertierung. Quelle: NavChar, Ziel: NavGuid. | Argument ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: A');
        Observer.Expect('Text', 'ok: A');
        Observer.Verify();
    end;

    [Test]
    procedure German_Byt5()
    // CLAIM: the Byte 5 given to a field of every type under GlobalLanguage 1031: it converts for Integer, BigInteger, Decimal,
    //   Duration, Boolean, Option, Enum, Code, Text. It raises for Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Byte;
    begin
        Initialize();
        X := 5;
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Byt', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Byt', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Byt', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Byt', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Byt', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Byt', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Byt', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Byt', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Byt', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Byt', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Byt', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Byt', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Byt', X));
        Observer.Expect('Integer', 'ok: 5');
        Observer.Expect('BigInteger', 'ok: 5');
        Observer.Expect('Decimal', 'ok: 5');
        Observer.Expect('Duration', 'ok: 5 Millisekunden / ok: P0DT0H0M0.005S');
        Observer.Expect('Boolean', 'ok: Ja / ok: true');
        Observer.Expect('Option', 'ok: 5');
        Observer.Expect('Enum', 'ok: 5');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: Das Format Date „\u0005“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „\u0005“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „\u0005“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Der Wert „\u0005“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavByte in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavByte in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavByte in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültige Konvertierung. Quelle: NavByte, Ziel: NavGuid. | Argument ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: \u0005');
        Observer.Expect('Text', 'ok: \u0005');
        Observer.Verify();
    end;

    [Test]
    procedure German_DatDate()
    // CLAIM: the Date 20260117D given to a field of every type under GlobalLanguage 1031: it converts for Integer, BigInteger,
    //   Decimal, Duration, Boolean, Option, Enum, Date, DateTime, Code, Text. It raises for Time, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Date;
    begin
        Initialize();
        X := 20260117D;
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Dat', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Dat', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Dat', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Dat', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Dat', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Dat', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Dat', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Dat', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Dat', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Dat', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Dat', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Dat', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Dat', X));
        Observer.Expect('Integer', 'ok: 1479997');
        Observer.Expect('BigInteger', 'ok: 1479997');
        Observer.Expect('Decimal', 'ok: 1,479,997 / ok: 1479997');
        Observer.Expect('Duration', 'ok: 24 Minuten 39 Sekunden 997 Millisekunden / ok: P0DT0H24M39.997S');
        Observer.Expect('Boolean', 'ok: Ja / ok: true');
        Observer.Expect('Option', 'ok: 1479997');
        Observer.Expect('Enum', 'ok: 1479997');
        Observer.Expect('Date', 'ok: 01/17/26 / ok: 2026-01-17');
        Observer.Expect('Time', 'E: Die Zeit ist ungültig. | InvalidTime');
        Observer.Expect('DateTime', 'ok: 01/17/26 12:00 AM / ok: 2026-01-17T00:00:00Z');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Guid', 'E: Der Wert „01/17/26“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Guid', 'E: Ungültige Konvertierung. Quelle: NavDate, Ziel: NavGuid. | Argument ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 01/17/26');
        Observer.Expect('Text', 'ok: 01/17/26');
        Observer.Verify();
    end;

    [Test]
    procedure German_DatClosing()
    // CLAIM: the Date ClosingDate(20260117D) given to a field of every type under GlobalLanguage 1031: it converts for Integer,
    //   BigInteger, Decimal, Duration, Boolean, Option, Enum, Date, DateTime, Code, Text. It raises for Time, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Date;
    begin
        Initialize();
        X := ClosingDate(20260117D);
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Dat', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Dat', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Dat', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Dat', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Dat', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Dat', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Dat', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Dat', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Dat', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Dat', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Dat', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Dat', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Dat', X));
        Observer.Expect('Integer', 'ok: 1479998');
        Observer.Expect('BigInteger', 'ok: 1479998');
        Observer.Expect('Decimal', 'ok: 1,479,998 / ok: 1479998');
        Observer.Expect('Duration', 'ok: 24 Minuten 39 Sekunden 998 Millisekunden / ok: P0DT0H24M39.998S');
        Observer.Expect('Boolean', 'ok: Ja / ok: true');
        Observer.Expect('Option', 'ok: 1479998');
        Observer.Expect('Enum', 'ok: 1479998');
        Observer.Expect('Date', 'ok: U01/17/26 / ok: 2026-01-17');
        Observer.Expect('Time', 'E: Die Zeit ist ungültig. | InvalidTime');
        Observer.Expect('DateTime', 'ok: 01/17/26 11:59:59 PM / ok: 2026-01-17T23:59:59Z');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Guid', 'E: Der Wert „U01/17/26“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Guid', 'E: Ungültige Konvertierung. Quelle: NavDate, Ziel: NavGuid. | Argument ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: U01/17/26');
        Observer.Expect('Text', 'ok: U01/17/26');
        Observer.Verify();
    end;

    [Test]
    procedure German_TimNoon()
    // CLAIM: the Time 120000T given to a field of every type under GlobalLanguage 1031: it converts for Integer, BigInteger,
    //   Decimal, Duration, Boolean, Option, Enum, Time, DateTime, Code, Text. It raises for Date, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Time;
    begin
        Initialize();
        X := 120000T;
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Tim', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Tim', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Tim', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Tim', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Tim', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Tim', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Tim', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Tim', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Tim', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Tim', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Tim', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Tim', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Tim', X));
        Observer.Expect('Integer', 'ok: 43200001');
        Observer.Expect('BigInteger', 'ok: 43200001');
        Observer.Expect('Decimal', 'ok: 43,200,001 / ok: 43200001');
        Observer.Expect('Duration', 'ok: 12 Stunden 1 Millisekunde / ok: P0DT12H0M0.001S');
        Observer.Expect('Boolean', 'ok: Ja / ok: true');
        Observer.Expect('Option', 'ok: 43200001');
        Observer.Expect('Enum', 'ok: 43200001');
        Observer.Expect('Date', 'E: Das Datum ist ungültig. | DateInvalid');
        Observer.Expect('Time', 'ok: 12:00:00 PM / ok: 12:00:00');
        Observer.Expect('DateTime', 'ok: 01/02/0001 12:00 PM / ok: 0001-01-02T12:00:00Z');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Guid', 'E: Der Wert „12:00:00 PM“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Guid', 'E: Ungültige Konvertierung. Quelle: NavTime, Ziel: NavGuid. | Argument ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 12:00:00 PM');
        Observer.Expect('Text', 'ok: 12:00:00 PM');
        Observer.Verify();
    end;

    [Test]
    procedure German_DTNoon()
    // CLAIM: the DateTime 17 January 2026 12:00 given to a field of every type under GlobalLanguage 1031: it converts for
    //   BigInteger, Decimal, Duration, DateTime, Code, Text. It raises for Integer, Boolean, Option, Enum, Date, Time, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: DateTime;
    begin
        Initialize();
        X := CreateDateTime(20260117D, 120000T);
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'DT', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'DT', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'DT', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'DT', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'DT', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'DT', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'DT', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'DT', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'DT', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'DT', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'DT', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'DT', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'DT', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: Der Wert „01/17/26 12:00 PM“ kann nicht in Typ Integer ausgewertet werden. | Evaluate:Conversion');
#else
        Observer.Expect('Integer', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavDateTime in System.Int32 ist nicht möglich. | Conversion');
#endif
        Observer.Expect('BigInteger', 'ok: 63935870400001');
        Observer.Expect('Decimal', 'ok: 63,935,870,400,001 / ok: 63935870400001');
        Observer.Expect('Duration', 'ok: 739998 Tage 12 Stunden 1 Millisekunde / ok: P739998DT12H0M0.001S');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Boolean', 'E: Der Wert „01/17/26 12:00 PM“ kann nicht in Typ Boolean ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Option', 'E: Der Wert „01/17/26 12:00 PM“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Enum', 'E: Der Wert „01/17/26 12:00 PM“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Conversion');
#else
        Observer.Expect('Boolean', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavDateTime in System.Int32 ist nicht möglich. | Conversion');
        Observer.Expect('Option', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavDateTime in System.Int32 ist nicht möglich. | Conversion');
        Observer.Expect('Enum', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavDateTime in System.Int32 ist nicht möglich. | Conversion');
#endif
        Observer.Expect('Date', 'E: Das Datum ist ungültig. | DateInvalid');
        Observer.Expect('Time', 'E: Die Zeit ist ungültig. | InvalidTime');
        Observer.Expect('DateTime', 'ok: 01/17/26 12:00 PM / ok: 2026-01-17T12:00:00Z');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Guid', 'E: Der Wert „01/17/26 12:00 PM“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Guid', 'E: Ungültige Konvertierung. Quelle: NavDateTime, Ziel: NavGuid. | Argument ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 01/17/26 12:00 PM');
        Observer.Expect('Text', 'ok: 01/17/26 12:00 PM');
        Observer.Verify();
    end;

    [Test]
    procedure German_Dur1500()
    // CLAIM: the Duration 1500 given to a field of every type under GlobalLanguage 1031: it converts for Integer, BigInteger,
    //   Decimal, Duration, Boolean, Option, Enum, Text. It raises for Date, Time, DateTime, Guid, Code.
    var
        Observer: Codeunit "Probe Observer";
        X: Duration;
    begin
        Initialize();
        X := 1500;
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Dur', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Dur', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Dur', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Dur', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Dur', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Dur', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Dur', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Dur', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Dur', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Dur', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Dur', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Dur', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Dur', X));
        Observer.Expect('Integer', 'ok: 1500');
        Observer.Expect('BigInteger', 'ok: 1500');
        Observer.Expect('Decimal', 'ok: 1,500 / ok: 1500');
        Observer.Expect('Duration', 'ok: 1 Sekunde 500 Millisekunden / ok: P0DT0H0M1.5S');
        Observer.Expect('Boolean', 'ok: Ja / ok: true');
        Observer.Expect('Option', 'ok: 1500');
        Observer.Expect('Enum', 'ok: 1500');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: Das Format Date „1 Sekunde 500 Millisekunden“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „1 Sekunde 500 Millisekunden“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „1 Sekunde 500 Millisekunden“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Der Wert „1 Sekunde 500 Millisekunden“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavDuration in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavDuration in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavDuration in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültige Konvertierung. Quelle: NavDuration, Ziel: NavGuid. | Argument ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'E: The length of the string is 27, but it must be less than or equal to 20 characters. Value: 1 Sekunde 500 Millisekunden | StringLengthExceeded');
        Observer.Expect('Text', 'ok: 1 Sekunde 500 Millisekunden');
        Observer.Verify();
    end;

    [Test]
    procedure German_GuiGuid()
    // CLAIM: the Guid '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}' given to a field of every type under GlobalLanguage 1031: it
    //   converts for Guid, Text. It raises for Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Date, Time,
    //   DateTime, Code.
    var
        Observer: Codeunit "Probe Observer";
        X: Guid;
    begin
        Initialize();
        X := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Gui', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Gui', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Gui', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Gui', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Gui', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Gui', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Gui', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Gui', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Gui', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Gui', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Gui', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Gui', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Gui', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: Der Wert „{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}“ kann nicht in Typ Integer ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('BigInteger', 'E: Der Wert „{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}“ kann nicht in Typ BigInteger ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Decimal', 'E: Der Wert „{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}“ kann nicht in Typ Decimal ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Duration', 'E: Der Wert „{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}“ kann nicht in Typ Duration ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Boolean', 'E: Der Wert „{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}“ kann nicht in Typ Boolean ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Option', 'E: Der Wert „{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Enum', 'E: Der Wert „{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Date', 'E: Das Format Date „{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
#else
        Observer.Expect('Integer', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavGuid in System.Int32 ist nicht möglich. | Conversion');
        Observer.Expect('BigInteger', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavGuid in System.Int32 ist nicht möglich. | Conversion');
        Observer.Expect('Decimal', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavGuid in System.Int32 ist nicht möglich. | Conversion');
        Observer.Expect('Duration', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavGuid in System.Int32 ist nicht möglich. | Conversion');
        Observer.Expect('Boolean', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavGuid in System.Int32 ist nicht möglich. | Conversion');
        Observer.Expect('Option', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavGuid in System.Int32 ist nicht möglich. | Conversion');
        Observer.Expect('Enum', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavGuid in System.Int32 ist nicht möglich. | Conversion');
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavGuid in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavGuid in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavGuid in System.DateTime ist nicht möglich. | Conversion');
#endif
        Observer.Expect('Guid', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Expect('Code', 'E: The length of the string is 38, but it must be less than or equal to 20 characters. Value: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} | StringLengthExceeded');
        Observer.Expect('Text', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Verify();
    end;

    [Test]
    procedure German_TxtEmpty()
    // CLAIM: the text '' given to a field of every type under GlobalLanguage 1031: it converts for Code, Text. It raises for
    //   Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '';
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: Der Wert „“ kann nicht in Typ Integer ausgewertet werden. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: Der Wert „“ kann nicht in Typ BigInteger ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: Der Wert „“ kann nicht in Typ Decimal ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Duration', 'E: Der Wert „“ kann nicht in Typ Duration ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: Der Wert „“ kann nicht in Typ Boolean ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option', 'E: Der Wert „“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Enum', 'E: Der Wert „“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Date', 'E: Das Format Date „“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Der Wert „“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ fv E: Der Wert „“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ vv E: Der Wert „“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ dv E: Der Wert „“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: Typ NavInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: Typ NavBigInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('Decimal', 'E: Typ NavDecimal ist unbekannt. | NotSupportedType');
        Observer.Expect('Duration', 'E: Typ NavDuration ist unbekannt. | NotSupportedType');
        Observer.Expect('Boolean', 'E: Typ NavBoolean ist unbekannt. | NotSupportedType');
        Observer.Expect('Option', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Enum', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: '''' / ok: ');
        Observer.Expect('Text', 'ok: '''' / ok: ');
        Observer.Verify();
    end;

    [Test]
    procedure German_TxtXY()
    // CLAIM: the text 'XY' given to a field of every type under GlobalLanguage 1031: it converts for Code, Text. It raises for
    //   Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := 'XY';
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: Der Wert „XY“ kann nicht in Typ Integer ausgewertet werden. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: Der Wert „XY“ kann nicht in Typ BigInteger ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: Der Wert „XY“ kann nicht in Typ Decimal ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Duration', 'E: Der Wert „XY“ kann nicht in Typ Duration ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: Der Wert „XY“ kann nicht in Typ Boolean ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option', 'E: Der Wert „XY“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Enum', 'E: Der Wert „XY“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Date', 'E: Das Format Date „XY“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „XY“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „XY“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Der Wert „XY“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ fv E: Der Wert „XY“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ vv E: Der Wert „XY“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ dv E: Der Wert „XY“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: Typ NavInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: Typ NavBigInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('Decimal', 'E: Typ NavDecimal ist unbekannt. | NotSupportedType');
        Observer.Expect('Duration', 'E: Typ NavDuration ist unbekannt. | NotSupportedType');
        Observer.Expect('Boolean', 'E: Typ NavBoolean ist unbekannt. | NotSupportedType');
        Observer.Expect('Option', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Enum', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: XY');
        Observer.Expect('Text', 'ok: XY');
        Observer.Verify();
    end;

    [Test]
    procedure German_Txt5()
    // CLAIM: the text '5' given to a field of every type under GlobalLanguage 1031: it converts for Integer, BigInteger, Decimal,
    //   Duration, Boolean, Option, Enum, Code, Text. It raises for Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '5';
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Txt', X));
        Observer.Expect('Integer', 'ok: 5');
        Observer.Expect('BigInteger', 'ok: 5');
        Observer.Expect('Decimal', 'ok: 5');
        Observer.Expect('Duration', 'ok: 5 Millisekunden / ok: P0DT0H0M0.005S');
        Observer.Expect('Boolean', 'ok: Ja / ok: true');
        Observer.Expect('Option', 'ok: 5');
        Observer.Expect('Enum', 'ok: 5');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: Das Format Date „5“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „5“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „5“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Der Wert „5“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ fv E: Der Wert „5“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ vv E: Der Wert „5“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ dv E: Der Wert „5“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 5');
        Observer.Expect('Text', 'ok: 5');
        Observer.Verify();
    end;

    [Test]
    procedure German_CodABC()
    // CLAIM: the Code 'ABC' given to a field of every type under GlobalLanguage 1031: it converts for Code, Text. It raises for
    //   Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Code[50];
    begin
        Initialize();
        X := 'ABC';
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Cod', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Cod', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Cod', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Cod', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Cod', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Cod', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Cod', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Cod', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Cod', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Cod', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Cod', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Cod', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Cod', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: Der Wert „ABC“ kann nicht in Typ Integer ausgewertet werden. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: Der Wert „ABC“ kann nicht in Typ BigInteger ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: Der Wert „ABC“ kann nicht in Typ Decimal ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Duration', 'E: Der Wert „ABC“ kann nicht in Typ Duration ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: Der Wert „ABC“ kann nicht in Typ Boolean ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option', 'E: Der Wert „ABC“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Enum', 'E: Der Wert „ABC“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Date', 'E: Das Format Date „ABC“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „ABC“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „ABC“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Der Wert „ABC“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ fv E: Der Wert „ABC“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ vv E: Der Wert „ABC“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ dv E: Der Wert „ABC“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: Typ NavInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: Typ NavBigInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('Decimal', 'E: Typ NavDecimal ist unbekannt. | NotSupportedType');
        Observer.Expect('Duration', 'E: Typ NavDuration ist unbekannt. | NotSupportedType');
        Observer.Expect('Boolean', 'E: Typ NavBoolean ist unbekannt. | NotSupportedType');
        Observer.Expect('Option', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Enum', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavCode in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavCode in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavCode in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: ABC');
        Observer.Expect('Text', 'ok: ABC');
        Observer.Verify();
    end;

    [Test]
    procedure German_TimMidnight()
    // CLAIM: the Time 000000T given to a field of every type under GlobalLanguage 1031: it converts for Integer, BigInteger,
    //   Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Code, Text. It raises for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Time;
    begin
        Initialize();
        X := 000000T;
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Tim', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Tim', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Tim', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Tim', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Tim', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Tim', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Tim', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Tim', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Tim', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Tim', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Tim', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Tim', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Tim', X));
        Observer.Expect('Integer', 'ok: 1');
        Observer.Expect('BigInteger', 'ok: 1');
        Observer.Expect('Decimal', 'ok: 1');
        Observer.Expect('Duration', 'ok: 1 Millisekunde / ok: P0DT0H0M0.001S');
        Observer.Expect('Boolean', 'ok: Ja / ok: true');
        Observer.Expect('Option', 'ok: Draft / ok: 1');
        Observer.Expect('Enum', 'ok: Draft / ok: 1');
        Observer.Expect('Date', 'ok: 01/01/0000 / ok: 0001-01-02');
        Observer.Expect('Time', 'ok: 12:00:00 AM / ok: 00:00:00');
        Observer.Expect('DateTime', 'ok: 01/01/0000 12:00 AM / ok: 0000-01-01T00:00:00Z');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Guid', 'E: Der Wert „12:00:00 AM“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Guid', 'E: Ungültige Konvertierung. Quelle: NavTime, Ziel: NavGuid. | Argument ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 12:00:00 AM');
        Observer.Expect('Text', 'ok: 12:00:00 AM');
        Observer.Verify();
    end;

    [Test]
    procedure German_DTUndefined()
    // CLAIM: the DateTime 0DT given to a field of every type under GlobalLanguage 1031: it converts for BigInteger, Decimal,
    //   Duration, Date, Time, DateTime, Code, Text. It raises for Integer, Boolean, Option, Enum, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: DateTime;
    begin
        Initialize();
        X := 0DT;
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'DT', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'DT', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'DT', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'DT', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'DT', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'DT', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'DT', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'DT', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'DT', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'DT', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'DT', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'DT', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'DT', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: Der Wert „“ kann nicht in Typ Integer ausgewertet werden. | Evaluate:Conversion');
#else
        Observer.Expect('Integer', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavDateTime in System.Int32 ist nicht möglich. | Conversion');
#endif
        Observer.Expect('BigInteger', 'ok: 0');
        Observer.Expect('Decimal', 'ok: 0');
        Observer.Expect('Duration', 'ok: '''' / ok: P0DT0H0M0.0S');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Boolean', 'E: Der Wert „“ kann nicht in Typ Boolean ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Option', 'E: Der Wert „“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Enum', 'E: Der Wert „“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Conversion');
#else
        Observer.Expect('Boolean', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavDateTime in System.Int32 ist nicht möglich. | Conversion');
        Observer.Expect('Option', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavDateTime in System.Int32 ist nicht möglich. | Conversion');
        Observer.Expect('Enum', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavDateTime in System.Int32 ist nicht möglich. | Conversion');
#endif
        Observer.Expect('Date', 'ok: '''' / ok: ');
        Observer.Expect('Time', 'ok: '''' / ok: ');
        Observer.Expect('DateTime', 'ok: '''' / ok: ');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Guid', 'E: Der Wert „“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Guid', 'E: Ungültige Konvertierung. Quelle: NavDateTime, Ziel: NavGuid. | Argument ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: '''' / ok: ');
        Observer.Expect('Text', 'ok: '''' / ok: ');
        Observer.Verify();
    end;

    [Test]
    procedure German_DatUndefined()
    // CLAIM: the Date 0D given to a field of every type under GlobalLanguage 1031: it converts for Integer, BigInteger, Decimal,
    //   Duration, Boolean, Option, Enum, Date, Time, DateTime, Code, Text. It raises for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Date;
    begin
        Initialize();
        X := 0D;
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Dat', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Dat', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Dat', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Dat', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Dat', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Dat', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Dat', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Dat', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Dat', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Dat', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Dat', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Dat', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Dat', X));
        Observer.Expect('Integer', 'ok: 0');
        Observer.Expect('BigInteger', 'ok: 0');
        Observer.Expect('Decimal', 'ok: 0');
        Observer.Expect('Duration', 'ok: '''' / ok: P0DT0H0M0.0S');
        Observer.Expect('Boolean', 'ok: Nein / ok: false');
        Observer.Expect('Option', 'ok: '' '' / ok: 0');
        Observer.Expect('Enum', 'ok: '' '' / ok: 0');
        Observer.Expect('Date', 'ok: '''' / ok: ');
        Observer.Expect('Time', 'ok: '''' / ok: ');
        Observer.Expect('DateTime', 'ok: '''' / ok: ');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Guid', 'E: Der Wert „“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Guid', 'E: Ungültige Konvertierung. Quelle: NavDate, Ziel: NavGuid. | Argument ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: '''' / ok: ');
        Observer.Expect('Text', 'ok: '''' / ok: ');
        Observer.Verify();
    end;

    [Test]
    procedure German_BoolFalse()
    // CLAIM: the Boolean false given to a field of every type under GlobalLanguage 1031: it converts for Integer, BigInteger,
    //   Decimal, Duration, Boolean, Option, Enum, Code, Text. It raises for Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Boolean;
    begin
        Initialize();
        X := false;
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Bool', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Bool', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Bool', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Bool', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Bool', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Bool', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Bool', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Bool', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Bool', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Bool', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Bool', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Bool', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Bool', X));
        Observer.Expect('Integer', 'ok: 0');
        Observer.Expect('BigInteger', 'ok: 0');
        Observer.Expect('Decimal', 'ok: 0');
        Observer.Expect('Duration', 'ok: '''' / ok: P0DT0H0M0.0S');
        Observer.Expect('Boolean', 'ok: Nein / ok: false');
        Observer.Expect('Option', 'ok: '' '' / ok: 0');
        Observer.Expect('Enum', 'ok: '' '' / ok: 0');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: Das Format Date „Nein“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „Nein“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „Nein“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Der Wert „Nein“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavBoolean in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavBoolean in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavBoolean in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültige Konvertierung. Quelle: NavBoolean, Ziel: NavGuid. | Argument ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: NEIN');
        Observer.Expect('Text', 'ok: Nein');
        Observer.Verify();
    end;

    [Test]
    procedure German_EnumFirst()
    // CLAIM: the Enum value with the ordinal 0 given to a field of every type under GlobalLanguage 1031: it converts for Integer,
    //   BigInteger, Decimal, Duration, Boolean, Option, Enum, Code, Text. It raises for Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Enum "ALT Status";
    begin
        Initialize();
        X := "ALT Status".FromInteger(0);
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Enum', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Enum', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Enum', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Enum', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Enum', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Enum', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Enum', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Enum', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Enum', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Enum', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Enum', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Enum', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Enum', X));
        Observer.Expect('Integer', 'ok: 0');
        Observer.Expect('BigInteger', 'ok: 0');
        Observer.Expect('Decimal', 'ok: 0');
        Observer.Expect('Duration', 'ok: '''' / ok: P0DT0H0M0.0S');
        Observer.Expect('Boolean', 'ok: Nein / ok: false');
        Observer.Expect('Option', 'ok: '' '' / ok: 0');
        Observer.Expect('Enum', 'ok: '' '' / ok: 0');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: Das Format Date „ “ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „ “ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „ “ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Der Wert „ “ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavOption in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavOption in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavOption in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültige Konvertierung. Quelle: NavOption, Ziel: NavGuid. | Argument ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: '''' / ok: ');
        Observer.Expect('Text', 'ok: '' '' / ok:  ');
        Observer.Verify();
    end;

    [Test]
    procedure German_TxtYes()
    // CLAIM: the text 'Yes' given to a field of every type under GlobalLanguage 1031: it converts for Code, Text. It raises for
    //   Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := 'Yes';
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: Der Wert „Yes“ kann nicht in Typ Integer ausgewertet werden. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: Der Wert „Yes“ kann nicht in Typ BigInteger ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: Der Wert „Yes“ kann nicht in Typ Decimal ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Duration', 'E: Der Wert „Yes“ kann nicht in Typ Duration ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: Der Wert „Yes“ kann nicht in Typ Boolean ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option', 'E: Der Wert „Yes“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Enum', 'E: Der Wert „Yes“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Date', 'E: Das Format Date „Yes“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „Yes“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „Yes“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Der Wert „Yes“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ fv E: Der Wert „Yes“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ vv E: Der Wert „Yes“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ dv E: Der Wert „Yes“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: Typ NavInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: Typ NavBigInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('Decimal', 'E: Typ NavDecimal ist unbekannt. | NotSupportedType');
        Observer.Expect('Duration', 'E: Typ NavDuration ist unbekannt. | NotSupportedType');
        Observer.Expect('Boolean', 'E: Typ NavBoolean ist unbekannt. | NotSupportedType');
        Observer.Expect('Option', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Enum', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: YES');
        Observer.Expect('Text', 'ok: Yes');
        Observer.Verify();
    end;

    [Test]
    procedure German_TxtJa()
    // CLAIM: the text 'Ja' given to a field of every type under GlobalLanguage 1031: it converts for Code, Text. It raises for
    //   Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := 'Ja';
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: Der Wert „Ja“ kann nicht in Typ Integer ausgewertet werden. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: Der Wert „Ja“ kann nicht in Typ BigInteger ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: Der Wert „Ja“ kann nicht in Typ Decimal ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Duration', 'E: Der Wert „Ja“ kann nicht in Typ Duration ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: Der Wert „Ja“ kann nicht in Typ Boolean ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option', 'E: Der Wert „Ja“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Enum', 'E: Der Wert „Ja“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Date', 'E: Das Format Date „Ja“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „Ja“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „Ja“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Der Wert „Ja“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ fv E: Der Wert „Ja“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ vv E: Der Wert „Ja“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ dv E: Der Wert „Ja“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: Typ NavInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: Typ NavBigInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('Decimal', 'E: Typ NavDecimal ist unbekannt. | NotSupportedType');
        Observer.Expect('Duration', 'E: Typ NavDuration ist unbekannt. | NotSupportedType');
        Observer.Expect('Boolean', 'E: Typ NavBoolean ist unbekannt. | NotSupportedType');
        Observer.Expect('Option', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Enum', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: JA');
        Observer.Expect('Text', 'ok: Ja');
        Observer.Verify();
    end;

    [Test]
    procedure German_TxtTrue()
    // CLAIM: the text 'true' given to a field of every type under GlobalLanguage 1031: it converts for Code, Text. It raises for
    //   Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := 'true';
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: Der Wert „true“ kann nicht in Typ Integer ausgewertet werden. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: Der Wert „true“ kann nicht in Typ BigInteger ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: Der Wert „true“ kann nicht in Typ Decimal ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Duration', 'E: Der Wert „true“ kann nicht in Typ Duration ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: Der Wert „true“ kann nicht in Typ Boolean ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option', 'E: Der Wert „true“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Enum', 'E: Der Wert „true“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Date', 'E: Das Format Date „true“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „true“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „true“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Der Wert „true“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ fv E: Der Wert „true“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ vv E: Der Wert „true“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ dv E: Der Wert „true“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: Typ NavInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: Typ NavBigInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('Decimal', 'E: Typ NavDecimal ist unbekannt. | NotSupportedType');
        Observer.Expect('Duration', 'E: Typ NavDuration ist unbekannt. | NotSupportedType');
        Observer.Expect('Boolean', 'E: Typ NavBoolean ist unbekannt. | NotSupportedType');
        Observer.Expect('Option', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Enum', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: TRUE');
        Observer.Expect('Text', 'ok: true');
        Observer.Verify();
    end;

    [Test]
    procedure German_TxtWahr()
    // CLAIM: the text 'wahr' given to a field of every type under GlobalLanguage 1031: it converts for Code, Text. It raises for
    //   Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := 'wahr';
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: Der Wert „wahr“ kann nicht in Typ Integer ausgewertet werden. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: Der Wert „wahr“ kann nicht in Typ BigInteger ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: Der Wert „wahr“ kann nicht in Typ Decimal ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Duration', 'E: Der Wert „wahr“ kann nicht in Typ Duration ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: Der Wert „wahr“ kann nicht in Typ Boolean ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option', 'E: Der Wert „wahr“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Enum', 'E: Der Wert „wahr“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Date', 'E: Das Format Date „wahr“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „wahr“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „wahr“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Der Wert „wahr“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ fv E: Der Wert „wahr“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ vv E: Der Wert „wahr“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ dv E: Der Wert „wahr“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: Typ NavInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: Typ NavBigInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('Decimal', 'E: Typ NavDecimal ist unbekannt. | NotSupportedType');
        Observer.Expect('Duration', 'E: Typ NavDuration ist unbekannt. | NotSupportedType');
        Observer.Expect('Boolean', 'E: Typ NavBoolean ist unbekannt. | NotSupportedType');
        Observer.Expect('Option', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Enum', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: WAHR');
        Observer.Expect('Text', 'ok: wahr');
        Observer.Verify();
    end;

    [Test]
    procedure German_TxtActive()
    // CLAIM: the text 'Active' given to a field of every type under GlobalLanguage 1031: it converts for Code, Text. It raises for
    //   Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := 'Active';
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: Der Wert „Active“ kann nicht in Typ Integer ausgewertet werden. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: Der Wert „Active“ kann nicht in Typ BigInteger ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: Der Wert „Active“ kann nicht in Typ Decimal ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Duration', 'E: Der Wert „Active“ kann nicht in Typ Duration ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: Der Wert „Active“ kann nicht in Typ Boolean ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option', 'E: Der Wert „Active“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Enum', 'E: Der Wert „Active“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Date', 'E: Das Format Date „Active“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „Active“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „Active“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Der Wert „Active“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ fv E: Der Wert „Active“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ vv E: Der Wert „Active“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ dv E: Der Wert „Active“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: Typ NavInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: Typ NavBigInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('Decimal', 'E: Typ NavDecimal ist unbekannt. | NotSupportedType');
        Observer.Expect('Duration', 'E: Typ NavDuration ist unbekannt. | NotSupportedType');
        Observer.Expect('Boolean', 'E: Typ NavBoolean ist unbekannt. | NotSupportedType');
        Observer.Expect('Option', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Enum', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: ACTIVE');
        Observer.Expect('Text', 'ok: Active');
        Observer.Verify();
    end;

    [Test]
    procedure German_TxtPoint()
    // CLAIM: the text '1.5' given to a field of every type under GlobalLanguage 1031: it converts for Decimal, Code, Text. It
    //   raises for Integer, BigInteger, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '1.5';
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: Der Wert „1.5“ kann nicht in Typ Integer ausgewertet werden. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: Der Wert „1.5“ kann nicht in Typ BigInteger ausgewertet werden. | Evaluate:Format');
#else
        Observer.Expect('Integer', 'E: Typ NavInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: Typ NavBigInteger ist unbekannt. | NotSupportedType');
#endif
        Observer.Expect('Decimal', 'ok: 1.5');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Duration', 'E: Der Wert „1.5“ kann nicht in Typ Duration ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: Der Wert „1.5“ kann nicht in Typ Boolean ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option', 'E: Der Wert „1.5“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Enum', 'E: Der Wert „1.5“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Date', 'E: Das Format Date „1.5“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „1.5“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „1.5“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Der Wert „1.5“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ fv E: Der Wert „1.5“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ vv E: Der Wert „1.5“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ dv E: Der Wert „1.5“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Duration', 'E: Typ NavDuration ist unbekannt. | NotSupportedType');
        Observer.Expect('Boolean', 'E: Typ NavBoolean ist unbekannt. | NotSupportedType');
        Observer.Expect('Option', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Enum', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 1.5');
        Observer.Expect('Text', 'ok: 1.5');
        Observer.Verify();
    end;

    [Test]
    procedure German_TxtComma()
    // CLAIM: the text '1,5' given to a field of every type under GlobalLanguage 1031: it converts for Decimal, Code, Text. It
    //   raises for Integer, BigInteger, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '1,5';
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: Der Wert „1,5“ kann nicht in Typ Integer ausgewertet werden. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: Der Wert „1,5“ kann nicht in Typ BigInteger ausgewertet werden. | Evaluate:Format');
#else
        Observer.Expect('Integer', 'E: Typ NavInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: Typ NavBigInteger ist unbekannt. | NotSupportedType');
#endif
        Observer.Expect('Decimal', 'ok: 15');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Duration', 'E: Der Wert „1,5“ kann nicht in Typ Duration ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: Der Wert „1,5“ kann nicht in Typ Boolean ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option', 'E: Der Wert „1,5“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Enum', 'E: Der Wert „1,5“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Date', 'E: Das Format Date „1,5“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „1,5“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „1,5“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Der Wert „1,5“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ fv E: Der Wert „1,5“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ vv E: Der Wert „1,5“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ dv E: Der Wert „1,5“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Duration', 'E: Typ NavDuration ist unbekannt. | NotSupportedType');
        Observer.Expect('Boolean', 'E: Typ NavBoolean ist unbekannt. | NotSupportedType');
        Observer.Expect('Option', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Enum', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 1,5');
        Observer.Expect('Text', 'ok: 1,5');
        Observer.Verify();
    end;

    [Test]
    procedure German_TxtGermanGroup()
    // CLAIM: the text '1.234,5' given to a field of every type under GlobalLanguage 1031: it converts for Code, Text. It raises
    //   for Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '1.234,5';
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: Der Wert „1.234,5“ kann nicht in Typ Integer ausgewertet werden. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: Der Wert „1.234,5“ kann nicht in Typ BigInteger ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: Der Wert „1.234,5“ kann nicht in Typ Decimal ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Duration', 'E: Der Wert „1.234,5“ kann nicht in Typ Duration ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: Der Wert „1.234,5“ kann nicht in Typ Boolean ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option', 'E: Der Wert „1.234,5“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Enum', 'E: Der Wert „1.234,5“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Date', 'E: Das Format Date „1.234,5“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „1.234,5“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „1.234,5“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Der Wert „1.234,5“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ fv E: Der Wert „1.234,5“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ vv E: Der Wert „1.234,5“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ dv E: Der Wert „1.234,5“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: Typ NavInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: Typ NavBigInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('Decimal', 'E: Typ NavDecimal ist unbekannt. | NotSupportedType');
        Observer.Expect('Duration', 'E: Typ NavDuration ist unbekannt. | NotSupportedType');
        Observer.Expect('Boolean', 'E: Typ NavBoolean ist unbekannt. | NotSupportedType');
        Observer.Expect('Option', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Enum', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 1.234,5');
        Observer.Expect('Text', 'ok: 1.234,5');
        Observer.Verify();
    end;

    [Test]
    procedure German_TxtEnglishGroup()
    // CLAIM: the text '1,234.5' given to a field of every type under GlobalLanguage 1031: it converts for Decimal, Code, Text. It
    //   raises for Integer, BigInteger, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '1,234.5';
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: Der Wert „1,234.5“ kann nicht in Typ Integer ausgewertet werden. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: Der Wert „1,234.5“ kann nicht in Typ BigInteger ausgewertet werden. | Evaluate:Format');
#else
        Observer.Expect('Integer', 'E: Typ NavInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: Typ NavBigInteger ist unbekannt. | NotSupportedType');
#endif
        Observer.Expect('Decimal', 'ok: 1,234.5 / ok: 1234.5');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Duration', 'E: Der Wert „1,234.5“ kann nicht in Typ Duration ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: Der Wert „1,234.5“ kann nicht in Typ Boolean ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option', 'E: Der Wert „1,234.5“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Enum', 'E: Der Wert „1,234.5“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Date', 'E: Das Format Date „1,234.5“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „1,234.5“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „1,234.5“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Der Wert „1,234.5“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ fv E: Der Wert „1,234.5“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ vv E: Der Wert „1,234.5“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ dv E: Der Wert „1,234.5“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Duration', 'E: Typ NavDuration ist unbekannt. | NotSupportedType');
        Observer.Expect('Boolean', 'E: Typ NavBoolean ist unbekannt. | NotSupportedType');
        Observer.Expect('Option', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Enum', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 1,234.5');
        Observer.Expect('Text', 'ok: 1,234.5');
        Observer.Verify();
    end;

    [Test]
    procedure German_TxtGermanDate()
    // CLAIM: the text '17.01.26' given to a field of every type under GlobalLanguage 1031: it converts for Code, Text. It raises
    //   for Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '17.01.26';
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: Der Wert „17.01.26“ kann nicht in Typ Integer ausgewertet werden. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: Der Wert „17.01.26“ kann nicht in Typ BigInteger ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: Der Wert „17.01.26“ kann nicht in Typ Decimal ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Duration', 'E: Der Wert „17.01.26“ kann nicht in Typ Duration ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: Der Wert „17.01.26“ kann nicht in Typ Boolean ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option', 'E: Der Wert „17.01.26“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Enum', 'E: Der Wert „17.01.26“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Date', 'E: Das Format Date „17.01.26“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „17.01.26“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „17.01.26“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Der Wert „17.01.26“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ fv E: Der Wert „17.01.26“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ vv E: Der Wert „17.01.26“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ dv E: Der Wert „17.01.26“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: Typ NavInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: Typ NavBigInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('Decimal', 'E: Typ NavDecimal ist unbekannt. | NotSupportedType');
        Observer.Expect('Duration', 'E: Typ NavDuration ist unbekannt. | NotSupportedType');
        Observer.Expect('Boolean', 'E: Typ NavBoolean ist unbekannt. | NotSupportedType');
        Observer.Expect('Option', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Enum', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 17.01.26');
        Observer.Expect('Text', 'ok: 17.01.26');
        Observer.Verify();
    end;

    [Test]
    procedure German_TxtEnglishDate()
    // CLAIM: the text '01/17/26' given to a field of every type under GlobalLanguage 1031: it converts for Code, Text. It raises
    //   for Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '01/17/26';
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: Der Wert „01/17/26“ kann nicht in Typ Integer ausgewertet werden. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: Der Wert „01/17/26“ kann nicht in Typ BigInteger ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: Der Wert „01/17/26“ kann nicht in Typ Decimal ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Duration', 'E: Der Wert „01/17/26“ kann nicht in Typ Duration ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: Der Wert „01/17/26“ kann nicht in Typ Boolean ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option', 'E: Der Wert „01/17/26“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Enum', 'E: Der Wert „01/17/26“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Date', 'E: Das Format Date „01/17/26“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „01/17/26“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „01/17/26“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Der Wert „01/17/26“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ fv E: Der Wert „01/17/26“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ vv E: Der Wert „01/17/26“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ dv E: Der Wert „01/17/26“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: Typ NavInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: Typ NavBigInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('Decimal', 'E: Typ NavDecimal ist unbekannt. | NotSupportedType');
        Observer.Expect('Duration', 'E: Typ NavDuration ist unbekannt. | NotSupportedType');
        Observer.Expect('Boolean', 'E: Typ NavBoolean ist unbekannt. | NotSupportedType');
        Observer.Expect('Option', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Enum', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 01/17/26');
        Observer.Expect('Text', 'ok: 01/17/26');
        Observer.Verify();
    end;

    [Test]
    procedure German_TxtIsoDate()
    // CLAIM: the text '2026-01-17' given to a field of every type under GlobalLanguage 1031: it converts for Code, Text. It raises
    //   for Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '2026-01-17';
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: Der Wert „2026-01-17“ kann nicht in Typ Integer ausgewertet werden. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: Der Wert „2026-01-17“ kann nicht in Typ BigInteger ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: Der Wert „2026-01-17“ kann nicht in Typ Decimal ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Duration', 'E: Der Wert „2026-01-17“ kann nicht in Typ Duration ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: Der Wert „2026-01-17“ kann nicht in Typ Boolean ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option', 'E: Der Wert „2026-01-17“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Enum', 'E: Der Wert „2026-01-17“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Date', 'E: Das Format Date „2026-01-17“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „2026-01-17“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „2026-01-17“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Der Wert „2026-01-17“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ fv E: Der Wert „2026-01-17“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ vv E: Der Wert „2026-01-17“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ dv E: Der Wert „2026-01-17“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: Typ NavInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: Typ NavBigInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('Decimal', 'E: Typ NavDecimal ist unbekannt. | NotSupportedType');
        Observer.Expect('Duration', 'E: Typ NavDuration ist unbekannt. | NotSupportedType');
        Observer.Expect('Boolean', 'E: Typ NavBoolean ist unbekannt. | NotSupportedType');
        Observer.Expect('Option', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Enum', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 2026-01-17');
        Observer.Expect('Text', 'ok: 2026-01-17');
        Observer.Verify();
    end;

    [Test]
    procedure German_TxtClock()
    // CLAIM: the text '12:30:00' given to a field of every type under GlobalLanguage 1031: it converts for Code, Text. It raises
    //   for Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '12:30:00';
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: Der Wert „12:30:00“ kann nicht in Typ Integer ausgewertet werden. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: Der Wert „12:30:00“ kann nicht in Typ BigInteger ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: Der Wert „12:30:00“ kann nicht in Typ Decimal ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Duration', 'E: Der Wert „12:30:00“ kann nicht in Typ Duration ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: Der Wert „12:30:00“ kann nicht in Typ Boolean ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option', 'E: Der Wert „12:30:00“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Enum', 'E: Der Wert „12:30:00“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Date', 'E: Das Format Date „12:30:00“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „12:30:00“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „12:30:00“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Der Wert „12:30:00“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ fv E: Der Wert „12:30:00“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ vv E: Der Wert „12:30:00“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ dv E: Der Wert „12:30:00“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: Typ NavInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: Typ NavBigInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('Decimal', 'E: Typ NavDecimal ist unbekannt. | NotSupportedType');
        Observer.Expect('Duration', 'E: Typ NavDuration ist unbekannt. | NotSupportedType');
        Observer.Expect('Boolean', 'E: Typ NavBoolean ist unbekannt. | NotSupportedType');
        Observer.Expect('Option', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Enum', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 12:30:00');
        Observer.Expect('Text', 'ok: 12:30:00');
        Observer.Verify();
    end;

    [Test]
    procedure German_TxtEnglishClock()
    // CLAIM: the text '12:30 PM' given to a field of every type under GlobalLanguage 1031: it converts for Code, Text. It raises
    //   for Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '12:30 PM';
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: Der Wert „12:30 PM“ kann nicht in Typ Integer ausgewertet werden. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: Der Wert „12:30 PM“ kann nicht in Typ BigInteger ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: Der Wert „12:30 PM“ kann nicht in Typ Decimal ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Duration', 'E: Der Wert „12:30 PM“ kann nicht in Typ Duration ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: Der Wert „12:30 PM“ kann nicht in Typ Boolean ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option', 'E: Der Wert „12:30 PM“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Enum', 'E: Der Wert „12:30 PM“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Date', 'E: Das Format Date „12:30 PM“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „12:30 PM“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „12:30 PM“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Der Wert „12:30 PM“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ fv E: Der Wert „12:30 PM“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ vv E: Der Wert „12:30 PM“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ dv E: Der Wert „12:30 PM“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: Typ NavInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: Typ NavBigInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('Decimal', 'E: Typ NavDecimal ist unbekannt. | NotSupportedType');
        Observer.Expect('Duration', 'E: Typ NavDuration ist unbekannt. | NotSupportedType');
        Observer.Expect('Boolean', 'E: Typ NavBoolean ist unbekannt. | NotSupportedType');
        Observer.Expect('Option', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Enum', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 12:30 PM');
        Observer.Expect('Text', 'ok: 12:30 PM');
        Observer.Verify();
    end;

    [Test]
    procedure German_TxtWorkDate()
    // CLAIM: the text 'W' given to a field of every type under GlobalLanguage 1031: it converts for Code, Text. It raises for
    //   Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := 'W';
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: Der Wert „W“ kann nicht in Typ Integer ausgewertet werden. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: Der Wert „W“ kann nicht in Typ BigInteger ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: Der Wert „W“ kann nicht in Typ Decimal ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Duration', 'E: Der Wert „W“ kann nicht in Typ Duration ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: Der Wert „W“ kann nicht in Typ Boolean ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option', 'E: Der Wert „W“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Enum', 'E: Der Wert „W“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Date', 'E: Das Format Date „W“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „W“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „W“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Der Wert „W“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ fv E: Der Wert „W“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ vv E: Der Wert „W“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ dv E: Der Wert „W“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: Typ NavInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: Typ NavBigInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('Decimal', 'E: Typ NavDecimal ist unbekannt. | NotSupportedType');
        Observer.Expect('Duration', 'E: Typ NavDuration ist unbekannt. | NotSupportedType');
        Observer.Expect('Boolean', 'E: Typ NavBoolean ist unbekannt. | NotSupportedType');
        Observer.Expect('Option', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Enum', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: W');
        Observer.Expect('Text', 'ok: W');
        Observer.Verify();
    end;

    [Test]
    procedure German_TxtArbeitsdatum()
    // CLAIM: the text 'A' given to a field of every type under GlobalLanguage 1031: it converts for Code, Text. It raises for
    //   Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := 'A';
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: Der Wert „A“ kann nicht in Typ Integer ausgewertet werden. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: Der Wert „A“ kann nicht in Typ BigInteger ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: Der Wert „A“ kann nicht in Typ Decimal ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Duration', 'E: Der Wert „A“ kann nicht in Typ Duration ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: Der Wert „A“ kann nicht in Typ Boolean ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option', 'E: Der Wert „A“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Enum', 'E: Der Wert „A“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Date', 'E: Das Format Date „A“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „A“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „A“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Der Wert „A“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ fv E: Der Wert „A“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ vv E: Der Wert „A“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ dv E: Der Wert „A“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: Typ NavInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: Typ NavBigInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('Decimal', 'E: Typ NavDecimal ist unbekannt. | NotSupportedType');
        Observer.Expect('Duration', 'E: Typ NavDuration ist unbekannt. | NotSupportedType');
        Observer.Expect('Boolean', 'E: Typ NavBoolean ist unbekannt. | NotSupportedType');
        Observer.Expect('Option', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Enum', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: A');
        Observer.Expect('Text', 'ok: A');
        Observer.Verify();
    end;

    [Test]
    procedure German_TxtOverInt()
    // CLAIM: the text '2147483648' given to a field of every type under GlobalLanguage 1031: it converts for BigInteger, Decimal,
    //   Duration, Code, Text. It raises for Integer, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '2147483648';
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Txt', X));
        Observer.Expect('Integer', 'E: Value was either too large or too small for an Int32. | AL:Overflow');
        Observer.Expect('BigInteger', 'ok: 2147483648');
        Observer.Expect('Decimal', 'ok: 2,147,483,648 / ok: 2147483648');
        Observer.Expect('Duration', 'ok: 24 Tage 20 Stunden 31 Minuten 23 Sekunden 648 Millisekunden / ok: P24DT20H31M23.648S');
        Observer.Expect('Boolean', 'E: Value was either too large or too small for an Int32. | AL:Overflow');
        Observer.Expect('Option', 'E: Value was either too large or too small for an Int32. | AL:Overflow');
        Observer.Expect('Enum', 'E: Value was either too large or too small for an Int32. | AL:Overflow');
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Date', 'E: Das Format Date „2147483648“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „2147483648“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „2147483648“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Der Wert „2147483648“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ fv E: Der Wert „2147483648“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ vv E: Der Wert „2147483648“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ dv E: Der Wert „2147483648“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 2147483648');
        Observer.Expect('Text', 'ok: 2147483648');
        Observer.Verify();
    end;

    [Test]
    procedure German_TxtGuid()
    // CLAIM: the text '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}' given to a field of every type under GlobalLanguage 1031: it
    //   converts for Text. It raises for Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime,
    //   Code. It converts in some calls and raises in others for Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: Text;
    begin
        Initialize();
        X := '{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}';
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Txt', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Txt', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Txt', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Txt', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Txt', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Txt', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Txt', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Txt', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Txt', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Txt', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Txt', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Txt', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Txt', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: Der Wert „{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}“ kann nicht in Typ Integer ausgewertet werden. | Evaluate:Format');
        Observer.Expect('BigInteger', 'E: Der Wert „{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}“ kann nicht in Typ BigInteger ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Decimal', 'E: Der Wert „{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}“ kann nicht in Typ Decimal ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Duration', 'E: Der Wert „{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}“ kann nicht in Typ Duration ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Boolean', 'E: Der Wert „{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}“ kann nicht in Typ Boolean ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Option', 'E: Der Wert „{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Enum', 'E: Der Wert „{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Format');
        Observer.Expect('Date', 'E: Das Format Date „{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ~ rv E: Der Wert „{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ fv E: Der Wert „{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ vv E: Der Wert „{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ dv E: Der Wert „{1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: Typ NavInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('BigInteger', 'E: Typ NavBigInteger ist unbekannt. | NotSupportedType');
        Observer.Expect('Decimal', 'E: Typ NavDecimal ist unbekannt. | NotSupportedType');
        Observer.Expect('Duration', 'E: Typ NavDuration ist unbekannt. | NotSupportedType');
        Observer.Expect('Boolean', 'E: Typ NavBoolean ist unbekannt. | NotSupportedType');
        Observer.Expect('Option', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Enum', 'E: Typ NavOption ist unbekannt. | NotSupportedType');
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavText in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'E: The length of the string is 38, but it must be less than or equal to 20 characters. Value: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9} | StringLengthExceeded');
        Observer.Expect('Text', 'ok: {1F2E3D4C-5B6A-4978-8695-A4B3C2D1E0F9}');
        Observer.Verify();
    end;

    [Test]
    procedure German_DfmOneDay()
    // CLAIM: the DateFormula <1D> given to a field of every type under GlobalLanguage 1031: it converts for Code, Text. It raises
    //   for Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid. The calls differ for Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: DateFormula;
    begin
        Initialize();
        Evaluate(X, '<1D>');
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Dfm', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Dfm', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Dfm', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Dfm', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Dfm', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Dfm', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Dfm', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Dfm', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Dfm', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Dfm', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Dfm', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Dfm', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Dfm', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: Der Wert „1T“ kann nicht in Typ Integer ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('BigInteger', 'E: Der Wert „1T“ kann nicht in Typ BigInteger ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Decimal', 'E: Der Wert „1T“ kann nicht in Typ Decimal ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Duration', 'E: Der Wert „1T“ kann nicht in Typ Duration ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Boolean', 'E: Der Wert „1T“ kann nicht in Typ Boolean ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Option', 'E: Der Wert „1T“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Enum', 'E: Der Wert „1T“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Date', 'E: Das Format Date „1T“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „1T“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „1T“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Der Wert „1T“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ fv E: Der Wert „1T“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ vv E: Der Wert „1T“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument ~ dv E: Der Wert „1T“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavDateFormula in System.Int32 ist nicht möglich. | Conversion');
        Observer.Expect('BigInteger', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavDateFormula in System.Int32 ist nicht möglich. | Conversion');
        Observer.Expect('Decimal', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavDateFormula in System.Int32 ist nicht möglich. | Conversion');
        Observer.Expect('Duration', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavDateFormula in System.Int32 ist nicht möglich. | Conversion');
        Observer.Expect('Boolean', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavDateFormula in System.Int32 ist nicht möglich. | Conversion');
        Observer.Expect('Option', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavDateFormula in System.Int32 ist nicht möglich. | Conversion');
        Observer.Expect('Enum', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavDateFormula in System.Int32 ist nicht möglich. | Conversion');
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavDateFormula in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavDateFormula in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavDateFormula in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültiges Format der GUID-Zeichenfolge. Das richtige Format der GUID-Zeichenfolge ist: CDEF7890-ABCD-0123-1234-567890ABCDEF, wobei 0-9 und A-F Ziffern in hexadezimaler Schreibweise darstellen. | InvalidGuidFormat ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: 1T');
        Observer.Expect('Text', 'ok: 1T');
        Observer.Verify();
    end;

    [Test]
    procedure German_RidRow()
    // CLAIM: the RecordId of a row of ALT Universal given to a field of every type under GlobalLanguage 1031: it converts for
    //   Code, Text. It raises for Integer, BigInteger, Decimal, Duration, Boolean, Option, Enum, Date, Time, DateTime, Guid.
    var
        Observer: Codeunit "Probe Observer";
        X: RecordId;
    begin
        Initialize();
        X := Cells.RowId();
        Observer.Observe('Integer', Cells.GermanCell('Integer', 'Rid', X));
        Observer.Observe('BigInteger', Cells.GermanCell('BigInteger', 'Rid', X));
        Observer.Observe('Decimal', Cells.GermanCell('Decimal', 'Rid', X));
        Observer.Observe('Duration', Cells.GermanCell('Duration', 'Rid', X));
        Observer.Observe('Boolean', Cells.GermanCell('Boolean', 'Rid', X));
        Observer.Observe('Option', Cells.GermanCell('Option', 'Rid', X));
        Observer.Observe('Enum', Cells.GermanCell('Enum', 'Rid', X));
        Observer.Observe('Date', Cells.GermanCell('Date', 'Rid', X));
        Observer.Observe('Time', Cells.GermanCell('Time', 'Rid', X));
        Observer.Observe('DateTime', Cells.GermanCell('DateTime', 'Rid', X));
        Observer.Observe('Guid', Cells.GermanCell('Guid', 'Rid', X));
        Observer.Observe('Code', Cells.GermanCell('Code', 'Rid', X));
        Observer.Observe('Text', Cells.GermanCell('Text', 'Rid', X));
#if BC28PLUS // BC 27.5 raises other error texts
        Observer.Expect('Integer', 'E: Der Wert „ALT Universal: 7“ kann nicht in Typ Integer ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('BigInteger', 'E: Der Wert „ALT Universal: 7“ kann nicht in Typ BigInteger ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Decimal', 'E: Der Wert „ALT Universal: 7“ kann nicht in Typ Decimal ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Duration', 'E: Der Wert „ALT Universal: 7“ kann nicht in Typ Duration ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Boolean', 'E: Der Wert „ALT Universal: 7“ kann nicht in Typ Boolean ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Option', 'E: Der Wert „ALT Universal: 7“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Enum', 'E: Der Wert „ALT Universal: 7“ kann nicht in Typ Option ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Date', 'E: Das Format Date „ALT Universal: 7“ stimmt nicht mit den Datumseinstellungen Ihres Geräts überein.\\Stellen Sie sicher, dass Tag, Monat und Jahr die richtige Reihenfolge aufweisen und das richtige Trennzeichen verwendet wird (z. b. - oder /). Alternativ können Sie das Format „jjjj-mm-tt“ verwenden. | Evaluate:Conversion');
        Observer.Expect('Time', 'E: Der Wert „ALT Universal: 7“ kann nicht in Typ Time ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('DateTime', 'E: Der Wert „ALT Universal: 7“ kann nicht in Typ DateTime ausgewertet werden. | Evaluate:Conversion');
        Observer.Expect('Guid', 'E: Der Wert „ALT Universal: 7“ kann nicht in Typ GUID ausgewertet werden. | Evaluate:Argument');
#else
        Observer.Expect('Integer', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavRecordId in System.Int32 ist nicht möglich. | Conversion');
        Observer.Expect('BigInteger', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavRecordId in System.Int32 ist nicht möglich. | Conversion');
        Observer.Expect('Decimal', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavRecordId in System.Int32 ist nicht möglich. | Conversion');
        Observer.Expect('Duration', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavRecordId in System.Int32 ist nicht möglich. | Conversion');
        Observer.Expect('Boolean', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavRecordId in System.Int32 ist nicht möglich. | Conversion');
        Observer.Expect('Option', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavRecordId in System.Int32 ist nicht möglich. | Conversion');
        Observer.Expect('Enum', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavRecordId in System.Int32 ist nicht möglich. | Conversion');
        Observer.Expect('Date', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavRecordId in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Time', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavRecordId in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('DateTime', 'E: Die Konvertierung von Microsoft.Dynamics.Nav.Runtime.NavRecordId in System.DateTime ist nicht möglich. | Conversion');
        Observer.Expect('Guid', 'E: Ungültige Konvertierung. Quelle: NavRecordId, Ziel: NavGuid. | Argument ~ rv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ fv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ vv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument ~ dv E: Ungültige Konvertierung. Quelle: NavVariant, Ziel: NavGuid. | Argument');
#endif
        Observer.Expect('Code', 'ok: ALT UNIVERSAL: 7');
        Observer.Expect('Text', 'ok: ALT Universal: 7');
        Observer.Verify();
    end;
}
