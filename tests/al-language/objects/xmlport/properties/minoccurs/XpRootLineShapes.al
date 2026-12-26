// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-minoccurs-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), System Application codeunit "Temp Blob"; tables XP NMO Head and XP NMO Line (75184-75185,
//   XpNestedMinOnceExport.al); own xmlports 80120-80148, test codeunits 80110-80112.
// local object: the declarations, triggers and assignments of the root and the linked line in an Xml export are what is under test.
// Probe: al-runner pull request 10526 (issue 6924), the neighbors of the ROZL_* cells of XpRootTableOnceZeroExport.al. The ports have a
//   root table element (MaxOccurs = Once, MinOccurs = Zero) on XP NMO Head with a linked line table element on XP NMO Line, Encoding = UTF8,
//   Xml export through Xmlport.Export(Id, OutStream, Head). Each test exports head H1 (two lines), H2 (no lines) and a filter that selects
//   no head, and records the text (lines joined with |). Ports of codeunit 80110: which of MinOccurs / MaxOccurs the root texts, the line
//   and the line texts declare (RootDecLineBare .. LineTextMinMax); no OnAfterGetRecord on the line, the root or both. Ports of codeunit
//   80111: which element the root and line triggers assign (RootSetsLineText .. BothSetLineText); OnInitXmlPort, OnPreXmlPort (also with
//   a filter on the root), a port procedure, a requestpage section; a temporary line and a line with SourceTableView, below the root
//   (Roz*) and in the XP NMO Linked Min shape (Nmo*); ROZM_Existing_* run XP ROZL Utf8 MinOnce with three heads, as an instance
//   (SetTableView, SetDestination, Export) and without a record.
//   Codeunit 80112: the passed filter of XP ROZM PreFiltersHead (OnPreXmlPort sets "No." = H3) when it is on another field (Name = A, Name = B),
//   in FilterGroup(2) and in the instance form (SetTableView); the Root > Head > Line port with a temporary line or a SourceTableView, a text
//   element and a line OnAfterGetRecord (NmoTempLineTrig, NmoViewLineTrig).
// BC versions: 27, 28, 29

codeunit 80110 "XP ROZM Shapes"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    local procedure SeedRozm()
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

    local procedure ExportRozm(PortId: Integer; var Head: Record "XP NMO Head"; Name: Text)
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
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Result <> '' then
                Result += '|';
            Result += Part;
        end;
        Observer.Observe(Name, Result);
    end;

    local procedure ExportThree(PortId: Integer)
    var
        Head: Record "XP NMO Head";
    begin
        SeedRozm();
        Head.Get('H1');
        Head.SetRecFilter();
        ExportRozm(PortId, Head, 'h1 two lines');
        Head.Reset();
        Head.Get('H2');
        Head.SetRecFilter();
        ExportRozm(PortId, Head, 'h2 no lines');
        Head.Reset();
        Head.SetRange("No.", 'NONE');
        ExportRozm(PortId, Head, 'no head');
    end;

    [Test]
    procedure ROZM_RootDecLineBare()
    // XP ROZM RootDecLineBare: root texts MinOccurs = Once + MaxOccurs = Once, bare line and line texts: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM RootDecLineBare");
        Observer.Expect('h1 two lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('h2 no lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H2</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('no head', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_RootBareLineMinMax()
    // XP ROZM RootBareLineMinMax: bare root texts, line MinOccurs = Once + MaxOccurs = Unbounded, bare line texts: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM RootBareLineMinMax");
        Observer.Expect('h1 two lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('h2 no lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H2</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('no head', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_RootBareLineMin()
    // XP ROZM RootBareLineMin: bare root texts, line MinOccurs = Once only, bare line texts: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM RootBareLineMin");
        Observer.Expect('h1 two lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('h2 no lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H2</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('no head', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_RootBareLineMax()
    // XP ROZM RootBareLineMax: bare root texts, line MaxOccurs = Unbounded only, bare line texts: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM RootBareLineMax");
        Observer.Expect('h1 two lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('h2 no lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H2</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('no head', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_RootTextMinOnly()
    // XP ROZM RootTextMinOnly: root texts with MinOccurs = Once only, bare line and line texts: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM RootTextMinOnly");
        Observer.Expect('h1 two lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('h2 no lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H2</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('no head', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_RootTextMaxOnly()
    // XP ROZM RootTextMaxOnly: root texts with MaxOccurs = Once only, bare line and line texts: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM RootTextMaxOnly");
        Observer.Expect('h1 two lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('h2 no lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H2</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('no head', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_RootTextMixed()
    // XP ROZM RootTextMixed: first root text MinOccurs = Once + MaxOccurs = Once, second root text bare, bare line: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM RootTextMixed");
        Observer.Expect('h1 two lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('h2 no lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H2</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('no head', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_LineTextMinOnly()
    // XP ROZM LineTextMinOnly: bare root texts and line, line texts with MinOccurs = Once only: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM LineTextMinOnly");
        Observer.Expect('h1 two lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('h2 no lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H2</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('no head', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_LineTextMaxOnly()
    // XP ROZM LineTextMaxOnly: bare root texts and line, line texts with MaxOccurs = Once only: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM LineTextMaxOnly");
        Observer.Expect('h1 two lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('h2 no lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H2</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('no head', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_LineTextMinMax()
    // XP ROZM LineTextMinMax: bare root texts and line, line texts MinOccurs = Once + MaxOccurs = Once: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM LineTextMinMax");
        Observer.Expect('h1 two lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('h2 no lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H2</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('no head', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_DecNoLineTrigger()
    // XP ROZM DecNoLineTrigger: all declared as in XP ROZL Utf8 MinOnce, but the line has no OnAfterGetRecord: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM DecNoLineTrigger");
        Observer.Expect('h1 two lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('h2 no lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H2</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('no head', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_BareNoLineTrigger()
    // XP ROZM BareNoLineTrigger: nothing declared, the line has no OnAfterGetRecord: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM BareNoLineTrigger");
        Observer.Expect('h1 two lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('h2 no lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H2</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('no head', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_DecNoRootTrigger()
    // XP ROZM DecNoRootTrigger: all declared as in XP ROZL Utf8 MinOnce, but the root has no OnAfterGetRecord: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM DecNoRootTrigger");
        Observer.Expect('h1 two lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber />|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('h2 no lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber />|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('no head', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_DecNoTriggers()
    // XP ROZM DecNoTriggers: all declared as in XP ROZL Utf8 MinOnce, neither root nor line has an OnAfterGetRecord: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM DecNoTriggers");
        Observer.Expect('h1 two lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber />|  <Line>|    <Reference />|    <Status />|  </Line>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('h2 no lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber />|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('no head', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;
}

codeunit 80111 "XP ROZM Triggers"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    local procedure SeedRozm()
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

    local procedure ExportRozm(PortId: Integer; var Head: Record "XP NMO Head"; Name: Text)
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
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Result <> '' then
                Result += '|';
            Result += Part;
        end;
        Observer.Observe(Name, Result);
    end;

    local procedure ExportThree(PortId: Integer)
    var
        Head: Record "XP NMO Head";
    begin
        SeedRozm();
        Head.Get('H1');
        Head.SetRecFilter();
        ExportRozm(PortId, Head, 'h1 two lines');
        Head.Reset();
        Head.Get('H2');
        Head.SetRecFilter();
        ExportRozm(PortId, Head, 'h2 no lines');
        Head.Reset();
        Head.SetRange("No.", 'NONE');
        ExportRozm(PortId, Head, 'no head');
    end;

    [Test]
    procedure ROZM_RootSetsLineText()
    // XP ROZM RootSetsLineText: all declared; the root trigger sets the line text Reference, the line trigger sets Status: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM RootSetsLineText");
        Observer.Expect('h1 two lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference>root H1</Reference>|    <Status>10</Status>|  </Line>|  <Line>|    <Reference>root H1</Reference>|    <Status>20</Status>|  </Line>|</Document>');
        Observer.Expect('h2 no lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H2</DocumentNumber>|  <Line>|    <Reference>root H2</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('no head', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_LineSetsRootText()
    // XP ROZM LineSetsRootText: all declared; the line trigger sets the root text SenderID besides Reference: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM LineSetsRootText");
        Observer.Expect('h1 two lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('h2 no lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H2</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('no head', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_BothSetRootText()
    // XP ROZM BothSetRootText: all declared; root and line trigger both set the root text DocumentNumber: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM BothSetRootText");
        Observer.Expect('h1 two lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>root H1</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('h2 no lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>root H2</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('no head', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_BothSetLineText()
    // XP ROZM BothSetLineText: all declared; root and line trigger both set the line text Reference: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM BothSetLineText");
        Observer.Expect('h1 two lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference>line 10</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>line 20</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('h2 no lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H2</DocumentNumber>|  <Line>|    <Reference>root H2</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('no head', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_InitSetsSender()
    // XP ROZM InitSetsSender: all declared; OnInitXmlPort sets SenderID: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM InitSetsSender");
        Observer.Expect('h1 two lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID>init</SenderID>|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('h2 no lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID>init</SenderID>|  <DocumentNumber>H2</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('no head', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_PreSetsSender()
    // XP ROZM PreSetsSender: all declared; OnPreXmlPort sets SenderID: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM PreSetsSender");
        Observer.Expect('h1 two lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID>pre</SenderID>|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('h2 no lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID>pre</SenderID>|  <DocumentNumber>H2</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('no head', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_PreFiltersHead()
    // XP ROZM PreFiltersHead: all declared; OnPreXmlPort sets a filter on the root table element: Document.SetRange("No.", 'H3'): head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM PreFiltersHead");
        Observer.Expect('h1 two lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('h2 no lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H2</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('no head', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_RootProcedure()
    // XP ROZM RootProcedure: all declared; the root trigger calls a procedure of the port that sets DocumentNumber: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM RootProcedure");
        Observer.Expect('h1 two lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('h2 no lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H2</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('no head', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_RequestPageDefined()
    // XP ROZM RequestPageDefined: all declared; a requestpage section is declared (UseRequestPage = false): head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM RequestPageDefined");
        Observer.Expect('h1 two lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('h2 no lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H2</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('no head', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_RozTempLine()
    // XP ROZM RozTempLine: all declared as in XP ROZL Utf8 MinOnce, line UseTemporary = true: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM RozTempLine");
        Observer.Expect('h1 two lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('h2 no lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H2</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('no head', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_RozViewLine()
    // XP ROZM RozViewLine: all declared as in XP ROZL Utf8 MinOnce, line SourceTableView = where("Line No." = filter(20)): head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM RozViewLine");
        Observer.Expect('h1 two lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('h2 no lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H2</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('no head', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_NmoTempLine()
    // XP ROZM NmoTempLine: Root > Head > linked line with MinOccurs = Once as XP NMO Linked Min, line UseTemporary = true: head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM NmoTempLine");
        Observer.Expect('h1 two lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root>|  <Head No="H1">|    <Line LineNo="0">|      <Qty>0</Qty>|    </Line>|  </Head>|</Root>');
        Observer.Expect('h2 no lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root>|  <Head No="H2">|    <Line LineNo="0">|      <Qty>0</Qty>|    </Line>|  </Head>|</Root>');
        Observer.Expect('no head', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root>|  <Head No="">|    <Line LineNo="0">|      <Qty>0</Qty>|    </Line>|  </Head>|</Root>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_NmoViewLine()
    // XP ROZM NmoViewLine: Root > Head > linked line with MinOccurs = Once as XP NMO Linked Min, line SourceTableView = where("Line No." = filter(20)): head with two lines, head without lines, no head.
    begin
        ExportThree(Xmlport::"XP ROZM NmoViewLine");
        Observer.Expect('h1 two lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root>|  <Head No="H1">|    <Line LineNo="20">|      <Qty>7</Qty>|    </Line>|  </Head>|</Root>');
        Observer.Expect('h2 no lines', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root>|  <Head No="H2">|    <Line LineNo="0">|      <Qty>0</Qty>|    </Line>|  </Head>|</Root>');
        Observer.Expect('no head', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root>|  <Head No="">|    <Line LineNo="0">|      <Qty>0</Qty>|    </Line>|  </Head>|</Root>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_Existing_ThreeHeads()
    // XP ROZL Utf8 MinOnce (75208): filters that select three heads, and heads one and three.
    var
        Head: Record "XP NMO Head";
    begin
        SeedRozm();
        ExportRozm(Xmlport::"XP ROZL Utf8 MinOnce", Head, 'all three heads');
        Head.SetFilter("No.", 'H1|H3');
        ExportRozm(Xmlport::"XP ROZL Utf8 MinOnce", Head, 'heads one and three');
        Head.SetFilter("No.", 'H3|H1|H2');
        ExportRozm(Xmlport::"XP ROZL Utf8 MinOnce", Head, 'filter in reverse order');
        Observer.Expect('all three heads', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('heads one and three', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('filter in reverse order', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_Existing_InstanceForm()
    // XP ROZL Utf8 MinOnce (75208) run as an instance: SetTableView, SetDestination, Export.
    var
        Head: Record "XP NMO Head";
        Xp: XmlPort "XP ROZL Utf8 MinOnce";
    begin
        SeedRozm();
        Head.Get('H1');
        Head.SetRecFilter();
        ExportInstance(Xp, Head, 'view h1');
        Head.Reset();
        Head.Get('H2');
        Head.SetRecFilter();
        ExportInstance(Xp, Head, 'view h2');
        Head.Reset();
        Head.SetRange("No.", 'NONE');
        ExportInstance(Xp, Head, 'view none');
        Observer.Expect('view h1', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('view h2', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H2</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Expect('view none', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_Existing_InstanceNoView()
    // XP ROZL Utf8 MinOnce (75208) run as an instance without SetTableView.
    var
        Xp: XmlPort "XP ROZL Utf8 MinOnce";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        SeedRozm();
        TempBlob.CreateOutStream(OutS);
        Xp.SetDestination(OutS);
        Xp.Export();
        ObserveBlob(TempBlob, 'no view');
        Observer.Expect('no view', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_Existing_NoRecordArgument()
    // XP ROZL Utf8 MinOnce (75208) through Xmlport.Export(Id, OutStream) without a record.
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        SeedRozm();
        TempBlob.CreateOutStream(OutS);
        if not Xmlport.Export(Xmlport::"XP ROZL Utf8 MinOnce", OutS) then
            Observer.ObserveError('no record error')
        else
            ObserveBlob(TempBlob, 'no record');
        Observer.Expect('no record', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    local procedure ExportInstance(var Xp: XmlPort "XP ROZL Utf8 MinOnce"; var Head: Record "XP NMO Head"; Name: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        Clear(Xp);
        Xp.SetTableView(Head);
        Xp.SetDestination(OutS);
        Xp.Export();
        ObserveBlob(TempBlob, Name);
    end;

    local procedure ObserveBlob(var TempBlob: Codeunit "Temp Blob"; Name: Text)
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
}

codeunit 80112 "XP ROZM PreFilters"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    local procedure SeedPre()
    var
        Head: Record "XP NMO Head";
        Line: Record "XP NMO Line";
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Head."No." := 'H1';
        Head.Name := 'A';
        Head.Insert();
        Head."No." := 'H2';
        Head.Name := 'B';
        Head.Insert();
        Head."No." := 'H3';
        Head.Name := 'A';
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

    local procedure ObserveBlob(var TempBlob: Codeunit "Temp Blob"; Name: Text)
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

    local procedure ExportStatic(var Head: Record "XP NMO Head"; Name: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        if not Xmlport.Export(Xmlport::"XP ROZM PreFiltersHead", OutS, Head) then begin
            Observer.ObserveError(Name + ' error');
            exit;
        end;
        ObserveBlob(TempBlob, Name);
    end;

    [Test]
    procedure ROZM_PreFiltersHead_NameA()
    // XP ROZM PreFiltersHead (OnPreXmlPort sets "No." = H3 on the root) with a passed filter on another field: Name = A (heads H1 and H3).
    var
        Head: Record "XP NMO Head";
    begin
        SeedPre();
        Head.SetRange(Name, 'A');
        ExportStatic(Head, 'name a');
        Observer.Expect('name a', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_PreFiltersHead_NameB()
    // XP ROZM PreFiltersHead with a passed filter Name = B (head H2 only).
    var
        Head: Record "XP NMO Head";
    begin
        SeedPre();
        Head.SetRange(Name, 'B');
        ExportStatic(Head, 'name b');
        Observer.Expect('name b', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H2</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_PreFiltersHead_FilterGroupTwo()
    // XP ROZM PreFiltersHead with the passed filter "No." = H1 set in FilterGroup(2).
    var
        Head: Record "XP NMO Head";
    begin
        SeedPre();
        Head.FilterGroup(2);
        Head.SetRange("No.", 'H1');
        Head.FilterGroup(0);
        ExportStatic(Head, 'group two');
        Observer.Expect('group two', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_PreFiltersHead_InstanceView()
    // XP ROZM PreFiltersHead as an instance (SetTableView with "No." = H1, SetDestination, Export).
    var
        Head: Record "XP NMO Head";
        Xp: XmlPort "XP ROZM PreFiltersHead";
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        SeedPre();
        Head.SetRange("No.", 'H1');
        TempBlob.CreateOutStream(OutS);
        Xp.SetTableView(Head);
        Xp.SetDestination(OutS);
        Xp.Export();
        ObserveBlob(TempBlob, 'instance view');
        Observer.Expect('instance view', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H1</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_NmoTempLineTextTrigger()
    // XP ROZM NmoTempLineTrig: Root > Head > linked temporary line with MinOccurs = Once, a field attribute, a text element and a line OnAfterGetRecord.
    var
        Head: Record "XP NMO Head";
    begin
        SeedPre();
        Head.SetRange("No.", 'H1');
        TempExport(Head, Xmlport::"XP ROZM NmoTempLineTrig", 'temp trigger');
        Observer.Expect('temp trigger', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root>|  <Head No="H1">|    <Line LineNo="0">|      <Reference />|    </Line>|  </Head>|</Root>');
        Observer.Verify();
    end;

    [Test]
    procedure ROZM_NmoViewLineTextTrigger()
    // XP ROZM NmoViewLineTrig: as NmoTempLineTrig with SourceTableView = where("Line No." = filter(20)) instead of UseTemporary.
    var
        Head: Record "XP NMO Head";
    begin
        SeedPre();
        Head.SetRange("No.", 'H1');
        TempExport(Head, Xmlport::"XP ROZM NmoViewLineTrig", 'view trigger');
        Observer.Expect('view trigger', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Root>|  <Head No="H1">|    <Line LineNo="20">|      <Reference>trig 20</Reference>|    </Line>|  </Head>|</Root>');
        Observer.Verify();
    end;

    local procedure TempExport(var Head: Record "XP NMO Head"; PortId: Integer; Name: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        if not Xmlport.Export(PortId, OutS, Head) then begin
            Observer.ObserveError(Name + ' error');
            exit;
        end;
        ObserveBlob(TempBlob, Name);
    end;
}

xmlport 80120 "XP ROZM RootDecLineBare"
{
    // local object: root texts MinOccurs = Once + MaxOccurs = Once, bare line and line texts.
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
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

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

xmlport 80121 "XP ROZM RootBareLineMinMax"
{
    // local object: bare root texts, line MinOccurs = Once + MaxOccurs = Unbounded, bare line texts.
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
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
            }
            tableelement(Line; "XP NMO Line")
            {
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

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

xmlport 80122 "XP ROZM RootBareLineMin"
{
    // local object: bare root texts, line MinOccurs = Once only, bare line texts.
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
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
            }
            tableelement(Line; "XP NMO Line")
            {
                MinOccurs = Once;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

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

xmlport 80123 "XP ROZM RootBareLineMax"
{
    // local object: bare root texts, line MaxOccurs = Unbounded only, bare line texts.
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
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
            }
            tableelement(Line; "XP NMO Line")
            {
                MaxOccurs = Unbounded;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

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

xmlport 80124 "XP ROZM RootTextMinOnly"
{
    // local object: root texts with MinOccurs = Once only, bare line and line texts.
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
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
                MinOccurs = Once;
            }
            tableelement(Line; "XP NMO Line")
            {
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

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

xmlport 80125 "XP ROZM RootTextMaxOnly"
{
    // local object: root texts with MaxOccurs = Once only, bare line and line texts.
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
                MaxOccurs = Once;
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
                MaxOccurs = Once;
            }
            tableelement(Line; "XP NMO Line")
            {
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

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

xmlport 80126 "XP ROZM RootTextMixed"
{
    // local object: first root text MinOccurs = Once + MaxOccurs = Once, second root text bare, bare line.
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
            }
            tableelement(Line; "XP NMO Line")
            {
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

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

xmlport 80127 "XP ROZM LineTextMinOnly"
{
    // local object: bare root texts and line, line texts with MinOccurs = Once only.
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
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
            }
            tableelement(Line; "XP NMO Line")
            {
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                    MinOccurs = Once;
                }
                textelement(Status)
                {
                    TextType = Text;
                    MinOccurs = Once;
                }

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

xmlport 80128 "XP ROZM LineTextMaxOnly"
{
    // local object: bare root texts and line, line texts with MaxOccurs = Once only.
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
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
            }
            tableelement(Line; "XP NMO Line")
            {
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                    MaxOccurs = Once;
                }
                textelement(Status)
                {
                    TextType = Text;
                    MaxOccurs = Once;
                }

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

xmlport 80129 "XP ROZM LineTextMinMax"
{
    // local object: bare root texts and line, line texts MinOccurs = Once + MaxOccurs = Once.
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
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
            }
            tableelement(Line; "XP NMO Line")
            {
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                    MinOccurs = Once;
                    MaxOccurs = Once;
                }
                textelement(Status)
                {
                    TextType = Text;
                    MinOccurs = Once;
                    MaxOccurs = Once;
                }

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

xmlport 80130 "XP ROZM DecNoLineTrigger"
{
    // local object: all declared as in XP ROZL Utf8 MinOnce, but the line has no OnAfterGetRecord.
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
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 80131 "XP ROZM BareNoLineTrigger"
{
    // local object: nothing declared, the line has no OnAfterGetRecord.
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
            }
            textelement(DocumentNumber)
            {
                TextType = Text;
            }
            tableelement(Line; "XP NMO Line")
            {
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 80132 "XP ROZM DecNoRootTrigger"
{
    // local object: all declared as in XP ROZL Utf8 MinOnce, but the root has no OnAfterGetRecord.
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
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }
        }
    }
}

xmlport 80133 "XP ROZM DecNoTriggers"
{
    // local object: all declared as in XP ROZL Utf8 MinOnce, neither root nor line has an OnAfterGetRecord.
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
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }
            }
        }
    }
}

xmlport 80134 "XP ROZM RootSetsLineText"
{
    // local object: all declared; the root trigger sets the line text Reference, the line trigger sets Status.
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
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

                trigger OnAfterGetRecord()
                begin
                    Status := Format(Line."Line No.");
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
                Reference := 'root ' + Document."No.";
            end;
        }
    }
}

xmlport 80135 "XP ROZM LineSetsRootText"
{
    // local object: all declared; the line trigger sets the root text SenderID besides Reference.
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
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                    SenderID := 'line ' + Format(Line."Line No.");
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 80136 "XP ROZM BothSetRootText"
{
    // local object: all declared; root and line trigger both set the root text DocumentNumber.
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
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                    DocumentNumber := 'line ' + Format(Line."Line No.");
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := 'root ' + Document."No.";
            end;
        }
    }
}

xmlport 80137 "XP ROZM BothSetLineText"
{
    // local object: all declared; root and line trigger both set the line text Reference.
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
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

                trigger OnAfterGetRecord()
                begin
                    Reference := 'line ' + Format(Line."Line No.");
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
                Reference := 'root ' + Document."No.";
            end;
        }
    }
}

xmlport 80138 "XP ROZM InitSetsSender"
{
    // local object: all declared; OnInitXmlPort sets SenderID.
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
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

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

    var

    trigger OnInitXmlPort()
    begin
        SenderID := 'init';
    end;
}

xmlport 80139 "XP ROZM PreSetsSender"
{
    // local object: all declared; OnPreXmlPort sets SenderID.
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
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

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

    var

    trigger OnPreXmlPort()
    begin
        SenderID := 'pre';
    end;
}

xmlport 80140 "XP ROZM PreFiltersHead"
{
    // local object: all declared; OnPreXmlPort sets a filter on the root table element: Document.SetRange("No.", 'H3').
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
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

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

    var

    trigger OnPreXmlPort()
    begin
        Document.SetRange("No.", 'H3');
    end;
}

xmlport 80141 "XP ROZM RootProcedure"
{
    // local object: all declared; the root trigger calls a procedure of the port that sets DocumentNumber.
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
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

                trigger OnAfterGetRecord()
                begin
                    Reference := Format(Line."Line No.") + '/' + Format(Line.Qty);
                end;
            }

            trigger OnAfterGetRecord()
            begin
                SetNumber();
            end;
        }
    }

    var

    local procedure SetNumber()
    begin
        DocumentNumber := Document."No.";
    end;
}

xmlport 80142 "XP ROZM RequestPageDefined"
{
    // local object: all declared; a requestpage section is declared (UseRequestPage = false).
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
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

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

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Opt; OptVar)
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        OptVar: Boolean;
}

xmlport 80143 "XP ROZM RozTempLine"
{
    // local object: all declared as in XP ROZL Utf8 MinOnce, line UseTemporary = true.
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
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                UseTemporary = true;
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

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

xmlport 80144 "XP ROZM RozViewLine"
{
    // local object: all declared as in XP ROZL Utf8 MinOnce, line SourceTableView = where("Line No." = filter(20)).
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
                MinOccurs = Once;
                MaxOccurs = Unbounded;
                LinkTable = Document;
                LinkFields = "Head No." = field("No.");
                SourceTableView = where("Line No." = filter(20));
                textelement(Reference)
                {
                    TextType = Text;
                }
                textelement(Status)
                {
                    TextType = Text;
                }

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

xmlport 80145 "XP ROZM NmoTempLine"
{
    // local object: Root > Head > linked line with MinOccurs = Once as XP NMO Linked Min, line UseTemporary = true.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        textelement(Root)
        {
            tableelement(Head; "XP NMO Head")
            {
                fieldattribute(No; Head."No.") { }
                tableelement(Line; "XP NMO Line")
                {
                    LinkTable = Head;
                    LinkFields = "Head No." = field("No.");
                    MinOccurs = Once;
                    UseTemporary = true;
                    fieldattribute(LineNo; Line."Line No.") { }
                    fieldelement(Qty; Line.Qty) { }
                }
            }
        }
    }
}

xmlport 80146 "XP ROZM NmoViewLine"
{
    // local object: Root > Head > linked line with MinOccurs = Once as XP NMO Linked Min, line SourceTableView = where("Line No." = filter(20)).
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        textelement(Root)
        {
            tableelement(Head; "XP NMO Head")
            {
                fieldattribute(No; Head."No.") { }
                tableelement(Line; "XP NMO Line")
                {
                    LinkTable = Head;
                    LinkFields = "Head No." = field("No.");
                    MinOccurs = Once;
                    SourceTableView = where("Line No." = filter(20));
                    fieldattribute(LineNo; Line."Line No.") { }
                    fieldelement(Qty; Line.Qty) { }
                }
            }
        }
    }
}

xmlport 80147 "XP ROZM NmoTempLineTrig"
{
    // local object: Root > Head > linked line with MinOccurs = Once, UseTemporary = true, a text element and a line trigger.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        textelement(Root)
        {
            tableelement(Head; "XP NMO Head")
            {
                fieldattribute(No; Head."No.") { }
                tableelement(Line; "XP NMO Line")
                {
                    LinkTable = Head;
                    LinkFields = "Head No." = field("No.");
                    MinOccurs = Once;
                    UseTemporary = true;
                    fieldattribute(LineNo; Line."Line No.") { }
                    textelement(Reference)
                    {
                        TextType = Text;
                    }

                    trigger OnAfterGetRecord()
                    begin
                        Reference := 'trig ' + Format(Line."Line No.");
                    end;
                }
            }
        }
    }
}

xmlport 80148 "XP ROZM NmoViewLineTrig"
{
    // local object: Root > Head > linked line with MinOccurs = Once, SourceTableView = where("Line No." = filter(20)), a text element and a line trigger.
    Format = Xml;
    FormatEvaluate = Legacy;
    UseRequestPage = false;
    Direction = Export;
    Encoding = UTF8;

    schema
    {
        textelement(Root)
        {
            tableelement(Head; "XP NMO Head")
            {
                fieldattribute(No; Head."No.") { }
                tableelement(Line; "XP NMO Line")
                {
                    LinkTable = Head;
                    LinkFields = "Head No." = field("No.");
                    MinOccurs = Once;
                    SourceTableView = where("Line No." = filter(20));
                    fieldattribute(LineNo; Line."Line No.") { }
                    textelement(Reference)
                    {
                        TextType = Text;
                    }

                    trigger OnAfterGetRecord()
                    begin
                        Reference := 'trig ' + Format(Line."Line No.");
                    end;
                }
            }
        }
    }
}
