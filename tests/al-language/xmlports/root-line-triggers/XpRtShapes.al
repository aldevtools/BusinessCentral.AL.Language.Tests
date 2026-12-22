// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), System Application codeunit "Temp Blob"; xmlports 51300-51399, test codeunits 50360 and 50361
// local object: the root and linked line trigger bodies, run forms and head sets of an Xml export are what is under test.
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (standalone extension first, then this file); every literal asserted below is what
//   those tiers produced, identical on all three. The corpus CI matrix checks the three versions again. Al-runner issue 6924, runner pull request 10570
//   (XmlPort export, root with linked lines, trigger bodies run on export).
//   Ports: Format = Xml, FormatEvaluate = Legacy, Direction = Export, no request page; root table element MaxOccurs = Once and MinOccurs = Zero on
//   XP RT Head with the text elements SenderID and DocumentNumber (MinOccurs = Once, MaxOccurs = Once), a linked line table element on XP RT Line
//   (LinkFields = "Head No." = field("No.")) with the text elements Reference and Status; each port exists in UTF-16 (no Encoding, "XP RT U16 ...")
//   and in UTF-8 (Encoding = UTF8, "XP RT Utf8 ..."). Documents are read back in the port's encoding and joined with |.
//   Data: heads H01 .. H40 (H01 lines 10 and 20, H02 no line, H03 line 10, H04 lines 10, 20 and 30, H05 lines 10 and 15 with another head version).
// Facts (XP RT Heads): the export writes the first head of the set and its lines, whatever the number of heads in the set and in both encodings:
//   0 heads: only the XML declaration; 1, 2, 3, 4, 5, 12 and 40 heads (H01 .. H<k>): the document of H01; a set that starts at H02, H03, H04 or H05:
//   the document of its first head. A head without a line gets one empty line element (the line trigger does not run for it).
// Facts (XP RT Assign): a text element keeps its last value, so a line whose trigger skips the assignment writes the value of the line before it:
//   assignment on both lines: 10/5 and 20/7; on the first line only: 10/5 on both lines; on the second only: the first line is empty, the second 20/7;
//   on neither: both empty; if/else: the then branch sets Reference, the else branch sets Status and Reference keeps a10; case without else: the
//   line number that matches no branch keeps the value of the line before; a for loop that runs once assigns, one that runs never does not;
//   an exit before the assignment on line 20 repeats the value of line 10 (line 30 assigns again); assigning only a field of the line record or an
//   empty trigger leaves every text element empty. A root assignment that is skipped (or a root trigger that assigns another element) leaves
//   DocumentNumber empty for every head; a conditional root assignment is empty for the heads it skips; extra text elements that no trigger sets are empty.
// BC versions: 27, 28, 29

codeunit 50360 "XP RT Heads"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Seed: Codeunit "XP RT Seed";
        Exp: Codeunit "XP RT Export";

    [Test]
    procedure Heads_Utf16_0to2()
    // XP RT Utf16 Base: the first k heads H01..H<k> (SetRange on No.).
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Reset();
        Head.SetRange("No.", 'NONE');
        Observer.Observe('heads 0', Exp.ExportHead(Xmlport::"XP RT U16 Base", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(1));
        Observer.Observe('heads 1', Exp.ExportHead(Xmlport::"XP RT U16 Base", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(2));
        Observer.Observe('heads 2', Exp.ExportHead(Xmlport::"XP RT U16 Base", Head, true));
        Observer.Expect('heads 0', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>');
        Observer.Expect('heads 1', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('heads 2', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Heads_Utf16_3to5()
    // XP RT Utf16 Base: the first k heads H01..H<k> (SetRange on No.).
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(3));
        Observer.Observe('heads 3', Exp.ExportHead(Xmlport::"XP RT U16 Base", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('heads 4', Exp.ExportHead(Xmlport::"XP RT U16 Base", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(5));
        Observer.Observe('heads 5', Exp.ExportHead(Xmlport::"XP RT U16 Base", Head, true));
        Observer.Expect('heads 3', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('heads 4', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('heads 5', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Heads_Utf16_Many()
    // XP RT Utf16 Base: the first k heads H01..H<k> (SetRange on No.).
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(12));
        Observer.Observe('heads 12', Exp.ExportHead(Xmlport::"XP RT U16 Base", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(40));
        Observer.Observe('heads 40', Exp.ExportHead(Xmlport::"XP RT U16 Base", Head, true));
        Observer.Expect('heads 12', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('heads 40', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Heads_Utf16_LaterStart()
    // XP RT Utf16 Base: head sets that start at H02..H05.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(2), Seed.HeadNo(5));
        Observer.Observe('heads 2..5', Exp.ExportHead(Xmlport::"XP RT U16 Base", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(3), Seed.HeadNo(5));
        Observer.Observe('heads 3..5', Exp.ExportHead(Xmlport::"XP RT U16 Base", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(4), Seed.HeadNo(5));
        Observer.Observe('heads 4..5', Exp.ExportHead(Xmlport::"XP RT U16 Base", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(5), Seed.HeadNo(5));
        Observer.Observe('heads 5..5', Exp.ExportHead(Xmlport::"XP RT U16 Base", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(2), Seed.HeadNo(3));
        Observer.Observe('heads 2..3', Exp.ExportHead(Xmlport::"XP RT U16 Base", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(3), Seed.HeadNo(4));
        Observer.Observe('heads 3..4', Exp.ExportHead(Xmlport::"XP RT U16 Base", Head, true));
        Observer.Expect('heads 2..5', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('heads 3..5', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('heads 4..5', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('heads 5..5', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference>10/6</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>15/2</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('heads 2..3', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('heads 3..4', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Heads_Utf16_Filters()
    // XP RT Utf16 Base: no filter, SetRecFilter and an OR filter on the head.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Observer.Observe('unfiltered', Exp.ExportHead(Xmlport::"XP RT U16 Base", Head, true));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('recfilter H04', Exp.ExportHead(Xmlport::"XP RT U16 Base", Head, true));
        Head.Reset();
        Head.SetFilter("No.", 'H03|H05');
        Observer.Observe('or filter H03|H05', Exp.ExportHead(Xmlport::"XP RT U16 Base", Head, true));
        Observer.Expect('unfiltered', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('recfilter H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('or filter H03|H05', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Heads_Utf8_0to2()
    // XP RT Utf8 Base: the first k heads H01..H<k> (SetRange on No.).
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Reset();
        Head.SetRange("No.", 'NONE');
        Observer.Observe('heads 0', Exp.ExportHead(Xmlport::"XP RT Utf8 Base", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(1));
        Observer.Observe('heads 1', Exp.ExportHead(Xmlport::"XP RT Utf8 Base", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(2));
        Observer.Observe('heads 2', Exp.ExportHead(Xmlport::"XP RT Utf8 Base", Head, false));
        Observer.Expect('heads 0', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Expect('heads 1', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('heads 2', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Heads_Utf8_3to5()
    // XP RT Utf8 Base: the first k heads H01..H<k> (SetRange on No.).
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(3));
        Observer.Observe('heads 3', Exp.ExportHead(Xmlport::"XP RT Utf8 Base", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('heads 4', Exp.ExportHead(Xmlport::"XP RT Utf8 Base", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(5));
        Observer.Observe('heads 5', Exp.ExportHead(Xmlport::"XP RT Utf8 Base", Head, false));
        Observer.Expect('heads 3', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('heads 4', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('heads 5', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Heads_Utf8_Many()
    // XP RT Utf8 Base: the first k heads H01..H<k> (SetRange on No.).
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(12));
        Observer.Observe('heads 12', Exp.ExportHead(Xmlport::"XP RT Utf8 Base", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(40));
        Observer.Observe('heads 40', Exp.ExportHead(Xmlport::"XP RT Utf8 Base", Head, false));
        Observer.Expect('heads 12', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('heads 40', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Heads_Utf8_LaterStart()
    // XP RT Utf8 Base: head sets that start at H02..H05.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(2), Seed.HeadNo(5));
        Observer.Observe('heads 2..5', Exp.ExportHead(Xmlport::"XP RT Utf8 Base", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(3), Seed.HeadNo(5));
        Observer.Observe('heads 3..5', Exp.ExportHead(Xmlport::"XP RT Utf8 Base", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(4), Seed.HeadNo(5));
        Observer.Observe('heads 4..5', Exp.ExportHead(Xmlport::"XP RT Utf8 Base", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(5), Seed.HeadNo(5));
        Observer.Observe('heads 5..5', Exp.ExportHead(Xmlport::"XP RT Utf8 Base", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(2), Seed.HeadNo(3));
        Observer.Observe('heads 2..3', Exp.ExportHead(Xmlport::"XP RT Utf8 Base", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(3), Seed.HeadNo(4));
        Observer.Observe('heads 3..4', Exp.ExportHead(Xmlport::"XP RT Utf8 Base", Head, false));
        Observer.Expect('heads 2..5', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('heads 3..5', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('heads 4..5', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('heads 5..5', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference>10/6</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>15/2</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('heads 2..3', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('heads 3..4', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Heads_Utf8_Filters()
    // XP RT Utf8 Base: no filter, SetRecFilter and an OR filter on the head.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Observer.Observe('unfiltered', Exp.ExportHead(Xmlport::"XP RT Utf8 Base", Head, false));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('recfilter H04', Exp.ExportHead(Xmlport::"XP RT Utf8 Base", Head, false));
        Head.Reset();
        Head.SetFilter("No.", 'H03|H05');
        Observer.Observe('or filter H03|H05', Exp.ExportHead(Xmlport::"XP RT Utf8 Base", Head, false));
        Observer.Expect('unfiltered', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('recfilter H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('or filter H03|H05', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

}

codeunit 50361 "XP RT Assign"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Seed: Codeunit "XP RT Seed";
        Exp: Codeunit "XP RT Export";

    [Test]
    procedure Line_Utf16_All()
    // XP RT U16 LAll: H01 (lines 10, 20), H02 (none), H03 (line 10), H04 (lines 10, 20, 30), each alone, then H01..H04 as one set.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT U16 LAll", Head, true));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT U16 LAll", Head, true));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT U16 LAll", Head, true));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT U16 LAll", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT U16 LAll", Head, true));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_First()
    // XP RT U16 LFirst: H01 (lines 10, 20), H02 (none), H03 (line 10), H04 (lines 10, 20, 30), each alone, then H01..H04 as one set.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT U16 LFirst", Head, true));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT U16 LFirst", Head, true));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT U16 LFirst", Head, true));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT U16 LFirst", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT U16 LFirst", Head, true));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_Second()
    // XP RT U16 LSecond: H01 (lines 10, 20), H02 (none), H03 (line 10), H04 (lines 10, 20, 30), each alone, then H01..H04 as one set.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT U16 LSecond", Head, true));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT U16 LSecond", Head, true));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT U16 LSecond", Head, true));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT U16 LSecond", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT U16 LSecond", Head, true));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_Neither()
    // XP RT U16 LNeither: H01 (lines 10, 20), H02 (none), H03 (line 10), H04 (lines 10, 20, 30), each alone, then H01..H04 as one set.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT U16 LNeither", Head, true));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT U16 LNeither", Head, true));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT U16 LNeither", Head, true));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT U16 LNeither", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT U16 LNeither", Head, true));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_IfElse()
    // XP RT U16 LIfElse: H01 (lines 10, 20), H02 (none), H03 (line 10), H04 (lines 10, 20, 30), each alone, then H01..H04 as one set.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT U16 LIfElse", Head, true));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT U16 LIfElse", Head, true));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT U16 LIfElse", Head, true));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT U16 LIfElse", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT U16 LIfElse", Head, true));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>a10</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>a10</Reference>|    <Status>b20</Status>|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>a10</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>a10</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>a10</Reference>|    <Status>b20</Status>|  </Line>|  <Line>|    <Reference>a10</Reference>|    <Status>b30</Status>|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>a10</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>a10</Reference>|    <Status>b20</Status>|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_Case()
    // XP RT U16 LCase: H01 (lines 10, 20), H02 (none), H03 (line 10), H04 (lines 10, 20, 30), each alone, then H01..H04 as one set.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT U16 LCase", Head, true));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT U16 LCase", Head, true));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT U16 LCase", Head, true));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT U16 LCase", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT U16 LCase", Head, true));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>ten</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>twenty</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>ten</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>ten</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>twenty</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>twenty</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>ten</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>twenty</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_CaseElse()
    // XP RT U16 LCaseElse: H01 (lines 10, 20), H02 (none), H03 (line 10), H04 (lines 10, 20, 30), each alone, then H01..H04 as one set.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT U16 LCaseElse", Head, true));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT U16 LCaseElse", Head, true));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT U16 LCaseElse", Head, true));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT U16 LCaseElse", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT U16 LCaseElse", Head, true));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>ten</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>ten</Reference>|    <Status>other20</Status>|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>ten</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>ten</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>ten</Reference>|    <Status>other20</Status>|  </Line>|  <Line>|    <Reference>ten</Reference>|    <Status>other30</Status>|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>ten</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>ten</Reference>|    <Status>other20</Status>|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_Loop1()
    // XP RT U16 LLoop1: H01 (lines 10, 20), H02 (none), H03 (line 10), H04 (lines 10, 20, 30), each alone, then H01..H04 as one set.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT U16 LLoop1", Head, true));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT U16 LLoop1", Head, true));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT U16 LLoop1", Head, true));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT U16 LLoop1", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT U16 LLoop1", Head, true));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_Loop0()
    // XP RT U16 LLoop0: H01 (lines 10, 20), H02 (none), H03 (line 10), H04 (lines 10, 20, 30), each alone, then H01..H04 as one set.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT U16 LLoop0", Head, true));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT U16 LLoop0", Head, true));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT U16 LLoop0", Head, true));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT U16 LLoop0", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT U16 LLoop0", Head, true));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_Two()
    // XP RT U16 LTwo: H01 (lines 10, 20), H02 (none), H03 (line 10), H04 (lines 10, 20, 30), each alone, then H01..H04 as one set.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT U16 LTwo", Head, true));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT U16 LTwo", Head, true));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT U16 LTwo", Head, true));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT U16 LTwo", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT U16 LTwo", Head, true));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10</Reference>|    <Status>5</Status>|  </Line>|  <Line>|    <Reference>20</Reference>|    <Status>7</Status>|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10</Reference>|    <Status>9</Status>|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10</Reference>|    <Status>3</Status>|  </Line>|  <Line>|    <Reference>20</Reference>|    <Status>8</Status>|  </Line>|  <Line>|    <Reference>30</Reference>|    <Status>1</Status>|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10</Reference>|    <Status>5</Status>|  </Line>|  <Line>|    <Reference>20</Reference>|    <Status>7</Status>|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_StatusOnly()
    // XP RT U16 LStatusOnly: H01 (lines 10, 20), H02 (none), H03 (line 10), H04 (lines 10, 20, 30), each alone, then H01..H04 as one set.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT U16 LStatusOnly", Head, true));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT U16 LStatusOnly", Head, true));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT U16 LStatusOnly", Head, true));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT U16 LStatusOnly", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT U16 LStatusOnly", Head, true));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference />|    <Status>10</Status>|  </Line>|  <Line>|    <Reference />|    <Status>20</Status>|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference />|    <Status>10</Status>|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference />|    <Status>10</Status>|  </Line>|  <Line>|    <Reference />|    <Status>20</Status>|  </Line>|  <Line>|    <Reference />|    <Status>30</Status>|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference />|    <Status>10</Status>|  </Line>|  <Line>|    <Reference />|    <Status>20</Status>|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_Twice()
    // XP RT U16 LTwice: H01 (lines 10, 20), H02 (none), H03 (line 10), H04 (lines 10, 20, 30), each alone, then H01..H04 as one set.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT U16 LTwice", Head, true));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT U16 LTwice", Head, true));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT U16 LTwice", Head, true));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT U16 LTwice", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT U16 LTwice", Head, true));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_EarlyExit()
    // XP RT U16 LEarlyExit: H01 (lines 10, 20), H02 (none), H03 (line 10), H04 (lines 10, 20, 30), each alone, then H01..H04 as one set.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT U16 LEarlyExit", Head, true));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT U16 LEarlyExit", Head, true));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT U16 LEarlyExit", Head, true));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT U16 LEarlyExit", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT U16 LEarlyExit", Head, true));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_FieldOnly()
    // XP RT U16 LFieldOnly: H01 (lines 10, 20), H02 (none), H03 (line 10), H04 (lines 10, 20, 30), each alone, then H01..H04 as one set.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT U16 LFieldOnly", Head, true));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT U16 LFieldOnly", Head, true));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT U16 LFieldOnly", Head, true));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT U16 LFieldOnly", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT U16 LFieldOnly", Head, true));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf16_Empty()
    // XP RT U16 LEmpty: H01 (lines 10, 20), H02 (none), H03 (line 10), H04 (lines 10, 20, 30), each alone, then H01..H04 as one set.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT U16 LEmpty", Head, true));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT U16 LEmpty", Head, true));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT U16 LEmpty", Head, true));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT U16 LEmpty", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT U16 LEmpty", Head, true));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf16_RootSkipped()
    // XP RT U16 RootSkipped: heads H01, H02, H03 alone, then H01..H04 and H02..H04 as sets.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT U16 RootSkipped", Head, true));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT U16 RootSkipped", Head, true));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT U16 RootSkipped", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT U16 RootSkipped", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(2), Seed.HeadNo(4));
        Observer.Observe('H02..H04', Exp.ExportHead(Xmlport::"XP RT U16 RootSkipped", Head, true));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber />|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber />|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber />|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber />|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02..H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber />|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf16_RootCond()
    // XP RT U16 RootCond: heads H01, H02, H03 alone, then H01..H04 and H02..H04 as sets.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT U16 RootCond", Head, true));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT U16 RootCond", Head, true));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT U16 RootCond", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT U16 RootCond", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(2), Seed.HeadNo(4));
        Observer.Observe('H02..H04', Exp.ExportHead(Xmlport::"XP RT U16 RootCond", Head, true));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber />|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber />|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02..H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber />|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf16_RootSender()
    // XP RT U16 RootSender: heads H01, H02, H03 alone, then H01..H04 and H02..H04 as sets.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT U16 RootSender", Head, true));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT U16 RootSender", Head, true));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT U16 RootSender", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT U16 RootSender", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(2), Seed.HeadNo(4));
        Observer.Observe('H02..H04', Exp.ExportHead(Xmlport::"XP RT U16 RootSender", Head, true));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID>H01</SenderID>|  <DocumentNumber />|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID>H02</SenderID>|  <DocumentNumber />|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID>H03</SenderID>|  <DocumentNumber />|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID>H01</SenderID>|  <DocumentNumber />|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02..H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID>H02</SenderID>|  <DocumentNumber />|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf16_RootBoth()
    // XP RT U16 RootBoth: heads H01, H02, H03 alone, then H01..H04 and H02..H04 as sets.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT U16 RootBoth", Head, true));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT U16 RootBoth", Head, true));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT U16 RootBoth", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT U16 RootBoth", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(2), Seed.HeadNo(4));
        Observer.Observe('H02..H04', Exp.ExportHead(Xmlport::"XP RT U16 RootBoth", Head, true));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID>Z99</SenderID>|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID>Z98</SenderID>|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID>Z97</SenderID>|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID>Z99</SenderID>|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02..H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID>Z98</SenderID>|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf16_RootThree()
    // XP RT U16 RootThree: heads H01, H02, H03 alone, then H01..H04 and H02..H04 as sets.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT U16 RootThree", Head, true));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT U16 RootThree", Head, true));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT U16 RootThree", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT U16 RootThree", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(2), Seed.HeadNo(4));
        Observer.Observe('H02..H04', Exp.ExportHead(Xmlport::"XP RT U16 RootThree", Head, true));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Version>V1</Version>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Version>V1</Version>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Version>V1</Version>|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Version>V1</Version>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02..H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Version>V1</Version>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf16_LineThree()
    // XP RT U16 LineThree: heads H01, H02, H03 alone, then H01..H04 and H02..H04 as sets.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT U16 LineThree", Head, true));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT U16 LineThree", Head, true));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT U16 LineThree", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT U16 LineThree", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(2), Seed.HeadNo(4));
        Observer.Observe('H02..H04', Exp.ExportHead(Xmlport::"XP RT U16 LineThree", Head, true));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10</Reference>|    <Status />|    <Note>5</Note>|  </Line>|  <Line>|    <Reference>20</Reference>|    <Status />|    <Note>7</Note>|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|    <Note />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10</Reference>|    <Status />|    <Note>9</Note>|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10</Reference>|    <Status />|    <Note>5</Note>|  </Line>|  <Line>|    <Reference>20</Reference>|    <Status />|    <Note>7</Note>|  </Line>|</Document>');
        Observer.Expect('H02..H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|    <Note />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf16_LineOne()
    // XP RT U16 LineOne: heads H01, H02, H03 alone, then H01..H04 and H02..H04 as sets.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT U16 LineOne", Head, true));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT U16 LineOne", Head, true));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT U16 LineOne", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT U16 LineOne", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(2), Seed.HeadNo(4));
        Observer.Observe('H02..H04', Exp.ExportHead(Xmlport::"XP RT U16 LineOne", Head, true));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|  </Line>|  <Line>|    <Reference>20/7</Reference>|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10/9</Reference>|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|  </Line>|  <Line>|    <Reference>20/7</Reference>|  </Line>|</Document>');
        Observer.Expect('H02..H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf16_RootNone()
    // XP RT U16 RootNone: heads H01, H02, H03 alone, then H01..H04 and H02..H04 as sets.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT U16 RootNone", Head, true));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT U16 RootNone", Head, true));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT U16 RootNone", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT U16 RootNone", Head, true));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(2), Seed.HeadNo(4));
        Observer.Observe('H02..H04', Exp.ExportHead(Xmlport::"XP RT U16 RootNone", Head, true));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber />|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber />|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber />|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber />|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02..H04', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber />|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_All()
    // XP RT Utf8 LAll: H01 (lines 10, 20), H02 (none), H03 (line 10), H04 (lines 10, 20, 30), each alone, then H01..H04 as one set.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT Utf8 LAll", Head, false));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT Utf8 LAll", Head, false));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT Utf8 LAll", Head, false));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LAll", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LAll", Head, false));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_First()
    // XP RT Utf8 LFirst: H01 (lines 10, 20), H02 (none), H03 (line 10), H04 (lines 10, 20, 30), each alone, then H01..H04 as one set.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT Utf8 LFirst", Head, false));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT Utf8 LFirst", Head, false));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT Utf8 LFirst", Head, false));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LFirst", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LFirst", Head, false));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_Second()
    // XP RT Utf8 LSecond: H01 (lines 10, 20), H02 (none), H03 (line 10), H04 (lines 10, 20, 30), each alone, then H01..H04 as one set.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT Utf8 LSecond", Head, false));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT Utf8 LSecond", Head, false));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT Utf8 LSecond", Head, false));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LSecond", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LSecond", Head, false));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_Neither()
    // XP RT Utf8 LNeither: H01 (lines 10, 20), H02 (none), H03 (line 10), H04 (lines 10, 20, 30), each alone, then H01..H04 as one set.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT Utf8 LNeither", Head, false));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT Utf8 LNeither", Head, false));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT Utf8 LNeither", Head, false));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LNeither", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LNeither", Head, false));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_IfElse()
    // XP RT Utf8 LIfElse: H01 (lines 10, 20), H02 (none), H03 (line 10), H04 (lines 10, 20, 30), each alone, then H01..H04 as one set.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT Utf8 LIfElse", Head, false));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT Utf8 LIfElse", Head, false));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT Utf8 LIfElse", Head, false));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LIfElse", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LIfElse", Head, false));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>a10</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>a10</Reference>|    <Status>b20</Status>|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>a10</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>a10</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>a10</Reference>|    <Status>b20</Status>|  </Line>|  <Line>|    <Reference>a10</Reference>|    <Status>b30</Status>|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>a10</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>a10</Reference>|    <Status>b20</Status>|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_Case()
    // XP RT Utf8 LCase: H01 (lines 10, 20), H02 (none), H03 (line 10), H04 (lines 10, 20, 30), each alone, then H01..H04 as one set.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT Utf8 LCase", Head, false));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT Utf8 LCase", Head, false));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT Utf8 LCase", Head, false));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LCase", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LCase", Head, false));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>ten</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>twenty</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>ten</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>ten</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>twenty</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>twenty</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>ten</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>twenty</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_CaseElse()
    // XP RT Utf8 LCaseElse: H01 (lines 10, 20), H02 (none), H03 (line 10), H04 (lines 10, 20, 30), each alone, then H01..H04 as one set.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT Utf8 LCaseElse", Head, false));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT Utf8 LCaseElse", Head, false));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT Utf8 LCaseElse", Head, false));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LCaseElse", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LCaseElse", Head, false));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>ten</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>ten</Reference>|    <Status>other20</Status>|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>ten</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>ten</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>ten</Reference>|    <Status>other20</Status>|  </Line>|  <Line>|    <Reference>ten</Reference>|    <Status>other30</Status>|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>ten</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>ten</Reference>|    <Status>other20</Status>|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_Loop1()
    // XP RT Utf8 LLoop1: H01 (lines 10, 20), H02 (none), H03 (line 10), H04 (lines 10, 20, 30), each alone, then H01..H04 as one set.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT Utf8 LLoop1", Head, false));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT Utf8 LLoop1", Head, false));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT Utf8 LLoop1", Head, false));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LLoop1", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LLoop1", Head, false));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_Loop0()
    // XP RT Utf8 LLoop0: H01 (lines 10, 20), H02 (none), H03 (line 10), H04 (lines 10, 20, 30), each alone, then H01..H04 as one set.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT Utf8 LLoop0", Head, false));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT Utf8 LLoop0", Head, false));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT Utf8 LLoop0", Head, false));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LLoop0", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LLoop0", Head, false));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_Two()
    // XP RT Utf8 LTwo: H01 (lines 10, 20), H02 (none), H03 (line 10), H04 (lines 10, 20, 30), each alone, then H01..H04 as one set.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT Utf8 LTwo", Head, false));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT Utf8 LTwo", Head, false));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT Utf8 LTwo", Head, false));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LTwo", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LTwo", Head, false));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10</Reference>|    <Status>5</Status>|  </Line>|  <Line>|    <Reference>20</Reference>|    <Status>7</Status>|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10</Reference>|    <Status>9</Status>|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10</Reference>|    <Status>3</Status>|  </Line>|  <Line>|    <Reference>20</Reference>|    <Status>8</Status>|  </Line>|  <Line>|    <Reference>30</Reference>|    <Status>1</Status>|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10</Reference>|    <Status>5</Status>|  </Line>|  <Line>|    <Reference>20</Reference>|    <Status>7</Status>|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_StatusOnly()
    // XP RT Utf8 LStatusOnly: H01 (lines 10, 20), H02 (none), H03 (line 10), H04 (lines 10, 20, 30), each alone, then H01..H04 as one set.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT Utf8 LStatusOnly", Head, false));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT Utf8 LStatusOnly", Head, false));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT Utf8 LStatusOnly", Head, false));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LStatusOnly", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LStatusOnly", Head, false));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference />|    <Status>10</Status>|  </Line>|  <Line>|    <Reference />|    <Status>20</Status>|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference />|    <Status>10</Status>|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference />|    <Status>10</Status>|  </Line>|  <Line>|    <Reference />|    <Status>20</Status>|  </Line>|  <Line>|    <Reference />|    <Status>30</Status>|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference />|    <Status>10</Status>|  </Line>|  <Line>|    <Reference />|    <Status>20</Status>|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_Twice()
    // XP RT Utf8 LTwice: H01 (lines 10, 20), H02 (none), H03 (line 10), H04 (lines 10, 20, 30), each alone, then H01..H04 as one set.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT Utf8 LTwice", Head, false));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT Utf8 LTwice", Head, false));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT Utf8 LTwice", Head, false));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LTwice", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LTwice", Head, false));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_EarlyExit()
    // XP RT Utf8 LEarlyExit: H01 (lines 10, 20), H02 (none), H03 (line 10), H04 (lines 10, 20, 30), each alone, then H01..H04 as one set.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT Utf8 LEarlyExit", Head, false));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT Utf8 LEarlyExit", Head, false));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT Utf8 LEarlyExit", Head, false));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LEarlyExit", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LEarlyExit", Head, false));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_FieldOnly()
    // XP RT Utf8 LFieldOnly: H01 (lines 10, 20), H02 (none), H03 (line 10), H04 (lines 10, 20, 30), each alone, then H01..H04 as one set.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT Utf8 LFieldOnly", Head, false));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT Utf8 LFieldOnly", Head, false));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT Utf8 LFieldOnly", Head, false));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LFieldOnly", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LFieldOnly", Head, false));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Line_Utf8_Empty()
    // XP RT Utf8 LEmpty: H01 (lines 10, 20), H02 (none), H03 (line 10), H04 (lines 10, 20, 30), each alone, then H01..H04 as one set.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT Utf8 LEmpty", Head, false));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT Utf8 LEmpty", Head, false));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT Utf8 LEmpty", Head, false));
        Head.Get(Seed.HeadNo(4));
        Head.SetRecFilter();
        Observer.Observe('H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LEmpty", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LEmpty", Head, false));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf8_RootSkipped()
    // XP RT Utf8 RootSkipped: heads H01, H02, H03 alone, then H01..H04 and H02..H04 as sets.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT Utf8 RootSkipped", Head, false));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT Utf8 RootSkipped", Head, false));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT Utf8 RootSkipped", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT Utf8 RootSkipped", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(2), Seed.HeadNo(4));
        Observer.Observe('H02..H04', Exp.ExportHead(Xmlport::"XP RT Utf8 RootSkipped", Head, false));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber />|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber />|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber />|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber />|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02..H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber />|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf8_RootCond()
    // XP RT Utf8 RootCond: heads H01, H02, H03 alone, then H01..H04 and H02..H04 as sets.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT Utf8 RootCond", Head, false));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT Utf8 RootCond", Head, false));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT Utf8 RootCond", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT Utf8 RootCond", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(2), Seed.HeadNo(4));
        Observer.Observe('H02..H04', Exp.ExportHead(Xmlport::"XP RT Utf8 RootCond", Head, false));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber />|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber />|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02..H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber />|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf8_RootSender()
    // XP RT Utf8 RootSender: heads H01, H02, H03 alone, then H01..H04 and H02..H04 as sets.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT Utf8 RootSender", Head, false));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT Utf8 RootSender", Head, false));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT Utf8 RootSender", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT Utf8 RootSender", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(2), Seed.HeadNo(4));
        Observer.Observe('H02..H04', Exp.ExportHead(Xmlport::"XP RT Utf8 RootSender", Head, false));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID>H01</SenderID>|  <DocumentNumber />|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID>H02</SenderID>|  <DocumentNumber />|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID>H03</SenderID>|  <DocumentNumber />|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID>H01</SenderID>|  <DocumentNumber />|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02..H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID>H02</SenderID>|  <DocumentNumber />|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf8_RootBoth()
    // XP RT Utf8 RootBoth: heads H01, H02, H03 alone, then H01..H04 and H02..H04 as sets.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT Utf8 RootBoth", Head, false));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT Utf8 RootBoth", Head, false));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT Utf8 RootBoth", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT Utf8 RootBoth", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(2), Seed.HeadNo(4));
        Observer.Observe('H02..H04', Exp.ExportHead(Xmlport::"XP RT Utf8 RootBoth", Head, false));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID>Z99</SenderID>|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID>Z98</SenderID>|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID>Z97</SenderID>|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID>Z99</SenderID>|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02..H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID>Z98</SenderID>|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf8_RootThree()
    // XP RT Utf8 RootThree: heads H01, H02, H03 alone, then H01..H04 and H02..H04 as sets.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT Utf8 RootThree", Head, false));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT Utf8 RootThree", Head, false));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT Utf8 RootThree", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT Utf8 RootThree", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(2), Seed.HeadNo(4));
        Observer.Observe('H02..H04', Exp.ExportHead(Xmlport::"XP RT Utf8 RootThree", Head, false));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Version>V1</Version>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Version>V1</Version>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Version>V1</Version>|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Version>V1</Version>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02..H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Version>V1</Version>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf8_LineThree()
    // XP RT Utf8 LineThree: heads H01, H02, H03 alone, then H01..H04 and H02..H04 as sets.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT Utf8 LineThree", Head, false));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT Utf8 LineThree", Head, false));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT Utf8 LineThree", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LineThree", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(2), Seed.HeadNo(4));
        Observer.Observe('H02..H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LineThree", Head, false));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10</Reference>|    <Status />|    <Note>5</Note>|  </Line>|  <Line>|    <Reference>20</Reference>|    <Status />|    <Note>7</Note>|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|    <Note />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10</Reference>|    <Status />|    <Note>9</Note>|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10</Reference>|    <Status />|    <Note>5</Note>|  </Line>|  <Line>|    <Reference>20</Reference>|    <Status />|    <Note>7</Note>|  </Line>|</Document>');
        Observer.Expect('H02..H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|    <Status />|    <Note />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf8_LineOne()
    // XP RT Utf8 LineOne: heads H01, H02, H03 alone, then H01..H04 and H02..H04 as sets.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT Utf8 LineOne", Head, false));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT Utf8 LineOne", Head, false));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT Utf8 LineOne", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LineOne", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(2), Seed.HeadNo(4));
        Observer.Observe('H02..H04', Exp.ExportHead(Xmlport::"XP RT Utf8 LineOne", Head, false));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|  </Line>|  <Line>|    <Reference>20/7</Reference>|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10/9</Reference>|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|  </Line>|  <Line>|    <Reference>20/7</Reference>|  </Line>|</Document>');
        Observer.Expect('H02..H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H02</DocumentNumber>|  <Line>|    <Reference />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Root_Utf8_RootNone()
    // XP RT Utf8 RootNone: heads H01, H02, H03 alone, then H01..H04 and H02..H04 as sets.
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('H01', Exp.ExportHead(Xmlport::"XP RT Utf8 RootNone", Head, false));
        Head.Get(Seed.HeadNo(2));
        Head.SetRecFilter();
        Observer.Observe('H02', Exp.ExportHead(Xmlport::"XP RT Utf8 RootNone", Head, false));
        Head.Get(Seed.HeadNo(3));
        Head.SetRecFilter();
        Observer.Observe('H03', Exp.ExportHead(Xmlport::"XP RT Utf8 RootNone", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(1), Seed.HeadNo(4));
        Observer.Observe('H01..H04', Exp.ExportHead(Xmlport::"XP RT Utf8 RootNone", Head, false));
        Head.Reset();
        Head.SetRange("No.", Seed.HeadNo(2), Seed.HeadNo(4));
        Observer.Observe('H02..H04', Exp.ExportHead(Xmlport::"XP RT Utf8 RootNone", Head, false));
        Observer.Expect('H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber />|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber />|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('H03', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber />|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H01..H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber />|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('H02..H04', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber />|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

}

xmlport 51300 "XP RT U16 LAll"
{
    // local object: Utf16, every line sets Reference (control).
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
                var
                    I: Integer;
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

xmlport 51301 "XP RT U16 LFirst"
{
    // local object: Utf16, Reference set only when the line number is 10.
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
                var
                    I: Integer;
                begin
                    if Line."Line No." = 10 then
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

xmlport 51302 "XP RT U16 LSecond"
{
    // local object: Utf16, Reference set only when the line number is 20.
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
                var
                    I: Integer;
                begin
                    if Line."Line No." = 20 then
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

xmlport 51303 "XP RT U16 LNeither"
{
    // local object: Utf16, Reference set only for a line number above 1000 (never).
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
                var
                    I: Integer;
                begin
                    if Line."Line No." > 1000 then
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

xmlport 51304 "XP RT U16 LIfElse"
{
    // local object: Utf16, Reference in the then branch, Status in the else branch.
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
                var
                    I: Integer;
                begin
                    if Line."Line No." = 10 then
                        Reference := 'a' + Format(Line."Line No.")
                    else
                        Status := 'b' + Format(Line."Line No.");
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 51305 "XP RT U16 LCase"
{
    // local object: Utf16, Reference set in a case on the line number, no else.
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
                var
                    I: Integer;
                begin
                    case Line."Line No." of
                        10:
                            Reference := 'ten';
                        20:
                            Reference := 'twenty';
                    end;
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 51306 "XP RT U16 LCaseElse"
{
    // local object: Utf16, Reference in one case branch, Status in the else branch.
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
                var
                    I: Integer;
                begin
                    case Line."Line No." of
                        10:
                            Reference := 'ten';
                        else
                            Status := 'other' + Format(Line."Line No.");
                    end;
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 51307 "XP RT U16 LLoop1"
{
    // local object: Utf16, Reference set in a for loop that runs once.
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
                var
                    I: Integer;
                begin
                    for I := 1 to 1 do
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

xmlport 51308 "XP RT U16 LLoop0"
{
    // local object: Utf16, Reference set in a for loop that runs never.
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
                var
                    I: Integer;
                begin
                    for I := 1 to 0 do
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

xmlport 51309 "XP RT U16 LTwo"
{
    // local object: Utf16, Reference and Status set on every line.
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
                var
                    I: Integer;
                begin
                    Reference := Format(Line."Line No.");
                    Status := Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 51310 "XP RT U16 LStatusOnly"
{
    // local object: Utf16, only Status set on every line.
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
                var
                    I: Integer;
                begin
                    Status := Format(Line."Line No.");
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 51311 "XP RT U16 LTwice"
{
    // local object: Utf16, Reference set twice on every line.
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
                var
                    I: Integer;
                begin
                    Reference := 'first';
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

xmlport 51312 "XP RT U16 LEarlyExit"
{
    // local object: Utf16, the trigger exits before the assignment on line 20.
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
                var
                    I: Integer;
                begin
                    if Line."Line No." = 20 then
                        exit;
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

xmlport 51313 "XP RT U16 LFieldOnly"
{
    // local object: Utf16, the trigger assigns only a field of the line record, no text element.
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
                var
                    I: Integer;
                begin
                    Line.Qty := 99;
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 51314 "XP RT U16 LEmpty"
{
    // local object: Utf16, empty line trigger.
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
                var
                    I: Integer;
                begin

                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 51315 "XP RT U16 RootSkipped"
{
    // local object: Utf16, root sets DocumentNumber only for head H99 (never).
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
                if Document."No." = 'H99' then
                    DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 51316 "XP RT U16 RootCond"
{
    // local object: Utf16, root sets DocumentNumber only for head H01.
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
                if Document."No." = 'H01' then
                    DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 51317 "XP RT U16 RootSender"
{
    // local object: Utf16, root sets SenderID, not DocumentNumber.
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
                SenderID := Document."No.";
            end;
        }
    }
}

xmlport 51318 "XP RT U16 RootBoth"
{
    // local object: Utf16, root sets SenderID and DocumentNumber.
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
                SenderID := Document.Name;
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 51319 "XP RT U16 RootThree"
{
    // local object: Utf16, three root text elements, two set.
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
            textelement(Version)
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
                Version := Document.Version;
            end;
        }
    }
}

xmlport 51320 "XP RT U16 LineThree"
{
    // local object: Utf16, three line text elements, two set.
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
                textelement(Note) { }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.");
                    Note := Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 51321 "XP RT U16 LineOne"
{
    // local object: Utf16, one line text element, set.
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

xmlport 51322 "XP RT U16 RootNone"
{
    // local object: Utf16, empty root trigger, line sets Reference.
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

            end;
        }
    }
}

xmlport 51323 "XP RT Utf8 LAll"
{
    // local object: Utf8, every line sets Reference (control).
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
                var
                    I: Integer;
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

xmlport 51324 "XP RT Utf8 LFirst"
{
    // local object: Utf8, Reference set only when the line number is 10.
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
                var
                    I: Integer;
                begin
                    if Line."Line No." = 10 then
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

xmlport 51325 "XP RT Utf8 LSecond"
{
    // local object: Utf8, Reference set only when the line number is 20.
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
                var
                    I: Integer;
                begin
                    if Line."Line No." = 20 then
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

xmlport 51326 "XP RT Utf8 LNeither"
{
    // local object: Utf8, Reference set only for a line number above 1000 (never).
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
                var
                    I: Integer;
                begin
                    if Line."Line No." > 1000 then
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

xmlport 51327 "XP RT Utf8 LIfElse"
{
    // local object: Utf8, Reference in the then branch, Status in the else branch.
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
                var
                    I: Integer;
                begin
                    if Line."Line No." = 10 then
                        Reference := 'a' + Format(Line."Line No.")
                    else
                        Status := 'b' + Format(Line."Line No.");
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 51328 "XP RT Utf8 LCase"
{
    // local object: Utf8, Reference set in a case on the line number, no else.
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
                var
                    I: Integer;
                begin
                    case Line."Line No." of
                        10:
                            Reference := 'ten';
                        20:
                            Reference := 'twenty';
                    end;
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 51329 "XP RT Utf8 LCaseElse"
{
    // local object: Utf8, Reference in one case branch, Status in the else branch.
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
                var
                    I: Integer;
                begin
                    case Line."Line No." of
                        10:
                            Reference := 'ten';
                        else
                            Status := 'other' + Format(Line."Line No.");
                    end;
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 51330 "XP RT Utf8 LLoop1"
{
    // local object: Utf8, Reference set in a for loop that runs once.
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
                var
                    I: Integer;
                begin
                    for I := 1 to 1 do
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

xmlport 51331 "XP RT Utf8 LLoop0"
{
    // local object: Utf8, Reference set in a for loop that runs never.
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
                var
                    I: Integer;
                begin
                    for I := 1 to 0 do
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

xmlport 51332 "XP RT Utf8 LTwo"
{
    // local object: Utf8, Reference and Status set on every line.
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
                var
                    I: Integer;
                begin
                    Reference := Format(Line."Line No.");
                    Status := Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 51333 "XP RT Utf8 LStatusOnly"
{
    // local object: Utf8, only Status set on every line.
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
                var
                    I: Integer;
                begin
                    Status := Format(Line."Line No.");
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 51334 "XP RT Utf8 LTwice"
{
    // local object: Utf8, Reference set twice on every line.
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
                var
                    I: Integer;
                begin
                    Reference := 'first';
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

xmlport 51335 "XP RT Utf8 LEarlyExit"
{
    // local object: Utf8, the trigger exits before the assignment on line 20.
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
                var
                    I: Integer;
                begin
                    if Line."Line No." = 20 then
                        exit;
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

xmlport 51336 "XP RT Utf8 LFieldOnly"
{
    // local object: Utf8, the trigger assigns only a field of the line record, no text element.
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
                var
                    I: Integer;
                begin
                    Line.Qty := 99;
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 51337 "XP RT Utf8 LEmpty"
{
    // local object: Utf8, empty line trigger.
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
                var
                    I: Integer;
                begin

                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 51338 "XP RT Utf8 RootSkipped"
{
    // local object: Utf8, root sets DocumentNumber only for head H99 (never).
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
                if Document."No." = 'H99' then
                    DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 51339 "XP RT Utf8 RootCond"
{
    // local object: Utf8, root sets DocumentNumber only for head H01.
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
                if Document."No." = 'H01' then
                    DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 51340 "XP RT Utf8 RootSender"
{
    // local object: Utf8, root sets SenderID, not DocumentNumber.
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
                SenderID := Document."No.";
            end;
        }
    }
}

xmlport 51341 "XP RT Utf8 RootBoth"
{
    // local object: Utf8, root sets SenderID and DocumentNumber.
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
                SenderID := Document.Name;
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 51342 "XP RT Utf8 RootThree"
{
    // local object: Utf8, three root text elements, two set.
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
            textelement(Version)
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
                Version := Document.Version;
            end;
        }
    }
}

xmlport 51343 "XP RT Utf8 LineThree"
{
    // local object: Utf8, three line text elements, two set.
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
                textelement(Note) { }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.");
                    Note := Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 51344 "XP RT Utf8 LineOne"
{
    // local object: Utf8, one line text element, set.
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

xmlport 51345 "XP RT Utf8 RootNone"
{
    // local object: Utf8, empty root trigger, line sets Reference.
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

            end;
        }
    }
}
