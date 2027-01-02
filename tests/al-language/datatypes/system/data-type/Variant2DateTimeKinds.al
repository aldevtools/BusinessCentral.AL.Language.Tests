// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-variant2date-method
// Scope: in-scope
// Fixtures used: Assert (60021); own objects below
// Probe: every literal is what a local BC 28.5 service tier returned. Other versions by the corpus CI matrix.
// Facts: Variant2Date and Variant2Time raise InvalidType for every content below. A Report or XmlPort variable cannot be
// stored in a Variant at all: the assignment raises.
// BC versions: 27, 28, 29

table 96063 "PKV Kind Row"
{
    fields
    {
        field(1; "No."; Integer) { }
        field(2; T; Time) { }
        field(3; B; Blob) { }
        field(4; M; Media) { }
        field(5; MS; MediaSet) { }
        field(6; F; TableFilter) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 96063 "PKV Kind Card"
{
    PageType = Card;
    SourceTable = "PKV Kind Row";

    layout
    {
        area(Content)
        {
            field(T; Rec.T) { ApplicationArea = All; }
        }
    }
}

report 96063 "PKV Kind Report"
{
    ProcessingOnly = true;
}

xmlport 96063 "PKV Kind Port"
{
    schema
    {
        textelement(root) { }
    }
}

interface "PKV Kind Shape"
{
    procedure Size(): Integer;
}

codeunit 96063 "PKV Kind Square" implements "PKV Kind Shape"
{
    procedure Size(): Integer
    begin
        exit(1);
    end;
}

enum 96063 "PKV Kind Shapes" implements "PKV Kind Shape"
{
    value(0; Square)
    {
        Implementation = "PKV Kind Shape" = "PKV Kind Square";
    }
}

codeunit 96064 "PKF Variant2Date Kinds"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure Variant2DateTime_Interface_Refused()
    var
        Square: Codeunit "PKV Kind Square";
        Shape: Interface "PKV Kind Shape";
    begin
        Shape := Square;
        AssertBothRefused(Shape);
    end;

    [Test]
    procedure Variant2DateTime_InterfaceFromEnum_Refused()
    var
        Shape: Interface "PKV Kind Shape";
    begin
        Shape := Enum::"PKV Kind Shapes"::Square;
        AssertBothRefused(Shape);
    end;

    [Test]
    procedure Variant2DateTime_Report_NotStored()
    var
        Rep: Report "PKV Kind Report";
        V: Variant;
    begin
        asserterror V := Rep;
        Assert.ExpectedError('The requested operation is not supported.');
    end;

    [Test]
    procedure Variant2DateTime_XmlPort_NotStored()
    var
        Port: XmlPort "PKV Kind Port";
        V: Variant;
    begin
        asserterror V := Port;
        Assert.ExpectedError('The requested operation is not supported.');
    end;

    [Test]
    procedure Variant2DateTime_TestField_Refused()
    var
        Card: TestPage "PKV Kind Card";
    begin
        Card.OpenNew();
        AssertBothRefused(Card.T);
    end;

    [Test]
    procedure Variant2DateTime_RecordRefUnopened_Refused()
    var
        RecRef: RecordRef;
    begin
        AssertBothRefused(RecRef);
    end;

    [Test]
    procedure Variant2DateTime_FieldRefAndKeyRef_Refused()
    var
        RecRef: RecordRef;
        TimeRef: FieldRef;
        IntegerRef: FieldRef;
        Key1: KeyRef;
    begin
        RecRef.Open(Database::"PKV Kind Row");
        TimeRef := RecRef.Field(2);
        AssertBothRefused(TimeRef);
        IntegerRef := RecRef.Field(1);
        AssertBothRefused(IntegerRef);
        Key1 := RecRef.KeyIndex(1);
        AssertBothRefused(Key1);
    end;

    [Test]
    procedure Variant2DateTime_Collections_Refused()
    var
        EmptyList: List of [Integer];
        Dates: List of [Date];
        Map: Dictionary of [Integer, Integer];
        Day: Date;
    begin
        AssertBothRefused(EmptyList);
        Day := 20250615D;
        Dates.Add(Day);
        AssertBothRefused(Dates);
        Map.Add(1, 1);
        AssertBothRefused(Map);
    end;

    [Test]
    procedure Variant2DateTime_Json_Refused()
    var
        JObject: JsonObject;
        JArray: JsonArray;
        JToken: JsonToken;
        Unset: JsonValue;
        DateValue: JsonValue;
        TimeValue: JsonValue;
        Day: Date;
    begin
        AssertBothRefused(JObject);
        AssertBothRefused(JArray);
        AssertBothRefused(JToken);
        AssertBothRefused(Unset);
        Day := 20250615D;
        DateValue.SetValue(Day);
        AssertBothRefused(DateValue);
        TimeValue.SetValue(123000T);
        AssertBothRefused(TimeValue);
    end;

    [Test]
    procedure Variant2DateTime_Streams_Refused()
    var
        Row: Record "PKV Kind Row";
        OutStr: OutStream;
        InStr: InStream;
        FileVar: File;
        Big: BigText;
        Builder: TextBuilder;
    begin
        Row.B.CreateOutStream(OutStr);
        AssertBothRefused(OutStr);
        Row.B.CreateInStream(InStr);
        AssertBothRefused(InStr);
        AssertBothRefused(FileVar);
        AssertBothRefused(Big);
        AssertBothRefused(Builder);
    end;

    [Test]
    procedure Variant2DateTime_SessionObjects_Refused()
    var
        Note: Notification;
        Info: ErrorInfo;
        Filters: FilterPageBuilder;
        Unset: Version;
        Set: Version;
        Module: ModuleInfo;
        Dependency: ModuleDependencyInfo;
        Settings: SessionSettings;
        Headers: HttpHeaders;
        Crumb: Cookie;
    begin
        AssertBothRefused(Note);
        AssertBothRefused(Info);
        AssertBothRefused(Filters);
        AssertBothRefused(Unset);
        Set := Version.Create(1, 2, 3, 4);
        AssertBothRefused(Set);
        AssertBothRefused(Module);
        NavApp.GetCurrentModuleInfo(Module);
        AssertBothRefused(Module);
        AssertBothRefused(Dependency);
        AssertBothRefused(Settings);
        AssertBothRefused(Headers);
        AssertBothRefused(Crumb);
    end;

    [Test]
    procedure Variant2Date_WebServiceActionContext_Refused()
    var
        Context: WebServiceActionContext;
        V: Variant;
        DateResult: Date;
    begin
        V := Context;
        asserterror DateResult := Variant2Date(V);
        Assert.ExpectedError('The supplied object is not of type Microsoft.Dynamics.Nav.Runtime.NavDate.');
        Assert.AreEqual('InvalidType', GetLastErrorCode(), 'Variant2Date error code');
    end;

    [Test]
    procedure Variant2DateTime_Xml_Refused()
    var
        Document: XmlDocument;
        Element: XmlElement;
        UnsetElement: XmlElement;
        Node: XmlNode;
        Attribute: XmlAttribute;
        Attributes: XmlAttributeCollection;
        CData: XmlCData;
        Comment: XmlComment;
        Declaration: XmlDeclaration;
        DocumentType: XmlDocumentType;
        NameTable: XmlNameTable;
        Namespaces: XmlNamespaceManager;
        Nodes: XmlNodeList;
        Instruction: XmlProcessingInstruction;
        TextNode: XmlText;
    begin
        Document := XmlDocument.Create();
        AssertBothRefused(Document);
        AssertBothRefused(UnsetElement);
        Element := XmlElement.Create('a');
        AssertBothRefused(Element);
        Node := Element.AsXmlNode();
        AssertBothRefused(Node);
        AssertBothRefused(Attribute);
        AssertBothRefused(Attributes);
        AssertBothRefused(CData);
        AssertBothRefused(Comment);
        AssertBothRefused(Declaration);
        AssertBothRefused(DocumentType);
        AssertBothRefused(NameTable);
        AssertBothRefused(Namespaces);
        AssertBothRefused(Nodes);
        AssertBothRefused(Instruction);
        AssertBothRefused(TextNode);
    end;

    [Test]
    procedure Variant2DateTime_FieldValues_Refused()
    var
        Row: Record "PKV Kind Row";
    begin
        AssertBothRefused(Row.M);
        AssertBothRefused(Row.MS);
        AssertBothRefused(Row.B);
        AssertBothRefused(Row.F);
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
