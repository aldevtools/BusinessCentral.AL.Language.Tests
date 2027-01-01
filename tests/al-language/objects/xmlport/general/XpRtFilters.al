// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), System Application codeunit "Temp Blob"; xmlports 51300-51399, test codeunit 50362
// local object: the root and linked line trigger bodies, run forms and head sets of an Xml export are what is under test.
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (standalone extension first, then this file); every literal asserted below is what
//   those tiers produced, identical on all three. The corpus CI matrix checks the three versions again. Al-runner issue 6924, runner pull request 10570
//   (XmlPort export, root with linked lines, trigger bodies run on export).
//   Ports: Format = Xml, FormatEvaluate = Legacy, Direction = Export, no request page; root table element MaxOccurs = Once and MinOccurs = Zero on
//   XP RT Head with the text elements SenderID and DocumentNumber (MinOccurs = Once, MaxOccurs = Once), a linked line table element on XP RT Line
//   (LinkFields = "Head No." = field("No.")) with the text elements Reference and Status; each port exists in UTF-16 (no Encoding, "XP RT U16 ...")
//   and in UTF-8 (Encoding = UTF8, "XP RT Utf8 ..."). Documents are read back in the port's encoding and joined with |.
//   Data: heads H01 .. H40 (H01 lines 10 and 20, H02 no line, H03 line 10, H04 lines 10, 20 and 30, H05 lines 10 and 15 with another head version).
// Facts: a passed head record selects the heads (the first one is written); a passed line record does not select a head: the first head of the table
//   is written (H01) and its lines are filtered by the line record (Head No. H03: one empty line element; Line No. 20: only line 20). Two LinkFields
//   pairs need both to match (H05 version V1: line 10 only; version V2: line 15 only; version V3: an empty line element), one pair ignores the
//   head version. The passed head record's key and direction decide which head is first (descending: H03 of H01..H03; key Name, names in reverse
//   order: H03; both: H01); the passed line record's direction and key order the lines (descending: 20, 10; key Qty: 10, 20; Qty descending: 20, 10).
//   A line SourceTableView sorting Qty descending orders the lines (H01: 20, 10; H04: 20, 10, 30) and where(Qty = filter(>=7)) keeps line 20 of H01
//   and H04 and gives an empty line element for H05. The instance form (SetDestination, SetTableView, Export) writes the same document as the
//   static form, with and without a view.
// BC versions: 27, 28, 29

codeunit 50362 "XP RT Filters"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Seed: Codeunit "XP RT Seed";
        Exp: Codeunit "XP RT Export";

    [Test]
    procedure Filter_Utf16_LineRecord()
    // XP RT Utf16 Base: the passed record is the head (filter on heads) or the line (filters on line fields).
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('head filter H03', Exp.ExportHead(Xmlport::"XP RT U16 Base", Head, true));
        Line.Reset();
        Line.SetRange("Head No.", Seed.HeadNo(3));
        Observer.Observe('line filter Head No. H03', Exp.ExportLine(Xmlport::"XP RT U16 Base", Line, true));
        Line.Reset();
        Line.SetRange("Head No.", Seed.HeadNo(1));
        Observer.Observe('line filter Head No. H01', Exp.ExportLine(Xmlport::"XP RT U16 Base", Line, true));
        Line.Reset();
        Line.SetRange("Line No.", 20);
        Observer.Observe('line filter Line No. 20', Exp.ExportLine(Xmlport::"XP RT U16 Base", Line, true));
        Line.Reset();
        Line.SetRange("Line No.", 10);
        Observer.Observe('line filter Line No. 10', Exp.ExportLine(Xmlport::"XP RT U16 Base", Line, true));
        Line.Reset();
        Line.SetRange("Line No.", 999);
        Observer.Observe('line filter Line No. 999', Exp.ExportLine(Xmlport::"XP RT U16 Base", Line, true));
        Line.Reset();
        Line.SetRange(Qty, 7);
        Observer.Observe('line filter Qty 7', Exp.ExportLine(Xmlport::"XP RT U16 Base", Line, true));
        Line.Reset();
        Observer.Observe('line unfiltered', Exp.ExportLine(Xmlport::"XP RT U16 Base", Line, true));
        Observer.Expect('head filter H03', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('line filter Head No. H03', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('line filter Head No. H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('line filter Line No. 20', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('line filter Line No. 10', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('line filter Line No. 999', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('line filter Qty 7', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('line unfiltered', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Link_Utf16_Base()
    // XP RT Utf16 Base: head H05 has lines of version V1 (line 10) and V2 (line 15); the head version is then changed to V2 and V3.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT U16 Base", Head, true));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT U16 Base", Head, true));
        Head.Get(Seed.HeadNo(5));
        Head.SetRecFilter();
        Observer.Observe('H05', Exp.ExportHead(Xmlport::"XP RT U16 Base", Head, true));
        Head.Get(Seed.HeadNo(5));
        Head.Version := 'V2';
        Head.Modify();
        Head.SetRecFilter();
        Observer.Observe('H05 version V2', Exp.ExportHead(Xmlport::"XP RT U16 Base", Head, true));
        Head.Get(Seed.HeadNo(5));
        Head.Version := 'V3';
        Head.Modify();
        Head.SetRecFilter();
        Observer.Observe('H05 version V3', Exp.ExportHead(Xmlport::"XP RT U16 Base", Head, true));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H05', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference>10/6</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>15/2</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H05 version V2', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference>10/6</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>15/2</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H05 version V3', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference>10/6</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>15/2</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Link_Utf16_Pair2()
    // XP RT Utf16 Pair2: head H05 has lines of version V1 (line 10) and V2 (line 15); the head version is then changed to V2 and V3.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT U16 Pair2", Head, true));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT U16 Pair2", Head, true));
        Head.Get(Seed.HeadNo(5));
        Head.SetRecFilter();
        Observer.Observe('H05', Exp.ExportHead(Xmlport::"XP RT U16 Pair2", Head, true));
        Head.Get(Seed.HeadNo(5));
        Head.Version := 'V2';
        Head.Modify();
        Head.SetRecFilter();
        Observer.Observe('H05 version V2', Exp.ExportHead(Xmlport::"XP RT U16 Pair2", Head, true));
        Head.Get(Seed.HeadNo(5));
        Head.Version := 'V3';
        Head.Modify();
        Head.SetRecFilter();
        Observer.Observe('H05 version V3', Exp.ExportHead(Xmlport::"XP RT U16 Pair2", Head, true));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H05', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference>10/6</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H05 version V2', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference>15/2</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H05 version V3', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Key_Utf16_Head()
    // XP RT Utf16 Base: the passed head record sorted by the primary key, descending, by Name (names reverse the number order) and by Name descending, heads H01..H03.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(3));
        Observer.Observe('H01..H03 default', Exp.ExportHead(Xmlport::"XP RT U16 Base", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(3));
        Head.Ascending(false);
        Observer.Observe('H01..H03 descending', Exp.ExportHead(Xmlport::"XP RT U16 Base", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(3));
        Head.SetCurrentKey(Name);
        Observer.Observe('H01..H03 key Name', Exp.ExportHead(Xmlport::"XP RT U16 Base", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(3));
        Head.SetCurrentKey(Name);
        Head.Ascending(false);
        Observer.Observe('H01..H03 key Name descending', Exp.ExportHead(Xmlport::"XP RT U16 Base", Head, true));
        Observer.Expect('H01..H03 default', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H03 descending', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H03 key Name', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H03 key Name descending', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Key_Utf16_Line()
    // XP RT Utf16 Base: a passed line record (filter Line No. 10|20, so the lines of H01) sorted by the primary key, descending, by Qty and by Qty descending.
    var
        Line: Record "XP RT Line";
    begin
        Seed.Seed();
        Line.Reset();
        Line.SetFilter("Line No.", '10|20');
        Observer.Observe('lines of H01 default', Exp.ExportLine(Xmlport::"XP RT U16 Base", Line, true));
        Line.Reset();
        Line.SetFilter("Line No.", '10|20');
        Line.Ascending(false);
        Observer.Observe('lines of H01 descending', Exp.ExportLine(Xmlport::"XP RT U16 Base", Line, true));
        Line.Reset();
        Line.SetFilter("Line No.", '10|20');
        Line.SetCurrentKey(Qty);
        Observer.Observe('lines of H01 key Qty', Exp.ExportLine(Xmlport::"XP RT U16 Base", Line, true));
        Line.Reset();
        Line.SetFilter("Line No.", '10|20');
        Line.SetCurrentKey(Qty);
        Line.Ascending(false);
        Observer.Observe('lines of H01 key Qty descending', Exp.ExportLine(Xmlport::"XP RT U16 Base", Line, true));
        Observer.Expect('lines of H01 default', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('lines of H01 descending', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('lines of H01 key Qty', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('lines of H01 key Qty descending', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf16_ViewDesc()
    // XP RT Utf16 ViewDesc: the line element has a SourceTableView; heads H01, H04, H05.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT U16 ViewDesc", Head, true));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT U16 ViewDesc", Head, true));
        Head.Get(Seed.HeadNo(5));
        Head.SetRecFilter();
        Observer.Observe('H05', Exp.ExportHead(Xmlport::"XP RT U16 ViewDesc", Head, true));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H05', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference>10/6</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>15/2</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf16_ViewWhere()
    // XP RT Utf16 ViewWhere: the line element has a SourceTableView; heads H01, H04, H05.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT U16 ViewWhere", Head, true));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT U16 ViewWhere", Head, true));
        Head.Get(Seed.HeadNo(5));
        Head.SetRecFilter();
        Observer.Observe('H05', Exp.ExportHead(Xmlport::"XP RT U16 ViewWhere", Head, true));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H05', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Run_Utf16_InstanceForm()
    // XP RT Utf16 Base: run as an instance (SetDestination, SetTableView, Export) with and without a view.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('instance SetTableView H01', Exp.ExportInstance(0, Head, true, true));
        Head.Reset();
        Observer.Observe('instance no SetTableView', Exp.ExportInstance(0, Head, false, true));
        Observer.Expect('instance SetTableView H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('instance no SetTableView', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Filter_Utf8_LineRecord()
    // XP RT Utf8 Base: the passed record is the head (filter on heads) or the line (filters on line fields).
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('head filter H03', Exp.ExportHead(Xmlport::"XP RT Utf8 Base", Head, false));
        Line.Reset();
        Line.SetRange("Head No.", Seed.HeadNo(3));
        Observer.Observe('line filter Head No. H03', Exp.ExportLine(Xmlport::"XP RT Utf8 Base", Line, false));
        Line.Reset();
        Line.SetRange("Head No.", Seed.HeadNo(1));
        Observer.Observe('line filter Head No. H01', Exp.ExportLine(Xmlport::"XP RT Utf8 Base", Line, false));
        Line.Reset();
        Line.SetRange("Line No.", 20);
        Observer.Observe('line filter Line No. 20', Exp.ExportLine(Xmlport::"XP RT Utf8 Base", Line, false));
        Line.Reset();
        Line.SetRange("Line No.", 10);
        Observer.Observe('line filter Line No. 10', Exp.ExportLine(Xmlport::"XP RT Utf8 Base", Line, false));
        Line.Reset();
        Line.SetRange("Line No.", 999);
        Observer.Observe('line filter Line No. 999', Exp.ExportLine(Xmlport::"XP RT Utf8 Base", Line, false));
        Line.Reset();
        Line.SetRange(Qty, 7);
        Observer.Observe('line filter Qty 7', Exp.ExportLine(Xmlport::"XP RT Utf8 Base", Line, false));
        Line.Reset();
        Observer.Observe('line unfiltered', Exp.ExportLine(Xmlport::"XP RT Utf8 Base", Line, false));
        Observer.Expect('head filter H03', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('line filter Head No. H03', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('line filter Head No. H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('line filter Line No. 20', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('line filter Line No. 10', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('line filter Line No. 999', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('line filter Qty 7', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('line unfiltered', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Link_Utf8_Base()
    // XP RT Utf8 Base: head H05 has lines of version V1 (line 10) and V2 (line 15); the head version is then changed to V2 and V3.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT Utf8 Base", Head, false));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT Utf8 Base", Head, false));
        Head.Get(Seed.HeadNo(5));
        Head.SetRecFilter();
        Observer.Observe('H05', Exp.ExportHead(Xmlport::"XP RT Utf8 Base", Head, false));
        Head.Get(Seed.HeadNo(5));
        Head.Version := 'V2';
        Head.Modify();
        Head.SetRecFilter();
        Observer.Observe('H05 version V2', Exp.ExportHead(Xmlport::"XP RT Utf8 Base", Head, false));
        Head.Get(Seed.HeadNo(5));
        Head.Version := 'V3';
        Head.Modify();
        Head.SetRecFilter();
        Observer.Observe('H05 version V3', Exp.ExportHead(Xmlport::"XP RT Utf8 Base", Head, false));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H05', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference>10/6</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>15/2</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H05 version V2', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference>10/6</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>15/2</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H05 version V3', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference>10/6</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>15/2</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Link_Utf8_Pair2()
    // XP RT Utf8 Pair2: head H05 has lines of version V1 (line 10) and V2 (line 15); the head version is then changed to V2 and V3.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT Utf8 Pair2", Head, false));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT Utf8 Pair2", Head, false));
        Head.Get(Seed.HeadNo(5));
        Head.SetRecFilter();
        Observer.Observe('H05', Exp.ExportHead(Xmlport::"XP RT Utf8 Pair2", Head, false));
        Head.Get(Seed.HeadNo(5));
        Head.Version := 'V2';
        Head.Modify();
        Head.SetRecFilter();
        Observer.Observe('H05 version V2', Exp.ExportHead(Xmlport::"XP RT Utf8 Pair2", Head, false));
        Head.Get(Seed.HeadNo(5));
        Head.Version := 'V3';
        Head.Modify();
        Head.SetRecFilter();
        Observer.Observe('H05 version V3', Exp.ExportHead(Xmlport::"XP RT Utf8 Pair2", Head, false));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H05', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference>10/6</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H05 version V2', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference>15/2</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H05 version V3', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Key_Utf8_Head()
    // XP RT Utf8 Base: the passed head record sorted by the primary key, descending, by Name (names reverse the number order) and by Name descending, heads H01..H03.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(3));
        Observer.Observe('H01..H03 default', Exp.ExportHead(Xmlport::"XP RT Utf8 Base", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(3));
        Head.Ascending(false);
        Observer.Observe('H01..H03 descending', Exp.ExportHead(Xmlport::"XP RT Utf8 Base", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(3));
        Head.SetCurrentKey(Name);
        Observer.Observe('H01..H03 key Name', Exp.ExportHead(Xmlport::"XP RT Utf8 Base", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(3));
        Head.SetCurrentKey(Name);
        Head.Ascending(false);
        Observer.Observe('H01..H03 key Name descending', Exp.ExportHead(Xmlport::"XP RT Utf8 Base", Head, false));
        Observer.Expect('H01..H03 default', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H03 descending', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H03 key Name', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H03 key Name descending', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Key_Utf8_Line()
    // XP RT Utf8 Base: a passed line record (filter Line No. 10|20, so the lines of H01) sorted by the primary key, descending, by Qty and by Qty descending.
    var
        Line: Record "XP RT Line";
    begin
        Seed.Seed();
        Line.Reset();
        Line.SetFilter("Line No.", '10|20');
        Observer.Observe('lines of H01 default', Exp.ExportLine(Xmlport::"XP RT Utf8 Base", Line, false));
        Line.Reset();
        Line.SetFilter("Line No.", '10|20');
        Line.Ascending(false);
        Observer.Observe('lines of H01 descending', Exp.ExportLine(Xmlport::"XP RT Utf8 Base", Line, false));
        Line.Reset();
        Line.SetFilter("Line No.", '10|20');
        Line.SetCurrentKey(Qty);
        Observer.Observe('lines of H01 key Qty', Exp.ExportLine(Xmlport::"XP RT Utf8 Base", Line, false));
        Line.Reset();
        Line.SetFilter("Line No.", '10|20');
        Line.SetCurrentKey(Qty);
        Line.Ascending(false);
        Observer.Observe('lines of H01 key Qty descending', Exp.ExportLine(Xmlport::"XP RT Utf8 Base", Line, false));
        Observer.Expect('lines of H01 default', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('lines of H01 descending', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('lines of H01 key Qty', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('lines of H01 key Qty descending', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf8_ViewDesc()
    // XP RT Utf8 ViewDesc: the line element has a SourceTableView; heads H01, H04, H05.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT Utf8 ViewDesc", Head, false));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT Utf8 ViewDesc", Head, false));
        Head.Get(Seed.HeadNo(5));
        Head.SetRecFilter();
        Observer.Observe('H05', Exp.ExportHead(Xmlport::"XP RT Utf8 ViewDesc", Head, false));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H05', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference>10/6</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>15/2</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf8_ViewWhere()
    // XP RT Utf8 ViewWhere: the line element has a SourceTableView; heads H01, H04, H05.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT Utf8 ViewWhere", Head, false));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT Utf8 ViewWhere", Head, false));
        Head.Get(Seed.HeadNo(5));
        Head.SetRecFilter();
        Observer.Observe('H05', Exp.ExportHead(Xmlport::"XP RT Utf8 ViewWhere", Head, false));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H05', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Run_Utf8_InstanceForm()
    // XP RT Utf8 Base: run as an instance (SetDestination, SetTableView, Export) with and without a view.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('instance SetTableView H01', Exp.ExportInstance(0, Head, true, false));
        Head.Reset();
        Observer.Observe('instance no SetTableView', Exp.ExportInstance(0, Head, false, false));
        Observer.Expect('instance SetTableView H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('instance no SetTableView', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

}

xmlport 51346 "XP RT U16 Base"
{
    // local object: Utf16, the ROZL shape (control): one link pair, no view.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;

    schema
    {
        tableelement(Document; "XP RT Head")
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
            tableelement(Line; "XP RT Line")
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

xmlport 51347 "XP RT U16 Pair2"
{
    // local object: Utf16, two LinkFields pairs: head number and head version.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;

    schema
    {
        tableelement(Document; "XP RT Head")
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
            tableelement(Line; "XP RT Line")
            {
                MaxOccurs = Unbounded;
                MinOccurs = Once;
                LinkTable = Document;
                LinkFields = "Head No." = field("No."), "Head Version" = field(Version);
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

xmlport 51348 "XP RT U16 ViewDesc"
{
    // local object: Utf16, the line SourceTableView sorts by Qty descending.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;

    schema
    {
        tableelement(Document; "XP RT Head")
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
            tableelement(Line; "XP RT Line")
            {
                MaxOccurs = Unbounded;
                MinOccurs = Once;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                SourceTableView = sorting(Qty) order(descending);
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

xmlport 51349 "XP RT U16 ViewWhere"
{
    // local object: Utf16, the line SourceTableView keeps Qty 7 and above.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;

    schema
    {
        tableelement(Document; "XP RT Head")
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
            tableelement(Line; "XP RT Line")
            {
                MaxOccurs = Unbounded;
                MinOccurs = Once;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                SourceTableView = where(Qty = filter(>=7));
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

xmlport 51350 "XP RT Utf8 Base"
{
    // local object: Utf8, the ROZL shape (control): one link pair, no view.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP RT Head")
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
            tableelement(Line; "XP RT Line")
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

xmlport 51351 "XP RT Utf8 Pair2"
{
    // local object: Utf8, two LinkFields pairs: head number and head version.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP RT Head")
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
            tableelement(Line; "XP RT Line")
            {
                MaxOccurs = Unbounded;
                MinOccurs = Once;
                LinkTable = Document;
                LinkFields = "Head No." = field("No."), "Head Version" = field(Version);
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

xmlport 51352 "XP RT Utf8 ViewDesc"
{
    // local object: Utf8, the line SourceTableView sorts by Qty descending.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP RT Head")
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
            tableelement(Line; "XP RT Line")
            {
                MaxOccurs = Unbounded;
                MinOccurs = Once;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                SourceTableView = sorting(Qty) order(descending);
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

xmlport 51353 "XP RT Utf8 ViewWhere"
{
    // local object: Utf8, the line SourceTableView keeps Qty 7 and above.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        tableelement(Document; "XP RT Head")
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
            tableelement(Line; "XP RT Line")
            {
                MaxOccurs = Unbounded;
                MinOccurs = Once;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                SourceTableView = where(Qty = filter(>=7));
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
