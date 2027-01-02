// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-format-joker-integer-text-method
// Scope: in-scope
// Fixtures used: Assert.
// Format with a Length and a <Number> or <Text> element of a value declared FieldClass raises; an Option with the
// same member names gives a value.
// Related: FormatOfVariable_Default in language/types/SoEvaluateSystemOptions.al asserts InvalidFormatString for Format(V, 0, '<Text>')
// of a FieldClass variable holding Normal.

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

    [Test]
    procedure System_Format_FieldClassLiteralWithLength_Raises()
    // CLAIM: <Number>, <Number,3>, <Text> and <Text,3> of a FieldClass literal raise InvalidFormatString at the Lengths 10, 1, 0, -1 and -10.
    var
        Element: Text;
        Length: Integer;
        Result: Text;
    begin
        Initialize();
        foreach Element in ElementStrings() do
            foreach Length in FormatLengths() do begin
                ClearLastError();
                asserterror Result := Format(FieldClass::FlowField, Length, Element);
                VerifyRefused(Element);
            end;
    end;

    [Test]
    procedure System_Format_FieldClassVariableWithLength_Raises()
    // CLAIM: the same four element strings raise InvalidFormatString for a FieldClass variable at the same five Lengths.
    var
        Class: FieldClass;
        Element: Text;
        Length: Integer;
        Result: Text;
    begin
        Initialize();
        Class := Class::FlowFilter;
        foreach Element in ElementStrings() do
            foreach Length in FormatLengths() do begin
                ClearLastError();
                asserterror Result := Format(Class, Length, Element);
                VerifyRefused(Element);
            end;
    end;

    [Test]
    procedure System_Format_FieldRefClassWithLength_Raises()
    // CLAIM: the same four element strings raise InvalidFormatString for FieldRef.Class at the same five Lengths.
    var
        RecRef: RecordRef;
        FldRef: FieldRef;
        Element: Text;
        Length: Integer;
        Result: Text;
    begin
        Initialize();
        RecRef.Open(Database::"FCL Row");
        FldRef := RecRef.Field(3);
        foreach Element in ElementStrings() do
            foreach Length in FormatLengths() do begin
                ClearLastError();
                asserterror Result := Format(FldRef.Class, Length, Element);
                VerifyRefused(Element);
            end;
    end;

    [Test]
    procedure System_Format_FieldClassInVariantWithLength_Raises()
    // CLAIM: a Variant holding a FieldClass variable or FieldRef.Class raises InvalidFormatString for the same element strings and Lengths.
    var
        Class: FieldClass;
        RecRef: RecordRef;
        FldRef: FieldRef;
        FromVariable: Variant;
        FromFieldRef: Variant;
        Element: Text;
        Length: Integer;
        Result: Text;
    begin
        Initialize();
        Class := Class::FlowFilter;
        FromVariable := Class;
        RecRef.Open(Database::"FCL Row");
        FldRef := RecRef.Field(3);
        FromFieldRef := FldRef.Class;
        foreach Element in ElementStrings() do
            foreach Length in FormatLengths() do begin
                ClearLastError();
                asserterror Result := Format(FromVariable, Length, Element);
                VerifyRefused(Element);
                ClearLastError();
                asserterror Result := Format(FromFieldRef, Length, Element);
                VerifyRefused(Element);
            end;
    end;

    [Test]
    procedure System_Format_OptionWithFieldClassMembersWithLength_GivesTheValue()
    // CLAIM: an Option with the members Normal, FlowField, FlowFilter gives a padded or cut value for the same element strings and Lengths.
    var
        Row: Record "FCL Row";
    begin
        Initialize();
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
        Initialize();
        Class := Class::FlowField;
        Assert.AreEqual('FlowField |F|F|FlowField',
            Format(Class, 10) + '|' + Format(Class, 1) + '|' + Format(Class, -1) + '|' + Format(Class, -10), 'no element');
    end;

    local procedure Initialize()
    var
        Row: Record "FCL Row";
    begin
        Row.DeleteAll();
    end;

    local procedure ElementStrings() Elements: List of [Text]
    begin
        Elements.AddRange('<Number>', '<Number,3>', '<Text>', '<Text,3>');
    end;

    local procedure FormatLengths() Lengths: List of [Integer]
    begin
        Lengths.AddRange(10, 1, 0, -1, -10);
    end;

    local procedure VerifyRefused(Element: Text)
    begin
        Assert.ExpectedErrorCode('InvalidFormatString');
        Assert.ExpectedError(Element);
    end;

    local procedure AllLengths(Value: Option Normal,FlowField,FlowFilter; Element: Text): Text
    begin
        exit('[' + Format(Value, 10, Element) + '][' + Format(Value, 1, Element) + '][' + Format(Value, 0, Element) + '][' +
            Format(Value, -1, Element) + '][' + Format(Value, -10, Element) + ']');
    end;
}
