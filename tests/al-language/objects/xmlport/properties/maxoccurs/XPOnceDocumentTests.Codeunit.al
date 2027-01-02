// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-maxoccurs-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-linktable-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160), ALT Shape 03 (temporary, the export target); own tables 69961-69962, xmlports 69961-69966
// The written XML document of an XmlPort export for MaxOccurs = Once table elements and their neighbors (al-runner issue 12191):
//   a table element as the root, a table element below a table element without LinkTable (MaxOccurs = Once without MinOccurs, and
//   MinOccurs = Zero with MaxOccurs = Unbounded), a skipped first row, and the row a linked MaxOccurs = Once element writes for a
//   parent without linked rows.

// local object: the rows of the table element under test, keys chosen by the test
table 69961 "XP Once Doc Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; ParentId; Integer) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

// local object: the parent rows of the nested table elements
table 69962 "XP Once Doc Par"
{
    DataClassification = SystemMetadata;

    fields { field(1; Id; Integer) { } }

    keys { key(PK; Id) { Clustered = true; } }
}

// local object: the element shape is what the test checks
xmlport 69961 "XP Once Doc Root"
{
    Direction = Export;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        tableelement(C; "XP Once Doc Row")
        {
            MaxOccurs = Once;

            fieldelement(I; C.Id) { }

            trigger OnAfterGetRecord()
            begin
                if C.Id = SkippedId then
                    currXMLport.Skip();
            end;
        }
    }

    var
        SkippedId: Integer;

    procedure SetSkippedRow(Id: Integer)
    begin
        SkippedId := Id;
    end;
}

// local object: the element shape is what the test checks
xmlport 69962 "XP Once Doc Root Zero"
{
    Direction = Export;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        tableelement(C; "XP Once Doc Row")
        {
            MinOccurs = Zero;
            MaxOccurs = Once;

            fieldelement(I; C.Id) { }
        }
    }
}

// local object: the element shape is what the test checks
xmlport 69963 "XP Once Doc Nested"
{
    Direction = Export;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(R)
        {
            tableelement(P; "XP Once Doc Par")
            {
                fieldelement(J; P.Id) { }

                tableelement(C; "XP Once Doc Row")
                {
                    MaxOccurs = Once;

                    fieldelement(I; C.Id) { }

                    trigger OnAfterGetRecord()
                    begin
                        if C.Id = SkippedId then
                            currXMLport.Skip();
                    end;
                }
            }
        }
    }

    var
        SkippedId: Integer;

    procedure SetSkippedRow(Id: Integer)
    begin
        SkippedId := Id;
    end;
}

// local object: the element shape is what the test checks
xmlport 69964 "XP Once Doc Nested Many"
{
    Direction = Export;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(R)
        {
            tableelement(P; "XP Once Doc Par")
            {
                fieldelement(J; P.Id) { }

                tableelement(C; "XP Once Doc Row")
                {
                    MinOccurs = Zero;
                    MaxOccurs = Unbounded;

                    fieldelement(I; C.Id) { }

                    trigger OnAfterGetRecord()
                    begin
                        if C.Id = SkippedId then
                            currXMLport.Skip();
                    end;
                }
            }
        }
    }

    var
        SkippedId: Integer;

    procedure SetSkippedRow(Id: Integer)
    begin
        SkippedId := Id;
    end;
}

// local object: the element shape is what the test checks
xmlport 69965 "XP Once Doc Linked"
{
    Direction = Export;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(R)
        {
            tableelement(P; "XP Once Doc Par")
            {
                fieldelement(J; P.Id) { }

                tableelement(C; "XP Once Doc Row")
                {
                    MaxOccurs = Once;
                    LinkTable = P;
                    LinkFields = ParentId = field(Id);

                    fieldelement(I; C.Id) { }
                }
            }
        }
    }
}

// local object: the element shape is what the test checks
xmlport 69966 "XP Once Doc Linked Trigger"
{
    Direction = Export;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(R)
        {
            tableelement(P; "XP Once Doc Par")
            {
                fieldelement(J; P.Id) { }

                tableelement(C; "XP Once Doc Row")
                {
                    MaxOccurs = Once;
                    LinkTable = P;
                    LinkFields = ParentId = field(Id);

                    fieldelement(I; C.Id) { }

                    trigger OnAfterGetRecord()
                    begin
                        if C.Id = SkippedId then
                            currXMLport.Skip();
                    end;
                }
            }
        }
    }

    var
        SkippedId: Integer;

    procedure SetSkippedRow(Id: Integer)
    begin
        SkippedId := Id;
    end;
}

// local object: the element shape is what the test checks
xmlport 69967 "XP Once Doc Text"
{
    Direction = Export;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(R)
        {
            tableelement(C; "XP Once Doc Row")
            {
                MaxOccurs = Once;

                fieldelement(I; C.Id) { }

                trigger OnAfterGetRecord()
                begin
                    if C.Id = SkippedId then
                        currXMLport.Skip();
                end;
            }
        }
    }

    var
        SkippedId: Integer;

    procedure SetSkippedRow(Id: Integer)
    begin
        SkippedId := Id;
    end;
}

codeunit 69964 "XP Once Doc Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Xmlport_MaxOccursOnce_RootTableElement_WritesOnlyTheFirstRow()
    // CLAIM: a MaxOccurs = Once table element that is the root writes the first of three rows and no other.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(0, 3);
        Observer.Observe('export', Export(69961, 0));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<C>|  <I>10</I>|</C>|');
        Observer.Verify();
    end;

    [Test]
    procedure Xmlport_MaxOccursOnce_RootTableElementNoRows_WritesOneBlankElement()
    // CLAIM: without a row, a root MaxOccurs = Once table element without MinOccurs writes one element with the blank record.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Observer.Observe('export', Export(69961, 0));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<C>|  <I>0</I>|</C>|');
        Observer.Verify();
    end;

    [Test]
    procedure Xmlport_MaxOccursOnce_RootTableElementFirstRowSkipped_WritesNoElement()
    // CLAIM: Skip() for the first of two rows leaves the document without an element: the second row is not written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(0, 2);
        Observer.Observe('skipped', Export(69961, 10));
        Observer.Expect('skipped', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|');
        Observer.Observe('kept', Export(69961, 0));
        Observer.Expect('kept', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<C>|  <I>10</I>|</C>|');
        Observer.Verify();
    end;

    [Test]
    procedure Xmlport_MinOccursZeroMaxOccursOnce_RootTableElementNoRows_WritesNoElement()
    // CLAIM: with MinOccurs = Zero a root MaxOccurs = Once table element writes nothing without a row, and the first row otherwise.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();

        Observer.Observe('norow', Export(69962, 0));
        Observer.Expect('norow', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|');
        Seed(0, 2);
        Observer.Observe('tworows', Export(69962, 0));
        Observer.Expect('tworows', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<C>|  <I>10</I>|</C>|');
        Observer.Verify();
    end;

    [Test]
    procedure Xmlport_MaxOccursOnce_TableElementBelowTextElementFirstRowSkipped_WritesEmptyRoot()
    // CLAIM: Skip() for the first of two rows of a MaxOccurs = Once table element below a text element leaves the parent element empty: the second row is not written.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(0, 2);
        Observer.Observe('skipped', Export(69967, 10));
        Observer.Expect('skipped', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<R />|');
        Observer.Observe('kept', Export(69967, 0));
        Observer.Expect('kept', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<R>|  <C>|    <I>10</I>|  </C>|</R>|');
        Observer.Verify();
    end;

    [Test]
    procedure Xmlport_MaxOccursOnce_NestedWithoutLinkTable_EveryParentRowWritesTheFirstRow()
    // CLAIM: a MaxOccurs = Once table element without MinOccurs and without LinkTable, below a table element, writes the first row for each of two parent rows.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(0, 3);
        Seed(1, 0);
        Seed(2, 0);
        Observer.Observe('export', Export(69963, 0));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<R>|  <P>|    <J>1</J>|    <C>|      <I>10</I>|    </C>|  </P>|  <P>|    <J>2</J>|    <C>|      <I>10</I>|    </C>|  </P>|</R>|');
        Observer.Verify();
    end;

    [Test]
    procedure Xmlport_MaxOccursOnce_NestedWithoutLinkTableNoRows_EveryParentRowWritesABlankElement()
    // CLAIM: without a row, that element writes one element with the blank record for each parent row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(0, 0);
        Seed(1, 0);
        Seed(2, 0);
        Observer.Observe('export', Export(69963, 0));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<R>|  <P>|    <J>1</J>|    <C>|      <I>0</I>|    </C>|  </P>|  <P>|    <J>2</J>|    <C>|      <I>0</I>|    </C>|  </P>|</R>|');
        Observer.Verify();
    end;

    [Test]
    procedure Xmlport_MaxOccursOnce_NestedWithoutLinkTableFirstRowSkipped_WritesNoElement()
    // CLAIM: Skip() for the first of two rows leaves both parent elements without a child element.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(0, 2);
        Seed(1, 0);
        Seed(2, 0);
        Observer.Observe('skipped', Export(69963, 10));
        Observer.Expect('skipped', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<R>|  <P>|    <J>1</J>|  </P>|  <P>|    <J>2</J>|  </P>|</R>|');
        Observer.Verify();
    end;

    [Test]
    procedure Xmlport_MinOccursZeroMaxOccursUnbounded_NestedWithoutLinkTable_EveryParentRowWritesEveryRow()
    // CLAIM: a table element without LinkTable below a table element, MinOccurs = Zero and MaxOccurs = Unbounded, writes all rows for both parent rows.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(0, 2);
        Seed(1, 0);
        Seed(2, 0);
        Observer.Observe('export', Export(69964, 0));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<R>|  <P>|    <J>1</J>|    <C>|      <I>10</I>|    </C>|    <C>|      <I>20</I>|    </C>|  </P>|  <P>|    <J>2</J>|    <C>|      <I>10</I>|    </C>|    <C>|      <I>20</I>|    </C>|  </P>|</R>|');
        Observer.Verify();
    end;

    [Test]
    procedure Xmlport_MinOccursZeroMaxOccursUnbounded_NestedWithoutLinkTableNoRows_WritesNoElement()
    // CLAIM: without a row, that element writes nothing below the parent elements.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(0, 0);
        Seed(1, 0);
        Seed(2, 0);
        Observer.Observe('export', Export(69964, 0));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<R>|  <P>|    <J>1</J>|  </P>|  <P>|    <J>2</J>|  </P>|</R>|');
        Observer.Verify();
    end;

    [Test]
    procedure Xmlport_MaxOccursOnce_LinkedParentWithoutRowsAfterThreeRows_WritesTheSecondRow()
    // CLAIM: a linked MaxOccurs = Once element writes, for a parent row without linked rows, the record it holds: after a parent with three rows that is the second row, not the written first one.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(1, 3);
        Seed(2, 0);
        Observer.Observe('export', Export(69965, 0));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<R>|  <P>|    <J>1</J>|    <C>|      <I>110</I>|    </C>|  </P>|  <P>|    <J>2</J>|    <C>|      <I>120</I>|    </C>|  </P>|</R>|');
        Observer.Verify();
    end;

    [Test]
    procedure Xmlport_MaxOccursOnce_LinkedParentWithoutRowsAfterOneRow_WritesThatRow()
    // CLAIM: after a parent with one linked row, a parent row without linked rows writes that row again.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(1, 1);
        Seed(2, 0);
        Observer.Observe('export', Export(69965, 0));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<R>|  <P>|    <J>1</J>|    <C>|      <I>110</I>|    </C>|  </P>|  <P>|    <J>2</J>|    <C>|      <I>110</I>|    </C>|  </P>|</R>|');
        Observer.Verify();
    end;

    [Test]
    procedure Xmlport_MaxOccursOnce_LinkedWithTriggerParentWithoutRows_WritesTheSecondRow()
    // CLAIM: with an OnAfterGetRecord that changes nothing, a parent row without linked rows after a parent with two rows writes the second row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Seed(1, 2);
        Seed(2, 0);
        Observer.Observe('export', Export(69966, 0));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<R>|  <P>|    <J>1</J>|    <C>|      <I>110</I>|    </C>|  </P>|  <P>|    <J>2</J>|    <C>|      <I>120</I>|    </C>|  </P>|</R>|');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Row: Record "XP Once Doc Row";
        Par: Record "XP Once Doc Par";
    begin
        Row.DeleteAll();
        Par.DeleteAll();
    end;

    // ParentId 0: rows 10, 20, 30 without a parent row. Else: a parent row and its rows ParentId * 100 + 10, 20, 30.
    local procedure Seed(ParentId: Integer; Count: Integer)
    var
        Row: Record "XP Once Doc Row";
        Par: Record "XP Once Doc Par";
        i: Integer;
    begin
        if ParentId <> 0 then begin
            Par.Id := ParentId;
            Par.Insert();
        end;
        for i := 1 to Count do begin
            if Row.Get(i * 10 + ParentId * 100) then
                Row.Delete();
            Row.Id := ParentId * 100 + i * 10;
            Row.ParentId := ParentId;
            Row.Insert();
        end;
    end;

    // Exports the port of that number and returns the document, its lines joined by |.
    local procedure Export(PortNo: Integer; SkippedId: Integer): Text
    var
        Buffer: Record "ALT Shape 03" temporary;
        RootOnce: XmlPort "XP Once Doc Root";
        NestedOnce: XmlPort "XP Once Doc Nested";
        TextOnce: XmlPort "XP Once Doc Text";
        OutS: OutStream;
        InS: InStream;
        Line: Text;
        Document: Text;
    begin
        Buffer.Id := 1;
        Buffer.Insert();
        Buffer.Data.CreateOutStream(OutS, TextEncoding::UTF8);
        case PortNo of
            Xmlport::"XP Once Doc Root":
                begin
                    RootOnce.SetSkippedRow(SkippedId);
                    RootOnce.SetDestination(OutS);
                    RootOnce.Export();
                end;
            Xmlport::"XP Once Doc Nested":
                begin
                    NestedOnce.SetSkippedRow(SkippedId);
                    NestedOnce.SetDestination(OutS);
                    NestedOnce.Export();
                end;
            Xmlport::"XP Once Doc Text":
                begin
                    TextOnce.SetSkippedRow(SkippedId);
                    TextOnce.SetDestination(OutS);
                    TextOnce.Export();
                end;
            Xmlport::"XP Once Doc Root Zero", Xmlport::"XP Once Doc Nested Many", Xmlport::"XP Once Doc Linked", Xmlport::"XP Once Doc Linked Trigger":
                Xmlport.Export(PortNo, OutS);
            else
                Error('no such port %1', PortNo);
        end;
        Buffer.Modify();
        Buffer.CalcFields(Data);
        Buffer.Data.CreateInStream(InS, TextEncoding::UTF8);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            Document += Line + '|';
        end;
        exit(Document);
    end;
}
