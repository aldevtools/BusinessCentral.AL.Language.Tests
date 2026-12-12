// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-minoccurs-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), System Application codeunit "Temp Blob"; own tables 75193-75194, xmlports
//   75195-75196, test codeunit 75197; ROZL_*: xmlports 75207-75209 on tables 75184-75185 (XpNestedMinOnceExport.al);
//   ROZE_*: tables 75211-75213, xmlports 75214-75215.
// local object: the root table element's MaxOccurs = Once and MinOccurs = Zero, the text element set in OnAfterGetRecord and the
//   ports' schemas are what is under test.
// Probe: al-runner issue 6924, the reporter's two export ports as he described them (issue comment 6821117559): Format = Xml,
//   FormatEvaluate = Legacy, Direction = Export, Encoding = UTF8, no request page, no namespaces, no attributes. The root is the table
//   element itself (MaxOccurs = Once, MinOccurs = Zero):
//     Fields   field elements only (Code, Text, Code), empty OnAfterGetRecord (his "ECME Export Customer")
//     Warning  a text element set in OnAfterGetRecord, then field elements (Integer, Guid, Text, Code) (his "ECME Export Delete")
//   Each port runs through Xmlport.Export(Id, OutStream, Rec) on a record filtered by SetRecFilter to exactly one row (his call), and,
//   as neighbors, on a filter that selects no row and on one that selects two rows. Each test records the exported text (lines joined
//   with |) or the error.
// ROZL_* read the export back with InStream.ReadText in the port's encoding, so they pin the text, not the bytes: the byte order
//   mark, the byte order, the line terminator and a final line break of the UTF-16 output are not measured here.
// BC versions: 27, 28, 29 (values observed on a local BC 27.5 and 28.5, identical; the corpus CI run checks all three)

table 75193 "XP ROZ Party"
{
    // local object: the rows of the Fields port.
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[100]) { }
        field(3; City; Text[30]) { }
        field(4; "Country Code"; Code[10]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 75194 "XP ROZ Queue"
{
    // local object: the rows of the Warning port.
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; "Table No."; Integer) { }
        field(3; "Source SystemId"; Guid) { }
        field(4; "Primary Key String"; Text[250]) { }
        field(5; "Connector Code"; Code[20]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

xmlport 75195 "XP ROZ Fields"
{
    // local object: root table element with MaxOccurs = Once, MinOccurs = Zero and field elements only.
    Format = Xml;
    FormatEvaluate = Legacy;
    Direction = Export;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        tableelement(Party; "XP ROZ Party")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            fieldelement(No; Party."No.") { }
            fieldelement(Name; Party.Name) { }
            fieldelement(City; Party.City) { }
            fieldelement(CountryRegion; Party."Country Code") { }

            trigger OnAfterGetRecord()
            begin
            end;
        }
    }
}

xmlport 75196 "XP ROZ Warning"
{
    // local object: root table element with MaxOccurs = Once, MinOccurs = Zero, a text element set in OnAfterGetRecord and field elements.
    Format = Xml;
    FormatEvaluate = Legacy;
    Direction = Export;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        tableelement(RecordDeleted; "XP ROZ Queue")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(Warning) { TextType = Text; }
            fieldelement(TableNo; RecordDeleted."Table No.") { }
            fieldelement(SystemId; RecordDeleted."Source SystemId") { }
            fieldelement(PrimaryKey; RecordDeleted."Primary Key String") { }
            fieldelement(Connector; RecordDeleted."Connector Code") { }

            trigger OnAfterGetRecord()
            begin
                Warning := 'Record Deleted';
            end;
        }
    }
}

codeunit 75197 "XP ROZ Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    local procedure SeedParties()
    var
        Party: Record "XP ROZ Party";
    begin
        Party.DeleteAll();
        AddParty('C1', 'First & Co', 'Gent', 'BE');
        AddParty('C2', 'Second', '', 'DE');
        AddParty('C3', 'Third', 'Paris', 'FR');
    end;

    local procedure AddParty(No: Code[20]; Name: Text[100]; City: Text[30]; Country: Code[10])
    var
        Party: Record "XP ROZ Party";
    begin
        Party."No." := No;
        Party.Name := Name;
        Party.City := City;
        Party."Country Code" := Country;
        Party.Insert();
    end;

    local procedure SeedQueue()
    var
        Queue: Record "XP ROZ Queue";
    begin
        Queue.DeleteAll();
        AddQueue(1, 18, '{6F9619FF-8B86-D011-B42D-00C04FC964FF}', 'No.=CONST(C1)', 'ECF');
        AddQueue(2, 27, '{00000000-0000-0000-0000-000000000000}', 'No.=CONST(1000)', 'ECF');
    end;

    local procedure AddQueue(EntryNo: Integer; TableNo: Integer; SysId: Guid; PK: Text[250]; Connector: Code[20])
    var
        Queue: Record "XP ROZ Queue";
    begin
        Queue."Entry No." := EntryNo;
        Queue."Table No." := TableNo;
        Queue."Source SystemId" := SysId;
        Queue."Primary Key String" := PK;
        Queue."Connector Code" := Connector;
        Queue.Insert();
    end;

    local procedure Observed(var TempBlob: Codeunit "Temp Blob"; Name: Text)
    var
        InS: InStream;
        Part: Text;
        Result: Text;
    begin
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Result <> '' then
                Result += '|';
            Result += Part;
        end;
        Observer.Observe(Name, Result);
    end;

    local procedure ExportParty(var Party: Record "XP ROZ Party"; Name: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        if not Xmlport.Export(Xmlport::"XP ROZ Fields", OutS, Party) then begin
            Observer.ObserveError(Name + ' error');
            exit;
        end;
        Observed(TempBlob, Name);
    end;

    local procedure ExportQueue(var Queue: Record "XP ROZ Queue"; Name: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        if not Xmlport.Export(Xmlport::"XP ROZ Warning", OutS, Queue) then begin
            Observer.ObserveError(Name + ' error');
            exit;
        end;
        Observed(TempBlob, Name);
    end;

    [Test]
    procedure ROZ_Fields_SetRecFilterOneRow()
    var
        Party: Record "XP ROZ Party";
    begin
        SeedParties();
        Party.Get('C1');
        Party.SetRecFilter();
        ExportParty(Party, 'one row');
        Party.Get('C2');
        Party.SetRecFilter();
        ExportParty(Party, 'one row, blank city');
        Observer.Expect('one row', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>First &amp; Co</Name>|  <City>Gent</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Expect('one row, blank city', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C2</No>|  <Name>Second</Name>|  <City />|  <CountryRegion>DE</CountryRegion>|</Party>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZ_Fields_NoRow()
    var
        Party: Record "XP ROZ Party";
    begin
        SeedParties();
        Party.SetRange("No.", 'NONE');
        ExportParty(Party, 'no row');
        Observer.Expect('no row', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZ_Fields_TwoRows()
    var
        Party: Record "XP ROZ Party";
    begin
        SeedParties();
        Party.SetFilter("No.", 'C1|C3');
        ExportParty(Party, 'two rows');
        Observer.Expect('two rows', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Party>|  <No>C1</No>|  <Name>First &amp; Co</Name>|  <City>Gent</City>|  <CountryRegion>BE</CountryRegion>|</Party>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZ_Warning_SetRecFilterOneRow()
    var
        Queue: Record "XP ROZ Queue";
    begin
        SeedQueue();
        Queue.Get(1);
        Queue.SetRecFilter();
        ExportQueue(Queue, 'one row');
        Queue.Get(2);
        Queue.SetRecFilter();
        ExportQueue(Queue, 'one row, null guid');
        Observer.Expect('one row', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<RecordDeleted>|  <Warning>Record Deleted</Warning>|  <TableNo>18</TableNo>|  <SystemId>{6F9619FF-8B86-D011-B42D-00C04FC964FF}</SystemId>|  <PrimaryKey>No.=CONST(C1)</PrimaryKey>|  <Connector>ECF</Connector>|</RecordDeleted>');
        Observer.Expect('one row, null guid', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<RecordDeleted>|  <Warning>Record Deleted</Warning>|  <TableNo>27</TableNo>|  <SystemId>{00000000-0000-0000-0000-000000000000}</SystemId>|  <PrimaryKey>No.=CONST(1000)</PrimaryKey>|  <Connector>ECF</Connector>|</RecordDeleted>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZ_Warning_NoRow()
    var
        Queue: Record "XP ROZ Queue";
    begin
        SeedQueue();
        Queue.SetRange("Entry No.", 99);
        ExportQueue(Queue, 'no row');
        Observer.Expect('no row', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZ_Warning_TwoRows()
    var
        Queue: Record "XP ROZ Queue";
    begin
        SeedQueue();
        ExportQueue(Queue, 'two rows');
        Observer.Expect('two rows', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<RecordDeleted>|  <Warning>Record Deleted</Warning>|  <TableNo>18</TableNo>|  <SystemId>{6F9619FF-8B86-D011-B42D-00C04FC964FF}</SystemId>|  <PrimaryKey>No.=CONST(C1)</PrimaryKey>|  <Connector>ECF</Connector>|</RecordDeleted>');
        Observer.Verify();
    end;

    // ROZL_*: a root as in XP ROZ Fields (MaxOccurs = Once, MinOccurs = Zero) with a linked line table element below it,
    // the export ports of a partner EDI app as they are written (al-runner issue 6924): xmlports 75207-75209 at the end of
    // this file, on the tables XP NMO Head and XP NMO Line. SenderID is never set, DocumentNumber is set in the root's
    // OnAfterGetRecord, Reference in the line's OnAfterGetRecord, Status never. Heads: H1 with lines 10 and 20, H2 without
    // lines, H3 with line 10. Each port runs through Xmlport.Export(Id, OutStream, Head) as the app calls it.
    local procedure SeedRozl()
    var
        Head: Record "XP NMO Head";
        Line: Record "XP NMO Line";
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Head."No." := 'H1';
        Head.Name := 'Name H1';
        Head.Insert();
        Head."No." := 'H2';
        Head.Name := 'Name H2';
        Head.Insert();
        Head."No." := 'H3';
        Head.Name := 'Name H3';
        Head.Insert();
        Line."Head No." := 'H1';
        Line."Line No." := 10;
        Line.Qty := 5;
        Line.Insert();
        Line."Head No." := 'H1';
        Line."Line No." := 20;
        Line.Qty := 7;
        Line.Insert();
        Line."Head No." := 'H3';
        Line."Line No." := 10;
        Line.Qty := 9;
        Line.Insert();
    end;

    local procedure ExportRozl(PortId: Integer; var Head: Record "XP NMO Head"; Name: Text; Utf16: Boolean)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Part: Text;
        Result: Text;
    begin
        TempBlob.CreateOutStream(OutS);
        if not Xmlport.Export(PortId, OutS, Head) then begin
            Observer.ObserveError(Name + ' error');
            exit;
        end;
        if Utf16 then
            TempBlob.CreateInStream(InS, TextEncoding::UTF16)
        else
            TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Result <> '' then
                Result += '|';
            Result += Part;
        end;
        Observer.Observe(Name, Result);
    end;

    [Test]
    procedure ROZL_Utf16MinOnce_OneHeadTwoLines()
    // XP ROZL Utf16 MinOnce: one head with two lines, SetRecFilter.
    var
        Head: Record "XP NMO Head";
    begin
        SeedRozl();
        Head.Get('H1');
        Head.SetRecFilter();
        ExportRozl(Xmlport::"XP ROZL Utf16 MinOnce", Head, 'export', true);
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZL_Utf16MinOnce_OneHeadNoLines()
    // XP ROZL Utf16 MinOnce: one head without lines, SetRecFilter.
    var
        Head: Record "XP NMO Head";
    begin
        SeedRozl();
        Head.Get('H2');
        Head.SetRecFilter();
        ExportRozl(Xmlport::"XP ROZL Utf16 MinOnce", Head, 'export', true);
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H2</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZL_Utf16MinOnce_NoHead()
    // XP ROZL Utf16 MinOnce: a filter that selects no head.
    var
        Head: Record "XP NMO Head";
    begin
        SeedRozl();
        Head.SetRange("No.", 'NONE');
        ExportRozl(Xmlport::"XP ROZL Utf16 MinOnce", Head, 'export', true);
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZL_Utf16MinOnce_TwoHeads()
    // XP ROZL Utf16 MinOnce: a filter that selects two heads, the first without lines.
    var
        Head: Record "XP NMO Head";
    begin
        SeedRozl();
        Head.SetFilter("No.", 'H2|H3');
        ExportRozl(Xmlport::"XP ROZL Utf16 MinOnce", Head, 'export', true);
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H2</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZL_Utf8MinOnce_OneHeadTwoLines()
    // XP ROZL Utf8 MinOnce: one head with two lines, SetRecFilter.
    var
        Head: Record "XP NMO Head";
    begin
        SeedRozl();
        Head.Get('H1');
        Head.SetRecFilter();
        ExportRozl(Xmlport::"XP ROZL Utf8 MinOnce", Head, 'export', false);
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZL_Utf8MinOnce_OneHeadNoLines()
    // XP ROZL Utf8 MinOnce: one head without lines, SetRecFilter.
    var
        Head: Record "XP NMO Head";
    begin
        SeedRozl();
        Head.Get('H2');
        Head.SetRecFilter();
        ExportRozl(Xmlport::"XP ROZL Utf8 MinOnce", Head, 'export', false);
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H2</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZL_Utf8MinOnce_NoHead()
    // XP ROZL Utf8 MinOnce: a filter that selects no head.
    var
        Head: Record "XP NMO Head";
    begin
        SeedRozl();
        Head.SetRange("No.", 'NONE');
        ExportRozl(Xmlport::"XP ROZL Utf8 MinOnce", Head, 'export', false);
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZL_Utf8MinOnce_TwoHeads()
    // XP ROZL Utf8 MinOnce: a filter that selects two heads, the first without lines.
    var
        Head: Record "XP NMO Head";
    begin
        SeedRozl();
        Head.SetFilter("No.", 'H2|H3');
        ExportRozl(Xmlport::"XP ROZL Utf8 MinOnce", Head, 'export', false);
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H2</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZL_Utf16Default_OneHeadTwoLines()
    // XP ROZL Utf16 Default: one head with two lines, SetRecFilter.
    var
        Head: Record "XP NMO Head";
    begin
        SeedRozl();
        Head.Get('H1');
        Head.SetRecFilter();
        ExportRozl(Xmlport::"XP ROZL Utf16 Default", Head, 'export', true);
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZL_Utf16Default_OneHeadNoLines()
    // XP ROZL Utf16 Default: one head without lines, SetRecFilter.
    var
        Head: Record "XP NMO Head";
    begin
        SeedRozl();
        Head.Get('H2');
        Head.SetRecFilter();
        ExportRozl(Xmlport::"XP ROZL Utf16 Default", Head, 'export', true);
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H2</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZL_Utf16Default_NoHead()
    // XP ROZL Utf16 Default: a filter that selects no head.
    var
        Head: Record "XP NMO Head";
    begin
        SeedRozl();
        Head.SetRange("No.", 'NONE');
        ExportRozl(Xmlport::"XP ROZL Utf16 Default", Head, 'export', true);
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZL_Utf16Default_TwoHeads()
    // XP ROZL Utf16 Default: a filter that selects two heads, the first without lines.
    var
        Head: Record "XP NMO Head";
    begin
        SeedRozl();
        Head.SetFilter("No.", 'H2|H3');
        ExportRozl(Xmlport::"XP ROZL Utf16 Default", Head, 'export', true);
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H2</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    // ROZE_*: the ROZL root with the trigger bodies of the partner EDI ports as they are written (al-runner issue 6924,
    // follow-up of the ROZL cells): six root text elements and three line text elements (MinOccurs = Once and MaxOccurs =
    // Once on the root ones), the root OnAfterGetRecord with a local DateTime (a constant here instead of CurrentDateTime),
    // Format with a picture and an if/else on a field of its own record, the line OnAfterGetRecord with a local record of a
    // third table, Clear and GetBySystemId on a field of its own record. Xmlports 75214 (no Encoding, UTF-16) and 75215
    // (Encoding = UTF8) at the end of this file on tables 75211-75213. Heads: H1 in test mode with lines 10 (source S1)
    // and 20 (S2), H2 not in test mode without lines, H3 not in test mode with line 10 (S2). Each port runs as the app
    // calls it: Head.SetRecFilter(), ClearLastError(), Ok := Xmlport.Export(Id, OutStream, Head), GetLastErrorText if not Ok.
    // The partner line element links three fields of the envelope key; these cells link one.
    local procedure SeedRoze()
    var
        Head: Record "XP ROZE Head";
        Line: Record "XP ROZE Line";
        Source1: Record "XP ROZE Source";
        Source2: Record "XP ROZE Source";
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Source1.DeleteAll();
        Source1."No." := 'S1';
        Source1.Insert();
        Source2."No." := 'S2';
        Source2.Insert();
        Head."No." := 'H1';
        Head."Test Mode" := true;
        Head.Insert();
        Head."No." := 'H2';
        Head."Test Mode" := false;
        Head.Insert();
        Head."No." := 'H3';
        Head."Test Mode" := false;
        Head.Insert();
        Line."Head No." := 'H1';
        Line."Line No." := 10;
        Line."Source SystemId" := Source1.SystemId;
        Line.Insert();
        Line."Head No." := 'H1';
        Line."Line No." := 20;
        Line."Source SystemId" := Source2.SystemId;
        Line.Insert();
        Line."Head No." := 'H3';
        Line."Line No." := 10;
        Line."Source SystemId" := Source2.SystemId;
        Line.Insert();
    end;

    local procedure ExportRoze(PortId: Integer; var Head: Record "XP ROZE Head"; Name: Text; Utf16: Boolean)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Part: Text;
        Result: Text;
        Ok: Boolean;
    begin
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        Ok := Xmlport.Export(PortId, OutS, Head);
        if not Ok then begin
            Observer.Observe(Name + ' error', GetLastErrorText());
            exit;
        end;
        if Utf16 then
            TempBlob.CreateInStream(InS, TextEncoding::UTF16)
        else
            TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Result <> '' then
                Result += '|';
            Result += Part;
        end;
        Observer.Observe(Name, Result);
    end;

    [Test]
    procedure ROZE_Utf16_TestHeadTwoLines()
    // XP ROZE Utf16: a head in test mode with two lines, SetRecFilter.
    var
        Head: Record "XP ROZE Head";
    begin
        SeedRoze();
        Head.Get('H1');
        Head.SetRecFilter();
        ExportRoze(Xmlport::"XP ROZE Utf16", Head, 'export', true);
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <ReceiverID />|  <DocumentDate>2026010230405</DocumentDate>|  <DocumentNumber />|  <TestIndicator>T</TestIndicator>|  <Version />|  <Line>|    <MessageReferenceNumber>S1</MessageReferenceNumber>|    <referenceIdentification />|    <Status />|  </Line>|  <Line>|    <MessageReferenceNumber>S2</MessageReferenceNumber>|    <referenceIdentification />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZE_Utf16_ProdHeadOneLine()
    // XP ROZE Utf16: a head not in test mode with one line, SetRecFilter.
    var
        Head: Record "XP ROZE Head";
    begin
        SeedRoze();
        Head.Get('H3');
        Head.SetRecFilter();
        ExportRoze(Xmlport::"XP ROZE Utf16", Head, 'export', true);
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <ReceiverID />|  <DocumentDate>2026010230405</DocumentDate>|  <DocumentNumber />|  <TestIndicator>P</TestIndicator>|  <Version />|  <Line>|    <MessageReferenceNumber>S2</MessageReferenceNumber>|    <referenceIdentification />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZE_Utf16_HeadNoLines()
    // XP ROZE Utf16: a head without lines, SetRecFilter.
    var
        Head: Record "XP ROZE Head";
    begin
        SeedRoze();
        Head.Get('H2');
        Head.SetRecFilter();
        ExportRoze(Xmlport::"XP ROZE Utf16", Head, 'export', true);
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <ReceiverID />|  <DocumentDate>2026010230405</DocumentDate>|  <DocumentNumber />|  <TestIndicator>P</TestIndicator>|  <Version />|  <Line>|    <MessageReferenceNumber />|    <referenceIdentification />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZE_Utf16_NoHead()
    // XP ROZE Utf16: a filter that selects no head.
    var
        Head: Record "XP ROZE Head";
    begin
        SeedRoze();
        Head.SetRange("No.", 'NONE');
        ExportRoze(Xmlport::"XP ROZE Utf16", Head, 'export', true);
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZE_Utf16_TwoHeads()
    // XP ROZE Utf16: a filter that selects two heads, the first without lines.
    var
        Head: Record "XP ROZE Head";
    begin
        SeedRoze();
        Head.SetFilter("No.", 'H2|H3');
        ExportRoze(Xmlport::"XP ROZE Utf16", Head, 'export', true);
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <ReceiverID />|  <DocumentDate>2026010230405</DocumentDate>|  <DocumentNumber />|  <TestIndicator>P</TestIndicator>|  <Version />|  <Line>|    <MessageReferenceNumber />|    <referenceIdentification />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZE_Utf8_TestHeadTwoLines()
    // XP ROZE Utf8: a head in test mode with two lines, SetRecFilter.
    var
        Head: Record "XP ROZE Head";
    begin
        SeedRoze();
        Head.Get('H1');
        Head.SetRecFilter();
        ExportRoze(Xmlport::"XP ROZE Utf8", Head, 'export', false);
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <ReceiverID />|  <DocumentDate>2026010230405</DocumentDate>|  <DocumentNumber />|  <TestIndicator>T</TestIndicator>|  <Version />|  <Line>|    <MessageReferenceNumber>S1</MessageReferenceNumber>|    <referenceIdentification />|    <Status />|  </Line>|  <Line>|    <MessageReferenceNumber>S2</MessageReferenceNumber>|    <referenceIdentification />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZE_Utf8_ProdHeadOneLine()
    // XP ROZE Utf8: a head not in test mode with one line, SetRecFilter.
    var
        Head: Record "XP ROZE Head";
    begin
        SeedRoze();
        Head.Get('H3');
        Head.SetRecFilter();
        ExportRoze(Xmlport::"XP ROZE Utf8", Head, 'export', false);
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <ReceiverID />|  <DocumentDate>2026010230405</DocumentDate>|  <DocumentNumber />|  <TestIndicator>P</TestIndicator>|  <Version />|  <Line>|    <MessageReferenceNumber>S2</MessageReferenceNumber>|    <referenceIdentification />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZE_Utf8_HeadNoLines()
    // XP ROZE Utf8: a head without lines, SetRecFilter.
    var
        Head: Record "XP ROZE Head";
    begin
        SeedRoze();
        Head.Get('H2');
        Head.SetRecFilter();
        ExportRoze(Xmlport::"XP ROZE Utf8", Head, 'export', false);
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <ReceiverID />|  <DocumentDate>2026010230405</DocumentDate>|  <DocumentNumber />|  <TestIndicator>P</TestIndicator>|  <Version />|  <Line>|    <MessageReferenceNumber />|    <referenceIdentification />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZE_Utf8_NoHead()
    // XP ROZE Utf8: a filter that selects no head.
    var
        Head: Record "XP ROZE Head";
    begin
        SeedRoze();
        Head.SetRange("No.", 'NONE');
        ExportRoze(Xmlport::"XP ROZE Utf8", Head, 'export', false);
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZE_Utf8_TwoHeads()
    // XP ROZE Utf8: a filter that selects two heads, the first without lines.
    var
        Head: Record "XP ROZE Head";
    begin
        SeedRoze();
        Head.SetFilter("No.", 'H2|H3');
        ExportRoze(Xmlport::"XP ROZE Utf8", Head, 'export', false);
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <ReceiverID />|  <DocumentDate>2026010230405</DocumentDate>|  <DocumentNumber />|  <TestIndicator>P</TestIndicator>|  <Version />|  <Line>|    <MessageReferenceNumber />|    <referenceIdentification />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;
}

xmlport 75207 "XP ROZL Utf16 MinOnce"
{
    // local object: root table element with MaxOccurs = Once and MinOccurs = Zero, no Encoding (UTF-16), text elements with MinOccurs = Once and MaxOccurs = Once, a linked line table element with MinOccurs = Once and MaxOccurs = Unbounded.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;

    schema
    {
        tableelement(Document; "XP NMO Head")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(SenderID)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            tableelement(Line; "XP NMO Line")
            {
                MaxOccurs = Unbounded;
                MinOccurs = Once;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference) { }
                textelement(Status) { }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 75208 "XP ROZL Utf8 MinOnce"
{
    // local object: root table element with MaxOccurs = Once and MinOccurs = Zero, Encoding = UTF8, text elements with MinOccurs = Once and MaxOccurs = Once, a linked line table element with MinOccurs = Once and MaxOccurs = Unbounded.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP NMO Head")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(SenderID)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            tableelement(Line; "XP NMO Line")
            {
                MaxOccurs = Unbounded;
                MinOccurs = Once;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference) { }
                textelement(Status) { }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 75209 "XP ROZL Utf16 Default"
{
    // local object: root table element with MaxOccurs = Once and MinOccurs = Zero, no Encoding (UTF-16), no MinOccurs or MaxOccurs below the root (control).
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;

    schema
    {
        tableelement(Document; "XP NMO Head")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(SenderID)
            {
                TextType = Text;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
            }
            tableelement(Line; "XP NMO Line")
            {
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference) { }
                textelement(Status) { }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

table 75211 "XP ROZE Head"
{
    // local object: the heads of the ROZE ports (the envelope header of the partner ports).
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Test Mode"; Boolean) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 75212 "XP ROZE Line"
{
    // local object: the lines of the ROZE ports, each pointing at a XP ROZE Source row by its SystemId.
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Head No."; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; "Source SystemId"; Guid) { }
    }

    keys
    {
        key(PK; "Head No.", "Line No.") { Clustered = true; }
    }
}

table 75213 "XP ROZE Source"
{
    // local object: the third table the line trigger reads by SystemId (the posted document of the partner ports).
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

xmlport 75214 "XP ROZE Utf16"
{
    // local object: the partner EDI export port as written, on local tables, no Encoding (UTF-16).
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;

    schema
    {
        tableelement(Document; "XP ROZE Head")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(SenderID)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            textelement(ReceiverID)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            textelement(DocumentDate)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            textelement(TestIndicator)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            textelement(Version)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            tableelement(Line; "XP ROZE Line")
            {
                MaxOccurs = Unbounded;
                MinOccurs = Once;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(MessageReferenceNumber) { }
                textelement(referenceIdentification) { }
                textelement(Status) { }

                trigger OnAfterGetRecord()
                var
                    SourceDoc: Record "XP ROZE Source";
                begin
                    Clear(SourceDoc);
                    SourceDoc.GetBySystemId(Line."Source SystemId");
                    MessageReferenceNumber := SourceDoc."No.";
                end;
            }

            trigger OnAfterGetRecord()
            var
                DT_DocumentDate: DateTime;
            begin
                DT_DocumentDate := CreateDateTime(20260102D, 030405T);
                DocumentDate := Format(DT_DocumentDate, 0, '<Year4><Month,2><Day,2><Hours24><Minutes,2><Seconds,2>');
                if Document."Test Mode" then
                    TestIndicator := 'T'
                else
                    TestIndicator := 'P';
            end;
        }
    }
}

xmlport 75215 "XP ROZE Utf8"
{
    // local object: the partner EDI export port as written, on local tables, Encoding = UTF8 (control).
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP ROZE Head")
        {
            MaxOccurs = Once;
            MinOccurs = Zero;
            textelement(SenderID)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            textelement(ReceiverID)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            textelement(DocumentDate)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            textelement(TestIndicator)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            textelement(Version)
            {
                TextType = Text;
                MinOccurs = Once;
                MaxOccurs = Once;
            }
            tableelement(Line; "XP ROZE Line")
            {
                MaxOccurs = Unbounded;
                MinOccurs = Once;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(MessageReferenceNumber) { }
                textelement(referenceIdentification) { }
                textelement(Status) { }

                trigger OnAfterGetRecord()
                var
                    SourceDoc: Record "XP ROZE Source";
                begin
                    Clear(SourceDoc);
                    SourceDoc.GetBySystemId(Line."Source SystemId");
                    MessageReferenceNumber := SourceDoc."No.";
                end;
            }

            trigger OnAfterGetRecord()
            var
                DT_DocumentDate: DateTime;
            begin
                DT_DocumentDate := CreateDateTime(20260102D, 030405T);
                DocumentDate := Format(DT_DocumentDate, 0, '<Year4><Month,2><Day,2><Hours24><Minutes,2><Seconds,2>');
                if Document."Test Mode" then
                    TestIndicator := 'T'
                else
                    TestIndicator := 'P';
            end;
        }
    }
}
