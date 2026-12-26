// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), System Application codeunit "Temp Blob"; xmlports 51300-51399, test codeunit 50364
// local object: the root and linked line trigger bodies, run forms and head sets of an Xml export are what is under test.
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (standalone extension first, then this file); every literal asserted below is what
//   those tiers produced, identical on all three. The corpus CI matrix checks the three versions again. Al-runner issue 6924, runner pull request 10570
//   (XmlPort export, root with linked lines, trigger bodies run on export).
//   Ports: Format = Xml, FormatEvaluate = Legacy, Direction = Export, no request page; root table element MaxOccurs = Once and MinOccurs = Zero on
//   XP RT Head with the text elements SenderID and DocumentNumber (MinOccurs = Once, MaxOccurs = Once), a linked line table element on XP RT Line
//   (LinkFields = "Head No." = field("No.")) with the text elements Reference and Status; each port exists in UTF-16 (no Encoding, "XP RT U16 ...")
//   and in UTF-8 (Encoding = UTF8, "XP RT Utf8 ..."). Documents are read back in the port's encoding and joined with |.
//   Data: heads H01 .. H40 (H01 lines 10 and 20, H02 no line, H03 line 10, H04 lines 10, 20 and 30, H05 lines 10 and 15 with another head version).
// Facts: the sequence starts at 100 with step 5. NumberSequence.Current reads 100 before and after any export that only reads it, in the root
//   and in the line trigger. NumberSequence.Next in the root trigger returns 100 for H01 and advances the sequence (the caller then draws 105 and
//   the next export writes 110); in the line trigger the two lines get 100 and 105, the caller reads Current 105 afterwards, draws 110, and the
//   next export writes 115 and 120. Identical in UTF-16 and UTF-8.
// BC versions: 27, 28, 29

codeunit 50364 "XP RT Seq"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Seed: Codeunit "XP RT Seed";
        Exp: Codeunit "XP RT Export";

    local procedure TryCurrent(): Text
    var
        Value: BigInteger;
    begin
        if TryGetCurrent(Value) then
            exit(Format(Value));
        exit('ERROR: ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryGetCurrent(var Value: BigInteger)
    begin
        Value := NumberSequence.Current('XP RT Seq');
    end;

    [Test]
    procedure Seq_Utf16_SeqNextRoot()
    // XP RT U16 SeqNextRoot: a sequence starting at 100 step 5; export of H01 (two lines), twice, with Current and Next of the caller in between.
    var
        Head: Record "XP RT Head";
    begin
        if NumberSequence.Exists('XP RT Seq') then
            NumberSequence.Delete('XP RT Seq');
        NumberSequence.Insert('XP RT Seq', 100, 5);
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('current before', TryCurrent());
        Observer.Observe('doc H01', Exp.ExportHead(Xmlport::"XP RT U16 SeqNextRoot", Head, true));
        Observer.Observe('current after', TryCurrent());
        Observer.Observe('next after', Format(NumberSequence.Next('XP RT Seq')));
        Observer.Observe('doc H01 again', Exp.ExportHead(Xmlport::"XP RT U16 SeqNextRoot", Head, true));
        Observer.Observe('current after again', TryCurrent());
        NumberSequence.Delete('XP RT Seq');
        Observer.Expect('current before', '100');
        Observer.Expect('doc H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>100</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('current after', '100');
        Observer.Expect('next after', '105');
        Observer.Expect('doc H01 again', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>110</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('current after again', '110');
        Observer.Verify();
    end;

    [Test]
    procedure Seq_Utf16_SeqCurRoot()
    // XP RT U16 SeqCurRoot: a sequence starting at 100 step 5; export of H01 (two lines), twice, with Current and Next of the caller in between.
    var
        Head: Record "XP RT Head";
    begin
        if NumberSequence.Exists('XP RT Seq') then
            NumberSequence.Delete('XP RT Seq');
        NumberSequence.Insert('XP RT Seq', 100, 5);
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('current before', TryCurrent());
        Observer.Observe('doc H01', Exp.ExportHead(Xmlport::"XP RT U16 SeqCurRoot", Head, true));
        Observer.Observe('current after', TryCurrent());
        Observer.Observe('next after', Format(NumberSequence.Next('XP RT Seq')));
        Observer.Observe('doc H01 again', Exp.ExportHead(Xmlport::"XP RT U16 SeqCurRoot", Head, true));
        Observer.Observe('current after again', TryCurrent());
        NumberSequence.Delete('XP RT Seq');
        Observer.Expect('current before', '100');
        Observer.Expect('doc H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>100</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('current after', '100');
        Observer.Expect('next after', '100');
        Observer.Expect('doc H01 again', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>100</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('current after again', '100');
        Observer.Verify();
    end;

    [Test]
    procedure Seq_Utf16_SeqNextLine()
    // XP RT U16 SeqNextLine: a sequence starting at 100 step 5; export of H01 (two lines), twice, with Current and Next of the caller in between.
    var
        Head: Record "XP RT Head";
    begin
        if NumberSequence.Exists('XP RT Seq') then
            NumberSequence.Delete('XP RT Seq');
        NumberSequence.Insert('XP RT Seq', 100, 5);
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('current before', TryCurrent());
        Observer.Observe('doc H01', Exp.ExportHead(Xmlport::"XP RT U16 SeqNextLine", Head, true));
        Observer.Observe('current after', TryCurrent());
        Observer.Observe('next after', Format(NumberSequence.Next('XP RT Seq')));
        Observer.Observe('doc H01 again', Exp.ExportHead(Xmlport::"XP RT U16 SeqNextLine", Head, true));
        Observer.Observe('current after again', TryCurrent());
        NumberSequence.Delete('XP RT Seq');
        Observer.Expect('current before', '100');
        Observer.Expect('doc H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>100</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>105</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('current after', '105');
        Observer.Expect('next after', '110');
        Observer.Expect('doc H01 again', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>115</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>120</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('current after again', '120');
        Observer.Verify();
    end;

    [Test]
    procedure Seq_Utf16_SeqCurLine()
    // XP RT U16 SeqCurLine: a sequence starting at 100 step 5; export of H01 (two lines), twice, with Current and Next of the caller in between.
    var
        Head: Record "XP RT Head";
    begin
        if NumberSequence.Exists('XP RT Seq') then
            NumberSequence.Delete('XP RT Seq');
        NumberSequence.Insert('XP RT Seq', 100, 5);
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('current before', TryCurrent());
        Observer.Observe('doc H01', Exp.ExportHead(Xmlport::"XP RT U16 SeqCurLine", Head, true));
        Observer.Observe('current after', TryCurrent());
        Observer.Observe('next after', Format(NumberSequence.Next('XP RT Seq')));
        Observer.Observe('doc H01 again', Exp.ExportHead(Xmlport::"XP RT U16 SeqCurLine", Head, true));
        Observer.Observe('current after again', TryCurrent());
        NumberSequence.Delete('XP RT Seq');
        Observer.Expect('current before', '100');
        Observer.Expect('doc H01', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>100</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>100</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('current after', '100');
        Observer.Expect('next after', '100');
        Observer.Expect('doc H01 again', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>100</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>100</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('current after again', '100');
        Observer.Verify();
    end;

    [Test]
    procedure Seq_Utf8_SeqNextRoot()
    // XP RT Utf8 SeqNextRoot: a sequence starting at 100 step 5; export of H01 (two lines), twice, with Current and Next of the caller in between.
    var
        Head: Record "XP RT Head";
    begin
        if NumberSequence.Exists('XP RT Seq') then
            NumberSequence.Delete('XP RT Seq');
        NumberSequence.Insert('XP RT Seq', 100, 5);
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('current before', TryCurrent());
        Observer.Observe('doc H01', Exp.ExportHead(Xmlport::"XP RT Utf8 SeqNextRoot", Head, false));
        Observer.Observe('current after', TryCurrent());
        Observer.Observe('next after', Format(NumberSequence.Next('XP RT Seq')));
        Observer.Observe('doc H01 again', Exp.ExportHead(Xmlport::"XP RT Utf8 SeqNextRoot", Head, false));
        Observer.Observe('current after again', TryCurrent());
        NumberSequence.Delete('XP RT Seq');
        Observer.Expect('current before', '100');
        Observer.Expect('doc H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>100</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('current after', '100');
        Observer.Expect('next after', '105');
        Observer.Expect('doc H01 again', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>110</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('current after again', '110');
        Observer.Verify();
    end;

    [Test]
    procedure Seq_Utf8_SeqCurRoot()
    // XP RT Utf8 SeqCurRoot: a sequence starting at 100 step 5; export of H01 (two lines), twice, with Current and Next of the caller in between.
    var
        Head: Record "XP RT Head";
    begin
        if NumberSequence.Exists('XP RT Seq') then
            NumberSequence.Delete('XP RT Seq');
        NumberSequence.Insert('XP RT Seq', 100, 5);
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('current before', TryCurrent());
        Observer.Observe('doc H01', Exp.ExportHead(Xmlport::"XP RT Utf8 SeqCurRoot", Head, false));
        Observer.Observe('current after', TryCurrent());
        Observer.Observe('next after', Format(NumberSequence.Next('XP RT Seq')));
        Observer.Observe('doc H01 again', Exp.ExportHead(Xmlport::"XP RT Utf8 SeqCurRoot", Head, false));
        Observer.Observe('current after again', TryCurrent());
        NumberSequence.Delete('XP RT Seq');
        Observer.Expect('current before', '100');
        Observer.Expect('doc H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>100</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('current after', '100');
        Observer.Expect('next after', '100');
        Observer.Expect('doc H01 again', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>100</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('current after again', '100');
        Observer.Verify();
    end;

    [Test]
    procedure Seq_Utf8_SeqNextLine()
    // XP RT Utf8 SeqNextLine: a sequence starting at 100 step 5; export of H01 (two lines), twice, with Current and Next of the caller in between.
    var
        Head: Record "XP RT Head";
    begin
        if NumberSequence.Exists('XP RT Seq') then
            NumberSequence.Delete('XP RT Seq');
        NumberSequence.Insert('XP RT Seq', 100, 5);
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('current before', TryCurrent());
        Observer.Observe('doc H01', Exp.ExportHead(Xmlport::"XP RT Utf8 SeqNextLine", Head, false));
        Observer.Observe('current after', TryCurrent());
        Observer.Observe('next after', Format(NumberSequence.Next('XP RT Seq')));
        Observer.Observe('doc H01 again', Exp.ExportHead(Xmlport::"XP RT Utf8 SeqNextLine", Head, false));
        Observer.Observe('current after again', TryCurrent());
        NumberSequence.Delete('XP RT Seq');
        Observer.Expect('current before', '100');
        Observer.Expect('doc H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>100</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>105</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('current after', '105');
        Observer.Expect('next after', '110');
        Observer.Expect('doc H01 again', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>115</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>120</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('current after again', '120');
        Observer.Verify();
    end;

    [Test]
    procedure Seq_Utf8_SeqCurLine()
    // XP RT Utf8 SeqCurLine: a sequence starting at 100 step 5; export of H01 (two lines), twice, with Current and Next of the caller in between.
    var
        Head: Record "XP RT Head";
    begin
        if NumberSequence.Exists('XP RT Seq') then
            NumberSequence.Delete('XP RT Seq');
        NumberSequence.Insert('XP RT Seq', 100, 5);
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('current before', TryCurrent());
        Observer.Observe('doc H01', Exp.ExportHead(Xmlport::"XP RT Utf8 SeqCurLine", Head, false));
        Observer.Observe('current after', TryCurrent());
        Observer.Observe('next after', Format(NumberSequence.Next('XP RT Seq')));
        Observer.Observe('doc H01 again', Exp.ExportHead(Xmlport::"XP RT Utf8 SeqCurLine", Head, false));
        Observer.Observe('current after again', TryCurrent());
        NumberSequence.Delete('XP RT Seq');
        Observer.Expect('current before', '100');
        Observer.Expect('doc H01', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>100</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>100</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('current after', '100');
        Observer.Expect('next after', '100');
        Observer.Expect('doc H01 again', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>100</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>100</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('current after again', '100');
        Observer.Verify();
    end;

}

xmlport 51362 "XP RT U16 SeqNextRoot"
{
    // local object: Utf16, root draws NumberSequence.Next.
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
                DocumentNumber := Format(NumberSequence.Next('XP RT Seq'));
            end;
        }
    }
}

xmlport 51363 "XP RT U16 SeqCurRoot"
{
    // local object: Utf16, root reads NumberSequence.Current.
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
                DocumentNumber := Format(NumberSequence.Current('XP RT Seq'));
            end;
        }
    }
}

xmlport 51364 "XP RT U16 SeqNextLine"
{
    // local object: Utf16, line draws NumberSequence.Next.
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
                    Reference := Format(NumberSequence.Next('XP RT Seq'));
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 51365 "XP RT U16 SeqCurLine"
{
    // local object: Utf16, line reads NumberSequence.Current.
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
                    Reference := Format(NumberSequence.Current('XP RT Seq'));
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 51376 "XP RT Utf8 SeqNextRoot"
{
    // local object: Utf8, root draws NumberSequence.Next.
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
                DocumentNumber := Format(NumberSequence.Next('XP RT Seq'));
            end;
        }
    }
}

xmlport 51377 "XP RT Utf8 SeqCurRoot"
{
    // local object: Utf8, root reads NumberSequence.Current.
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
                DocumentNumber := Format(NumberSequence.Current('XP RT Seq'));
            end;
        }
    }
}

xmlport 51378 "XP RT Utf8 SeqNextLine"
{
    // local object: Utf8, line draws NumberSequence.Next.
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
                    Reference := Format(NumberSequence.Next('XP RT Seq'));
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 51379 "XP RT Utf8 SeqCurLine"
{
    // local object: Utf8, line reads NumberSequence.Current.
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
                    Reference := Format(NumberSequence.Current('XP RT Seq'));
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}
