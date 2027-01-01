// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-format-joker-integer-text-method
// Scope: in-scope
// Fixtures used: Assert.
// Format with a Length and a <Number> or <Text> element of a value declared FieldClass raises; an Option with the
// same member names gives a value.

// local object: a FlowField whose FieldRef.Class is read, and an Option with the FieldClass member names.
table 68616 "FCL Row"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Opt; Option) { OptionMembers = Normal,FlowField,FlowFilter; }
        field(3; Look; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = count("FCL Row");
        }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

codeunit 68616 "FCL FieldClass Length Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    local procedure RaisesEverywhere(Value: Variant)
    var
        Elements: List of [Text];
        Lengths: List of [Integer];
        Element: Text;
        Length: Integer;
        Result: Text;
    begin
        Elements.AddRange('<Number>', '<Number,3>', '<Text>', '<Text,3>');
        Lengths.AddRange(10, 1, 0, -1, -10);
        foreach Element in Elements do
            foreach Length in Lengths do begin
                ClearLastError();
                asserterror Result := Format(Value, Length, Element);
                Assert.ExpectedErrorCode('InvalidFormatString');
                Assert.ExpectedError(Element);
            end;
    end;

    [Test]
    procedure System_Format_FieldClassLiteralAndVariableWithLength_Raises()
    // CLAIM: <Number>, <Number,3>, <Text> and <Text,3> of a FieldClass literal or variable raise InvalidFormatString at the Lengths 10, 1, 0, -1 and -10.
    var
        Class: FieldClass;
    begin
        RaisesEverywhere(FieldClass::FlowField);
        Class := Class::FlowFilter;
        RaisesEverywhere(Class);
    end;

    [Test]
    procedure System_Format_FieldRefClassWithLength_Raises()
    // CLAIM: the same four element strings raise InvalidFormatString for FieldRef.Class, also held in a Variant, at the same five Lengths.
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Value: Variant;
    begin
        RecRef.Open(Database::"FCL Row");
        FldRef := RecRef.Field(3);
        RaisesEverywhere(FldRef.Class);
        Value := FldRef.Class;
        RaisesEverywhere(Value);
    end;

    [Test]
    procedure System_Format_OptionWithFieldClassMembersWithLength_GivesTheValue()
    // CLAIM: an Option with the members Normal, FlowField, FlowFilter gives a padded or cut value for the same element strings and Lengths.
    var
        Row: Record "FCL Row";
    begin
        Row.Opt := Row.Opt::FlowField;
        Assert.AreEqual('[1         ][1][1][1][1]', AllLengths(Row.Opt, '<Number>'), '<Number>');
        Assert.AreEqual('[1         ][1][1  ][1][1  ]', AllLengths(Row.Opt, '<Number,3>'), '<Number,3>');
        Assert.AreEqual('[FlowField ][F][FlowField][F][FlowField]', AllLengths(Row.Opt, '<Text>'), '<Text>');
        Assert.AreEqual('[Flo       ][F][Flo][F][Flo]', AllLengths(Row.Opt, '<Text,3>'), '<Text,3>');
    end;

    [Test]
    procedure System_Format_FieldClassWithLengthAndNoElement_PadsOrCuts()
    // CLAIM: without an element string, Format of a FieldClass value pads or cuts the member name at the Lengths 10, 1, -1 and -10.
    var
        Class: FieldClass;
    begin
        Class := Class::FlowField;
        Assert.AreEqual('FlowField |F|F|FlowField',
            Format(Class, 10) + '|' + Format(Class, 1) + '|' + Format(Class, -1) + '|' + Format(Class, -10), 'no element');
    end;

    local procedure AllLengths(Value: Variant; Element: Text): Text
    begin
        exit('[' + Format(Value, 10, Element) + '][' + Format(Value, 1, Element) + '][' + Format(Value, 0, Element) + '][' +
            Format(Value, -1, Element) + '][' + Format(Value, -10, Element) + ']');
    end;
}
