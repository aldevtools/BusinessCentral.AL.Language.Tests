// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-get-started-call-dotnet-from-al
// Scope: in-scope, but ONLY for a Target = OnPrem app (DotNet), AL compiler 18.0 or newer (see TestDotNetValueKindsContracts.al)
// Fixtures used: Probe Observer (69160), from the AL Language Coverage Tests app; own dotnet aliases LtDa*, own table 99041; codeunit 99040
// Probe: the DateTimeKind that a DateTime has when it is passed as an ARGUMENT to another .NET call (aldevtools/BusinessCentral.AL.Runner#9398).
// Neighbor of DotNetDateTimeKind.al (99362), which reads the kind only through members of the DotNet DateTime itself.
// Origins (one test each; the fixed moment is 2023-01-15T12:00:00Z): an AL DateTime parameter, an AL local variable, a record
//   field read back with Get, CreateDateTime, CurrentDateTime, a Variant holding an AL DateTime; a DotNet DateTime from an AL DateTime,
//   from Now, UtcNow, the constructor with no kind / Local / Utc, Parse with Z and Parse without a suffix. The AL value is passed
//   directly as the argument (no DotNet variable in between).
// Readers: XmlConvert.ToString(Dt, RoundtripKind) and (Dt, Local), String.Format('{0:o}', Dt), DateTimeOffset(Dt).ToString('o'),
//   TimeZoneInfo.ConvertTimeToUtc(Dt) and ConvertTimeToUtc(Dt, TimeZoneInfo.Utc) (result 'o' and Kind, or the error), and
//   ArrayList.Add(Dt) with the item's GetType().FullName and its 'o' and Kind read back into a DotNet DateTime.
//   The clock origins (CurrentDateTime, Now, UtcNow) are observed without digits (only separators and the suffix stay).
// Measured locally on BC on Linux 27.5, 28.5 and 29.0 (the CI leg setup); all three gave the same values. Host time zone UTC.
//   - Every AL origin (parameter, local, field, CreateDateTime, CurrentDateTime, Variant) reaches .NET as a System.DateTime of kind
//     Utc: RoundtripKind writes Z, '{0:o}' writes .0000000Z, ArrayList holds System.DateTime with kind Utc, ConvertTimeToUtc with
//     TimeZoneInfo.Utc succeeds. The same for a DotNet DateTime made from an AL DateTime.
//   - Now, the Local constructor and Parse with Z are kind Local: +00:00 suffix, and ConvertTimeToUtc(Dt, TimeZoneInfo.Utc) fails with
//     "A call to System.TimeZoneInfo.ConvertTimeToUtc failed with this message: The conversion could not be completed because the
//     supplied DateTime did not have the Kind property set correctly. ..." code DotNetInvoke:Argument.
//   - The constructor without kind and Parse without suffix are kind Unspecified: no suffix in RoundtripKind and 'o'; ConvertTimeToUtc
//     treats them as local (UTC here) and returns kind Utc.
//   - XmlConvert Local mode and DateTimeOffset always write +00:00 (host zone UTC).
// BC versions: 27, 28, 29

dotnet
{
    assembly("mscorlib")
    {
        type("System.DateTime"; LtDaDateTime) { }
        type("System.DateTimeKind"; LtDaKind) { }
        type("System.DateTimeOffset"; LtDaOffset) { }
        type("System.TimeZoneInfo"; LtDaZone) { }
        type("System.String"; LtDaString) { }
        type("System.Collections.ArrayList"; LtDaList) { }
        type("System.Object"; LtDaObject) { }
    }
    assembly("System.Xml")
    {
        type("System.Xml.XmlConvert"; LtDaXmlConvert) { }
        type("System.Xml.XmlDateTimeSerializationMode"; LtDaXmlMode) { }
    }
}

table 99041 "LT DotNet DtArg Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; At; DateTime) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 99040 "LT DotNet DtArgKind"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Utc(Moment: Text): DateTime
    var
        Dt: DateTime;
    begin
        Evaluate(Dt, Moment, 9);
        exit(Dt);
    end;

    local procedure Describe(Dn: DotNet LtDaDateTime): Text
    begin
        exit(Dn.ToString('o') + ' kind=' + Dn.Kind.ToString());
    end;

    // For the origins that read the clock: the text without its digits (so only the separators and the suffix Z / +00:00 / none stay).
    local procedure Mask(S: Text): Text
    begin
        S := DelChr(S, '=', '0123456789');
        exit(S.Replace('::.', '::'));
    end;

    local procedure SeedRow()
    var
        Row: Record "LT DotNet DtArg Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.At := Utc('2023-01-15T12:00:00Z');
        Row.Insert();
    end;

    [TryFunction]
    local procedure ArgAlParam(Dt: DateTime; Reader: Text; var R: Text)
    var
        X: DotNet LtDaDateTime;
        Off: DotNet LtDaOffset;
        Zone: DotNet LtDaZone;
        Str: DotNet LtDaString;
        List: DotNet LtDaList;
        Obj: DotNet LtDaObject;
        XmlConvert: DotNet LtDaXmlConvert;
        Mode: DotNet LtDaXmlMode;
    begin
        case Reader of
            'xml-roundtrip':
                R := XmlConvert.ToString(Dt, Mode.RoundtripKind);
            'xml-local':
                R := XmlConvert.ToString(Dt, Mode.Local);
            'format-o':
                R := Str.Format('{0:o}', Dt);
            'offset-o':
                begin
                    Off := Off.DateTimeOffset(Dt);
                    R := Off.ToString('o');
                end;
            'toutc':
                begin
                    X := Zone.ConvertTimeToUtc(Dt);
                    R := Describe(X);
                end;
            'toutc-utczone':
                begin
                    X := Zone.ConvertTimeToUtc(Dt, Zone.Utc);
                    R := Describe(X);
                end;
            'list':
                begin
                    List := List.ArrayList();
                    List.Add(Dt);
                    Obj := List.Item(0);
                    R := Obj.GetType().FullName();
                    X := Obj;
                    R += ' ' + Describe(X);
                end;
        end;
    end;

    [TryFunction]
    local procedure ArgAlLocal(Reader: Text; var R: Text)
    var
        Al: DateTime;
        X: DotNet LtDaDateTime;
        Off: DotNet LtDaOffset;
        Zone: DotNet LtDaZone;
        Str: DotNet LtDaString;
        List: DotNet LtDaList;
        Obj: DotNet LtDaObject;
        XmlConvert: DotNet LtDaXmlConvert;
        Mode: DotNet LtDaXmlMode;
    begin
        Al := Utc('2023-01-15T12:00:00Z');
        case Reader of
            'xml-roundtrip':
                R := XmlConvert.ToString(Al, Mode.RoundtripKind);
            'xml-local':
                R := XmlConvert.ToString(Al, Mode.Local);
            'format-o':
                R := Str.Format('{0:o}', Al);
            'offset-o':
                begin
                    Off := Off.DateTimeOffset(Al);
                    R := Off.ToString('o');
                end;
            'toutc':
                begin
                    X := Zone.ConvertTimeToUtc(Al);
                    R := Describe(X);
                end;
            'toutc-utczone':
                begin
                    X := Zone.ConvertTimeToUtc(Al, Zone.Utc);
                    R := Describe(X);
                end;
            'list':
                begin
                    List := List.ArrayList();
                    List.Add(Al);
                    Obj := List.Item(0);
                    R := Obj.GetType().FullName();
                    X := Obj;
                    R += ' ' + Describe(X);
                end;
        end;
    end;

    [TryFunction]
    local procedure ArgRecordField(Reader: Text; var R: Text)
    var
        Row: Record "LT DotNet DtArg Row";
        X: DotNet LtDaDateTime;
        Off: DotNet LtDaOffset;
        Zone: DotNet LtDaZone;
        Str: DotNet LtDaString;
        List: DotNet LtDaList;
        Obj: DotNet LtDaObject;
        XmlConvert: DotNet LtDaXmlConvert;
        Mode: DotNet LtDaXmlMode;
    begin
        Row.Get(1);
        case Reader of
            'xml-roundtrip':
                R := XmlConvert.ToString(Row.At, Mode.RoundtripKind);
            'xml-local':
                R := XmlConvert.ToString(Row.At, Mode.Local);
            'format-o':
                R := Str.Format('{0:o}', Row.At);
            'offset-o':
                begin
                    Off := Off.DateTimeOffset(Row.At);
                    R := Off.ToString('o');
                end;
            'toutc':
                begin
                    X := Zone.ConvertTimeToUtc(Row.At);
                    R := Describe(X);
                end;
            'toutc-utczone':
                begin
                    X := Zone.ConvertTimeToUtc(Row.At, Zone.Utc);
                    R := Describe(X);
                end;
            'list':
                begin
                    List := List.ArrayList();
                    List.Add(Row.At);
                    Obj := List.Item(0);
                    R := Obj.GetType().FullName();
                    X := Obj;
                    R += ' ' + Describe(X);
                end;
        end;
    end;

    [TryFunction]
    local procedure ArgCreateDateTime(Reader: Text; var R: Text)
    var
        X: DotNet LtDaDateTime;
        Off: DotNet LtDaOffset;
        Zone: DotNet LtDaZone;
        Str: DotNet LtDaString;
        List: DotNet LtDaList;
        Obj: DotNet LtDaObject;
        XmlConvert: DotNet LtDaXmlConvert;
        Mode: DotNet LtDaXmlMode;
    begin
        case Reader of
            'xml-roundtrip':
                R := XmlConvert.ToString(CreateDateTime(DMY2Date(15, 1, 2023), 120000T), Mode.RoundtripKind);
            'xml-local':
                R := XmlConvert.ToString(CreateDateTime(DMY2Date(15, 1, 2023), 120000T), Mode.Local);
            'format-o':
                R := Str.Format('{0:o}', CreateDateTime(DMY2Date(15, 1, 2023), 120000T));
            'offset-o':
                begin
                    Off := Off.DateTimeOffset(CreateDateTime(DMY2Date(15, 1, 2023), 120000T));
                    R := Off.ToString('o');
                end;
            'toutc':
                begin
                    X := Zone.ConvertTimeToUtc(CreateDateTime(DMY2Date(15, 1, 2023), 120000T));
                    R := Describe(X);
                end;
            'toutc-utczone':
                begin
                    X := Zone.ConvertTimeToUtc(CreateDateTime(DMY2Date(15, 1, 2023), 120000T), Zone.Utc);
                    R := Describe(X);
                end;
            'list':
                begin
                    List := List.ArrayList();
                    List.Add(CreateDateTime(DMY2Date(15, 1, 2023), 120000T));
                    Obj := List.Item(0);
                    R := Obj.GetType().FullName();
                    X := Obj;
                    R += ' ' + Describe(X);
                end;
        end;
    end;

    [TryFunction]
    local procedure ArgCurrentDateTime(Reader: Text; var R: Text)
    var
        X: DotNet LtDaDateTime;
        Off: DotNet LtDaOffset;
        Zone: DotNet LtDaZone;
        Str: DotNet LtDaString;
        List: DotNet LtDaList;
        Obj: DotNet LtDaObject;
        XmlConvert: DotNet LtDaXmlConvert;
        Mode: DotNet LtDaXmlMode;
    begin
        case Reader of
            'xml-roundtrip':
                R := XmlConvert.ToString(CurrentDateTime(), Mode.RoundtripKind);
            'xml-local':
                R := XmlConvert.ToString(CurrentDateTime(), Mode.Local);
            'format-o':
                R := Str.Format('{0:o}', CurrentDateTime());
            'offset-o':
                begin
                    Off := Off.DateTimeOffset(CurrentDateTime());
                    R := Off.ToString('o');
                end;
            'toutc':
                begin
                    X := Zone.ConvertTimeToUtc(CurrentDateTime());
                    R := Describe(X);
                end;
            'toutc-utczone':
                begin
                    X := Zone.ConvertTimeToUtc(CurrentDateTime(), Zone.Utc);
                    R := Describe(X);
                end;
            'list':
                begin
                    List := List.ArrayList();
                    List.Add(CurrentDateTime());
                    Obj := List.Item(0);
                    R := Obj.GetType().FullName();
                    X := Obj;
                    R += ' ' + Describe(X);
                end;
        end;
    end;

    [TryFunction]
    local procedure ArgVariant(Reader: Text; var R: Text)
    var
        V: Variant;
        X: DotNet LtDaDateTime;
        Off: DotNet LtDaOffset;
        Zone: DotNet LtDaZone;
        Str: DotNet LtDaString;
        List: DotNet LtDaList;
        Obj: DotNet LtDaObject;
        XmlConvert: DotNet LtDaXmlConvert;
        Mode: DotNet LtDaXmlMode;
    begin
        V := Utc('2023-01-15T12:00:00Z');
        case Reader of
            'xml-roundtrip':
                R := XmlConvert.ToString(V, Mode.RoundtripKind);
            'xml-local':
                R := XmlConvert.ToString(V, Mode.Local);
            'format-o':
                R := Str.Format('{0:o}', V);
            'offset-o':
                begin
                    Off := Off.DateTimeOffset(V);
                    R := Off.ToString('o');
                end;
            'toutc':
                begin
                    X := Zone.ConvertTimeToUtc(V);
                    R := Describe(X);
                end;
            'toutc-utczone':
                begin
                    X := Zone.ConvertTimeToUtc(V, Zone.Utc);
                    R := Describe(X);
                end;
            'list':
                begin
                    List := List.ArrayList();
                    List.Add(V);
                    Obj := List.Item(0);
                    R := Obj.GetType().FullName();
                    X := Obj;
                    R += ' ' + Describe(X);
                end;
        end;
    end;

    [TryFunction]
    local procedure ArgDnFromAl(Reader: Text; var R: Text)
    var
        Dn: DotNet LtDaDateTime;
        X: DotNet LtDaDateTime;
        Off: DotNet LtDaOffset;
        Zone: DotNet LtDaZone;
        Str: DotNet LtDaString;
        List: DotNet LtDaList;
        Obj: DotNet LtDaObject;
        XmlConvert: DotNet LtDaXmlConvert;
        Mode: DotNet LtDaXmlMode;
    begin
        Dn := Utc('2023-01-15T12:00:00Z');
        case Reader of
            'xml-roundtrip':
                R := XmlConvert.ToString(Dn, Mode.RoundtripKind);
            'xml-local':
                R := XmlConvert.ToString(Dn, Mode.Local);
            'format-o':
                R := Str.Format('{0:o}', Dn);
            'offset-o':
                begin
                    Off := Off.DateTimeOffset(Dn);
                    R := Off.ToString('o');
                end;
            'toutc':
                begin
                    X := Zone.ConvertTimeToUtc(Dn);
                    R := Describe(X);
                end;
            'toutc-utczone':
                begin
                    X := Zone.ConvertTimeToUtc(Dn, Zone.Utc);
                    R := Describe(X);
                end;
            'list':
                begin
                    List := List.ArrayList();
                    List.Add(Dn);
                    Obj := List.Item(0);
                    R := Obj.GetType().FullName();
                    X := Obj;
                    R += ' ' + Describe(X);
                end;
        end;
    end;

    [TryFunction]
    local procedure ArgDnNow(Reader: Text; var R: Text)
    var
        Dn: DotNet LtDaDateTime;
        X: DotNet LtDaDateTime;
        Off: DotNet LtDaOffset;
        Zone: DotNet LtDaZone;
        Str: DotNet LtDaString;
        List: DotNet LtDaList;
        Obj: DotNet LtDaObject;
        XmlConvert: DotNet LtDaXmlConvert;
        Mode: DotNet LtDaXmlMode;
    begin
        Dn := Dn.Now;
        case Reader of
            'xml-roundtrip':
                R := XmlConvert.ToString(Dn, Mode.RoundtripKind);
            'xml-local':
                R := XmlConvert.ToString(Dn, Mode.Local);
            'format-o':
                R := Str.Format('{0:o}', Dn);
            'offset-o':
                begin
                    Off := Off.DateTimeOffset(Dn);
                    R := Off.ToString('o');
                end;
            'toutc':
                begin
                    X := Zone.ConvertTimeToUtc(Dn);
                    R := Describe(X);
                end;
            'toutc-utczone':
                begin
                    X := Zone.ConvertTimeToUtc(Dn, Zone.Utc);
                    R := Describe(X);
                end;
            'list':
                begin
                    List := List.ArrayList();
                    List.Add(Dn);
                    Obj := List.Item(0);
                    R := Obj.GetType().FullName();
                    X := Obj;
                    R += ' ' + Describe(X);
                end;
        end;
    end;

    [TryFunction]
    local procedure ArgDnUtcNow(Reader: Text; var R: Text)
    var
        Dn: DotNet LtDaDateTime;
        X: DotNet LtDaDateTime;
        Off: DotNet LtDaOffset;
        Zone: DotNet LtDaZone;
        Str: DotNet LtDaString;
        List: DotNet LtDaList;
        Obj: DotNet LtDaObject;
        XmlConvert: DotNet LtDaXmlConvert;
        Mode: DotNet LtDaXmlMode;
    begin
        Dn := Dn.UtcNow;
        case Reader of
            'xml-roundtrip':
                R := XmlConvert.ToString(Dn, Mode.RoundtripKind);
            'xml-local':
                R := XmlConvert.ToString(Dn, Mode.Local);
            'format-o':
                R := Str.Format('{0:o}', Dn);
            'offset-o':
                begin
                    Off := Off.DateTimeOffset(Dn);
                    R := Off.ToString('o');
                end;
            'toutc':
                begin
                    X := Zone.ConvertTimeToUtc(Dn);
                    R := Describe(X);
                end;
            'toutc-utczone':
                begin
                    X := Zone.ConvertTimeToUtc(Dn, Zone.Utc);
                    R := Describe(X);
                end;
            'list':
                begin
                    List := List.ArrayList();
                    List.Add(Dn);
                    Obj := List.Item(0);
                    R := Obj.GetType().FullName();
                    X := Obj;
                    R += ' ' + Describe(X);
                end;
        end;
    end;

    [TryFunction]
    local procedure ArgDnCtorUnspecified(Reader: Text; var R: Text)
    var
        Dn: DotNet LtDaDateTime;
        X: DotNet LtDaDateTime;
        Off: DotNet LtDaOffset;
        Zone: DotNet LtDaZone;
        Str: DotNet LtDaString;
        List: DotNet LtDaList;
        Obj: DotNet LtDaObject;
        XmlConvert: DotNet LtDaXmlConvert;
        Mode: DotNet LtDaXmlMode;
    begin
        Dn := Dn.DateTime(2023, 1, 15, 12, 0, 0);
        case Reader of
            'xml-roundtrip':
                R := XmlConvert.ToString(Dn, Mode.RoundtripKind);
            'xml-local':
                R := XmlConvert.ToString(Dn, Mode.Local);
            'format-o':
                R := Str.Format('{0:o}', Dn);
            'offset-o':
                begin
                    Off := Off.DateTimeOffset(Dn);
                    R := Off.ToString('o');
                end;
            'toutc':
                begin
                    X := Zone.ConvertTimeToUtc(Dn);
                    R := Describe(X);
                end;
            'toutc-utczone':
                begin
                    X := Zone.ConvertTimeToUtc(Dn, Zone.Utc);
                    R := Describe(X);
                end;
            'list':
                begin
                    List := List.ArrayList();
                    List.Add(Dn);
                    Obj := List.Item(0);
                    R := Obj.GetType().FullName();
                    X := Obj;
                    R += ' ' + Describe(X);
                end;
        end;
    end;

    [TryFunction]
    local procedure ArgDnCtorLocal(Reader: Text; var R: Text)
    var
        Dn: DotNet LtDaDateTime;
        Kind: DotNet LtDaKind;
        X: DotNet LtDaDateTime;
        Off: DotNet LtDaOffset;
        Zone: DotNet LtDaZone;
        Str: DotNet LtDaString;
        List: DotNet LtDaList;
        Obj: DotNet LtDaObject;
        XmlConvert: DotNet LtDaXmlConvert;
        Mode: DotNet LtDaXmlMode;
    begin
        Kind := Kind.Local;
        Dn := Dn.DateTime(2023, 1, 15, 12, 0, 0, Kind);
        case Reader of
            'xml-roundtrip':
                R := XmlConvert.ToString(Dn, Mode.RoundtripKind);
            'xml-local':
                R := XmlConvert.ToString(Dn, Mode.Local);
            'format-o':
                R := Str.Format('{0:o}', Dn);
            'offset-o':
                begin
                    Off := Off.DateTimeOffset(Dn);
                    R := Off.ToString('o');
                end;
            'toutc':
                begin
                    X := Zone.ConvertTimeToUtc(Dn);
                    R := Describe(X);
                end;
            'toutc-utczone':
                begin
                    X := Zone.ConvertTimeToUtc(Dn, Zone.Utc);
                    R := Describe(X);
                end;
            'list':
                begin
                    List := List.ArrayList();
                    List.Add(Dn);
                    Obj := List.Item(0);
                    R := Obj.GetType().FullName();
                    X := Obj;
                    R += ' ' + Describe(X);
                end;
        end;
    end;

    [TryFunction]
    local procedure ArgDnCtorUtc(Reader: Text; var R: Text)
    var
        Dn: DotNet LtDaDateTime;
        Kind: DotNet LtDaKind;
        X: DotNet LtDaDateTime;
        Off: DotNet LtDaOffset;
        Zone: DotNet LtDaZone;
        Str: DotNet LtDaString;
        List: DotNet LtDaList;
        Obj: DotNet LtDaObject;
        XmlConvert: DotNet LtDaXmlConvert;
        Mode: DotNet LtDaXmlMode;
    begin
        Kind := Kind.Utc;
        Dn := Dn.DateTime(2023, 1, 15, 12, 0, 0, Kind);
        case Reader of
            'xml-roundtrip':
                R := XmlConvert.ToString(Dn, Mode.RoundtripKind);
            'xml-local':
                R := XmlConvert.ToString(Dn, Mode.Local);
            'format-o':
                R := Str.Format('{0:o}', Dn);
            'offset-o':
                begin
                    Off := Off.DateTimeOffset(Dn);
                    R := Off.ToString('o');
                end;
            'toutc':
                begin
                    X := Zone.ConvertTimeToUtc(Dn);
                    R := Describe(X);
                end;
            'toutc-utczone':
                begin
                    X := Zone.ConvertTimeToUtc(Dn, Zone.Utc);
                    R := Describe(X);
                end;
            'list':
                begin
                    List := List.ArrayList();
                    List.Add(Dn);
                    Obj := List.Item(0);
                    R := Obj.GetType().FullName();
                    X := Obj;
                    R += ' ' + Describe(X);
                end;
        end;
    end;

    [TryFunction]
    local procedure ArgDnParseZ(Reader: Text; var R: Text)
    var
        Dn: DotNet LtDaDateTime;
        X: DotNet LtDaDateTime;
        Off: DotNet LtDaOffset;
        Zone: DotNet LtDaZone;
        Str: DotNet LtDaString;
        List: DotNet LtDaList;
        Obj: DotNet LtDaObject;
        XmlConvert: DotNet LtDaXmlConvert;
        Mode: DotNet LtDaXmlMode;
    begin
        Dn := Dn.Parse('2023-01-15T12:00:00Z');
        case Reader of
            'xml-roundtrip':
                R := XmlConvert.ToString(Dn, Mode.RoundtripKind);
            'xml-local':
                R := XmlConvert.ToString(Dn, Mode.Local);
            'format-o':
                R := Str.Format('{0:o}', Dn);
            'offset-o':
                begin
                    Off := Off.DateTimeOffset(Dn);
                    R := Off.ToString('o');
                end;
            'toutc':
                begin
                    X := Zone.ConvertTimeToUtc(Dn);
                    R := Describe(X);
                end;
            'toutc-utczone':
                begin
                    X := Zone.ConvertTimeToUtc(Dn, Zone.Utc);
                    R := Describe(X);
                end;
            'list':
                begin
                    List := List.ArrayList();
                    List.Add(Dn);
                    Obj := List.Item(0);
                    R := Obj.GetType().FullName();
                    X := Obj;
                    R += ' ' + Describe(X);
                end;
        end;
    end;

    [TryFunction]
    local procedure ArgDnParseNoSuffix(Reader: Text; var R: Text)
    var
        Dn: DotNet LtDaDateTime;
        X: DotNet LtDaDateTime;
        Off: DotNet LtDaOffset;
        Zone: DotNet LtDaZone;
        Str: DotNet LtDaString;
        List: DotNet LtDaList;
        Obj: DotNet LtDaObject;
        XmlConvert: DotNet LtDaXmlConvert;
        Mode: DotNet LtDaXmlMode;
    begin
        Dn := Dn.Parse('2023-01-15T12:00:00');
        case Reader of
            'xml-roundtrip':
                R := XmlConvert.ToString(Dn, Mode.RoundtripKind);
            'xml-local':
                R := XmlConvert.ToString(Dn, Mode.Local);
            'format-o':
                R := Str.Format('{0:o}', Dn);
            'offset-o':
                begin
                    Off := Off.DateTimeOffset(Dn);
                    R := Off.ToString('o');
                end;
            'toutc':
                begin
                    X := Zone.ConvertTimeToUtc(Dn);
                    R := Describe(X);
                end;
            'toutc-utczone':
                begin
                    X := Zone.ConvertTimeToUtc(Dn, Zone.Utc);
                    R := Describe(X);
                end;
            'list':
                begin
                    List := List.ArrayList();
                    List.Add(Dn);
                    Obj := List.Item(0);
                    R := Obj.GetType().FullName();
                    X := Obj;
                    R += ' ' + Describe(X);
                end;
        end;
    end;

    local procedure Call(Origin: Text; Reader: Text; var R: Text): Boolean
    begin
        case Origin of
            'al-param':
                exit(ArgAlParam(Utc('2023-01-15T12:00:00Z'), Reader, R));
            'al-local':
                exit(ArgAlLocal(Reader, R));
            'record-field':
                exit(ArgRecordField(Reader, R));
            'createdatetime':
                exit(ArgCreateDateTime(Reader, R));
            'currentdatetime':
                exit(ArgCurrentDateTime(Reader, R));
            'variant':
                exit(ArgVariant(Reader, R));
            'dn-from-al':
                exit(ArgDnFromAl(Reader, R));
            'dn-now':
                exit(ArgDnNow(Reader, R));
            'dn-utcnow':
                exit(ArgDnUtcNow(Reader, R));
            'dn-ctor-unspecified':
                exit(ArgDnCtorUnspecified(Reader, R));
            'dn-ctor-local':
                exit(ArgDnCtorLocal(Reader, R));
            'dn-ctor-utc':
                exit(ArgDnCtorUtc(Reader, R));
            'dn-parse-z':
                exit(ArgDnParseZ(Reader, R));
            'dn-parse-nosuffix':
                exit(ArgDnParseNoSuffix(Reader, R));
        end;
        Error('unknown origin %1', Origin);
    end;

    local procedure Run(Origin: Text; Reader: Text; Masked: Boolean): Text
    var
        R: Text;
    begin
        ClearLastError();
        if Call(Origin, Reader, R) then begin
            if Masked then
                exit('ok:' + Mask(R));
            exit('ok:' + R);
        end;
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure ObserveOrigin(Origin: Text; Masked: Boolean; var Obs: Codeunit "Probe Observer")
    begin
        Obs.Observe('xml-roundtrip', Run(Origin, 'xml-roundtrip', Masked));
        Obs.Observe('xml-local', Run(Origin, 'xml-local', Masked));
        Obs.Observe('format-o', Run(Origin, 'format-o', Masked));
        Obs.Observe('offset-o', Run(Origin, 'offset-o', Masked));
        Obs.Observe('toutc', Run(Origin, 'toutc', Masked));
        Obs.Observe('toutc-utczone', Run(Origin, 'toutc-utczone', Masked));
        Obs.Observe('list', Run(Origin, 'list', Masked));
    end;

    [Test]
    procedure Arg_AlParam()
    var
        Obs: Codeunit "Probe Observer";
    begin
        ObserveOrigin('al-param', false, Obs);
        Obs.Expect('xml-roundtrip', 'ok:2023-01-15T12:00:00Z');
        Obs.Expect('xml-local', 'ok:2023-01-15T12:00:00+00:00');
        Obs.Expect('format-o', 'ok:2023-01-15T12:00:00.0000000Z');
        Obs.Expect('offset-o', 'ok:2023-01-15T12:00:00.0000000+00:00');
        Obs.Expect('toutc', 'ok:2023-01-15T12:00:00.0000000Z kind=Utc');
        Obs.Expect('toutc-utczone', 'ok:2023-01-15T12:00:00.0000000Z kind=Utc');
        Obs.Expect('list', 'ok:System.DateTime 2023-01-15T12:00:00.0000000Z kind=Utc');
        Obs.Verify();
    end;

    [Test]
    procedure Arg_AlLocal()
    var
        Obs: Codeunit "Probe Observer";
    begin
        ObserveOrigin('al-local', false, Obs);
        Obs.Expect('xml-roundtrip', 'ok:2023-01-15T12:00:00Z');
        Obs.Expect('xml-local', 'ok:2023-01-15T12:00:00+00:00');
        Obs.Expect('format-o', 'ok:2023-01-15T12:00:00.0000000Z');
        Obs.Expect('offset-o', 'ok:2023-01-15T12:00:00.0000000+00:00');
        Obs.Expect('toutc', 'ok:2023-01-15T12:00:00.0000000Z kind=Utc');
        Obs.Expect('toutc-utczone', 'ok:2023-01-15T12:00:00.0000000Z kind=Utc');
        Obs.Expect('list', 'ok:System.DateTime 2023-01-15T12:00:00.0000000Z kind=Utc');
        Obs.Verify();
    end;

    [Test]
    procedure Arg_RecordField()
    var
        Obs: Codeunit "Probe Observer";
    begin
        SeedRow();
        ObserveOrigin('record-field', false, Obs);
        Obs.Expect('xml-roundtrip', 'ok:2023-01-15T12:00:00Z');
        Obs.Expect('xml-local', 'ok:2023-01-15T12:00:00+00:00');
        Obs.Expect('format-o', 'ok:2023-01-15T12:00:00.0000000Z');
        Obs.Expect('offset-o', 'ok:2023-01-15T12:00:00.0000000+00:00');
        Obs.Expect('toutc', 'ok:2023-01-15T12:00:00.0000000Z kind=Utc');
        Obs.Expect('toutc-utczone', 'ok:2023-01-15T12:00:00.0000000Z kind=Utc');
        Obs.Expect('list', 'ok:System.DateTime 2023-01-15T12:00:00.0000000Z kind=Utc');
        Obs.Verify();
    end;

    [Test]
    procedure Arg_Createdatetime()
    var
        Obs: Codeunit "Probe Observer";
    begin
        ObserveOrigin('createdatetime', false, Obs);
        Obs.Expect('xml-roundtrip', 'ok:2023-01-15T12:00:00Z');
        Obs.Expect('xml-local', 'ok:2023-01-15T12:00:00+00:00');
        Obs.Expect('format-o', 'ok:2023-01-15T12:00:00.0000000Z');
        Obs.Expect('offset-o', 'ok:2023-01-15T12:00:00.0000000+00:00');
        Obs.Expect('toutc', 'ok:2023-01-15T12:00:00.0000000Z kind=Utc');
        Obs.Expect('toutc-utczone', 'ok:2023-01-15T12:00:00.0000000Z kind=Utc');
        Obs.Expect('list', 'ok:System.DateTime 2023-01-15T12:00:00.0000000Z kind=Utc');
        Obs.Verify();
    end;

    [Test]
    procedure Arg_Currentdatetime()
    var
        Obs: Codeunit "Probe Observer";
    begin
        ObserveOrigin('currentdatetime', true, Obs);
        Obs.Expect('xml-roundtrip', 'ok:--T::Z');
        Obs.Expect('xml-local', 'ok:--T::+:');
        Obs.Expect('format-o', 'ok:--T::Z');
        Obs.Expect('offset-o', 'ok:--T::+:');
        Obs.Expect('toutc', 'ok:--T::Z kind=Utc');
        Obs.Expect('toutc-utczone', 'ok:--T::Z kind=Utc');
        Obs.Expect('list', 'ok:System.DateTime --T::Z kind=Utc');
        Obs.Verify();
    end;

    [Test]
    procedure Arg_Variant()
    var
        Obs: Codeunit "Probe Observer";
    begin
        ObserveOrigin('variant', false, Obs);
        Obs.Expect('xml-roundtrip', 'ok:2023-01-15T12:00:00Z');
        Obs.Expect('xml-local', 'ok:2023-01-15T12:00:00+00:00');
        Obs.Expect('format-o', 'ok:2023-01-15T12:00:00.0000000Z');
        Obs.Expect('offset-o', 'ok:2023-01-15T12:00:00.0000000+00:00');
        Obs.Expect('toutc', 'ok:2023-01-15T12:00:00.0000000Z kind=Utc');
        Obs.Expect('toutc-utczone', 'ok:2023-01-15T12:00:00.0000000Z kind=Utc');
        Obs.Expect('list', 'ok:System.DateTime 2023-01-15T12:00:00.0000000Z kind=Utc');
        Obs.Verify();
    end;

    [Test]
    procedure Arg_DotnetFromAl()
    var
        Obs: Codeunit "Probe Observer";
    begin
        ObserveOrigin('dn-from-al', false, Obs);
        Obs.Expect('xml-roundtrip', 'ok:2023-01-15T12:00:00Z');
        Obs.Expect('xml-local', 'ok:2023-01-15T12:00:00+00:00');
        Obs.Expect('format-o', 'ok:2023-01-15T12:00:00.0000000Z');
        Obs.Expect('offset-o', 'ok:2023-01-15T12:00:00.0000000+00:00');
        Obs.Expect('toutc', 'ok:2023-01-15T12:00:00.0000000Z kind=Utc');
        Obs.Expect('toutc-utczone', 'ok:2023-01-15T12:00:00.0000000Z kind=Utc');
        Obs.Expect('list', 'ok:System.DateTime 2023-01-15T12:00:00.0000000Z kind=Utc');
        Obs.Verify();
    end;

    [Test]
    procedure Arg_DotnetNow()
    var
        Obs: Codeunit "Probe Observer";
    begin
        ObserveOrigin('dn-now', true, Obs);
        Obs.Expect('xml-roundtrip', 'ok:--T::+:');
        Obs.Expect('xml-local', 'ok:--T::+:');
        Obs.Expect('format-o', 'ok:--T::+:');
        Obs.Expect('offset-o', 'ok:--T::+:');
        Obs.Expect('toutc', 'ok:--T::Z kind=Utc');
        Obs.Expect('toutc-utczone', 'error:A call to System.TimeZoneInfo.ConvertTimeToUtc failed with this message: The conversion could not be completed because the supplied DateTime did not have the Kind property set correctly.  For example, when the Kind property is DateTimeKind.Local, the source time zone must be TimeZoneInfo.Local. (Parameter ''sourceTimeZone'')|DotNetInvoke:Argument');
        Obs.Expect('list', 'ok:System.DateTime --T::+: kind=Local');
        Obs.Verify();
    end;

    [Test]
    procedure Arg_DotnetUtcnow()
    var
        Obs: Codeunit "Probe Observer";
    begin
        ObserveOrigin('dn-utcnow', true, Obs);
        Obs.Expect('xml-roundtrip', 'ok:--T::Z');
        Obs.Expect('xml-local', 'ok:--T::+:');
        Obs.Expect('format-o', 'ok:--T::Z');
        Obs.Expect('offset-o', 'ok:--T::+:');
        Obs.Expect('toutc', 'ok:--T::Z kind=Utc');
        Obs.Expect('toutc-utczone', 'ok:--T::Z kind=Utc');
        Obs.Expect('list', 'ok:System.DateTime --T::Z kind=Utc');
        Obs.Verify();
    end;

    [Test]
    procedure Arg_DotnetCtorUnspecified()
    var
        Obs: Codeunit "Probe Observer";
    begin
        ObserveOrigin('dn-ctor-unspecified', false, Obs);
        Obs.Expect('xml-roundtrip', 'ok:2023-01-15T12:00:00');
        Obs.Expect('xml-local', 'ok:2023-01-15T12:00:00+00:00');
        Obs.Expect('format-o', 'ok:2023-01-15T12:00:00.0000000');
        Obs.Expect('offset-o', 'ok:2023-01-15T12:00:00.0000000+00:00');
        Obs.Expect('toutc', 'ok:2023-01-15T12:00:00.0000000Z kind=Utc');
        Obs.Expect('toutc-utczone', 'ok:2023-01-15T12:00:00.0000000Z kind=Utc');
        Obs.Expect('list', 'ok:System.DateTime 2023-01-15T12:00:00.0000000 kind=Unspecified');
        Obs.Verify();
    end;

    [Test]
    procedure Arg_DotnetCtorLocal()
    var
        Obs: Codeunit "Probe Observer";
    begin
        ObserveOrigin('dn-ctor-local', false, Obs);
        Obs.Expect('xml-roundtrip', 'ok:2023-01-15T12:00:00+00:00');
        Obs.Expect('xml-local', 'ok:2023-01-15T12:00:00+00:00');
        Obs.Expect('format-o', 'ok:2023-01-15T12:00:00.0000000+00:00');
        Obs.Expect('offset-o', 'ok:2023-01-15T12:00:00.0000000+00:00');
        Obs.Expect('toutc', 'ok:2023-01-15T12:00:00.0000000Z kind=Utc');
        Obs.Expect('toutc-utczone', 'error:A call to System.TimeZoneInfo.ConvertTimeToUtc failed with this message: The conversion could not be completed because the supplied DateTime did not have the Kind property set correctly.  For example, when the Kind property is DateTimeKind.Local, the source time zone must be TimeZoneInfo.Local. (Parameter ''sourceTimeZone'')|DotNetInvoke:Argument');
        Obs.Expect('list', 'ok:System.DateTime 2023-01-15T12:00:00.0000000+00:00 kind=Local');
        Obs.Verify();
    end;

    [Test]
    procedure Arg_DotnetCtorUtc()
    var
        Obs: Codeunit "Probe Observer";
    begin
        ObserveOrigin('dn-ctor-utc', false, Obs);
        Obs.Expect('xml-roundtrip', 'ok:2023-01-15T12:00:00Z');
        Obs.Expect('xml-local', 'ok:2023-01-15T12:00:00+00:00');
        Obs.Expect('format-o', 'ok:2023-01-15T12:00:00.0000000Z');
        Obs.Expect('offset-o', 'ok:2023-01-15T12:00:00.0000000+00:00');
        Obs.Expect('toutc', 'ok:2023-01-15T12:00:00.0000000Z kind=Utc');
        Obs.Expect('toutc-utczone', 'ok:2023-01-15T12:00:00.0000000Z kind=Utc');
        Obs.Expect('list', 'ok:System.DateTime 2023-01-15T12:00:00.0000000Z kind=Utc');
        Obs.Verify();
    end;

    [Test]
    procedure Arg_DotnetParseZ()
    var
        Obs: Codeunit "Probe Observer";
    begin
        ObserveOrigin('dn-parse-z', false, Obs);
        Obs.Expect('xml-roundtrip', 'ok:2023-01-15T12:00:00+00:00');
        Obs.Expect('xml-local', 'ok:2023-01-15T12:00:00+00:00');
        Obs.Expect('format-o', 'ok:2023-01-15T12:00:00.0000000+00:00');
        Obs.Expect('offset-o', 'ok:2023-01-15T12:00:00.0000000+00:00');
        Obs.Expect('toutc', 'ok:2023-01-15T12:00:00.0000000Z kind=Utc');
        Obs.Expect('toutc-utczone', 'error:A call to System.TimeZoneInfo.ConvertTimeToUtc failed with this message: The conversion could not be completed because the supplied DateTime did not have the Kind property set correctly.  For example, when the Kind property is DateTimeKind.Local, the source time zone must be TimeZoneInfo.Local. (Parameter ''sourceTimeZone'')|DotNetInvoke:Argument');
        Obs.Expect('list', 'ok:System.DateTime 2023-01-15T12:00:00.0000000+00:00 kind=Local');
        Obs.Verify();
    end;

    [Test]
    procedure Arg_DotnetParseNosuffix()
    var
        Obs: Codeunit "Probe Observer";
    begin
        ObserveOrigin('dn-parse-nosuffix', false, Obs);
        Obs.Expect('xml-roundtrip', 'ok:2023-01-15T12:00:00');
        Obs.Expect('xml-local', 'ok:2023-01-15T12:00:00+00:00');
        Obs.Expect('format-o', 'ok:2023-01-15T12:00:00.0000000');
        Obs.Expect('offset-o', 'ok:2023-01-15T12:00:00.0000000+00:00');
        Obs.Expect('toutc', 'ok:2023-01-15T12:00:00.0000000Z kind=Utc');
        Obs.Expect('toutc-utczone', 'ok:2023-01-15T12:00:00.0000000Z kind=Utc');
        Obs.Expect('list', 'ok:System.DateTime 2023-01-15T12:00:00.0000000 kind=Unspecified');
        Obs.Verify();
    end;
}
