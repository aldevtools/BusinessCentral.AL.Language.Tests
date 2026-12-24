// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-setrange-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-setfilter-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-validate-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Probe Observer (69160)
// local object: the shape of the Option fields, the keys and the OnValidate triggers of the table are what the tests vary, and a
//   Codeunit.Run needs a codeunit of its own.
// Area: a Boolean given to a FieldRef whose field has another type. LTFRCProbe.Codeunit.al (BoolFalse_*, BoolTrue_*) measures a
//   variable through a used TryFunction into BigInteger, Integer, Decimal, Date, Guid and the Option A,B,C, on a field outside any
//   key. This file varies what stood still there.
//   Routes: r FR.SetRange(X), f FR.SetFilter('%1', X), v FR.Value := X, d FR.Validate(X), each with X = false (0) and true (1).
//   - "REC FrBool Fields Tests": Options with 1, 2, 3 and 12 members, a blank first, second or later member, only a blank member,
//     captions, and members named Yes and No; the other field types (Time, DateTime, Duration, Enum); fields of the primary key and of
//     secondary keys (Integer, Date, Guid, Option); the FieldRef of KeyRef.FieldIndex; a temporary RecordRef; filter group 2.
//   - "REC FrBool Frames Tests": the error into a Date and a Guid field in five frames (a lone asserterror, an asserterror over a
//     block or over a call, Codeunit.Run whose result is used, a TryFunction whose result is not used), and what the field, the
//     filters of the record and the OnValidate trigger show after the error, with and without an earlier filter or value.
//   - "REC FrBool Forms Tests": the value written as a literal, in parentheses, as an expression, a global, a record field, a
//     function result, an array element or a var parameter; the receiver as RR.Field(n), a by-value parameter or a global; and
//     FR.Value(X) and FR.Validate := X.
//   Not measured: a Variant that holds the Boolean, two values, another filter text than '%1', Record.SetRange, a language other than
//     en-US, a FlowField or FlowFilter, Code and Text fields (SBTProbe.Codeunit.al has those), a field of a table extension.
//   Findings (BC 27.5 and 28.5): none of these changes the result. A number field gets 0 or 1. An Option or Enum gets the member with that
//     ordinal, also without such a member (the filter then reads 1); a filter on a blank member reads ' '. A Duration gets 0 or 1
//     millisecond. Date, Time, DateTime and Guid raise an error: from BC 28 the one of the text No or Yes, on BC 27.5 a
//     conversion error that names NavBoolean (#if BC28PLUS in the helper). After the error the earlier filter or value is still there,
//     and OnValidate has not run.
//   What the readings rest on: before a write of false the field holds 1 (5 in FieldRef_Boolean_IntegerWithOnValidate), so 0 is the write.
//     The tests of the state after the error (FieldRef_Boolean_AfterTheError_*) use X = false only. That OnValidate has not run rests on
//     the Guid field with the trigger (*_GuidWithOnValidate_*): the plain Date and Guid fields have no trigger, so their marker is
//     always 0.
// BC versions: 27, 28, 29 by CI. Measured on a local BC 28.5.54976.60484 and 27.5.54899.60456 (Linux, W1, en-US session).
enum 63340 "REC FrBool Kind"
{
    Extensible = false;

    value(0; Zero) { }
    value(1; One) { }
    value(2; Two) { }
}

table 63341 "REC FrBool Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Big; BigInteger) { }
        field(3; Int; Integer) { }
        field(4; Dec; Decimal) { }
        field(5; D; Date) { }
        field(6; G; Guid) { }
        field(7; T; Time) { }
        field(8; DT; DateTime) { }
        field(9; Dur; Duration) { }
        field(10; Kind; Enum "REC FrBool Kind") { }
        field(11; Flag; Boolean) { }
        field(12; SecondKey; Integer) { }
        field(13; Marker; Integer) { }
        field(14; GuidLog; Guid)
        {
            trigger OnValidate()
            begin
                Marker += 1;
            end;
        }
        field(15; IntLog; Integer)
        {
            trigger OnValidate()
            begin
                Marker += 1;
            end;
        }
        field(16; DateKey; Date) { }
        field(17; GuidKey; Guid) { }
        field(18; OptKey; Option) { OptionMembers = A,B,C; }
        field(20; OptOne; Option) { OptionMembers = A; }
        field(21; OptTwo; Option) { OptionMembers = A,B; }
        field(22; OptThree; Option) { OptionMembers = A,B,C; }
        field(23; OptMany; Option) { OptionMembers = A,B,C,D,E,F,G,H,I,J,K,L; }
        field(24; OptBlankFirst; Option) { OptionMembers = " ",B,C; }
        field(25; OptBlankSecond; Option) { OptionMembers = A," ",C; }
        field(26; OptBlankLater; Option) { OptionMembers = A,B," ",D; }
        field(27; OptBlankFirstTwo; Option) { OptionMembers = " ",B; }
        field(28; OptBlankOnly; Option) { OptionMembers = " "; }
        field(29; OptCaptions; Option) { OptionMembers = A,B,C; OptionCaption = 'Alpha,Beta,Gamma'; }
        field(30; OptNames; Option) { OptionMembers = "First Member","Yes",No; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(Second; SecondKey) { }
        key(Third; DateKey) { }
        key(Fourth; GuidKey) { }
        key(Fifth; OptKey) { }
    }
}

table 63343 "REC FrBool Date Key Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Date) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 63345 "REC FrBool Guid Key Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Guid) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 63347 "REC FrBool Option Key Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Option) { OptionMembers = A,B,C; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// Every cell of this file: a value X on a field of a RecordRef that no row was read into. The routes: r FR.SetRange(X),
// f FR.SetFilter('%1', X), v FR.Value := X, d FR.Validate(X), followed by 0 for X = false and 1 for X = true.
codeunit 63340 "REC FrBool Probe"
{
    var
        Obs: Codeunit "Probe Observer";

    procedure Expect(Name: Text; Value: Text)
    begin
        Obs.Expect(Name, Value);
    end;

    procedure Verify()
    begin
        Obs.Verify();
    end;

    procedure Observe(Name: Text; Value: Text)
    begin
        Obs.Observe(Name, Value);
    end;

    // The errors, by the text the Boolean gives (No or Yes): from BC 28 the Evaluate error of that text, before that the conversion
    // error that names the .NET types.
    procedure DateError(ValueText: Text): Text
    begin
#if BC28PLUS
        exit('E: The format of the Date ''' + ValueText + ''' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''. | Evaluate:Conversion');
#else
        exit('E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBoolean to System.DateTime. | Conversion');
#endif
    end;

    procedure TimeError(ValueText: Text): Text
    begin
#if BC28PLUS
        exit('E: The value "' + ValueText + '" can''t be evaluated into type Time. | Evaluate:Conversion');
#else
        exit('E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBoolean to System.DateTime. | Conversion');
#endif
    end;

    procedure DateTimeError(ValueText: Text): Text
    begin
#if BC28PLUS
        exit('E: The value "' + ValueText + '" can''t be evaluated into type DateTime. | Evaluate:Conversion');
#else
        exit('E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavBoolean to System.DateTime. | Conversion');
#endif
    end;

    procedure GuidError(ValueText: Text): Text
    begin
#if BC28PLUS
        exit('E: The value "' + ValueText + '" can''t be evaluated into type GUID. | Evaluate:Argument');
#else
        exit('E: Invalid Conversion. Source: NavBoolean, Destination: NavGuid. | Argument');
#endif
    end;

    // "ok: " and the reading (GetFilter for r and f, Format(Value, 0, 9) for v and d), or "E: " and the error text and code.
    procedure Outcome(var FR: FieldRef; Method: Text; Name: Text; Ok: Boolean)
    begin
        if Ok then
            Obs.Observe(Name, 'ok: ' + Reading(FR, Method))
        else
            Obs.Observe(Name, 'E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode());
        ClearLastError();
    end;

    procedure Reading(var FR: FieldRef; Method: Text): Text
    begin
        if Method in ['r', 'f'] then
            exit(FR.GetFilter());
        exit(Format(FR.Value, 0, 9));
    end;

    procedure Digit(X: Boolean): Text
    begin
        if X then
            exit('1');
        exit('0');
    end;

    [TryFunction]
    procedure Try(var FR: FieldRef; Method: Text; X: Boolean)
    begin
        case Method of
            'r':
                FR.SetRange(X);
            'f':
                FR.SetFilter('%1', X);
            'v':
                FR.Value := X;
            'd':
                FR.Validate(X);
        end;
    end;

    procedure Plain(var FR: FieldRef; Method: Text; X: Boolean)
    begin
        case Method of
            'r':
                FR.SetRange(X);
            'f':
                FR.SetFilter('%1', X);
            'v':
                FR.Value := X;
            'd':
                FR.Validate(X);
        end;
    end;

    // The four routes with false and with true, each on a fresh RecordRef in a TryFunction whose result is used. Shape: '' (the plain
    // table), 'temp' (a temporary RecordRef), 'group2' (filter group 2) or 'keyref' (the FieldRef of KeyIndex(FieldNo).FieldIndex(1)).
    procedure Cells(FieldNo: Integer; Shape: Text)
    begin
        CellsOf(Database::"REC FrBool Row", FieldNo, Shape);
    end;

    // The same on field 1, the primary key, of another table.
    procedure PrimaryKeyCells(TableNo: Integer)
    begin
        CellsOf(TableNo, 1, '');
    end;

    local procedure CellsOf(TableNo: Integer; FieldNo: Integer; Shape: Text)
    var
        X: Boolean;
        Method: Text;
    begin
        foreach X in Both() do
            foreach Method in Methods() do
                Cell(TableNo, FieldNo, Shape, Method, X);
    end;

    local procedure Cell(TableNo: Integer; FieldNo: Integer; Shape: Text; Method: Text; X: Boolean)
    var
        RR: RecordRef;
        FR: FieldRef;
        Ok: Boolean;
    begin
        RR.Open(TableNo, Shape = 'temp');
        if Shape = 'group2' then
            RR.FilterGroup(2);
        if Shape = 'keyref' then
            FR := RR.KeyIndex(FieldNo).FieldIndex(1)
        else
            FR := RR.Field(FieldNo);
        StartFromOne(FR, Method, X);
        Ok := Try(FR, Method, X);
        Outcome(FR, Method, Method + Digit(X), Ok);
        RR.Close();
    end;

    // Before a write of false (v, d) a number, Duration, Option or Enum field gets 1, so that the 0 read afterwards is the write.
    // A field that is new holds 0 already. The other types refuse false.
    procedure StartFromOne(var FR: FieldRef; Method: Text; X: Boolean)
    begin
        if X or (Method in ['r', 'f']) then
            exit;
        if not (FR.Type in [FieldType::Integer, FieldType::BigInteger, FieldType::Decimal, FieldType::Duration, FieldType::Option]) then
            exit;
        FR.Value := 1;
        if Reading(FR, Method) <> StartReading(FR) then
            Error('The field holds %1 before the write, not 1.', Reading(FR, Method));
    end;

    local procedure StartReading(var FR: FieldRef): Text
    begin
        if FR.Type = FieldType::Duration then
            exit('P0DT0H0M0.001S');
        exit('1');
    end;

    procedure Both() Values: List of [Boolean]
    begin
        Values.Add(false);
        Values.Add(true);
    end;

    procedure Methods() Names: List of [Text]
    begin
        Names.Add('r');
        Names.Add('f');
        Names.Add('v');
        Names.Add('d');
    end;

    // An earlier filter (r, f) or value (v, d) on the field, unless Earlier is false, and a filter on another field. Then the call
    // with X in the frame ('try': a TryFunction whose result is used; 'assert': a lone asserterror; 'run': Codeunit.Run whose result
    // is used). Records what the field and the record hold after it.
    procedure State(FieldNo: Integer; Frame: Text; Earlier: Boolean)
    var
        Method: Text;
    begin
        foreach Method in Methods() do
            StateCell(FieldNo, Frame, Earlier, Method);
    end;

    local procedure StateCell(FieldNo: Integer; Frame: Text; Earlier: Boolean; Method: Text)
    var
        RR: RecordRef;
        FR: FieldRef;
        Runner: Codeunit "REC FrBool Runner";
        X: Boolean;
        Ok: Boolean;
    begin
        RR.Open(Database::"REC FrBool Row");
        RR.Field(1).SetRange(7);
        FR := RR.Field(FieldNo);
        if Earlier then
            SetEarlier(FR, Method);
        X := false;
        case Frame of
            'try':
                Ok := Try(FR, Method, X);
            'assert':
                case Method of
                    'r':
                        asserterror FR.SetRange(X);
                    'f':
                        asserterror FR.SetFilter('%1', X);
                    'v':
                        asserterror FR.Value := X;
                    'd':
                        asserterror FR.Validate(X);
                end;
            'run':
                begin
                    Runner.Setup(FR, Method, X);
                    Ok := Runner.Run();
                end;
        end;
        ClearLastError();
        Obs.Observe(Frame + ' ' + Method + ' ok', Format(Ok));
        Obs.Observe(Frame + ' ' + Method + ' field', Reading(FR, Method));
        Obs.Observe(Frame + ' ' + Method + ' filters', RR.GetFilters());
        Obs.Observe(Frame + ' ' + Method + ' marker', Format(RR.Field(13).Value, 0, 9));
        RR.Close();
    end;

    local procedure SetEarlier(var FR: FieldRef; Method: Text)
    var
        G: Guid;
        D: Date;
    begin
        G := '{11111111-2222-3333-4444-555555555555}';
        D := 20260117D;
        case FR.Type of
            FieldType::Guid:
                if Method in ['r', 'f'] then
                    FR.SetRange(G)
                else
                    FR.Value := G;
            FieldType::Integer:
                if Method in ['r', 'f'] then
                    FR.SetRange(5)
                else
                    FR.Value := 5;
            else
                if Method in ['r', 'f'] then
                    FR.SetRange(D)
                else
                    FR.Value := D;
        end;
    end;
}

codeunit 63341 "REC FrBool Runner"
{
    var
        GlobalFR: FieldRef;
        GlobalMethod: Text;
        GlobalX: Boolean;

    trigger OnRun()
    var
        Probe: Codeunit "REC FrBool Probe";
        FR: FieldRef;
        X: Boolean;
    begin
        FR := GlobalFR;
        X := GlobalX;
        Probe.Plain(FR, GlobalMethod, X);
    end;

    procedure Setup(var FR: FieldRef; Method: Text; X: Boolean)
    begin
        GlobalFR := FR;
        GlobalMethod := Method;
        GlobalX := X;
    end;
}

codeunit 63342 "REC FrBool Fields Tests"
{
    Subtype = Test;

    local procedure Initialize()
    var
        Row: Record "REC FrBool Row";
    begin
        Row.DeleteAll();
        Commit();
        ClearLastError();
    end;

    // false and true into the Option A.
    [Test]
    procedure FieldRef_Boolean_IntoOptionOne()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(20, '');
        Probe.Expect('r0', 'ok: A');
        Probe.Expect('f0', 'ok: A');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: 1');
        Probe.Expect('f1', 'ok: 1');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // false and true into the Option A,B.
    [Test]
    procedure FieldRef_Boolean_IntoOptionTwo()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(21, '');
        Probe.Expect('r0', 'ok: A');
        Probe.Expect('f0', 'ok: A');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: B');
        Probe.Expect('f1', 'ok: B');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // false and true into the Option A,B,C.
    [Test]
    procedure FieldRef_Boolean_IntoOptionThree()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(22, '');
        Probe.Expect('r0', 'ok: A');
        Probe.Expect('f0', 'ok: A');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: B');
        Probe.Expect('f1', 'ok: B');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // false and true into the Option A to L (12 members).
    [Test]
    procedure FieldRef_Boolean_IntoOptionMany()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(23, '');
        Probe.Expect('r0', 'ok: A');
        Probe.Expect('f0', 'ok: A');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: B');
        Probe.Expect('f1', 'ok: B');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // false and true into the Option " ",B,C.
    [Test]
    procedure FieldRef_Boolean_IntoOptionBlankFirst()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(24, '');
        Probe.Expect('r0', 'ok: '' ''');
        Probe.Expect('f0', 'ok: '' ''');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: B');
        Probe.Expect('f1', 'ok: B');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // false and true into the Option A," ",C.
    [Test]
    procedure FieldRef_Boolean_IntoOptionBlankSecond()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(25, '');
        Probe.Expect('r0', 'ok: A');
        Probe.Expect('f0', 'ok: A');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: '' ''');
        Probe.Expect('f1', 'ok: '' ''');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // false and true into the Option A,B," ",D.
    [Test]
    procedure FieldRef_Boolean_IntoOptionBlankLater()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(26, '');
        Probe.Expect('r0', 'ok: A');
        Probe.Expect('f0', 'ok: A');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: B');
        Probe.Expect('f1', 'ok: B');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // false and true into the Option " ",B.
    [Test]
    procedure FieldRef_Boolean_IntoOptionBlankFirstOfTwo()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(27, '');
        Probe.Expect('r0', 'ok: '' ''');
        Probe.Expect('f0', 'ok: '' ''');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: B');
        Probe.Expect('f1', 'ok: B');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // false and true into the Option " ".
    [Test]
    procedure FieldRef_Boolean_IntoOptionBlankOnly()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(28, '');
        Probe.Expect('r0', 'ok: '' ''');
        Probe.Expect('f0', 'ok: '' ''');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: 1');
        Probe.Expect('f1', 'ok: 1');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // false and true into the Option A,B,C with the captions Alpha,Beta,Gamma.
    [Test]
    procedure FieldRef_Boolean_IntoOptionCaptions()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(29, '');
        Probe.Expect('r0', 'ok: Alpha');
        Probe.Expect('f0', 'ok: Alpha');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: Beta');
        Probe.Expect('f1', 'ok: Beta');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // false and true into the Option "First Member","Yes",No.
    [Test]
    procedure FieldRef_Boolean_IntoOptionNamedYesNo()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(30, '');
        Probe.Expect('r0', 'ok: First Member');
        Probe.Expect('f0', 'ok: First Member');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: Yes');
        Probe.Expect('f1', 'ok: Yes');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // false and true into the BigInteger field.
    [Test]
    procedure FieldRef_Boolean_IntoBigInteger()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(2, '');
        Probe.Expect('r0', 'ok: 0');
        Probe.Expect('f0', 'ok: 0');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: 1');
        Probe.Expect('f1', 'ok: 1');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // false and true into the Integer field.
    [Test]
    procedure FieldRef_Boolean_IntoInteger()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(3, '');
        Probe.Expect('r0', 'ok: 0');
        Probe.Expect('f0', 'ok: 0');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: 1');
        Probe.Expect('f1', 'ok: 1');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // false and true into the Decimal field.
    [Test]
    procedure FieldRef_Boolean_IntoDecimal()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(4, '');
        Probe.Expect('r0', 'ok: 0');
        Probe.Expect('f0', 'ok: 0');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: 1');
        Probe.Expect('f1', 'ok: 1');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // false and true into the Date field.
    [Test]
    procedure FieldRef_Boolean_IntoDate()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(5, '');
        Probe.Expect('r0', Probe.DateError('No'));
        Probe.Expect('f0', Probe.DateError('No'));
        Probe.Expect('v0', Probe.DateError('No'));
        Probe.Expect('d0', Probe.DateError('No'));
        Probe.Expect('r1', Probe.DateError('Yes'));
        Probe.Expect('f1', Probe.DateError('Yes'));
        Probe.Expect('v1', Probe.DateError('Yes'));
        Probe.Expect('d1', Probe.DateError('Yes'));
        Probe.Verify();
    end;

    // false and true into the Guid field.
    [Test]
    procedure FieldRef_Boolean_IntoGuid()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(6, '');
        Probe.Expect('r0', Probe.GuidError('No'));
        Probe.Expect('f0', Probe.GuidError('No'));
        Probe.Expect('v0', Probe.GuidError('No'));
        Probe.Expect('d0', Probe.GuidError('No'));
        Probe.Expect('r1', Probe.GuidError('Yes'));
        Probe.Expect('f1', Probe.GuidError('Yes'));
        Probe.Expect('v1', Probe.GuidError('Yes'));
        Probe.Expect('d1', Probe.GuidError('Yes'));
        Probe.Verify();
    end;

    // false and true into the Time field.
    [Test]
    procedure FieldRef_Boolean_IntoTime()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(7, '');
        Probe.Expect('r0', Probe.TimeError('No'));
        Probe.Expect('f0', Probe.TimeError('No'));
        Probe.Expect('v0', Probe.TimeError('No'));
        Probe.Expect('d0', Probe.TimeError('No'));
        Probe.Expect('r1', Probe.TimeError('Yes'));
        Probe.Expect('f1', Probe.TimeError('Yes'));
        Probe.Expect('v1', Probe.TimeError('Yes'));
        Probe.Expect('d1', Probe.TimeError('Yes'));
        Probe.Verify();
    end;

    // false and true into the DateTime field.
    [Test]
    procedure FieldRef_Boolean_IntoDateTime()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(8, '');
        Probe.Expect('r0', Probe.DateTimeError('No'));
        Probe.Expect('f0', Probe.DateTimeError('No'));
        Probe.Expect('v0', Probe.DateTimeError('No'));
        Probe.Expect('d0', Probe.DateTimeError('No'));
        Probe.Expect('r1', Probe.DateTimeError('Yes'));
        Probe.Expect('f1', Probe.DateTimeError('Yes'));
        Probe.Expect('v1', Probe.DateTimeError('Yes'));
        Probe.Expect('d1', Probe.DateTimeError('Yes'));
        Probe.Verify();
    end;

    // false and true into the Duration field.
    [Test]
    procedure FieldRef_Boolean_IntoDuration()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(9, '');
        Probe.Expect('r0', 'ok: ''''');
        Probe.Expect('f0', 'ok: ''''');
        Probe.Expect('v0', 'ok: P0DT0H0M0.0S');
        Probe.Expect('d0', 'ok: P0DT0H0M0.0S');
        Probe.Expect('r1', 'ok: 1 millisecond');
        Probe.Expect('f1', 'ok: 1 millisecond');
        Probe.Expect('v1', 'ok: P0DT0H0M0.001S');
        Probe.Expect('d1', 'ok: P0DT0H0M0.001S');
        Probe.Verify();
    end;

    // false and true into the Enum field.
    [Test]
    procedure FieldRef_Boolean_IntoEnum()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(10, '');
        Probe.Expect('r0', 'ok: Zero');
        Probe.Expect('f0', 'ok: Zero');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: One');
        Probe.Expect('f1', 'ok: One');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // false and true into field 1, a key field.
    [Test]
    procedure FieldRef_Boolean_IntoPrimaryKeyInteger()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(1, '');
        Probe.Expect('r0', 'ok: 0');
        Probe.Expect('f0', 'ok: 0');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: 1');
        Probe.Expect('f1', 'ok: 1');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // false and true into field 12, a key field.
    [Test]
    procedure FieldRef_Boolean_IntoSecondaryKeyInteger()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(12, '');
        Probe.Expect('r0', 'ok: 0');
        Probe.Expect('f0', 'ok: 0');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: 1');
        Probe.Expect('f1', 'ok: 1');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // false and true into field 16, a key field.
    [Test]
    procedure FieldRef_Boolean_IntoSecondaryKeyDate()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(16, '');
        Probe.Expect('r0', Probe.DateError('No'));
        Probe.Expect('f0', Probe.DateError('No'));
        Probe.Expect('v0', Probe.DateError('No'));
        Probe.Expect('d0', Probe.DateError('No'));
        Probe.Expect('r1', Probe.DateError('Yes'));
        Probe.Expect('f1', Probe.DateError('Yes'));
        Probe.Expect('v1', Probe.DateError('Yes'));
        Probe.Expect('d1', Probe.DateError('Yes'));
        Probe.Verify();
    end;

    // false and true into field 17, a key field.
    [Test]
    procedure FieldRef_Boolean_IntoSecondaryKeyGuid()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(17, '');
        Probe.Expect('r0', Probe.GuidError('No'));
        Probe.Expect('f0', Probe.GuidError('No'));
        Probe.Expect('v0', Probe.GuidError('No'));
        Probe.Expect('d0', Probe.GuidError('No'));
        Probe.Expect('r1', Probe.GuidError('Yes'));
        Probe.Expect('f1', Probe.GuidError('Yes'));
        Probe.Expect('v1', Probe.GuidError('Yes'));
        Probe.Expect('d1', Probe.GuidError('Yes'));
        Probe.Verify();
    end;

    // false and true through the FieldRef of KeyIndex(1).FieldIndex(1).
    [Test]
    procedure FieldRef_Boolean_KeyRefField_PrimaryKey()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(1, 'keyref');
        Probe.Expect('r0', 'ok: 0');
        Probe.Expect('f0', 'ok: 0');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: 1');
        Probe.Expect('f1', 'ok: 1');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // false and true through the FieldRef of KeyIndex(2).FieldIndex(1).
    [Test]
    procedure FieldRef_Boolean_KeyRefField_SecondaryKey()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(2, 'keyref');
        Probe.Expect('r0', 'ok: 0');
        Probe.Expect('f0', 'ok: 0');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: 1');
        Probe.Expect('f1', 'ok: 1');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // false and true through the FieldRef of KeyIndex(3).FieldIndex(1).
    [Test]
    procedure FieldRef_Boolean_KeyRefField_SecondaryKeyDate()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(3, 'keyref');
        Probe.Expect('r0', Probe.DateError('No'));
        Probe.Expect('f0', Probe.DateError('No'));
        Probe.Expect('v0', Probe.DateError('No'));
        Probe.Expect('d0', Probe.DateError('No'));
        Probe.Expect('r1', Probe.DateError('Yes'));
        Probe.Expect('f1', Probe.DateError('Yes'));
        Probe.Expect('v1', Probe.DateError('Yes'));
        Probe.Expect('d1', Probe.DateError('Yes'));
        Probe.Verify();
    end;

    // false and true through the FieldRef of KeyIndex(4).FieldIndex(1).
    [Test]
    procedure FieldRef_Boolean_KeyRefField_SecondaryKeyGuid()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(4, 'keyref');
        Probe.Expect('r0', Probe.GuidError('No'));
        Probe.Expect('f0', Probe.GuidError('No'));
        Probe.Expect('v0', Probe.GuidError('No'));
        Probe.Expect('d0', Probe.GuidError('No'));
        Probe.Expect('r1', Probe.GuidError('Yes'));
        Probe.Expect('f1', Probe.GuidError('Yes'));
        Probe.Expect('v1', Probe.GuidError('Yes'));
        Probe.Expect('d1', Probe.GuidError('Yes'));
        Probe.Verify();
    end;

    // false and true into the Integer field, a temporary RecordRef.
    [Test]
    procedure FieldRef_Boolean_TemporaryRecord_Integer()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(3, 'temp');
        Probe.Expect('r0', 'ok: 0');
        Probe.Expect('f0', 'ok: 0');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: 1');
        Probe.Expect('f1', 'ok: 1');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // false and true into the Date field, a temporary RecordRef.
    [Test]
    procedure FieldRef_Boolean_TemporaryRecord_Date()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(5, 'temp');
        Probe.Expect('r0', Probe.DateError('No'));
        Probe.Expect('f0', Probe.DateError('No'));
        Probe.Expect('v0', Probe.DateError('No'));
        Probe.Expect('d0', Probe.DateError('No'));
        Probe.Expect('r1', Probe.DateError('Yes'));
        Probe.Expect('f1', Probe.DateError('Yes'));
        Probe.Expect('v1', Probe.DateError('Yes'));
        Probe.Expect('d1', Probe.DateError('Yes'));
        Probe.Verify();
    end;

    // false and true into the Guid field, a temporary RecordRef.
    [Test]
    procedure FieldRef_Boolean_TemporaryRecord_Guid()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(6, 'temp');
        Probe.Expect('r0', Probe.GuidError('No'));
        Probe.Expect('f0', Probe.GuidError('No'));
        Probe.Expect('v0', Probe.GuidError('No'));
        Probe.Expect('d0', Probe.GuidError('No'));
        Probe.Expect('r1', Probe.GuidError('Yes'));
        Probe.Expect('f1', Probe.GuidError('Yes'));
        Probe.Expect('v1', Probe.GuidError('Yes'));
        Probe.Expect('d1', Probe.GuidError('Yes'));
        Probe.Verify();
    end;

    // false and true into the Option field, a temporary RecordRef.
    [Test]
    procedure FieldRef_Boolean_TemporaryRecord_Option()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(22, 'temp');
        Probe.Expect('r0', 'ok: A');
        Probe.Expect('f0', 'ok: A');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: B');
        Probe.Expect('f1', 'ok: B');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // false and true into the Integer field, in filter group 2.
    [Test]
    procedure FieldRef_Boolean_FilterGroup2_Integer()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(3, 'group2');
        Probe.Expect('r0', 'ok: 0');
        Probe.Expect('f0', 'ok: 0');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: 1');
        Probe.Expect('f1', 'ok: 1');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // false and true into the Date field, in filter group 2.
    [Test]
    procedure FieldRef_Boolean_FilterGroup2_Date()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(5, 'group2');
        Probe.Expect('r0', Probe.DateError('No'));
        Probe.Expect('f0', Probe.DateError('No'));
        Probe.Expect('v0', Probe.DateError('No'));
        Probe.Expect('d0', Probe.DateError('No'));
        Probe.Expect('r1', Probe.DateError('Yes'));
        Probe.Expect('f1', Probe.DateError('Yes'));
        Probe.Expect('v1', Probe.DateError('Yes'));
        Probe.Expect('d1', Probe.DateError('Yes'));
        Probe.Verify();
    end;

    // false and true into the Guid field, in filter group 2.
    [Test]
    procedure FieldRef_Boolean_FilterGroup2_Guid()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(6, 'group2');
        Probe.Expect('r0', Probe.GuidError('No'));
        Probe.Expect('f0', Probe.GuidError('No'));
        Probe.Expect('v0', Probe.GuidError('No'));
        Probe.Expect('d0', Probe.GuidError('No'));
        Probe.Expect('r1', Probe.GuidError('Yes'));
        Probe.Expect('f1', Probe.GuidError('Yes'));
        Probe.Expect('v1', Probe.GuidError('Yes'));
        Probe.Expect('d1', Probe.GuidError('Yes'));
        Probe.Verify();
    end;

    // false and true into the Option field, in filter group 2.
    [Test]
    procedure FieldRef_Boolean_FilterGroup2_Option()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(22, 'group2');
        Probe.Expect('r0', 'ok: A');
        Probe.Expect('f0', 'ok: A');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: B');
        Probe.Expect('f1', 'ok: B');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // false and true into field 18, an Option that is a key field.
    [Test]
    procedure FieldRef_Boolean_IntoSecondaryKeyOption()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.Cells(18, '');
        Probe.Expect('r0', 'ok: A');
        Probe.Expect('f0', 'ok: A');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: B');
        Probe.Expect('f1', 'ok: B');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // false and true into a primary key field of type Date.
    [Test]
    procedure FieldRef_Boolean_IntoPrimaryKeyDate()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.PrimaryKeyCells(Database::"REC FrBool Date Key Row");
        Probe.Expect('r0', Probe.DateError('No'));
        Probe.Expect('f0', Probe.DateError('No'));
        Probe.Expect('v0', Probe.DateError('No'));
        Probe.Expect('d0', Probe.DateError('No'));
        Probe.Expect('r1', Probe.DateError('Yes'));
        Probe.Expect('f1', Probe.DateError('Yes'));
        Probe.Expect('v1', Probe.DateError('Yes'));
        Probe.Expect('d1', Probe.DateError('Yes'));
        Probe.Verify();
    end;

    // false and true into a primary key field of type Guid.
    [Test]
    procedure FieldRef_Boolean_IntoPrimaryKeyGuid()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.PrimaryKeyCells(Database::"REC FrBool Guid Key Row");
        Probe.Expect('r0', Probe.GuidError('No'));
        Probe.Expect('f0', Probe.GuidError('No'));
        Probe.Expect('v0', Probe.GuidError('No'));
        Probe.Expect('d0', Probe.GuidError('No'));
        Probe.Expect('r1', Probe.GuidError('Yes'));
        Probe.Expect('f1', Probe.GuidError('Yes'));
        Probe.Expect('v1', Probe.GuidError('Yes'));
        Probe.Expect('d1', Probe.GuidError('Yes'));
        Probe.Verify();
    end;

    // false and true into a primary key field of type Option.
    [Test]
    procedure FieldRef_Boolean_IntoPrimaryKeyOption()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.PrimaryKeyCells(Database::"REC FrBool Option Key Row");
        Probe.Expect('r0', 'ok: A');
        Probe.Expect('f0', 'ok: A');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: B');
        Probe.Expect('f1', 'ok: B');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;
}

codeunit 63343 "REC FrBool Frames Tests"
{
    Subtype = Test;

    local procedure Initialize()
    var
        Row: Record "REC FrBool Row";
    begin
        Row.DeleteAll();
        Commit();
        ClearLastError();
    end;

    // false and true into the Date field, in a lone asserterror in the test method.
    [Test]
    procedure FieldRef_Boolean_IntoDate_AssertError()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
    begin
        Initialize();
        X := false;
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        asserterror FR.SetRange(X);
        Probe.Outcome(FR, 'r', 'r0', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        asserterror FR.SetFilter('%1', X);
        Probe.Outcome(FR, 'f', 'f0', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        asserterror FR.Value := X;
        Probe.Outcome(FR, 'v', 'v0', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        asserterror FR.Validate(X);
        Probe.Outcome(FR, 'd', 'd0', false);
        RR.Close();
        X := true;
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        asserterror FR.SetRange(X);
        Probe.Outcome(FR, 'r', 'r1', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        asserterror FR.SetFilter('%1', X);
        Probe.Outcome(FR, 'f', 'f1', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        asserterror FR.Value := X;
        Probe.Outcome(FR, 'v', 'v1', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        asserterror FR.Validate(X);
        Probe.Outcome(FR, 'd', 'd1', false);
        RR.Close();
        Probe.Expect('r0', Probe.DateError('No'));
        Probe.Expect('f0', Probe.DateError('No'));
        Probe.Expect('v0', Probe.DateError('No'));
        Probe.Expect('d0', Probe.DateError('No'));
        Probe.Expect('r1', Probe.DateError('Yes'));
        Probe.Expect('f1', Probe.DateError('Yes'));
        Probe.Expect('v1', Probe.DateError('Yes'));
        Probe.Expect('d1', Probe.DateError('Yes'));
        Probe.Verify();
    end;

    // false and true into the Date field, in an asserterror over a block.
    [Test]
    procedure FieldRef_Boolean_IntoDate_AssertErrorBlock()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
    begin
        Initialize();
        X := false;
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        asserterror begin
            FR.SetRange(X);
        end;
        Probe.Outcome(FR, 'r', 'r0', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        asserterror begin
            FR.SetFilter('%1', X);
        end;
        Probe.Outcome(FR, 'f', 'f0', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        asserterror begin
            FR.Value := X;
        end;
        Probe.Outcome(FR, 'v', 'v0', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        asserterror begin
            FR.Validate(X);
        end;
        Probe.Outcome(FR, 'd', 'd0', false);
        RR.Close();
        X := true;
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        asserterror begin
            FR.SetRange(X);
        end;
        Probe.Outcome(FR, 'r', 'r1', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        asserterror begin
            FR.SetFilter('%1', X);
        end;
        Probe.Outcome(FR, 'f', 'f1', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        asserterror begin
            FR.Value := X;
        end;
        Probe.Outcome(FR, 'v', 'v1', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        asserterror begin
            FR.Validate(X);
        end;
        Probe.Outcome(FR, 'd', 'd1', false);
        RR.Close();
        Probe.Expect('r0', Probe.DateError('No'));
        Probe.Expect('f0', Probe.DateError('No'));
        Probe.Expect('v0', Probe.DateError('No'));
        Probe.Expect('d0', Probe.DateError('No'));
        Probe.Expect('r1', Probe.DateError('Yes'));
        Probe.Expect('f1', Probe.DateError('Yes'));
        Probe.Expect('v1', Probe.DateError('Yes'));
        Probe.Expect('d1', Probe.DateError('Yes'));
        Probe.Verify();
    end;

    // false and true into the Date field, in an asserterror over a call of a procedure that writes.
    [Test]
    procedure FieldRef_Boolean_IntoDate_AssertErrorOfACall()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
    begin
        Initialize();
        X := false;
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        asserterror Probe.Plain(FR, 'r', X);
        Probe.Outcome(FR, 'r', 'r0', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        asserterror Probe.Plain(FR, 'f', X);
        Probe.Outcome(FR, 'f', 'f0', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        asserterror Probe.Plain(FR, 'v', X);
        Probe.Outcome(FR, 'v', 'v0', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        asserterror Probe.Plain(FR, 'd', X);
        Probe.Outcome(FR, 'd', 'd0', false);
        RR.Close();
        X := true;
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        asserterror Probe.Plain(FR, 'r', X);
        Probe.Outcome(FR, 'r', 'r1', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        asserterror Probe.Plain(FR, 'f', X);
        Probe.Outcome(FR, 'f', 'f1', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        asserterror Probe.Plain(FR, 'v', X);
        Probe.Outcome(FR, 'v', 'v1', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        asserterror Probe.Plain(FR, 'd', X);
        Probe.Outcome(FR, 'd', 'd1', false);
        RR.Close();
        Probe.Expect('r0', Probe.DateError('No'));
        Probe.Expect('f0', Probe.DateError('No'));
        Probe.Expect('v0', Probe.DateError('No'));
        Probe.Expect('d0', Probe.DateError('No'));
        Probe.Expect('r1', Probe.DateError('Yes'));
        Probe.Expect('f1', Probe.DateError('Yes'));
        Probe.Expect('v1', Probe.DateError('Yes'));
        Probe.Expect('d1', Probe.DateError('Yes'));
        Probe.Verify();
    end;

    // false and true into the Date field, in a Codeunit.Run whose result is used, no other trap.
    [Test]
    procedure FieldRef_Boolean_IntoDate_CodeunitRun()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Runner: Codeunit "REC FrBool Runner";
        Ok: Boolean;
    begin
        Initialize();
        X := false;
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        Runner.Setup(FR, 'r', X);
        Ok := Runner.Run();
        Probe.Outcome(FR, 'r', 'r0', Ok);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        Runner.Setup(FR, 'f', X);
        Ok := Runner.Run();
        Probe.Outcome(FR, 'f', 'f0', Ok);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        Runner.Setup(FR, 'v', X);
        Ok := Runner.Run();
        Probe.Outcome(FR, 'v', 'v0', Ok);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        Runner.Setup(FR, 'd', X);
        Ok := Runner.Run();
        Probe.Outcome(FR, 'd', 'd0', Ok);
        RR.Close();
        X := true;
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        Runner.Setup(FR, 'r', X);
        Ok := Runner.Run();
        Probe.Outcome(FR, 'r', 'r1', Ok);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        Runner.Setup(FR, 'f', X);
        Ok := Runner.Run();
        Probe.Outcome(FR, 'f', 'f1', Ok);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        Runner.Setup(FR, 'v', X);
        Ok := Runner.Run();
        Probe.Outcome(FR, 'v', 'v1', Ok);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        Runner.Setup(FR, 'd', X);
        Ok := Runner.Run();
        Probe.Outcome(FR, 'd', 'd1', Ok);
        RR.Close();
        Probe.Expect('r0', Probe.DateError('No'));
        Probe.Expect('f0', Probe.DateError('No'));
        Probe.Expect('v0', Probe.DateError('No'));
        Probe.Expect('d0', Probe.DateError('No'));
        Probe.Expect('r1', Probe.DateError('Yes'));
        Probe.Expect('f1', Probe.DateError('Yes'));
        Probe.Expect('v1', Probe.DateError('Yes'));
        Probe.Expect('d1', Probe.DateError('Yes'));
        Probe.Verify();
    end;

    // false and true into the Date field, in a TryFunction whose result is not used, in an asserterror.
    [Test]
    procedure FieldRef_Boolean_IntoDate_TryFunctionResultNotUsed()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
    begin
        Initialize();
        X := false;
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        asserterror Probe.Try(FR, 'r', X);
        Probe.Outcome(FR, 'r', 'r0', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        asserterror Probe.Try(FR, 'f', X);
        Probe.Outcome(FR, 'f', 'f0', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        asserterror Probe.Try(FR, 'v', X);
        Probe.Outcome(FR, 'v', 'v0', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        asserterror Probe.Try(FR, 'd', X);
        Probe.Outcome(FR, 'd', 'd0', false);
        RR.Close();
        X := true;
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        asserterror Probe.Try(FR, 'r', X);
        Probe.Outcome(FR, 'r', 'r1', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        asserterror Probe.Try(FR, 'f', X);
        Probe.Outcome(FR, 'f', 'f1', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        asserterror Probe.Try(FR, 'v', X);
        Probe.Outcome(FR, 'v', 'v1', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(5);
        asserterror Probe.Try(FR, 'd', X);
        Probe.Outcome(FR, 'd', 'd1', false);
        RR.Close();
        Probe.Expect('r0', Probe.DateError('No'));
        Probe.Expect('f0', Probe.DateError('No'));
        Probe.Expect('v0', Probe.DateError('No'));
        Probe.Expect('d0', Probe.DateError('No'));
        Probe.Expect('r1', Probe.DateError('Yes'));
        Probe.Expect('f1', Probe.DateError('Yes'));
        Probe.Expect('v1', Probe.DateError('Yes'));
        Probe.Expect('d1', Probe.DateError('Yes'));
        Probe.Verify();
    end;

    // false and true into the Guid field, in a lone asserterror in the test method.
    [Test]
    procedure FieldRef_Boolean_IntoGuid_AssertError()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
    begin
        Initialize();
        X := false;
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        asserterror FR.SetRange(X);
        Probe.Outcome(FR, 'r', 'r0', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        asserterror FR.SetFilter('%1', X);
        Probe.Outcome(FR, 'f', 'f0', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        asserterror FR.Value := X;
        Probe.Outcome(FR, 'v', 'v0', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        asserterror FR.Validate(X);
        Probe.Outcome(FR, 'd', 'd0', false);
        RR.Close();
        X := true;
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        asserterror FR.SetRange(X);
        Probe.Outcome(FR, 'r', 'r1', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        asserterror FR.SetFilter('%1', X);
        Probe.Outcome(FR, 'f', 'f1', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        asserterror FR.Value := X;
        Probe.Outcome(FR, 'v', 'v1', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        asserterror FR.Validate(X);
        Probe.Outcome(FR, 'd', 'd1', false);
        RR.Close();
        Probe.Expect('r0', Probe.GuidError('No'));
        Probe.Expect('f0', Probe.GuidError('No'));
        Probe.Expect('v0', Probe.GuidError('No'));
        Probe.Expect('d0', Probe.GuidError('No'));
        Probe.Expect('r1', Probe.GuidError('Yes'));
        Probe.Expect('f1', Probe.GuidError('Yes'));
        Probe.Expect('v1', Probe.GuidError('Yes'));
        Probe.Expect('d1', Probe.GuidError('Yes'));
        Probe.Verify();
    end;

    // false and true into the Guid field, in an asserterror over a block.
    [Test]
    procedure FieldRef_Boolean_IntoGuid_AssertErrorBlock()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
    begin
        Initialize();
        X := false;
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        asserterror begin
            FR.SetRange(X);
        end;
        Probe.Outcome(FR, 'r', 'r0', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        asserterror begin
            FR.SetFilter('%1', X);
        end;
        Probe.Outcome(FR, 'f', 'f0', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        asserterror begin
            FR.Value := X;
        end;
        Probe.Outcome(FR, 'v', 'v0', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        asserterror begin
            FR.Validate(X);
        end;
        Probe.Outcome(FR, 'd', 'd0', false);
        RR.Close();
        X := true;
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        asserterror begin
            FR.SetRange(X);
        end;
        Probe.Outcome(FR, 'r', 'r1', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        asserterror begin
            FR.SetFilter('%1', X);
        end;
        Probe.Outcome(FR, 'f', 'f1', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        asserterror begin
            FR.Value := X;
        end;
        Probe.Outcome(FR, 'v', 'v1', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        asserterror begin
            FR.Validate(X);
        end;
        Probe.Outcome(FR, 'd', 'd1', false);
        RR.Close();
        Probe.Expect('r0', Probe.GuidError('No'));
        Probe.Expect('f0', Probe.GuidError('No'));
        Probe.Expect('v0', Probe.GuidError('No'));
        Probe.Expect('d0', Probe.GuidError('No'));
        Probe.Expect('r1', Probe.GuidError('Yes'));
        Probe.Expect('f1', Probe.GuidError('Yes'));
        Probe.Expect('v1', Probe.GuidError('Yes'));
        Probe.Expect('d1', Probe.GuidError('Yes'));
        Probe.Verify();
    end;

    // false and true into the Guid field, in an asserterror over a call of a procedure that writes.
    [Test]
    procedure FieldRef_Boolean_IntoGuid_AssertErrorOfACall()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
    begin
        Initialize();
        X := false;
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        asserterror Probe.Plain(FR, 'r', X);
        Probe.Outcome(FR, 'r', 'r0', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        asserterror Probe.Plain(FR, 'f', X);
        Probe.Outcome(FR, 'f', 'f0', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        asserterror Probe.Plain(FR, 'v', X);
        Probe.Outcome(FR, 'v', 'v0', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        asserterror Probe.Plain(FR, 'd', X);
        Probe.Outcome(FR, 'd', 'd0', false);
        RR.Close();
        X := true;
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        asserterror Probe.Plain(FR, 'r', X);
        Probe.Outcome(FR, 'r', 'r1', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        asserterror Probe.Plain(FR, 'f', X);
        Probe.Outcome(FR, 'f', 'f1', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        asserterror Probe.Plain(FR, 'v', X);
        Probe.Outcome(FR, 'v', 'v1', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        asserterror Probe.Plain(FR, 'd', X);
        Probe.Outcome(FR, 'd', 'd1', false);
        RR.Close();
        Probe.Expect('r0', Probe.GuidError('No'));
        Probe.Expect('f0', Probe.GuidError('No'));
        Probe.Expect('v0', Probe.GuidError('No'));
        Probe.Expect('d0', Probe.GuidError('No'));
        Probe.Expect('r1', Probe.GuidError('Yes'));
        Probe.Expect('f1', Probe.GuidError('Yes'));
        Probe.Expect('v1', Probe.GuidError('Yes'));
        Probe.Expect('d1', Probe.GuidError('Yes'));
        Probe.Verify();
    end;

    // false and true into the Guid field, in a Codeunit.Run whose result is used, no other trap.
    [Test]
    procedure FieldRef_Boolean_IntoGuid_CodeunitRun()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Runner: Codeunit "REC FrBool Runner";
        Ok: Boolean;
    begin
        Initialize();
        X := false;
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        Runner.Setup(FR, 'r', X);
        Ok := Runner.Run();
        Probe.Outcome(FR, 'r', 'r0', Ok);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        Runner.Setup(FR, 'f', X);
        Ok := Runner.Run();
        Probe.Outcome(FR, 'f', 'f0', Ok);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        Runner.Setup(FR, 'v', X);
        Ok := Runner.Run();
        Probe.Outcome(FR, 'v', 'v0', Ok);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        Runner.Setup(FR, 'd', X);
        Ok := Runner.Run();
        Probe.Outcome(FR, 'd', 'd0', Ok);
        RR.Close();
        X := true;
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        Runner.Setup(FR, 'r', X);
        Ok := Runner.Run();
        Probe.Outcome(FR, 'r', 'r1', Ok);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        Runner.Setup(FR, 'f', X);
        Ok := Runner.Run();
        Probe.Outcome(FR, 'f', 'f1', Ok);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        Runner.Setup(FR, 'v', X);
        Ok := Runner.Run();
        Probe.Outcome(FR, 'v', 'v1', Ok);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        Runner.Setup(FR, 'd', X);
        Ok := Runner.Run();
        Probe.Outcome(FR, 'd', 'd1', Ok);
        RR.Close();
        Probe.Expect('r0', Probe.GuidError('No'));
        Probe.Expect('f0', Probe.GuidError('No'));
        Probe.Expect('v0', Probe.GuidError('No'));
        Probe.Expect('d0', Probe.GuidError('No'));
        Probe.Expect('r1', Probe.GuidError('Yes'));
        Probe.Expect('f1', Probe.GuidError('Yes'));
        Probe.Expect('v1', Probe.GuidError('Yes'));
        Probe.Expect('d1', Probe.GuidError('Yes'));
        Probe.Verify();
    end;

    // false and true into the Guid field, in a TryFunction whose result is not used, in an asserterror.
    [Test]
    procedure FieldRef_Boolean_IntoGuid_TryFunctionResultNotUsed()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
    begin
        Initialize();
        X := false;
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        asserterror Probe.Try(FR, 'r', X);
        Probe.Outcome(FR, 'r', 'r0', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        asserterror Probe.Try(FR, 'f', X);
        Probe.Outcome(FR, 'f', 'f0', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        asserterror Probe.Try(FR, 'v', X);
        Probe.Outcome(FR, 'v', 'v0', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        asserterror Probe.Try(FR, 'd', X);
        Probe.Outcome(FR, 'd', 'd0', false);
        RR.Close();
        X := true;
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        asserterror Probe.Try(FR, 'r', X);
        Probe.Outcome(FR, 'r', 'r1', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        asserterror Probe.Try(FR, 'f', X);
        Probe.Outcome(FR, 'f', 'f1', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        asserterror Probe.Try(FR, 'v', X);
        Probe.Outcome(FR, 'v', 'v1', false);
        RR.Close();
        RR.Open(Database::"REC FrBool Row");
        FR := RR.Field(6);
        asserterror Probe.Try(FR, 'd', X);
        Probe.Outcome(FR, 'd', 'd1', false);
        RR.Close();
        Probe.Expect('r0', Probe.GuidError('No'));
        Probe.Expect('f0', Probe.GuidError('No'));
        Probe.Expect('v0', Probe.GuidError('No'));
        Probe.Expect('d0', Probe.GuidError('No'));
        Probe.Expect('r1', Probe.GuidError('Yes'));
        Probe.Expect('f1', Probe.GuidError('Yes'));
        Probe.Expect('v1', Probe.GuidError('Yes'));
        Probe.Expect('d1', Probe.GuidError('Yes'));
        Probe.Verify();
    end;

    // What the Date field holds after a call that failed in this frame: an earlier filter or value was set.
    [Test]
    procedure FieldRef_Boolean_AfterTheError_Date_TryFunction_EarlierContent()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.State(5, 'try', true);
        Probe.Expect('try r ok', 'No');
        Probe.Expect('try r field', '01/17/26');
        Probe.Expect('try r filters', 'Id: 7, D: 01/17/26');
        Probe.Expect('try r marker', '0');
        Probe.Expect('try f ok', 'No');
        Probe.Expect('try f field', '01/17/26');
        Probe.Expect('try f filters', 'Id: 7, D: 01/17/26');
        Probe.Expect('try f marker', '0');
        Probe.Expect('try v ok', 'No');
        Probe.Expect('try v field', '2026-01-17');
        Probe.Expect('try v filters', 'Id: 7');
        Probe.Expect('try v marker', '0');
        Probe.Expect('try d ok', 'No');
        Probe.Expect('try d field', '2026-01-17');
        Probe.Expect('try d filters', 'Id: 7');
        Probe.Expect('try d marker', '0');
        Probe.Verify();
    end;

    // What the Date field holds after a call that failed in this frame: nothing was set.
    [Test]
    procedure FieldRef_Boolean_AfterTheError_Date_TryFunction_NoEarlierContent()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.State(5, 'try', false);
        Probe.Expect('try r ok', 'No');
        Probe.Expect('try r field', '');
        Probe.Expect('try r filters', 'Id: 7');
        Probe.Expect('try r marker', '0');
        Probe.Expect('try f ok', 'No');
        Probe.Expect('try f field', '');
        Probe.Expect('try f filters', 'Id: 7');
        Probe.Expect('try f marker', '0');
        Probe.Expect('try v ok', 'No');
        Probe.Expect('try v field', '');
        Probe.Expect('try v filters', 'Id: 7');
        Probe.Expect('try v marker', '0');
        Probe.Expect('try d ok', 'No');
        Probe.Expect('try d field', '');
        Probe.Expect('try d filters', 'Id: 7');
        Probe.Expect('try d marker', '0');
        Probe.Verify();
    end;

    // What the Date field holds after a call that failed in this frame: an earlier filter or value was set.
    [Test]
    procedure FieldRef_Boolean_AfterTheError_Date_AssertError_EarlierContent()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.State(5, 'assert', true);
        Probe.Expect('assert r ok', 'No');
        Probe.Expect('assert r field', '01/17/26');
        Probe.Expect('assert r filters', 'Id: 7, D: 01/17/26');
        Probe.Expect('assert r marker', '0');
        Probe.Expect('assert f ok', 'No');
        Probe.Expect('assert f field', '01/17/26');
        Probe.Expect('assert f filters', 'Id: 7, D: 01/17/26');
        Probe.Expect('assert f marker', '0');
        Probe.Expect('assert v ok', 'No');
        Probe.Expect('assert v field', '2026-01-17');
        Probe.Expect('assert v filters', 'Id: 7');
        Probe.Expect('assert v marker', '0');
        Probe.Expect('assert d ok', 'No');
        Probe.Expect('assert d field', '2026-01-17');
        Probe.Expect('assert d filters', 'Id: 7');
        Probe.Expect('assert d marker', '0');
        Probe.Verify();
    end;

    // What the Date field holds after a call that failed in this frame: nothing was set.
    [Test]
    procedure FieldRef_Boolean_AfterTheError_Date_AssertError_NoEarlierContent()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.State(5, 'assert', false);
        Probe.Expect('assert r ok', 'No');
        Probe.Expect('assert r field', '');
        Probe.Expect('assert r filters', 'Id: 7');
        Probe.Expect('assert r marker', '0');
        Probe.Expect('assert f ok', 'No');
        Probe.Expect('assert f field', '');
        Probe.Expect('assert f filters', 'Id: 7');
        Probe.Expect('assert f marker', '0');
        Probe.Expect('assert v ok', 'No');
        Probe.Expect('assert v field', '');
        Probe.Expect('assert v filters', 'Id: 7');
        Probe.Expect('assert v marker', '0');
        Probe.Expect('assert d ok', 'No');
        Probe.Expect('assert d field', '');
        Probe.Expect('assert d filters', 'Id: 7');
        Probe.Expect('assert d marker', '0');
        Probe.Verify();
    end;

    // What the Date field holds after a call that failed in this frame: an earlier filter or value was set.
    [Test]
    procedure FieldRef_Boolean_AfterTheError_Date_CodeunitRun_EarlierContent()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.State(5, 'run', true);
        Probe.Expect('run r ok', 'No');
        Probe.Expect('run r field', '01/17/26');
        Probe.Expect('run r filters', 'Id: 7, D: 01/17/26');
        Probe.Expect('run r marker', '0');
        Probe.Expect('run f ok', 'No');
        Probe.Expect('run f field', '01/17/26');
        Probe.Expect('run f filters', 'Id: 7, D: 01/17/26');
        Probe.Expect('run f marker', '0');
        Probe.Expect('run v ok', 'No');
        Probe.Expect('run v field', '2026-01-17');
        Probe.Expect('run v filters', 'Id: 7');
        Probe.Expect('run v marker', '0');
        Probe.Expect('run d ok', 'No');
        Probe.Expect('run d field', '2026-01-17');
        Probe.Expect('run d filters', 'Id: 7');
        Probe.Expect('run d marker', '0');
        Probe.Verify();
    end;

    // What the Date field holds after a call that failed in this frame: nothing was set.
    [Test]
    procedure FieldRef_Boolean_AfterTheError_Date_CodeunitRun_NoEarlierContent()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.State(5, 'run', false);
        Probe.Expect('run r ok', 'No');
        Probe.Expect('run r field', '');
        Probe.Expect('run r filters', 'Id: 7');
        Probe.Expect('run r marker', '0');
        Probe.Expect('run f ok', 'No');
        Probe.Expect('run f field', '');
        Probe.Expect('run f filters', 'Id: 7');
        Probe.Expect('run f marker', '0');
        Probe.Expect('run v ok', 'No');
        Probe.Expect('run v field', '');
        Probe.Expect('run v filters', 'Id: 7');
        Probe.Expect('run v marker', '0');
        Probe.Expect('run d ok', 'No');
        Probe.Expect('run d field', '');
        Probe.Expect('run d filters', 'Id: 7');
        Probe.Expect('run d marker', '0');
        Probe.Verify();
    end;

    // What the Guid field holds after a call that failed in this frame: an earlier filter or value was set.
    [Test]
    procedure FieldRef_Boolean_AfterTheError_Guid_TryFunction_EarlierContent()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.State(6, 'try', true);
        Probe.Expect('try r ok', 'No');
        Probe.Expect('try r field', '{11111111-2222-3333-4444-555555555555}');
        Probe.Expect('try r filters', 'Id: 7, G: {11111111-2222-3333-4444-555555555555}');
        Probe.Expect('try r marker', '0');
        Probe.Expect('try f ok', 'No');
        Probe.Expect('try f field', '{11111111-2222-3333-4444-555555555555}');
        Probe.Expect('try f filters', 'Id: 7, G: {11111111-2222-3333-4444-555555555555}');
        Probe.Expect('try f marker', '0');
        Probe.Expect('try v ok', 'No');
        Probe.Expect('try v field', '{11111111-2222-3333-4444-555555555555}');
        Probe.Expect('try v filters', 'Id: 7');
        Probe.Expect('try v marker', '0');
        Probe.Expect('try d ok', 'No');
        Probe.Expect('try d field', '{11111111-2222-3333-4444-555555555555}');
        Probe.Expect('try d filters', 'Id: 7');
        Probe.Expect('try d marker', '0');
        Probe.Verify();
    end;

    // What the Guid field holds after a call that failed in this frame: nothing was set.
    [Test]
    procedure FieldRef_Boolean_AfterTheError_Guid_TryFunction_NoEarlierContent()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.State(6, 'try', false);
        Probe.Expect('try r ok', 'No');
        Probe.Expect('try r field', '');
        Probe.Expect('try r filters', 'Id: 7');
        Probe.Expect('try r marker', '0');
        Probe.Expect('try f ok', 'No');
        Probe.Expect('try f field', '');
        Probe.Expect('try f filters', 'Id: 7');
        Probe.Expect('try f marker', '0');
        Probe.Expect('try v ok', 'No');
        Probe.Expect('try v field', '{00000000-0000-0000-0000-000000000000}');
        Probe.Expect('try v filters', 'Id: 7');
        Probe.Expect('try v marker', '0');
        Probe.Expect('try d ok', 'No');
        Probe.Expect('try d field', '{00000000-0000-0000-0000-000000000000}');
        Probe.Expect('try d filters', 'Id: 7');
        Probe.Expect('try d marker', '0');
        Probe.Verify();
    end;

    // What the Guid field holds after a call that failed in this frame: an earlier filter or value was set.
    [Test]
    procedure FieldRef_Boolean_AfterTheError_Guid_AssertError_EarlierContent()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.State(6, 'assert', true);
        Probe.Expect('assert r ok', 'No');
        Probe.Expect('assert r field', '{11111111-2222-3333-4444-555555555555}');
        Probe.Expect('assert r filters', 'Id: 7, G: {11111111-2222-3333-4444-555555555555}');
        Probe.Expect('assert r marker', '0');
        Probe.Expect('assert f ok', 'No');
        Probe.Expect('assert f field', '{11111111-2222-3333-4444-555555555555}');
        Probe.Expect('assert f filters', 'Id: 7, G: {11111111-2222-3333-4444-555555555555}');
        Probe.Expect('assert f marker', '0');
        Probe.Expect('assert v ok', 'No');
        Probe.Expect('assert v field', '{11111111-2222-3333-4444-555555555555}');
        Probe.Expect('assert v filters', 'Id: 7');
        Probe.Expect('assert v marker', '0');
        Probe.Expect('assert d ok', 'No');
        Probe.Expect('assert d field', '{11111111-2222-3333-4444-555555555555}');
        Probe.Expect('assert d filters', 'Id: 7');
        Probe.Expect('assert d marker', '0');
        Probe.Verify();
    end;

    // What the Guid field holds after a call that failed in this frame: nothing was set.
    [Test]
    procedure FieldRef_Boolean_AfterTheError_Guid_AssertError_NoEarlierContent()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.State(6, 'assert', false);
        Probe.Expect('assert r ok', 'No');
        Probe.Expect('assert r field', '');
        Probe.Expect('assert r filters', 'Id: 7');
        Probe.Expect('assert r marker', '0');
        Probe.Expect('assert f ok', 'No');
        Probe.Expect('assert f field', '');
        Probe.Expect('assert f filters', 'Id: 7');
        Probe.Expect('assert f marker', '0');
        Probe.Expect('assert v ok', 'No');
        Probe.Expect('assert v field', '{00000000-0000-0000-0000-000000000000}');
        Probe.Expect('assert v filters', 'Id: 7');
        Probe.Expect('assert v marker', '0');
        Probe.Expect('assert d ok', 'No');
        Probe.Expect('assert d field', '{00000000-0000-0000-0000-000000000000}');
        Probe.Expect('assert d filters', 'Id: 7');
        Probe.Expect('assert d marker', '0');
        Probe.Verify();
    end;

    // What the Guid field holds after a call that failed in this frame: an earlier filter or value was set.
    [Test]
    procedure FieldRef_Boolean_AfterTheError_Guid_CodeunitRun_EarlierContent()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.State(6, 'run', true);
        Probe.Expect('run r ok', 'No');
        Probe.Expect('run r field', '{11111111-2222-3333-4444-555555555555}');
        Probe.Expect('run r filters', 'Id: 7, G: {11111111-2222-3333-4444-555555555555}');
        Probe.Expect('run r marker', '0');
        Probe.Expect('run f ok', 'No');
        Probe.Expect('run f field', '{11111111-2222-3333-4444-555555555555}');
        Probe.Expect('run f filters', 'Id: 7, G: {11111111-2222-3333-4444-555555555555}');
        Probe.Expect('run f marker', '0');
        Probe.Expect('run v ok', 'No');
        Probe.Expect('run v field', '{11111111-2222-3333-4444-555555555555}');
        Probe.Expect('run v filters', 'Id: 7');
        Probe.Expect('run v marker', '0');
        Probe.Expect('run d ok', 'No');
        Probe.Expect('run d field', '{11111111-2222-3333-4444-555555555555}');
        Probe.Expect('run d filters', 'Id: 7');
        Probe.Expect('run d marker', '0');
        Probe.Verify();
    end;

    // What the Guid field holds after a call that failed in this frame: nothing was set.
    [Test]
    procedure FieldRef_Boolean_AfterTheError_Guid_CodeunitRun_NoEarlierContent()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.State(6, 'run', false);
        Probe.Expect('run r ok', 'No');
        Probe.Expect('run r field', '');
        Probe.Expect('run r filters', 'Id: 7');
        Probe.Expect('run r marker', '0');
        Probe.Expect('run f ok', 'No');
        Probe.Expect('run f field', '');
        Probe.Expect('run f filters', 'Id: 7');
        Probe.Expect('run f marker', '0');
        Probe.Expect('run v ok', 'No');
        Probe.Expect('run v field', '{00000000-0000-0000-0000-000000000000}');
        Probe.Expect('run v filters', 'Id: 7');
        Probe.Expect('run v marker', '0');
        Probe.Expect('run d ok', 'No');
        Probe.Expect('run d field', '{00000000-0000-0000-0000-000000000000}');
        Probe.Expect('run d filters', 'Id: 7');
        Probe.Expect('run d marker', '0');
        Probe.Verify();
    end;

    // What the GuidWithOnValidate field holds after a call that failed in this frame: an earlier filter or value was set.
    [Test]
    procedure FieldRef_Boolean_AfterTheError_GuidWithOnValidate_TryFunction_EarlierContent()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.State(14, 'try', true);
        Probe.Expect('try r ok', 'No');
        Probe.Expect('try r field', '{11111111-2222-3333-4444-555555555555}');
        Probe.Expect('try r filters', 'Id: 7, GuidLog: {11111111-2222-3333-4444-555555555555}');
        Probe.Expect('try r marker', '0');
        Probe.Expect('try f ok', 'No');
        Probe.Expect('try f field', '{11111111-2222-3333-4444-555555555555}');
        Probe.Expect('try f filters', 'Id: 7, GuidLog: {11111111-2222-3333-4444-555555555555}');
        Probe.Expect('try f marker', '0');
        Probe.Expect('try v ok', 'No');
        Probe.Expect('try v field', '{11111111-2222-3333-4444-555555555555}');
        Probe.Expect('try v filters', 'Id: 7');
        Probe.Expect('try v marker', '0');
        Probe.Expect('try d ok', 'No');
        Probe.Expect('try d field', '{11111111-2222-3333-4444-555555555555}');
        Probe.Expect('try d filters', 'Id: 7');
        Probe.Expect('try d marker', '0');
        Probe.Verify();
    end;

    // What the GuidWithOnValidate field holds after a call that failed in this frame: an earlier filter or value was set.
    [Test]
    procedure FieldRef_Boolean_AfterTheError_GuidWithOnValidate_AssertError_EarlierContent()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.State(14, 'assert', true);
        Probe.Expect('assert r ok', 'No');
        Probe.Expect('assert r field', '{11111111-2222-3333-4444-555555555555}');
        Probe.Expect('assert r filters', 'Id: 7, GuidLog: {11111111-2222-3333-4444-555555555555}');
        Probe.Expect('assert r marker', '0');
        Probe.Expect('assert f ok', 'No');
        Probe.Expect('assert f field', '{11111111-2222-3333-4444-555555555555}');
        Probe.Expect('assert f filters', 'Id: 7, GuidLog: {11111111-2222-3333-4444-555555555555}');
        Probe.Expect('assert f marker', '0');
        Probe.Expect('assert v ok', 'No');
        Probe.Expect('assert v field', '{11111111-2222-3333-4444-555555555555}');
        Probe.Expect('assert v filters', 'Id: 7');
        Probe.Expect('assert v marker', '0');
        Probe.Expect('assert d ok', 'No');
        Probe.Expect('assert d field', '{11111111-2222-3333-4444-555555555555}');
        Probe.Expect('assert d filters', 'Id: 7');
        Probe.Expect('assert d marker', '0');
        Probe.Verify();
    end;

    // What the GuidWithOnValidate field holds after a call that failed in this frame: an earlier filter or value was set.
    [Test]
    procedure FieldRef_Boolean_AfterTheError_GuidWithOnValidate_CodeunitRun_EarlierContent()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.State(14, 'run', true);
        Probe.Expect('run r ok', 'No');
        Probe.Expect('run r field', '{11111111-2222-3333-4444-555555555555}');
        Probe.Expect('run r filters', 'Id: 7, GuidLog: {11111111-2222-3333-4444-555555555555}');
        Probe.Expect('run r marker', '0');
        Probe.Expect('run f ok', 'No');
        Probe.Expect('run f field', '{11111111-2222-3333-4444-555555555555}');
        Probe.Expect('run f filters', 'Id: 7, GuidLog: {11111111-2222-3333-4444-555555555555}');
        Probe.Expect('run f marker', '0');
        Probe.Expect('run v ok', 'No');
        Probe.Expect('run v field', '{11111111-2222-3333-4444-555555555555}');
        Probe.Expect('run v filters', 'Id: 7');
        Probe.Expect('run v marker', '0');
        Probe.Expect('run d ok', 'No');
        Probe.Expect('run d field', '{11111111-2222-3333-4444-555555555555}');
        Probe.Expect('run d filters', 'Id: 7');
        Probe.Expect('run d marker', '0');
        Probe.Verify();
    end;

    // false into an Integer field with OnValidate that held the filter or value 5: which calls run the trigger.
    [Test]
    procedure FieldRef_Boolean_IntegerWithOnValidate()
    var
        Probe: Codeunit "REC FrBool Probe";
    begin
        Initialize();
        Probe.State(15, 'run', true);
        Probe.State(15, 'try', true);
        Probe.Expect('run r ok', 'Yes');
        Probe.Expect('run r field', '0');
        Probe.Expect('run r filters', 'Id: 7, IntLog: 0');
        Probe.Expect('run r marker', '0');
        Probe.Expect('run f ok', 'Yes');
        Probe.Expect('run f field', '0');
        Probe.Expect('run f filters', 'Id: 7, IntLog: 0');
        Probe.Expect('run f marker', '0');
        Probe.Expect('run v ok', 'Yes');
        Probe.Expect('run v field', '0');
        Probe.Expect('run v filters', 'Id: 7');
        Probe.Expect('run v marker', '0');
        Probe.Expect('run d ok', 'Yes');
        Probe.Expect('run d field', '0');
        Probe.Expect('run d filters', 'Id: 7');
        Probe.Expect('run d marker', '1');
        Probe.Expect('try r ok', 'Yes');
        Probe.Expect('try r field', '0');
        Probe.Expect('try r filters', 'Id: 7, IntLog: 0');
        Probe.Expect('try r marker', '0');
        Probe.Expect('try f ok', 'Yes');
        Probe.Expect('try f field', '0');
        Probe.Expect('try f filters', 'Id: 7, IntLog: 0');
        Probe.Expect('try f marker', '0');
        Probe.Expect('try v ok', 'Yes');
        Probe.Expect('try v field', '0');
        Probe.Expect('try v filters', 'Id: 7');
        Probe.Expect('try v marker', '0');
        Probe.Expect('try d ok', 'Yes');
        Probe.Expect('try d field', '0');
        Probe.Expect('try d filters', 'Id: 7');
        Probe.Expect('try d marker', '1');
        Probe.Verify();
    end;
}

codeunit 63344 "REC FrBool Forms Tests"
{
    Subtype = Test;
    var
        GlobalFR: FieldRef;
        GlobalX: Boolean;


    local procedure Initialize()
    var
        Row: Record "REC FrBool Row";
    begin
        Row.DeleteAll();
        Commit();
        ClearLastError();
    end;

    // The value or receiver written as the literal false or true, into the Integer field.
    [Test]
    procedure FieldRef_BooleanWrittenAsLiteral_IntoInteger()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(3);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryLiteral(RR, FR, 3, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', 'ok: 0');
        Probe.Expect('f0', 'ok: 0');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: 1');
        Probe.Expect('f1', 'ok: 1');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // The value or receiver written as the literal false or true, into the Option field.
    [Test]
    procedure FieldRef_BooleanWrittenAsLiteral_IntoOption()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(22);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryLiteral(RR, FR, 22, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', 'ok: A');
        Probe.Expect('f0', 'ok: A');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: B');
        Probe.Expect('f1', 'ok: B');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // The value or receiver written as the literal false or true, into the Date field.
    [Test]
    procedure FieldRef_BooleanWrittenAsLiteral_IntoDate()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(5);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryLiteral(RR, FR, 5, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', Probe.DateError('No'));
        Probe.Expect('f0', Probe.DateError('No'));
        Probe.Expect('v0', Probe.DateError('No'));
        Probe.Expect('d0', Probe.DateError('No'));
        Probe.Expect('r1', Probe.DateError('Yes'));
        Probe.Expect('f1', Probe.DateError('Yes'));
        Probe.Expect('v1', Probe.DateError('Yes'));
        Probe.Expect('d1', Probe.DateError('Yes'));
        Probe.Verify();
    end;

    // The value or receiver written as the literal false or true, into the Guid field.
    [Test]
    procedure FieldRef_BooleanWrittenAsLiteral_IntoGuid()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(6);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryLiteral(RR, FR, 6, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', Probe.GuidError('No'));
        Probe.Expect('f0', Probe.GuidError('No'));
        Probe.Expect('v0', Probe.GuidError('No'));
        Probe.Expect('d0', Probe.GuidError('No'));
        Probe.Expect('r1', Probe.GuidError('Yes'));
        Probe.Expect('f1', Probe.GuidError('Yes'));
        Probe.Expect('v1', Probe.GuidError('Yes'));
        Probe.Expect('d1', Probe.GuidError('Yes'));
        Probe.Verify();
    end;

    // The value or receiver written as (X), into the Integer field.
    [Test]
    procedure FieldRef_BooleanWrittenAsParentheses_IntoInteger()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(3);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryParentheses(RR, FR, 3, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', 'ok: 0');
        Probe.Expect('f0', 'ok: 0');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: 1');
        Probe.Expect('f1', 'ok: 1');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // The value or receiver written as (X), into the Option field.
    [Test]
    procedure FieldRef_BooleanWrittenAsParentheses_IntoOption()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(22);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryParentheses(RR, FR, 22, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', 'ok: A');
        Probe.Expect('f0', 'ok: A');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: B');
        Probe.Expect('f1', 'ok: B');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // The value or receiver written as (X), into the Date field.
    [Test]
    procedure FieldRef_BooleanWrittenAsParentheses_IntoDate()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(5);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryParentheses(RR, FR, 5, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', Probe.DateError('No'));
        Probe.Expect('f0', Probe.DateError('No'));
        Probe.Expect('v0', Probe.DateError('No'));
        Probe.Expect('d0', Probe.DateError('No'));
        Probe.Expect('r1', Probe.DateError('Yes'));
        Probe.Expect('f1', Probe.DateError('Yes'));
        Probe.Expect('v1', Probe.DateError('Yes'));
        Probe.Expect('d1', Probe.DateError('Yes'));
        Probe.Verify();
    end;

    // The value or receiver written as (X), into the Guid field.
    [Test]
    procedure FieldRef_BooleanWrittenAsParentheses_IntoGuid()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(6);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryParentheses(RR, FR, 6, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', Probe.GuidError('No'));
        Probe.Expect('f0', Probe.GuidError('No'));
        Probe.Expect('v0', Probe.GuidError('No'));
        Probe.Expect('d0', Probe.GuidError('No'));
        Probe.Expect('r1', Probe.GuidError('Yes'));
        Probe.Expect('f1', Probe.GuidError('Yes'));
        Probe.Expect('v1', Probe.GuidError('Yes'));
        Probe.Expect('d1', Probe.GuidError('Yes'));
        Probe.Verify();
    end;

    // The value or receiver written as not Y, into the Integer field.
    [Test]
    procedure FieldRef_BooleanWrittenAsExpression_IntoInteger()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(3);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryExpression(RR, FR, 3, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', 'ok: 0');
        Probe.Expect('f0', 'ok: 0');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: 1');
        Probe.Expect('f1', 'ok: 1');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // The value or receiver written as not Y, into the Option field.
    [Test]
    procedure FieldRef_BooleanWrittenAsExpression_IntoOption()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(22);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryExpression(RR, FR, 22, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', 'ok: A');
        Probe.Expect('f0', 'ok: A');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: B');
        Probe.Expect('f1', 'ok: B');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // The value or receiver written as not Y, into the Date field.
    [Test]
    procedure FieldRef_BooleanWrittenAsExpression_IntoDate()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(5);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryExpression(RR, FR, 5, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', Probe.DateError('No'));
        Probe.Expect('f0', Probe.DateError('No'));
        Probe.Expect('v0', Probe.DateError('No'));
        Probe.Expect('d0', Probe.DateError('No'));
        Probe.Expect('r1', Probe.DateError('Yes'));
        Probe.Expect('f1', Probe.DateError('Yes'));
        Probe.Expect('v1', Probe.DateError('Yes'));
        Probe.Expect('d1', Probe.DateError('Yes'));
        Probe.Verify();
    end;

    // The value or receiver written as not Y, into the Guid field.
    [Test]
    procedure FieldRef_BooleanWrittenAsExpression_IntoGuid()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(6);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryExpression(RR, FR, 6, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', Probe.GuidError('No'));
        Probe.Expect('f0', Probe.GuidError('No'));
        Probe.Expect('v0', Probe.GuidError('No'));
        Probe.Expect('d0', Probe.GuidError('No'));
        Probe.Expect('r1', Probe.GuidError('Yes'));
        Probe.Expect('f1', Probe.GuidError('Yes'));
        Probe.Expect('v1', Probe.GuidError('Yes'));
        Probe.Expect('d1', Probe.GuidError('Yes'));
        Probe.Verify();
    end;

    // The value or receiver written as a global variable, into the Integer field.
    [Test]
    procedure FieldRef_BooleanWrittenAsGlobal_IntoInteger()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(3);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryGlobal(RR, FR, 3, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', 'ok: 0');
        Probe.Expect('f0', 'ok: 0');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: 1');
        Probe.Expect('f1', 'ok: 1');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // The value or receiver written as a global variable, into the Option field.
    [Test]
    procedure FieldRef_BooleanWrittenAsGlobal_IntoOption()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(22);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryGlobal(RR, FR, 22, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', 'ok: A');
        Probe.Expect('f0', 'ok: A');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: B');
        Probe.Expect('f1', 'ok: B');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // The value or receiver written as a global variable, into the Date field.
    [Test]
    procedure FieldRef_BooleanWrittenAsGlobal_IntoDate()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(5);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryGlobal(RR, FR, 5, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', Probe.DateError('No'));
        Probe.Expect('f0', Probe.DateError('No'));
        Probe.Expect('v0', Probe.DateError('No'));
        Probe.Expect('d0', Probe.DateError('No'));
        Probe.Expect('r1', Probe.DateError('Yes'));
        Probe.Expect('f1', Probe.DateError('Yes'));
        Probe.Expect('v1', Probe.DateError('Yes'));
        Probe.Expect('d1', Probe.DateError('Yes'));
        Probe.Verify();
    end;

    // The value or receiver written as a global variable, into the Guid field.
    [Test]
    procedure FieldRef_BooleanWrittenAsGlobal_IntoGuid()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(6);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryGlobal(RR, FR, 6, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', Probe.GuidError('No'));
        Probe.Expect('f0', Probe.GuidError('No'));
        Probe.Expect('v0', Probe.GuidError('No'));
        Probe.Expect('d0', Probe.GuidError('No'));
        Probe.Expect('r1', Probe.GuidError('Yes'));
        Probe.Expect('f1', Probe.GuidError('Yes'));
        Probe.Expect('v1', Probe.GuidError('Yes'));
        Probe.Expect('d1', Probe.GuidError('Yes'));
        Probe.Verify();
    end;

    // The value or receiver written as a Boolean field of a record, into the Integer field.
    [Test]
    procedure FieldRef_BooleanWrittenAsRecordField_IntoInteger()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(3);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryRecordField(RR, FR, 3, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', 'ok: 0');
        Probe.Expect('f0', 'ok: 0');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: 1');
        Probe.Expect('f1', 'ok: 1');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // The value or receiver written as a Boolean field of a record, into the Option field.
    [Test]
    procedure FieldRef_BooleanWrittenAsRecordField_IntoOption()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(22);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryRecordField(RR, FR, 22, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', 'ok: A');
        Probe.Expect('f0', 'ok: A');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: B');
        Probe.Expect('f1', 'ok: B');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // The value or receiver written as a Boolean field of a record, into the Date field.
    [Test]
    procedure FieldRef_BooleanWrittenAsRecordField_IntoDate()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(5);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryRecordField(RR, FR, 5, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', Probe.DateError('No'));
        Probe.Expect('f0', Probe.DateError('No'));
        Probe.Expect('v0', Probe.DateError('No'));
        Probe.Expect('d0', Probe.DateError('No'));
        Probe.Expect('r1', Probe.DateError('Yes'));
        Probe.Expect('f1', Probe.DateError('Yes'));
        Probe.Expect('v1', Probe.DateError('Yes'));
        Probe.Expect('d1', Probe.DateError('Yes'));
        Probe.Verify();
    end;

    // The value or receiver written as a Boolean field of a record, into the Guid field.
    [Test]
    procedure FieldRef_BooleanWrittenAsRecordField_IntoGuid()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(6);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryRecordField(RR, FR, 6, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', Probe.GuidError('No'));
        Probe.Expect('f0', Probe.GuidError('No'));
        Probe.Expect('v0', Probe.GuidError('No'));
        Probe.Expect('d0', Probe.GuidError('No'));
        Probe.Expect('r1', Probe.GuidError('Yes'));
        Probe.Expect('f1', Probe.GuidError('Yes'));
        Probe.Expect('v1', Probe.GuidError('Yes'));
        Probe.Expect('d1', Probe.GuidError('Yes'));
        Probe.Verify();
    end;

    // The value or receiver written as a function result, into the Integer field.
    [Test]
    procedure FieldRef_BooleanWrittenAsFunctionResult_IntoInteger()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(3);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryFunctionResult(RR, FR, 3, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', 'ok: 0');
        Probe.Expect('f0', 'ok: 0');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: 1');
        Probe.Expect('f1', 'ok: 1');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // The value or receiver written as a function result, into the Option field.
    [Test]
    procedure FieldRef_BooleanWrittenAsFunctionResult_IntoOption()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(22);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryFunctionResult(RR, FR, 22, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', 'ok: A');
        Probe.Expect('f0', 'ok: A');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: B');
        Probe.Expect('f1', 'ok: B');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // The value or receiver written as a function result, into the Date field.
    [Test]
    procedure FieldRef_BooleanWrittenAsFunctionResult_IntoDate()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(5);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryFunctionResult(RR, FR, 5, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', Probe.DateError('No'));
        Probe.Expect('f0', Probe.DateError('No'));
        Probe.Expect('v0', Probe.DateError('No'));
        Probe.Expect('d0', Probe.DateError('No'));
        Probe.Expect('r1', Probe.DateError('Yes'));
        Probe.Expect('f1', Probe.DateError('Yes'));
        Probe.Expect('v1', Probe.DateError('Yes'));
        Probe.Expect('d1', Probe.DateError('Yes'));
        Probe.Verify();
    end;

    // The value or receiver written as a function result, into the Guid field.
    [Test]
    procedure FieldRef_BooleanWrittenAsFunctionResult_IntoGuid()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(6);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryFunctionResult(RR, FR, 6, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', Probe.GuidError('No'));
        Probe.Expect('f0', Probe.GuidError('No'));
        Probe.Expect('v0', Probe.GuidError('No'));
        Probe.Expect('d0', Probe.GuidError('No'));
        Probe.Expect('r1', Probe.GuidError('Yes'));
        Probe.Expect('f1', Probe.GuidError('Yes'));
        Probe.Expect('v1', Probe.GuidError('Yes'));
        Probe.Expect('d1', Probe.GuidError('Yes'));
        Probe.Verify();
    end;

    // The value or receiver written as an array element, into the Integer field.
    [Test]
    procedure FieldRef_BooleanWrittenAsArrayElement_IntoInteger()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(3);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryArrayElement(RR, FR, 3, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', 'ok: 0');
        Probe.Expect('f0', 'ok: 0');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: 1');
        Probe.Expect('f1', 'ok: 1');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // The value or receiver written as an array element, into the Option field.
    [Test]
    procedure FieldRef_BooleanWrittenAsArrayElement_IntoOption()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(22);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryArrayElement(RR, FR, 22, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', 'ok: A');
        Probe.Expect('f0', 'ok: A');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: B');
        Probe.Expect('f1', 'ok: B');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // The value or receiver written as an array element, into the Date field.
    [Test]
    procedure FieldRef_BooleanWrittenAsArrayElement_IntoDate()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(5);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryArrayElement(RR, FR, 5, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', Probe.DateError('No'));
        Probe.Expect('f0', Probe.DateError('No'));
        Probe.Expect('v0', Probe.DateError('No'));
        Probe.Expect('d0', Probe.DateError('No'));
        Probe.Expect('r1', Probe.DateError('Yes'));
        Probe.Expect('f1', Probe.DateError('Yes'));
        Probe.Expect('v1', Probe.DateError('Yes'));
        Probe.Expect('d1', Probe.DateError('Yes'));
        Probe.Verify();
    end;

    // The value or receiver written as an array element, into the Guid field.
    [Test]
    procedure FieldRef_BooleanWrittenAsArrayElement_IntoGuid()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(6);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryArrayElement(RR, FR, 6, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', Probe.GuidError('No'));
        Probe.Expect('f0', Probe.GuidError('No'));
        Probe.Expect('v0', Probe.GuidError('No'));
        Probe.Expect('d0', Probe.GuidError('No'));
        Probe.Expect('r1', Probe.GuidError('Yes'));
        Probe.Expect('f1', Probe.GuidError('Yes'));
        Probe.Expect('v1', Probe.GuidError('Yes'));
        Probe.Expect('d1', Probe.GuidError('Yes'));
        Probe.Verify();
    end;

    // The value or receiver written as a var parameter, into the Integer field.
    [Test]
    procedure FieldRef_BooleanWrittenAsVarParameter_IntoInteger()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(3);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryVarParameter(RR, FR, 3, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', 'ok: 0');
        Probe.Expect('f0', 'ok: 0');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: 1');
        Probe.Expect('f1', 'ok: 1');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // The value or receiver written as a var parameter, into the Option field.
    [Test]
    procedure FieldRef_BooleanWrittenAsVarParameter_IntoOption()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(22);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryVarParameter(RR, FR, 22, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', 'ok: A');
        Probe.Expect('f0', 'ok: A');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: B');
        Probe.Expect('f1', 'ok: B');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // The value or receiver written as a var parameter, into the Date field.
    [Test]
    procedure FieldRef_BooleanWrittenAsVarParameter_IntoDate()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(5);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryVarParameter(RR, FR, 5, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', Probe.DateError('No'));
        Probe.Expect('f0', Probe.DateError('No'));
        Probe.Expect('v0', Probe.DateError('No'));
        Probe.Expect('d0', Probe.DateError('No'));
        Probe.Expect('r1', Probe.DateError('Yes'));
        Probe.Expect('f1', Probe.DateError('Yes'));
        Probe.Expect('v1', Probe.DateError('Yes'));
        Probe.Expect('d1', Probe.DateError('Yes'));
        Probe.Verify();
    end;

    // The value or receiver written as a var parameter, into the Guid field.
    [Test]
    procedure FieldRef_BooleanWrittenAsVarParameter_IntoGuid()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(6);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryVarParameter(RR, FR, 6, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', Probe.GuidError('No'));
        Probe.Expect('f0', Probe.GuidError('No'));
        Probe.Expect('v0', Probe.GuidError('No'));
        Probe.Expect('d0', Probe.GuidError('No'));
        Probe.Expect('r1', Probe.GuidError('Yes'));
        Probe.Expect('f1', Probe.GuidError('Yes'));
        Probe.Expect('v1', Probe.GuidError('Yes'));
        Probe.Expect('d1', Probe.GuidError('Yes'));
        Probe.Verify();
    end;

    // The value or receiver written as RR.Field(n) as the receiver, into the Integer field.
    [Test]
    procedure FieldRef_BooleanWrittenAsFieldCall_IntoInteger()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(3);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryFieldCall(RR, FR, 3, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', 'ok: 0');
        Probe.Expect('f0', 'ok: 0');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: 1');
        Probe.Expect('f1', 'ok: 1');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // The value or receiver written as RR.Field(n) as the receiver, into the Option field.
    [Test]
    procedure FieldRef_BooleanWrittenAsFieldCall_IntoOption()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(22);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryFieldCall(RR, FR, 22, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', 'ok: A');
        Probe.Expect('f0', 'ok: A');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: B');
        Probe.Expect('f1', 'ok: B');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // The value or receiver written as RR.Field(n) as the receiver, into the Date field.
    [Test]
    procedure FieldRef_BooleanWrittenAsFieldCall_IntoDate()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(5);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryFieldCall(RR, FR, 5, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', Probe.DateError('No'));
        Probe.Expect('f0', Probe.DateError('No'));
        Probe.Expect('v0', Probe.DateError('No'));
        Probe.Expect('d0', Probe.DateError('No'));
        Probe.Expect('r1', Probe.DateError('Yes'));
        Probe.Expect('f1', Probe.DateError('Yes'));
        Probe.Expect('v1', Probe.DateError('Yes'));
        Probe.Expect('d1', Probe.DateError('Yes'));
        Probe.Verify();
    end;

    // The value or receiver written as RR.Field(n) as the receiver, into the Guid field.
    [Test]
    procedure FieldRef_BooleanWrittenAsFieldCall_IntoGuid()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(6);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryFieldCall(RR, FR, 6, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', Probe.GuidError('No'));
        Probe.Expect('f0', Probe.GuidError('No'));
        Probe.Expect('v0', Probe.GuidError('No'));
        Probe.Expect('d0', Probe.GuidError('No'));
        Probe.Expect('r1', Probe.GuidError('Yes'));
        Probe.Expect('f1', Probe.GuidError('Yes'));
        Probe.Expect('v1', Probe.GuidError('Yes'));
        Probe.Expect('d1', Probe.GuidError('Yes'));
        Probe.Verify();
    end;

    // The value or receiver written as a by-value FieldRef parameter, into the Integer field.
    [Test]
    procedure FieldRef_BooleanWrittenAsByValueFieldRef_IntoInteger()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(3);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryByValueFieldRef(RR, FR, 3, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', 'ok: 0');
        Probe.Expect('f0', 'ok: 0');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: 1');
        Probe.Expect('f1', 'ok: 1');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // The value or receiver written as a by-value FieldRef parameter, into the Option field.
    [Test]
    procedure FieldRef_BooleanWrittenAsByValueFieldRef_IntoOption()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(22);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryByValueFieldRef(RR, FR, 22, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', 'ok: A');
        Probe.Expect('f0', 'ok: A');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: B');
        Probe.Expect('f1', 'ok: B');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // The value or receiver written as a by-value FieldRef parameter, into the Date field.
    [Test]
    procedure FieldRef_BooleanWrittenAsByValueFieldRef_IntoDate()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(5);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryByValueFieldRef(RR, FR, 5, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', Probe.DateError('No'));
        Probe.Expect('f0', Probe.DateError('No'));
        Probe.Expect('v0', Probe.DateError('No'));
        Probe.Expect('d0', Probe.DateError('No'));
        Probe.Expect('r1', Probe.DateError('Yes'));
        Probe.Expect('f1', Probe.DateError('Yes'));
        Probe.Expect('v1', Probe.DateError('Yes'));
        Probe.Expect('d1', Probe.DateError('Yes'));
        Probe.Verify();
    end;

    // The value or receiver written as a by-value FieldRef parameter, into the Guid field.
    [Test]
    procedure FieldRef_BooleanWrittenAsByValueFieldRef_IntoGuid()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(6);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryByValueFieldRef(RR, FR, 6, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', Probe.GuidError('No'));
        Probe.Expect('f0', Probe.GuidError('No'));
        Probe.Expect('v0', Probe.GuidError('No'));
        Probe.Expect('d0', Probe.GuidError('No'));
        Probe.Expect('r1', Probe.GuidError('Yes'));
        Probe.Expect('f1', Probe.GuidError('Yes'));
        Probe.Expect('v1', Probe.GuidError('Yes'));
        Probe.Expect('d1', Probe.GuidError('Yes'));
        Probe.Verify();
    end;

    // The value or receiver written as a global FieldRef, into the Integer field.
    [Test]
    procedure FieldRef_BooleanWrittenAsGlobalFieldRef_IntoInteger()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(3);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryGlobalFieldRef(RR, FR, 3, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', 'ok: 0');
        Probe.Expect('f0', 'ok: 0');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: 1');
        Probe.Expect('f1', 'ok: 1');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // The value or receiver written as a global FieldRef, into the Option field.
    [Test]
    procedure FieldRef_BooleanWrittenAsGlobalFieldRef_IntoOption()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(22);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryGlobalFieldRef(RR, FR, 22, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', 'ok: A');
        Probe.Expect('f0', 'ok: A');
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('r1', 'ok: B');
        Probe.Expect('f1', 'ok: B');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // The value or receiver written as a global FieldRef, into the Date field.
    [Test]
    procedure FieldRef_BooleanWrittenAsGlobalFieldRef_IntoDate()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(5);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryGlobalFieldRef(RR, FR, 5, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', Probe.DateError('No'));
        Probe.Expect('f0', Probe.DateError('No'));
        Probe.Expect('v0', Probe.DateError('No'));
        Probe.Expect('d0', Probe.DateError('No'));
        Probe.Expect('r1', Probe.DateError('Yes'));
        Probe.Expect('f1', Probe.DateError('Yes'));
        Probe.Expect('v1', Probe.DateError('Yes'));
        Probe.Expect('d1', Probe.DateError('Yes'));
        Probe.Verify();
    end;

    // The value or receiver written as a global FieldRef, into the Guid field.
    [Test]
    procedure FieldRef_BooleanWrittenAsGlobalFieldRef_IntoGuid()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(6);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryGlobalFieldRef(RR, FR, 6, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('r0', Probe.GuidError('No'));
        Probe.Expect('f0', Probe.GuidError('No'));
        Probe.Expect('v0', Probe.GuidError('No'));
        Probe.Expect('d0', Probe.GuidError('No'));
        Probe.Expect('r1', Probe.GuidError('Yes'));
        Probe.Expect('f1', Probe.GuidError('Yes'));
        Probe.Expect('v1', Probe.GuidError('Yes'));
        Probe.Expect('d1', Probe.GuidError('Yes'));
        Probe.Verify();
    end;

    // The value or receiver written as FR.Value(X) (v) and FR.Validate := X (d), into the Integer field.
    [Test]
    procedure FieldRef_BooleanWrittenAsOtherSpelling_IntoInteger()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                if Method in ['v', 'd'] then begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(3);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryOtherSpelling(RR, FR, 3, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // The value or receiver written as FR.Value(X) (v) and FR.Validate := X (d), into the Option field.
    [Test]
    procedure FieldRef_BooleanWrittenAsOtherSpelling_IntoOption()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                if Method in ['v', 'd'] then begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(22);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryOtherSpelling(RR, FR, 22, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('v0', 'ok: 0');
        Probe.Expect('d0', 'ok: 0');
        Probe.Expect('v1', 'ok: 1');
        Probe.Expect('d1', 'ok: 1');
        Probe.Verify();
    end;

    // The value or receiver written as FR.Value(X) (v) and FR.Validate := X (d), into the Date field.
    [Test]
    procedure FieldRef_BooleanWrittenAsOtherSpelling_IntoDate()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                if Method in ['v', 'd'] then begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(5);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryOtherSpelling(RR, FR, 5, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('v0', Probe.DateError('No'));
        Probe.Expect('d0', Probe.DateError('No'));
        Probe.Expect('v1', Probe.DateError('Yes'));
        Probe.Expect('d1', Probe.DateError('Yes'));
        Probe.Verify();
    end;

    // The value or receiver written as FR.Value(X) (v) and FR.Validate := X (d), into the Guid field.
    [Test]
    procedure FieldRef_BooleanWrittenAsOtherSpelling_IntoGuid()
    var
        Probe: Codeunit "REC FrBool Probe";
        RR: RecordRef;
        FR: FieldRef;
        X: Boolean;
        Method: Text;
        Ok: Boolean;
    begin
        Initialize();
        foreach X in Probe.Both() do
            foreach Method in Probe.Methods() do
                if Method in ['v', 'd'] then begin
                    RR.Open(Database::"REC FrBool Row");
                    FR := RR.Field(6);
                    Probe.StartFromOne(FR, Method, X);
                    Ok := TryOtherSpelling(RR, FR, 6, Method, X);
                    Probe.Outcome(FR, Method, Method + Probe.Digit(X), Ok);
                    RR.Close();
                end;
        Probe.Expect('v0', Probe.GuidError('No'));
        Probe.Expect('d0', Probe.GuidError('No'));
        Probe.Expect('v1', Probe.GuidError('Yes'));
        Probe.Expect('d1', Probe.GuidError('Yes'));
        Probe.Verify();
    end;

    [TryFunction]
    local procedure TryLiteral(var RR: RecordRef; var FR: FieldRef; FieldNo: Integer; Method: Text; X: Boolean)
    begin
        if X then
            case Method of
                'r':
                    FR.SetRange(true);
                'f':
                    FR.SetFilter('%1', true);
                'v':
                    FR.Value := true;
                'd':
                    FR.Validate(true);
            end
        else
            case Method of
                'r':
                    FR.SetRange(false);
                'f':
                    FR.SetFilter('%1', false);
                'v':
                    FR.Value := false;
                'd':
                    FR.Validate(false);
            end;
    end;

    [TryFunction]
    local procedure TryParentheses(var RR: RecordRef; var FR: FieldRef; FieldNo: Integer; Method: Text; X: Boolean)
    begin
        case Method of
            'r':
                FR.SetRange((X));
            'f':
                FR.SetFilter('%1', (X));
            'v':
                FR.Value := (X);
            'd':
                FR.Validate((X));
        end;
    end;

    [TryFunction]
    local procedure TryExpression(var RR: RecordRef; var FR: FieldRef; FieldNo: Integer; Method: Text; X: Boolean)
    var
        Y: Boolean;
    begin
        Y := not X;
        case Method of
            'r':
                FR.SetRange(not Y);
            'f':
                FR.SetFilter('%1', not Y);
            'v':
                FR.Value := not Y;
            'd':
                FR.Validate(not Y);
        end;
    end;

    [TryFunction]
    local procedure TryGlobal(var RR: RecordRef; var FR: FieldRef; FieldNo: Integer; Method: Text; X: Boolean)
    begin
        GlobalX := X;
        case Method of
            'r':
                FR.SetRange(GlobalX);
            'f':
                FR.SetFilter('%1', GlobalX);
            'v':
                FR.Value := GlobalX;
            'd':
                FR.Validate(GlobalX);
        end;
    end;

    [TryFunction]
    local procedure TryRecordField(var RR: RecordRef; var FR: FieldRef; FieldNo: Integer; Method: Text; X: Boolean)
    var
        Row: Record "REC FrBool Row";
    begin
        Row.Flag := X;
        case Method of
            'r':
                FR.SetRange(Row.Flag);
            'f':
                FR.SetFilter('%1', Row.Flag);
            'v':
                FR.Value := Row.Flag;
            'd':
                FR.Validate(Row.Flag);
        end;
    end;

    [TryFunction]
    local procedure TryFunctionResult(var RR: RecordRef; var FR: FieldRef; FieldNo: Integer; Method: Text; X: Boolean)
    begin
        case Method of
            'r':
                FR.SetRange(Itself(X));
            'f':
                FR.SetFilter('%1', Itself(X));
            'v':
                FR.Value := Itself(X);
            'd':
                FR.Validate(Itself(X));
        end;
    end;

    [TryFunction]
    local procedure TryArrayElement(var RR: RecordRef; var FR: FieldRef; FieldNo: Integer; Method: Text; X: Boolean)
    var
        Arr: array[2] of Boolean;
    begin
        Arr[1] := X;
        case Method of
            'r':
                FR.SetRange(Arr[1]);
            'f':
                FR.SetFilter('%1', Arr[1]);
            'v':
                FR.Value := Arr[1];
            'd':
                FR.Validate(Arr[1]);
        end;
    end;

    [TryFunction]
    local procedure TryVarParameter(var RR: RecordRef; var FR: FieldRef; FieldNo: Integer; Method: Text; var VX: Boolean)
    begin
        case Method of
            'r':
                FR.SetRange(VX);
            'f':
                FR.SetFilter('%1', VX);
            'v':
                FR.Value := VX;
            'd':
                FR.Validate(VX);
        end;
    end;

    [TryFunction]
    local procedure TryFieldCall(var RR: RecordRef; var FR: FieldRef; FieldNo: Integer; Method: Text; X: Boolean)
    begin
        case Method of
            'r':
                RR.Field(FieldNo).SetRange(X);
            'f':
                RR.Field(FieldNo).SetFilter('%1', X);
            'v':
                RR.Field(FieldNo).Value := X;
            'd':
                RR.Field(FieldNo).Validate(X);
        end;
    end;

    [TryFunction]
    local procedure TryByValueFieldRef(var RR: RecordRef; FR: FieldRef; FieldNo: Integer; Method: Text; X: Boolean)
    begin
        case Method of
            'r':
                FR.SetRange(X);
            'f':
                FR.SetFilter('%1', X);
            'v':
                FR.Value := X;
            'd':
                FR.Validate(X);
        end;
    end;

    [TryFunction]
    local procedure TryGlobalFieldRef(var RR: RecordRef; var FR: FieldRef; FieldNo: Integer; Method: Text; X: Boolean)
    begin
        GlobalFR := FR;
        case Method of
            'r':
                GlobalFR.SetRange(X);
            'f':
                GlobalFR.SetFilter('%1', X);
            'v':
                GlobalFR.Value := X;
            'd':
                GlobalFR.Validate(X);
        end;
    end;

    [TryFunction]
    local procedure TryOtherSpelling(var RR: RecordRef; var FR: FieldRef; FieldNo: Integer; Method: Text; X: Boolean)
    begin
        case Method of
            'v':
                FR.Value(X);
            'd':
                FR.Validate := X;
        end;
    end;

    local procedure Itself(X: Boolean): Boolean
    begin
        exit(X);
    end;
}
