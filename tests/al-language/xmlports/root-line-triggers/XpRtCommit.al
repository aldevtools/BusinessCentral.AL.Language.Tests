// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), System Application codeunit "Temp Blob"; xmlports 51300-51399, test codeunit 50365
// local object: the root and linked line trigger bodies, run forms and head sets of an Xml export are what is under test.
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers (standalone extension first, then this file); every literal asserted below is what
//   those tiers produced, identical on all three. The corpus CI matrix checks the three versions again. Al-runner issue 6924, runner pull request 10570
//   (XmlPort export, root with linked lines, trigger bodies run on export).
//   Ports: Format = Xml, FormatEvaluate = Legacy, Direction = Export, no request page; root table element MaxOccurs = Once and MinOccurs = Zero on
//   XP RT Head with the text elements SenderID and DocumentNumber (MinOccurs = Once, MaxOccurs = Once), a linked line table element on XP RT Line
//   (LinkFields = "Head No." = field("No.")) with the text elements Reference and Status; each port exists in UTF-16 (no Encoding, "XP RT U16 ...")
//   and in UTF-8 (Encoding = UTF8, "XP RT Utf8 ..."). Documents are read back in the port's encoding and joined with |.
//   Data: heads H01 .. H40 (H01 lines 10 and 20, H02 no line, H03 line 10, H04 lines 10, 20 and 30, H05 lines 10 and 15 with another head version).
// Facts: Commit() in the root or the line trigger is accepted: the document is the same as without it, the export returns true, and a Mark row the
//   caller inserted before the export is durable afterwards (it survives a rolled back asserterror), as are the seeded heads. Without a pending
//   insert there is nothing to find afterwards. Identical in UTF-16 and UTF-8.
// BC versions: 27, 28, 29

codeunit 50365 "XP RT Commit"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";
        Seed: Codeunit "XP RT Seed";
        Exp: Codeunit "XP RT Export";

    local procedure HeadCount(): Integer
    var
        Head: Record "XP RT Head";
    begin
        exit(Head.Count());
    end;

    [Test]
    procedure Commit_Utf16_CommitRoot()
    // XP RT U16 CommitRoot: H01 exported with and without a Mark row the caller has inserted and not committed; a rolled back asserterror shows whether the trigger committed (the seed rows too).
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
    begin
        Mark.DeleteAll();
        Commit();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('pending insert doc', Exp.ExportHead(Xmlport::"XP RT U16 CommitRoot", Head, true));
        Observer.Observe('pending insert marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('pending insert marks after rollback', Format(Mark.Count()));
        Observer.Observe('pending insert heads after rollback', Format(HeadCount()));
        Mark.DeleteAll();
        Commit();
        Mark.DeleteAll();
        Commit();
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('no pending insert doc', Exp.ExportHead(Xmlport::"XP RT U16 CommitRoot", Head, true));
        Observer.Observe('no pending insert marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('no pending insert marks after rollback', Format(Mark.Count()));
        Observer.Observe('no pending insert heads after rollback', Format(HeadCount()));
        Mark.DeleteAll();
        Commit();
        Observer.Expect('pending insert doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('pending insert marks', '1');
        Observer.Expect('pending insert marks after rollback', '1');
        Observer.Expect('pending insert heads after rollback', '40');
        Observer.Expect('no pending insert doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('no pending insert marks', '0');
        Observer.Expect('no pending insert marks after rollback', '0');
        Observer.Expect('no pending insert heads after rollback', '40');
        Observer.Verify();
    end;

    [Test]
    procedure Commit_Utf16_CommitLine()
    // XP RT U16 CommitLine: H01 exported with and without a Mark row the caller has inserted and not committed; a rolled back asserterror shows whether the trigger committed (the seed rows too).
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
    begin
        Mark.DeleteAll();
        Commit();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('pending insert doc', Exp.ExportHead(Xmlport::"XP RT U16 CommitLine", Head, true));
        Observer.Observe('pending insert marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('pending insert marks after rollback', Format(Mark.Count()));
        Observer.Observe('pending insert heads after rollback', Format(HeadCount()));
        Mark.DeleteAll();
        Commit();
        Mark.DeleteAll();
        Commit();
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('no pending insert doc', Exp.ExportHead(Xmlport::"XP RT U16 CommitLine", Head, true));
        Observer.Observe('no pending insert marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('no pending insert marks after rollback', Format(Mark.Count()));
        Observer.Observe('no pending insert heads after rollback', Format(HeadCount()));
        Mark.DeleteAll();
        Commit();
        Observer.Expect('pending insert doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('pending insert marks', '1');
        Observer.Expect('pending insert marks after rollback', '1');
        Observer.Expect('pending insert heads after rollback', '40');
        Observer.Expect('no pending insert doc', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('no pending insert marks', '0');
        Observer.Expect('no pending insert marks after rollback', '0');
        Observer.Expect('no pending insert heads after rollback', '40');
        Observer.Verify();
    end;

    [Test]
    procedure Commit_Utf8_CommitRoot()
    // XP RT Utf8 CommitRoot: H01 exported with and without a Mark row the caller has inserted and not committed; a rolled back asserterror shows whether the trigger committed (the seed rows too).
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
    begin
        Mark.DeleteAll();
        Commit();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('pending insert doc', Exp.ExportHead(Xmlport::"XP RT Utf8 CommitRoot", Head, false));
        Observer.Observe('pending insert marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('pending insert marks after rollback', Format(Mark.Count()));
        Observer.Observe('pending insert heads after rollback', Format(HeadCount()));
        Mark.DeleteAll();
        Commit();
        Mark.DeleteAll();
        Commit();
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('no pending insert doc', Exp.ExportHead(Xmlport::"XP RT Utf8 CommitRoot", Head, false));
        Observer.Observe('no pending insert marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('no pending insert marks after rollback', Format(Mark.Count()));
        Observer.Observe('no pending insert heads after rollback', Format(HeadCount()));
        Mark.DeleteAll();
        Commit();
        Observer.Expect('pending insert doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('pending insert marks', '1');
        Observer.Expect('pending insert marks after rollback', '1');
        Observer.Expect('pending insert heads after rollback', '40');
        Observer.Expect('no pending insert doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10/5</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20/7</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('no pending insert marks', '0');
        Observer.Expect('no pending insert marks after rollback', '0');
        Observer.Expect('no pending insert heads after rollback', '40');
        Observer.Verify();
    end;

    [Test]
    procedure Commit_Utf8_CommitLine()
    // XP RT Utf8 CommitLine: H01 exported with and without a Mark row the caller has inserted and not committed; a rolled back asserterror shows whether the trigger committed (the seed rows too).
    var
        Head: Record "XP RT Head";
        Mark: Record "XP RT Mark";
    begin
        Mark.DeleteAll();
        Commit();
        Seed.Seed();
        Mark.Entry := 1;
        Mark.Insert();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('pending insert doc', Exp.ExportHead(Xmlport::"XP RT Utf8 CommitLine", Head, false));
        Observer.Observe('pending insert marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('pending insert marks after rollback', Format(Mark.Count()));
        Observer.Observe('pending insert heads after rollback', Format(HeadCount()));
        Mark.DeleteAll();
        Commit();
        Mark.DeleteAll();
        Commit();
        Seed.Seed();
        Head.Get(Seed.HeadNo(1));
        Head.SetRecFilter();
        Observer.Observe('no pending insert doc', Exp.ExportHead(Xmlport::"XP RT Utf8 CommitLine", Head, false));
        Observer.Observe('no pending insert marks', Format(Mark.Count()));
        asserterror Error('rollback');
        Observer.Observe('no pending insert marks after rollback', Format(Mark.Count()));
        Observer.Observe('no pending insert heads after rollback', Format(HeadCount()));
        Mark.DeleteAll();
        Commit();
        Observer.Expect('pending insert doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('pending insert marks', '1');
        Observer.Expect('pending insert marks after rollback', '1');
        Observer.Expect('pending insert heads after rollback', '40');
        Observer.Expect('no pending insert doc', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<Document>|  <SenderID />|  <DocumentNumber>H01</DocumentNumber>|  <Line>|    <Reference>10</Reference>|    <Status />|  </Line>|  <Line>|    <Reference>20</Reference>|    <Status />|  </Line>|</Document>');
        Observer.Expect('no pending insert marks', '0');
        Observer.Expect('no pending insert marks after rollback', '0');
        Observer.Expect('no pending insert heads after rollback', '40');
        Observer.Verify();
    end;

}

xmlport 51366 "XP RT U16 CommitRoot"
{
    // local object: Utf16, root calls Commit() after its assignment.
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
                Commit();
            end;
        }
    }
}

xmlport 51367 "XP RT U16 CommitLine"
{
    // local object: Utf16, line calls Commit() after its assignment.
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
                    Reference := Format(Line."Line No.");
                    Commit();
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}

xmlport 51380 "XP RT Utf8 CommitRoot"
{
    // local object: Utf8, root calls Commit() after its assignment.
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
                Commit();
            end;
        }
    }
}

xmlport 51381 "XP RT Utf8 CommitLine"
{
    // local object: Utf8, line calls Commit() after its assignment.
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
                    Reference := Format(Line."Line No.");
                    Commit();
                end;
            }

            trigger OnAfterGetRecord()
            begin
                DocumentNumber := Document."No.";
            end;
        }
    }
}
