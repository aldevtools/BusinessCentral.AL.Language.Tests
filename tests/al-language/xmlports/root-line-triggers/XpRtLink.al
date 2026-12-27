// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: Probe Observer, System Application codeunit "Temp Blob"; tables and seed from XpRtTables.al of this folder; codeunits 50374, 50377,
//   xmlports 51394-51397
// local object: how the link, the line's SourceTableView and a passed line filter combine, is what is under test.
// Probe: written against a local BC 28.5 service tier (standalone extension first, then this file). The corpus CI matrix checks BC 27.5, 28.5 and
//   29.0. Al-runner issue 6924, runner pull request 10570.
//   Each value lists one export after the other: P0..P5 = the passed line filter (none, Head No. H01, H03, H01|H03, H02|H04, Qty >= 7), S = static and
//   I = instance export with passed head filter 1..4 (H01, H02, H01..H03, H03..H05), N = no record. In [..]: D = DocumentNumber, then the lines.
// BC versions: 27, 28, 29

codeunit 50377 "XP RT Link Input"
{
    // local object: the passed filters and the short form of an exported document.
    procedure PassLine(var Line: Record "XP RT Line"; P: Integer)
    begin
        Line.Reset();
        case P of
            1:
                Line.SetRange("Head No.", 'H01');
            2:
                Line.SetRange("Head No.", 'H03');
            3:
                Line.SetFilter("Head No.", 'H01|H03');
            4:
                Line.SetFilter("Head No.", 'H02|H04');
            5:
                Line.SetFilter(Qty, '>=7');
        end;
    end;

    procedure PassHead(var Head: Record "XP RT Head"; H: Integer)
    begin
        Head.Reset();
        case H of
            1:
                Head.SetRange("No.", 'H01');
            2:
                Head.SetRange("No.", 'H02');
            3:
                Head.SetRange("No.", 'H01', 'H03');
            4:
                Head.SetRange("No.", 'H03', 'H05');
        end;
    end;

    procedure Short(var TempBlob: Codeunit "Temp Blob"): Text
    var
        InS: InStream;
        Part: Text;
        Res: Text;
    begin
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Part);
            if Part.Contains('<DocumentNumber>') then
                Res += 'D=' + CopyStr(Part, StrPos(Part, '>') + 1, 3) + ':';
            if Part.Contains('<Reference>') then
                Res += CopyStr(Part, StrPos(Part, '>') + 1, StrPos(Part, '</') - StrPos(Part, '>') - 1) + ',';
            if Part.Contains('<Reference />') then
                Res += 'e,';
        end;
        exit(Res);
    end;
}

xmlport 51394 "XP RT Link Plain"
{
    // local object: root table element once and zero with a linked line element.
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

xmlport 51395 "XP RT Link ViewOut"
{
    // local object: root table element once and zero with a linked line element.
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
                SourceTableView = where("Head No." = const('H03'));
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

xmlport 51396 "XP RT Link ViewIn"
{
    // local object: root table element once and zero with a linked line element.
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
                SourceTableView = where("Head No." = const('H01'));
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

xmlport 51397 "XP RT Link ViewTwo"
{
    // local object: root table element once and zero with a linked line element.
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
                SourceTableView = where("Head No." = filter('H01|H03'), Qty = filter(>=6));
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

codeunit 50374 "XP RT Link"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Seed: Codeunit "XP RT Seed";
        Input: Codeunit "XP RT Link Input";

    [Test]
    procedure Plain_StaticLine()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
        TempBlob: Codeunit "Temp Blob";
        Port: XmlPort "XP RT Link Plain";
        OutS: OutStream;
        Res: Text;
        P: Integer;
    begin
        Seed.Seed();
        for P := 0 to 5 do begin
            Clear(TempBlob);
            TempBlob.CreateOutStream(OutS);
            Input.PassLine(Line, P);
            Xmlport.Export(Xmlport::"XP RT Link Plain", OutS, Line);
            Res += 'P' + Format(P) + '[' + Input.Short(TempBlob) + ']';
        end;
        Observer.Observe('cells', Res);
        Observer.Expect('cells', 'P0[D=H01:10/5,20/7,]P1[D=H01:10/5,20/7,]P2[D=H01:e,]P3[D=H01:10/5,20/7,]P4[D=H01:e,]P5[D=H01:20/7,]');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_InstLine()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
        TempBlob: Codeunit "Temp Blob";
        Port: XmlPort "XP RT Link Plain";
        OutS: OutStream;
        Res: Text;
        P: Integer;
    begin
        Seed.Seed();
        for P := 0 to 5 do begin
            Clear(TempBlob);
            Clear(Port);
            TempBlob.CreateOutStream(OutS);
            Input.PassLine(Line, P);
            Port.SetDestination(OutS);
            Port.SetTableView(Line);
            Port.Export();
            Res += 'P' + Format(P) + '[' + Input.Short(TempBlob) + ']';
        end;
        Observer.Observe('cells', Res);
        Observer.Expect('cells', 'P0[D=H01:10/5,20/7,]P1[D=H01:10/5,20/7,]P2[D=H01:e,]P3[D=H01:10/5,20/7,]P4[D=H01:e,]P5[D=H01:20/7,]');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Head()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
        TempBlob: Codeunit "Temp Blob";
        Port: XmlPort "XP RT Link Plain";
        OutS: OutStream;
        Res: Text;
        H: Integer;
    begin
        Seed.Seed();
        for H := 1 to 4 do begin
            Clear(TempBlob);
            TempBlob.CreateOutStream(OutS);
            Input.PassHead(Head, H);
            Xmlport.Export(Xmlport::"XP RT Link Plain", OutS, Head);
            Res += 'S' + Format(H) + '[' + Input.Short(TempBlob) + ']';
            Clear(TempBlob);
            Clear(Port);
            TempBlob.CreateOutStream(OutS);
            Port.SetDestination(OutS);
            Port.SetTableView(Head);
            Port.Export();
            Res += 'I' + Format(H) + '[' + Input.Short(TempBlob) + ']';
        end;
        Clear(TempBlob);
        TempBlob.CreateOutStream(OutS);
        Xmlport.Export(Xmlport::"XP RT Link Plain", OutS);
        Res += 'N[' + Input.Short(TempBlob) + ']';
        Observer.Observe('cells', Res);
        Observer.Expect('cells', 'S1[D=H01:10/5,20/7,]I1[D=H01:10/5,20/7,]S2[D=H02:e,]I2[D=H02:e,]S3[D=H01:10/5,20/7,]I3[D=H01:10/5,20/7,]S4[D=H03:10/9,]I4[D=H03:10/9,]N[D=H01:10/5,20/7,]');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_InstBoth()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
        TempBlob: Codeunit "Temp Blob";
        Port: XmlPort "XP RT Link Plain";
        OutS: OutStream;
        Res: Text;
        H: Integer;
        P: Integer;
    begin
        Seed.Seed();
        for H := 1 to 4 do
            for P := 1 to 5 do begin
                Clear(TempBlob);
                Clear(Port);
                TempBlob.CreateOutStream(OutS);
                Input.PassHead(Head, H);
                Input.PassLine(Line, P);
                Port.SetDestination(OutS);
                Port.SetTableView(Head);
                Port.SetTableView(Line);
                Port.Export();
                Res += 'H' + Format(H) + 'P' + Format(P) + '[' + Input.Short(TempBlob) + ']';
            end;
        Observer.Observe('cells', Res);
        Observer.Expect('cells', 'H1P1[D=H01:10/5,20/7,]H1P2[D=H01:e,]H1P3[D=H01:10/5,20/7,]H1P4[D=H01:e,]H1P5[D=H01:20/7,]H2P1[D=H02:e,]H2P2[D=H02:e,]H2P3[D=H02:e,]H2P4[D=H02:e,]H2P5[D=H02:e,]H3P1[D=H01:10/5,20/7,]H3P2[D=H01:e,]H3P3[D=H01:10/5,20/7,]H3P4[D=H01:e,]H3P5[D=H01:20/7,]H4P1[D=H03:e,]H4P2[D=H03:10/9,]H4P3[D=H03:10/9,]H4P4[D=H03:e,]H4P5[D=H03:10/9,]');
        Observer.Verify();
    end;

    [Test]
    procedure Plain_Twice()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
        TempBlob: Codeunit "Temp Blob";
        Port: XmlPort "XP RT Link Plain";
        OutS: OutStream;
        Res: Text;
        P: Integer;
    begin
        Seed.Seed();
        for P := 0 to 5 do begin
            Clear(Port);
            Input.PassLine(Line, P);
            Port.SetTableView(Line);
            Clear(TempBlob);
            TempBlob.CreateOutStream(OutS);
            Port.SetDestination(OutS);
            Port.Export();
            Res += 'P' + Format(P) + '[' + Input.Short(TempBlob) + ']';
            Clear(TempBlob);
            TempBlob.CreateOutStream(OutS);
            Port.SetDestination(OutS);
            Port.Export();
            Res += '[' + Input.Short(TempBlob) + ']';
        end;
        Observer.Observe('cells', Res);
        Observer.Expect('cells', 'P0[D=H01:10/5,20/7,][D=H01:10/5,20/7,]P1[D=H01:10/5,20/7,][D=H01:10/5,20/7,]P2[D=H01:e,][D=H01:e,]P3[D=H01:10/5,20/7,][D=H01:10/5,20/7,]P4[D=H01:e,][D=H01:e,]P5[D=H01:20/7,][D=H01:20/7,]');
        Observer.Verify();
    end;

    [Test]
    procedure ViewOut_StaticLine()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
        TempBlob: Codeunit "Temp Blob";
        Port: XmlPort "XP RT Link ViewOut";
        OutS: OutStream;
        Res: Text;
        P: Integer;
    begin
        Seed.Seed();
        for P := 0 to 5 do begin
            Clear(TempBlob);
            TempBlob.CreateOutStream(OutS);
            Input.PassLine(Line, P);
            Xmlport.Export(Xmlport::"XP RT Link ViewOut", OutS, Line);
            Res += 'P' + Format(P) + '[' + Input.Short(TempBlob) + ']';
        end;
        Observer.Observe('cells', Res);
        Observer.Expect('cells', 'P0[D=H01:e,]P1[D=H01:e,]P2[D=H01:e,]P3[D=H01:e,]P4[D=H01:e,]P5[D=H01:e,]');
        Observer.Verify();
    end;

    [Test]
    procedure ViewOut_InstLine()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
        TempBlob: Codeunit "Temp Blob";
        Port: XmlPort "XP RT Link ViewOut";
        OutS: OutStream;
        Res: Text;
        P: Integer;
    begin
        Seed.Seed();
        for P := 0 to 5 do begin
            Clear(TempBlob);
            Clear(Port);
            TempBlob.CreateOutStream(OutS);
            Input.PassLine(Line, P);
            Port.SetDestination(OutS);
            Port.SetTableView(Line);
            Port.Export();
            Res += 'P' + Format(P) + '[' + Input.Short(TempBlob) + ']';
        end;
        Observer.Observe('cells', Res);
        Observer.Expect('cells', 'P0[D=H01:e,]P1[D=H01:e,]P2[D=H01:e,]P3[D=H01:e,]P4[D=H01:e,]P5[D=H01:e,]');
        Observer.Verify();
    end;

    [Test]
    procedure ViewOut_Head()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
        TempBlob: Codeunit "Temp Blob";
        Port: XmlPort "XP RT Link ViewOut";
        OutS: OutStream;
        Res: Text;
        H: Integer;
    begin
        Seed.Seed();
        for H := 1 to 4 do begin
            Clear(TempBlob);
            TempBlob.CreateOutStream(OutS);
            Input.PassHead(Head, H);
            Xmlport.Export(Xmlport::"XP RT Link ViewOut", OutS, Head);
            Res += 'S' + Format(H) + '[' + Input.Short(TempBlob) + ']';
            Clear(TempBlob);
            Clear(Port);
            TempBlob.CreateOutStream(OutS);
            Port.SetDestination(OutS);
            Port.SetTableView(Head);
            Port.Export();
            Res += 'I' + Format(H) + '[' + Input.Short(TempBlob) + ']';
        end;
        Clear(TempBlob);
        TempBlob.CreateOutStream(OutS);
        Xmlport.Export(Xmlport::"XP RT Link ViewOut", OutS);
        Res += 'N[' + Input.Short(TempBlob) + ']';
        Observer.Observe('cells', Res);
        Observer.Expect('cells', 'S1[D=H01:e,]I1[D=H01:e,]S2[D=H02:e,]I2[D=H02:e,]S3[D=H01:e,]I3[D=H01:e,]S4[D=H03:10/9,]I4[D=H03:10/9,]N[D=H01:e,]');
        Observer.Verify();
    end;

    [Test]
    procedure ViewOut_InstBoth()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
        TempBlob: Codeunit "Temp Blob";
        Port: XmlPort "XP RT Link ViewOut";
        OutS: OutStream;
        Res: Text;
        H: Integer;
        P: Integer;
    begin
        Seed.Seed();
        for H := 1 to 4 do
            for P := 1 to 5 do begin
                Clear(TempBlob);
                Clear(Port);
                TempBlob.CreateOutStream(OutS);
                Input.PassHead(Head, H);
                Input.PassLine(Line, P);
                Port.SetDestination(OutS);
                Port.SetTableView(Head);
                Port.SetTableView(Line);
                Port.Export();
                Res += 'H' + Format(H) + 'P' + Format(P) + '[' + Input.Short(TempBlob) + ']';
            end;
        Observer.Observe('cells', Res);
        Observer.Expect('cells', 'H1P1[D=H01:e,]H1P2[D=H01:e,]H1P3[D=H01:e,]H1P4[D=H01:e,]H1P5[D=H01:e,]H2P1[D=H02:e,]H2P2[D=H02:e,]H2P3[D=H02:e,]H2P4[D=H02:e,]H2P5[D=H02:e,]H3P1[D=H01:e,]H3P2[D=H01:e,]H3P3[D=H01:e,]H3P4[D=H01:e,]H3P5[D=H01:e,]H4P1[D=H03:e,]H4P2[D=H03:10/9,]H4P3[D=H03:10/9,]H4P4[D=H03:e,]H4P5[D=H03:10/9,]');
        Observer.Verify();
    end;

    [Test]
    procedure ViewOut_Twice()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
        TempBlob: Codeunit "Temp Blob";
        Port: XmlPort "XP RT Link ViewOut";
        OutS: OutStream;
        Res: Text;
        P: Integer;
    begin
        Seed.Seed();
        for P := 0 to 5 do begin
            Clear(Port);
            Input.PassLine(Line, P);
            Port.SetTableView(Line);
            Clear(TempBlob);
            TempBlob.CreateOutStream(OutS);
            Port.SetDestination(OutS);
            Port.Export();
            Res += 'P' + Format(P) + '[' + Input.Short(TempBlob) + ']';
            Clear(TempBlob);
            TempBlob.CreateOutStream(OutS);
            Port.SetDestination(OutS);
            Port.Export();
            Res += '[' + Input.Short(TempBlob) + ']';
        end;
        Observer.Observe('cells', Res);
        Observer.Expect('cells', 'P0[D=H01:e,][D=H01:e,]P1[D=H01:e,][D=H01:e,]P2[D=H01:e,][D=H01:e,]P3[D=H01:e,][D=H01:e,]P4[D=H01:e,][D=H01:e,]P5[D=H01:e,][D=H01:e,]');
        Observer.Verify();
    end;

    [Test]
    procedure ViewIn_StaticLine()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
        TempBlob: Codeunit "Temp Blob";
        Port: XmlPort "XP RT Link ViewIn";
        OutS: OutStream;
        Res: Text;
        P: Integer;
    begin
        Seed.Seed();
        for P := 0 to 5 do begin
            Clear(TempBlob);
            TempBlob.CreateOutStream(OutS);
            Input.PassLine(Line, P);
            Xmlport.Export(Xmlport::"XP RT Link ViewIn", OutS, Line);
            Res += 'P' + Format(P) + '[' + Input.Short(TempBlob) + ']';
        end;
        Observer.Observe('cells', Res);
        Observer.Expect('cells', 'P0[D=H01:10/5,20/7,]P1[D=H01:10/5,20/7,]P2[D=H01:e,]P3[D=H01:10/5,20/7,]P4[D=H01:e,]P5[D=H01:20/7,]');
        Observer.Verify();
    end;

    [Test]
    procedure ViewIn_InstLine()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
        TempBlob: Codeunit "Temp Blob";
        Port: XmlPort "XP RT Link ViewIn";
        OutS: OutStream;
        Res: Text;
        P: Integer;
    begin
        Seed.Seed();
        for P := 0 to 5 do begin
            Clear(TempBlob);
            Clear(Port);
            TempBlob.CreateOutStream(OutS);
            Input.PassLine(Line, P);
            Port.SetDestination(OutS);
            Port.SetTableView(Line);
            Port.Export();
            Res += 'P' + Format(P) + '[' + Input.Short(TempBlob) + ']';
        end;
        Observer.Observe('cells', Res);
        Observer.Expect('cells', 'P0[D=H01:10/5,20/7,]P1[D=H01:10/5,20/7,]P2[D=H01:e,]P3[D=H01:10/5,20/7,]P4[D=H01:e,]P5[D=H01:20/7,]');
        Observer.Verify();
    end;

    [Test]
    procedure ViewIn_Head()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
        TempBlob: Codeunit "Temp Blob";
        Port: XmlPort "XP RT Link ViewIn";
        OutS: OutStream;
        Res: Text;
        H: Integer;
    begin
        Seed.Seed();
        for H := 1 to 4 do begin
            Clear(TempBlob);
            TempBlob.CreateOutStream(OutS);
            Input.PassHead(Head, H);
            Xmlport.Export(Xmlport::"XP RT Link ViewIn", OutS, Head);
            Res += 'S' + Format(H) + '[' + Input.Short(TempBlob) + ']';
            Clear(TempBlob);
            Clear(Port);
            TempBlob.CreateOutStream(OutS);
            Port.SetDestination(OutS);
            Port.SetTableView(Head);
            Port.Export();
            Res += 'I' + Format(H) + '[' + Input.Short(TempBlob) + ']';
        end;
        Clear(TempBlob);
        TempBlob.CreateOutStream(OutS);
        Xmlport.Export(Xmlport::"XP RT Link ViewIn", OutS);
        Res += 'N[' + Input.Short(TempBlob) + ']';
        Observer.Observe('cells', Res);
        Observer.Expect('cells', 'S1[D=H01:10/5,20/7,]I1[D=H01:10/5,20/7,]S2[D=H02:e,]I2[D=H02:e,]S3[D=H01:10/5,20/7,]I3[D=H01:10/5,20/7,]S4[D=H03:e,]I4[D=H03:e,]N[D=H01:10/5,20/7,]');
        Observer.Verify();
    end;

    [Test]
    procedure ViewIn_InstBoth()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
        TempBlob: Codeunit "Temp Blob";
        Port: XmlPort "XP RT Link ViewIn";
        OutS: OutStream;
        Res: Text;
        H: Integer;
        P: Integer;
    begin
        Seed.Seed();
        for H := 1 to 4 do
            for P := 1 to 5 do begin
                Clear(TempBlob);
                Clear(Port);
                TempBlob.CreateOutStream(OutS);
                Input.PassHead(Head, H);
                Input.PassLine(Line, P);
                Port.SetDestination(OutS);
                Port.SetTableView(Head);
                Port.SetTableView(Line);
                Port.Export();
                Res += 'H' + Format(H) + 'P' + Format(P) + '[' + Input.Short(TempBlob) + ']';
            end;
        Observer.Observe('cells', Res);
        Observer.Expect('cells', 'H1P1[D=H01:10/5,20/7,]H1P2[D=H01:e,]H1P3[D=H01:10/5,20/7,]H1P4[D=H01:e,]H1P5[D=H01:20/7,]H2P1[D=H02:e,]H2P2[D=H02:e,]H2P3[D=H02:e,]H2P4[D=H02:e,]H2P5[D=H02:e,]H3P1[D=H01:10/5,20/7,]H3P2[D=H01:e,]H3P3[D=H01:10/5,20/7,]H3P4[D=H01:e,]H3P5[D=H01:20/7,]H4P1[D=H03:e,]H4P2[D=H03:e,]H4P3[D=H03:e,]H4P4[D=H03:e,]H4P5[D=H03:e,]');
        Observer.Verify();
    end;

    [Test]
    procedure ViewIn_Twice()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
        TempBlob: Codeunit "Temp Blob";
        Port: XmlPort "XP RT Link ViewIn";
        OutS: OutStream;
        Res: Text;
        P: Integer;
    begin
        Seed.Seed();
        for P := 0 to 5 do begin
            Clear(Port);
            Input.PassLine(Line, P);
            Port.SetTableView(Line);
            Clear(TempBlob);
            TempBlob.CreateOutStream(OutS);
            Port.SetDestination(OutS);
            Port.Export();
            Res += 'P' + Format(P) + '[' + Input.Short(TempBlob) + ']';
            Clear(TempBlob);
            TempBlob.CreateOutStream(OutS);
            Port.SetDestination(OutS);
            Port.Export();
            Res += '[' + Input.Short(TempBlob) + ']';
        end;
        Observer.Observe('cells', Res);
        Observer.Expect('cells', 'P0[D=H01:10/5,20/7,][D=H01:10/5,20/7,]P1[D=H01:10/5,20/7,][D=H01:10/5,20/7,]P2[D=H01:e,][D=H01:e,]P3[D=H01:10/5,20/7,][D=H01:10/5,20/7,]P4[D=H01:e,][D=H01:e,]P5[D=H01:20/7,][D=H01:20/7,]');
        Observer.Verify();
    end;

    [Test]
    procedure ViewTwo_StaticLine()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
        TempBlob: Codeunit "Temp Blob";
        Port: XmlPort "XP RT Link ViewTwo";
        OutS: OutStream;
        Res: Text;
        P: Integer;
    begin
        Seed.Seed();
        for P := 0 to 5 do begin
            Clear(TempBlob);
            TempBlob.CreateOutStream(OutS);
            Input.PassLine(Line, P);
            Xmlport.Export(Xmlport::"XP RT Link ViewTwo", OutS, Line);
            Res += 'P' + Format(P) + '[' + Input.Short(TempBlob) + ']';
        end;
        Observer.Observe('cells', Res);
        Observer.Expect('cells', 'P0[D=H01:20/7,]P1[D=H01:20/7,]P2[D=H01:e,]P3[D=H01:20/7,]P4[D=H01:e,]P5[D=H01:20/7,]');
        Observer.Verify();
    end;

    [Test]
    procedure ViewTwo_InstLine()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
        TempBlob: Codeunit "Temp Blob";
        Port: XmlPort "XP RT Link ViewTwo";
        OutS: OutStream;
        Res: Text;
        P: Integer;
    begin
        Seed.Seed();
        for P := 0 to 5 do begin
            Clear(TempBlob);
            Clear(Port);
            TempBlob.CreateOutStream(OutS);
            Input.PassLine(Line, P);
            Port.SetDestination(OutS);
            Port.SetTableView(Line);
            Port.Export();
            Res += 'P' + Format(P) + '[' + Input.Short(TempBlob) + ']';
        end;
        Observer.Observe('cells', Res);
        Observer.Expect('cells', 'P0[D=H01:20/7,]P1[D=H01:20/7,]P2[D=H01:e,]P3[D=H01:20/7,]P4[D=H01:e,]P5[D=H01:20/7,]');
        Observer.Verify();
    end;

    [Test]
    procedure ViewTwo_Head()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
        TempBlob: Codeunit "Temp Blob";
        Port: XmlPort "XP RT Link ViewTwo";
        OutS: OutStream;
        Res: Text;
        H: Integer;
    begin
        Seed.Seed();
        for H := 1 to 4 do begin
            Clear(TempBlob);
            TempBlob.CreateOutStream(OutS);
            Input.PassHead(Head, H);
            Xmlport.Export(Xmlport::"XP RT Link ViewTwo", OutS, Head);
            Res += 'S' + Format(H) + '[' + Input.Short(TempBlob) + ']';
            Clear(TempBlob);
            Clear(Port);
            TempBlob.CreateOutStream(OutS);
            Port.SetDestination(OutS);
            Port.SetTableView(Head);
            Port.Export();
            Res += 'I' + Format(H) + '[' + Input.Short(TempBlob) + ']';
        end;
        Clear(TempBlob);
        TempBlob.CreateOutStream(OutS);
        Xmlport.Export(Xmlport::"XP RT Link ViewTwo", OutS);
        Res += 'N[' + Input.Short(TempBlob) + ']';
        Observer.Observe('cells', Res);
        Observer.Expect('cells', 'S1[D=H01:20/7,]I1[D=H01:20/7,]S2[D=H02:e,]I2[D=H02:e,]S3[D=H01:20/7,]I3[D=H01:20/7,]S4[D=H03:10/9,]I4[D=H03:10/9,]N[D=H01:20/7,]');
        Observer.Verify();
    end;

    [Test]
    procedure ViewTwo_InstBoth()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
        TempBlob: Codeunit "Temp Blob";
        Port: XmlPort "XP RT Link ViewTwo";
        OutS: OutStream;
        Res: Text;
        H: Integer;
        P: Integer;
    begin
        Seed.Seed();
        for H := 1 to 4 do
            for P := 1 to 5 do begin
                Clear(TempBlob);
                Clear(Port);
                TempBlob.CreateOutStream(OutS);
                Input.PassHead(Head, H);
                Input.PassLine(Line, P);
                Port.SetDestination(OutS);
                Port.SetTableView(Head);
                Port.SetTableView(Line);
                Port.Export();
                Res += 'H' + Format(H) + 'P' + Format(P) + '[' + Input.Short(TempBlob) + ']';
            end;
        Observer.Observe('cells', Res);
        Observer.Expect('cells', 'H1P1[D=H01:20/7,]H1P2[D=H01:e,]H1P3[D=H01:20/7,]H1P4[D=H01:e,]H1P5[D=H01:20/7,]H2P1[D=H02:e,]H2P2[D=H02:e,]H2P3[D=H02:e,]H2P4[D=H02:e,]H2P5[D=H02:e,]H3P1[D=H01:20/7,]H3P2[D=H01:e,]H3P3[D=H01:20/7,]H3P4[D=H01:e,]H3P5[D=H01:20/7,]H4P1[D=H03:e,]H4P2[D=H03:10/9,]H4P3[D=H03:10/9,]H4P4[D=H03:e,]H4P5[D=H03:10/9,]');
        Observer.Verify();
    end;

    [Test]
    procedure ViewTwo_Twice()
    var
        Head: Record "XP RT Head";
        Line: Record "XP RT Line";
        TempBlob: Codeunit "Temp Blob";
        Port: XmlPort "XP RT Link ViewTwo";
        OutS: OutStream;
        Res: Text;
        P: Integer;
    begin
        Seed.Seed();
        for P := 0 to 5 do begin
            Clear(Port);
            Input.PassLine(Line, P);
            Port.SetTableView(Line);
            Clear(TempBlob);
            TempBlob.CreateOutStream(OutS);
            Port.SetDestination(OutS);
            Port.Export();
            Res += 'P' + Format(P) + '[' + Input.Short(TempBlob) + ']';
            Clear(TempBlob);
            TempBlob.CreateOutStream(OutS);
            Port.SetDestination(OutS);
            Port.Export();
            Res += '[' + Input.Short(TempBlob) + ']';
        end;
        Observer.Observe('cells', Res);
        Observer.Expect('cells', 'P0[D=H01:20/7,][D=H01:20/7,]P1[D=H01:20/7,][D=H01:20/7,]P2[D=H01:e,][D=H01:e,]P3[D=H01:20/7,][D=H01:20/7,]P4[D=H01:e,][D=H01:e,]P5[D=H01:20/7,][D=H01:20/7,]');
        Observer.Verify();
    end;
}
