// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-new-method
// Scope: in-scope (Cloud). TestPage.New and TestPart.New on a page that denies inserts, the page caption.
// Fixtures used: Probe Observer (69160); own tables 81811 and 81812, pages 81813 to 81823, 81826 and 81827, page extension 81824, codeunit 81825
// local object: the pages under test (their page types, captions, caption properties and triggers are what the cells measure),
//   the tables they show and a page extension that sets InsertAllowed.
// Probe (al-runner issue 10821): the error of a TestPage.New() that the page denies (InsertAllowed = false) names the page by
//   its caption. Corpus PR 2236 (datatypes/testpage/openedit/NewDeniedCaption.al) measured a Card, a Document and a List, the row (first, after
//   Next(), none), the Caption property, the table's DataCaptionFields and OpenView. This file measures the rest of the area,
//   one fact at a time from a Card on R1 of a table that holds R2 and R1:
//   - the page type: a Worksheet, a ListPlus, a CardPart and a ListPart of a Card, a ListPart of a Document (TestPart.New);
//   - the source table: a temporary one (SourceTableTemporary, R2 and R1 inserted in OnOpenPage);
//   - where the caption comes from: a DataCaptionExpression, CurrPage.Caption set in OnOpenPage, CaptionML, and a List with the
//     page's DataCaptionFields and a filter on that field;
//   - where InsertAllowed = false comes from: a page extension;
//   - the route: Trap with Page.Run on R2, a ModalPageHandler of Page.RunModal on R2;
//   - a control: the Card on an empty table.
//   Each test reads Caption() and the key before and after New(); every call that may raise goes through a TryFunction.
// Fact: the error of a New() the page denies names the page by the caption Caption() reads at that moment, on every page type,
//   caption source, source table and route here; on a CardPart or ListPart the caption TestPart.Caption() reads is the part
//   page's name.
// Result: (BC 27.5, 28.5 and 29.0 the same, every cell) "New method failed because Insert is not allowed. Page = <caption>,
//   Id = <id>." (DB:ClientInsertDenied); the page stays on its row and Caption() reads the same after New():
//   - Card on R1: "LT NDA Plain Card - R1"; on the empty table: "LT NDA Plain Card".
//   - Worksheet: "LT NDA Worksheet"; ListPlus on R1: "LT NDA ListPlus - R1".
//   - CardPart of a Card on R1 (the host's caption "LT NDA Host - R1"): "LT NDA Info Part"; ListPart of a Card or of a
//     Document: "LT NDA Lines Part".
//   - DataCaptionExpression 'X ' + Name: "LT NDA Dce Card - X First"; CurrPage.Caption: "LT NDA Set Other - R1"; CaptionML:
//     "LT NDA Ml Other - R1"; the page's DataCaptionFields of a List filtered to R2: "LT NDA Dcf List - R2".
//   - InsertAllowed = false from a page extension: "LT NDA Ext Card - R1"; a temporary source table: "LT NDA Temp Card - R1".
//   - Trap of Page.Run on R2 and a ModalPageHandler of Page.RunModal on R2: "LT NDA Plain Card - R2".
//   Not measured: a row changed or new before New(), OpenNew and RunPageMode = Create, a part below a part or of a host opened
//   with OpenView, a Page variable's run, a PageHandler, lookup mode, other page types, a DataCaptionExpression on a List, a
//   page extension that sets another property, and New() denied by anything but InsertAllowed = false.
// BC versions: 27-29

table 81811 "LT NDA Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 81812 "LT NDA Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Doc No."; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; Description; Text[30]) { }
    }

    keys
    {
        key(PK; "Doc No.", "Line No.") { Clustered = true; }
    }
}

page 81813 "LT NDA Worksheet"
{
    PageType = Worksheet;
    SourceTable = "LT NDA Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81814 "LT NDA ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT NDA Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81815 "LT NDA Host"
{
    PageType = Card;
    SourceTable = "LT NDA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
            part(Info; "LT NDA Info Part")
            {
                SubPageLink = "No." = field("No.");
            }
            part(Lines; "LT NDA Lines Part")
            {
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }
}

page 81816 "LT NDA Info Part"
{
    PageType = CardPart;
    SourceTable = "LT NDA Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            field(Name; Rec.Name) { }
        }
    }
}

page 81817 "LT NDA Lines Part"
{
    PageType = ListPart;
    SourceTable = "LT NDA Line";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Line No."; Rec."Line No.") { }
                field(Description; Rec.Description) { }
            }
        }
    }
}

page 81818 "LT NDA Dce Card"
{
    PageType = Card;
    SourceTable = "LT NDA Row";
    InsertAllowed = false;
    DataCaptionExpression = 'X ' + Rec.Name;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81819 "LT NDA Set Card"
{
    PageType = Card;
    SourceTable = "LT NDA Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Caption := 'LT NDA Set Other';
    end;
}

page 81820 "LT NDA Ext Card"
{
    PageType = Card;
    SourceTable = "LT NDA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81821 "LT NDA Ml Card"
{
    PageType = Card;
    SourceTable = "LT NDA Row";
    InsertAllowed = false;
    CaptionML = ENU = 'LT NDA Ml Other';
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81822 "LT NDA Dcf List"
{
    PageType = List;
    SourceTable = "LT NDA Row";
    InsertAllowed = false;
    DataCaptionFields = "No.";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81823 "LT NDA Plain Card"
{
    PageType = Card;
    SourceTable = "LT NDA Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81826 "LT NDA Doc Host"
{
    PageType = Document;
    SourceTable = "LT NDA Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
            part(Lines; "LT NDA Lines Part")
            {
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }
}

page 81827 "LT NDA Temp Card"
{
    PageType = Card;
    SourceTable = "LT NDA Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec."No." := 'R2';
        Rec.Name := 'Second';
        Rec.Insert();
        Rec."No." := 'R1';
        Rec.Name := 'First';
        Rec.Insert();
        Rec.FindFirst();
    end;
}

pageextension 81824 "LT NDA Ext Card Ext" extends "LT NDA Ext Card"
{
    InsertAllowed = false;
}

codeunit 81825 "LT NDA Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    // The base cell: a Card on R1 (the shape of corpus PR 2236, OpenEdit_Card_TwoRows_New), for the cells below to differ from.
    // CLAIM: the error of TestPage.New on a denied Card on R1 names the page by its caption "LT NDA Plain Card - R1"; the page stays on R1.
    [Test]
    procedure OpenEdit_PlainCard_TwoRows_New()
    var
        P: TestPage "LT NDA Plain Card";
        Result: Text;
    begin
        Initialize();
        Note('open', TryPlain(P, 'open', Result), Result);
        Note('Caption', TryPlain(P, 'Caption', Result), Result);
        Note('No', TryPlain(P, 'No', Result), Result);
        Note('new', TryPlain(P, 'new', Result), Result);
        Note('CaptionAfterNew', TryPlain(P, 'Caption', Result), Result);
        Note('NoAfterNew', TryPlain(P, 'No', Result), Result);
        Note('close', TryPlain(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('Caption', 'LT NDA Plain Card - R1');
        Observer.Expect('No', 'R1');
        Observer.Expect('new|text', 'New method failed because Insert is not allowed. Page = LT NDA Plain Card - R1, Id = 81823.');
        Observer.Expect('new|code', 'DB:ClientInsertDenied');
        Observer.Expect('CaptionAfterNew', 'LT NDA Plain Card - R1');
        Observer.Expect('NoAfterNew', 'R1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A Worksheet.
    // CLAIM: the error of TestPage.New on a denied Worksheet names the page by its caption, the page name "LT NDA Worksheet".
    [Test]
    procedure OpenEdit_Worksheet_TwoRows_New()
    var
        P: TestPage "LT NDA Worksheet";
        Result: Text;
    begin
        Initialize();
        Note('open', TryWorksheet(P, 'open', Result), Result);
        Note('Caption', TryWorksheet(P, 'Caption', Result), Result);
        Note('No', TryWorksheet(P, 'No', Result), Result);
        Note('new', TryWorksheet(P, 'new', Result), Result);
        Note('CaptionAfterNew', TryWorksheet(P, 'Caption', Result), Result);
        Note('NoAfterNew', TryWorksheet(P, 'No', Result), Result);
        Note('close', TryWorksheet(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('Caption', 'LT NDA Worksheet');
        Observer.Expect('No', 'R1');
        Observer.Expect('new|text', 'New method failed because Insert is not allowed. Page = LT NDA Worksheet, Id = 81813.');
        Observer.Expect('new|code', 'DB:ClientInsertDenied');
        Observer.Expect('CaptionAfterNew', 'LT NDA Worksheet');
        Observer.Expect('NoAfterNew', 'R1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A ListPlus.
    // CLAIM: the error of TestPage.New on a denied ListPlus on R1 names the page by its caption "LT NDA ListPlus - R1".
    [Test]
    procedure OpenEdit_ListPlus_TwoRows_New()
    var
        P: TestPage "LT NDA ListPlus";
        Result: Text;
    begin
        Initialize();
        Note('open', TryListPlus(P, 'open', Result), Result);
        Note('Caption', TryListPlus(P, 'Caption', Result), Result);
        Note('No', TryListPlus(P, 'No', Result), Result);
        Note('new', TryListPlus(P, 'new', Result), Result);
        Note('CaptionAfterNew', TryListPlus(P, 'Caption', Result), Result);
        Note('NoAfterNew', TryListPlus(P, 'No', Result), Result);
        Note('close', TryListPlus(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('Caption', 'LT NDA ListPlus - R1');
        Observer.Expect('No', 'R1');
        Observer.Expect('new|text', 'New method failed because Insert is not allowed. Page = LT NDA ListPlus - R1, Id = 81814.');
        Observer.Expect('new|code', 'DB:ClientInsertDenied');
        Observer.Expect('CaptionAfterNew', 'LT NDA ListPlus - R1');
        Observer.Expect('NoAfterNew', 'R1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A CardPart that denies inserts, on a Card that allows them, on R1: TestPart.New.
    // CLAIM: the error of TestPart.New on a denied CardPart names the part by its caption, the part page's name "LT NDA Info Part".
    [Test]
    procedure OpenEdit_Host_CardPart_New()
    var
        P: TestPage "LT NDA Host";
        Result: Text;
    begin
        Initialize();
        Note('open', TryHost(P, 'open', Result), Result);
        Note('Caption', TryHost(P, 'Caption', Result), Result);
        Note('PartCaption', TryHost(P, 'InfoCaption', Result), Result);
        Note('PartNo', TryHost(P, 'InfoNo', Result), Result);
        Note('new', TryHost(P, 'InfoNew', Result), Result);
        Note('PartCaptionAfterNew', TryHost(P, 'InfoCaption', Result), Result);
        Note('PartNoAfterNew', TryHost(P, 'InfoNo', Result), Result);
        Note('NoAfterNew', TryHost(P, 'No', Result), Result);
        Note('close', TryHost(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('Caption', 'LT NDA Host - R1');
        Observer.Expect('PartCaption', 'LT NDA Info Part');
        Observer.Expect('PartNo', 'R1');
        Observer.Expect('new|text', 'New method failed because Insert is not allowed. Page = LT NDA Info Part, Id = 81816.');
        Observer.Expect('new|code', 'DB:ClientInsertDenied');
        Observer.Expect('PartCaptionAfterNew', 'LT NDA Info Part');
        Observer.Expect('PartNoAfterNew', 'R1');
        Observer.Expect('NoAfterNew', 'R1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A ListPart that denies inserts, on a Card that allows them, on R1 (lines 10000 and 20000): TestPart.New.
    // CLAIM: the error of TestPart.New on a denied ListPart of a Card names the part by its caption, the part page's name "LT NDA Lines Part".
    [Test]
    procedure OpenEdit_Host_ListPart_New()
    var
        P: TestPage "LT NDA Host";
        Result: Text;
    begin
        Initialize();
        Note('open', TryHost(P, 'open', Result), Result);
        Note('Caption', TryHost(P, 'Caption', Result), Result);
        Note('PartCaption', TryHost(P, 'LinesCaption', Result), Result);
        Note('PartLineNo', TryHost(P, 'LinesLineNo', Result), Result);
        Note('new', TryHost(P, 'LinesNew', Result), Result);
        Note('PartCaptionAfterNew', TryHost(P, 'LinesCaption', Result), Result);
        Note('PartLineNoAfterNew', TryHost(P, 'LinesLineNo', Result), Result);
        Note('NoAfterNew', TryHost(P, 'No', Result), Result);
        Note('close', TryHost(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('Caption', 'LT NDA Host - R1');
        Observer.Expect('PartCaption', 'LT NDA Lines Part');
        Observer.Expect('PartLineNo', '10000');
        Observer.Expect('new|text', 'New method failed because Insert is not allowed. Page = LT NDA Lines Part, Id = 81817.');
        Observer.Expect('new|code', 'DB:ClientInsertDenied');
        Observer.Expect('PartCaptionAfterNew', 'LT NDA Lines Part');
        Observer.Expect('PartLineNoAfterNew', '10000');
        Observer.Expect('NoAfterNew', 'R1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A Card with DataCaptionExpression = 'X ' + Rec.Name.
    // CLAIM: the error of TestPage.New on a denied Card with a DataCaptionExpression names the page by its caption "LT NDA Dce Card - X First".
    [Test]
    procedure OpenEdit_DceCard_TwoRows_New()
    var
        P: TestPage "LT NDA Dce Card";
        Result: Text;
    begin
        Initialize();
        Note('open', TryDce(P, 'open', Result), Result);
        Note('Caption', TryDce(P, 'Caption', Result), Result);
        Note('No', TryDce(P, 'No', Result), Result);
        Note('new', TryDce(P, 'new', Result), Result);
        Note('CaptionAfterNew', TryDce(P, 'Caption', Result), Result);
        Note('NoAfterNew', TryDce(P, 'No', Result), Result);
        Note('close', TryDce(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('Caption', 'LT NDA Dce Card - X First');
        Observer.Expect('No', 'R1');
        Observer.Expect('new|text', 'New method failed because Insert is not allowed. Page = LT NDA Dce Card - X First, Id = 81818.');
        Observer.Expect('new|code', 'DB:ClientInsertDenied');
        Observer.Expect('CaptionAfterNew', 'LT NDA Dce Card - X First');
        Observer.Expect('NoAfterNew', 'R1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A Card whose OnOpenPage sets CurrPage.Caption.
    // CLAIM: the error of TestPage.New names the page by the caption CurrPage.Caption set in OnOpenPage, "LT NDA Set Other - R1".
    [Test]
    procedure OpenEdit_SetCaptionCard_TwoRows_New()
    var
        P: TestPage "LT NDA Set Card";
        Result: Text;
    begin
        Initialize();
        Note('open', TrySet(P, 'open', Result), Result);
        Note('Caption', TrySet(P, 'Caption', Result), Result);
        Note('No', TrySet(P, 'No', Result), Result);
        Note('new', TrySet(P, 'new', Result), Result);
        Note('CaptionAfterNew', TrySet(P, 'Caption', Result), Result);
        Note('NoAfterNew', TrySet(P, 'No', Result), Result);
        Note('close', TrySet(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('Caption', 'LT NDA Set Other - R1');
        Observer.Expect('No', 'R1');
        Observer.Expect('new|text', 'New method failed because Insert is not allowed. Page = LT NDA Set Other - R1, Id = 81819.');
        Observer.Expect('new|code', 'DB:ClientInsertDenied');
        Observer.Expect('CaptionAfterNew', 'LT NDA Set Other - R1');
        Observer.Expect('NoAfterNew', 'R1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A Card without InsertAllowed whose page extension sets InsertAllowed = false.
    // CLAIM: the error of TestPage.New on a Card a page extension denies names the page by its caption "LT NDA Ext Card - R1".
    [Test]
    procedure OpenEdit_ExtInsertAllowedCard_TwoRows_New()
    var
        P: TestPage "LT NDA Ext Card";
        Result: Text;
    begin
        Initialize();
        Note('open', TryExt(P, 'open', Result), Result);
        Note('Caption', TryExt(P, 'Caption', Result), Result);
        Note('No', TryExt(P, 'No', Result), Result);
        Note('new', TryExt(P, 'new', Result), Result);
        Note('CaptionAfterNew', TryExt(P, 'Caption', Result), Result);
        Note('NoAfterNew', TryExt(P, 'No', Result), Result);
        Note('close', TryExt(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('Caption', 'LT NDA Ext Card - R1');
        Observer.Expect('No', 'R1');
        Observer.Expect('new|text', 'New method failed because Insert is not allowed. Page = LT NDA Ext Card - R1, Id = 81820.');
        Observer.Expect('new|code', 'DB:ClientInsertDenied');
        Observer.Expect('CaptionAfterNew', 'LT NDA Ext Card - R1');
        Observer.Expect('NoAfterNew', 'R1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A Card with CaptionML = ENU = 'LT NDA Ml Other'.
    // CLAIM: the error of TestPage.New on a denied Card with CaptionML names the page by its caption "LT NDA Ml Other - R1".
    [Test]
    procedure OpenEdit_CaptionMlCard_TwoRows_New()
    var
        P: TestPage "LT NDA Ml Card";
        Result: Text;
    begin
        Initialize();
        Note('open', TryMl(P, 'open', Result), Result);
        Note('Caption', TryMl(P, 'Caption', Result), Result);
        Note('No', TryMl(P, 'No', Result), Result);
        Note('new', TryMl(P, 'new', Result), Result);
        Note('CaptionAfterNew', TryMl(P, 'Caption', Result), Result);
        Note('NoAfterNew', TryMl(P, 'No', Result), Result);
        Note('close', TryMl(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('Caption', 'LT NDA Ml Other - R1');
        Observer.Expect('No', 'R1');
        Observer.Expect('new|text', 'New method failed because Insert is not allowed. Page = LT NDA Ml Other - R1, Id = 81821.');
        Observer.Expect('new|code', 'DB:ClientInsertDenied');
        Observer.Expect('CaptionAfterNew', 'LT NDA Ml Other - R1');
        Observer.Expect('NoAfterNew', 'R1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A List with the page's DataCaptionFields = "No.", filtered to R2 by TestPage.Filter.
    // CLAIM: the error of TestPage.New on a denied List filtered on its DataCaptionFields names the page by its caption "LT NDA Dcf List - R2".
    [Test]
    procedure OpenEdit_DcfList_FilterR2_New()
    var
        P: TestPage "LT NDA Dcf List";
        Result: Text;
    begin
        Initialize();
        Note('open', TryDcfList(P, 'open', Result), Result);
        Note('filter', TryDcfList(P, 'filter', Result), Result);
        Note('Caption', TryDcfList(P, 'Caption', Result), Result);
        Note('No', TryDcfList(P, 'No', Result), Result);
        Note('new', TryDcfList(P, 'new', Result), Result);
        Note('CaptionAfterNew', TryDcfList(P, 'Caption', Result), Result);
        Note('NoAfterNew', TryDcfList(P, 'No', Result), Result);
        Note('close', TryDcfList(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('filter', '');
        Observer.Expect('Caption', 'LT NDA Dcf List - R2');
        Observer.Expect('No', 'R2');
        Observer.Expect('new|text', 'New method failed because Insert is not allowed. Page = LT NDA Dcf List - R2, Id = 81822.');
        Observer.Expect('new|code', 'DB:ClientInsertDenied');
        Observer.Expect('CaptionAfterNew', 'LT NDA Dcf List - R2');
        Observer.Expect('NoAfterNew', 'R2');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The Card trapped from Page.Run on R2.
    // CLAIM: the error of TestPage.New on a denied Card trapped from Page.Run on R2 names the page by its caption "LT NDA Plain Card - R2".
    [Test]
    procedure Trap_Card_RunOnR2_New()
    var
        P: TestPage "LT NDA Plain Card";
        Row: Record "LT NDA Row";
        Result: Text;
    begin
        Initialize();
        Row.Get('R2');
        P.Trap();
        Page.Run(Page::"LT NDA Plain Card", Row);
        Note('Caption', TryPlain(P, 'Caption', Result), Result);
        Note('No', TryPlain(P, 'No', Result), Result);
        Note('new', TryPlain(P, 'new', Result), Result);
        Note('CaptionAfterNew', TryPlain(P, 'Caption', Result), Result);
        Note('NoAfterNew', TryPlain(P, 'No', Result), Result);
        Note('close', TryPlain(P, 'close', Result), Result);
        Observer.Expect('Caption', 'LT NDA Plain Card - R2');
        Observer.Expect('No', 'R2');
        Observer.Expect('new|text', 'New method failed because Insert is not allowed. Page = LT NDA Plain Card - R2, Id = 81823.');
        Observer.Expect('new|code', 'DB:ClientInsertDenied');
        Observer.Expect('CaptionAfterNew', 'LT NDA Plain Card - R2');
        Observer.Expect('NoAfterNew', 'R2');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The Card in a ModalPageHandler of Page.RunModal on R2.
    // CLAIM: the error of TestPage.New on a denied Card in a ModalPageHandler of Page.RunModal on R2 names the page by its caption "LT NDA Plain Card - R2".
    [Test]
    [HandlerFunctions('NdaCardModalHandler')]
    procedure RunModal_Card_OnR2_New()
    var
        Row: Record "LT NDA Row";
    begin
        Initialize();
        Row.Get('R2');
        Page.RunModal(Page::"LT NDA Plain Card", Row);
        Observer.Observe('runmodal', 'returned');
        Observer.Expect('Caption', 'LT NDA Plain Card - R2');
        Observer.Expect('No', 'R2');
        Observer.Expect('new|text', 'New method failed because Insert is not allowed. Page = LT NDA Plain Card - R2, Id = 81823.');
        Observer.Expect('new|code', 'DB:ClientInsertDenied');
        Observer.Expect('CaptionAfterNew', 'LT NDA Plain Card - R2');
        Observer.Expect('NoAfterNew', 'R2');
        Observer.Expect('runmodal', 'returned');
        Observer.Verify();
    end;

    // A Card on an empty table: the caption is the page name alone (control).
    // CLAIM: the error of TestPage.New on a denied Card on an empty table names the page by its caption, the page name "LT NDA Plain Card".
    [Test]
    procedure OpenEdit_PlainCard_Empty_New()
    var
        P: TestPage "LT NDA Plain Card";
        Row: Record "LT NDA Row";
        Result: Text;
    begin
        Initialize();
        Row.DeleteAll();
        Note('open', TryPlain(P, 'open', Result), Result);
        Note('Caption', TryPlain(P, 'Caption', Result), Result);
        Note('No', TryPlain(P, 'No', Result), Result);
        Note('new', TryPlain(P, 'new', Result), Result);
        Note('CaptionAfterNew', TryPlain(P, 'Caption', Result), Result);
        Note('NoAfterNew', TryPlain(P, 'No', Result), Result);
        Note('close', TryPlain(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('Caption', 'LT NDA Plain Card');
        Observer.Expect('No', '');
        Observer.Expect('new|text', 'New method failed because Insert is not allowed. Page = LT NDA Plain Card, Id = 81823.');
        Observer.Expect('new|code', 'DB:ClientInsertDenied');
        Observer.Expect('CaptionAfterNew', 'LT NDA Plain Card');
        Observer.Expect('NoAfterNew', '');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A ListPart that denies inserts, on a Document that allows them, on R1 (lines 10000 and 20000): TestPart.New.
    // CLAIM: the error of TestPart.New on a denied ListPart of a Document names the part by its caption, the part page's name "LT NDA Lines Part".
    [Test]
    procedure OpenEdit_DocHost_ListPart_New()
    var
        P: TestPage "LT NDA Doc Host";
        Result: Text;
    begin
        Initialize();
        Note('open', TryDocHost(P, 'open', Result), Result);
        Note('Caption', TryDocHost(P, 'Caption', Result), Result);
        Note('PartCaption', TryDocHost(P, 'LinesCaption', Result), Result);
        Note('PartLineNo', TryDocHost(P, 'LinesLineNo', Result), Result);
        Note('new', TryDocHost(P, 'LinesNew', Result), Result);
        Note('PartCaptionAfterNew', TryDocHost(P, 'LinesCaption', Result), Result);
        Note('PartLineNoAfterNew', TryDocHost(P, 'LinesLineNo', Result), Result);
        Note('NoAfterNew', TryDocHost(P, 'No', Result), Result);
        Note('close', TryDocHost(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('Caption', 'LT NDA Doc Host - R1');
        Observer.Expect('PartCaption', 'LT NDA Lines Part');
        Observer.Expect('PartLineNo', '10000');
        Observer.Expect('new|text', 'New method failed because Insert is not allowed. Page = LT NDA Lines Part, Id = 81817.');
        Observer.Expect('new|code', 'DB:ClientInsertDenied');
        Observer.Expect('PartCaptionAfterNew', 'LT NDA Lines Part');
        Observer.Expect('PartLineNoAfterNew', '10000');
        Observer.Expect('NoAfterNew', 'R1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A Card over a temporary source table that OnOpenPage fills with R2 and R1.
    // CLAIM: the error of TestPage.New on a denied Card over a temporary source table names the page by its caption "LT NDA Temp Card - R1".
    [Test]
    procedure OpenEdit_TempCard_TwoRows_New()
    var
        P: TestPage "LT NDA Temp Card";
        Result: Text;
    begin
        Initialize();
        Note('open', TryTemp(P, 'open', Result), Result);
        Note('Caption', TryTemp(P, 'Caption', Result), Result);
        Note('No', TryTemp(P, 'No', Result), Result);
        Note('new', TryTemp(P, 'new', Result), Result);
        Note('CaptionAfterNew', TryTemp(P, 'Caption', Result), Result);
        Note('NoAfterNew', TryTemp(P, 'No', Result), Result);
        Note('close', TryTemp(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('Caption', 'LT NDA Temp Card - R1');
        Observer.Expect('No', 'R1');
        Observer.Expect('new|text', 'New method failed because Insert is not allowed. Page = LT NDA Temp Card - R1, Id = 81827.');
        Observer.Expect('new|code', 'DB:ClientInsertDenied');
        Observer.Expect('CaptionAfterNew', 'LT NDA Temp Card - R1');
        Observer.Expect('NoAfterNew', 'R1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure NdaCardModalHandler(var P: TestPage "LT NDA Plain Card")
    var
        Result: Text;
    begin
        Note('Caption', TryPlain(P, 'Caption', Result), Result);
        Note('No', TryPlain(P, 'No', Result), Result);
        Note('new', TryPlain(P, 'new', Result), Result);
        Note('CaptionAfterNew', TryPlain(P, 'Caption', Result), Result);
        Note('NoAfterNew', TryPlain(P, 'No', Result), Result);
    end;

    // R2, then R1 in each table, so the first row by key (R1) is not the first one inserted; lines 10000 and 20000 of R1.
    local procedure Initialize()
    var
        Row: Record "LT NDA Row";
        Line: Record "LT NDA Line";
    begin
        Row.DeleteAll();
        Line.DeleteAll();
        Row."No." := 'R2';
        Row.Name := 'Second';
        Row.Insert();
        Row."No." := 'R1';
        Row.Name := 'First';
        Row.Insert();
        Line."Doc No." := 'R1';
        Line."Line No." := 10000;
        Line.Description := 'L1';
        Line.Insert();
        Line."Line No." := 20000;
        Line.Description := 'L2';
        Line.Insert();
    end;

    local procedure Note(ObservedName: Text; Read: Boolean; var Result: Text)
    begin
        if Read then
            Observer.Observe(ObservedName, Result)
        else
            Observer.ObserveError(ObservedName);
    end;

    [TryFunction]
    local procedure TryPlain(var P: TestPage "LT NDA Plain Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open':
                P.OpenEdit();
            'Caption':
                Result := P.Caption();
            'No':
                Result := P."No.".Value();
            'new':
                P.New();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryWorksheet(var P: TestPage "LT NDA Worksheet"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open':
                P.OpenEdit();
            'Caption':
                Result := P.Caption();
            'No':
                Result := P."No.".Value();
            'new':
                P.New();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryListPlus(var P: TestPage "LT NDA ListPlus"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open':
                P.OpenEdit();
            'Caption':
                Result := P.Caption();
            'No':
                Result := P."No.".Value();
            'new':
                P.New();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryHost(var P: TestPage "LT NDA Host"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open':
                P.OpenEdit();
            'Caption':
                Result := P.Caption();
            'No':
                Result := P."No.".Value();
            'InfoCaption':
                Result := P.Info.Caption();
            'InfoNo':
                Result := P.Info."No.".Value();
            'InfoNew':
                P.Info.New();
            'LinesCaption':
                Result := P.Lines.Caption();
            'LinesLineNo':
                Result := P.Lines."Line No.".Value();
            'LinesNew':
                P.Lines.New();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryDce(var P: TestPage "LT NDA Dce Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open':
                P.OpenEdit();
            'Caption':
                Result := P.Caption();
            'No':
                Result := P."No.".Value();
            'new':
                P.New();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TrySet(var P: TestPage "LT NDA Set Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open':
                P.OpenEdit();
            'Caption':
                Result := P.Caption();
            'No':
                Result := P."No.".Value();
            'new':
                P.New();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryExt(var P: TestPage "LT NDA Ext Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open':
                P.OpenEdit();
            'Caption':
                Result := P.Caption();
            'No':
                Result := P."No.".Value();
            'new':
                P.New();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryMl(var P: TestPage "LT NDA Ml Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open':
                P.OpenEdit();
            'Caption':
                Result := P.Caption();
            'No':
                Result := P."No.".Value();
            'new':
                P.New();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryDcfList(var P: TestPage "LT NDA Dcf List"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open':
                P.OpenEdit();
            'filter':
                P.Filter.SetFilter("No.", 'R2');
            'Caption':
                Result := P.Caption();
            'No':
                Result := P."No.".Value();
            'new':
                P.New();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryDocHost(var P: TestPage "LT NDA Doc Host"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open':
                P.OpenEdit();
            'Caption':
                Result := P.Caption();
            'No':
                Result := P."No.".Value();
            'LinesCaption':
                Result := P.Lines.Caption();
            'LinesLineNo':
                Result := P.Lines."Line No.".Value();
            'LinesNew':
                P.Lines.New();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryTemp(var P: TestPage "LT NDA Temp Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open':
                P.OpenEdit();
            'Caption':
                Result := P.Caption();
            'No':
                Result := P."No.".Value();
            'new':
                P.New();
            'close':
                P.Close();
        end;
    end;
}
