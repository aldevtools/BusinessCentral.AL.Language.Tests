// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlport/xmlport-break-method
// Scope: in-scope
// Fixtures used: self-contained table 75542, codeunits 75543 (log and settings), 75544 (runner) and 75546 (tests), xmlport 75545; Probe Observer 69160 (support app); Temp Blob of the System Application
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers; every literal asserted below is what those tiers produced (all three gave identical values for every test).
// Facts: XmlPort import (Direction = Import, Format = Xml, one table element with two field elements) where currXMLport.Break() is called from the table element's
//   OnBeforeInsertRecord (row N of the document) or from OnAfterInsertRecord, and the rows after row N are not clean. Each cell runs the import through
//   Codeunit.Run, then records the Boolean result, GetLastErrorText, the rows left in the table, and a trigger log (B before, T table OnInsert, A after).
//   Variants of the bad rows: 1 undeclared attribute, 2 and 3 element name that differs in case or in one letter, 4 foreign namespace prefix on the row,
//   5 extra child element, 6 missing field element, 7 element nested in a field, 8 text child in the row, 9 clean rows, 10 value too long for the field,
//   11 empty field element, 12 duplicate key. Break at row 1, 2 and 5 of 3 or 10 rows, and only the last row bad.
//   Malformed tails (the XML parser, not the schema, finds the error): 10 of the 23 tests, one per tail. Each of these 10 tail tests has Break from OnBeforeInsertRecord at row 1 of 3 and of 10 rows and at row 5 of 10,
//   Break from OnAfterInsertRecord at row 1 and 5 of 10, and a control without Break. The tails:
//   - end tag that does not match, in the last row (mm_last) or in the row after the Break row (mm_next)
//   - element not closed (unc_last)
//   - document truncated in the last row (trunc_last) or in the row after the Break row (trunc_next)
//   - root end tag missing (noroot)
//   - text after the root end tag (text_after)
//   - a second root element (root_after)
//   - controls that are well formed: a comment (comment_after) and blanks (ws_after) after the root end tag
//   Controls without Break (BreakNo 99): the 10/5 document of every tail; the 10/1 document of mm_next and trunc_next; the 3/1 document of variants 10, 11 and 12.
// Results: Break stops the inserts but not the scan of the document. The import keeps reading the rest of the document after Break and validates it against the
//   schema: a schema error in any later row (variants 1 to 8) raises (result No, the schema message of that row) and rolls back every row of the import, including
//   the rows inserted before the Break; this holds when only the last row is bad and when Break is called from OnAfterInsertRecord. Without a schema error the
//   import ends with Yes: with Break from OnBeforeInsertRecord of row N the rows before N are stored, row N is not stored and no later trigger runs; with Break from
//   OnAfterInsertRecord row N is stored. Errors about the data of a later row (value too long, empty field, duplicate key; variants 10 to 12) do not raise with
//   Break. The controls without Break (the same 3/1 document, Break never called) show that the same rows do raise when they are inserted: result No, value too long
//   "The length of the string is 12, but it must be less than or equal to 10 characters. Value: TOOLONGCODE2" (row 2), and for the empty field and the duplicate key
//   "The record in table XP BK Item already exists" (Code='' for the empty field, Code='C1' for the duplicate key), each with no row left. With the empty field the
//   import raises as well: BC treats the empty field element as the empty key, and the second such row repeats it. So variant 11 raises without Break.
//   A document that is not well formed after Break raises too and rolls back every row of the import. The message is the one of the cell without Break that reads the
//   same document: the 10/5 document for every tail, and the 10/1 document for mm_next and trunc_next (the cells 3/1 and 10/1 of those two read the same text up to
//   the bad row as the 10/1 control). The 3/1 and 10/1 cells of the other tails read a different document (other position in the message) and have no own control.
//   The triggers up to the Break run and no later one, so the parser reads the document as a stream and Break stops the inserts, not the reading. A comment or blanks after the
//   root end tag are well formed and end with Yes like a clean tail. See LTP170FlowTests.Codeunit.al (datatypes/xmlport/break) for Break and Quit inside OnAfterGetRecord.
// BC versions: 27, 28, 29

// local object: the table the import fills; no shared fixture logs its OnInsert for the test.
table 75542 "XP BK Item"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Name; Text[20]) { }
    }
    keys { key(PK; Code) { Clustered = true; } }

    trigger OnInsert()
    var
        Cfg: Codeunit "XP BK Cfg";
    begin
        Cfg.Log('T:' + Code);
    end;
}

// local object: the trace and settings of the import (documents, break row, port); SingleInstance state of this probe.
codeunit 75543 "XP BK Cfg"
{
    SingleInstance = true;

    var
        Trace: Text;
        TheDoc: Text;
        ThePort: Integer;
        Before: Integer;
        After: Integer;
        BreakNo: Integer;

    procedure Reset(NewBefore: Integer; NewAfter: Integer)
    begin
        Trace := '';
        Before := NewBefore;
        After := NewAfter;
    end;

    procedure Log(Line: Text)
    begin
        Trace += Line + ';';
    end;

    procedure Dump(): Text
    begin
        exit(Trace);
    end;

    procedure SetBreak(No: Integer)
    begin
        BreakNo := No;
    end;

    procedure BreakAt(): Integer
    begin
        exit(BreakNo);
    end;

    procedure BeforeMode(): Integer
    begin
        exit(Before);
    end;

    procedure AfterMode(): Integer
    begin
        exit(After);
    end;

    procedure Setup(Doc: Text; PortId: Integer)
    begin
        TheDoc := Doc;
        ThePort := PortId;
    end;

    procedure Doc(): Text
    begin
        exit(TheDoc);
    end;

    procedure PortId(): Integer
    begin
        exit(ThePort);
    end;
}

// local object: runs the import through Codeunit.Run so the error can be read.
codeunit 75544 "XP BK Runner"
{
    trigger OnRun()
    var
        Cfg: Codeunit "XP BK Cfg";
        TB: Codeunit "Temp Blob";
        OS: OutStream;
        InS: InStream;
    begin
        TB.CreateOutStream(OS, TextEncoding::UTF8);
        OS.WriteText(Cfg.Doc());
        TB.CreateInStream(InS, TextEncoding::UTF8);
        Xmlport.Import(Cfg.PortId(), InS);
    end;
}

// local object: the port whose insert triggers call Break.
xmlport 75545 "XP BK Port"
{
    Format = Xml;
    Direction = Import;
    UseRequestPage = false;

    schema
    {
        textelement(Items)
        {
            tableelement(Item; "XP BK Item")
            {
                fieldelement(Code; Item.Code) { }
                fieldelement(Name; Item.Name) { }

                trigger OnBeforeInsertRecord()
                var
                    Cfg: Codeunit "XP BK Cfg";
                begin
                    Cfg.Log('B:' + Item.Code);
                    if (Cfg.BeforeMode() = 2) and (Item.Code = 'C' + Format(Cfg.BreakAt())) then
                        currXMLport.Break();
                end;

                trigger OnAfterInsertRecord()
                var
                    Cfg: Codeunit "XP BK Cfg";
                begin
                    Cfg.Log('A:' + Item.Code);
                    if (Cfg.AfterMode() = 7) and (Item.Code = 'C' + Format(Cfg.BreakAt())) then
                        currXMLport.Break();
                end;
            }
        }
    }
}

// local object: the test codeunit of the objects above.
codeunit 75546 "XP BK Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    // V: 1 undeclared attribute, 2 element name case, 3 element name other letter, 4 foreign namespace prefix on the row,
    // 5 extra child element, 6 missing field element, 7 nested element in a field, 8 text child in the row, 9 clean, 10 value too long for the field, 11 empty field element, 12 duplicate key.
    local procedure Row(I: Integer; V: Integer): Text
    var
        C: Text;
        N: Text;
    begin
        C := '<Code>C' + Format(I) + '</Code>';
        N := '<Name>N' + Format(I) + '</Name>';
        case V of
            1:
                exit('<Item foo="1">' + C + N + '</Item>');
            2:
                exit('<item>' + C + N + '</item>');
            3:
                exit('<Itam>' + C + N + '</Itam>');
            4:
                exit('<z:Item xmlns:z="urn:z">' + C + N + '</z:Item>');
            5:
                exit('<Item>' + C + N + '<Extra/></Item>');
            6:
                exit('<Item>' + C + '</Item>');
            7:
                exit('<Item>' + C + '<Name>N' + Format(I) + '<x>1</x></Name></Item>');
            8:
                exit('<Item>txt' + C + N + '</Item>');
            10:
                exit('<Item><Code>TOOLONGCODE' + Format(I) + '</Code>' + N + '</Item>');
            11:
                exit('<Item><Code/>' + N + '</Item>');
            12:
                exit('<Item><Code>C1</Code>' + N + '</Item>');
            else
                exit('<Item>' + C + N + '</Item>');
        end;
    end;

    // Rows 1..BreakNo clean; rows after: variant V (OnlyLast: only the last row carries V, the others in between are clean).
    local procedure Doc(Rows: Integer; BreakNo: Integer; V: Integer; OnlyLast: Boolean): Text
    var
        i: Integer;
        Result: Text;
    begin
        Result := '<Items>';
        for i := 1 to Rows do
            if (i <= BreakNo) or (OnlyLast and (i < Rows)) then
                Result += Row(i, 9)
            else
                Result += Row(i, V);
        exit(Result + '</Items>');
    end;

    local procedure Cell(Name: Text; Rows: Integer; BreakNo: Integer; V: Integer; OnlyLast: Boolean; Before: Integer; After: Integer)
    begin
        CellDoc(Name, Doc(Rows, BreakNo, V, OnlyLast), BreakNo, Before, After);
    end;

    local procedure CellDoc(Name: Text; DocText: Text; BreakNo: Integer; Before: Integer; After: Integer)
    var
        Item: Record "XP BK Item";
        Cfg: Codeunit "XP BK Cfg";
        Ok: Boolean;
        Err: Text;
        RowText: Text;
    begin
        Item.DeleteAll();
        Commit();
        Cfg.Reset(Before, After);
        Cfg.SetBreak(BreakNo);
        Cfg.Setup(DocText, 75545);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"XP BK Runner");
        Err := GetLastErrorText();
        if Item.FindSet() then
            repeat
                RowText += Item.Code + ',';
            until Item.Next() = 0;
        Observer.Observe(Name, Format(Ok) + '|' + Err + '|rows=' + RowText + '|log=' + Cfg.Dump());
        Item.DeleteAll();
        Commit();
    end;

    // A document whose rest is not well formed (or has something after the root). Mode: mm_last mismatched end tag in the last row,
    // mm_next the same in the row after the Break row, unc_last unclosed Name element in the last row, trunc_last the document ends inside the last row,
    // trunc_next the document ends inside the row after the Break row, noroot the root end tag is missing, text_after text after the root end tag,
    // root_after a second root element after the root, comment_after (control) a comment after the root, ws_after (control) blanks after the root.
    local procedure DocMalformed(Rows: Integer; BreakNo: Integer; Mode: Text): Text
    var
        i: Integer;
        Result: Text;
    begin
        Result := '<Items>';
        case Mode of
            'mm_last', 'unc_last', 'trunc_last':
                begin
                    for i := 1 to Rows - 1 do
                        Result += Row(i, 9);
                    case Mode of
                        'mm_last':
                            Result += '<Item><Code>C' + Format(Rows) + '</Code><Name>N' + Format(Rows) + '</Name></Itm></Items>';
                        'unc_last':
                            Result += '<Item><Code>C' + Format(Rows) + '</Code><Name>N' + Format(Rows) + '</Item></Items>';
                        'trunc_last':
                            Result += '<Item><Code>C' + Format(Rows);
                    end;
                end;
            'mm_next', 'trunc_next':
                begin
                    for i := 1 to BreakNo do
                        Result += Row(i, 9);
                    if Mode = 'mm_next' then begin
                        Result += '<Item><Code>C' + Format(BreakNo + 1) + '</Code><Name>N' + Format(BreakNo + 1) + '</Name></Itm>';
                        for i := BreakNo + 2 to Rows do
                            Result += Row(i, 9);
                        Result += '</Items>';
                    end else
                        Result += '<Item><Code>C' + Format(BreakNo + 1) + '</Code><Na';
                end;
            else begin
                for i := 1 to Rows do
                    Result += Row(i, 9);
                case Mode of
                    'noroot':
                        ;
                    'text_after':
                        Result += '</Items>junk';
                    'root_after':
                        Result += '</Items><Items/>';
                    'comment_after':
                        Result += '</Items><!-- c -->';
                    'ws_after':
                        Result += '</Items>   ';
                end;
            end;
        end;
        exit(Result);
    end;

    local procedure Malformed(Mode: Text)
    begin
        CellDoc(Mode + ' 3/1 before', DocMalformed(3, 1, Mode), 1, 2, 0);
        CellDoc(Mode + ' 10/1 before', DocMalformed(10, 1, Mode), 1, 2, 0);
        CellDoc(Mode + ' 10/5 before', DocMalformed(10, 5, Mode), 5, 2, 0);
        CellDoc(Mode + ' 10/1 after', DocMalformed(10, 1, Mode), 1, 0, 7);
        CellDoc(Mode + ' 10/5 after', DocMalformed(10, 5, Mode), 5, 0, 7);
        CellDoc(Mode + ' no break 10', DocMalformed(10, 5, Mode), 99, 0, 0);
    end;

    // The same document as the cell 3/1 of Variant(V), imported without a Break (BreakNo 99, no Break mode): shows what the later rows do without Break.
    local procedure NoBreakControl(V: Integer)
    begin
        CellDoc('v' + Format(V) + ' no break 3/1', Doc(3, 1, V, false), 99, 0, 0);
    end;

    // The same document as the cell 10/1 of Malformed(Mode), imported without a Break.
    local procedure NoBreakNextRow(Mode: Text)
    begin
        CellDoc(Mode + ' no break 10/1', DocMalformed(10, 1, Mode), 99, 0, 0);
    end;

    local procedure Variant(V: Integer)
    var
        N: Text;
    begin
        N := 'v' + Format(V);
        Cell(N + ' 3/1', 3, 1, V, false, 2, 0);
        Cell(N + ' 3/2', 3, 2, V, false, 2, 0);
        Cell(N + ' 10/1', 10, 1, V, false, 2, 0);
        Cell(N + ' 10/2', 10, 2, V, false, 2, 0);
        Cell(N + ' 10/5', 10, 5, V, false, 2, 0);
        Cell(N + ' 10/1 last', 10, 1, V, true, 2, 0);
    end;

    [Test]
    procedure Import_BreakThenSiblings_UndeclaredAttribute()
    begin
        Variant(1);
        Observer.Expect('v1 3/1', 'No|Imported XML cannot validate with the schema: The ''foo'' attribute is not declared.|rows=|log=B:C1;');
        Observer.Expect('v1 3/2', 'No|Imported XML cannot validate with the schema: The ''foo'' attribute is not declared.|rows=|log=B:C1;T:C1;A:C1;B:C2;');
        Observer.Expect('v1 10/1', 'No|Imported XML cannot validate with the schema: The ''foo'' attribute is not declared.|rows=|log=B:C1;');
        Observer.Expect('v1 10/2', 'No|Imported XML cannot validate with the schema: The ''foo'' attribute is not declared.|rows=|log=B:C1;T:C1;A:C1;B:C2;');
        Observer.Expect('v1 10/5', 'No|Imported XML cannot validate with the schema: The ''foo'' attribute is not declared.|rows=|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;');
        Observer.Expect('v1 10/1 last', 'No|Imported XML cannot validate with the schema: The ''foo'' attribute is not declared.|rows=|log=B:C1;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_BreakThenSiblings_ElementNameCase()
    begin
        Variant(2);
        Observer.Expect('v2 3/1', 'No|Imported XML cannot validate with the schema: The element ''Items'' has invalid child element ''item''. List of possible elements expected: ''Item''.|rows=|log=B:C1;');
        Observer.Expect('v2 3/2', 'No|Imported XML cannot validate with the schema: The element ''Items'' has invalid child element ''item''. List of possible elements expected: ''Item''.|rows=|log=B:C1;T:C1;A:C1;B:C2;');
        Observer.Expect('v2 10/1', 'No|Imported XML cannot validate with the schema: The element ''Items'' has invalid child element ''item''. List of possible elements expected: ''Item''.|rows=|log=B:C1;');
        Observer.Expect('v2 10/2', 'No|Imported XML cannot validate with the schema: The element ''Items'' has invalid child element ''item''. List of possible elements expected: ''Item''.|rows=|log=B:C1;T:C1;A:C1;B:C2;');
        Observer.Expect('v2 10/5', 'No|Imported XML cannot validate with the schema: The element ''Items'' has invalid child element ''item''. List of possible elements expected: ''Item''.|rows=|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;');
        Observer.Expect('v2 10/1 last', 'No|Imported XML cannot validate with the schema: The element ''Items'' has invalid child element ''item''. List of possible elements expected: ''Item''.|rows=|log=B:C1;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_BreakThenSiblings_ElementNameLetter()
    begin
        Variant(3);
        Observer.Expect('v3 3/1', 'No|Imported XML cannot validate with the schema: The element ''Items'' has invalid child element ''Itam''. List of possible elements expected: ''Item''.|rows=|log=B:C1;');
        Observer.Expect('v3 3/2', 'No|Imported XML cannot validate with the schema: The element ''Items'' has invalid child element ''Itam''. List of possible elements expected: ''Item''.|rows=|log=B:C1;T:C1;A:C1;B:C2;');
        Observer.Expect('v3 10/1', 'No|Imported XML cannot validate with the schema: The element ''Items'' has invalid child element ''Itam''. List of possible elements expected: ''Item''.|rows=|log=B:C1;');
        Observer.Expect('v3 10/2', 'No|Imported XML cannot validate with the schema: The element ''Items'' has invalid child element ''Itam''. List of possible elements expected: ''Item''.|rows=|log=B:C1;T:C1;A:C1;B:C2;');
        Observer.Expect('v3 10/5', 'No|Imported XML cannot validate with the schema: The element ''Items'' has invalid child element ''Itam''. List of possible elements expected: ''Item''.|rows=|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;');
        Observer.Expect('v3 10/1 last', 'No|Imported XML cannot validate with the schema: The element ''Items'' has invalid child element ''Itam''. List of possible elements expected: ''Item''.|rows=|log=B:C1;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_BreakThenSiblings_ForeignPrefix()
    begin
        Variant(4);
        Observer.Expect('v4 3/1', 'No|Imported XML cannot validate with the schema: The element ''Items'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item''.|rows=|log=B:C1;');
        Observer.Expect('v4 3/2', 'No|Imported XML cannot validate with the schema: The element ''Items'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item''.|rows=|log=B:C1;T:C1;A:C1;B:C2;');
        Observer.Expect('v4 10/1', 'No|Imported XML cannot validate with the schema: The element ''Items'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item''.|rows=|log=B:C1;');
        Observer.Expect('v4 10/2', 'No|Imported XML cannot validate with the schema: The element ''Items'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item''.|rows=|log=B:C1;T:C1;A:C1;B:C2;');
        Observer.Expect('v4 10/5', 'No|Imported XML cannot validate with the schema: The element ''Items'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item''.|rows=|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;');
        Observer.Expect('v4 10/1 last', 'No|Imported XML cannot validate with the schema: The element ''Items'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item''.|rows=|log=B:C1;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_BreakThenSiblings_ExtraChild()
    begin
        Variant(5);
        Observer.Expect('v5 3/1', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Extra''.|rows=|log=B:C1;');
        Observer.Expect('v5 3/2', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Extra''.|rows=|log=B:C1;T:C1;A:C1;B:C2;');
        Observer.Expect('v5 10/1', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Extra''.|rows=|log=B:C1;');
        Observer.Expect('v5 10/2', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Extra''.|rows=|log=B:C1;T:C1;A:C1;B:C2;');
        Observer.Expect('v5 10/5', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Extra''.|rows=|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;');
        Observer.Expect('v5 10/1 last', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Extra''.|rows=|log=B:C1;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_BreakThenSiblings_MissingField()
    begin
        Variant(6);
        Observer.Expect('v6 3/1', 'No|Imported XML cannot validate with the schema: The element ''Item'' has incomplete content. List of possible elements expected: ''Name''.|rows=|log=B:C1;');
        Observer.Expect('v6 3/2', 'No|Imported XML cannot validate with the schema: The element ''Item'' has incomplete content. List of possible elements expected: ''Name''.|rows=|log=B:C1;T:C1;A:C1;B:C2;');
        Observer.Expect('v6 10/1', 'No|Imported XML cannot validate with the schema: The element ''Item'' has incomplete content. List of possible elements expected: ''Name''.|rows=|log=B:C1;');
        Observer.Expect('v6 10/2', 'No|Imported XML cannot validate with the schema: The element ''Item'' has incomplete content. List of possible elements expected: ''Name''.|rows=|log=B:C1;T:C1;A:C1;B:C2;');
        Observer.Expect('v6 10/5', 'No|Imported XML cannot validate with the schema: The element ''Item'' has incomplete content. List of possible elements expected: ''Name''.|rows=|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;');
        Observer.Expect('v6 10/1 last', 'No|Imported XML cannot validate with the schema: The element ''Item'' has incomplete content. List of possible elements expected: ''Name''.|rows=|log=B:C1;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_BreakThenSiblings_NestedInField()
    begin
        Variant(7);
        Observer.Expect('v7 3/1', 'No|Imported XML cannot validate with the schema: The element ''Name'' cannot contain child element ''x'' because the parent element''s content model is text only.|rows=|log=B:C1;');
        Observer.Expect('v7 3/2', 'No|Imported XML cannot validate with the schema: The element ''Name'' cannot contain child element ''x'' because the parent element''s content model is text only.|rows=|log=B:C1;T:C1;A:C1;B:C2;');
        Observer.Expect('v7 10/1', 'No|Imported XML cannot validate with the schema: The element ''Name'' cannot contain child element ''x'' because the parent element''s content model is text only.|rows=|log=B:C1;');
        Observer.Expect('v7 10/2', 'No|Imported XML cannot validate with the schema: The element ''Name'' cannot contain child element ''x'' because the parent element''s content model is text only.|rows=|log=B:C1;T:C1;A:C1;B:C2;');
        Observer.Expect('v7 10/5', 'No|Imported XML cannot validate with the schema: The element ''Name'' cannot contain child element ''x'' because the parent element''s content model is text only.|rows=|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;');
        Observer.Expect('v7 10/1 last', 'No|Imported XML cannot validate with the schema: The element ''Name'' cannot contain child element ''x'' because the parent element''s content model is text only.|rows=|log=B:C1;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_BreakThenSiblings_TextChild()
    begin
        Variant(8);
        Observer.Expect('v8 3/1', 'No|Imported XML cannot validate with the schema: The element ''Item'' cannot contain text. List of possible elements expected: ''Code''.|rows=|log=B:C1;');
        Observer.Expect('v8 3/2', 'No|Imported XML cannot validate with the schema: The element ''Item'' cannot contain text. List of possible elements expected: ''Code''.|rows=|log=B:C1;T:C1;A:C1;B:C2;');
        Observer.Expect('v8 10/1', 'No|Imported XML cannot validate with the schema: The element ''Item'' cannot contain text. List of possible elements expected: ''Code''.|rows=|log=B:C1;');
        Observer.Expect('v8 10/2', 'No|Imported XML cannot validate with the schema: The element ''Item'' cannot contain text. List of possible elements expected: ''Code''.|rows=|log=B:C1;T:C1;A:C1;B:C2;');
        Observer.Expect('v8 10/5', 'No|Imported XML cannot validate with the schema: The element ''Item'' cannot contain text. List of possible elements expected: ''Code''.|rows=|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;');
        Observer.Expect('v8 10/1 last', 'No|Imported XML cannot validate with the schema: The element ''Item'' cannot contain text. List of possible elements expected: ''Code''.|rows=|log=B:C1;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_BreakThenSiblings_ValueTooLong()
    begin
        Variant(10);
        NoBreakControl(10);
        Observer.Expect('v10 3/1', 'Yes||rows=|log=B:C1;');
        Observer.Expect('v10 3/2', 'Yes||rows=C1,|log=B:C1;T:C1;A:C1;B:C2;');
        Observer.Expect('v10 10/1', 'Yes||rows=|log=B:C1;');
        Observer.Expect('v10 10/2', 'Yes||rows=C1,|log=B:C1;T:C1;A:C1;B:C2;');
        Observer.Expect('v10 10/5', 'Yes||rows=C1,C2,C3,C4,|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;');
        Observer.Expect('v10 10/1 last', 'Yes||rows=|log=B:C1;');
        Observer.Expect('v10 no break 3/1', 'No|The length of the string is 12, but it must be less than or equal to 10 characters. Value: TOOLONGCODE2|rows=|log=B:C1;T:C1;A:C1;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_BreakThenSiblings_EmptyField()
    begin
        Variant(11);
        NoBreakControl(11);
        Observer.Expect('v11 3/1', 'Yes||rows=|log=B:C1;');
        Observer.Expect('v11 3/2', 'Yes||rows=C1,|log=B:C1;T:C1;A:C1;B:C2;');
        Observer.Expect('v11 10/1', 'Yes||rows=|log=B:C1;');
        Observer.Expect('v11 10/2', 'Yes||rows=C1,|log=B:C1;T:C1;A:C1;B:C2;');
        Observer.Expect('v11 10/5', 'Yes||rows=C1,C2,C3,C4,|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;');
        Observer.Expect('v11 10/1 last', 'Yes||rows=|log=B:C1;');
        Observer.Expect('v11 no break 3/1', 'No|The record in table XP BK Item already exists. Identification fields and values: Code=''''|rows=|log=B:C1;T:C1;A:C1;B:;T:;A:;B:;T:;A:;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_BreakThenSiblings_DuplicateKey()
    begin
        Variant(12);
        NoBreakControl(12);
        Observer.Expect('v12 3/1', 'Yes||rows=|log=B:C1;');
        Observer.Expect('v12 3/2', 'Yes||rows=C1,|log=B:C1;T:C1;A:C1;B:C2;');
        Observer.Expect('v12 10/1', 'Yes||rows=|log=B:C1;');
        Observer.Expect('v12 10/2', 'Yes||rows=C1,|log=B:C1;T:C1;A:C1;B:C2;');
        Observer.Expect('v12 10/5', 'Yes||rows=C1,C2,C3,C4,|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;');
        Observer.Expect('v12 10/1 last', 'Yes||rows=|log=B:C1;');
        Observer.Expect('v12 no break 3/1', 'No|The record in table XP BK Item already exists. Identification fields and values: Code=''C1''|rows=|log=B:C1;T:C1;A:C1;B:C1;T:C1;A:C1;B:C1;T:C1;A:C1;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_BreakThenSiblings_Clean()
    begin
        Variant(9);
        Cell('v9 3/3 (last row)', 3, 3, 9, false, 2, 0);
        Cell('v9 10/10 (last row)', 10, 10, 9, false, 2, 0);
        Cell('v9 no break 3', 3, 99, 9, false, 0, 0);
        Observer.Expect('v9 3/1', 'Yes||rows=|log=B:C1;');
        Observer.Expect('v9 3/2', 'Yes||rows=C1,|log=B:C1;T:C1;A:C1;B:C2;');
        Observer.Expect('v9 10/1', 'Yes||rows=|log=B:C1;');
        Observer.Expect('v9 10/2', 'Yes||rows=C1,|log=B:C1;T:C1;A:C1;B:C2;');
        Observer.Expect('v9 10/5', 'Yes||rows=C1,C2,C3,C4,|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;');
        Observer.Expect('v9 10/1 last', 'Yes||rows=|log=B:C1;');
        Observer.Expect('v9 3/3 (last row)', 'Yes||rows=C1,C2,|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;');
        Observer.Expect('v9 10/10 (last row)', 'Yes||rows=C1,C2,C3,C4,C5,C6,C7,C8,C9,|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;T:C5;A:C5;B:C6;T:C6;A:C6;B:C7;T:C7;A:C7;B:C8;T:C8;A:C8;B:C9;T:C9;A:C9;B:C10;');
        Observer.Expect('v9 no break 3', 'Yes||rows=C1,C2,C3,|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_BreakFromAfterInsert_Siblings()
    begin
        Cell('after 3/1', 3, 1, 9, false, 0, 7);
        Cell('after 3/2', 3, 2, 9, false, 0, 7);
        Cell('after 3/3', 3, 3, 9, false, 0, 7);
        Cell('after 10/1', 10, 1, 9, false, 0, 7);
        Cell('after 10/5', 10, 5, 9, false, 0, 7);
        Cell('after 10/10', 10, 10, 9, false, 0, 7);
        Cell('after 3/1 v1', 3, 1, 1, false, 0, 7);
        Cell('after 3/1 v2', 3, 1, 2, false, 0, 7);
        Cell('after 3/1 v5', 3, 1, 5, false, 0, 7);
        Cell('after 3/1 v6', 3, 1, 6, false, 0, 7);
        Observer.Expect('after 3/1', 'Yes||rows=C1,|log=B:C1;T:C1;A:C1;');
        Observer.Expect('after 3/2', 'Yes||rows=C1,C2,|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;');
        Observer.Expect('after 3/3', 'Yes||rows=C1,C2,C3,|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;');
        Observer.Expect('after 10/1', 'Yes||rows=C1,|log=B:C1;T:C1;A:C1;');
        Observer.Expect('after 10/5', 'Yes||rows=C1,C2,C3,C4,C5,|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;T:C5;A:C5;');
        Observer.Expect('after 10/10', 'Yes||rows=C1,C10,C2,C3,C4,C5,C6,C7,C8,C9,|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;T:C5;A:C5;B:C6;T:C6;A:C6;B:C7;T:C7;A:C7;B:C8;T:C8;A:C8;B:C9;T:C9;A:C9;B:C10;T:C10;A:C10;');
        Observer.Expect('after 3/1 v1', 'No|Imported XML cannot validate with the schema: The ''foo'' attribute is not declared.|rows=|log=B:C1;T:C1;A:C1;');
        Observer.Expect('after 3/1 v2', 'No|Imported XML cannot validate with the schema: The element ''Items'' has invalid child element ''item''. List of possible elements expected: ''Item''.|rows=|log=B:C1;T:C1;A:C1;');
        Observer.Expect('after 3/1 v5', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Extra''.|rows=|log=B:C1;T:C1;A:C1;');
        Observer.Expect('after 3/1 v6', 'No|Imported XML cannot validate with the schema: The element ''Item'' has incomplete content. List of possible elements expected: ''Name''.|rows=|log=B:C1;T:C1;A:C1;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_BreakThenMalformed_MismatchedEndTagLast()
    begin
        Malformed('mm_last');
        Observer.Expect('mm_last 3/1 before', 'No|The ''Item'' start tag on line 1 position 95 does not match the end tag of ''Itm''. Line 1, position 132.|rows=|log=B:C1;');
        Observer.Expect('mm_last 10/1 before', 'No|The ''Item'' start tag on line 1 position 396 does not match the end tag of ''Itm''. Line 1, position 435.|rows=|log=B:C1;');
        Observer.Expect('mm_last 10/5 before', 'No|The ''Item'' start tag on line 1 position 396 does not match the end tag of ''Itm''. Line 1, position 435.|rows=|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;');
        Observer.Expect('mm_last 10/1 after', 'No|The ''Item'' start tag on line 1 position 396 does not match the end tag of ''Itm''. Line 1, position 435.|rows=|log=B:C1;T:C1;A:C1;');
        Observer.Expect('mm_last 10/5 after', 'No|The ''Item'' start tag on line 1 position 396 does not match the end tag of ''Itm''. Line 1, position 435.|rows=|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;T:C5;A:C5;');
        Observer.Expect('mm_last no break 10', 'No|The ''Item'' start tag on line 1 position 396 does not match the end tag of ''Itm''. Line 1, position 435.|rows=|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;T:C5;A:C5;B:C6;T:C6;A:C6;B:C7;T:C7;A:C7;B:C8;T:C8;A:C8;B:C9;T:C9;A:C9;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_BreakThenMalformed_MismatchedEndTagNextRow()
    begin
        Malformed('mm_next');
        NoBreakNextRow('mm_next');
        Observer.Expect('mm_next 3/1 before', 'No|The ''Item'' start tag on line 1 position 52 does not match the end tag of ''Itm''. Line 1, position 89.|rows=|log=B:C1;');
        Observer.Expect('mm_next 10/1 before', 'No|The ''Item'' start tag on line 1 position 52 does not match the end tag of ''Itm''. Line 1, position 89.|rows=|log=B:C1;');
        Observer.Expect('mm_next 10/5 before', 'No|The ''Item'' start tag on line 1 position 224 does not match the end tag of ''Itm''. Line 1, position 261.|rows=|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;');
        Observer.Expect('mm_next 10/1 after', 'No|The ''Item'' start tag on line 1 position 52 does not match the end tag of ''Itm''. Line 1, position 89.|rows=|log=B:C1;T:C1;A:C1;');
        Observer.Expect('mm_next 10/5 after', 'No|The ''Item'' start tag on line 1 position 224 does not match the end tag of ''Itm''. Line 1, position 261.|rows=|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;T:C5;A:C5;');
        Observer.Expect('mm_next no break 10', 'No|The ''Item'' start tag on line 1 position 224 does not match the end tag of ''Itm''. Line 1, position 261.|rows=|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;T:C5;A:C5;');
        Observer.Expect('mm_next no break 10/1', 'No|The ''Item'' start tag on line 1 position 52 does not match the end tag of ''Itm''. Line 1, position 89.|rows=|log=B:C1;T:C1;A:C1;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_BreakThenMalformed_UnclosedElementLast()
    begin
        Malformed('unc_last');
        Observer.Expect('unc_last 3/1 before', 'No|The ''Name'' start tag on line 1 position 116 does not match the end tag of ''Item''. Line 1, position 125.|rows=|log=B:C1;');
        Observer.Expect('unc_last 10/1 before', 'No|The ''Name'' start tag on line 1 position 418 does not match the end tag of ''Item''. Line 1, position 428.|rows=|log=B:C1;');
        Observer.Expect('unc_last 10/5 before', 'No|The ''Name'' start tag on line 1 position 418 does not match the end tag of ''Item''. Line 1, position 428.|rows=|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;');
        Observer.Expect('unc_last 10/1 after', 'No|The ''Name'' start tag on line 1 position 418 does not match the end tag of ''Item''. Line 1, position 428.|rows=|log=B:C1;T:C1;A:C1;');
        Observer.Expect('unc_last 10/5 after', 'No|The ''Name'' start tag on line 1 position 418 does not match the end tag of ''Item''. Line 1, position 428.|rows=|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;T:C5;A:C5;');
        Observer.Expect('unc_last no break 10', 'No|The ''Name'' start tag on line 1 position 418 does not match the end tag of ''Item''. Line 1, position 428.|rows=|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;T:C5;A:C5;B:C6;T:C6;A:C6;B:C7;T:C7;A:C7;B:C8;T:C8;A:C8;B:C9;T:C9;A:C9;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_BreakThenMalformed_TruncatedInLastRow()
    begin
        Malformed('trunc_last');
        Observer.Expect('trunc_last 3/1 before', 'No|Unexpected end of file has occurred. The following elements are not closed: Code, Item, Items. Line 1, position 108.|rows=|log=B:C1;');
        Observer.Expect('trunc_last 10/1 before', 'No|Unexpected end of file has occurred. The following elements are not closed: Code, Item, Items. Line 1, position 410.|rows=|log=B:C1;');
        Observer.Expect('trunc_last 10/5 before', 'No|Unexpected end of file has occurred. The following elements are not closed: Code, Item, Items. Line 1, position 410.|rows=|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;');
        Observer.Expect('trunc_last 10/1 after', 'No|Unexpected end of file has occurred. The following elements are not closed: Code, Item, Items. Line 1, position 410.|rows=|log=B:C1;T:C1;A:C1;');
        Observer.Expect('trunc_last 10/5 after', 'No|Unexpected end of file has occurred. The following elements are not closed: Code, Item, Items. Line 1, position 410.|rows=|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;T:C5;A:C5;');
        Observer.Expect('trunc_last no break 10', 'No|Unexpected end of file has occurred. The following elements are not closed: Code, Item, Items. Line 1, position 410.|rows=|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;T:C5;A:C5;B:C6;T:C6;A:C6;B:C7;T:C7;A:C7;B:C8;T:C8;A:C8;B:C9;T:C9;A:C9;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_BreakThenMalformed_TruncatedInNextRow()
    begin
        Malformed('trunc_next');
        NoBreakNextRow('trunc_next');
        Observer.Expect('trunc_next 3/1 before', 'No|Unexpected end of file while parsing Name has occurred. Line 1, position 75.|rows=|log=B:C1;');
        Observer.Expect('trunc_next 10/1 before', 'No|Unexpected end of file while parsing Name has occurred. Line 1, position 75.|rows=|log=B:C1;');
        Observer.Expect('trunc_next 10/5 before', 'No|Unexpected end of file while parsing Name has occurred. Line 1, position 247.|rows=|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;');
        Observer.Expect('trunc_next 10/1 after', 'No|Unexpected end of file while parsing Name has occurred. Line 1, position 75.|rows=|log=B:C1;T:C1;A:C1;');
        Observer.Expect('trunc_next 10/5 after', 'No|Unexpected end of file while parsing Name has occurred. Line 1, position 247.|rows=|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;T:C5;A:C5;');
        Observer.Expect('trunc_next no break 10', 'No|Unexpected end of file while parsing Name has occurred. Line 1, position 247.|rows=|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;T:C5;A:C5;');
        Observer.Expect('trunc_next no break 10/1', 'No|Unexpected end of file while parsing Name has occurred. Line 1, position 75.|rows=|log=B:C1;T:C1;A:C1;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_BreakThenMalformed_MissingRootEnd()
    begin
        Malformed('noroot');
        Observer.Expect('noroot 3/1 before', 'No|Unexpected end of file has occurred. The following elements are not closed: Items. Line 1, position 137.|rows=|log=B:C1;');
        Observer.Expect('noroot 10/1 before', 'No|Unexpected end of file has occurred. The following elements are not closed: Items. Line 1, position 440.|rows=|log=B:C1;');
        Observer.Expect('noroot 10/5 before', 'No|Unexpected end of file has occurred. The following elements are not closed: Items. Line 1, position 440.|rows=|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;');
        Observer.Expect('noroot 10/1 after', 'No|Unexpected end of file has occurred. The following elements are not closed: Items. Line 1, position 440.|rows=|log=B:C1;T:C1;A:C1;');
        Observer.Expect('noroot 10/5 after', 'No|Unexpected end of file has occurred. The following elements are not closed: Items. Line 1, position 440.|rows=|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;T:C5;A:C5;');
        Observer.Expect('noroot no break 10', 'No|Unexpected end of file has occurred. The following elements are not closed: Items. Line 1, position 440.|rows=|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;T:C5;A:C5;B:C6;T:C6;A:C6;B:C7;T:C7;A:C7;B:C8;T:C8;A:C8;B:C9;T:C9;A:C9;B:C10;T:C10;A:C10;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_BreakThenMalformed_TextAfterRoot()
    begin
        Malformed('text_after');
        Observer.Expect('text_after 3/1 before', 'No|Data at the root level is invalid. Line 1, position 145.|rows=|log=B:C1;');
        Observer.Expect('text_after 10/1 before', 'No|Data at the root level is invalid. Line 1, position 448.|rows=|log=B:C1;');
        Observer.Expect('text_after 10/5 before', 'No|Data at the root level is invalid. Line 1, position 448.|rows=|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;');
        Observer.Expect('text_after 10/1 after', 'No|Data at the root level is invalid. Line 1, position 448.|rows=|log=B:C1;T:C1;A:C1;');
        Observer.Expect('text_after 10/5 after', 'No|Data at the root level is invalid. Line 1, position 448.|rows=|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;T:C5;A:C5;');
        Observer.Expect('text_after no break 10', 'No|Data at the root level is invalid. Line 1, position 448.|rows=|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;T:C5;A:C5;B:C6;T:C6;A:C6;B:C7;T:C7;A:C7;B:C8;T:C8;A:C8;B:C9;T:C9;A:C9;B:C10;T:C10;A:C10;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_BreakThenMalformed_SecondRootAfterRoot()
    begin
        Malformed('root_after');
        Observer.Expect('root_after 3/1 before', 'No|There are multiple root elements. Line 1, position 146.|rows=|log=B:C1;');
        Observer.Expect('root_after 10/1 before', 'No|There are multiple root elements. Line 1, position 449.|rows=|log=B:C1;');
        Observer.Expect('root_after 10/5 before', 'No|There are multiple root elements. Line 1, position 449.|rows=|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;');
        Observer.Expect('root_after 10/1 after', 'No|There are multiple root elements. Line 1, position 449.|rows=|log=B:C1;T:C1;A:C1;');
        Observer.Expect('root_after 10/5 after', 'No|There are multiple root elements. Line 1, position 449.|rows=|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;T:C5;A:C5;');
        Observer.Expect('root_after no break 10', 'No|There are multiple root elements. Line 1, position 449.|rows=|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;T:C5;A:C5;B:C6;T:C6;A:C6;B:C7;T:C7;A:C7;B:C8;T:C8;A:C8;B:C9;T:C9;A:C9;B:C10;T:C10;A:C10;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_BreakThenMalformed_CommentAfterRoot()
    begin
        Malformed('comment_after');
        Observer.Expect('comment_after 3/1 before', 'Yes||rows=|log=B:C1;');
        Observer.Expect('comment_after 10/1 before', 'Yes||rows=|log=B:C1;');
        Observer.Expect('comment_after 10/5 before', 'Yes||rows=C1,C2,C3,C4,|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;');
        Observer.Expect('comment_after 10/1 after', 'Yes||rows=C1,|log=B:C1;T:C1;A:C1;');
        Observer.Expect('comment_after 10/5 after', 'Yes||rows=C1,C2,C3,C4,C5,|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;T:C5;A:C5;');
        Observer.Expect('comment_after no break 10', 'Yes||rows=C1,C10,C2,C3,C4,C5,C6,C7,C8,C9,|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;T:C5;A:C5;B:C6;T:C6;A:C6;B:C7;T:C7;A:C7;B:C8;T:C8;A:C8;B:C9;T:C9;A:C9;B:C10;T:C10;A:C10;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_BreakThenMalformed_BlanksAfterRoot()
    begin
        Malformed('ws_after');
        Observer.Expect('ws_after 3/1 before', 'Yes||rows=|log=B:C1;');
        Observer.Expect('ws_after 10/1 before', 'Yes||rows=|log=B:C1;');
        Observer.Expect('ws_after 10/5 before', 'Yes||rows=C1,C2,C3,C4,|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;');
        Observer.Expect('ws_after 10/1 after', 'Yes||rows=C1,|log=B:C1;T:C1;A:C1;');
        Observer.Expect('ws_after 10/5 after', 'Yes||rows=C1,C2,C3,C4,C5,|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;T:C5;A:C5;');
        Observer.Expect('ws_after no break 10', 'Yes||rows=C1,C10,C2,C3,C4,C5,C6,C7,C8,C9,|log=B:C1;T:C1;A:C1;B:C2;T:C2;A:C2;B:C3;T:C3;A:C3;B:C4;T:C4;A:C4;B:C5;T:C5;A:C5;B:C6;T:C6;A:C6;B:C7;T:C7;A:C7;B:C8;T:C8;A:C8;B:C9;T:C9;A:C9;B:C10;T:C10;A:C10;');
        Observer.Verify();
    end;
}
