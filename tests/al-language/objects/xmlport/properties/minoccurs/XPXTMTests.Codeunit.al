// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-minoccurs-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); table 50001 "ALT Shape 01"; Temp Blob (System Application); own table 96690,
//   xmlports 96691-96693 and 96800-96807, codeunit 96695.
// Probe: from the trial report al-runner 6924: a VariableText port whose table element holds more than field elements, and
//   MinOccurs = Once on a table element nested below another table element (export). Generic shapes, not the reporter's ports.
//   The expected values are what the corpus CI legs (BC 27.5, 28.5, 29.0) returned.
// Area:
//   - VariableText: a table element with a field element and a text element (no children) that OnBeforePassVariable fills, and one with a
//     field attribute before a field element; export of two rows and import of two lines (the rows made, the text element's value);
//   - Xml: a table element H with a nested table element C (MinOccurs = Once, LinkTable = H); export with a child row for each parent, with
//     a parent that has no child row, and import of a document with a parent that has no child element.
//   - VariableText export with text element columns in two table elements (al-runner 6924, a partner port: a header table element
//     MaxOccurs Once with constant text columns and a LinkTable line element whose text columns read the header): header Once or
//     unbounded, text columns in both, the header only or the line only, the line linked, not linked or nested, TableSeparator and
//     FieldDelimiter declared or default, with and without a SetTableView of one header row (XTM_TwoTables*, see the comment there).
// BC versions: 27.5, 28.5, 29.0 (measured by the corpus CI, same values on all three)

table 96690 "LT XTM Child"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; ParentId; Integer) { }
        field(3; Note; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

xmlport 96691 "XP XTM Text Elem"
{
    Direction = Both;
    Format = VariableText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    FieldDelimiter = '<None>';
    FieldSeparator = ',';

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "ALT Shape 01")
            {
                fieldelement(Id; Row.Id) { }
                textelement(Extra)
                {
                    trigger OnBeforePassVariable()
                    begin
                        Extra := 'x' + Format(Row.Id);
                    end;

                    trigger OnAfterAssignVariable()
                    begin
                        Imported += '[' + Extra + ']';
                    end;
                }
            }
        }
    }

    var
        Imported: Text;

    procedure GetImported(): Text
    begin
        exit(Imported);
    end;
}

xmlport 96692 "XP XTM Field Attr"
{
    Direction = Both;
    Format = VariableText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    FieldDelimiter = '<None>';
    FieldSeparator = ',';

    schema
    {
        textelement(Root)
        {
            tableelement(Row; "ALT Shape 01")
            {
                fieldattribute(Name; Row.Name) { }
                fieldelement(Id; Row.Id) { }
            }
        }
    }
}

xmlport 96693 "XP XTM Nested Min Once"
{
    Direction = Both;
    Format = Xml;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(H; "ALT Shape 01")
            {
                fieldelement(Id; H.Id) { }
                tableelement(C; "LT XTM Child")
                {
                    LinkTable = H;
                    LinkFields = ParentId = field(Id);
                    MinOccurs = Once;
                    fieldelement(ChildId; C.Id) { }
                    fieldelement(Note; C.Note) { }
                }
            }
        }
    }
}

codeunit 96695 "XP XTM Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure SeedShapes()
    var
        Shape: Record "ALT Shape 01";
    begin
        Shape.DeleteAll();
        Shape.Id := 1;
        Shape.Name := 'Alpha';
        Shape.Insert();
        Shape.Id := 2;
        Shape.Name := 'Beta';
        Shape.Insert();
    end;

    local procedure ShapesText(): Text
    var
        Shape: Record "ALT Shape 01";
        Result: Text;
    begin
        if Shape.FindSet() then
            repeat
                Result += '[' + Format(Shape.Id) + ' ' + Shape.Name + ']';
            until Shape.Next() = 0;
        exit(Result);
    end;

    local procedure ChildrenText(): Text
    var
        Child: Record "LT XTM Child";
        Result: Text;
    begin
        if Child.FindSet() then
            repeat
                Result += '[' + Format(Child.Id) + ' ' + Format(Child.ParentId) + ' ' + Child.Note + ']';
            until Child.Next() = 0;
        exit(Result);
    end;

    [TryFunction]
    local procedure TryExport(PortId: Integer; var Data: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
    begin
        TempBlob.CreateOutStream(OutS);
        Xmlport.Export(PortId, OutS);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        InS.Read(Data);
    end;

    [TryFunction]
    local procedure TryImportTextElem(Data: Text; var Imported: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        Port: XmlPort "XP XTM Text Elem";
        OutS: OutStream;
        InS: InStream;
    begin
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        OutS.WriteText(Data);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        Port.SetSource(InS);
        Port.Import();
        Imported := Port.GetImported();
    end;

    [TryFunction]
    local procedure TryImport(PortId: Integer; Data: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
    begin
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        OutS.WriteText(Data);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        Xmlport.Import(PortId, InS);
    end;

    [Test]
    procedure XTM_VariableText_TextElementInTableElement()
    var
        Shape: Record "ALT Shape 01";
        Observer: Codeunit "Probe Observer";
        Data: Text;
        Imported: Text;
        Crlf: Text[2];
    begin
        Crlf[1] := 13;
        Crlf[2] := 10;
        SeedShapes();
        Observer.Observe('export', Format(TryExport(Xmlport::"XP XTM Text Elem", Data)));
        Observer.ObserveError('export');
        Observer.Observe('export data', Data);
        Shape.DeleteAll();
        Observer.Observe('import', Format(TryImportTextElem('5,e5' + Crlf + '6,e6', Imported)));
        Observer.ObserveError('import');
        Observer.Observe('import rows', ShapesText());
        Observer.Observe('import extra', Imported);
        Observer.Expect('export', 'Yes');
        Observer.Expect('export|text', '');
        Observer.Expect('export|code', '');
        Observer.Expect('export data', '1,x1\r\n2,x2');
        Observer.Expect('import', 'Yes');
        Observer.Expect('import|text', '');
        Observer.Expect('import|code', '');
        Observer.Expect('import rows', '[5 ][6 ]');
        Observer.Expect('import extra', '[e5][e6]');
        Observer.Verify();
    end;

    [Test]
    procedure XTM_VariableText_FieldAttributeInTableElement()
    var
        Shape: Record "ALT Shape 01";
        Observer: Codeunit "Probe Observer";
        Data: Text;
    begin
        SeedShapes();
        Observer.Observe('export', Format(TryExport(Xmlport::"XP XTM Field Attr", Data)));
        Observer.ObserveError('export');
        Observer.Observe('export data', Data);
        Shape.DeleteAll();
        Observer.Observe('import', Format(TryImport(Xmlport::"XP XTM Field Attr", 'Gamma,7')));
        Observer.ObserveError('import');
        Observer.Observe('import rows', ShapesText());
        Observer.Expect('export', 'Yes');
        Observer.Expect('export|text', '');
        Observer.Expect('export|code', '');
        Observer.Expect('export data', 'Alpha,1\r\nBeta,2');
        Observer.Expect('import', 'Yes');
        Observer.Expect('import|text', '');
        Observer.Expect('import|code', '');
        Observer.Expect('import rows', '[7 Gamma]');
        Observer.Verify();
    end;

    [Test]
    procedure XTM_Xml_NestedTableElementMinOccursOnce()
    var
        Shape: Record "ALT Shape 01";
        Child: Record "LT XTM Child";
        Observer: Codeunit "Probe Observer";
        Data: Text;
    begin
        SeedShapes();
        Child.DeleteAll();
        Child.Id := 10;
        Child.ParentId := 1;
        Child.Note := 'one';
        Child.Insert();
        Observer.Observe('export parent 2 without child', Format(TryExport(Xmlport::"XP XTM Nested Min Once", Data)));
        Observer.ObserveError('export parent 2 without child');
        Observer.Observe('export data 1', Data);
        Child.Id := 20;
        Child.ParentId := 2;
        Child.Note := 'two';
        Child.Insert();
        Data := '';
        Observer.Observe('export every parent with child', Format(TryExport(Xmlport::"XP XTM Nested Min Once", Data)));
        Observer.ObserveError('export every parent with child');
        Observer.Observe('export data 2', Data);
        Shape.DeleteAll();
        Child.DeleteAll();
        Observer.Observe('import parent without child', Format(TryImport(Xmlport::"XP XTM Nested Min Once",
            '<?xml version="1.0" encoding="UTF-8"?><Root><H><Id>3</Id><C><ChildId>30</ChildId><Note>three</Note></C></H><H><Id>4</Id></H></Root>')));
        Observer.ObserveError('import parent without child');
        Observer.Observe('import rows', ShapesText() + ' / ' + ChildrenText());
        Observer.Expect('export parent 2 without child', 'No');
        Observer.Expect('export parent 2 without child|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('export parent 2 without child|code', 'InvalidStreamData');
        Observer.Expect('export data 1', '');
        Observer.Expect('export every parent with child', 'No');
        Observer.Expect('export every parent with child|text', 'Invalid data encountered in stream, unable to read text.');
        Observer.Expect('export every parent with child|code', 'InvalidStreamData');
        Observer.Expect('export data 2', '');
        Observer.Expect('import parent without child', 'No');
        Observer.Expect('import parent without child|text', 'Imported XML cannot validate with the schema: The element ''H'' has incomplete content. List of possible elements expected: ''C''.');
        Observer.Expect('import parent without child|code', 'XmlPortInvalidXml');
        Observer.Expect('import rows', '[3 ] / [30 3 three]');
        Observer.Verify();
    end;

    // XTM_TwoTables*, XTM_TextIn*, XTM_NestedText*: a VariableText export (FieldDelimiter <None>, FieldSeparator ',') whose
    // text element columns sit in two table elements: a header H on "ALT Shape 01" (rows 1 Alpha, 2 Beta, 3 Gamma) and a line C
    // on "LT XTM Child" (rows 10 and 11 of header 1, 20 of header 2; none of header 3) with LinkTable = H. Matrix: header
    // MaxOccurs Once or unbounded; text columns in both elements, in the header only, in the line only; line linked, not
    // linked, nested in the header; TableSeparator <NewLine> or the default; FieldDelimiter <None> or the default; no view or
    // SetTableView of one header row (with and without line rows). Header text columns: HLbl (a constant) and HKey ('h' + Id);
    // line text columns: CKey ('c' + Id) and CHdr (the header element's Name). Each test records whether the export raised,
    // its data and the order of OnAfterGetRecord of both elements (h<Id>; c<Id>;).
    // Measured on BC 27.5, 28.5 and 29.0 (same values on all three).
    local procedure SeedTwoTables()
    var
        Child: Record "LT XTM Child";
        Shape: Record "ALT Shape 01";
    begin
        SeedShapes();
        Shape.Id := 3;
        Shape.Name := 'Gamma';
        Shape.Insert();
        Child.DeleteAll();
        Child.Id := 10;
        Child.ParentId := 1;
        Child.Note := 'one';
        Child.Insert();
        Child.Id := 11;
        Child.ParentId := 1;
        Child.Note := 'uno';
        Child.Insert();
        Child.Id := 20;
        Child.ParentId := 2;
        Child.Note := 'two';
        Child.Insert();
    end;

    [TryFunction]
    local procedure TryExportTwoTables(PortId: Integer; HeaderId: Integer; var Data: Text; var Log: Text)
    var
        Shape: Record "ALT Shape 01";
        TempBlob: Codeunit "Temp Blob";
        P0: XmlPort "XP XTM2 Text Hdr Once";
        P1: XmlPort "XP XTM2 Text Def TableSep";
        P2: XmlPort "XP XTM2 Text Hdr Many";
        P3: XmlPort "XP XTM2 Text In Hdr Only";
        P4: XmlPort "XP XTM2 Text In Line Only";
        P5: XmlPort "XP XTM2 Text Unlinked";
        P6: XmlPort "XP XTM2 Text Nested";
        P7: XmlPort "XP XTM2 Text Def Delimiter";
        OutS: OutStream;
        InS: InStream;
    begin
        if HeaderId <> 0 then
            Shape.SetRange(Id, HeaderId);
        TempBlob.CreateOutStream(OutS);
        // The eight branches are the same five lines; only the xmlport variable differs (an XmlPort variable has one fixed type).
        case PortId of
            Xmlport::"XP XTM2 Text Hdr Once":
                begin
                    if HeaderId <> 0 then
                        P0.SetTableView(Shape);
                    P0.SetDestination(OutS);
                    P0.Export();
                    Log := P0.GetLog();
                end;
            Xmlport::"XP XTM2 Text Def TableSep":
                begin
                    if HeaderId <> 0 then
                        P1.SetTableView(Shape);
                    P1.SetDestination(OutS);
                    P1.Export();
                    Log := P1.GetLog();
                end;
            Xmlport::"XP XTM2 Text Hdr Many":
                begin
                    if HeaderId <> 0 then
                        P2.SetTableView(Shape);
                    P2.SetDestination(OutS);
                    P2.Export();
                    Log := P2.GetLog();
                end;
            Xmlport::"XP XTM2 Text In Hdr Only":
                begin
                    if HeaderId <> 0 then
                        P3.SetTableView(Shape);
                    P3.SetDestination(OutS);
                    P3.Export();
                    Log := P3.GetLog();
                end;
            Xmlport::"XP XTM2 Text In Line Only":
                begin
                    if HeaderId <> 0 then
                        P4.SetTableView(Shape);
                    P4.SetDestination(OutS);
                    P4.Export();
                    Log := P4.GetLog();
                end;
            Xmlport::"XP XTM2 Text Unlinked":
                begin
                    if HeaderId <> 0 then
                        P5.SetTableView(Shape);
                    P5.SetDestination(OutS);
                    P5.Export();
                    Log := P5.GetLog();
                end;
            Xmlport::"XP XTM2 Text Nested":
                begin
                    if HeaderId <> 0 then
                        P6.SetTableView(Shape);
                    P6.SetDestination(OutS);
                    P6.Export();
                    Log := P6.GetLog();
                end;
            Xmlport::"XP XTM2 Text Def Delimiter":
                begin
                    if HeaderId <> 0 then
                        P7.SetTableView(Shape);
                    P7.SetDestination(OutS);
                    P7.Export();
                    Log := P7.GetLog();
                end;
        end;
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        InS.Read(Data);
    end;

    [Test]
    procedure XTM_TwoTablesText_HeaderOnce_ViewOneHeader()
    // CLAIM: a VariableText export of a header table element (MaxOccurs Once) and a LinkTable line table element, both with only text element columns, writes these rows for a header view of one row.
    var
        Observer: Codeunit "Probe Observer";
        Data: Text;
        Log: Text;
    begin
        SeedTwoTables();
        Observer.Observe('export', Format(TryExportTwoTables(Xmlport::"XP XTM2 Text Hdr Once", 1, Data, Log)));
        Observer.ObserveError('export');
        Observer.Observe('export data', Data);
        Observer.Observe('export log', Log);
        Observer.Expect('export', 'Yes');
        Observer.Expect('export|text', '');
        Observer.Expect('export|code', '');
        Observer.Expect('export data', 'HL,h1\r\nc10,Alpha\r\nc11,Alpha');
        Observer.Expect('export log', 'h1;c10;c11;');
        Observer.Verify();
    end;

    [Test]
    procedure XTM_TwoTablesText_HeaderOnce_ViewHeaderWithoutLines()
    // CLAIM: the same port with a header view whose row has no line rows writes this.
    var
        Observer: Codeunit "Probe Observer";
        Data: Text;
        Log: Text;
    begin
        SeedTwoTables();
        Observer.Observe('export', Format(TryExportTwoTables(Xmlport::"XP XTM2 Text Hdr Once", 3, Data, Log)));
        Observer.ObserveError('export');
        Observer.Observe('export data', Data);
        Observer.Observe('export log', Log);
        Observer.Expect('export', 'Yes');
        Observer.Expect('export|text', '');
        Observer.Expect('export|code', '');
        Observer.Expect('export data', 'HL,h3');
        Observer.Expect('export log', 'h3;');
        Observer.Verify();
    end;

    [Test]
    procedure XTM_TwoTablesText_HeaderOnce_NoView()
    // CLAIM: the same port with three header rows and no view writes this (MaxOccurs Once on the header).
    var
        Observer: Codeunit "Probe Observer";
        Data: Text;
        Log: Text;
    begin
        SeedTwoTables();
        Observer.Observe('export', Format(TryExportTwoTables(Xmlport::"XP XTM2 Text Hdr Once", 0, Data, Log)));
        Observer.ObserveError('export');
        Observer.Observe('export data', Data);
        Observer.Observe('export log', Log);
        Observer.Expect('export', 'Yes');
        Observer.Expect('export|text', '');
        Observer.Expect('export|code', '');
        Observer.Expect('export data', 'HL,h1\r\nc20,Beta');
        Observer.Expect('export log', 'h1;c20;');
        Observer.Verify();
    end;

    [Test]
    procedure XTM_TwoTablesText_DefaultTableSeparator_ViewOneHeader()
    // CLAIM: the same shape with no TableSeparator declared writes this for a header view of one row.
    var
        Observer: Codeunit "Probe Observer";
        Data: Text;
        Log: Text;
    begin
        SeedTwoTables();
        Observer.Observe('export', Format(TryExportTwoTables(Xmlport::"XP XTM2 Text Def TableSep", 1, Data, Log)));
        Observer.ObserveError('export');
        Observer.Observe('export data', Data);
        Observer.Observe('export log', Log);
        Observer.Expect('export', 'Yes');
        Observer.Expect('export|text', '');
        Observer.Expect('export|code', '');
        Observer.Expect('export data', 'HL,h1\r\n\r\nc10,Alpha\r\nc11,Alpha');
        Observer.Expect('export log', 'h1;c10;c11;');
        Observer.Verify();
    end;

    [Test]
    procedure XTM_TwoTablesText_HeaderUnbounded_NoView()
    // CLAIM: the same shape with an unbounded header table element and three header rows writes this.
    var
        Observer: Codeunit "Probe Observer";
        Data: Text;
        Log: Text;
    begin
        SeedTwoTables();
        Observer.Observe('export', Format(TryExportTwoTables(Xmlport::"XP XTM2 Text Hdr Many", 0, Data, Log)));
        Observer.ObserveError('export');
        Observer.Observe('export data', Data);
        Observer.Observe('export log', Log);
        Observer.Expect('export', 'Yes');
        Observer.Expect('export|text', '');
        Observer.Expect('export|code', '');
        Observer.Expect('export data', 'HL,h1\r\nHL,h2\r\nHL,h3');
        Observer.Expect('export log', 'h1;h2;h3;');
        Observer.Verify();
    end;

    [Test]
    procedure XTM_TextInHeaderOnly_ViewOneHeader()
    // CLAIM: text element columns in the header table element and field elements in the LinkTable line element write this.
    var
        Observer: Codeunit "Probe Observer";
        Data: Text;
        Log: Text;
    begin
        SeedTwoTables();
        Observer.Observe('export', Format(TryExportTwoTables(Xmlport::"XP XTM2 Text In Hdr Only", 1, Data, Log)));
        Observer.ObserveError('export');
        Observer.Observe('export data', Data);
        Observer.Observe('export log', Log);
        Observer.Expect('export', 'Yes');
        Observer.Expect('export|text', '');
        Observer.Expect('export|code', '');
        Observer.Expect('export data', 'HL,h1\r\n10,one\r\n11,uno');
        Observer.Expect('export log', 'h1;c10;c11;');
        Observer.Verify();
    end;

    [Test]
    procedure XTM_TextInLineOnly_ViewOneHeader()
    // CLAIM: field elements in the header table element and text element columns in the LinkTable line element write this.
    var
        Observer: Codeunit "Probe Observer";
        Data: Text;
        Log: Text;
    begin
        SeedTwoTables();
        Observer.Observe('export', Format(TryExportTwoTables(Xmlport::"XP XTM2 Text In Line Only", 1, Data, Log)));
        Observer.ObserveError('export');
        Observer.Observe('export data', Data);
        Observer.Observe('export log', Log);
        Observer.Expect('export', 'Yes');
        Observer.Expect('export|text', '');
        Observer.Expect('export|code', '');
        Observer.Expect('export data', '1,Alpha\r\nc10,Alpha\r\nc11,Alpha');
        Observer.Expect('export log', 'h1;c10;c11;');
        Observer.Verify();
    end;

    [Test]
    procedure XTM_TwoTablesText_LineNotLinked_ViewOneHeader()
    // CLAIM: text element columns in a header table element and a line table element without LinkTable write this.
    var
        Observer: Codeunit "Probe Observer";
        Data: Text;
        Log: Text;
    begin
        SeedTwoTables();
        Observer.Observe('export', Format(TryExportTwoTables(Xmlport::"XP XTM2 Text Unlinked", 1, Data, Log)));
        Observer.ObserveError('export');
        Observer.Observe('export data', Data);
        Observer.Observe('export log', Log);
        Observer.Expect('export', 'Yes');
        Observer.Expect('export|text', '');
        Observer.Expect('export|code', '');
        Observer.Expect('export data', 'HL,h1\r\nc10,Alpha\r\nc11,Alpha\r\nc20,Alpha');
        Observer.Expect('export log', 'h1;c10;c11;c20;');
        Observer.Verify();
    end;

    [Test]
    procedure XTM_NestedText_NoView()
    // CLAIM: text element columns in a header table element and in a LinkTable line table element nested in it write this.
    var
        Observer: Codeunit "Probe Observer";
        Data: Text;
        Log: Text;
    begin
        SeedTwoTables();
        Observer.Observe('export', Format(TryExportTwoTables(Xmlport::"XP XTM2 Text Nested", 0, Data, Log)));
        Observer.ObserveError('export');
        Observer.Observe('export data', Data);
        Observer.Observe('export log', Log);
        Observer.Expect('export', 'Yes');
        Observer.Expect('export|text', '');
        Observer.Expect('export|code', '');
        Observer.Expect('export data', 'HL,h1,c10,Alpha\r\nc11,Alpha\r\n\r\nHL,h2,c20,Beta\r\n\r\nHL,h3,\r\n');
        Observer.Expect('export log', 'h1;c10;c11;h2;c20;h3;');
        Observer.Verify();
    end;

    [Test]
    procedure XTM_TwoTablesText_DefaultDelimiter_ViewOneHeader()
    // CLAIM: the header Once and LinkTable line shape with the default FieldDelimiter writes this for a header view of one row.
    var
        Observer: Codeunit "Probe Observer";
        Data: Text;
        Log: Text;
    begin
        SeedTwoTables();
        Observer.Observe('export', Format(TryExportTwoTables(Xmlport::"XP XTM2 Text Def Delimiter", 1, Data, Log)));
        Observer.ObserveError('export');
        Observer.Observe('export data', Data);
        Observer.Observe('export log', Log);
        Observer.Expect('export', 'Yes');
        Observer.Expect('export|text', '');
        Observer.Expect('export|code', '');
        Observer.Expect('export data', '"HL","h1"\r\n"c10","Alpha"\r\n"c11","Alpha"');
        Observer.Expect('export log', 'h1;c10;c11;');
        Observer.Verify();
    end;
}

xmlport 96800 "XP XTM2 Text Hdr Once"
{
    // local object: the schema of this port (table elements, text element columns, separators) is what is under test.
    Direction = Export;
    Format = VariableText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    FieldDelimiter = '<None>';
    FieldSeparator = ',';
    TableSeparator = '<NewLine>';

    schema
    {
        textelement(Root)
        {
            tableelement(H; "ALT Shape 01")
            {
                MaxOccurs = Once;
                textelement(HLbl)
                {
                    trigger OnBeforePassVariable()
                    begin
                        HLbl := 'HL';
                    end;
                }
                textelement(HKey)
                {
                    trigger OnBeforePassVariable()
                    begin
                        HKey := 'h' + Format(H.Id);
                    end;
                }

                trigger OnAfterGetRecord()
                begin
                    Log += 'h' + Format(H.Id) + ';';
                end;
            }
            tableelement(C; "LT XTM Child")
            {
                LinkTable = H;
                LinkFields = ParentId = field(Id);
                textelement(CKey)
                {
                    trigger OnBeforePassVariable()
                    begin
                        CKey := 'c' + Format(C.Id);
                    end;
                }
                textelement(CHdr)
                {
                    trigger OnBeforePassVariable()
                    begin
                        CHdr := H.Name;
                    end;
                }

                trigger OnAfterGetRecord()
                begin
                    Log += 'c' + Format(C.Id) + ';';
                end;
            }
        }
    }

    var
        Log: Text;

    procedure GetLog(): Text
    begin
        exit(Log);
    end;
}

xmlport 96801 "XP XTM2 Text Def TableSep"
{
    // local object: the schema of this port (table elements, text element columns, separators) is what is under test.
    Direction = Export;
    Format = VariableText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    FieldDelimiter = '<None>';
    FieldSeparator = ',';

    schema
    {
        textelement(Root)
        {
            tableelement(H; "ALT Shape 01")
            {
                MaxOccurs = Once;
                textelement(HLbl)
                {
                    trigger OnBeforePassVariable()
                    begin
                        HLbl := 'HL';
                    end;
                }
                textelement(HKey)
                {
                    trigger OnBeforePassVariable()
                    begin
                        HKey := 'h' + Format(H.Id);
                    end;
                }

                trigger OnAfterGetRecord()
                begin
                    Log += 'h' + Format(H.Id) + ';';
                end;
            }
            tableelement(C; "LT XTM Child")
            {
                LinkTable = H;
                LinkFields = ParentId = field(Id);
                textelement(CKey)
                {
                    trigger OnBeforePassVariable()
                    begin
                        CKey := 'c' + Format(C.Id);
                    end;
                }
                textelement(CHdr)
                {
                    trigger OnBeforePassVariable()
                    begin
                        CHdr := H.Name;
                    end;
                }

                trigger OnAfterGetRecord()
                begin
                    Log += 'c' + Format(C.Id) + ';';
                end;
            }
        }
    }

    var
        Log: Text;

    procedure GetLog(): Text
    begin
        exit(Log);
    end;
}

xmlport 96802 "XP XTM2 Text Hdr Many"
{
    // local object: the schema of this port (table elements, text element columns, separators) is what is under test.
    Direction = Export;
    Format = VariableText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    FieldDelimiter = '<None>';
    FieldSeparator = ',';
    TableSeparator = '<NewLine>';

    schema
    {
        textelement(Root)
        {
            tableelement(H; "ALT Shape 01")
            {
                textelement(HLbl)
                {
                    trigger OnBeforePassVariable()
                    begin
                        HLbl := 'HL';
                    end;
                }
                textelement(HKey)
                {
                    trigger OnBeforePassVariable()
                    begin
                        HKey := 'h' + Format(H.Id);
                    end;
                }

                trigger OnAfterGetRecord()
                begin
                    Log += 'h' + Format(H.Id) + ';';
                end;
            }
            tableelement(C; "LT XTM Child")
            {
                LinkTable = H;
                LinkFields = ParentId = field(Id);
                textelement(CKey)
                {
                    trigger OnBeforePassVariable()
                    begin
                        CKey := 'c' + Format(C.Id);
                    end;
                }
                textelement(CHdr)
                {
                    trigger OnBeforePassVariable()
                    begin
                        CHdr := H.Name;
                    end;
                }

                trigger OnAfterGetRecord()
                begin
                    Log += 'c' + Format(C.Id) + ';';
                end;
            }
        }
    }

    var
        Log: Text;

    procedure GetLog(): Text
    begin
        exit(Log);
    end;
}

xmlport 96803 "XP XTM2 Text In Hdr Only"
{
    // local object: the schema of this port (table elements, text element columns, separators) is what is under test.
    Direction = Export;
    Format = VariableText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    FieldDelimiter = '<None>';
    FieldSeparator = ',';
    TableSeparator = '<NewLine>';

    schema
    {
        textelement(Root)
        {
            tableelement(H; "ALT Shape 01")
            {
                MaxOccurs = Once;
                textelement(HLbl)
                {
                    trigger OnBeforePassVariable()
                    begin
                        HLbl := 'HL';
                    end;
                }
                textelement(HKey)
                {
                    trigger OnBeforePassVariable()
                    begin
                        HKey := 'h' + Format(H.Id);
                    end;
                }

                trigger OnAfterGetRecord()
                begin
                    Log += 'h' + Format(H.Id) + ';';
                end;
            }
            tableelement(C; "LT XTM Child")
            {
                LinkTable = H;
                LinkFields = ParentId = field(Id);
                fieldelement(CId; C.Id) { }
                fieldelement(Note; C.Note) { }

                trigger OnAfterGetRecord()
                begin
                    Log += 'c' + Format(C.Id) + ';';
                end;
            }
        }
    }

    var
        Log: Text;

    procedure GetLog(): Text
    begin
        exit(Log);
    end;
}

xmlport 96804 "XP XTM2 Text In Line Only"
{
    // local object: the schema of this port (table elements, text element columns, separators) is what is under test.
    Direction = Export;
    Format = VariableText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    FieldDelimiter = '<None>';
    FieldSeparator = ',';
    TableSeparator = '<NewLine>';

    schema
    {
        textelement(Root)
        {
            tableelement(H; "ALT Shape 01")
            {
                MaxOccurs = Once;
                fieldelement(Id; H.Id) { }
                fieldelement(Name; H.Name) { }

                trigger OnAfterGetRecord()
                begin
                    Log += 'h' + Format(H.Id) + ';';
                end;
            }
            tableelement(C; "LT XTM Child")
            {
                LinkTable = H;
                LinkFields = ParentId = field(Id);
                textelement(CKey)
                {
                    trigger OnBeforePassVariable()
                    begin
                        CKey := 'c' + Format(C.Id);
                    end;
                }
                textelement(CHdr)
                {
                    trigger OnBeforePassVariable()
                    begin
                        CHdr := H.Name;
                    end;
                }

                trigger OnAfterGetRecord()
                begin
                    Log += 'c' + Format(C.Id) + ';';
                end;
            }
        }
    }

    var
        Log: Text;

    procedure GetLog(): Text
    begin
        exit(Log);
    end;
}

xmlport 96805 "XP XTM2 Text Unlinked"
{
    // local object: the schema of this port (table elements, text element columns, separators) is what is under test.
    Direction = Export;
    Format = VariableText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    FieldDelimiter = '<None>';
    FieldSeparator = ',';
    TableSeparator = '<NewLine>';

    schema
    {
        textelement(Root)
        {
            tableelement(H; "ALT Shape 01")
            {
                MaxOccurs = Once;
                textelement(HLbl)
                {
                    trigger OnBeforePassVariable()
                    begin
                        HLbl := 'HL';
                    end;
                }
                textelement(HKey)
                {
                    trigger OnBeforePassVariable()
                    begin
                        HKey := 'h' + Format(H.Id);
                    end;
                }

                trigger OnAfterGetRecord()
                begin
                    Log += 'h' + Format(H.Id) + ';';
                end;
            }
            tableelement(C; "LT XTM Child")
            {
                textelement(CKey)
                {
                    trigger OnBeforePassVariable()
                    begin
                        CKey := 'c' + Format(C.Id);
                    end;
                }
                textelement(CHdr)
                {
                    trigger OnBeforePassVariable()
                    begin
                        CHdr := H.Name;
                    end;
                }

                trigger OnAfterGetRecord()
                begin
                    Log += 'c' + Format(C.Id) + ';';
                end;
            }
        }
    }

    var
        Log: Text;

    procedure GetLog(): Text
    begin
        exit(Log);
    end;
}

xmlport 96806 "XP XTM2 Text Nested"
{
    // local object: the schema of this port (table elements, text element columns, separators) is what is under test.
    Direction = Export;
    Format = VariableText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    FieldDelimiter = '<None>';
    FieldSeparator = ',';
    TableSeparator = '<NewLine>';

    schema
    {
        textelement(Root)
        {
            tableelement(H; "ALT Shape 01")
            {
                textelement(HLbl)
                {
                    trigger OnBeforePassVariable()
                    begin
                        HLbl := 'HL';
                    end;
                }
                textelement(HKey)
                {
                    trigger OnBeforePassVariable()
                    begin
                        HKey := 'h' + Format(H.Id);
                    end;
                }
                tableelement(C; "LT XTM Child")
                {
                    LinkTable = H;
                    LinkFields = ParentId = field(Id);
                    MinOccurs = Zero;
                    textelement(CKey)
                    {
                        trigger OnBeforePassVariable()
                        begin
                            CKey := 'c' + Format(C.Id);
                        end;
                    }
                    textelement(CHdr)
                    {
                        trigger OnBeforePassVariable()
                        begin
                            CHdr := H.Name;
                        end;
                    }

                    trigger OnAfterGetRecord()
                    begin
                        Log += 'c' + Format(C.Id) + ';';
                    end;
                }

                trigger OnAfterGetRecord()
                begin
                    Log += 'h' + Format(H.Id) + ';';
                end;
            }
        }
    }

    var
        Log: Text;

    procedure GetLog(): Text
    begin
        exit(Log);
    end;
}

xmlport 96807 "XP XTM2 Text Def Delimiter"
{
    // local object: the schema of this port (table elements, text element columns, separators) is what is under test.
    Direction = Export;
    Format = VariableText;
    UseRequestPage = false;
    TextEncoding = UTF8;
    FieldSeparator = ',';
    TableSeparator = '<NewLine>';

    schema
    {
        textelement(Root)
        {
            tableelement(H; "ALT Shape 01")
            {
                MaxOccurs = Once;
                textelement(HLbl)
                {
                    trigger OnBeforePassVariable()
                    begin
                        HLbl := 'HL';
                    end;
                }
                textelement(HKey)
                {
                    trigger OnBeforePassVariable()
                    begin
                        HKey := 'h' + Format(H.Id);
                    end;
                }

                trigger OnAfterGetRecord()
                begin
                    Log += 'h' + Format(H.Id) + ';';
                end;
            }
            tableelement(C; "LT XTM Child")
            {
                LinkTable = H;
                LinkFields = ParentId = field(Id);
                textelement(CKey)
                {
                    trigger OnBeforePassVariable()
                    begin
                        CKey := 'c' + Format(C.Id);
                    end;
                }
                textelement(CHdr)
                {
                    trigger OnBeforePassVariable()
                    begin
                        CHdr := H.Name;
                    end;
                }

                trigger OnAfterGetRecord()
                begin
                    Log += 'c' + Format(C.Id) + ';';
                end;
            }
        }
    }

    var
        Log: Text;

    procedure GetLog(): Text
    begin
        exit(Log);
    end;
}
