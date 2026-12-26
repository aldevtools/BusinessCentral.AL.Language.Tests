// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: self-contained table 75172, codeunits 75173 (log and settings), 75174 (runner) and 75178 (tests), xmlports 75175 to 75177; Probe Observer 69160 (support app); Temp Blob of the System Application
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers; every literal asserted below is what those tiers produced (all three gave identical values for every test).
// Facts: XmlPort import with Namespaces q = 'urn:cb' where only the field elements carry the prefix q (NamespacePrefix on the two fieldelements; the root textelement
//   and the table element carry none), and what the document may declare. Eight documents (v1 to v8) of 1 or 3 rows: v1 declares xmlns:q on the root, v2 declares q as
//   another uri, v3 a default xmlns plus q, v4 does not declare q, v5 uses the prefix z for the same uri, v6 declares q on every row, v7 declares a default xmlns and
//   writes unprefixed fields, v8 writes unprefixed fields. Each document is imported by a port without triggers, with empty trigger bodies and with logging
//   OnBeforeInsertRecord and OnAfterInsertRecord triggers (log: B before, T table OnInsert, A after). The logging port then calls Skip, Break, Quit or Error
//   in OnBeforeInsertRecord, and inserts another key, or calls Skip, Break, Quit or Error in OnAfterInsertRecord.
// Results: v1 and v6 import (1 and 3 rows). Every other document fails before any trigger runs (result No, nothing stored) with a schema message, whatever the trigger
//   bodies are: v2 names the namespace of the element ('urn:other' and the expected 'urn:cb'), v3 and v7 say the element 'urn:cb:Items' is not declared,
//   v4 says the prefix q is undeclared (line and position), v5 says <Code> is expected and <z:Code> was received, v8 says Item has an invalid child element Code and
//   lists Code in namespace 'urn:cb' as the expected one. The trigger bodies behave as with unprefixed ports: Skip in OnBeforeInsertRecord stores no row and runs
//   OnBeforeInsertRecord for every row without OnInsert and OnAfterInsertRecord; Break and Quit in OnBeforeInsertRecord stop after row 1 and store nothing (result Yes);
//   Error in OnBeforeInsertRecord gives No with its text and stores nothing. In OnAfterInsertRecord: an insert of another key stores all rows plus the other keys;
//   Skip keeps the rows and runs every row; Break and Quit store row 1 and stop (Yes); Error gives No and rolls back every row.
// BC versions: 27, 28, 29

table 75172 "XP FO Item"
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
        Cfg: Codeunit "XP FO Cfg";
    begin
        Cfg.Log('T:' + Code);
    end;
}

codeunit 75173 "XP FO Cfg"
{
    SingleInstance = true;

    var
        Trace: Text;
        TheDoc: Text;
        ThePort: Integer;
        Before: Integer;
        After: Integer;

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

codeunit 75174 "XP FO Runner"
{
    trigger OnRun()
    var
        Cfg: Codeunit "XP FO Cfg";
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

xmlport 75175 "XP FO Trig"
{
    Format = Xml;
    Direction = Import;
    Namespaces = q = 'urn:cb';
    UseRequestPage = false;

    schema
    {
        textelement(Items)
        {
            tableelement(Item; "XP FO Item")
            {
                fieldelement(Code; Item.Code) { NamespacePrefix = 'q'; }
                fieldelement(Name; Item.Name) { NamespacePrefix = 'q'; }

                trigger OnBeforeInsertRecord()
                var
                    Cfg: Codeunit "XP FO Cfg";
                begin
                    Cfg.Log('B:' + Item.Code + '/' + Item.Name);
                    case Cfg.BeforeMode() of
                        1:
                            currXMLport.Skip();
                        2:
                            currXMLport.Break();
                        3:
                            currXMLport.Quit();
                        4:
                            Error('x');
                    end;
                end;

                trigger OnAfterInsertRecord()
                var
                    Cfg: Codeunit "XP FO Cfg";
                    Other: Record "XP FO Item";
                begin
                    Cfg.Log('A:' + Item.Code + '/' + Item.Name);
                    case Cfg.AfterMode() of
                        5:
                            begin
                                Other.Code := 'X' + Item.Code;
                                Other.Insert();
                            end;
                        6:
                            currXMLport.Skip();
                        7:
                            currXMLport.Break();
                        8:
                            currXMLport.Quit();
                        9:
                            Error('y');
                    end;
                end;
            }
        }
    }
}

xmlport 75176 "XP FO Empty"
{
    Format = Xml;
    Direction = Import;
    Namespaces = q = 'urn:cb';
    UseRequestPage = false;

    schema
    {
        textelement(Items)
        {
            tableelement(Item; "XP FO Item")
            {
                fieldelement(Code; Item.Code) { NamespacePrefix = 'q'; }
                fieldelement(Name; Item.Name) { NamespacePrefix = 'q'; }

                trigger OnBeforeInsertRecord()
                begin
                end;

                trigger OnAfterInsertRecord()
                begin
                end;
            }
        }
    }
}

xmlport 75177 "XP FO Plain"
{
    Format = Xml;
    Direction = Import;
    Namespaces = q = 'urn:cb';
    UseRequestPage = false;

    schema
    {
        textelement(Items)
        {
            tableelement(Item; "XP FO Item")
            {
                fieldelement(Code; Item.Code) { NamespacePrefix = 'q'; }
                fieldelement(Name; Item.Name) { NamespacePrefix = 'q'; }
            }
        }
    }
}

codeunit 75178 "XP FO Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Doc(V: Integer; Rows: Integer): Text
    var
        RootDecl: Text;
        RowDecl: Text;
        Pfx: Text;
        i: Integer;
        Result: Text;
    begin
        Pfx := 'q:';
        case V of
            1:
                RootDecl := ' xmlns:q="urn:cb"';
            2:
                RootDecl := ' xmlns:q="urn:other"';
            3:
                RootDecl := ' xmlns="urn:cb" xmlns:q="urn:cb"';
            4:
                RootDecl := '';
            5:
                begin
                    RootDecl := ' xmlns:z="urn:cb"';
                    Pfx := 'z:';
                end;
            6:
                RowDecl := ' xmlns:q="urn:cb"';
            7:
                begin
                    RootDecl := ' xmlns="urn:cb"';
                    Pfx := '';
                end;
            8:
                Pfx := '';
        end;
        Result := '<Items' + RootDecl + '>';
        for i := 1 to Rows do
            Result += '<Item' + RowDecl + '><' + Pfx + 'Code>C' + Format(i) + '</' + Pfx + 'Code><' + Pfx + 'Name>N' + Format(i) + '</' + Pfx + 'Name></Item>';
        exit(Result + '</Items>');
    end;

    local procedure Cell(Name: Text; Port: Integer; V: Integer; Rows: Integer; Before: Integer; After: Integer)
    var
        Item: Record "XP FO Item";
        Cfg: Codeunit "XP FO Cfg";
        Ok: Boolean;
        Err: Text;
        RowText: Text;
    begin
        Item.DeleteAll();
        Commit();
        Cfg.Reset(Before, After);
        Cfg.Setup(Doc(V, Rows), Port);
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"XP FO Runner");
        Err := GetLastErrorText();
        if Item.FindSet() then
            repeat
                RowText += Item.Code + ':' + Item.Name + ',';
            until Item.Next() = 0;
        Observer.Observe(Name, Format(Ok) + '|' + Err + '|rows=' + RowText + '|log=' + Cfg.Dump());
        Item.DeleteAll();
        Commit();
    end;

    local procedure Docs(Port: Integer; FromV: Integer; ToV: Integer)
    var
        V: Integer;
    begin
        for V := FromV to ToV do begin

            Cell('v' + Format(V) + ' r1', Port, V, 1, 0, 0);
            Cell('v' + Format(V) + ' r3', Port, V, 3, 0, 0);
        end;
    end;

    local procedure Few(Before: Integer; After: Integer)
    begin
        Cell('v1 r1', 75175, 1, 1, Before, After);
        Cell('v1 r3', 75175, 1, 3, Before, After);
        Cell('v2 r1', 75175, 2, 1, Before, After);
        Cell('v2 r3', 75175, 2, 3, Before, After);
        Cell('v6 r3', 75175, 6, 3, Before, After);
        Cell('v8 r3', 75175, 8, 3, Before, After);
    end;

    [Test]
    procedure Import_FieldsOnlyNoTriggers_RootDecl1to3()
    begin
        Docs(75177, 1, 3);
        Observer.Expect('v1 r1', 'Yes||rows=C1:N1,|log=T:C1;');
        Observer.Expect('v1 r3', 'Yes||rows=C1:N1,C2:N2,C3:N3,|log=T:C1;T:C2;T:C3;');
        Observer.Expect('v2 r1', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code'' in namespace ''urn:other''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Expect('v2 r3', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code'' in namespace ''urn:other''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Expect('v3 r1', 'No|Imported XML cannot validate with the schema: The ''urn:cb:Items'' element is not declared.|rows=|log=');
        Observer.Expect('v3 r3', 'No|Imported XML cannot validate with the schema: The ''urn:cb:Items'' element is not declared.|rows=|log=');
        Observer.Verify();
    end;

    [Test]
    procedure Import_FieldsOnlyNoTriggers_RootDecl4to6()
    begin
        Docs(75177, 4, 6);
        Observer.Expect('v4 r1', 'No|''q'' is an undeclared prefix. Line 1, position 15.|rows=|log=');
        Observer.Expect('v4 r3', 'No|''q'' is an undeclared prefix. Line 1, position 15.|rows=|log=');
        Observer.Expect('v5 r1', 'No|The Element <Code> is expected by Min Occurs value: Once. Element received: <z:Code>.|rows=|log=');
        Observer.Expect('v5 r3', 'No|The Element <Code> is expected by Min Occurs value: Once. Element received: <z:Code>.|rows=|log=');
        Observer.Expect('v6 r1', 'Yes||rows=C1:N1,|log=T:C1;');
        Observer.Expect('v6 r3', 'Yes||rows=C1:N1,C2:N2,C3:N3,|log=T:C1;T:C2;T:C3;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_FieldsOnlyNoTriggers_RootDecl7to8()
    begin
        Docs(75177, 7, 8);
        Observer.Expect('v7 r1', 'No|Imported XML cannot validate with the schema: The ''urn:cb:Items'' element is not declared.|rows=|log=');
        Observer.Expect('v7 r3', 'No|Imported XML cannot validate with the schema: The ''urn:cb:Items'' element is not declared.|rows=|log=');
        Observer.Expect('v8 r1', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Expect('v8 r3', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Verify();
    end;

    [Test]
    procedure Import_FieldsOnlyEmptyTriggers_RootDecl1to3()
    begin
        Docs(75176, 1, 3);
        Observer.Expect('v1 r1', 'Yes||rows=C1:N1,|log=T:C1;');
        Observer.Expect('v1 r3', 'Yes||rows=C1:N1,C2:N2,C3:N3,|log=T:C1;T:C2;T:C3;');
        Observer.Expect('v2 r1', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code'' in namespace ''urn:other''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Expect('v2 r3', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code'' in namespace ''urn:other''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Expect('v3 r1', 'No|Imported XML cannot validate with the schema: The ''urn:cb:Items'' element is not declared.|rows=|log=');
        Observer.Expect('v3 r3', 'No|Imported XML cannot validate with the schema: The ''urn:cb:Items'' element is not declared.|rows=|log=');
        Observer.Verify();
    end;

    [Test]
    procedure Import_FieldsOnlyEmptyTriggers_RootDecl4to6()
    begin
        Docs(75176, 4, 6);
        Observer.Expect('v4 r1', 'No|''q'' is an undeclared prefix. Line 1, position 15.|rows=|log=');
        Observer.Expect('v4 r3', 'No|''q'' is an undeclared prefix. Line 1, position 15.|rows=|log=');
        Observer.Expect('v5 r1', 'No|The Element <Code> is expected by Min Occurs value: Once. Element received: <z:Code>.|rows=|log=');
        Observer.Expect('v5 r3', 'No|The Element <Code> is expected by Min Occurs value: Once. Element received: <z:Code>.|rows=|log=');
        Observer.Expect('v6 r1', 'Yes||rows=C1:N1,|log=T:C1;');
        Observer.Expect('v6 r3', 'Yes||rows=C1:N1,C2:N2,C3:N3,|log=T:C1;T:C2;T:C3;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_FieldsOnlyEmptyTriggers_RootDecl7to8()
    begin
        Docs(75176, 7, 8);
        Observer.Expect('v7 r1', 'No|Imported XML cannot validate with the schema: The ''urn:cb:Items'' element is not declared.|rows=|log=');
        Observer.Expect('v7 r3', 'No|Imported XML cannot validate with the schema: The ''urn:cb:Items'' element is not declared.|rows=|log=');
        Observer.Expect('v8 r1', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Expect('v8 r3', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Verify();
    end;

    [Test]
    procedure Import_FieldsOnlyLoggingTriggers_RootDecl1to3()
    begin
        Docs(75175, 1, 3);
        Observer.Expect('v1 r1', 'Yes||rows=C1:N1,|log=B:C1/N1;T:C1;A:C1/N1;');
        Observer.Expect('v1 r3', 'Yes||rows=C1:N1,C2:N2,C3:N3,|log=B:C1/N1;T:C1;A:C1/N1;B:C2/N2;T:C2;A:C2/N2;B:C3/N3;T:C3;A:C3/N3;');
        Observer.Expect('v2 r1', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code'' in namespace ''urn:other''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Expect('v2 r3', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code'' in namespace ''urn:other''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Expect('v3 r1', 'No|Imported XML cannot validate with the schema: The ''urn:cb:Items'' element is not declared.|rows=|log=');
        Observer.Expect('v3 r3', 'No|Imported XML cannot validate with the schema: The ''urn:cb:Items'' element is not declared.|rows=|log=');
        Observer.Verify();
    end;

    [Test]
    procedure Import_FieldsOnlyLoggingTriggers_RootDecl4to6()
    begin
        Docs(75175, 4, 6);
        Observer.Expect('v4 r1', 'No|''q'' is an undeclared prefix. Line 1, position 15.|rows=|log=');
        Observer.Expect('v4 r3', 'No|''q'' is an undeclared prefix. Line 1, position 15.|rows=|log=');
        Observer.Expect('v5 r1', 'No|The Element <Code> is expected by Min Occurs value: Once. Element received: <z:Code>.|rows=|log=');
        Observer.Expect('v5 r3', 'No|The Element <Code> is expected by Min Occurs value: Once. Element received: <z:Code>.|rows=|log=');
        Observer.Expect('v6 r1', 'Yes||rows=C1:N1,|log=B:C1/N1;T:C1;A:C1/N1;');
        Observer.Expect('v6 r3', 'Yes||rows=C1:N1,C2:N2,C3:N3,|log=B:C1/N1;T:C1;A:C1/N1;B:C2/N2;T:C2;A:C2/N2;B:C3/N3;T:C3;A:C3/N3;');
        Observer.Verify();
    end;

    [Test]
    procedure Import_FieldsOnlyLoggingTriggers_RootDecl7to8()
    begin
        Docs(75175, 7, 8);
        Observer.Expect('v7 r1', 'No|Imported XML cannot validate with the schema: The ''urn:cb:Items'' element is not declared.|rows=|log=');
        Observer.Expect('v7 r3', 'No|Imported XML cannot validate with the schema: The ''urn:cb:Items'' element is not declared.|rows=|log=');
        Observer.Expect('v8 r1', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Expect('v8 r3', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Verify();
    end;

    [Test]
    procedure Import_FieldsOnlyBeforeInsert_Skip()
    begin
        Few(1, 0);
        Observer.Expect('v1 r1', 'Yes||rows=|log=B:C1/N1;');
        Observer.Expect('v1 r3', 'Yes||rows=|log=B:C1/N1;B:C2/N2;B:C3/N3;');
        Observer.Expect('v2 r1', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code'' in namespace ''urn:other''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Expect('v2 r3', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code'' in namespace ''urn:other''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Expect('v6 r3', 'Yes||rows=|log=B:C1/N1;B:C2/N2;B:C3/N3;');
        Observer.Expect('v8 r3', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Verify();
    end;

    [Test]
    procedure Import_FieldsOnlyBeforeInsert_Break()
    begin
        Few(2, 0);
        Observer.Expect('v1 r1', 'Yes||rows=|log=B:C1/N1;');
        Observer.Expect('v1 r3', 'Yes||rows=|log=B:C1/N1;');
        Observer.Expect('v2 r1', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code'' in namespace ''urn:other''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Expect('v2 r3', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code'' in namespace ''urn:other''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Expect('v6 r3', 'Yes||rows=|log=B:C1/N1;');
        Observer.Expect('v8 r3', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Verify();
    end;

    [Test]
    procedure Import_FieldsOnlyBeforeInsert_Quit()
    begin
        Few(3, 0);
        Observer.Expect('v1 r1', 'Yes||rows=|log=B:C1/N1;');
        Observer.Expect('v1 r3', 'Yes||rows=|log=B:C1/N1;');
        Observer.Expect('v2 r1', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code'' in namespace ''urn:other''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Expect('v2 r3', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code'' in namespace ''urn:other''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Expect('v6 r3', 'Yes||rows=|log=B:C1/N1;');
        Observer.Expect('v8 r3', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Verify();
    end;

    [Test]
    procedure Import_FieldsOnlyBeforeInsert_Error()
    begin
        Few(4, 0);
        Observer.Expect('v1 r1', 'No|x|rows=|log=B:C1/N1;');
        Observer.Expect('v1 r3', 'No|x|rows=|log=B:C1/N1;');
        Observer.Expect('v2 r1', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code'' in namespace ''urn:other''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Expect('v2 r3', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code'' in namespace ''urn:other''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Expect('v6 r3', 'No|x|rows=|log=B:C1/N1;');
        Observer.Expect('v8 r3', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Verify();
    end;

    [Test]
    procedure Import_FieldsOnlyAfterInsert_InsertOtherKey()
    begin
        Few(0, 5);
        Observer.Expect('v1 r1', 'Yes||rows=C1:N1,XC1:,|log=B:C1/N1;T:C1;A:C1/N1;');
        Observer.Expect('v1 r3', 'Yes||rows=C1:N1,C2:N2,C3:N3,XC1:,XC2:,XC3:,|log=B:C1/N1;T:C1;A:C1/N1;B:C2/N2;T:C2;A:C2/N2;B:C3/N3;T:C3;A:C3/N3;');
        Observer.Expect('v2 r1', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code'' in namespace ''urn:other''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Expect('v2 r3', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code'' in namespace ''urn:other''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Expect('v6 r3', 'Yes||rows=C1:N1,C2:N2,C3:N3,XC1:,XC2:,XC3:,|log=B:C1/N1;T:C1;A:C1/N1;B:C2/N2;T:C2;A:C2/N2;B:C3/N3;T:C3;A:C3/N3;');
        Observer.Expect('v8 r3', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Verify();
    end;

    [Test]
    procedure Import_FieldsOnlyAfterInsert_Skip()
    begin
        Few(0, 6);
        Observer.Expect('v1 r1', 'Yes||rows=C1:N1,|log=B:C1/N1;T:C1;A:C1/N1;');
        Observer.Expect('v1 r3', 'Yes||rows=C1:N1,C2:N2,C3:N3,|log=B:C1/N1;T:C1;A:C1/N1;B:C2/N2;T:C2;A:C2/N2;B:C3/N3;T:C3;A:C3/N3;');
        Observer.Expect('v2 r1', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code'' in namespace ''urn:other''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Expect('v2 r3', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code'' in namespace ''urn:other''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Expect('v6 r3', 'Yes||rows=C1:N1,C2:N2,C3:N3,|log=B:C1/N1;T:C1;A:C1/N1;B:C2/N2;T:C2;A:C2/N2;B:C3/N3;T:C3;A:C3/N3;');
        Observer.Expect('v8 r3', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Verify();
    end;

    [Test]
    procedure Import_FieldsOnlyAfterInsert_Break()
    begin
        Few(0, 7);
        Observer.Expect('v1 r1', 'Yes||rows=C1:N1,|log=B:C1/N1;T:C1;A:C1/N1;');
        Observer.Expect('v1 r3', 'Yes||rows=C1:N1,|log=B:C1/N1;T:C1;A:C1/N1;');
        Observer.Expect('v2 r1', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code'' in namespace ''urn:other''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Expect('v2 r3', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code'' in namespace ''urn:other''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Expect('v6 r3', 'Yes||rows=C1:N1,|log=B:C1/N1;T:C1;A:C1/N1;');
        Observer.Expect('v8 r3', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Verify();
    end;

    [Test]
    procedure Import_FieldsOnlyAfterInsert_Quit()
    begin
        Few(0, 8);
        Observer.Expect('v1 r1', 'Yes||rows=C1:N1,|log=B:C1/N1;T:C1;A:C1/N1;');
        Observer.Expect('v1 r3', 'Yes||rows=C1:N1,|log=B:C1/N1;T:C1;A:C1/N1;');
        Observer.Expect('v2 r1', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code'' in namespace ''urn:other''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Expect('v2 r3', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code'' in namespace ''urn:other''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Expect('v6 r3', 'Yes||rows=C1:N1,|log=B:C1/N1;T:C1;A:C1/N1;');
        Observer.Expect('v8 r3', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Verify();
    end;

    [Test]
    procedure Import_FieldsOnlyAfterInsert_Error()
    begin
        Few(0, 9);
        Observer.Expect('v1 r1', 'No|y|rows=|log=B:C1/N1;T:C1;A:C1/N1;');
        Observer.Expect('v1 r3', 'No|y|rows=|log=B:C1/N1;T:C1;A:C1/N1;');
        Observer.Expect('v2 r1', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code'' in namespace ''urn:other''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Expect('v2 r3', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code'' in namespace ''urn:other''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Expect('v6 r3', 'No|y|rows=|log=B:C1/N1;T:C1;A:C1/N1;');
        Observer.Expect('v8 r3', 'No|Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:cb''.|rows=|log=');
        Observer.Verify();
    end;
}
