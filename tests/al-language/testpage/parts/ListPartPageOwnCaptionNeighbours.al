// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-caption-method
// Scope: in-scope (Cloud). TestPage.Caption of a ListPart page opened by itself (not shown as a part): the neighbours of
//   ListPartPageOwnCaption.al (corpus PR 2244).
// Fixtures used: Probe Observer (69160); own tables 82830 to 82834, pages 82835 to 82848 and 82851 to 82855, page extension 82849, codeunit 82850
// local object: the ListPart pages under test (their key, caption source, data caption properties, source table view, temporary
//   source table and extension are what the cells measure) and the tables with the keys and data caption fields they show.
// Probe (al-runner issue 10829): ListPartPageOwnCaption.al shows a ListPart page opened by itself with OpenView or OpenEdit
//   reading "<caption> - <primary key>", like a Card. This file varies one fact at a time from a ListPart without
//   DataCaptionFields over a table with the key "Doc No.", "Line No." (rows R1/10000, R1/20000, R2/10000), opened with
//   OpenView on its first row:
//   - the key: one Code field, one Code field whose first row is blank, one Integer field, one Text field;
//   - the data caption properties: the table's DataCaptionFields, alone and with the page's own; the page's DataCaptionFields
//     on a field outside the key with a filter on it; a DataCaptionExpression, on the first row and after Next();
//   - the caption source: a Caption property, CaptionML, CurrPage.Caption set in OnOpenPage;
//   - the rows: a SourceTableView, a temporary source table filled in OnOpenPage, a filter no row meets;
//   - the moves: GoToKey, GoToRecord, Last, Last then Previous;
//   - the route: OpenEdit, OpenNew, New() after OpenEdit, a value changed with SetValue, Trap of the static Page.Run(Id, Rec),
//     a PageHandler of the static Page.Run(Id, Rec), a ModalPageHandler of the static Page.RunModal(Id, Rec);
//   - a page extension of the ListPart that adds a field;
//   - New() after OpenEdit: over no row (empty table, a filter on Description no row meets), over one row, from the last and a
//     middle row, twice; a write on that new line (a page variable, a refused value in a page variable and in a key field,
//     Description); SetValue on a page variable before New();
//   - SetValue on an OpenEdit row and CurrPage.Caption with a filter on the key, with the page's DataCaptionFields, with both;
//     SetValue after a move and twice; CurrPage.Caption then Next(), a blank one and one of three spaces;
//   - First, Last, Next, Previous, GoToKey, GoToRecord, FindFirstField, FindNextField and FindPreviousField on the line OpenEdit over no row stands on (then New()), and after New().
//   Every call that may raise goes through a TryFunction; the close that saves a written row does not.
// Fact: on every measured shape TestPage.Caption() of a ListPart page opened by itself reads as a Card's: its caption, " - " and
//   the primary key of the row it stands on, or the table's DataCaptionFields in place of the key; the page's own
//   DataCaptionFields and the filter add nothing; on a blank key, and on OpenView over no row, its caption alone; a new row from
//   OpenNew has "New - " in front; a new row from New(), or the one OpenEdit over no row stands on, has not.
// Result: (BC 27.5, 28.5 and 29.0 the same, every cell)
//   - OpenView, OpenEdit, the trapped Page.Run, its PageHandler and the RunModal's ModalPageHandler: "LT LPN Lines - R1 ∙ 10000"
//     on R1/10000, "LT LPN Lines - R2 ∙ 10000" on R2/10000 (GoToKey, Last, the Page.Run and RunModal routes),
//     "LT LPN Lines - R1 ∙ 20000" after GoToRecord and after Last then Previous; after SetValue on Description the same as
//     before it; a filter no row meets: "LT LPN Lines";
//   - OpenNew: "New - LT LPN Lines - 0"; New() after OpenEdit: "LT LPN Lines - 0";
//   - the keys: "LT LPN Code Lines - K1", on the blank row "LT LPN Code Lines", "LT LPN Int Lines - 12345",
//     "LT LPN Text Lines - Alpha";
//   - the table's DataCaptionFields: "LT LPN Tdcf Lines - D11", beside the page's own and its filter R1
//     "LT LPN Tdcf Pdcf Lines - D11"; the page's DataCaptionFields = Description filtered to D12: "LT LPN DescDcf Lines -
//     R1 ∙ 20000"; the DataCaptionExpression: "LT LPN Dce Lines - D11", after Next() "LT LPN Dce Lines - D12";
//   - "LT LPN Own Caption - R1 ∙ 10000", "LT LPN Ml Caption - R1 ∙ 10000", "LT LPN Set Caption - R1 ∙ 10000";
//   - "LT LPN View Lines - R2 ∙ 10000", "LT LPN Temp Lines - T1 ∙ 10000", "LT LPN Ext Lines - R1 ∙ 10000".
//   - OpenEdit over no row stands on a new line that reads "LT LPN Lines - 0" before any New(); New() reads the same from
//     every row and after every write on the new line listed above ("LT LPN Note Lines - 0" on the page with variables);
//     SetValue and CurrPage.Caption read "<caption> - <key>" with and without the filter and the page's DataCaptionFields;
//     CurrPage.Caption := '' reads " - R1 ∙ 10000", three spaces read "    - R1 ∙ 10000".
//     No move on the line over no row, before or after New(), changes "LT LPN Lines - 0", also Previous() after New() on an
//     empty table, which returns true; a move from the New() line to a row reads that row's caption.
//   Not measured: a successful SetValue of a key field on a new line or a stored row, a key or table data caption field of
//   another type (Date, Option, Enum, Decimal, Guid, ...), a table data caption field of Code or Integer, two table data
//   caption fields, a caption set anywhere but OnOpenPage, a page extension that sets a property, the page's
//   DataCaptionFields with a filter and no row, New() with a filter on the key or on a page with a data caption property or a
//   caption source, CurrPage.Caption with a filter or DataCaptionFields on a route other than OpenView, a Page variable's run,
//   lookup mode, a value read after New() is filled in.
// BC versions: 27-29

table 82830 "LT LPN Line"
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

table 82831 "LT LPN Code Key"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Description; Text[30]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 82832 "LT LPN Int Key"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Description; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

table 82833 "LT LPN Text Key"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Name; Text[30]) { }
        field(2; Description; Text[30]) { }
    }

    keys
    {
        key(PK; Name) { Clustered = true; }
    }
}

table 82834 "LT LPN Dcf Line"
{
    DataClassification = SystemMetadata;
    DataCaptionFields = Description;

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

page 82835 "LT LPN Lines"
{
    PageType = ListPart;
    SourceTable = "LT LPN Line";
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
                field(Description; Rec.Description) { }
            }
        }
    }
}

page 82836 "LT LPN Code Lines"
{
    PageType = ListPart;
    SourceTable = "LT LPN Code Key";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Code"; Rec."Code") { }
                field(Description; Rec.Description) { }
            }
        }
    }
}

page 82837 "LT LPN Int Lines"
{
    PageType = ListPart;
    SourceTable = "LT LPN Int Key";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Entry No."; Rec."Entry No.") { }
                field(Description; Rec.Description) { }
            }
        }
    }
}

page 82838 "LT LPN Text Lines"
{
    PageType = ListPart;
    SourceTable = "LT LPN Text Key";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(Name; Rec.Name) { }
                field(Description; Rec.Description) { }
            }
        }
    }
}

page 82839 "LT LPN Tdcf Lines"
{
    PageType = ListPart;
    SourceTable = "LT LPN Dcf Line";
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
                field(Description; Rec.Description) { }
            }
        }
    }
}

page 82840 "LT LPN Tdcf Pdcf Lines"
{
    PageType = ListPart;
    SourceTable = "LT LPN Dcf Line";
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
                field(Description; Rec.Description) { }
            }
        }
    }
}

page 82841 "LT LPN Cap Lines"
{
    PageType = ListPart;
    SourceTable = "LT LPN Line";
    Caption = 'LT LPN Own Caption';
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

page 82842 "LT LPN Ml Lines"
{
    PageType = ListPart;
    SourceTable = "LT LPN Line";
    CaptionML = ENU = 'LT LPN Ml Caption';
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

page 82843 "LT LPN Set Lines"
{
    PageType = ListPart;
    SourceTable = "LT LPN Line";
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

    trigger OnOpenPage()
    begin
        CurrPage.Caption := 'LT LPN Set Caption';
    end;
}

page 82844 "LT LPN Dce Lines"
{
    PageType = ListPart;
    SourceTable = "LT LPN Line";
    DataCaptionExpression = Rec.Description;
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
                field(Description; Rec.Description) { }
            }
        }
    }
}

page 82845 "LT LPN DescDcf Lines"
{
    PageType = ListPart;
    SourceTable = "LT LPN Line";
    DataCaptionFields = Description;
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
                field(Description; Rec.Description) { }
            }
        }
    }
}

page 82846 "LT LPN View Lines"
{
    PageType = ListPart;
    SourceTable = "LT LPN Line";
    SourceTableView = where("Doc No." = const('R2'));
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

page 82847 "LT LPN Temp Lines"
{
    PageType = ListPart;
    SourceTable = "LT LPN Line";
    SourceTableTemporary = true;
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

    trigger OnOpenPage()
    begin
        Rec."Doc No." := 'T1';
        Rec."Line No." := 20000;
        Rec.Insert();
        Rec."Line No." := 10000;
        Rec.Insert();
        Rec.FindFirst();
    end;
}

page 82848 "LT LPN Ext Lines"
{
    PageType = ListPart;
    SourceTable = "LT LPN Line";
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

pageextension 82849 "LT LPN Ext Lines Ext" extends "LT LPN Ext Lines"
{
    layout
    {
        addlast(General)
        {
            field(Description; Rec.Description) { ApplicationArea = All; }
        }
    }
}

page 82851 "LT LPN Note Lines"
{
    PageType = ListPart;
    SourceTable = "LT LPN Line";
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
                field(Description; Rec.Description) { }
                field(Note; NoteText) { }
                field(Number; NumberValue) { }
            }
        }
    }

    var
        NoteText: Text[30];
        NumberValue: Integer;
}

page 82852 "LT LPN Fdcf Lines"
{
    PageType = ListPart;
    SourceTable = "LT LPN Line";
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
                field(Description; Rec.Description) { }
            }
        }
    }
}

page 82853 "LT LPN Fdcf Set Lines"
{
    PageType = ListPart;
    SourceTable = "LT LPN Line";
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
                field(Description; Rec.Description) { }
            }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Caption := 'LT LPN Fdcf Set Caption';
    end;
}

page 82854 "LT LPN Blank Lines"
{
    PageType = ListPart;
    SourceTable = "LT LPN Line";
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
                field(Description; Rec.Description) { }
            }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Caption := '';
    end;
}

page 82855 "LT LPN Space Lines"
{
    PageType = ListPart;
    SourceTable = "LT LPN Line";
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
                field(Description; Rec.Description) { }
            }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Caption := '   ';
    end;
}

codeunit 82850 "LT LPN Tests"
{
    Subtype = Test;

    var
        Observer: Codeunit "Probe Observer";

    // The base cell of this file: the ListPart without DataCaptionFields, OpenView, on its first row R1/10000.
    [Test]
    procedure OpenView_Lines_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('open', TryLines(P, 'openview', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Note('close', TryLines(P, 'close', '', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('Row', 'R1/10000');
        Observer.Expect('Caption', 'LT LPN Lines - R1 ∙ 10000');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // OpenEdit.
    [Test]
    procedure OpenEdit_Lines_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('open', TryLines(P, 'openedit', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Note('close', TryLines(P, 'close', '', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('Row', 'R1/10000');
        Observer.Expect('Caption', 'LT LPN Lines - R1 ∙ 10000');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // GoToKey to R2/10000.
    [Test]
    procedure OpenView_Lines_GoToKey_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('open', TryLines(P, 'openview', '', Result), Result);
        Note('gotokey', TryLines(P, 'gotokey', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Note('close', TryLines(P, 'close', '', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('gotokey', 'Yes');
        Observer.Expect('Row', 'R2/10000');
        Observer.Expect('Caption', 'LT LPN Lines - R2 ∙ 10000');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // GoToRecord to R1/20000.
    [Test]
    procedure OpenView_Lines_GoToRecord_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('open', TryLines(P, 'openview', '', Result), Result);
        Note('gotorecord', TryLines(P, 'gotorecord', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Note('close', TryLines(P, 'close', '', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('gotorecord', 'Yes');
        Observer.Expect('Row', 'R1/20000');
        Observer.Expect('Caption', 'LT LPN Lines - R1 ∙ 20000');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Last() to R2/10000.
    [Test]
    procedure OpenView_Lines_Last_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('open', TryLines(P, 'openview', '', Result), Result);
        Note('last', TryLines(P, 'last', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Note('close', TryLines(P, 'close', '', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('last', 'Yes');
        Observer.Expect('Row', 'R2/10000');
        Observer.Expect('Caption', 'LT LPN Lines - R2 ∙ 10000');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Last(), then Previous() to R1/20000.
    [Test]
    procedure OpenView_Lines_LastPrevious_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('open', TryLines(P, 'openview', '', Result), Result);
        Note('last', TryLines(P, 'last', '', Result), Result);
        Note('previous', TryLines(P, 'previous', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Note('close', TryLines(P, 'close', '', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('last', 'Yes');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('Row', 'R1/20000');
        Observer.Expect('Caption', 'LT LPN Lines - R1 ∙ 20000');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A filter no row meets (Doc No. R9).
    [Test]
    procedure OpenView_Lines_FilterNoRow_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('open', TryLines(P, 'openview', '', Result), Result);
        Note('filter', TryLines(P, 'filter', 'R9', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Note('close', TryLines(P, 'close', '', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('filter', '');
        Observer.Expect('Row', '/');
        Observer.Expect('Caption', 'LT LPN Lines');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // OpenNew.
    [Test]
    procedure OpenNew_Lines_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('open', TryLines(P, 'opennew', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Note('close', TryLines(P, 'close', '', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'New - LT LPN Lines - 0');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // OpenEdit, then New().
    [Test]
    procedure OpenEdit_Lines_New_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('open', TryLines(P, 'openedit', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Note('close', TryLines(P, 'close', '', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('new', '');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // OpenEdit, then SetValue on Description of R1/10000; the close saves the row, outside a TryFunction.
    [Test]
    procedure OpenEdit_Lines_SetValue_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('open', TryLines(P, 'openedit', '', Result), Result);
        Note('setvalue', TryLines(P, 'setdesc', 'X1', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        P.Close();
        Observer.Observe('close', '');
        Observer.Expect('open', '');
        Observer.Expect('setvalue', '');
        Observer.Expect('Row', 'R1/10000');
        Observer.Expect('Caption', 'LT LPN Lines - R1 ∙ 10000');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // TestPage.Trap of the static Page.Run(Id, Rec) on R2/10000.
    [Test]
    procedure Trap_PageRun_Lines_Caption()
    var
        Line: Record "LT LPN Line";
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Line.Get('R2', 10000);
        P.Trap();
        Page.Run(Page::"LT LPN Lines", Line);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Note('close', TryLines(P, 'close', '', Result), Result);
        Observer.Expect('Row', 'R2/10000');
        Observer.Expect('Caption', 'LT LPN Lines - R2 ∙ 10000');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A PageHandler of the static Page.Run(Id, Rec) on R2/10000.
    [Test]
    [HandlerFunctions('LinesPageHandler')]
    procedure PageHandler_PageRun_Lines_Caption()
    var
        Line: Record "LT LPN Line";
    begin
        Initialize();
        Line.Get('R2', 10000);
        Page.Run(Page::"LT LPN Lines", Line);
        Observer.Observe('after', '');
        Observer.Expect('h Row', 'R2/10000');
        Observer.Expect('h Caption', 'LT LPN Lines - R2 ∙ 10000');
        Observer.Expect('after', '');
        Observer.Verify();
    end;

    // A ModalPageHandler of the static Page.RunModal(Id, Rec), called as a statement, on R2/10000.
    [Test]
    [HandlerFunctions('LinesModalHandler')]
    procedure ModalHandler_RunModal_Lines_Caption()
    var
        Line: Record "LT LPN Line";
    begin
        Initialize();
        Line.Get('R2', 10000);
        Page.RunModal(Page::"LT LPN Lines", Line);
        Observer.Observe('after', '');
        Observer.Expect('h Row', 'R2/10000');
        Observer.Expect('h Caption', 'LT LPN Lines - R2 ∙ 10000');
        Observer.Expect('after', '');
        Observer.Verify();
    end;

    // A key of one Code field: rows K1 and K2.
    [Test]
    procedure OpenView_CodeKey_Caption()
    var
        P: TestPage "LT LPN Code Lines";
        Result: Text;
    begin
        Initialize();
        Note('open', TryCode(P, 'openview', Result), Result);
        Note('Row', TryCode(P, 'Row', Result), Result);
        Note('Caption', TryCode(P, 'Caption', Result), Result);
        Note('close', TryCode(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('Row', 'K1');
        Observer.Expect('Caption', 'LT LPN Code Lines - K1');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A key of one Code field whose first row is blank: rows '', K1 and K2.
    [Test]
    procedure OpenView_CodeKeyBlank_Caption()
    var
        CodeKey: Record "LT LPN Code Key";
        P: TestPage "LT LPN Code Lines";
        Result: Text;
    begin
        Initialize();
        CodeKey."Code" := '';
        CodeKey.Description := 'C0';
        CodeKey.Insert();
        Note('open', TryCode(P, 'openview', Result), Result);
        Note('Row', TryCode(P, 'Row', Result), Result);
        Note('Caption', TryCode(P, 'Caption', Result), Result);
        Note('close', TryCode(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('Row', '');
        Observer.Expect('Caption', 'LT LPN Code Lines');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A key of one Integer field: rows 12345 and 23456.
    [Test]
    procedure OpenView_IntKey_Caption()
    var
        P: TestPage "LT LPN Int Lines";
        Result: Text;
    begin
        Initialize();
        Note('open', TryInt(P, 'openview', Result), Result);
        Note('Row', TryInt(P, 'Row', Result), Result);
        Note('Caption', TryInt(P, 'Caption', Result), Result);
        Note('close', TryInt(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('Row', '12345');
        Observer.Expect('Caption', 'LT LPN Int Lines - 12345');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A key of one Text field: rows Alpha and Beta.
    [Test]
    procedure OpenView_TextKey_Caption()
    var
        P: TestPage "LT LPN Text Lines";
        Result: Text;
    begin
        Initialize();
        Note('open', TryText(P, 'openview', Result), Result);
        Note('Row', TryText(P, 'Row', Result), Result);
        Note('Caption', TryText(P, 'Caption', Result), Result);
        Note('close', TryText(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('Row', 'Alpha');
        Observer.Expect('Caption', 'LT LPN Text Lines - Alpha');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The table's DataCaptionFields = Description, the page none.
    [Test]
    procedure OpenView_TableDcf_Caption()
    var
        P: TestPage "LT LPN Tdcf Lines";
        Result: Text;
    begin
        Initialize();
        Note('open', TryTdcf(P, 'openview', Result), Result);
        Note('Row', TryTdcf(P, 'Row', Result), Result);
        Note('Caption', TryTdcf(P, 'Caption', Result), Result);
        Note('close', TryTdcf(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('Row', 'R1/10000');
        Observer.Expect('Caption', 'LT LPN Tdcf Lines - D11');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The table's DataCaptionFields = Description and the page's = "Doc No.", filtered to Doc No. R1.
    [Test]
    procedure OpenView_TableDcfPageDcf_FilterR1_Caption()
    var
        P: TestPage "LT LPN Tdcf Pdcf Lines";
        Result: Text;
    begin
        Initialize();
        Note('open', TryTdcfPdcf(P, 'openview', Result), Result);
        Note('filter', TryTdcfPdcf(P, 'filter', Result), Result);
        Note('Row', TryTdcfPdcf(P, 'Row', Result), Result);
        Note('Caption', TryTdcfPdcf(P, 'Caption', Result), Result);
        Note('close', TryTdcfPdcf(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('filter', '');
        Observer.Expect('Row', 'R1/10000');
        Observer.Expect('Caption', 'LT LPN Tdcf Pdcf Lines - D11');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A Caption property.
    [Test]
    procedure OpenView_CaptionProperty_Caption()
    var
        P: TestPage "LT LPN Cap Lines";
        Result: Text;
    begin
        Initialize();
        Note('open', TryCap(P, 'openview', Result), Result);
        Note('Row', TryCap(P, 'Row', Result), Result);
        Note('Caption', TryCap(P, 'Caption', Result), Result);
        Note('close', TryCap(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('Row', 'R1/10000');
        Observer.Expect('Caption', 'LT LPN Own Caption - R1 ∙ 10000');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CaptionML with an ENU text.
    [Test]
    procedure OpenView_CaptionML_Caption()
    var
        P: TestPage "LT LPN Ml Lines";
        Result: Text;
    begin
        Initialize();
        Note('open', TryMl(P, 'openview', Result), Result);
        Note('Row', TryMl(P, 'Row', Result), Result);
        Note('Caption', TryMl(P, 'Caption', Result), Result);
        Note('close', TryMl(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('Row', 'R1/10000');
        Observer.Expect('Caption', 'LT LPN Ml Caption - R1 ∙ 10000');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CurrPage.Caption set in OnOpenPage.
    [Test]
    procedure OpenView_CurrPageCaption_Caption()
    var
        P: TestPage "LT LPN Set Lines";
        Result: Text;
    begin
        Initialize();
        Note('open', TrySet(P, 'openview', Result), Result);
        Note('Row', TrySet(P, 'Row', Result), Result);
        Note('Caption', TrySet(P, 'Caption', Result), Result);
        Note('close', TrySet(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('Row', 'R1/10000');
        Observer.Expect('Caption', 'LT LPN Set Caption - R1 ∙ 10000');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // DataCaptionExpression = Rec.Description, on the first row.
    [Test]
    procedure OpenView_Dce_Caption()
    var
        P: TestPage "LT LPN Dce Lines";
        Result: Text;
    begin
        Initialize();
        Note('open', TryDce(P, 'openview', Result), Result);
        Note('Row', TryDce(P, 'Row', Result), Result);
        Note('Caption', TryDce(P, 'Caption', Result), Result);
        Note('close', TryDce(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('Row', 'R1/10000');
        Observer.Expect('Caption', 'LT LPN Dce Lines - D11');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // DataCaptionExpression = Rec.Description, after Next() to R1/20000.
    [Test]
    procedure OpenView_Dce_Next_Caption()
    var
        P: TestPage "LT LPN Dce Lines";
        Result: Text;
    begin
        Initialize();
        Note('open', TryDce(P, 'openview', Result), Result);
        Note('next', TryDce(P, 'next', Result), Result);
        Note('Row', TryDce(P, 'Row', Result), Result);
        Note('Caption', TryDce(P, 'Caption', Result), Result);
        Note('close', TryDce(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('next', 'Yes');
        Observer.Expect('Row', 'R1/20000');
        Observer.Expect('Caption', 'LT LPN Dce Lines - D12');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The page's DataCaptionFields = Description (outside the key), filtered to Description D12.
    [Test]
    procedure OpenView_DescDcf_FilterD12_Caption()
    var
        P: TestPage "LT LPN DescDcf Lines";
        Result: Text;
    begin
        Initialize();
        Note('open', TryDescDcf(P, 'openview', Result), Result);
        Note('filter', TryDescDcf(P, 'filter', Result), Result);
        Note('Row', TryDescDcf(P, 'Row', Result), Result);
        Note('Caption', TryDescDcf(P, 'Caption', Result), Result);
        Note('close', TryDescDcf(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('filter', '');
        Observer.Expect('Row', 'R1/20000');
        Observer.Expect('Caption', 'LT LPN DescDcf Lines - R1 ∙ 20000');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // SourceTableView where Doc No. = R2.
    [Test]
    procedure OpenView_SourceTableView_Caption()
    var
        P: TestPage "LT LPN View Lines";
        Result: Text;
    begin
        Initialize();
        Note('open', TryView(P, 'openview', Result), Result);
        Note('Row', TryView(P, 'Row', Result), Result);
        Note('Caption', TryView(P, 'Caption', Result), Result);
        Note('close', TryView(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('Row', 'R2/10000');
        Observer.Expect('Caption', 'LT LPN View Lines - R2 ∙ 10000');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A temporary source table, filled with T1/10000 and T1/20000 in OnOpenPage.
    [Test]
    procedure OpenView_TempSource_Caption()
    var
        P: TestPage "LT LPN Temp Lines";
        Result: Text;
    begin
        Initialize();
        Note('open', TryTemp(P, 'openview', Result), Result);
        Note('Row', TryTemp(P, 'Row', Result), Result);
        Note('Caption', TryTemp(P, 'Caption', Result), Result);
        Note('close', TryTemp(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('Row', 'T1/10000');
        Observer.Expect('Caption', 'LT LPN Temp Lines - T1 ∙ 10000');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A page extension of the ListPart that adds a field.
    [Test]
    procedure OpenView_PageExtension_Caption()
    var
        P: TestPage "LT LPN Ext Lines";
        Result: Text;
    begin
        Initialize();
        Note('open', TryExt(P, 'openview', Result), Result);
        Note('Row', TryExt(P, 'Row', Result), Result);
        Note('Caption', TryExt(P, 'Caption', Result), Result);
        Note('close', TryExt(P, 'close', Result), Result);
        Observer.Expect('open', '');
        Observer.Expect('Row', 'R1/10000');
        Observer.Expect('Caption', 'LT LPN Ext Lines - R1 ∙ 10000');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [PageHandler]
    procedure LinesPageHandler(var P: TestPage "LT LPN Lines")
    var
        Result: Text;
    begin
        Note('h Row', TryLines(P, 'Row', '', Result), Result);
        Note('h Caption', TryLines(P, 'Caption', '', Result), Result);
    end;

    [ModalPageHandler]
    procedure LinesModalHandler(var P: TestPage "LT LPN Lines")
    var
        Result: Text;
    begin
        Note('h Row', TryLines(P, 'Row', '', Result), Result);
        Note('h Caption', TryLines(P, 'Caption', '', Result), Result);
    end;

    // New() after OpenEdit over no row.
    [Test]
    procedure OpenEdit_EmptyTable_New_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        EmptyLines();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Note('close', TryLines(P, 'close', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Expect('new', '');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // New() after OpenEdit, a filter on Description that no row meets.
    [Test]
    procedure OpenEdit_NoMatch_New_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('filterdesc', TryLines(P, 'filterdesc', 'NONE', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Note('close', TryLines(P, 'close', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('filterdesc', '');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Expect('new', '');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // New() after OpenEdit over one row.
    [Test]
    procedure OpenEdit_OneRow_New_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        EmptyLines();
        InsertOneLine();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Note('close', TryLines(P, 'close', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('new', '');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // New() from the last row.
    [Test]
    procedure OpenEdit_Last_New_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('last', TryLines(P, 'last', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Note('close', TryLines(P, 'close', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('last', 'Yes');
        Observer.Expect('new', '');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // New() from a middle row.
    [Test]
    procedure OpenEdit_Middle_New_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('gotorecord', TryLines(P, 'gotorecord', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Note('close', TryLines(P, 'close', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('gotorecord', 'Yes');
        Observer.Expect('new', '');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // New() twice.
    [Test]
    procedure OpenEdit_NewTwice_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Note('close', TryLines(P, 'close', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('new', '');
        Observer.Expect('new', '');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // New(), then SetValue on a page variable.
    [Test]
    procedure OpenEdit_New_SetVariable_Caption()
    var
        P: TestPage "LT LPN Note Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryNote(P, 'openedit', '', Result), Result);
        Note('new', TryNote(P, 'new', '', Result), Result);
        Note('setnote', TryNote(P, 'setnote', 'X1', Result), Result);
        Note('Row', TryNote(P, 'Row', '', Result), Result);
        Note('Caption', TryNote(P, 'Caption', '', Result), Result);
        P.Close();
        Observer.Observe('close', '');
        Observer.Expect('openedit', '');
        Observer.Expect('new', '');
        Observer.Expect('setnote', '');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Note Lines - 0');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // New(), then a refused SetValue on an Integer page variable.
    [Test]
    procedure OpenEdit_New_SetVariableRefused_Caption()
    var
        P: TestPage "LT LPN Note Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryNote(P, 'openedit', '', Result), Result);
        Note('new', TryNote(P, 'new', '', Result), Result);
        Note('setnumber', TryNote(P, 'setnumber', 'abc', Result), Result);
        Note('Row', TryNote(P, 'Row', '', Result), Result);
        Note('Caption', TryNote(P, 'Caption', '', Result), Result);
        Note('close', TryNote(P, 'close', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('new', '');
        Observer.Expect('setnumber|text', 'Validation error for Field: Number,  Message = ''Your entry of ''abc'' is not an acceptable value for ''Number''. The value "abc" can''t be evaluated into type Integer.''');
        Observer.Expect('setnumber|code', 'TestValidation');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Note Lines - 0');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // New(), then a refused SetValue on a key field.
    [Test]
    procedure OpenEdit_New_SetLineNoRefused_Caption()
    var
        P: TestPage "LT LPN Note Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryNote(P, 'openedit', '', Result), Result);
        Note('new', TryNote(P, 'new', '', Result), Result);
        Note('setline', TryNote(P, 'setline', 'abc', Result), Result);
        Note('Row', TryNote(P, 'Row', '', Result), Result);
        Note('Caption', TryNote(P, 'Caption', '', Result), Result);
        Note('close', TryNote(P, 'close', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('new', '');
        Observer.Expect('setline|text', 'Validation error for Field: Line No.,  Message = ''Your entry of ''abc'' is not an acceptable value for ''Line No.''. The value "abc" can''t be evaluated into type Integer.''');
        Observer.Expect('setline|code', 'TestValidation');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Note Lines - 0');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // New(), then SetValue on Description.
    [Test]
    procedure OpenEdit_New_SetDescription_Caption()
    var
        P: TestPage "LT LPN Note Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryNote(P, 'openedit', '', Result), Result);
        Note('new', TryNote(P, 'new', '', Result), Result);
        Note('setdesc', TryNote(P, 'setdesc', 'X1', Result), Result);
        Note('Row', TryNote(P, 'Row', '', Result), Result);
        Note('Caption', TryNote(P, 'Caption', '', Result), Result);
        P.Close();
        Observer.Observe('close', '');
        Observer.Expect('openedit', '');
        Observer.Expect('new', '');
        Observer.Expect('setdesc', '');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Note Lines - 0');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // SetValue on a page variable, then New().
    [Test]
    procedure OpenEdit_SetVariable_New_Caption()
    var
        P: TestPage "LT LPN Note Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryNote(P, 'openedit', '', Result), Result);
        Note('setnote', TryNote(P, 'setnote', 'X1', Result), Result);
        Note('new', TryNote(P, 'new', '', Result), Result);
        Note('Row', TryNote(P, 'Row', '', Result), Result);
        Note('Caption', TryNote(P, 'Caption', '', Result), Result);
        Note('close', TryNote(P, 'close', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('setnote', '');
        Observer.Expect('new', '');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Note Lines - 0');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The page's DataCaptionFields and a filter on the key, then SetValue.
    [Test]
    procedure OpenEdit_FdcfFilter_SetValue_Caption()
    var
        P: TestPage "LT LPN Fdcf Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryFdcf(P, 'openedit', '', Result), Result);
        Note('filter', TryFdcf(P, 'filter', 'R1', Result), Result);
        Note('setdesc', TryFdcf(P, 'setdesc', 'X1', Result), Result);
        Note('Row', TryFdcf(P, 'Row', '', Result), Result);
        Note('Caption', TryFdcf(P, 'Caption', '', Result), Result);
        P.Close();
        Observer.Observe('close', '');
        Observer.Expect('openedit', '');
        Observer.Expect('filter', '');
        Observer.Expect('setdesc', '');
        Observer.Expect('Row', 'R1/10000');
        Observer.Expect('Caption', 'LT LPN Fdcf Lines - R1 ∙ 10000');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The page's DataCaptionFields, no filter, then SetValue.
    [Test]
    procedure OpenEdit_Fdcf_SetValue_Caption()
    var
        P: TestPage "LT LPN Fdcf Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryFdcf(P, 'openedit', '', Result), Result);
        Note('setdesc', TryFdcf(P, 'setdesc', 'X1', Result), Result);
        Note('Row', TryFdcf(P, 'Row', '', Result), Result);
        Note('Caption', TryFdcf(P, 'Caption', '', Result), Result);
        P.Close();
        Observer.Observe('close', '');
        Observer.Expect('openedit', '');
        Observer.Expect('setdesc', '');
        Observer.Expect('Row', 'R1/10000');
        Observer.Expect('Caption', 'LT LPN Fdcf Lines - R1 ∙ 10000');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A filter on the key, then SetValue.
    [Test]
    procedure OpenEdit_Filter_SetValue_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('filter', TryLines(P, 'filter', 'R1', Result), Result);
        Note('setdesc', TryLines(P, 'setdesc', 'X1', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        P.Close();
        Observer.Observe('close', '');
        Observer.Expect('openedit', '');
        Observer.Expect('filter', '');
        Observer.Expect('setdesc', '');
        Observer.Expect('Row', 'R1/10000');
        Observer.Expect('Caption', 'LT LPN Lines - R1 ∙ 10000');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // A move, then SetValue.
    [Test]
    procedure OpenEdit_GoToRecord_SetValue_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('gotorecord', TryLines(P, 'gotorecord', '', Result), Result);
        Note('setdesc', TryLines(P, 'setdesc', 'X1', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        P.Close();
        Observer.Observe('close', '');
        Observer.Expect('openedit', '');
        Observer.Expect('gotorecord', 'Yes');
        Observer.Expect('setdesc', '');
        Observer.Expect('Row', 'R1/20000');
        Observer.Expect('Caption', 'LT LPN Lines - R1 ∙ 20000');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // SetValue twice.
    [Test]
    procedure OpenEdit_SetValueTwice_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('setdesc', TryLines(P, 'setdesc', 'X1', Result), Result);
        Note('setdesc', TryLines(P, 'setdesc', 'X2', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        P.Close();
        Observer.Observe('close', '');
        Observer.Expect('openedit', '');
        Observer.Expect('setdesc', '');
        Observer.Expect('setdesc', '');
        Observer.Expect('Row', 'R1/10000');
        Observer.Expect('Caption', 'LT LPN Lines - R1 ∙ 10000');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CurrPage.Caption, the page's DataCaptionFields and a filter on the key.
    [Test]
    procedure OpenView_FdcfFilter_CurrPageCaption_Caption()
    var
        P: TestPage "LT LPN Fdcf Set Lines";
        Result: Text;
    begin
        Initialize();
        Note('openview', TryFdcfSet(P, 'openview', '', Result), Result);
        Note('filter', TryFdcfSet(P, 'filter', 'R1', Result), Result);
        Note('Row', TryFdcfSet(P, 'Row', '', Result), Result);
        Note('Caption', TryFdcfSet(P, 'Caption', '', Result), Result);
        Note('close', TryFdcfSet(P, 'close', '', Result), Result);
        Observer.Expect('openview', '');
        Observer.Expect('filter', '');
        Observer.Expect('Row', 'R1/10000');
        Observer.Expect('Caption', 'LT LPN Fdcf Set Caption - R1 ∙ 10000');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CurrPage.Caption and the page's DataCaptionFields, no filter.
    [Test]
    procedure OpenView_Fdcf_CurrPageCaption_Caption()
    var
        P: TestPage "LT LPN Fdcf Set Lines";
        Result: Text;
    begin
        Initialize();
        Note('openview', TryFdcfSet(P, 'openview', '', Result), Result);
        Note('Row', TryFdcfSet(P, 'Row', '', Result), Result);
        Note('Caption', TryFdcfSet(P, 'Caption', '', Result), Result);
        Note('close', TryFdcfSet(P, 'close', '', Result), Result);
        Observer.Expect('openview', '');
        Observer.Expect('Row', 'R1/10000');
        Observer.Expect('Caption', 'LT LPN Fdcf Set Caption - R1 ∙ 10000');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CurrPage.Caption and a filter on the key.
    [Test]
    procedure OpenView_Filter_CurrPageCaption_Caption()
    var
        P: TestPage "LT LPN Set Lines";
        Result: Text;
    begin
        Initialize();
        Note('openview', TrySetC(P, 'openview', '', Result), Result);
        Note('filter', TrySetC(P, 'filter', 'R1', Result), Result);
        Note('Row', TrySetC(P, 'Row', '', Result), Result);
        Note('Caption', TrySetC(P, 'Caption', '', Result), Result);
        Note('close', TrySetC(P, 'close', '', Result), Result);
        Observer.Expect('openview', '');
        Observer.Expect('filter', '');
        Observer.Expect('Row', 'R1/10000');
        Observer.Expect('Caption', 'LT LPN Set Caption - R1 ∙ 10000');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CurrPage.Caption, then Next().
    [Test]
    procedure OpenView_CurrPageCaption_Next_Caption()
    var
        P: TestPage "LT LPN Set Lines";
        Result: Text;
    begin
        Initialize();
        Note('openview', TrySetC(P, 'openview', '', Result), Result);
        Note('next', TrySetC(P, 'next', '', Result), Result);
        Note('Row', TrySetC(P, 'Row', '', Result), Result);
        Note('Caption', TrySetC(P, 'Caption', '', Result), Result);
        Note('close', TrySetC(P, 'close', '', Result), Result);
        Observer.Expect('openview', '');
        Observer.Expect('next', 'Yes');
        Observer.Expect('Row', 'R1/20000');
        Observer.Expect('Caption', 'LT LPN Set Caption - R1 ∙ 20000');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CurrPage.Caption := ''.
    [Test]
    procedure OpenView_BlankCurrPageCaption_Caption()
    var
        P: TestPage "LT LPN Blank Lines";
        Result: Text;
    begin
        Initialize();
        Note('openview', TryBlank(P, 'openview', '', Result), Result);
        Note('Row', TryBlank(P, 'Row', '', Result), Result);
        Note('Caption', TryBlank(P, 'Caption', '', Result), Result);
        Note('close', TryBlank(P, 'close', '', Result), Result);
        Observer.Expect('openview', '');
        Observer.Expect('Row', 'R1/10000');
        Observer.Expect('Caption', ' - R1 ∙ 10000');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CurrPage.Caption := three spaces.
    [Test]
    procedure OpenView_SpaceCurrPageCaption_Caption()
    var
        P: TestPage "LT LPN Space Lines";
        Result: Text;
    begin
        Initialize();
        Note('openview', TrySpace(P, 'openview', '', Result), Result);
        Note('Row', TrySpace(P, 'Row', '', Result), Result);
        Note('Caption', TrySpace(P, 'Caption', '', Result), Result);
        Note('close', TrySpace(P, 'close', '', Result), Result);
        Observer.Expect('openview', '');
        Observer.Expect('Row', 'R1/10000');
        Observer.Expect('Caption', '    - R1 ∙ 10000');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Lines R1/10000 (D11), R1/20000 (D12) and R2/10000 (D21) in both line tables; K1 and K2; 12345 and 23456; Alpha and Beta.
    // A move over no row (empty table) after OpenEdit, then New().
    [Test]
    procedure OpenEdit_EmptyTable_First_New_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        EmptyLines();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('first', TryLines(P, 'first', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('first', 'No');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Expect('new', '');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_EmptyTable_Last_New_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        EmptyLines();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('last', TryLines(P, 'last', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('last', 'No');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Expect('new', '');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_EmptyTable_Next_New_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        EmptyLines();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('next', TryLines(P, 'next', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('next', 'No');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Expect('new', '');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_EmptyTable_Previous_New_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        EmptyLines();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('previous', TryLines(P, 'previous', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('previous', 'No');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Expect('new', '');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_EmptyTable_GoToKey_New_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        EmptyLines();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('gotokey', TryLines(P, 'gotokey', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('gotokey', 'No');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Expect('new', '');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Verify();
    end;

    // The same over a filter on Description that no row meets.
    [Test]
    procedure OpenEdit_NoMatch_First_New_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('filterdesc', TryLines(P, 'filterdesc', 'NONE', Result), Result);
        Note('first', TryLines(P, 'first', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('filterdesc', '');
        Observer.Expect('first', 'No');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Expect('new', '');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoMatch_Last_New_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('filterdesc', TryLines(P, 'filterdesc', 'NONE', Result), Result);
        Note('last', TryLines(P, 'last', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('filterdesc', '');
        Observer.Expect('last', 'No');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Expect('new', '');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoMatch_Next_New_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('filterdesc', TryLines(P, 'filterdesc', 'NONE', Result), Result);
        Note('next', TryLines(P, 'next', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('filterdesc', '');
        Observer.Expect('next', 'No');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Expect('new', '');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoMatch_Previous_New_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('filterdesc', TryLines(P, 'filterdesc', 'NONE', Result), Result);
        Note('previous', TryLines(P, 'previous', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('filterdesc', '');
        Observer.Expect('previous', 'No');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Expect('new', '');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoMatch_GoToKey_New_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('filterdesc', TryLines(P, 'filterdesc', 'NONE', Result), Result);
        Note('gotokey', TryLines(P, 'gotokey', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('filterdesc', '');
        Observer.Expect('gotokey', 'No');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Expect('new', '');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Verify();
    end;

    // New() over no row, then a move.
    [Test]
    procedure OpenEdit_EmptyTable_New_First_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        EmptyLines();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('first', TryLines(P, 'first', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('new', '');
        Observer.Expect('first', 'No');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_EmptyTable_New_Last_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        EmptyLines();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('last', TryLines(P, 'last', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('new', '');
        Observer.Expect('last', 'No');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_EmptyTable_New_Next_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        EmptyLines();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('next', TryLines(P, 'next', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('new', '');
        Observer.Expect('next', 'No');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_EmptyTable_New_Previous_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        EmptyLines();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('previous', TryLines(P, 'previous', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('new', '');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_EmptyTable_New_GoToKey_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        EmptyLines();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('gotokey', TryLines(P, 'gotokey', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('new', '');
        Observer.Expect('gotokey', 'No');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Verify();
    end;

    // New() from the first row, then a move.
    [Test]
    procedure OpenEdit_New_First_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('first', TryLines(P, 'first', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('new', '');
        Observer.Expect('first', 'Yes');
        Observer.Expect('Row', 'R1/10000');
        Observer.Expect('Caption', 'LT LPN Lines - R1 ∙ 10000');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_New_Last_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('last', TryLines(P, 'last', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('new', '');
        Observer.Expect('last', 'Yes');
        Observer.Expect('Row', 'R2/10000');
        Observer.Expect('Caption', 'LT LPN Lines - R2 ∙ 10000');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_New_Next_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('next', TryLines(P, 'next', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('new', '');
        Observer.Expect('next', 'No');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_New_Previous_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('previous', TryLines(P, 'previous', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('new', '');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('Row', 'R1/10000');
        Observer.Expect('Caption', 'LT LPN Lines - R1 ∙ 10000');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_New_GoToKey_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('gotokey', TryLines(P, 'gotokey', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('new', '');
        Observer.Expect('gotokey', 'No');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Verify();
    end;

    // The other calls that move, over no row.
    [Test]
    procedure OpenEdit_NoMatch_GoToRecord_New_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('filterdesc', TryLines(P, 'filterdesc', 'NONE', Result), Result);
        Note('gotorecord', TryLines(P, 'gotorecord', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('filterdesc', '');
        Observer.Expect('gotorecord', 'No');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Expect('new', '');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoMatch_FindFirstField_New_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('filterdesc', TryLines(P, 'filterdesc', 'NONE', Result), Result);
        Note('findfirst', TryLines(P, 'findfirst', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('filterdesc', '');
        Observer.Expect('findfirst', 'No');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Expect('new', '');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoMatch_FindNextField_New_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('filterdesc', TryLines(P, 'filterdesc', 'NONE', Result), Result);
        Note('findnext', TryLines(P, 'findnext', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('filterdesc', '');
        Observer.Expect('findnext', 'No');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Expect('new', '');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoMatch_FindPreviousField_New_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('filterdesc', TryLines(P, 'filterdesc', 'NONE', Result), Result);
        Note('findprevious', TryLines(P, 'findprevious', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('filterdesc', '');
        Observer.Expect('findprevious', 'No');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Expect('new', '');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Verify();
    end;

    // The same after New() over no row.
    [Test]
    procedure OpenEdit_NoMatch_New_GoToRecord_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('filterdesc', TryLines(P, 'filterdesc', 'NONE', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('gotorecord', TryLines(P, 'gotorecord', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('filterdesc', '');
        Observer.Expect('new', '');
        Observer.Expect('gotorecord', 'No');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoMatch_New_FindFirstField_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('filterdesc', TryLines(P, 'filterdesc', 'NONE', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('findfirst', TryLines(P, 'findfirst', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('filterdesc', '');
        Observer.Expect('new', '');
        Observer.Expect('findfirst', 'No');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoMatch_New_FindNextField_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('filterdesc', TryLines(P, 'filterdesc', 'NONE', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('findnext', TryLines(P, 'findnext', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('filterdesc', '');
        Observer.Expect('new', '');
        Observer.Expect('findnext', 'No');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_NoMatch_New_FindPreviousField_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('filterdesc', TryLines(P, 'filterdesc', 'NONE', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('findprevious', TryLines(P, 'findprevious', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('filterdesc', '');
        Observer.Expect('new', '');
        Observer.Expect('findprevious', 'No');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Verify();
    end;

    // The same after New() from the first row.
    [Test]
    procedure OpenEdit_New_GoToRecord_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('gotorecord', TryLines(P, 'gotorecord', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('new', '');
        Observer.Expect('gotorecord', 'No');
        Observer.Expect('Row', '/0');
        Observer.Expect('Caption', 'LT LPN Lines - 0');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_New_FindFirstField_Caption()
    var
        P: TestPage "LT LPN Lines";
        Result: Text;
    begin
        Initialize();
        Note('openedit', TryLines(P, 'openedit', '', Result), Result);
        Note('new', TryLines(P, 'new', '', Result), Result);
        Note('findfirst', TryLines(P, 'findfirst', '', Result), Result);
        Note('Row', TryLines(P, 'Row', '', Result), Result);
        Note('Caption', TryLines(P, 'Caption', '', Result), Result);
        Observer.Expect('openedit', '');
        Observer.Expect('new', '');
        Observer.Expect('findfirst', 'Yes');
        Observer.Expect('Row', 'R1/10000');
        Observer.Expect('Caption', 'LT LPN Lines - R1 ∙ 10000');
        Observer.Verify();
    end;

    local procedure Initialize()
    var
        Line: Record "LT LPN Line";
        DcfLine: Record "LT LPN Dcf Line";
        CodeKey: Record "LT LPN Code Key";
        IntKey: Record "LT LPN Int Key";
        TextKey: Record "LT LPN Text Key";
    begin
        Line.DeleteAll();
        DcfLine.DeleteAll();
        CodeKey.DeleteAll();
        IntKey.DeleteAll();
        TextKey.DeleteAll();
        InsertLine('R2', 10000, 'D21');
        InsertLine('R1', 20000, 'D12');
        InsertLine('R1', 10000, 'D11');
        CodeKey."Code" := 'K2';
        CodeKey.Description := 'C2';
        CodeKey.Insert();
        CodeKey."Code" := 'K1';
        CodeKey.Description := 'C1';
        CodeKey.Insert();
        IntKey."Entry No." := 23456;
        IntKey.Description := 'I2';
        IntKey.Insert();
        IntKey."Entry No." := 12345;
        IntKey.Description := 'I1';
        IntKey.Insert();
        TextKey.Name := 'Beta';
        TextKey.Description := 'X2';
        TextKey.Insert();
        TextKey.Name := 'Alpha';
        TextKey.Description := 'X1';
        TextKey.Insert();
    end;

    local procedure InsertLine(DocNo: Code[20]; LineNo: Integer; Desc: Text[30])
    var
        Line: Record "LT LPN Line";
        DcfLine: Record "LT LPN Dcf Line";
    begin
        Line."Doc No." := DocNo;
        Line."Line No." := LineNo;
        Line.Description := Desc;
        Line.Insert();
        DcfLine."Doc No." := DocNo;
        DcfLine."Line No." := LineNo;
        DcfLine.Description := Desc;
        DcfLine.Insert();
    end;

    local procedure Note(ObservedName: Text; Read: Boolean; var Result: Text)
    begin
        if Read then
            Observer.Observe(ObservedName, Result)
        else
            Observer.ObserveError(ObservedName);
    end;

    [TryFunction]
    local procedure TryLines(var P: TestPage "LT LPN Lines"; What: Text; Arg: Text; var Result: Text)
    var
        Line: Record "LT LPN Line";
    begin
        Result := '';
        case What of
            'openview':
                P.OpenView();
            'openedit':
                P.OpenEdit();
            'opennew':
                P.OpenNew();
            'new':
                P.New();
            'filter':
                P.Filter.SetFilter("Doc No.", Arg);
            'gotokey':
                Result := Format(P.GoToKey('R2', 10000));
            'gotorecord':
                begin
                    Line.Get('R1', 20000);
                    Result := Format(P.GoToRecord(Line));
                end;
            'last':
                Result := Format(P.Last());
            'previous':
                Result := Format(P.Previous());
            'first':
                Result := Format(P.First());
            'next':
                Result := Format(P.Next());
            'findfirst':
                Result := Format(P.FindFirstField(Description, 'D11'));
            'findnext':
                Result := Format(P.FindNextField(Description, 'D11'));
            'findprevious':
                Result := Format(P.FindPreviousField(Description, 'D11'));
            'setdesc':
                P.Description.SetValue(Arg);
            'filterdesc':
                P.Filter.SetFilter(Description, Arg);
            'Row':
                Result := P."Doc No.".Value() + '/' + P."Line No.".Value();
            'Caption':
                Result := P.Caption();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryCode(var P: TestPage "LT LPN Code Lines"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'openview':
                P.OpenView();
            'Row':
                Result := P."Code".Value();
            'Caption':
                Result := P.Caption();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryInt(var P: TestPage "LT LPN Int Lines"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'openview':
                P.OpenView();
            'Row':
                Result := P."Entry No.".Value();
            'Caption':
                Result := P.Caption();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryText(var P: TestPage "LT LPN Text Lines"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'openview':
                P.OpenView();
            'Row':
                Result := P.Name.Value();
            'Caption':
                Result := P.Caption();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryTdcf(var P: TestPage "LT LPN Tdcf Lines"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'openview':
                P.OpenView();
            'Row':
                Result := P."Doc No.".Value() + '/' + P."Line No.".Value();
            'Caption':
                Result := P.Caption();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryTdcfPdcf(var P: TestPage "LT LPN Tdcf Pdcf Lines"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'openview':
                P.OpenView();
            'filter':
                P.Filter.SetFilter("Doc No.", 'R1');
            'Row':
                Result := P."Doc No.".Value() + '/' + P."Line No.".Value();
            'Caption':
                Result := P.Caption();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryCap(var P: TestPage "LT LPN Cap Lines"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'openview':
                P.OpenView();
            'Row':
                Result := P."Doc No.".Value() + '/' + P."Line No.".Value();
            'Caption':
                Result := P.Caption();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryMl(var P: TestPage "LT LPN Ml Lines"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'openview':
                P.OpenView();
            'Row':
                Result := P."Doc No.".Value() + '/' + P."Line No.".Value();
            'Caption':
                Result := P.Caption();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TrySet(var P: TestPage "LT LPN Set Lines"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'openview':
                P.OpenView();
            'Row':
                Result := P."Doc No.".Value() + '/' + P."Line No.".Value();
            'Caption':
                Result := P.Caption();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryDce(var P: TestPage "LT LPN Dce Lines"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'openview':
                P.OpenView();
            'next':
                Result := Format(P.Next());
            'Row':
                Result := P."Doc No.".Value() + '/' + P."Line No.".Value();
            'Caption':
                Result := P.Caption();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryDescDcf(var P: TestPage "LT LPN DescDcf Lines"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'openview':
                P.OpenView();
            'filter':
                P.Filter.SetFilter(Description, 'D12');
            'Row':
                Result := P."Doc No.".Value() + '/' + P."Line No.".Value();
            'Caption':
                Result := P.Caption();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryView(var P: TestPage "LT LPN View Lines"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'openview':
                P.OpenView();
            'Row':
                Result := P."Doc No.".Value() + '/' + P."Line No.".Value();
            'Caption':
                Result := P.Caption();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryTemp(var P: TestPage "LT LPN Temp Lines"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'openview':
                P.OpenView();
            'Row':
                Result := P."Doc No.".Value() + '/' + P."Line No.".Value();
            'Caption':
                Result := P.Caption();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryExt(var P: TestPage "LT LPN Ext Lines"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'openview':
                P.OpenView();
            'Row':
                Result := P."Doc No.".Value() + '/' + P."Line No.".Value();
            'Caption':
                Result := P.Caption();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryNote(var P: TestPage "LT LPN Note Lines"; What: Text; Arg: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'openview':
                P.OpenView();
            'openedit':
                P.OpenEdit();
            'filter':
                P.Filter.SetFilter("Doc No.", Arg);
            'next':
                Result := Format(P.Next());
            'Row':
                Result := P."Doc No.".Value() + '/' + P."Line No.".Value();
            'Caption':
                Result := P.Caption();
            'close':
                P.Close();
            'new':
                P.New();
            'setnote':
                P.Note.SetValue(Arg);
            'setnumber':
                P.Number.SetValue(Arg);
            'setline':
                P."Line No.".SetValue(Arg);
            'setdesc':
                P.Description.SetValue(Arg);
        end;
    end;

    [TryFunction]
    local procedure TryFdcf(var P: TestPage "LT LPN Fdcf Lines"; What: Text; Arg: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'openview':
                P.OpenView();
            'openedit':
                P.OpenEdit();
            'filter':
                P.Filter.SetFilter("Doc No.", Arg);
            'next':
                Result := Format(P.Next());
            'Row':
                Result := P."Doc No.".Value() + '/' + P."Line No.".Value();
            'Caption':
                Result := P.Caption();
            'close':
                P.Close();
            'setdesc':
                P.Description.SetValue(Arg);
        end;
    end;

    [TryFunction]
    local procedure TryFdcfSet(var P: TestPage "LT LPN Fdcf Set Lines"; What: Text; Arg: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'openview':
                P.OpenView();
            'openedit':
                P.OpenEdit();
            'filter':
                P.Filter.SetFilter("Doc No.", Arg);
            'next':
                Result := Format(P.Next());
            'Row':
                Result := P."Doc No.".Value() + '/' + P."Line No.".Value();
            'Caption':
                Result := P.Caption();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TrySetC(var P: TestPage "LT LPN Set Lines"; What: Text; Arg: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'openview':
                P.OpenView();
            'openedit':
                P.OpenEdit();
            'filter':
                P.Filter.SetFilter("Doc No.", Arg);
            'next':
                Result := Format(P.Next());
            'Row':
                Result := P."Doc No.".Value() + '/' + P."Line No.".Value();
            'Caption':
                Result := P.Caption();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryBlank(var P: TestPage "LT LPN Blank Lines"; What: Text; Arg: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'openview':
                P.OpenView();
            'openedit':
                P.OpenEdit();
            'filter':
                P.Filter.SetFilter("Doc No.", Arg);
            'next':
                Result := Format(P.Next());
            'Row':
                Result := P."Doc No.".Value() + '/' + P."Line No.".Value();
            'Caption':
                Result := P.Caption();
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TrySpace(var P: TestPage "LT LPN Space Lines"; What: Text; Arg: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'openview':
                P.OpenView();
            'openedit':
                P.OpenEdit();
            'filter':
                P.Filter.SetFilter("Doc No.", Arg);
            'next':
                Result := Format(P.Next());
            'Row':
                Result := P."Doc No.".Value() + '/' + P."Line No.".Value();
            'Caption':
                Result := P.Caption();
            'close':
                P.Close();
        end;
    end;

    // InsertLine would insert the data caption table's row again.
    local procedure InsertOneLine()
    var
        Line: Record "LT LPN Line";
    begin
        Line."Doc No." := 'R1';
        Line."Line No." := 10000;
        Line.Description := 'D11';
        Line.Insert();
    end;

    local procedure EmptyLines()
    var
        Line: Record "LT LPN Line";
    begin
        Line.DeleteAll();
    end;
}
