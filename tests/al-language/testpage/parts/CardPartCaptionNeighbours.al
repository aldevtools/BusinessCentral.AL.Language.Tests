// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpart/testpart-caption-method
// Scope: in-scope (Cloud). TestPart.Caption of a part that shows a row: the facts around CardPartCaptionRow.al.
// Fixtures used: Probe Observer (69160); own tables 82054 and 82055, pages 82056 to 82071, codeunit 82072
// local object: the parts under test (their page types, caption sources, keys, links and source tables are what the cells
//   measure), the hosts that show them (their page types and routes are measured too) and the tables they show.
// Probe (al-runner issue 10825, the neighbourhood of CardPartCaptionRow.al, corpus PR 2240): there TestPart.Caption() of a
//   CardPart of a Card opened with OpenEdit on R1 reads the part page's caption alone. This file varies one fact at a time
//   from that cell, on a table that holds R2 and R1 (and lines R1/10000, R1/20000, R2/10000):
//   - the route of the host: OpenView, OpenNew, Trap of Page.Run on R2, a ModalPageHandler of Page.RunModal on R2, and
//     OpenEdit then GoToKey R2;
//   - the host's page type: Document, ListPlus, and a List with the CardPart among its FactBoxes;
//   - where the caption comes from: a Caption on the host's part control (over a part page with no Caption, and over one
//     with a Caption), CaptionML, CurrPage.Caption set in the part's OnOpenPage (on R1 and after the host's Next()), the
//     part page's own DataCaptionFields (OpenEdit and OpenView), a DataCaptionExpression;
//   - the part: over a table with a two-field key, over a temporary source table filled in its OnOpenPage, without a
//     SubPageLink (on R1 and after the part's own Next()), a ListPart with DataCaptionFields naming the linked field, and a
//     List page shown as a part with the same DataCaptionFields;
//   - as controls: the base cell on this file's host, the ListPart page opened by itself filtered to R1, and the CardPart
//     over the two-field key opened by itself.
//   Every call that may raise goes through a TryFunction.
// Fact: TestPart.Caption() of a part never shows its row: it reads the part page's own caption (its Caption, else its CaptionML,
//   else the page name), on every host route and host page type the cells have, over a one- or two-field key, with or
//   without a SubPageLink, over a temporary source table, on a CardPart, a ListPart and a List page shown as a part; a Caption
//   on the host's part control and a CurrPage.Caption the part sets in its OnOpenPage do not change it; a part page with a
//   DataCaptionExpression reads the expression's value alone. The two part pages opened by themselves show their row.
// Result: (BC 27.5, 28.5 and 29.0 the same, every cell) the host on R1 (R2 after GoToKey, Next, Trap or RunModal on R2):
//   - the CardPart "LT CPN Info" on OpenEdit, OpenView, OpenNew (no row), after GoToKey R2, Trap of Page.Run on R2, a
//     ModalPageHandler of Page.RunModal on R2, of a Document, a ListPlus and a List host (FactBoxes), without a SubPageLink
//     (also after the part's own Next() to R2), with a Caption on the host's part control: "LT CPN Info";
//   - a part control Caption over a page with Caption = 'LT CPN Cap Caption': "LT CPN Cap Caption";
//   - CaptionML = ENU = 'LT CPN Ml Caption': "LT CPN Ml Caption";
//   - CurrPage.Caption := 'LT CPN Set Caption' in the part's OnOpenPage, on R1 and after the host's Next(): "LT CPN Set Info";
//   - the part page's own DataCaptionFields = Name, OpenEdit and OpenView: "LT CPN PageDcf Info";
//   - DataCaptionExpression = 'X ' + Rec.Name on R1: "X First";
//   - a two-field key: "LT CPN Key2 Info"; a temporary source table on T1: "LT CPN Temp Info";
//   - a ListPart and a List page shown as a part, DataCaptionFields naming the linked field: "LT CPN Dcf Lines", "LT CPN List
//     Lines";
//   - controls: the ListPart page opened by itself with OpenView, filtered to Doc No. R1: "LT CPN Dcf Lines - R1 ∙ 10000"; the
//     two-field-key CardPart page opened by itself with OpenEdit: "LT CPN Key2 Info - R1 ∙ 10000".
//   Not measured: a part below a part, a part after its own CurrPage.Update, a part on a new row or with a changed row, a page
//   extension of the part page, a host opened by a PageHandler, a Page variable or in lookup mode, a CurrPage.Caption set
//   later than OnOpenPage, and other part page types.
// BC versions: 27-29

table 82054 "LT CPN Row"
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

table 82055 "LT CPN Line"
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

page 82056 "LT CPN Host"
{
    PageType = Card;
    SourceTable = "LT CPN Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
            }
            part(Info; "LT CPN Info")
            {
                SubPageLink = "No." = field("No.");
            }
            part(CtlCap; "LT CPN Info")
            {
                Caption = 'LT CPN Control Caption';
                SubPageLink = "No." = field("No.");
            }
            part(CtlCapCap; "LT CPN Cap Info")
            {
                Caption = 'LT CPN Control Caption Two';
                SubPageLink = "No." = field("No.");
            }
            part(Ml; "LT CPN Ml Info")
            {
                SubPageLink = "No." = field("No.");
            }
            part(SetCap; "LT CPN Set Info")
            {
                SubPageLink = "No." = field("No.");
            }
            part(PageDcf; "LT CPN PageDcf Info")
            {
                SubPageLink = "No." = field("No.");
            }
            part(Key2; "LT CPN Key2 Info")
            {
                SubPageLink = "Doc No." = field("No.");
            }
            part(Free; "LT CPN Info")
            {
            }
            part(DcfLines; "LT CPN Dcf Lines")
            {
                SubPageLink = "Doc No." = field("No.");
            }
            part(ListLines; "LT CPN List Lines")
            {
                SubPageLink = "Doc No." = field("No.");
            }
        }
    }
}

page 82057 "LT CPN Info"
{
    PageType = CardPart;
    SourceTable = "LT CPN Row";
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

page 82058 "LT CPN Cap Info"
{
    PageType = CardPart;
    SourceTable = "LT CPN Row";
    Caption = 'LT CPN Cap Caption';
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

page 82059 "LT CPN Ml Info"
{
    PageType = CardPart;
    SourceTable = "LT CPN Row";
    CaptionML = ENU = 'LT CPN Ml Caption';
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

page 82060 "LT CPN Set Info"
{
    PageType = CardPart;
    SourceTable = "LT CPN Row";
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

    trigger OnOpenPage()
    begin
        CurrPage.Caption := 'LT CPN Set Caption';
    end;
}

page 82061 "LT CPN PageDcf Info"
{
    PageType = CardPart;
    SourceTable = "LT CPN Row";
    DataCaptionFields = Name;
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

page 82062 "LT CPN Dce Info"
{
    PageType = CardPart;
    SourceTable = "LT CPN Row";
    DataCaptionExpression = 'X ' + Rec.Name;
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

page 82063 "LT CPN Key2 Info"
{
    PageType = CardPart;
    SourceTable = "LT CPN Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("Doc No."; Rec."Doc No.") { }
            field("Line No."; Rec."Line No.") { }
        }
    }
}

page 82064 "LT CPN Temp Info"
{
    PageType = CardPart;
    SourceTable = "LT CPN Row";
    SourceTableTemporary = true;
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

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'T1';
        Rec.Name := 'Temp';
        Rec.Insert();
    end;
}

page 82065 "LT CPN Dcf Lines"
{
    PageType = ListPart;
    SourceTable = "LT CPN Line";
    DataCaptionFields = "Doc No.";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Doc No."; Rec."Doc No.") { }
                field("Line No."; Rec."Line No.") { }
            }
        }
    }
}

page 82066 "LT CPN List Lines"
{
    PageType = List;
    SourceTable = "LT CPN Line";
    DataCaptionFields = "Doc No.";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Doc No."; Rec."Doc No.") { }
                field("Line No."; Rec."Line No.") { }
            }
        }
    }
}

page 82067 "LT CPN Dce Host"
{
    PageType = Card;
    SourceTable = "LT CPN Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
            }
            part(Dce; "LT CPN Dce Info")
            {
                SubPageLink = "No." = field("No.");
            }
        }
    }
}

page 82068 "LT CPN Temp Host"
{
    PageType = Card;
    SourceTable = "LT CPN Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
            }
            part(Temp; "LT CPN Temp Info")
            {
            }
        }
    }
}

page 82069 "LT CPN Doc Host"
{
    PageType = Document;
    SourceTable = "LT CPN Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
            }
            part(Info; "LT CPN Info")
            {
                SubPageLink = "No." = field("No.");
            }
        }
    }
}

page 82070 "LT CPN ListPlus Host"
{
    PageType = ListPlus;
    SourceTable = "LT CPN Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
            }
            part(Info; "LT CPN Info")
            {
                SubPageLink = "No." = field("No.");
            }
        }
    }
}

page 82071 "LT CPN List Host"
{
    PageType = List;
    SourceTable = "LT CPN Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("No."; Rec."No.") { }
            }
        }
        area(FactBoxes)
        {
            part(Info; "LT CPN Info")
            {
                SubPageLink = "No." = field("No.");
            }
        }
    }
}

codeunit 82072 "LT CPN Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    // The base cell of CardPartCaptionRow.al on this file's host (control).
    [Test]
    procedure OpenEdit_Host_CardPart_Caption()
    begin
        HostCell('open', '', 'Info');
        Observer.Expect('open', '');
        Observer.Expect('HostCaption', 'LT CPN Host - R1');
        Observer.Expect('PartNo', 'R1');
        Observer.Expect('PartCaption', 'LT CPN Info');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The route of the host: OpenView.
    [Test]
    procedure OpenView_Host_CardPart_Caption()
    begin
        HostCell('openview', '', 'Info');
        Observer.Expect('open', '');
        Observer.Expect('HostCaption', 'LT CPN Host - R1');
        Observer.Expect('PartNo', 'R1');
        Observer.Expect('PartCaption', 'LT CPN Info');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The route of the host: OpenNew (the part has no row: control).
    [Test]
    procedure OpenNew_Host_CardPart_Caption()
    begin
        HostCell('opennew', '', 'Info');
        Observer.Expect('open', '');
        Observer.Expect('HostCaption', 'New - LT CPN Host');
        Observer.Expect('PartNo', '');
        Observer.Expect('PartCaption', 'LT CPN Info');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The route of the host: OpenEdit, then GoToKey R2.
    [Test]
    procedure OpenEdit_HostGoToKeyR2_CardPart_Caption()
    begin
        HostCell('open', 'gotokey', 'Info');
        Observer.Expect('open', '');
        Observer.Expect('gotokey', 'Yes');
        Observer.Expect('HostCaption', 'LT CPN Host - R2');
        Observer.Expect('PartNo', 'R2');
        Observer.Expect('PartCaption', 'LT CPN Info');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The route of the host: Trap of Page.Run on R2.
    [Test]
    procedure Trap_HostRunOnR2_CardPart_Caption()
    var
        P: TestPage "LT CPN Host";
        Row: Record "LT CPN Row";
        Result: Text;
    begin
        Initialize();
        Row.Get('R2');
        P.Trap();
        Page.Run(Page::"LT CPN Host", Row);
        Note('HostCaption', TryHost(P, 'Caption', Result), Result);
        Note('PartNo', TryHost(P, 'InfoNo', Result), Result);
        Note('PartCaption', TryHost(P, 'InfoCaption', Result), Result);
        Note('close', TryHost(P, 'close', Result), Result);
        Observer.Expect('HostCaption', 'LT CPN Host - R2');
        Observer.Expect('PartNo', 'R2');
        Observer.Expect('PartCaption', 'LT CPN Info');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The route of the host: a ModalPageHandler of Page.RunModal on R2.
    [Test]
    [HandlerFunctions('CpnHostModalHandler')]
    procedure RunModal_HostOnR2_CardPart_Caption()
    var
        Row: Record "LT CPN Row";
    begin
        Initialize();
        Row.Get('R2');
        Page.RunModal(Page::"LT CPN Host", Row);
        Observer.Observe('runmodal', 'returned');
        Observer.Expect('HostCaption', 'LT CPN Host - R2');
        Observer.Expect('PartNo', 'R2');
        Observer.Expect('PartCaption', 'LT CPN Info');
        Observer.Expect('runmodal', 'returned');
        Observer.Verify();
    end;

    // The host's page type: Document.
    [Test]
    procedure OpenEdit_DocHost_CardPart_Caption()
    var
        P: TestPage "LT CPN Doc Host";
        Result: Text;
    begin
        Initialize();
        Note('open', TryDoc(P, 'open', Result), Result);
        Note('HostCaption', TryDoc(P, 'Caption', Result), Result);
        Note('PartNo', TryDoc(P, 'InfoNo', Result), Result);
        Note('PartCaption', TryDoc(P, 'InfoCaption', Result), Result);
        Note('close', TryDoc(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('HostCaption', 'LT CPN Doc Host - R1');
        Observer.Expect('PartNo', 'R1');
        Observer.Expect('PartCaption', 'LT CPN Info');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The host's page type: ListPlus.
    [Test]
    procedure OpenEdit_ListPlusHost_CardPart_Caption()
    var
        P: TestPage "LT CPN ListPlus Host";
        Result: Text;
    begin
        Initialize();
        Note('open', TryListPlus(P, 'open', Result), Result);
        Note('HostCaption', TryListPlus(P, 'Caption', Result), Result);
        Note('PartNo', TryListPlus(P, 'InfoNo', Result), Result);
        Note('PartCaption', TryListPlus(P, 'InfoCaption', Result), Result);
        Note('close', TryListPlus(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('HostCaption', 'LT CPN ListPlus Host - R1');
        Observer.Expect('PartNo', 'R1');
        Observer.Expect('PartCaption', 'LT CPN Info');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The host's page type: a List with the CardPart among its FactBoxes, on its first row R1.
    [Test]
    procedure OpenView_ListHost_FactBoxCardPart_Caption()
    var
        P: TestPage "LT CPN List Host";
        Result: Text;
    begin
        Initialize();
        Note('open', TryList(P, 'openview', Result), Result);
        Note('HostNo', TryList(P, 'No', Result), Result);
        Note('HostCaption', TryList(P, 'Caption', Result), Result);
        Note('PartNo', TryList(P, 'InfoNo', Result), Result);
        Note('PartCaption', TryList(P, 'InfoCaption', Result), Result);
        Note('close', TryList(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('HostNo', 'R1');
        Observer.Expect('HostCaption', 'LT CPN List Host');
        Observer.Expect('PartNo', 'R1');
        Observer.Expect('PartCaption', 'LT CPN Info');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A Caption on the host's part control, over the part page with no Caption.
    [Test]
    procedure OpenEdit_Host_ControlCaptionCardPart_Caption()
    begin
        HostCell('open', '', 'CtlCap');
        Observer.Expect('open', '');
        Observer.Expect('HostCaption', 'LT CPN Host - R1');
        Observer.Expect('PartNo', 'R1');
        Observer.Expect('PartCaption', 'LT CPN Info');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A Caption on the host's part control, over a part page with a Caption.
    [Test]
    procedure OpenEdit_Host_ControlCaptionOverCaptionCardPart_Caption()
    begin
        HostCell('open', '', 'CtlCapCap');
        Observer.Expect('open', '');
        Observer.Expect('HostCaption', 'LT CPN Host - R1');
        Observer.Expect('PartNo', 'R1');
        Observer.Expect('PartCaption', 'LT CPN Cap Caption');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A part page with CaptionML = ENU = 'LT CPN Ml Caption'.
    [Test]
    procedure OpenEdit_Host_CaptionMlCardPart_Caption()
    begin
        HostCell('open', '', 'Ml');
        Observer.Expect('open', '');
        Observer.Expect('HostCaption', 'LT CPN Host - R1');
        Observer.Expect('PartNo', 'R1');
        Observer.Expect('PartCaption', 'LT CPN Ml Caption');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A part page that sets CurrPage.Caption in its OnOpenPage.
    [Test]
    procedure OpenEdit_Host_SetCaptionCardPart_Caption()
    begin
        HostCell('open', '', 'SetCap');
        Observer.Expect('open', '');
        Observer.Expect('HostCaption', 'LT CPN Host - R1');
        Observer.Expect('PartNo', 'R1');
        Observer.Expect('PartCaption', 'LT CPN Set Info');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A part page that sets CurrPage.Caption in its OnOpenPage, after the host's Next() to R2.
    [Test]
    procedure OpenEdit_HostNext_SetCaptionCardPart_Caption()
    begin
        HostCell('open', 'next', 'SetCap');
        Observer.Expect('open', '');
        Observer.Expect('next', 'Yes');
        Observer.Expect('HostCaption', 'LT CPN Host - R2');
        Observer.Expect('PartNo', 'R2');
        Observer.Expect('PartCaption', 'LT CPN Set Info');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A part page with its own DataCaptionFields = Name.
    [Test]
    procedure OpenEdit_Host_PageDcfCardPart_Caption()
    begin
        HostCell('open', '', 'PageDcf');
        Observer.Expect('open', '');
        Observer.Expect('HostCaption', 'LT CPN Host - R1');
        Observer.Expect('PartNo', 'R1');
        Observer.Expect('PartCaption', 'LT CPN PageDcf Info');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A part page with its own DataCaptionFields = Name, on a host opened with OpenView.
    [Test]
    procedure OpenView_Host_PageDcfCardPart_Caption()
    begin
        HostCell('openview', '', 'PageDcf');
        Observer.Expect('open', '');
        Observer.Expect('HostCaption', 'LT CPN Host - R1');
        Observer.Expect('PartNo', 'R1');
        Observer.Expect('PartCaption', 'LT CPN PageDcf Info');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A part over a table with a two-field key.
    [Test]
    procedure OpenEdit_Host_TwoFieldKeyCardPart_Caption()
    begin
        HostCell('open', '', 'Key2');
        Observer.Expect('open', '');
        Observer.Expect('HostCaption', 'LT CPN Host - R1');
        Observer.Expect('PartNo', 'R1/10000');
        Observer.Expect('PartCaption', 'LT CPN Key2 Info');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A part without a SubPageLink, on its first row R1.
    [Test]
    procedure OpenEdit_Host_UnlinkedCardPart_Caption()
    begin
        HostCell('open', '', 'Free');
        Observer.Expect('open', '');
        Observer.Expect('HostCaption', 'LT CPN Host - R1');
        Observer.Expect('PartNo', 'R1');
        Observer.Expect('PartCaption', 'LT CPN Info');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A part without a SubPageLink, after the part's own Next() to R2.
    [Test]
    procedure OpenEdit_Host_UnlinkedCardPartNext_Caption()
    begin
        HostCell('open', 'freenext', 'Free');
        Observer.Expect('open', '');
        Observer.Expect('freenext', 'Yes');
        Observer.Expect('HostCaption', 'LT CPN Host - R1');
        Observer.Expect('PartNo', 'R2');
        Observer.Expect('PartCaption', 'LT CPN Info');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A ListPart with DataCaptionFields naming the linked field.
    [Test]
    procedure OpenEdit_Host_DcfListPart_Caption()
    begin
        HostCell('open', '', 'DcfLines');
        Observer.Expect('open', '');
        Observer.Expect('HostCaption', 'LT CPN Host - R1');
        Observer.Expect('PartNo', 'R1/10000');
        Observer.Expect('PartCaption', 'LT CPN Dcf Lines');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A List page shown as a part, with DataCaptionFields naming the linked field.
    [Test]
    procedure OpenEdit_Host_ListPagePart_Caption()
    begin
        HostCell('open', '', 'ListLines');
        Observer.Expect('open', '');
        Observer.Expect('HostCaption', 'LT CPN Host - R1');
        Observer.Expect('PartNo', 'R1/10000');
        Observer.Expect('PartCaption', 'LT CPN List Lines');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A part page with DataCaptionExpression = 'X ' + Rec.Name.
    [Test]
    procedure OpenEdit_DceHost_DceCardPart_Caption()
    var
        P: TestPage "LT CPN Dce Host";
        Result: Text;
    begin
        Initialize();
        Note('open', TryDce(P, 'open', Result), Result);
        Note('PartNo', TryDce(P, 'DceNo', Result), Result);
        Note('PartCaption', TryDce(P, 'DceCaption', Result), Result);
        Note('close', TryDce(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('PartNo', 'R1');
        Observer.Expect('PartCaption', 'X First');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A part over a temporary source table its OnOpenPage fills with T1.
    [Test]
    procedure OpenEdit_TempHost_TempCardPart_Caption()
    var
        P: TestPage "LT CPN Temp Host";
        Result: Text;
    begin
        Initialize();
        Note('open', TryTemp(P, 'open', Result), Result);
        Note('PartNo', TryTemp(P, 'TempNo', Result), Result);
        Note('PartCaption', TryTemp(P, 'TempCaption', Result), Result);
        Note('close', TryTemp(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('PartNo', 'T1');
        Observer.Expect('PartCaption', 'LT CPN Temp Info');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The ListPart page opened by itself, filtered to R1 (control).
    [Test]
    procedure OpenView_DcfListPartPage_FilterR1_Caption()
    var
        P: TestPage "LT CPN Dcf Lines";
        Result: Text;
    begin
        Initialize();
        Note('open', TryDcfLines(P, 'openview', Result), Result);
        Note('filter', TryDcfLines(P, 'filter', Result), Result);
        Note('LineNo', TryDcfLines(P, 'LineNo', Result), Result);
        Note('Caption', TryDcfLines(P, 'Caption', Result), Result);
        Note('close', TryDcfLines(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('filter', '');
        Observer.Expect('LineNo', 'R1/10000');
        Observer.Expect('Caption', 'LT CPN Dcf Lines - R1 ∙ 10000');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The CardPart over the two-field key opened by itself, on R1/10000 (control).
    [Test]
    procedure OpenEdit_TwoFieldKeyCardPartPage_Caption()
    var
        P: TestPage "LT CPN Key2 Info";
        Result: Text;
    begin
        Initialize();
        Note('open', TryKey2(P, 'open', Result), Result);
        Note('LineNo', TryKey2(P, 'LineNo', Result), Result);
        Note('Caption', TryKey2(P, 'Caption', Result), Result);
        Note('close', TryKey2(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('LineNo', 'R1/10000');
        Observer.Expect('Caption', 'LT CPN Key2 Info - R1 ∙ 10000');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure CpnHostModalHandler(var P: TestPage "LT CPN Host")
    var
        Result: Text;
    begin
        Note('HostCaption', TryHost(P, 'Caption', Result), Result);
        Note('PartNo', TryHost(P, 'InfoNo', Result), Result);
        Note('PartCaption', TryHost(P, 'InfoCaption', Result), Result);
    end;

    // One cell on "LT CPN Host": open it by Open, take the Step (none when empty), read the host's caption, then the row and the
    // caption of part Part.
    local procedure HostCell(Open: Text; Step: Text; Part: Text)
    var
        P: TestPage "LT CPN Host";
        Result: Text;
    begin
        Initialize();
        Note('open', TryHost(P, Open, Result), Result);
        if Step <> '' then
            Note(Step, TryHost(P, Step, Result), Result);
        Note('HostCaption', TryHost(P, 'Caption', Result), Result);
        Note('PartNo', TryHost(P, Part + 'No', Result), Result);
        Note('PartCaption', TryHost(P, Part + 'Caption', Result), Result);
        Note('close', TryHost(P, 'close', Result), Result);
    end;

    // R2, then R1 in the row table, so the first row by key (R1) is not the first one inserted; lines R1/10000, R1/20000 and
    // R2/10000.
    local procedure Initialize()
    var
        Row: Record "LT CPN Row";
        Line: Record "LT CPN Line";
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
        Line."Doc No." := 'R2';
        Line."Line No." := 10000;
        Line.Description := 'L3';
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
    local procedure TryHost(var P: TestPage "LT CPN Host"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open':
                P.OpenEdit();
            'openview':
                P.OpenView();
            'opennew':
                P.OpenNew();
            'next':
                Result := Format(P.Next());
            'gotokey':
                Result := Format(P.GoToKey('R2'));
            'freenext':
                Result := Format(P.Free.Next());
            'Caption':
                Result := P.Caption();
            'InfoNo':
                Result := P.Info."No.".Value();
            'InfoCaption':
                Result := P.Info.Caption();
            'CtlCapNo':
                Result := P.CtlCap."No.".Value();
            'CtlCapCaption':
                Result := P.CtlCap.Caption();
            'CtlCapCapNo':
                Result := P.CtlCapCap."No.".Value();
            'CtlCapCapCaption':
                Result := P.CtlCapCap.Caption();
            'MlNo':
                Result := P.Ml."No.".Value();
            'MlCaption':
                Result := P.Ml.Caption();
            'SetCapNo':
                Result := P.SetCap."No.".Value();
            'SetCapCaption':
                Result := P.SetCap.Caption();
            'PageDcfNo':
                Result := P.PageDcf."No.".Value();
            'PageDcfCaption':
                Result := P.PageDcf.Caption();
            'Key2No':
                Result := P.Key2."Doc No.".Value() + '/' + P.Key2."Line No.".Value();
            'Key2Caption':
                Result := P.Key2.Caption();
            'FreeNo':
                Result := P.Free."No.".Value();
            'FreeCaption':
                Result := P.Free.Caption();
            'DcfLinesNo':
                Result := P.DcfLines."Doc No.".Value() + '/' + P.DcfLines."Line No.".Value();
            'DcfLinesCaption':
                Result := P.DcfLines.Caption();
            'ListLinesNo':
                Result := P.ListLines."Doc No.".Value() + '/' + P.ListLines."Line No.".Value();
            'ListLinesCaption':
                Result := P.ListLines.Caption();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryDoc(var P: TestPage "LT CPN Doc Host"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open':
                P.OpenEdit();
            'Caption':
                Result := P.Caption();
            'InfoNo':
                Result := P.Info."No.".Value();
            'InfoCaption':
                Result := P.Info.Caption();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryListPlus(var P: TestPage "LT CPN ListPlus Host"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open':
                P.OpenEdit();
            'Caption':
                Result := P.Caption();
            'InfoNo':
                Result := P.Info."No.".Value();
            'InfoCaption':
                Result := P.Info.Caption();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryList(var P: TestPage "LT CPN List Host"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'openview':
                P.OpenView();
            'No':
                Result := P."No.".Value();
            'Caption':
                Result := P.Caption();
            'InfoNo':
                Result := P.Info."No.".Value();
            'InfoCaption':
                Result := P.Info.Caption();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryDce(var P: TestPage "LT CPN Dce Host"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open':
                P.OpenEdit();
            'DceNo':
                Result := P.Dce."No.".Value();
            'DceCaption':
                Result := P.Dce.Caption();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryTemp(var P: TestPage "LT CPN Temp Host"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open':
                P.OpenEdit();
            'TempNo':
                Result := P.Temp."No.".Value();
            'TempCaption':
                Result := P.Temp.Caption();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryDcfLines(var P: TestPage "LT CPN Dcf Lines"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'openview':
                P.OpenView();
            'filter':
                P.Filter.SetFilter("Doc No.", 'R1');
            'LineNo':
                Result := P."Doc No.".Value() + '/' + P."Line No.".Value();
            'Caption':
                Result := P.Caption();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryKey2(var P: TestPage "LT CPN Key2 Info"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open':
                P.OpenEdit();
            'LineNo':
                Result := P."Doc No.".Value() + '/' + P."Line No.".Value();
            'Caption':
                Result := P.Caption();
            'close':
                P.Close();
        end;
    end;
}
