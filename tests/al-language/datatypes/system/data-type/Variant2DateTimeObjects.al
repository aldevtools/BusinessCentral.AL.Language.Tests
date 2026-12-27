// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-variant2date-method
// Scope: in-scope
// Fixtures used: Assert (60021); own objects below
// Probe: measured on local BC 28.5 and 29.0 service tiers; every literal is what both produced. Other versions by the corpus CI matrix.
// Facts: Variant2Date and Variant2Time raise InvalidType for an Option, Enum, Char, Byte, Guid, Label, Record, RecordRef or Codeunit
// content and for an unassigned Variant.
// BC versions: 27, 28, 29

enum 96507 "PKV Kind"
{
    value(0; Plain) { }
    value(1; Paren) { }
}

table 96507 "PKV Object Row"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; OptC; Option)
        {
            OptionMembers = M0,M1,M2;
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 96512 "PKV Empty"
{
}

codeunit 96511 "PKF Variant2Date Objects"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Variant2DateTime_Option_Refused()
    var
        Row: Record "PKV Object Row";
        V: Variant;
    begin
        Row.OptC := Row.OptC::M1;
        V := Row.OptC;
        AssertBothRefused(V);
    end;

    [Test]
    procedure Variant2DateTime_Enum_Refused()
    var
        Kind: Enum "PKV Kind";
        V: Variant;
    begin
        Kind := Kind::Paren;
        V := Kind;
        AssertBothRefused(V);
    end;

    [Test]
    procedure Variant2DateTime_Char_Refused()
    var
        C: Char;
        V: Variant;
    begin
        C := 'a';
        V := C;
        AssertBothRefused(V);
    end;

    [Test]
    procedure Variant2DateTime_Byte_Refused()
    var
        B: Byte;
        V: Variant;
    begin
        B := 7;
        V := B;
        AssertBothRefused(V);
    end;

    [Test]
    procedure Variant2DateTime_Guid_Refused()
    var
        G: Guid;
        V: Variant;
    begin
        V := G;
        AssertBothRefused(V);
    end;

    [Test]
    procedure Variant2DateTime_Label_Refused()
    var
        V: Variant;
        DateLbl: Label '2025-06-15', Locked = true;
    begin
        V := DateLbl;
        AssertBothRefused(V);
    end;

    [Test]
    procedure Variant2DateTime_Record_Refused()
    var
        Row: Record "PKV Object Row";
        V: Variant;
    begin
        V := Row;
        AssertBothRefused(V);
    end;

    [Test]
    procedure Variant2DateTime_RecordRef_Refused()
    var
        RecRef: RecordRef;
        V: Variant;
    begin
        RecRef.Open(Database::"PKV Object Row");
        V := RecRef;
        AssertBothRefused(V);
    end;

    [Test]
    procedure Variant2DateTime_Codeunit_Refused()
    var
        EmptyUnit: Codeunit "PKV Empty";
        V: Variant;
    begin
        V := EmptyUnit;
        AssertBothRefused(V);
    end;

    [Test]
    procedure Variant2DateTime_Unassigned_Refused()
    var
        V: Variant;
    begin
        AssertBothRefused(V);
    end;

    local procedure AssertBothRefused(V: Variant)
    var
        DateResult: Date;
        TimeResult: Time;
    begin
        asserterror DateResult := Variant2Date(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavDate.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'Variant2Date error code');
        asserterror TimeResult := Variant2Time(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavTime.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'Variant2Time error code');
    end;
}
