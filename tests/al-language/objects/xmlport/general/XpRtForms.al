// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: Probe Observer, System Application codeunit "Temp Blob"; tables, seed, export helper and ports "XP RT U16 Base" and
//   "XP RT Utf8 Base" from the XpRt*.al files of this folder; codeunit 50373, xmlports 51384-51393
// local object: the filters and views of an Xml export with a linked line element are what is under test.
// Probe: written against a local BC 28.5 service tier (standalone extension first, then this file). The corpus CI matrix checks BC 27.5, 28.5 and
//   29.0. Al-runner issue 6924, runner pull request 10570. Zero to three filters on the passed head or line record (static call and
//   SetTableView) and line SourceTableViews with a filter, a sorting with its order, or both.
// BC versions: 27, 28, 29

codeunit 50373 "XP RT Forms"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Seed: Codeunit "XP RT Seed";
        Exp: Codeunit "XP RT Export";

    local procedure Prepare()
    var
        Head: Record "XP RT Head";
    begin
        Seed.Seed();
        Head.Get('H04');
        Head.Version := 'V2';
        Head.Modify();
    end;

    // 0 to 3 filters on the heads; each one moves the first selected head (none: H01; then H03, H04, H05).
    local procedure FilterHead(var Head: Record "XP RT Head"; Count: Integer)
    begin
        Head.Reset();
        if Count >= 1 then
            Head.SetRange("No.", 'H03', 'H05');
        if Count >= 2 then
            Head.SetFilter(Name, '<=Z96');
        if Count >= 3 then
            Head.SetRange(Version, 'V1');
    end;

    // 0 to 3 filters on the lines of H04 (10/3, 20/8, 30/1) or of H01 (10/5, 20/7).
    local procedure FilterLine(var Line: Record "XP RT Line"; HeadNo: Code[10]; Count: Integer)
    begin
        Line.Reset();
        if Count >= 1 then
            Line.SetFilter(Qty, '>=3');
        if Count >= 2 then
            Line.SetRange("Line No.", 20, 30);
        if Count >= 3 then
            Line.SetRange("Head No.", HeadNo);
    end;

    local procedure Instance(Utf16: Boolean; var Head: Record "XP RT Head"; var Line: Record "XP RT Line"; SetHead: Boolean; SetLine: Boolean): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Port: XmlPort "XP RT U16 Base";
        Port8: XmlPort "XP RT Utf8 Base";
        OutS: OutStream;
        InS: InStream;
        Part: Text;
        Joined: Text;
        Ok: Boolean;
    begin
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        if Utf16 then begin
            Port.SetDestination(OutS);
            if SetHead then
                Port.SetTableView(Head);
            if SetLine then
                Port.SetTableView(Line);
            Ok := Port.Export();
            TempBlob.CreateInStream(InS, TextEncoding::UTF16);
        end else begin
            Port8.SetDestination(OutS);
            if SetHead then
                Port8.SetTableView(Head);
            if SetLine then
                Port8.SetTableView(Line);
            Ok := Port8.Export();
            TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        end;
        if not Ok then
            exit('ERROR: ' + GetLastErrorText());
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Joined <> '' then
                Joined += '|';
            Joined += Part;
        end;
        exit(Joined);
    end;

    [Test]
    procedure Static_Utf16_Head0()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterHead(Head, 0);
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 Base", Head, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Static_Utf16_Line0()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterLine(Line, 'H01', 0);
        Observer.Observe('doc', Exp.ExportLine(Xmlport::"XP RT U16 Base", Line, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf16_Head0()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterHead(Head, 0);
        Observer.Observe('doc', Instance(true, Head, Line, true, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf16_Line0()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterLine(Line, 'H01', 0);
        Observer.Observe('doc', Instance(true, Head, Line, false, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf16_Both0()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.SetRange("No.", 'H04');
        FilterLine(Line, 'H04', 0);
        Observer.Observe('doc', Instance(true, Head, Line, true, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Static_Utf16_Head1()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterHead(Head, 1);
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 Base", Head, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Static_Utf16_Line1()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterLine(Line, 'H01', 1);
        Observer.Observe('doc', Exp.ExportLine(Xmlport::"XP RT U16 Base", Line, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf16_Head1()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterHead(Head, 1);
        Observer.Observe('doc', Instance(true, Head, Line, true, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf16_Line1()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterLine(Line, 'H01', 1);
        Observer.Observe('doc', Instance(true, Head, Line, false, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf16_Both1()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.SetRange("No.", 'H04');
        FilterLine(Line, 'H04', 1);
        Observer.Observe('doc', Instance(true, Head, Line, true, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Static_Utf16_Head2()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterHead(Head, 2);
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 Base", Head, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Static_Utf16_Line2()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterLine(Line, 'H01', 2);
        Observer.Observe('doc', Exp.ExportLine(Xmlport::"XP RT U16 Base", Line, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf16_Head2()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterHead(Head, 2);
        Observer.Observe('doc', Instance(true, Head, Line, true, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf16_Line2()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterLine(Line, 'H01', 2);
        Observer.Observe('doc', Instance(true, Head, Line, false, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf16_Both2()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.SetRange("No.", 'H04');
        FilterLine(Line, 'H04', 2);
        Observer.Observe('doc', Instance(true, Head, Line, true, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Static_Utf16_Head3()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterHead(Head, 3);
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 Base", Head, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference>10/6</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>15/2</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Static_Utf16_Line3()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterLine(Line, 'H01', 3);
        Observer.Observe('doc', Exp.ExportLine(Xmlport::"XP RT U16 Base", Line, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf16_Head3()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterHead(Head, 3);
        Observer.Observe('doc', Instance(true, Head, Line, true, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference>10/6</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>15/2</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf16_Line3()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterLine(Line, 'H01', 3);
        Observer.Observe('doc', Instance(true, Head, Line, false, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf16_Both3()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.SetRange("No.", 'H04');
        FilterLine(Line, 'H04', 3);
        Observer.Observe('doc', Instance(true, Head, Line, true, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf16_None()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Observer.Observe('doc', Instance(true, Head, Line, false, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Static_Utf16_HeadKeyDesc()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterHead(Head, 2);
        Head.SetCurrentKey(Name);
        Head.Ascending(false);
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 Base", Head, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf16_HeadKeyDesc()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterHead(Head, 3);
        Head.SetCurrentKey(Name);
        Head.Ascending(false);
        Observer.Observe('doc', Instance(true, Head, Line, true, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference>10/6</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>15/2</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Static_Utf16_LineKeyDesc()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterLine(Line, 'H01', 1);
        Line.SetRange("Head Version", 'V1');
        Line.SetCurrentKey(Qty);
        Line.Ascending(false);
        Observer.Observe('doc', Exp.ExportLine(Xmlport::"XP RT U16 Base", Line, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf16_LineKeyDesc()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.SetRange("No.", 'H04');
        FilterLine(Line, 'H04', 1);
        Line.SetCurrentKey(Qty);
        Line.Ascending(false);
        Observer.Observe('doc', Instance(true, Head, Line, true, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Source_Utf16_VNo_H01()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.Get('H01');
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 VNo", Head, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Source_Utf16_VNo_H04()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.Get('H04');
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 VNo", Head, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Source_Utf16_VNo_H05()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.Get('H05');
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 VNo", Head, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Source_Utf16_VTwo_H01()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.Get('H01');
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 VTwo", Head, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Source_Utf16_VTwo_H04()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.Get('H04');
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 VTwo", Head, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Source_Utf16_VTwo_H05()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.Get('H05');
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 VTwo", Head, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Source_Utf16_VSortNo_H01()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.Get('H01');
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 VSortNo", Head, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Source_Utf16_VSortNo_H04()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.Get('H04');
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 VSortNo", Head, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Source_Utf16_VSortNo_H05()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.Get('H05');
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 VSortNo", Head, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference>15/2</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/6</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Source_Utf16_VSortAsc_H01()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.Get('H01');
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 VSortAsc", Head, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Source_Utf16_VSortAsc_H04()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.Get('H04');
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 VSortAsc", Head, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Source_Utf16_VSortAsc_H05()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.Get('H05');
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 VSortAsc", Head, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference>15/2</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/6</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Source_Utf16_VFiltKey_H01()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.Get('H01');
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 VFiltKey", Head, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Source_Utf16_VFiltKey_H04()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.Get('H04');
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 VFiltKey", Head, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Source_Utf16_VFiltKey_H05()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.Get('H05');
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT U16 VFiltKey", Head, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference>10/6</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Static_Utf8_Head0()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterHead(Head, 0);
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 Base", Head, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Static_Utf8_Line0()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterLine(Line, 'H01', 0);
        Observer.Observe('doc', Exp.ExportLine(Xmlport::"XP RT Utf8 Base", Line, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf8_Head0()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterHead(Head, 0);
        Observer.Observe('doc', Instance(false, Head, Line, true, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf8_Line0()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterLine(Line, 'H01', 0);
        Observer.Observe('doc', Instance(false, Head, Line, false, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf8_Both0()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.SetRange("No.", 'H04');
        FilterLine(Line, 'H04', 0);
        Observer.Observe('doc', Instance(false, Head, Line, true, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Static_Utf8_Head1()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterHead(Head, 1);
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 Base", Head, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Static_Utf8_Line1()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterLine(Line, 'H01', 1);
        Observer.Observe('doc', Exp.ExportLine(Xmlport::"XP RT Utf8 Base", Line, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf8_Head1()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterHead(Head, 1);
        Observer.Observe('doc', Instance(false, Head, Line, true, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H03</DocumentNumber>|  <Line>|    <Reference>10/9</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf8_Line1()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterLine(Line, 'H01', 1);
        Observer.Observe('doc', Instance(false, Head, Line, false, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf8_Both1()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.SetRange("No.", 'H04');
        FilterLine(Line, 'H04', 1);
        Observer.Observe('doc', Instance(false, Head, Line, true, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Static_Utf8_Head2()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterHead(Head, 2);
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 Base", Head, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Static_Utf8_Line2()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterLine(Line, 'H01', 2);
        Observer.Observe('doc', Exp.ExportLine(Xmlport::"XP RT Utf8 Base", Line, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf8_Head2()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterHead(Head, 2);
        Observer.Observe('doc', Instance(false, Head, Line, true, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf8_Line2()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterLine(Line, 'H01', 2);
        Observer.Observe('doc', Instance(false, Head, Line, false, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf8_Both2()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.SetRange("No.", 'H04');
        FilterLine(Line, 'H04', 2);
        Observer.Observe('doc', Instance(false, Head, Line, true, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Static_Utf8_Head3()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterHead(Head, 3);
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 Base", Head, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference>10/6</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>15/2</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Static_Utf8_Line3()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterLine(Line, 'H01', 3);
        Observer.Observe('doc', Exp.ExportLine(Xmlport::"XP RT Utf8 Base", Line, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf8_Head3()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterHead(Head, 3);
        Observer.Observe('doc', Instance(false, Head, Line, true, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference>10/6</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>15/2</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf8_Line3()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterLine(Line, 'H01', 3);
        Observer.Observe('doc', Instance(false, Head, Line, false, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf8_Both3()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.SetRange("No.", 'H04');
        FilterLine(Line, 'H04', 3);
        Observer.Observe('doc', Instance(false, Head, Line, true, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf8_None()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Observer.Observe('doc', Instance(false, Head, Line, false, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Static_Utf8_HeadKeyDesc()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterHead(Head, 2);
        Head.SetCurrentKey(Name);
        Head.Ascending(false);
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 Base", Head, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf8_HeadKeyDesc()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterHead(Head, 3);
        Head.SetCurrentKey(Name);
        Head.Ascending(false);
        Observer.Observe('doc', Instance(false, Head, Line, true, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference>10/6</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>15/2</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Static_Utf8_LineKeyDesc()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        FilterLine(Line, 'H01', 1);
        Line.SetRange("Head Version", 'V1');
        Line.SetCurrentKey(Qty);
        Line.Ascending(false);
        Observer.Observe('doc', Exp.ExportLine(Xmlport::"XP RT Utf8 Base", Line, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure View_Utf8_LineKeyDesc()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.SetRange("No.", 'H04');
        FilterLine(Line, 'H04', 1);
        Line.SetCurrentKey(Qty);
        Line.Ascending(false);
        Observer.Observe('doc', Instance(false, Head, Line, true, true));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Source_Utf8_VNo_H01()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.Get('H01');
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 VNo", Head, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Source_Utf8_VNo_H04()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.Get('H04');
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 VNo", Head, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Source_Utf8_VNo_H05()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.Get('H05');
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 VNo", Head, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Source_Utf8_VTwo_H01()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.Get('H01');
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 VTwo", Head, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Source_Utf8_VTwo_H04()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.Get('H04');
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 VTwo", Head, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Source_Utf8_VTwo_H05()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.Get('H05');
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 VTwo", Head, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference />|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Source_Utf8_VSortNo_H01()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.Get('H01');
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 VSortNo", Head, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Source_Utf8_VSortNo_H04()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.Get('H04');
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 VSortNo", Head, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Source_Utf8_VSortNo_H05()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.Get('H05');
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 VSortNo", Head, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference>15/2</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/6</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Source_Utf8_VSortAsc_H01()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.Get('H01');
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 VSortAsc", Head, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Source_Utf8_VSortAsc_H04()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.Get('H04');
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 VSortAsc", Head, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>30/1</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Source_Utf8_VSortAsc_H05()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.Get('H05');
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 VSortAsc", Head, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference>15/2</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/6</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Source_Utf8_VFiltKey_H01()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.Get('H01');
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 VFiltKey", Head, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Source_Utf8_VFiltKey_H04()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.Get('H04');
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 VFiltKey", Head, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H04</DocumentNumber>|  <Line>|    <Reference>20/8</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>10/3</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;

    [Test]
    procedure Source_Utf8_VFiltKey_H05()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
    begin
        Prepare();
        Head.Get('H05');
        Head.SetRecFilter();
        Observer.Observe('doc', Exp.ExportHead(Xmlport::"XP RT Utf8 VFiltKey", Head, false));
        Observer.Expect('doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H05</DocumentNumber>|  <Line>|    <Reference>10/6</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Verify();
    end;
}

xmlport 51384 "XP RT U16 VNo"
{
    // local object: U16 port, root once and zero with a linked line element.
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
                SourceTableView = where("Line No." = filter(>=20));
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

xmlport 51385 "XP RT U16 VTwo"
{
    // local object: U16 port, root once and zero with a linked line element.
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
                SourceTableView = where("Line No." = filter(>=20), Qty = filter(>=7));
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

xmlport 51386 "XP RT U16 VSortNo"
{
    // local object: U16 port, root once and zero with a linked line element.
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
                SourceTableView = sorting("Head No.", "Line No.") order(descending);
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

xmlport 51387 "XP RT U16 VSortAsc"
{
    // local object: U16 port, root once and zero with a linked line element.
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
                SourceTableView = sorting(Qty) order(ascending);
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

xmlport 51388 "XP RT U16 VFiltKey"
{
    // local object: U16 port, root once and zero with a linked line element.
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
                SourceTableView = sorting(Qty) order(descending) where(Qty = filter(>=3));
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

xmlport 51389 "XP RT Utf8 VNo"
{
    // local object: Utf8 port, root once and zero with a linked line element.
    Format = Xml;
    FormatEvaluate = Legacy;
    Encoding = UTF8;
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
                SourceTableView = where("Line No." = filter(>=20));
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

xmlport 51390 "XP RT Utf8 VTwo"
{
    // local object: Utf8 port, root once and zero with a linked line element.
    Format = Xml;
    FormatEvaluate = Legacy;
    Encoding = UTF8;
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
                SourceTableView = where("Line No." = filter(>=20), Qty = filter(>=7));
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

xmlport 51391 "XP RT Utf8 VSortNo"
{
    // local object: Utf8 port, root once and zero with a linked line element.
    Format = Xml;
    FormatEvaluate = Legacy;
    Encoding = UTF8;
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
                SourceTableView = sorting("Head No.", "Line No.") order(descending);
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

xmlport 51392 "XP RT Utf8 VSortAsc"
{
    // local object: Utf8 port, root once and zero with a linked line element.
    Format = Xml;
    FormatEvaluate = Legacy;
    Encoding = UTF8;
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
                SourceTableView = sorting(Qty) order(ascending);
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

xmlport 51393 "XP RT Utf8 VFiltKey"
{
    // local object: Utf8 port, root once and zero with a linked line element.
    Format = Xml;
    FormatEvaluate = Legacy;
    Encoding = UTF8;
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
                SourceTableView = sorting(Qty) order(descending) where(Qty = filter(>=3));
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

