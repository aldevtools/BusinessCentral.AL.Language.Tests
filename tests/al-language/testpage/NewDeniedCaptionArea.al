// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-new-method
// Scope: in-scope (Cloud). TestPage.New and TestPart.New on a page that denies inserts, the page caption.
// Fixtures used: Probe Observer (69160); own tables 81811 and 81812, pages 81813 to 81823, 81826 and 81827, page extension 81824, codeunit 81825
// local object: the pages under test (their page types, captions, caption properties and triggers are what the cells measure),
//   the tables they show and a page extension that sets InsertAllowed.
// Probe (al-runner issue 10821): the error of a TestPage.New() that the page denies (InsertAllowed = false) names the page by
//   its caption. Corpus PR 2236 (testpage/NewDeniedCaption.al) measured a Card, a Document and a List, the row (first, after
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
// Fact: (observe round)
// Result: (observe round)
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
        Log: Text;

    // The base cell: a Card on R1 (the shape of corpus PR 2236, OpenEdit_Card_TwoRows_New), for the cells below to differ from.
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
        Finish();
    end;

    // A Worksheet.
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
        Finish();
    end;

    // A ListPlus.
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
        Finish();
    end;

    // A CardPart that denies inserts, on a Card that allows them, on R1: TestPart.New.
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
        Finish();
    end;

    // A ListPart that denies inserts, on a Card that allows them, on R1 (lines 10000 and 20000): TestPart.New.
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
        Finish();
    end;

    // A Card with DataCaptionExpression = 'X ' + Rec.Name.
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
        Finish();
    end;

    // A Card whose OnOpenPage sets CurrPage.Caption.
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
        Finish();
    end;

    // A Card without InsertAllowed whose page extension sets InsertAllowed = false.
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
        Finish();
    end;

    // A Card with CaptionML = ENU = 'LT NDA Ml Other'.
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
        Finish();
    end;

    // A List with the page's DataCaptionFields = "No.", filtered to R2 by TestPage.Filter.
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
        Finish();
    end;

    // The Card trapped from Page.Run on R2.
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
        Finish();
    end;

    // The Card in a ModalPageHandler of Page.RunModal on R2.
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
        Log += 'runmodal=returned ;; ';
        Finish();
    end;

    // A Card on an empty table: the caption is the page name alone (control).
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
        Finish();
    end;

    // A ListPart that denies inserts, on a Document that allows them, on R1 (lines 10000 and 20000): TestPart.New.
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
        Finish();
    end;

    // A Card over a temporary source table that OnOpenPage fills with R2 and R1.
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
        Finish();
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
        Log := '';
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
        if Read then begin
            Log += ObservedName + '=' + Result + ' ;; ';
            Observer.Observe(ObservedName, Result);
        end else begin
            Log += ObservedName + '|text=' + GetLastErrorText() + ' ;; ' + ObservedName + '|code=' + GetLastErrorCode() + ' ;; ';
            Observer.ObserveError(ObservedName);
        end;
    end;

    // Observe round: every value in the failure message.
    local procedure Finish()
    begin
        Error('OBSERVE %1', Log);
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
