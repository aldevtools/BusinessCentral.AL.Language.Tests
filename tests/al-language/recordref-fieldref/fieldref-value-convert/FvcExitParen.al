// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/fieldref/fieldref-value-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own enum 74090, table 74090, helper codeunit 74090, test codeunit 74091
// Probe (AL Runner pin-bump part A; issue 9305): a parenthesized exit((FR.Value())) from a procedure that returns Code[20],
//   Code[3], Text, Text[3], Text[30] or Integer, for a FieldRef on a field of each kind: Integer (5), BigInteger (5000000000),
//   Decimal (1.5, 1234.5, -1234.5, 1234567.89), Enum member without and with a Caption, Option without and with an
//   OptionCaption, Boolean (true), Date (2026-01-15), Duration (1500 ms), Code[20] ('FY-1'), Code[10] ('AB-10'), Text[30]
//   ('Mixed Case' and '123'), Guid ({1B2C3D4E-5F60-4A7B-8C9D-0E1F2A3B4C5D}), and the timestamp field 0 of an inserted row.
//   Neighbour of the unparenthesized exit cells in FvcTimestampField.al (codeunits 73499 and 73611) and FvcExitValueMore.al (codeunit 73381).
//   Each cell runs in a TryFunction and records "ok: <result>" or "E: <GetLastErrorText> | <GetLastErrorCode>". A test is
//   Paren_<Field> and reads the six returns. The timestamp changes from run to run: its cells record whether the result equals
//   Format(FR.Value()), and an error text with the value replaced by <v> and its length by <n>.
//   Measured on local BC on Linux service tiers 27.5, 28.5 and 29.0 (W1, en-US session) on 2026-11-30, each the same leg as
//   corpus CI (compiler, runtime and preprocessor symbols of ci.yml); the values are those readings, turned into Expect and
//   Verify by convert.py verbatim (the Guid cell in a second run on the same day, which also passed the other 18 tests
//   in this asserting form on all three versions). All three versions gave the same readings. This pull request's CI checks them again.
//   Facts: the parentheses change nothing. Every Code and Text cell gives the same result as the unparenthesized exit in
//   FvcTimestampField.al and FvcExitValueMore.al: the value's formatted text, upper-cased for Code (5, 5000000000, 1.5,
//   1,234.5 with the thousands separator, the Enum's name or Caption, the Option's member or OptionCaption, Yes, 01/15/26,
//   1 second 500 milliseconds, the Code or Text as stored); a text longer than the return fails with 'The length of the
//   string is <n>, but it must be less than or equal to <m> characters. Value: <text>' (StringLengthExceeded), also the
//   Duration into Code[20] (25 characters). A Guid gives its 38-character text with braces ({1B2C3D4E-...}) into Text and
//   fails into Code[20], Code[3], Text[3] and Text[30] (no unparenthesized Guid cell exists to compare). Field 0 gives the same text as Format of its value into Code[20], Text, Text[30]
//   and Integer. Into an Integer return: Integer, Enum and Option give the ordinal, Boolean 1, Duration its milliseconds
//   (1500); a BigInteger above the Integer range and every Decimal (also 1.5) fail with 'Overflow under conversion of ...
//   to System.Int32.' (ConversionCast); Date, Code and Text (also the digits '123') fail with 'Unable to convert from
//   Microsoft.Dynamics.Nav.Runtime.Nav<Type> to System.Int32.' (Conversion), and so does a Guid (NavGuid).
// BC versions: 27, 28, 29 (local, same readings on each)
enum 74090 "LT FXP Kind"
{
    Extensible = false;
    value(0; Plain) { }
    value(1; Fancy) { Caption = 'Fancy Caption'; }
}

table 74090 "LT FXP Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; IntF; Integer) { }
        field(3; BigF; BigInteger) { }
        field(4; DecF; Decimal) { }
        field(5; DecKF; Decimal) { }
        field(6; DecNegF; Decimal) { }
        field(7; DecBigF; Decimal) { }
        field(8; EnumPlainF; Enum "LT FXP Kind") { }
        field(9; EnumFancyF; Enum "LT FXP Kind") { }
        field(10; OptF; Option) { OptionMembers = Alpha,Beta,Gamma; }
        field(11; OptCapF; Option) { OptionMembers = Alpha,Beta,Gamma; OptionCaption = 'First,Second,Third'; }
        field(12; BoolF; Boolean) { }
        field(13; DateF; Date) { }
        field(14; DurF; Duration) { }
        field(15; CodeF; Code[20]) { }
        field(16; Code10F; Code[10]) { }
        field(17; TextF; Text[30]) { }
        field(18; DigitsF; Text[30]) { }
        field(19; GuidF; Guid) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 74090 "LT FXP Probe"
{
    local procedure Exit_code20(var FR: FieldRef): Code[20]
    begin
        exit((FR.Value()));
    end;

    local procedure Exit_code3(var FR: FieldRef): Code[3]
    begin
        exit((FR.Value()));
    end;

    local procedure Exit_text(var FR: FieldRef): Text
    begin
        exit((FR.Value()));
    end;

    local procedure Exit_text3(var FR: FieldRef): Text[3]
    begin
        exit((FR.Value()));
    end;

    local procedure Exit_text30(var FR: FieldRef): Text[30]
    begin
        exit((FR.Value()));
    end;

    local procedure Exit_int(var FR: FieldRef): Integer
    begin
        exit((FR.Value()));
    end;

    [TryFunction]
    local procedure TryExit(var FR: FieldRef; Target: Text; var Result: Text)
    begin
        case Target of
            'code20':
                Result := Exit_code20(FR);
            'code3':
                Result := Exit_code3(FR);
            'text':
                Result := Exit_text(FR);
            'text3':
                Result := Exit_text3(FR);
            'text30':
                Result := Exit_text30(FR);
            'int':
                Result := Format(Exit_int(FR));
        end;
    end;

    procedure Seed()
    var
        Row: Record "LT FXP Row";
    begin
        Row.DeleteAll();
        Row.Init();
        Row.Id := 1;
        Row.IntF := 5;
        Row.BigF := 5000000000L;
        Row.DecF := 1.5;
        Row.DecKF := 1234.5;
        Row.DecNegF := -1234.5;
        Row.DecBigF := 1234567.89;
        Row.EnumPlainF := Row.EnumPlainF::Plain;
        Row.EnumFancyF := Row.EnumFancyF::Fancy;
        Row.OptF := Row.OptF::Beta;
        Row.OptCapF := Row.OptCapF::Beta;
        Row.BoolF := true;
        Row.DateF := 20260115D;
        Row.DurF := 1500;
        Row.CodeF := 'FY-1';
        Row.Code10F := 'AB-10';
        Row.TextF := 'Mixed Case';
        Row.DigitsF := '123';
        Row.GuidF := '{1B2C3D4E-5F60-4A7B-8C9D-0E1F2A3B4C5D}';
        Row.Insert();
    end;

    local procedure Targets() Result: List of [Text]
    begin
        Result.Add('code20');
        Result.Add('code3');
        Result.Add('text');
        Result.Add('text3');
        Result.Add('text30');
        Result.Add('int');
    end;

    // exit((FR.Value())) of field FieldNo into each return; names code20, code3, text, text3, text30, int.
    procedure Cells(var Observer: Codeunit "Probe Observer"; FieldNo: Integer)
    var
        RecRef: RecordRef;
        FR: FieldRef;
        Target: Text;
        Result: Text;
        T: Text;
    begin
        RecRef.Open(Database::"LT FXP Row");
        RecRef.FindFirst();
        FR := RecRef.Field(FieldNo);
        foreach Target in Targets() do begin
            ClearLastError();
            Result := '';
            if TryExit(FR, Target, Result) then
                T := 'ok: ' + Result
            else
                T := 'E: ' + GetLastErrorText() + ' | ' + GetLastErrorCode();
            ClearLastError();
            Observer.Observe(Target, T);
        end;
    end;

    // exit((FR.Value())) of the timestamp field 0; the value itself is not recorded.
    procedure StampCells(var Observer: Codeunit "Probe Observer")
    var
        RecRef: RecordRef;
        FR: FieldRef;
        Stamp: BigInteger;
        StampText: Text;
        Target: Text;
        Result: Text;
        T: Text;
    begin
        RecRef.Open(Database::"LT FXP Row");
        RecRef.FindFirst();
        FR := RecRef.Field(0);
        Stamp := FR.Value();
        StampText := Format(Stamp);
        Observer.Observe('greater_than_999', Format(Stamp > 999));
        foreach Target in Targets() do begin
            ClearLastError();
            Result := '';
            if TryExit(FR, Target, Result) then begin
                if Result = StampText then
                    T := 'ok: same as Format'
                else
                    T := 'ok: differs from Format: ' + Result.Replace(StampText, '<v>');
            end else begin
                T := GetLastErrorText().Replace('is ' + Format(StrLen(StampText)) + ',', 'is <n>,');
                T := 'E: ' + T.Replace(StampText, '<v>') + ' | ' + GetLastErrorCode();
            end;
            ClearLastError();
            Observer.Observe(Target, T);
        end;
    end;
}

codeunit 74091 "LT FXP Paren Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // exit((FR.Value())) of an Integer 5.
    [Test]
    procedure Paren_Integer5()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT FXP Probe";
    begin
        Probe.Seed();
        Probe.Cells(Observer, 2);
        Observer.Expect('code20', 'ok: 5');
        Observer.Expect('code3', 'ok: 5');
        Observer.Expect('text', 'ok: 5');
        Observer.Expect('text3', 'ok: 5');
        Observer.Expect('text30', 'ok: 5');
        Observer.Expect('int', 'ok: 5');
        Observer.Verify();
    end;

    // exit((FR.Value())) of a BigInteger 5000000000.
    [Test]
    procedure Paren_BigInteger()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT FXP Probe";
    begin
        Probe.Seed();
        Probe.Cells(Observer, 3);
        Observer.Expect('code20', 'ok: 5000000000');
        Observer.Expect('code3', 'E: The length of the string is 10, but it must be less than or equal to 3 characters. Value: 5000000000 | StringLengthExceeded');
        Observer.Expect('text', 'ok: 5000000000');
        Observer.Expect('text3', 'E: The length of the string is 10, but it must be less than or equal to 3 characters. Value: 5000000000 | StringLengthExceeded');
        Observer.Expect('text30', 'ok: 5000000000');
        Observer.Expect('int', 'E: Overflow under conversion of System.Int64 value 5000000000 to System.Int32. | ConversionCast');
        Observer.Verify();
    end;

    // exit((FR.Value())) of a Decimal 1.5.
    [Test]
    procedure Paren_Decimal1_5()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT FXP Probe";
    begin
        Probe.Seed();
        Probe.Cells(Observer, 4);
        Observer.Expect('code20', 'ok: 1.5');
        Observer.Expect('code3', 'ok: 1.5');
        Observer.Expect('text', 'ok: 1.5');
        Observer.Expect('text3', 'ok: 1.5');
        Observer.Expect('text30', 'ok: 1.5');
        Observer.Expect('int', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1.5 to System.Int32. | ConversionCast');
        Observer.Verify();
    end;

    // exit((FR.Value())) of a Decimal 1234.5.
    [Test]
    procedure Paren_Decimal1234_5()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT FXP Probe";
    begin
        Probe.Seed();
        Probe.Cells(Observer, 5);
        Observer.Expect('code20', 'ok: 1,234.5');
        Observer.Expect('code3', 'E: The length of the string is 7, but it must be less than or equal to 3 characters. Value: 1,234.5 | StringLengthExceeded');
        Observer.Expect('text', 'ok: 1,234.5');
        Observer.Expect('text3', 'E: The length of the string is 7, but it must be less than or equal to 3 characters. Value: 1,234.5 | StringLengthExceeded');
        Observer.Expect('text30', 'ok: 1,234.5');
        Observer.Expect('int', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1234.5 to System.Int32. | ConversionCast');
        Observer.Verify();
    end;

    // exit((FR.Value())) of a Decimal -1234.5.
    [Test]
    procedure Paren_DecimalNeg1234_5()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT FXP Probe";
    begin
        Probe.Seed();
        Probe.Cells(Observer, 6);
        Observer.Expect('code20', 'ok: -1,234.5');
        Observer.Expect('code3', 'E: The length of the string is 8, but it must be less than or equal to 3 characters. Value: -1,234.5 | StringLengthExceeded');
        Observer.Expect('text', 'ok: -1,234.5');
        Observer.Expect('text3', 'E: The length of the string is 8, but it must be less than or equal to 3 characters. Value: -1,234.5 | StringLengthExceeded');
        Observer.Expect('text30', 'ok: -1,234.5');
        Observer.Expect('int', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value -1234.5 to System.Int32. | ConversionCast');
        Observer.Verify();
    end;

    // exit((FR.Value())) of a Decimal 1234567.89.
    [Test]
    procedure Paren_Decimal1234567_89()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT FXP Probe";
    begin
        Probe.Seed();
        Probe.Cells(Observer, 7);
        Observer.Expect('code20', 'ok: 1,234,567.89');
        Observer.Expect('code3', 'E: The length of the string is 12, but it must be less than or equal to 3 characters. Value: 1,234,567.89 | StringLengthExceeded');
        Observer.Expect('text', 'ok: 1,234,567.89');
        Observer.Expect('text3', 'E: The length of the string is 12, but it must be less than or equal to 3 characters. Value: 1,234,567.89 | StringLengthExceeded');
        Observer.Expect('text30', 'ok: 1,234,567.89');
        Observer.Expect('int', 'E: Overflow under conversion of Microsoft.Dynamics.Nav.Runtime.Decimal18 value 1234567.89 to System.Int32. | ConversionCast');
        Observer.Verify();
    end;

    // exit((FR.Value())) of an Enum member Plain without a Caption.
    [Test]
    procedure Paren_EnumNoCaption()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT FXP Probe";
    begin
        Probe.Seed();
        Probe.Cells(Observer, 8);
        Observer.Expect('code20', 'ok: PLAIN');
        Observer.Expect('code3', 'E: The length of the string is 5, but it must be less than or equal to 3 characters. Value: Plain | StringLengthExceeded');
        Observer.Expect('text', 'ok: Plain');
        Observer.Expect('text3', 'E: The length of the string is 5, but it must be less than or equal to 3 characters. Value: Plain | StringLengthExceeded');
        Observer.Expect('text30', 'ok: Plain');
        Observer.Expect('int', 'ok: 0');
        Observer.Verify();
    end;

    // exit((FR.Value())) of an Enum member Fancy with Caption 'Fancy Caption'.
    [Test]
    procedure Paren_EnumCaptioned()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT FXP Probe";
    begin
        Probe.Seed();
        Probe.Cells(Observer, 9);
        Observer.Expect('code20', 'ok: FANCY CAPTION');
        Observer.Expect('code3', 'E: The length of the string is 13, but it must be less than or equal to 3 characters. Value: Fancy Caption | StringLengthExceeded');
        Observer.Expect('text', 'ok: Fancy Caption');
        Observer.Expect('text3', 'E: The length of the string is 13, but it must be less than or equal to 3 characters. Value: Fancy Caption | StringLengthExceeded');
        Observer.Expect('text30', 'ok: Fancy Caption');
        Observer.Expect('int', 'ok: 1');
        Observer.Verify();
    end;

    // exit((FR.Value())) of an Option Beta without an OptionCaption.
    [Test]
    procedure Paren_OptionNoCaption()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT FXP Probe";
    begin
        Probe.Seed();
        Probe.Cells(Observer, 10);
        Observer.Expect('code20', 'ok: BETA');
        Observer.Expect('code3', 'E: The length of the string is 4, but it must be less than or equal to 3 characters. Value: Beta | StringLengthExceeded');
        Observer.Expect('text', 'ok: Beta');
        Observer.Expect('text3', 'E: The length of the string is 4, but it must be less than or equal to 3 characters. Value: Beta | StringLengthExceeded');
        Observer.Expect('text30', 'ok: Beta');
        Observer.Expect('int', 'ok: 1');
        Observer.Verify();
    end;

    // exit((FR.Value())) of an Option Beta whose OptionCaption is 'First,Second,Third'.
    [Test]
    procedure Paren_OptionCaptioned()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT FXP Probe";
    begin
        Probe.Seed();
        Probe.Cells(Observer, 11);
        Observer.Expect('code20', 'ok: SECOND');
        Observer.Expect('code3', 'E: The length of the string is 6, but it must be less than or equal to 3 characters. Value: Second | StringLengthExceeded');
        Observer.Expect('text', 'ok: Second');
        Observer.Expect('text3', 'E: The length of the string is 6, but it must be less than or equal to 3 characters. Value: Second | StringLengthExceeded');
        Observer.Expect('text30', 'ok: Second');
        Observer.Expect('int', 'ok: 1');
        Observer.Verify();
    end;

    // exit((FR.Value())) of a Boolean true.
    [Test]
    procedure Paren_BooleanTrue()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT FXP Probe";
    begin
        Probe.Seed();
        Probe.Cells(Observer, 12);
        Observer.Expect('code20', 'ok: YES');
        Observer.Expect('code3', 'ok: YES');
        Observer.Expect('text', 'ok: Yes');
        Observer.Expect('text3', 'ok: Yes');
        Observer.Expect('text30', 'ok: Yes');
        Observer.Expect('int', 'ok: 1');
        Observer.Verify();
    end;

    // exit((FR.Value())) of the Date 2026-01-15.
    [Test]
    procedure Paren_Date()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT FXP Probe";
    begin
        Probe.Seed();
        Probe.Cells(Observer, 13);
        Observer.Expect('code20', 'ok: 01/15/26');
        Observer.Expect('code3', 'E: The length of the string is 8, but it must be less than or equal to 3 characters. Value: 01/15/26 | StringLengthExceeded');
        Observer.Expect('text', 'ok: 01/15/26');
        Observer.Expect('text3', 'E: The length of the string is 8, but it must be less than or equal to 3 characters. Value: 01/15/26 | StringLengthExceeded');
        Observer.Expect('text30', 'ok: 01/15/26');
        Observer.Expect('int', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavDate to System.Int32. | Conversion');
        Observer.Verify();
    end;

    // exit((FR.Value())) of a Duration of 1500 ms.
    [Test]
    procedure Paren_Duration()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT FXP Probe";
    begin
        Probe.Seed();
        Probe.Cells(Observer, 14);
        Observer.Expect('code20', 'E: The length of the string is 25, but it must be less than or equal to 20 characters. Value: 1 second 500 milliseconds | StringLengthExceeded');
        Observer.Expect('code3', 'E: The length of the string is 25, but it must be less than or equal to 3 characters. Value: 1 second 500 milliseconds | StringLengthExceeded');
        Observer.Expect('text', 'ok: 1 second 500 milliseconds');
        Observer.Expect('text3', 'E: The length of the string is 25, but it must be less than or equal to 3 characters. Value: 1 second 500 milliseconds | StringLengthExceeded');
        Observer.Expect('text30', 'ok: 1 second 500 milliseconds');
        Observer.Expect('int', 'ok: 1500');
        Observer.Verify();
    end;

    // exit((FR.Value())) of a Code[20] 'FY-1'.
    [Test]
    procedure Paren_Code20()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT FXP Probe";
    begin
        Probe.Seed();
        Probe.Cells(Observer, 15);
        Observer.Expect('code20', 'ok: FY-1');
        Observer.Expect('code3', 'E: The length of the string is 4, but it must be less than or equal to 3 characters. Value: FY-1 | StringLengthExceeded');
        Observer.Expect('text', 'ok: FY-1');
        Observer.Expect('text3', 'E: The length of the string is 4, but it must be less than or equal to 3 characters. Value: FY-1 | StringLengthExceeded');
        Observer.Expect('text30', 'ok: FY-1');
        Observer.Expect('int', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.Int32. | Conversion');
        Observer.Verify();
    end;

    // exit((FR.Value())) of a Code[10] 'AB-10'.
    [Test]
    procedure Paren_Code10()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT FXP Probe";
    begin
        Probe.Seed();
        Probe.Cells(Observer, 16);
        Observer.Expect('code20', 'ok: AB-10');
        Observer.Expect('code3', 'E: The length of the string is 5, but it must be less than or equal to 3 characters. Value: AB-10 | StringLengthExceeded');
        Observer.Expect('text', 'ok: AB-10');
        Observer.Expect('text3', 'E: The length of the string is 5, but it must be less than or equal to 3 characters. Value: AB-10 | StringLengthExceeded');
        Observer.Expect('text30', 'ok: AB-10');
        Observer.Expect('int', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavCode to System.Int32. | Conversion');
        Observer.Verify();
    end;

    // exit((FR.Value())) of a Text[30] 'Mixed Case'.
    [Test]
    procedure Paren_TextLetters()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT FXP Probe";
    begin
        Probe.Seed();
        Probe.Cells(Observer, 17);
        Observer.Expect('code20', 'ok: MIXED CASE');
        Observer.Expect('code3', 'E: The length of the string is 10, but it must be less than or equal to 3 characters. Value: Mixed Case | StringLengthExceeded');
        Observer.Expect('text', 'ok: Mixed Case');
        Observer.Expect('text3', 'E: The length of the string is 10, but it must be less than or equal to 3 characters. Value: Mixed Case | StringLengthExceeded');
        Observer.Expect('text30', 'ok: Mixed Case');
        Observer.Expect('int', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.Int32. | Conversion');
        Observer.Verify();
    end;

    // exit((FR.Value())) of a Text[30] '123'.
    [Test]
    procedure Paren_TextDigits()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT FXP Probe";
    begin
        Probe.Seed();
        Probe.Cells(Observer, 18);
        Observer.Expect('code20', 'ok: 123');
        Observer.Expect('code3', 'ok: 123');
        Observer.Expect('text', 'ok: 123');
        Observer.Expect('text3', 'ok: 123');
        Observer.Expect('text30', 'ok: 123');
        Observer.Expect('int', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavText to System.Int32. | Conversion');
        Observer.Verify();
    end;

    // exit((FR.Value())) of a Guid {1B2C3D4E-5F60-4A7B-8C9D-0E1F2A3B4C5D}.
    [Test]
    procedure Paren_Guid()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT FXP Probe";
    begin
        Probe.Seed();
        Probe.Cells(Observer, 19);
        Observer.Expect('code20', 'E: The length of the string is 38, but it must be less than or equal to 20 characters. Value: {1B2C3D4E-5F60-4A7B-8C9D-0E1F2A3B4C5D} | StringLengthExceeded');
        Observer.Expect('code3', 'E: The length of the string is 38, but it must be less than or equal to 3 characters. Value: {1B2C3D4E-5F60-4A7B-8C9D-0E1F2A3B4C5D} | StringLengthExceeded');
        Observer.Expect('text', 'ok: {1B2C3D4E-5F60-4A7B-8C9D-0E1F2A3B4C5D}');
        Observer.Expect('text3', 'E: The length of the string is 38, but it must be less than or equal to 3 characters. Value: {1B2C3D4E-5F60-4A7B-8C9D-0E1F2A3B4C5D} | StringLengthExceeded');
        Observer.Expect('text30', 'E: The length of the string is 38, but it must be less than or equal to 30 characters. Value: {1B2C3D4E-5F60-4A7B-8C9D-0E1F2A3B4C5D} | StringLengthExceeded');
        Observer.Expect('int', 'E: Unable to convert from Microsoft.Dynamics.Nav.Runtime.NavGuid to System.Int32. | Conversion');
        Observer.Verify();
    end;

    // exit((FR.Value())) of the timestamp field 0 of an inserted row.
    [Test]
    procedure Paren_Field0Timestamp()
    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "LT FXP Probe";
    begin
        Probe.Seed();
        Probe.StampCells(Observer);
        Observer.Expect('greater_than_999', 'Yes');
        Observer.Expect('code20', 'ok: same as Format');
        Observer.Expect('code3', 'E: The length of the string is <n>, but it must be less than or equal to 3 characters. Value: <v> | StringLengthExceeded');
        Observer.Expect('text', 'ok: same as Format');
        Observer.Expect('text3', 'E: The length of the string is <n>, but it must be less than or equal to 3 characters. Value: <v> | StringLengthExceeded');
        Observer.Expect('text30', 'ok: same as Format');
        Observer.Expect('int', 'ok: same as Format');
        Observer.Verify();
    end;
}
