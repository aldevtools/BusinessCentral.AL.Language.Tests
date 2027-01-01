// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160).
// Probe (al-runner issue 6924): the xRec that OnValidate of a part's link fields and the OnNewRecord after it read when the part lands on a new line.
// Area (one test per cell):
// - Land_*: First(), Next() or Last() on the part, right after OpenEdit (Open), after GoToKey (GoToKey) or after Next (Next) on the host, twice; no line at all
//   (NoLines) or one line on the first host row (LineOnFirst); Card and Document host; one link field.
// - Three_*: three link fields, OpenEdit and one GoToKey.
// - Blank_*: host rows '' and 'H2', no lines, GoToKey('H2'); one link field (OneLink), two link fields both blank on the first row (TwoBlank) or one of them
//   (OneOfTwoBlank); Subscriber = a subscriber of OnAfterValidateEvent of "Doc No." validates Descr.
// - Nest_*: Document host. OnValidate of "Doc No." leads to Validate(Descr), OnValidate of Descr leads to Validate(Qty), each step by the table's own trigger
//   (Own) or by a subscriber of OnAfterValidateEvent (Sub). The name gives the two steps in order.
// Log: VT, VS, VN = OnValidate of "Doc Type", "Sub No." and "Doc No.", VD = of Descr, VQ = of Qty, NR = OnNewRecord, AG = OnAfterGetCurrRecord, each with Rec
// and xRec. Rows as type|sub|no|line no.|descr (link lines) or no|line no.|descr|qty (nest lines). "ret=" is what First, Next or Last returned.
// Measured on BC 28.5 (local container). Card and Document hosts log the same. First() and Next() on a part without lines run no trigger and return false.
// The link fields' OnValidate and OnNewRecord read the same xRec: blank when the part never stood on a row, else the stored line it stood on; Last() the same.
// Nest_*: a Validate by the table's own trigger reads the xRec of the OnValidate around it, a Validate by a subscriber reads Rec as it was just before it.
// local object: the triggers of the table and the link of the part are the thing under test.

codeunit 79757 "TBL QXL Log"
{
    SingleInstance = true;

    var
        Lines: List of [Text];
        CurrFirstBy: Text;
        CurrSecondBy: Text;

    procedure Reset()
    begin
        Clear(Lines);
        CurrFirstBy := '';
        CurrSecondBy := '';
    end;

    procedure Step(Name: Text)
    begin
        Lines.Add('#' + Name);
    end;

    procedure Add(Tag: Text; Now: Record "TBL QXL Line"; Before: Record "TBL QXL Line")
    begin
        Lines.Add(Tag + ' r=' + Row(Now) + ' x=' + Row(Before));
    end;

    procedure AddNest(Tag: Text; Now: Record "TBL QXL Nest Line"; Before: Record "TBL QXL Nest Line")
    begin
        Lines.Add(Tag + ' r=' + NestRow(Now) + ' x=' + NestRow(Before));
    end;

    procedure SetNest(FirstBy: Text; SecondBy: Text)
    begin
        CurrFirstBy := FirstBy;
        CurrSecondBy := SecondBy;
    end;

    procedure FirstBy(By: Text): Boolean
    begin
        exit(CurrFirstBy = By);
    end;

    procedure SecondBy(By: Text): Boolean
    begin
        exit(CurrSecondBy = By);
    end;

    procedure Count(): Integer
    begin
        exit(Lines.Count());
    end;

    procedure Line(Index: Integer): Text
    begin
        exit(Lines.Get(Index));
    end;

    local procedure Row(QxlLine: Record "TBL QXL Line"): Text
    begin
        exit(QxlLine."Doc Type" + '|' + QxlLine."Sub No." + '|' + QxlLine."Doc No." + '|' + Format(QxlLine."Line No.", 0, 9) + '|' + QxlLine.Descr);
    end;

    local procedure NestRow(NestLine: Record "TBL QXL Nest Line"): Text
    begin
        exit(NestLine."Doc No." + '|' + Format(NestLine."Line No.", 0, 9) + '|' + NestLine.Descr + '|' + Format(NestLine.Qty, 0, 9));
    end;
}

table 79751 "TBL QXL Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Type; Code[10]) { }
        field(3; "Sub Code"; Code[10]) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

table 79752 "TBL QXL Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Doc Type"; Code[10])
        {
            trigger OnValidate()
            begin
                QxlLog.Add('VT', Rec, xRec);
            end;
        }
        field(2; "Sub No."; Code[10])
        {
            trigger OnValidate()
            begin
                QxlLog.Add('VS', Rec, xRec);
            end;
        }
        field(3; "Doc No."; Code[10])
        {
            trigger OnValidate()
            begin
                QxlLog.Add('VN', Rec, xRec);
            end;
        }
        field(4; "Line No."; Integer) { }
        field(5; Descr; Text[30])
        {
            trigger OnValidate()
            begin
                QxlLog.Add('VD', Rec, xRec);
            end;
        }
    }

    keys
    {
        key(PK; "Doc Type", "Sub No.", "Doc No.", "Line No.") { Clustered = true; }
    }

    var
        QxlLog: Codeunit "TBL QXL Log";
}

codeunit 79759 "TBL QXL Blank Sub"
{
    var
        QxlLog: Codeunit "TBL QXL Log";

    [EventSubscriber(ObjectType::Table, Database::"TBL QXL Line", 'OnAfterValidateEvent', 'Doc No.', false, false)]
    local procedure OnAfterValidateDocNo(var Rec: Record "TBL QXL Line")
    begin
        if QxlLog.FirstBy('Blank') then
            Rec.Validate(Descr, 'N');
    end;
}

table 79753 "TBL QXL Nest Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Doc No."; Code[10])
        {
            trigger OnValidate()
            begin
                QxlLog.AddNest('VN', Rec, xRec);
                if QxlLog.FirstBy('Own') then
                    Validate(Descr, 'N');
            end;
        }
        field(2; "Line No."; Integer) { }
        field(3; Descr; Text[30])
        {
            trigger OnValidate()
            begin
                QxlLog.AddNest('VD', Rec, xRec);
                if QxlLog.SecondBy('Own') then
                    Validate(Qty, 1);
            end;
        }
        field(4; Qty; Integer)
        {
            trigger OnValidate()
            begin
                QxlLog.AddNest('VQ', Rec, xRec);
            end;
        }
    }

    keys
    {
        key(PK; "Doc No.", "Line No.") { Clustered = true; }
    }

    var
        QxlLog: Codeunit "TBL QXL Log";
}

codeunit 79765 "TBL QXL Nest Sub"
{
    var
        QxlLog: Codeunit "TBL QXL Log";

    [EventSubscriber(ObjectType::Table, Database::"TBL QXL Nest Line", 'OnAfterValidateEvent', 'Doc No.', false, false)]
    local procedure OnAfterValidateDocNo(var Rec: Record "TBL QXL Nest Line")
    begin
        if QxlLog.FirstBy('Sub') then
            Rec.Validate(Descr, 'N');
    end;

    [EventSubscriber(ObjectType::Table, Database::"TBL QXL Nest Line", 'OnAfterValidateEvent', 'Descr', false, false)]
    local procedure OnAfterValidateDescr(var Rec: Record "TBL QXL Nest Line")
    begin
        if QxlLog.SecondBy('Sub') then
            Rec.Validate(Qty, 1);
    end;
}

page 79750 "TBL QXL Lines"
{
    PageType = ListPart;
    SourceTable = "TBL QXL Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(DescrF; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        QxlLog.Add('NR', Rec, xRec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        QxlLog.Add('AG', Rec, xRec);
    end;

    var
        QxlLog: Codeunit "TBL QXL Log";
}

page 79758 "TBL QXL Nest Lines"
{
    PageType = ListPart;
    SourceTable = "TBL QXL Nest Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(DescrF; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        QxlLog.AddNest('NR', Rec, xRec);
    end;

    var
        QxlLog: Codeunit "TBL QXL Log";
}

page 79751 "TBL QXL One Card"
{
    PageType = Card;
    SourceTable = "TBL QXL Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(CodeF; Rec.Code) { ApplicationArea = All; }
            }
            part(Lines; "TBL QXL Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field(Code);
            }
        }
    }
}

page 79752 "TBL QXL One Doc"
{
    PageType = Document;
    SourceTable = "TBL QXL Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(CodeF; Rec.Code) { ApplicationArea = All; }
            }
            part(Lines; "TBL QXL Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field(Code);
            }
        }
    }
}

page 79753 "TBL QXL Two Card"
{
    PageType = Card;
    SourceTable = "TBL QXL Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(CodeF; Rec.Code) { ApplicationArea = All; }
            }
            part(Lines; "TBL QXL Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Doc Type" = field(Type), "Doc No." = field(Code);
            }
        }
    }
}

page 79754 "TBL QXL Two Doc"
{
    PageType = Document;
    SourceTable = "TBL QXL Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(CodeF; Rec.Code) { ApplicationArea = All; }
            }
            part(Lines; "TBL QXL Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Doc Type" = field(Type), "Doc No." = field(Code);
            }
        }
    }
}

page 79755 "TBL QXL Three Card"
{
    PageType = Card;
    SourceTable = "TBL QXL Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(CodeF; Rec.Code) { ApplicationArea = All; }
            }
            part(Lines; "TBL QXL Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Doc Type" = field(Type), "Sub No." = field("Sub Code"), "Doc No." = field(Code);
            }
        }
    }
}

page 79756 "TBL QXL Three Doc"
{
    PageType = Document;
    SourceTable = "TBL QXL Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(CodeF; Rec.Code) { ApplicationArea = All; }
            }
            part(Lines; "TBL QXL Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Doc Type" = field(Type), "Sub No." = field("Sub Code"), "Doc No." = field(Code);
            }
        }
    }
}

page 79759 "TBL QXL Nest Doc"
{
    PageType = Document;
    SourceTable = "TBL QXL Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(CodeF; Rec.Code) { ApplicationArea = All; }
            }
            part(Lines; "TBL QXL Nest Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Doc No." = field(Code);
            }
        }
    }
}

codeunit 79758 "TBL QXL Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        QxlLog: Codeunit "TBL QXL Log";
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure Land_Last_NoLines_Open_Card()
    var
        Host: TestPage "TBL QXL One Card";
    begin
        Initialize(false);
        Host.OpenEdit();
        QxlLog.Step('last');
        QxlLog.Step('ret=' + Format(Host.Lines.Last(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l2', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l3', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l4', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l5', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l6', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l7', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l8', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l9', '#last');
        Observer.Expect('l10', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l11', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l12', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l13', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l14', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l15', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l16', '#ret=false');
        Observer.Verify();
    end;

    [Test]
    procedure Land_Last_NoLines_Open_Doc()
    var
        Host: TestPage "TBL QXL One Doc";
    begin
        Initialize(false);
        Host.OpenEdit();
        QxlLog.Step('last');
        QxlLog.Step('ret=' + Format(Host.Lines.Last(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l2', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l3', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l4', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l5', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l6', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l7', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l8', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l9', '#last');
        Observer.Expect('l10', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l11', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l12', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l13', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l14', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l15', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l16', '#ret=false');
        Observer.Verify();
    end;

    [Test]
    procedure Land_Last_NoLines_GoToKey_Card()
    var
        Host: TestPage "TBL QXL One Card";
    begin
        Initialize(false);
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        QxlLog.Step('H3');
        Host.GoToKey('H3');
        QxlLog.Step('last');
        QxlLog.Step('ret=' + Format(Host.Lines.Last(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l2', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l3', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l4', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l5', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l6', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l7', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l8', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l9', '#H2');
        Observer.Expect('l10', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l11', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l12', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l13', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l14', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l15', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l16', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l17', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l18', '#H3');
        Observer.Expect('l19', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l20', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l21', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l22', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l23', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l24', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l25', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l26', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l27', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l28', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l29', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l30', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l31', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l32', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l33', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l34', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l35', 'VN r=||H3|0| x=|||0|');
        Observer.Expect('l36', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l37', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l38', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l39', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l40', 'VN r=||H3|0| x=|||0|');
        Observer.Expect('l41', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l42', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l43', '#last');
        Observer.Expect('l44', 'VN r=||H3|0| x=|||0|');
        Observer.Expect('l45', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l46', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l47', 'VN r=||H3|0| x=|||0|');
        Observer.Expect('l48', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l49', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l50', '#ret=false');
        Observer.Verify();
    end;

    [Test]
    procedure Land_Last_NoLines_GoToKey_Doc()
    var
        Host: TestPage "TBL QXL One Doc";
    begin
        Initialize(false);
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        QxlLog.Step('H3');
        Host.GoToKey('H3');
        QxlLog.Step('last');
        QxlLog.Step('ret=' + Format(Host.Lines.Last(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l2', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l3', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l4', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l5', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l6', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l7', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l8', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l9', '#H2');
        Observer.Expect('l10', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l11', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l12', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l13', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l14', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l15', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l16', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l17', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l18', '#H3');
        Observer.Expect('l19', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l20', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l21', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l22', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l23', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l24', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l25', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l26', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l27', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l28', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l29', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l30', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l31', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l32', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l33', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l34', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l35', 'VN r=||H3|0| x=|||0|');
        Observer.Expect('l36', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l37', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l38', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l39', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l40', 'VN r=||H3|0| x=|||0|');
        Observer.Expect('l41', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l42', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l43', '#last');
        Observer.Expect('l44', 'VN r=||H3|0| x=|||0|');
        Observer.Expect('l45', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l46', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l47', 'VN r=||H3|0| x=|||0|');
        Observer.Expect('l48', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l49', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l50', '#ret=false');
        Observer.Verify();
    end;

    [Test]
    procedure Land_Last_NoLines_Next_Card()
    var
        Host: TestPage "TBL QXL One Card";
    begin
        Initialize(false);
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.Next();
        QxlLog.Step('H3');
        Host.Next();
        QxlLog.Step('last');
        QxlLog.Step('ret=' + Format(Host.Lines.Last(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l2', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l3', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l4', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l5', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l6', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l7', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l8', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l9', '#H2');
        Observer.Expect('l10', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l11', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l12', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l13', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l14', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l15', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l16', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l17', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l18', '#H3');
        Observer.Expect('l19', 'VN r=||H3|0| x=|||0|');
        Observer.Expect('l20', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l21', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l22', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l23', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l24', 'VN r=||H3|0| x=|||0|');
        Observer.Expect('l25', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l26', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l27', '#last');
        Observer.Expect('l28', 'VN r=||H3|0| x=|||0|');
        Observer.Expect('l29', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l30', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l31', 'VN r=||H3|0| x=|||0|');
        Observer.Expect('l32', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l33', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l34', '#ret=false');
        Observer.Verify();
    end;

    [Test]
    procedure Land_Last_NoLines_Next_Doc()
    var
        Host: TestPage "TBL QXL One Doc";
    begin
        Initialize(false);
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.Next();
        QxlLog.Step('H3');
        Host.Next();
        QxlLog.Step('last');
        QxlLog.Step('ret=' + Format(Host.Lines.Last(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l2', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l3', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l4', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l5', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l6', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l7', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l8', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l9', '#H2');
        Observer.Expect('l10', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l11', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l12', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l13', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l14', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l15', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l16', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l17', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l18', '#H3');
        Observer.Expect('l19', 'VN r=||H3|0| x=|||0|');
        Observer.Expect('l20', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l21', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l22', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l23', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l24', 'VN r=||H3|0| x=|||0|');
        Observer.Expect('l25', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l26', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l27', '#last');
        Observer.Expect('l28', 'VN r=||H3|0| x=|||0|');
        Observer.Expect('l29', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l30', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l31', 'VN r=||H3|0| x=|||0|');
        Observer.Expect('l32', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l33', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l34', '#ret=false');
        Observer.Verify();
    end;

    [Test]
    procedure Land_Last_LineOnFirst_Open_Card()
    var
        Host: TestPage "TBL QXL One Card";
    begin
        Initialize(true);
        Host.OpenEdit();
        QxlLog.Step('last');
        QxlLog.Step('ret=' + Format(Host.Lines.Last(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'AG r=T1|S1|H1|10000|A x=||H1|0|');
        Observer.Expect('l2', '#last');
        Observer.Expect('l3', 'VN r=||H1|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l4', 'NR r=||H1|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l5', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l6', 'AG r=T1|S1|H1|10000|A x=T1|S1|H1|10000|A');
        Observer.Expect('l7', '#ret=true');
        Observer.Verify();
    end;

    [Test]
    procedure Land_Last_LineOnFirst_Open_Doc()
    var
        Host: TestPage "TBL QXL One Doc";
    begin
        Initialize(true);
        Host.OpenEdit();
        QxlLog.Step('last');
        QxlLog.Step('ret=' + Format(Host.Lines.Last(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'AG r=T1|S1|H1|10000|A x=||H1|0|');
        Observer.Expect('l2', '#last');
        Observer.Expect('l3', 'VN r=||H1|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l4', 'NR r=||H1|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l5', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l6', 'AG r=T1|S1|H1|10000|A x=T1|S1|H1|10000|A');
        Observer.Expect('l7', '#ret=true');
        Observer.Verify();
    end;

    [Test]
    procedure Land_Last_LineOnFirst_GoToKey_Card()
    var
        Host: TestPage "TBL QXL One Card";
    begin
        Initialize(true);
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        QxlLog.Step('H3');
        Host.GoToKey('H3');
        QxlLog.Step('last');
        QxlLog.Step('ret=' + Format(Host.Lines.Last(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'AG r=T1|S1|H1|10000|A x=||H1|0|');
        Observer.Expect('l2', '#H2');
        Observer.Expect('l3', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l4', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l5', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l6', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l7', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l8', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l9', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l10', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l11', '#H3');
        Observer.Expect('l12', 'AG r=T1|S1|H1|10000|A x=T1|S1|H1|10000|A');
        Observer.Expect('l13', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l14', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l15', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l16', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l17', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l18', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l19', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l20', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l21', 'VN r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l22', 'NR r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l23', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l24', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l25', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l26', 'VN r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l27', 'NR r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l28', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l29', '#last');
        Observer.Expect('l30', 'VN r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l31', 'NR r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l32', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l33', 'VN r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l34', 'NR r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l35', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l36', '#ret=false');
        Observer.Verify();
    end;

    [Test]
    procedure Land_Last_LineOnFirst_GoToKey_Doc()
    var
        Host: TestPage "TBL QXL One Doc";
    begin
        Initialize(true);
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        QxlLog.Step('H3');
        Host.GoToKey('H3');
        QxlLog.Step('last');
        QxlLog.Step('ret=' + Format(Host.Lines.Last(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'AG r=T1|S1|H1|10000|A x=||H1|0|');
        Observer.Expect('l2', '#H2');
        Observer.Expect('l3', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l4', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l5', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l6', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l7', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l8', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l9', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l10', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l11', '#H3');
        Observer.Expect('l12', 'AG r=T1|S1|H1|10000|A x=T1|S1|H1|10000|A');
        Observer.Expect('l13', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l14', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l15', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l16', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l17', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l18', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l19', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l20', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l21', 'VN r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l22', 'NR r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l23', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l24', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l25', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l26', 'VN r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l27', 'NR r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l28', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l29', '#last');
        Observer.Expect('l30', 'VN r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l31', 'NR r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l32', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l33', 'VN r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l34', 'NR r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l35', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l36', '#ret=false');
        Observer.Verify();
    end;

    [Test]
    procedure Land_Last_LineOnFirst_Next_Card()
    var
        Host: TestPage "TBL QXL One Card";
    begin
        Initialize(true);
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.Next();
        QxlLog.Step('H3');
        Host.Next();
        QxlLog.Step('last');
        QxlLog.Step('ret=' + Format(Host.Lines.Last(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'AG r=T1|S1|H1|10000|A x=||H1|0|');
        Observer.Expect('l2', '#H2');
        Observer.Expect('l3', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l4', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l5', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l6', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l7', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l8', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l9', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l10', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l11', '#H3');
        Observer.Expect('l12', 'VN r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l13', 'NR r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l14', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l15', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l16', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l17', 'VN r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l18', 'NR r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l19', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l20', '#last');
        Observer.Expect('l21', 'VN r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l22', 'NR r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l23', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l24', 'VN r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l25', 'NR r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l26', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l27', '#ret=false');
        Observer.Verify();
    end;

    [Test]
    procedure Land_Last_LineOnFirst_Next_Doc()
    var
        Host: TestPage "TBL QXL One Doc";
    begin
        Initialize(true);
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.Next();
        QxlLog.Step('H3');
        Host.Next();
        QxlLog.Step('last');
        QxlLog.Step('ret=' + Format(Host.Lines.Last(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'AG r=T1|S1|H1|10000|A x=||H1|0|');
        Observer.Expect('l2', '#H2');
        Observer.Expect('l3', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l4', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l5', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l6', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l7', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l8', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l9', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l10', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l11', '#H3');
        Observer.Expect('l12', 'VN r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l13', 'NR r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l14', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l15', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l16', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l17', 'VN r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l18', 'NR r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l19', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l20', '#last');
        Observer.Expect('l21', 'VN r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l22', 'NR r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l23', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l24', 'VN r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l25', 'NR r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l26', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l27', '#ret=false');
        Observer.Verify();
    end;

    [Test]
    procedure Land_First_NoLines_Open_Card()
    var
        Host: TestPage "TBL QXL One Card";
    begin
        Initialize(false);
        Host.OpenEdit();
        QxlLog.Step('first');
        QxlLog.Step('ret=' + Format(Host.Lines.First(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l2', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l3', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l4', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l5', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l6', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l7', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l8', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l9', '#first');
        Observer.Expect('l10', '#ret=false');
        Observer.Verify();
    end;

    [Test]
    procedure Land_First_NoLines_Open_Doc()
    var
        Host: TestPage "TBL QXL One Doc";
    begin
        Initialize(false);
        Host.OpenEdit();
        QxlLog.Step('first');
        QxlLog.Step('ret=' + Format(Host.Lines.First(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l2', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l3', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l4', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l5', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l6', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l7', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l8', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l9', '#first');
        Observer.Expect('l10', '#ret=false');
        Observer.Verify();
    end;

    [Test]
    procedure Land_First_NoLines_GoToKey_Card()
    var
        Host: TestPage "TBL QXL One Card";
    begin
        Initialize(false);
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        QxlLog.Step('H3');
        Host.GoToKey('H3');
        QxlLog.Step('first');
        QxlLog.Step('ret=' + Format(Host.Lines.First(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l2', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l3', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l4', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l5', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l6', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l7', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l8', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l9', '#H2');
        Observer.Expect('l10', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l11', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l12', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l13', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l14', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l15', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l16', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l17', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l18', '#H3');
        Observer.Expect('l19', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l20', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l21', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l22', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l23', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l24', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l25', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l26', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l27', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l28', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l29', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l30', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l31', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l32', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l33', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l34', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l35', 'VN r=||H3|0| x=|||0|');
        Observer.Expect('l36', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l37', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l38', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l39', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l40', 'VN r=||H3|0| x=|||0|');
        Observer.Expect('l41', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l42', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l43', '#first');
        Observer.Expect('l44', '#ret=false');
        Observer.Verify();
    end;

    [Test]
    procedure Land_First_NoLines_GoToKey_Doc()
    var
        Host: TestPage "TBL QXL One Doc";
    begin
        Initialize(false);
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        QxlLog.Step('H3');
        Host.GoToKey('H3');
        QxlLog.Step('first');
        QxlLog.Step('ret=' + Format(Host.Lines.First(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l2', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l3', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l4', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l5', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l6', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l7', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l8', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l9', '#H2');
        Observer.Expect('l10', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l11', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l12', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l13', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l14', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l15', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l16', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l17', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l18', '#H3');
        Observer.Expect('l19', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l20', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l21', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l22', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l23', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l24', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l25', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l26', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l27', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l28', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l29', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l30', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l31', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l32', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l33', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l34', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l35', 'VN r=||H3|0| x=|||0|');
        Observer.Expect('l36', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l37', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l38', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l39', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l40', 'VN r=||H3|0| x=|||0|');
        Observer.Expect('l41', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l42', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l43', '#first');
        Observer.Expect('l44', '#ret=false');
        Observer.Verify();
    end;

    [Test]
    procedure Land_First_NoLines_Next_Card()
    var
        Host: TestPage "TBL QXL One Card";
    begin
        Initialize(false);
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.Next();
        QxlLog.Step('H3');
        Host.Next();
        QxlLog.Step('first');
        QxlLog.Step('ret=' + Format(Host.Lines.First(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l2', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l3', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l4', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l5', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l6', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l7', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l8', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l9', '#H2');
        Observer.Expect('l10', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l11', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l12', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l13', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l14', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l15', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l16', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l17', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l18', '#H3');
        Observer.Expect('l19', 'VN r=||H3|0| x=|||0|');
        Observer.Expect('l20', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l21', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l22', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l23', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l24', 'VN r=||H3|0| x=|||0|');
        Observer.Expect('l25', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l26', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l27', '#first');
        Observer.Expect('l28', '#ret=false');
        Observer.Verify();
    end;

    [Test]
    procedure Land_First_NoLines_Next_Doc()
    var
        Host: TestPage "TBL QXL One Doc";
    begin
        Initialize(false);
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.Next();
        QxlLog.Step('H3');
        Host.Next();
        QxlLog.Step('first');
        QxlLog.Step('ret=' + Format(Host.Lines.First(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l2', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l3', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l4', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l5', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l6', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l7', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l8', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l9', '#H2');
        Observer.Expect('l10', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l11', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l12', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l13', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l14', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l15', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l16', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l17', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l18', '#H3');
        Observer.Expect('l19', 'VN r=||H3|0| x=|||0|');
        Observer.Expect('l20', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l21', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l22', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l23', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l24', 'VN r=||H3|0| x=|||0|');
        Observer.Expect('l25', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l26', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l27', '#first');
        Observer.Expect('l28', '#ret=false');
        Observer.Verify();
    end;

    [Test]
    procedure Land_First_LineOnFirst_Open_Card()
    var
        Host: TestPage "TBL QXL One Card";
    begin
        Initialize(true);
        Host.OpenEdit();
        QxlLog.Step('first');
        QxlLog.Step('ret=' + Format(Host.Lines.First(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'AG r=T1|S1|H1|10000|A x=||H1|0|');
        Observer.Expect('l2', '#first');
        Observer.Expect('l3', '#ret=true');
        Observer.Verify();
    end;

    [Test]
    procedure Land_First_LineOnFirst_Open_Doc()
    var
        Host: TestPage "TBL QXL One Doc";
    begin
        Initialize(true);
        Host.OpenEdit();
        QxlLog.Step('first');
        QxlLog.Step('ret=' + Format(Host.Lines.First(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'AG r=T1|S1|H1|10000|A x=||H1|0|');
        Observer.Expect('l2', '#first');
        Observer.Expect('l3', '#ret=true');
        Observer.Verify();
    end;

    [Test]
    procedure Land_First_LineOnFirst_GoToKey_Card()
    var
        Host: TestPage "TBL QXL One Card";
    begin
        Initialize(true);
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        QxlLog.Step('H3');
        Host.GoToKey('H3');
        QxlLog.Step('first');
        QxlLog.Step('ret=' + Format(Host.Lines.First(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'AG r=T1|S1|H1|10000|A x=||H1|0|');
        Observer.Expect('l2', '#H2');
        Observer.Expect('l3', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l4', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l5', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l6', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l7', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l8', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l9', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l10', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l11', '#H3');
        Observer.Expect('l12', 'AG r=T1|S1|H1|10000|A x=T1|S1|H1|10000|A');
        Observer.Expect('l13', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l14', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l15', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l16', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l17', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l18', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l19', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l20', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l21', 'VN r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l22', 'NR r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l23', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l24', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l25', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l26', 'VN r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l27', 'NR r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l28', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l29', '#first');
        Observer.Expect('l30', '#ret=false');
        Observer.Verify();
    end;

    [Test]
    procedure Land_First_LineOnFirst_GoToKey_Doc()
    var
        Host: TestPage "TBL QXL One Doc";
    begin
        Initialize(true);
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        QxlLog.Step('H3');
        Host.GoToKey('H3');
        QxlLog.Step('first');
        QxlLog.Step('ret=' + Format(Host.Lines.First(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'AG r=T1|S1|H1|10000|A x=||H1|0|');
        Observer.Expect('l2', '#H2');
        Observer.Expect('l3', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l4', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l5', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l6', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l7', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l8', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l9', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l10', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l11', '#H3');
        Observer.Expect('l12', 'AG r=T1|S1|H1|10000|A x=T1|S1|H1|10000|A');
        Observer.Expect('l13', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l14', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l15', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l16', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l17', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l18', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l19', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l20', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l21', 'VN r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l22', 'NR r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l23', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l24', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l25', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l26', 'VN r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l27', 'NR r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l28', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l29', '#first');
        Observer.Expect('l30', '#ret=false');
        Observer.Verify();
    end;

    [Test]
    procedure Land_First_LineOnFirst_Next_Card()
    var
        Host: TestPage "TBL QXL One Card";
    begin
        Initialize(true);
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.Next();
        QxlLog.Step('H3');
        Host.Next();
        QxlLog.Step('first');
        QxlLog.Step('ret=' + Format(Host.Lines.First(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'AG r=T1|S1|H1|10000|A x=||H1|0|');
        Observer.Expect('l2', '#H2');
        Observer.Expect('l3', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l4', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l5', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l6', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l7', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l8', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l9', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l10', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l11', '#H3');
        Observer.Expect('l12', 'VN r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l13', 'NR r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l14', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l15', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l16', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l17', 'VN r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l18', 'NR r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l19', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l20', '#first');
        Observer.Expect('l21', '#ret=false');
        Observer.Verify();
    end;

    [Test]
    procedure Land_First_LineOnFirst_Next_Doc()
    var
        Host: TestPage "TBL QXL One Doc";
    begin
        Initialize(true);
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.Next();
        QxlLog.Step('H3');
        Host.Next();
        QxlLog.Step('first');
        QxlLog.Step('ret=' + Format(Host.Lines.First(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'AG r=T1|S1|H1|10000|A x=||H1|0|');
        Observer.Expect('l2', '#H2');
        Observer.Expect('l3', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l4', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l5', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l6', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l7', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l8', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l9', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l10', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l11', '#H3');
        Observer.Expect('l12', 'VN r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l13', 'NR r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l14', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l15', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l16', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l17', 'VN r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l18', 'NR r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l19', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l20', '#first');
        Observer.Expect('l21', '#ret=false');
        Observer.Verify();
    end;

    [Test]
    procedure Land_Next_NoLines_Open_Card()
    var
        Host: TestPage "TBL QXL One Card";
    begin
        Initialize(false);
        Host.OpenEdit();
        QxlLog.Step('next');
        QxlLog.Step('ret=' + Format(Host.Lines.Next(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l2', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l3', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l4', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l5', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l6', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l7', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l8', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l9', '#next');
        Observer.Expect('l10', '#ret=false');
        Observer.Verify();
    end;

    [Test]
    procedure Land_Next_NoLines_Open_Doc()
    var
        Host: TestPage "TBL QXL One Doc";
    begin
        Initialize(false);
        Host.OpenEdit();
        QxlLog.Step('next');
        QxlLog.Step('ret=' + Format(Host.Lines.Next(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l2', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l3', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l4', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l5', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l6', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l7', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l8', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l9', '#next');
        Observer.Expect('l10', '#ret=false');
        Observer.Verify();
    end;

    [Test]
    procedure Land_Next_NoLines_GoToKey_Card()
    var
        Host: TestPage "TBL QXL One Card";
    begin
        Initialize(false);
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        QxlLog.Step('H3');
        Host.GoToKey('H3');
        QxlLog.Step('next');
        QxlLog.Step('ret=' + Format(Host.Lines.Next(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l2', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l3', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l4', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l5', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l6', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l7', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l8', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l9', '#H2');
        Observer.Expect('l10', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l11', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l12', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l13', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l14', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l15', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l16', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l17', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l18', '#H3');
        Observer.Expect('l19', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l20', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l21', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l22', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l23', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l24', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l25', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l26', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l27', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l28', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l29', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l30', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l31', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l32', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l33', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l34', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l35', 'VN r=||H3|0| x=|||0|');
        Observer.Expect('l36', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l37', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l38', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l39', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l40', 'VN r=||H3|0| x=|||0|');
        Observer.Expect('l41', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l42', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l43', '#next');
        Observer.Expect('l44', '#ret=false');
        Observer.Verify();
    end;

    [Test]
    procedure Land_Next_NoLines_GoToKey_Doc()
    var
        Host: TestPage "TBL QXL One Doc";
    begin
        Initialize(false);
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        QxlLog.Step('H3');
        Host.GoToKey('H3');
        QxlLog.Step('next');
        QxlLog.Step('ret=' + Format(Host.Lines.Next(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l2', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l3', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l4', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l5', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l6', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l7', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l8', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l9', '#H2');
        Observer.Expect('l10', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l11', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l12', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l13', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l14', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l15', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l16', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l17', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l18', '#H3');
        Observer.Expect('l19', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l20', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l21', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l22', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l23', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l24', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l25', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l26', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l27', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l28', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l29', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l30', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l31', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l32', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l33', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l34', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l35', 'VN r=||H3|0| x=|||0|');
        Observer.Expect('l36', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l37', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l38', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l39', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l40', 'VN r=||H3|0| x=|||0|');
        Observer.Expect('l41', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l42', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l43', '#next');
        Observer.Expect('l44', '#ret=false');
        Observer.Verify();
    end;

    [Test]
    procedure Land_Next_NoLines_Next_Card()
    var
        Host: TestPage "TBL QXL One Card";
    begin
        Initialize(false);
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.Next();
        QxlLog.Step('H3');
        Host.Next();
        QxlLog.Step('next');
        QxlLog.Step('ret=' + Format(Host.Lines.Next(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l2', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l3', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l4', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l5', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l6', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l7', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l8', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l9', '#H2');
        Observer.Expect('l10', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l11', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l12', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l13', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l14', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l15', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l16', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l17', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l18', '#H3');
        Observer.Expect('l19', 'VN r=||H3|0| x=|||0|');
        Observer.Expect('l20', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l21', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l22', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l23', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l24', 'VN r=||H3|0| x=|||0|');
        Observer.Expect('l25', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l26', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l27', '#next');
        Observer.Expect('l28', '#ret=false');
        Observer.Verify();
    end;

    [Test]
    procedure Land_Next_NoLines_Next_Doc()
    var
        Host: TestPage "TBL QXL One Doc";
    begin
        Initialize(false);
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.Next();
        QxlLog.Step('H3');
        Host.Next();
        QxlLog.Step('next');
        QxlLog.Step('ret=' + Format(Host.Lines.Next(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l2', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l3', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l4', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l5', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l6', 'VN r=||H1|0| x=|||0|');
        Observer.Expect('l7', 'NR r=||H1|0| x=|||0|');
        Observer.Expect('l8', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l9', '#H2');
        Observer.Expect('l10', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l11', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l12', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l13', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l14', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l15', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l16', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l17', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l18', '#H3');
        Observer.Expect('l19', 'VN r=||H3|0| x=|||0|');
        Observer.Expect('l20', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l21', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l22', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l23', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l24', 'VN r=||H3|0| x=|||0|');
        Observer.Expect('l25', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l26', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l27', '#next');
        Observer.Expect('l28', '#ret=false');
        Observer.Verify();
    end;

    [Test]
    procedure Land_Next_LineOnFirst_Open_Card()
    var
        Host: TestPage "TBL QXL One Card";
    begin
        Initialize(true);
        Host.OpenEdit();
        QxlLog.Step('next');
        QxlLog.Step('ret=' + Format(Host.Lines.Next(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'AG r=T1|S1|H1|10000|A x=||H1|0|');
        Observer.Expect('l2', '#next');
        Observer.Expect('l3', 'VN r=||H1|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l4', 'NR r=||H1|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l5', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l6', '#ret=true');
        Observer.Verify();
    end;

    [Test]
    procedure Land_Next_LineOnFirst_Open_Doc()
    var
        Host: TestPage "TBL QXL One Doc";
    begin
        Initialize(true);
        Host.OpenEdit();
        QxlLog.Step('next');
        QxlLog.Step('ret=' + Format(Host.Lines.Next(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'AG r=T1|S1|H1|10000|A x=||H1|0|');
        Observer.Expect('l2', '#next');
        Observer.Expect('l3', 'VN r=||H1|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l4', 'NR r=||H1|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l5', 'AG r=||H1|0| x=||H1|0|');
        Observer.Expect('l6', '#ret=true');
        Observer.Verify();
    end;

    [Test]
    procedure Land_Next_LineOnFirst_GoToKey_Card()
    var
        Host: TestPage "TBL QXL One Card";
    begin
        Initialize(true);
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        QxlLog.Step('H3');
        Host.GoToKey('H3');
        QxlLog.Step('next');
        QxlLog.Step('ret=' + Format(Host.Lines.Next(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'AG r=T1|S1|H1|10000|A x=||H1|0|');
        Observer.Expect('l2', '#H2');
        Observer.Expect('l3', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l4', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l5', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l6', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l7', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l8', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l9', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l10', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l11', '#H3');
        Observer.Expect('l12', 'AG r=T1|S1|H1|10000|A x=T1|S1|H1|10000|A');
        Observer.Expect('l13', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l14', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l15', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l16', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l17', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l18', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l19', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l20', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l21', 'VN r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l22', 'NR r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l23', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l24', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l25', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l26', 'VN r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l27', 'NR r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l28', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l29', '#next');
        Observer.Expect('l30', '#ret=false');
        Observer.Verify();
    end;

    [Test]
    procedure Land_Next_LineOnFirst_GoToKey_Doc()
    var
        Host: TestPage "TBL QXL One Doc";
    begin
        Initialize(true);
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        QxlLog.Step('H3');
        Host.GoToKey('H3');
        QxlLog.Step('next');
        QxlLog.Step('ret=' + Format(Host.Lines.Next(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'AG r=T1|S1|H1|10000|A x=||H1|0|');
        Observer.Expect('l2', '#H2');
        Observer.Expect('l3', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l4', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l5', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l6', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l7', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l8', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l9', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l10', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l11', '#H3');
        Observer.Expect('l12', 'AG r=T1|S1|H1|10000|A x=T1|S1|H1|10000|A');
        Observer.Expect('l13', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l14', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l15', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l16', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l17', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l18', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l19', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l20', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l21', 'VN r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l22', 'NR r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l23', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l24', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l25', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l26', 'VN r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l27', 'NR r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l28', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l29', '#next');
        Observer.Expect('l30', '#ret=false');
        Observer.Verify();
    end;

    [Test]
    procedure Land_Next_LineOnFirst_Next_Card()
    var
        Host: TestPage "TBL QXL One Card";
    begin
        Initialize(true);
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.Next();
        QxlLog.Step('H3');
        Host.Next();
        QxlLog.Step('next');
        QxlLog.Step('ret=' + Format(Host.Lines.Next(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'AG r=T1|S1|H1|10000|A x=||H1|0|');
        Observer.Expect('l2', '#H2');
        Observer.Expect('l3', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l4', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l5', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l6', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l7', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l8', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l9', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l10', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l11', '#H3');
        Observer.Expect('l12', 'VN r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l13', 'NR r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l14', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l15', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l16', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l17', 'VN r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l18', 'NR r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l19', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l20', '#next');
        Observer.Expect('l21', '#ret=false');
        Observer.Verify();
    end;

    [Test]
    procedure Land_Next_LineOnFirst_Next_Doc()
    var
        Host: TestPage "TBL QXL One Doc";
    begin
        Initialize(true);
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.Next();
        QxlLog.Step('H3');
        Host.Next();
        QxlLog.Step('next');
        QxlLog.Step('ret=' + Format(Host.Lines.Next(), 0, 9));
        ObserveLog();
        Observer.Expect('l1', 'AG r=T1|S1|H1|10000|A x=||H1|0|');
        Observer.Expect('l2', '#H2');
        Observer.Expect('l3', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l4', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l5', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l6', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l7', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l8', 'VN r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l9', 'NR r=||H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l10', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l11', '#H3');
        Observer.Expect('l12', 'VN r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l13', 'NR r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l14', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l15', 'NR r=||H3|0| x=|||0|');
        Observer.Expect('l16', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l17', 'VN r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l18', 'NR r=||H3|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l19', 'AG r=||H3|0| x=||H3|0|');
        Observer.Expect('l20', '#next');
        Observer.Expect('l21', '#ret=false');
        Observer.Verify();
    end;

    [Test]
    procedure Three_NoLines_GoToKey_Card()
    var
        Host: TestPage "TBL QXL Three Card";
    begin
        Initialize(false);
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        ObserveLog();
        Observer.Expect('l1', 'VT r=T1|S1|H1|0| x=|||0|');
        Observer.Expect('l2', 'VS r=T1|S1|H1|0| x=|||0|');
        Observer.Expect('l3', 'VN r=T1|S1|H1|0| x=|||0|');
        Observer.Expect('l4', 'NR r=T1|S1|H1|0| x=|||0|');
        Observer.Expect('l5', 'AG r=T1|S1|H1|0| x=T1|S1|H1|0|');
        Observer.Expect('l6', 'NR r=T1|S1|H1|0| x=|||0|');
        Observer.Expect('l7', 'AG r=T1|S1|H1|0| x=T1|S1|H1|0|');
        Observer.Expect('l8', 'VT r=T1|S1|H1|0| x=|||0|');
        Observer.Expect('l9', 'VS r=T1|S1|H1|0| x=|||0|');
        Observer.Expect('l10', 'VN r=T1|S1|H1|0| x=|||0|');
        Observer.Expect('l11', 'NR r=T1|S1|H1|0| x=|||0|');
        Observer.Expect('l12', 'AG r=T1|S1|H1|0| x=T1|S1|H1|0|');
        Observer.Expect('l13', '#H2');
        Observer.Expect('l14', 'VT r=T2|S2|H2|0| x=|||0|');
        Observer.Expect('l15', 'VS r=T2|S2|H2|0| x=|||0|');
        Observer.Expect('l16', 'VN r=T2|S2|H2|0| x=|||0|');
        Observer.Expect('l17', 'NR r=T2|S2|H2|0| x=|||0|');
        Observer.Expect('l18', 'AG r=T2|S2|H2|0| x=T2|S2|H2|0|');
        Observer.Expect('l19', 'NR r=T2|S2|H2|0| x=|||0|');
        Observer.Expect('l20', 'AG r=T2|S2|H2|0| x=T2|S2|H2|0|');
        Observer.Expect('l21', 'VT r=T2|S2|H2|0| x=|||0|');
        Observer.Expect('l22', 'VS r=T2|S2|H2|0| x=|||0|');
        Observer.Expect('l23', 'VN r=T2|S2|H2|0| x=|||0|');
        Observer.Expect('l24', 'NR r=T2|S2|H2|0| x=|||0|');
        Observer.Expect('l25', 'AG r=T2|S2|H2|0| x=T2|S2|H2|0|');
        Observer.Verify();
    end;

    [Test]
    procedure Three_NoLines_GoToKey_Doc()
    var
        Host: TestPage "TBL QXL Three Doc";
    begin
        Initialize(false);
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        ObserveLog();
        Observer.Expect('l1', 'VT r=T1|S1|H1|0| x=|||0|');
        Observer.Expect('l2', 'VS r=T1|S1|H1|0| x=|||0|');
        Observer.Expect('l3', 'VN r=T1|S1|H1|0| x=|||0|');
        Observer.Expect('l4', 'NR r=T1|S1|H1|0| x=|||0|');
        Observer.Expect('l5', 'AG r=T1|S1|H1|0| x=T1|S1|H1|0|');
        Observer.Expect('l6', 'NR r=T1|S1|H1|0| x=|||0|');
        Observer.Expect('l7', 'AG r=T1|S1|H1|0| x=T1|S1|H1|0|');
        Observer.Expect('l8', 'VT r=T1|S1|H1|0| x=|||0|');
        Observer.Expect('l9', 'VS r=T1|S1|H1|0| x=|||0|');
        Observer.Expect('l10', 'VN r=T1|S1|H1|0| x=|||0|');
        Observer.Expect('l11', 'NR r=T1|S1|H1|0| x=|||0|');
        Observer.Expect('l12', 'AG r=T1|S1|H1|0| x=T1|S1|H1|0|');
        Observer.Expect('l13', '#H2');
        Observer.Expect('l14', 'VT r=T2|S2|H2|0| x=|||0|');
        Observer.Expect('l15', 'VS r=T2|S2|H2|0| x=|||0|');
        Observer.Expect('l16', 'VN r=T2|S2|H2|0| x=|||0|');
        Observer.Expect('l17', 'NR r=T2|S2|H2|0| x=|||0|');
        Observer.Expect('l18', 'AG r=T2|S2|H2|0| x=T2|S2|H2|0|');
        Observer.Expect('l19', 'NR r=T2|S2|H2|0| x=|||0|');
        Observer.Expect('l20', 'AG r=T2|S2|H2|0| x=T2|S2|H2|0|');
        Observer.Expect('l21', 'VT r=T2|S2|H2|0| x=|||0|');
        Observer.Expect('l22', 'VS r=T2|S2|H2|0| x=|||0|');
        Observer.Expect('l23', 'VN r=T2|S2|H2|0| x=|||0|');
        Observer.Expect('l24', 'NR r=T2|S2|H2|0| x=|||0|');
        Observer.Expect('l25', 'AG r=T2|S2|H2|0| x=T2|S2|H2|0|');
        Observer.Verify();
    end;

    [Test]
    procedure Three_LineOnFirst_GoToKey_Card()
    var
        Host: TestPage "TBL QXL Three Card";
    begin
        Initialize(true);
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        ObserveLog();
        Observer.Expect('l1', 'AG r=T1|S1|H1|10000|A x=T1|S1|H1|0|');
        Observer.Expect('l2', '#H2');
        Observer.Expect('l3', 'VT r=T2|S2|H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l4', 'VS r=T2|S2|H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l5', 'VN r=T2|S2|H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l6', 'NR r=T2|S2|H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l7', 'AG r=T2|S2|H2|0| x=T2|S2|H2|0|');
        Observer.Expect('l8', 'NR r=T2|S2|H2|0| x=|||0|');
        Observer.Expect('l9', 'AG r=T2|S2|H2|0| x=T2|S2|H2|0|');
        Observer.Expect('l10', 'VT r=T2|S2|H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l11', 'VS r=T2|S2|H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l12', 'VN r=T2|S2|H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l13', 'NR r=T2|S2|H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l14', 'AG r=T2|S2|H2|0| x=T2|S2|H2|0|');
        Observer.Verify();
    end;

    [Test]
    procedure Three_LineOnFirst_GoToKey_Doc()
    var
        Host: TestPage "TBL QXL Three Doc";
    begin
        Initialize(true);
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        ObserveLog();
        Observer.Expect('l1', 'AG r=T1|S1|H1|10000|A x=T1|S1|H1|0|');
        Observer.Expect('l2', '#H2');
        Observer.Expect('l3', 'VT r=T2|S2|H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l4', 'VS r=T2|S2|H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l5', 'VN r=T2|S2|H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l6', 'NR r=T2|S2|H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l7', 'AG r=T2|S2|H2|0| x=T2|S2|H2|0|');
        Observer.Expect('l8', 'NR r=T2|S2|H2|0| x=|||0|');
        Observer.Expect('l9', 'AG r=T2|S2|H2|0| x=T2|S2|H2|0|');
        Observer.Expect('l10', 'VT r=T2|S2|H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l11', 'VS r=T2|S2|H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l12', 'VN r=T2|S2|H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l13', 'NR r=T2|S2|H2|0| x=T1|S1|H1|10000|A');
        Observer.Expect('l14', 'AG r=T2|S2|H2|0| x=T2|S2|H2|0|');
        Observer.Verify();
    end;

    [Test]
    procedure Blank_OneLink_Plain_Card()
    var
        Host: TestPage "TBL QXL One Card";
    begin
        InitializeBlank('');
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        ObserveLog();
        Observer.Expect('l1', 'VN r=|||0| x=|||0|');
        Observer.Expect('l2', 'NR r=|||0| x=|||0|');
        Observer.Expect('l3', 'AG r=|||0| x=|||0|');
        Observer.Expect('l4', 'NR r=|||0| x=|||0|');
        Observer.Expect('l5', 'AG r=|||0| x=|||0|');
        Observer.Expect('l6', 'VN r=|||0| x=|||0|');
        Observer.Expect('l7', 'NR r=|||0| x=|||0|');
        Observer.Expect('l8', 'AG r=|||0| x=|||0|');
        Observer.Expect('l9', '#H2');
        Observer.Expect('l10', 'VN r=|||0| x=|||0|');
        Observer.Expect('l11', 'NR r=|||0| x=|||0|');
        Observer.Expect('l12', 'AG r=|||0| x=|||0|');
        Observer.Expect('l13', 'NR r=|||0| x=|||0|');
        Observer.Expect('l14', 'AG r=|||0| x=|||0|');
        Observer.Expect('l15', 'VN r=|||0| x=|||0|');
        Observer.Expect('l16', 'NR r=|||0| x=|||0|');
        Observer.Expect('l17', 'AG r=|||0| x=|||0|');
        Observer.Expect('l18', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l19', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l20', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l21', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l22', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l23', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l24', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l25', 'AG r=||H2|0| x=||H2|0|');
        Observer.Verify();
    end;

    [Test]
    procedure Blank_OneLink_Plain_Doc()
    var
        Host: TestPage "TBL QXL One Doc";
    begin
        InitializeBlank('');
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        ObserveLog();
        Observer.Expect('l1', 'VN r=|||0| x=|||0|');
        Observer.Expect('l2', 'NR r=|||0| x=|||0|');
        Observer.Expect('l3', 'AG r=|||0| x=|||0|');
        Observer.Expect('l4', 'NR r=|||0| x=|||0|');
        Observer.Expect('l5', 'AG r=|||0| x=|||0|');
        Observer.Expect('l6', 'VN r=|||0| x=|||0|');
        Observer.Expect('l7', 'NR r=|||0| x=|||0|');
        Observer.Expect('l8', 'AG r=|||0| x=|||0|');
        Observer.Expect('l9', '#H2');
        Observer.Expect('l10', 'VN r=|||0| x=|||0|');
        Observer.Expect('l11', 'NR r=|||0| x=|||0|');
        Observer.Expect('l12', 'AG r=|||0| x=|||0|');
        Observer.Expect('l13', 'NR r=|||0| x=|||0|');
        Observer.Expect('l14', 'AG r=|||0| x=|||0|');
        Observer.Expect('l15', 'VN r=|||0| x=|||0|');
        Observer.Expect('l16', 'NR r=|||0| x=|||0|');
        Observer.Expect('l17', 'AG r=|||0| x=|||0|');
        Observer.Expect('l18', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l19', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l20', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l21', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l22', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l23', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l24', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l25', 'AG r=||H2|0| x=||H2|0|');
        Observer.Verify();
    end;

    [Test]
    procedure Blank_OneLink_Subscriber_Card()
    var
        Host: TestPage "TBL QXL One Card";
    begin
        InitializeBlank('');
        QxlLog.SetNest('Blank', '');
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        ObserveLog();
        Observer.Expect('l1', 'VN r=|||0| x=|||0|');
        Observer.Expect('l2', 'VD r=|||0|N x=|||0|');
        Observer.Expect('l3', 'NR r=|||0|N x=|||0|');
        Observer.Expect('l4', 'AG r=|||0|N x=|||0|');
        Observer.Expect('l5', 'NR r=|||0| x=|||0|');
        Observer.Expect('l6', 'AG r=|||0| x=|||0|');
        Observer.Expect('l7', 'VN r=|||0| x=|||0|');
        Observer.Expect('l8', 'VD r=|||0|N x=|||0|');
        Observer.Expect('l9', 'NR r=|||0|N x=|||0|');
        Observer.Expect('l10', 'AG r=|||0|N x=|||0|');
        Observer.Expect('l11', '#H2');
        Observer.Expect('l12', 'VN r=|||0| x=|||0|');
        Observer.Expect('l13', 'VD r=|||0|N x=|||0|');
        Observer.Expect('l14', 'NR r=|||0|N x=|||0|');
        Observer.Expect('l15', 'AG r=|||0|N x=|||0|');
        Observer.Expect('l16', 'NR r=|||0| x=|||0|');
        Observer.Expect('l17', 'AG r=|||0| x=|||0|');
        Observer.Expect('l18', 'VN r=|||0| x=|||0|');
        Observer.Expect('l19', 'VD r=|||0|N x=|||0|');
        Observer.Expect('l20', 'NR r=|||0|N x=|||0|');
        Observer.Expect('l21', 'AG r=|||0|N x=|||0|');
        Observer.Expect('l22', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l23', 'VD r=||H2|0|N x=||H2|0|');
        Observer.Expect('l24', 'NR r=||H2|0|N x=|||0|');
        Observer.Expect('l25', 'AG r=||H2|0|N x=||H2|0|');
        Observer.Expect('l26', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l27', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l28', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l29', 'VD r=||H2|0|N x=||H2|0|');
        Observer.Expect('l30', 'NR r=||H2|0|N x=|||0|');
        Observer.Expect('l31', 'AG r=||H2|0|N x=||H2|0|');
        Observer.Verify();
    end;

    [Test]
    procedure Blank_OneLink_Subscriber_Doc()
    var
        Host: TestPage "TBL QXL One Doc";
    begin
        InitializeBlank('');
        QxlLog.SetNest('Blank', '');
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        ObserveLog();
        Observer.Expect('l1', 'VN r=|||0| x=|||0|');
        Observer.Expect('l2', 'VD r=|||0|N x=|||0|');
        Observer.Expect('l3', 'NR r=|||0|N x=|||0|');
        Observer.Expect('l4', 'AG r=|||0|N x=|||0|');
        Observer.Expect('l5', 'NR r=|||0| x=|||0|');
        Observer.Expect('l6', 'AG r=|||0| x=|||0|');
        Observer.Expect('l7', 'VN r=|||0| x=|||0|');
        Observer.Expect('l8', 'VD r=|||0|N x=|||0|');
        Observer.Expect('l9', 'NR r=|||0|N x=|||0|');
        Observer.Expect('l10', 'AG r=|||0|N x=|||0|');
        Observer.Expect('l11', '#H2');
        Observer.Expect('l12', 'VN r=|||0| x=|||0|');
        Observer.Expect('l13', 'VD r=|||0|N x=|||0|');
        Observer.Expect('l14', 'NR r=|||0|N x=|||0|');
        Observer.Expect('l15', 'AG r=|||0|N x=|||0|');
        Observer.Expect('l16', 'NR r=|||0| x=|||0|');
        Observer.Expect('l17', 'AG r=|||0| x=|||0|');
        Observer.Expect('l18', 'VN r=|||0| x=|||0|');
        Observer.Expect('l19', 'VD r=|||0|N x=|||0|');
        Observer.Expect('l20', 'NR r=|||0|N x=|||0|');
        Observer.Expect('l21', 'AG r=|||0|N x=|||0|');
        Observer.Expect('l22', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l23', 'VD r=||H2|0|N x=||H2|0|');
        Observer.Expect('l24', 'NR r=||H2|0|N x=|||0|');
        Observer.Expect('l25', 'AG r=||H2|0|N x=||H2|0|');
        Observer.Expect('l26', 'NR r=||H2|0| x=|||0|');
        Observer.Expect('l27', 'AG r=||H2|0| x=||H2|0|');
        Observer.Expect('l28', 'VN r=||H2|0| x=|||0|');
        Observer.Expect('l29', 'VD r=||H2|0|N x=||H2|0|');
        Observer.Expect('l30', 'NR r=||H2|0|N x=|||0|');
        Observer.Expect('l31', 'AG r=||H2|0|N x=||H2|0|');
        Observer.Verify();
    end;

    [Test]
    procedure Blank_TwoBlank_Plain_Card()
    var
        Host: TestPage "TBL QXL Two Card";
    begin
        InitializeBlank('');
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        ObserveLog();
        Observer.Expect('l1', 'VT r=|||0| x=|||0|');
        Observer.Expect('l2', 'VN r=|||0| x=|||0|');
        Observer.Expect('l3', 'NR r=|||0| x=|||0|');
        Observer.Expect('l4', 'AG r=|||0| x=|||0|');
        Observer.Expect('l5', 'NR r=|||0| x=|||0|');
        Observer.Expect('l6', 'AG r=|||0| x=|||0|');
        Observer.Expect('l7', 'VT r=|||0| x=|||0|');
        Observer.Expect('l8', 'VN r=|||0| x=|||0|');
        Observer.Expect('l9', 'NR r=|||0| x=|||0|');
        Observer.Expect('l10', 'AG r=|||0| x=|||0|');
        Observer.Expect('l11', '#H2');
        Observer.Expect('l12', 'VT r=|||0| x=|||0|');
        Observer.Expect('l13', 'VN r=|||0| x=|||0|');
        Observer.Expect('l14', 'NR r=|||0| x=|||0|');
        Observer.Expect('l15', 'AG r=|||0| x=|||0|');
        Observer.Expect('l16', 'NR r=|||0| x=|||0|');
        Observer.Expect('l17', 'AG r=|||0| x=|||0|');
        Observer.Expect('l18', 'VT r=|||0| x=|||0|');
        Observer.Expect('l19', 'VN r=|||0| x=|||0|');
        Observer.Expect('l20', 'NR r=|||0| x=|||0|');
        Observer.Expect('l21', 'AG r=|||0| x=|||0|');
        Observer.Expect('l22', 'VT r=T2||H2|0| x=|||0|');
        Observer.Expect('l23', 'VN r=T2||H2|0| x=|||0|');
        Observer.Expect('l24', 'NR r=T2||H2|0| x=|||0|');
        Observer.Expect('l25', 'AG r=T2||H2|0| x=T2||H2|0|');
        Observer.Expect('l26', 'NR r=T2||H2|0| x=|||0|');
        Observer.Expect('l27', 'AG r=T2||H2|0| x=T2||H2|0|');
        Observer.Expect('l28', 'VT r=T2||H2|0| x=|||0|');
        Observer.Expect('l29', 'VN r=T2||H2|0| x=|||0|');
        Observer.Expect('l30', 'NR r=T2||H2|0| x=|||0|');
        Observer.Expect('l31', 'AG r=T2||H2|0| x=T2||H2|0|');
        Observer.Verify();
    end;

    [Test]
    procedure Blank_TwoBlank_Plain_Doc()
    var
        Host: TestPage "TBL QXL Two Doc";
    begin
        InitializeBlank('');
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        ObserveLog();
        Observer.Expect('l1', 'VT r=|||0| x=|||0|');
        Observer.Expect('l2', 'VN r=|||0| x=|||0|');
        Observer.Expect('l3', 'NR r=|||0| x=|||0|');
        Observer.Expect('l4', 'AG r=|||0| x=|||0|');
        Observer.Expect('l5', 'NR r=|||0| x=|||0|');
        Observer.Expect('l6', 'AG r=|||0| x=|||0|');
        Observer.Expect('l7', 'VT r=|||0| x=|||0|');
        Observer.Expect('l8', 'VN r=|||0| x=|||0|');
        Observer.Expect('l9', 'NR r=|||0| x=|||0|');
        Observer.Expect('l10', 'AG r=|||0| x=|||0|');
        Observer.Expect('l11', '#H2');
        Observer.Expect('l12', 'VT r=|||0| x=|||0|');
        Observer.Expect('l13', 'VN r=|||0| x=|||0|');
        Observer.Expect('l14', 'NR r=|||0| x=|||0|');
        Observer.Expect('l15', 'AG r=|||0| x=|||0|');
        Observer.Expect('l16', 'NR r=|||0| x=|||0|');
        Observer.Expect('l17', 'AG r=|||0| x=|||0|');
        Observer.Expect('l18', 'VT r=|||0| x=|||0|');
        Observer.Expect('l19', 'VN r=|||0| x=|||0|');
        Observer.Expect('l20', 'NR r=|||0| x=|||0|');
        Observer.Expect('l21', 'AG r=|||0| x=|||0|');
        Observer.Expect('l22', 'VT r=T2||H2|0| x=|||0|');
        Observer.Expect('l23', 'VN r=T2||H2|0| x=|||0|');
        Observer.Expect('l24', 'NR r=T2||H2|0| x=|||0|');
        Observer.Expect('l25', 'AG r=T2||H2|0| x=T2||H2|0|');
        Observer.Expect('l26', 'NR r=T2||H2|0| x=|||0|');
        Observer.Expect('l27', 'AG r=T2||H2|0| x=T2||H2|0|');
        Observer.Expect('l28', 'VT r=T2||H2|0| x=|||0|');
        Observer.Expect('l29', 'VN r=T2||H2|0| x=|||0|');
        Observer.Expect('l30', 'NR r=T2||H2|0| x=|||0|');
        Observer.Expect('l31', 'AG r=T2||H2|0| x=T2||H2|0|');
        Observer.Verify();
    end;

    [Test]
    procedure Blank_TwoBlank_Subscriber_Card()
    var
        Host: TestPage "TBL QXL Two Card";
    begin
        InitializeBlank('');
        QxlLog.SetNest('Blank', '');
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        ObserveLog();
        Observer.Expect('l1', 'VT r=|||0| x=|||0|');
        Observer.Expect('l2', 'VN r=|||0| x=|||0|');
        Observer.Expect('l3', 'VD r=|||0|N x=|||0|');
        Observer.Expect('l4', 'NR r=|||0|N x=|||0|');
        Observer.Expect('l5', 'AG r=|||0|N x=|||0|');
        Observer.Expect('l6', 'NR r=|||0| x=|||0|');
        Observer.Expect('l7', 'AG r=|||0| x=|||0|');
        Observer.Expect('l8', 'VT r=|||0| x=|||0|');
        Observer.Expect('l9', 'VN r=|||0| x=|||0|');
        Observer.Expect('l10', 'VD r=|||0|N x=|||0|');
        Observer.Expect('l11', 'NR r=|||0|N x=|||0|');
        Observer.Expect('l12', 'AG r=|||0|N x=|||0|');
        Observer.Expect('l13', '#H2');
        Observer.Expect('l14', 'VT r=|||0| x=|||0|');
        Observer.Expect('l15', 'VN r=|||0| x=|||0|');
        Observer.Expect('l16', 'VD r=|||0|N x=|||0|');
        Observer.Expect('l17', 'NR r=|||0|N x=|||0|');
        Observer.Expect('l18', 'AG r=|||0|N x=|||0|');
        Observer.Expect('l19', 'NR r=|||0| x=|||0|');
        Observer.Expect('l20', 'AG r=|||0| x=|||0|');
        Observer.Expect('l21', 'VT r=|||0| x=|||0|');
        Observer.Expect('l22', 'VN r=|||0| x=|||0|');
        Observer.Expect('l23', 'VD r=|||0|N x=|||0|');
        Observer.Expect('l24', 'NR r=|||0|N x=|||0|');
        Observer.Expect('l25', 'AG r=|||0|N x=|||0|');
        Observer.Expect('l26', 'VT r=T2||H2|0| x=|||0|');
        Observer.Expect('l27', 'VN r=T2||H2|0| x=|||0|');
        Observer.Expect('l28', 'VD r=T2||H2|0|N x=T2||H2|0|');
        Observer.Expect('l29', 'NR r=T2||H2|0|N x=|||0|');
        Observer.Expect('l30', 'AG r=T2||H2|0|N x=T2||H2|0|');
        Observer.Expect('l31', 'NR r=T2||H2|0| x=|||0|');
        Observer.Expect('l32', 'AG r=T2||H2|0| x=T2||H2|0|');
        Observer.Expect('l33', 'VT r=T2||H2|0| x=|||0|');
        Observer.Expect('l34', 'VN r=T2||H2|0| x=|||0|');
        Observer.Expect('l35', 'VD r=T2||H2|0|N x=T2||H2|0|');
        Observer.Expect('l36', 'NR r=T2||H2|0|N x=|||0|');
        Observer.Expect('l37', 'AG r=T2||H2|0|N x=T2||H2|0|');
        Observer.Verify();
    end;

    [Test]
    procedure Blank_TwoBlank_Subscriber_Doc()
    var
        Host: TestPage "TBL QXL Two Doc";
    begin
        InitializeBlank('');
        QxlLog.SetNest('Blank', '');
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        ObserveLog();
        Observer.Expect('l1', 'VT r=|||0| x=|||0|');
        Observer.Expect('l2', 'VN r=|||0| x=|||0|');
        Observer.Expect('l3', 'VD r=|||0|N x=|||0|');
        Observer.Expect('l4', 'NR r=|||0|N x=|||0|');
        Observer.Expect('l5', 'AG r=|||0|N x=|||0|');
        Observer.Expect('l6', 'NR r=|||0| x=|||0|');
        Observer.Expect('l7', 'AG r=|||0| x=|||0|');
        Observer.Expect('l8', 'VT r=|||0| x=|||0|');
        Observer.Expect('l9', 'VN r=|||0| x=|||0|');
        Observer.Expect('l10', 'VD r=|||0|N x=|||0|');
        Observer.Expect('l11', 'NR r=|||0|N x=|||0|');
        Observer.Expect('l12', 'AG r=|||0|N x=|||0|');
        Observer.Expect('l13', '#H2');
        Observer.Expect('l14', 'VT r=|||0| x=|||0|');
        Observer.Expect('l15', 'VN r=|||0| x=|||0|');
        Observer.Expect('l16', 'VD r=|||0|N x=|||0|');
        Observer.Expect('l17', 'NR r=|||0|N x=|||0|');
        Observer.Expect('l18', 'AG r=|||0|N x=|||0|');
        Observer.Expect('l19', 'NR r=|||0| x=|||0|');
        Observer.Expect('l20', 'AG r=|||0| x=|||0|');
        Observer.Expect('l21', 'VT r=|||0| x=|||0|');
        Observer.Expect('l22', 'VN r=|||0| x=|||0|');
        Observer.Expect('l23', 'VD r=|||0|N x=|||0|');
        Observer.Expect('l24', 'NR r=|||0|N x=|||0|');
        Observer.Expect('l25', 'AG r=|||0|N x=|||0|');
        Observer.Expect('l26', 'VT r=T2||H2|0| x=|||0|');
        Observer.Expect('l27', 'VN r=T2||H2|0| x=|||0|');
        Observer.Expect('l28', 'VD r=T2||H2|0|N x=T2||H2|0|');
        Observer.Expect('l29', 'NR r=T2||H2|0|N x=|||0|');
        Observer.Expect('l30', 'AG r=T2||H2|0|N x=T2||H2|0|');
        Observer.Expect('l31', 'NR r=T2||H2|0| x=|||0|');
        Observer.Expect('l32', 'AG r=T2||H2|0| x=T2||H2|0|');
        Observer.Expect('l33', 'VT r=T2||H2|0| x=|||0|');
        Observer.Expect('l34', 'VN r=T2||H2|0| x=|||0|');
        Observer.Expect('l35', 'VD r=T2||H2|0|N x=T2||H2|0|');
        Observer.Expect('l36', 'NR r=T2||H2|0|N x=|||0|');
        Observer.Expect('l37', 'AG r=T2||H2|0|N x=T2||H2|0|');
        Observer.Verify();
    end;

    [Test]
    procedure Blank_OneOfTwoBlank_Plain_Card()
    var
        Host: TestPage "TBL QXL Two Card";
    begin
        InitializeBlank('T1');
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        ObserveLog();
        Observer.Expect('l1', 'VT r=T1|||0| x=|||0|');
        Observer.Expect('l2', 'VN r=T1|||0| x=|||0|');
        Observer.Expect('l3', 'NR r=T1|||0| x=|||0|');
        Observer.Expect('l4', 'AG r=T1|||0| x=T1|||0|');
        Observer.Expect('l5', 'NR r=T1|||0| x=|||0|');
        Observer.Expect('l6', 'AG r=T1|||0| x=T1|||0|');
        Observer.Expect('l7', 'VT r=T1|||0| x=|||0|');
        Observer.Expect('l8', 'VN r=T1|||0| x=|||0|');
        Observer.Expect('l9', 'NR r=T1|||0| x=|||0|');
        Observer.Expect('l10', 'AG r=T1|||0| x=T1|||0|');
        Observer.Expect('l11', '#H2');
        Observer.Expect('l12', 'VT r=T1|||0| x=|||0|');
        Observer.Expect('l13', 'VN r=T1|||0| x=|||0|');
        Observer.Expect('l14', 'NR r=T1|||0| x=|||0|');
        Observer.Expect('l15', 'AG r=T1|||0| x=T1|||0|');
        Observer.Expect('l16', 'NR r=T1|||0| x=|||0|');
        Observer.Expect('l17', 'AG r=T1|||0| x=T1|||0|');
        Observer.Expect('l18', 'VT r=T1|||0| x=|||0|');
        Observer.Expect('l19', 'VN r=T1|||0| x=|||0|');
        Observer.Expect('l20', 'NR r=T1|||0| x=|||0|');
        Observer.Expect('l21', 'AG r=T1|||0| x=T1|||0|');
        Observer.Expect('l22', 'VT r=T2||H2|0| x=|||0|');
        Observer.Expect('l23', 'VN r=T2||H2|0| x=|||0|');
        Observer.Expect('l24', 'NR r=T2||H2|0| x=|||0|');
        Observer.Expect('l25', 'AG r=T2||H2|0| x=T2||H2|0|');
        Observer.Expect('l26', 'NR r=T2||H2|0| x=|||0|');
        Observer.Expect('l27', 'AG r=T2||H2|0| x=T2||H2|0|');
        Observer.Expect('l28', 'VT r=T2||H2|0| x=|||0|');
        Observer.Expect('l29', 'VN r=T2||H2|0| x=|||0|');
        Observer.Expect('l30', 'NR r=T2||H2|0| x=|||0|');
        Observer.Expect('l31', 'AG r=T2||H2|0| x=T2||H2|0|');
        Observer.Verify();
    end;

    [Test]
    procedure Blank_OneOfTwoBlank_Plain_Doc()
    var
        Host: TestPage "TBL QXL Two Doc";
    begin
        InitializeBlank('T1');
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        ObserveLog();
        Observer.Expect('l1', 'VT r=T1|||0| x=|||0|');
        Observer.Expect('l2', 'VN r=T1|||0| x=|||0|');
        Observer.Expect('l3', 'NR r=T1|||0| x=|||0|');
        Observer.Expect('l4', 'AG r=T1|||0| x=T1|||0|');
        Observer.Expect('l5', 'NR r=T1|||0| x=|||0|');
        Observer.Expect('l6', 'AG r=T1|||0| x=T1|||0|');
        Observer.Expect('l7', 'VT r=T1|||0| x=|||0|');
        Observer.Expect('l8', 'VN r=T1|||0| x=|||0|');
        Observer.Expect('l9', 'NR r=T1|||0| x=|||0|');
        Observer.Expect('l10', 'AG r=T1|||0| x=T1|||0|');
        Observer.Expect('l11', '#H2');
        Observer.Expect('l12', 'VT r=T1|||0| x=|||0|');
        Observer.Expect('l13', 'VN r=T1|||0| x=|||0|');
        Observer.Expect('l14', 'NR r=T1|||0| x=|||0|');
        Observer.Expect('l15', 'AG r=T1|||0| x=T1|||0|');
        Observer.Expect('l16', 'NR r=T1|||0| x=|||0|');
        Observer.Expect('l17', 'AG r=T1|||0| x=T1|||0|');
        Observer.Expect('l18', 'VT r=T1|||0| x=|||0|');
        Observer.Expect('l19', 'VN r=T1|||0| x=|||0|');
        Observer.Expect('l20', 'NR r=T1|||0| x=|||0|');
        Observer.Expect('l21', 'AG r=T1|||0| x=T1|||0|');
        Observer.Expect('l22', 'VT r=T2||H2|0| x=|||0|');
        Observer.Expect('l23', 'VN r=T2||H2|0| x=|||0|');
        Observer.Expect('l24', 'NR r=T2||H2|0| x=|||0|');
        Observer.Expect('l25', 'AG r=T2||H2|0| x=T2||H2|0|');
        Observer.Expect('l26', 'NR r=T2||H2|0| x=|||0|');
        Observer.Expect('l27', 'AG r=T2||H2|0| x=T2||H2|0|');
        Observer.Expect('l28', 'VT r=T2||H2|0| x=|||0|');
        Observer.Expect('l29', 'VN r=T2||H2|0| x=|||0|');
        Observer.Expect('l30', 'NR r=T2||H2|0| x=|||0|');
        Observer.Expect('l31', 'AG r=T2||H2|0| x=T2||H2|0|');
        Observer.Verify();
    end;

    [Test]
    procedure Blank_OneOfTwoBlank_Subscriber_Card()
    var
        Host: TestPage "TBL QXL Two Card";
    begin
        InitializeBlank('T1');
        QxlLog.SetNest('Blank', '');
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        ObserveLog();
        Observer.Expect('l1', 'VT r=T1|||0| x=|||0|');
        Observer.Expect('l2', 'VN r=T1|||0| x=|||0|');
        Observer.Expect('l3', 'VD r=T1|||0|N x=T1|||0|');
        Observer.Expect('l4', 'NR r=T1|||0|N x=|||0|');
        Observer.Expect('l5', 'AG r=T1|||0|N x=T1|||0|');
        Observer.Expect('l6', 'NR r=T1|||0| x=|||0|');
        Observer.Expect('l7', 'AG r=T1|||0| x=T1|||0|');
        Observer.Expect('l8', 'VT r=T1|||0| x=|||0|');
        Observer.Expect('l9', 'VN r=T1|||0| x=|||0|');
        Observer.Expect('l10', 'VD r=T1|||0|N x=T1|||0|');
        Observer.Expect('l11', 'NR r=T1|||0|N x=|||0|');
        Observer.Expect('l12', 'AG r=T1|||0|N x=T1|||0|');
        Observer.Expect('l13', '#H2');
        Observer.Expect('l14', 'VT r=T1|||0| x=|||0|');
        Observer.Expect('l15', 'VN r=T1|||0| x=|||0|');
        Observer.Expect('l16', 'VD r=T1|||0|N x=T1|||0|');
        Observer.Expect('l17', 'NR r=T1|||0|N x=|||0|');
        Observer.Expect('l18', 'AG r=T1|||0|N x=T1|||0|');
        Observer.Expect('l19', 'NR r=T1|||0| x=|||0|');
        Observer.Expect('l20', 'AG r=T1|||0| x=T1|||0|');
        Observer.Expect('l21', 'VT r=T1|||0| x=|||0|');
        Observer.Expect('l22', 'VN r=T1|||0| x=|||0|');
        Observer.Expect('l23', 'VD r=T1|||0|N x=T1|||0|');
        Observer.Expect('l24', 'NR r=T1|||0|N x=|||0|');
        Observer.Expect('l25', 'AG r=T1|||0|N x=T1|||0|');
        Observer.Expect('l26', 'VT r=T2||H2|0| x=|||0|');
        Observer.Expect('l27', 'VN r=T2||H2|0| x=|||0|');
        Observer.Expect('l28', 'VD r=T2||H2|0|N x=T2||H2|0|');
        Observer.Expect('l29', 'NR r=T2||H2|0|N x=|||0|');
        Observer.Expect('l30', 'AG r=T2||H2|0|N x=T2||H2|0|');
        Observer.Expect('l31', 'NR r=T2||H2|0| x=|||0|');
        Observer.Expect('l32', 'AG r=T2||H2|0| x=T2||H2|0|');
        Observer.Expect('l33', 'VT r=T2||H2|0| x=|||0|');
        Observer.Expect('l34', 'VN r=T2||H2|0| x=|||0|');
        Observer.Expect('l35', 'VD r=T2||H2|0|N x=T2||H2|0|');
        Observer.Expect('l36', 'NR r=T2||H2|0|N x=|||0|');
        Observer.Expect('l37', 'AG r=T2||H2|0|N x=T2||H2|0|');
        Observer.Verify();
    end;

    [Test]
    procedure Blank_OneOfTwoBlank_Subscriber_Doc()
    var
        Host: TestPage "TBL QXL Two Doc";
    begin
        InitializeBlank('T1');
        QxlLog.SetNest('Blank', '');
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        ObserveLog();
        Observer.Expect('l1', 'VT r=T1|||0| x=|||0|');
        Observer.Expect('l2', 'VN r=T1|||0| x=|||0|');
        Observer.Expect('l3', 'VD r=T1|||0|N x=T1|||0|');
        Observer.Expect('l4', 'NR r=T1|||0|N x=|||0|');
        Observer.Expect('l5', 'AG r=T1|||0|N x=T1|||0|');
        Observer.Expect('l6', 'NR r=T1|||0| x=|||0|');
        Observer.Expect('l7', 'AG r=T1|||0| x=T1|||0|');
        Observer.Expect('l8', 'VT r=T1|||0| x=|||0|');
        Observer.Expect('l9', 'VN r=T1|||0| x=|||0|');
        Observer.Expect('l10', 'VD r=T1|||0|N x=T1|||0|');
        Observer.Expect('l11', 'NR r=T1|||0|N x=|||0|');
        Observer.Expect('l12', 'AG r=T1|||0|N x=T1|||0|');
        Observer.Expect('l13', '#H2');
        Observer.Expect('l14', 'VT r=T1|||0| x=|||0|');
        Observer.Expect('l15', 'VN r=T1|||0| x=|||0|');
        Observer.Expect('l16', 'VD r=T1|||0|N x=T1|||0|');
        Observer.Expect('l17', 'NR r=T1|||0|N x=|||0|');
        Observer.Expect('l18', 'AG r=T1|||0|N x=T1|||0|');
        Observer.Expect('l19', 'NR r=T1|||0| x=|||0|');
        Observer.Expect('l20', 'AG r=T1|||0| x=T1|||0|');
        Observer.Expect('l21', 'VT r=T1|||0| x=|||0|');
        Observer.Expect('l22', 'VN r=T1|||0| x=|||0|');
        Observer.Expect('l23', 'VD r=T1|||0|N x=T1|||0|');
        Observer.Expect('l24', 'NR r=T1|||0|N x=|||0|');
        Observer.Expect('l25', 'AG r=T1|||0|N x=T1|||0|');
        Observer.Expect('l26', 'VT r=T2||H2|0| x=|||0|');
        Observer.Expect('l27', 'VN r=T2||H2|0| x=|||0|');
        Observer.Expect('l28', 'VD r=T2||H2|0|N x=T2||H2|0|');
        Observer.Expect('l29', 'NR r=T2||H2|0|N x=|||0|');
        Observer.Expect('l30', 'AG r=T2||H2|0|N x=T2||H2|0|');
        Observer.Expect('l31', 'NR r=T2||H2|0| x=|||0|');
        Observer.Expect('l32', 'AG r=T2||H2|0| x=T2||H2|0|');
        Observer.Expect('l33', 'VT r=T2||H2|0| x=|||0|');
        Observer.Expect('l34', 'VN r=T2||H2|0| x=|||0|');
        Observer.Expect('l35', 'VD r=T2||H2|0|N x=T2||H2|0|');
        Observer.Expect('l36', 'NR r=T2||H2|0|N x=|||0|');
        Observer.Expect('l37', 'AG r=T2||H2|0|N x=T2||H2|0|');
        Observer.Verify();
    end;

    [Test]
    procedure Nest_SubSub_NoLines_Open()
    var
        Host: TestPage "TBL QXL Nest Doc";
    begin
        InitializeNest(false, 'Sub', 'Sub');
        Host.OpenEdit();
        ObserveLog();
        Observer.Expect('l1', 'VN r=H1|0||0 x=|0||0');
        Observer.Expect('l2', 'VD r=H1|0|N|0 x=H1|0||0');
        Observer.Expect('l3', 'VQ r=H1|0|N|1 x=H1|0|N|0');
        Observer.Expect('l4', 'NR r=H1|0|N|1 x=|0||0');
        Observer.Expect('l5', 'NR r=H1|0||0 x=|0||0');
        Observer.Expect('l6', 'VN r=H1|0||0 x=|0||0');
        Observer.Expect('l7', 'VD r=H1|0|N|0 x=H1|0||0');
        Observer.Expect('l8', 'VQ r=H1|0|N|1 x=H1|0|N|0');
        Observer.Expect('l9', 'NR r=H1|0|N|1 x=|0||0');
        Observer.Verify();
    end;

    [Test]
    procedure Nest_SubSub_NoLines_GoToKey()
    var
        Host: TestPage "TBL QXL Nest Doc";
    begin
        InitializeNest(false, 'Sub', 'Sub');
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        ObserveLog();
        Observer.Expect('l1', 'VN r=H1|0||0 x=|0||0');
        Observer.Expect('l2', 'VD r=H1|0|N|0 x=H1|0||0');
        Observer.Expect('l3', 'VQ r=H1|0|N|1 x=H1|0|N|0');
        Observer.Expect('l4', 'NR r=H1|0|N|1 x=|0||0');
        Observer.Expect('l5', 'NR r=H1|0||0 x=|0||0');
        Observer.Expect('l6', 'VN r=H1|0||0 x=|0||0');
        Observer.Expect('l7', 'VD r=H1|0|N|0 x=H1|0||0');
        Observer.Expect('l8', 'VQ r=H1|0|N|1 x=H1|0|N|0');
        Observer.Expect('l9', 'NR r=H1|0|N|1 x=|0||0');
        Observer.Expect('l10', '#H2');
        Observer.Expect('l11', 'VN r=H2|0||0 x=|0||0');
        Observer.Expect('l12', 'VD r=H2|0|N|0 x=H2|0||0');
        Observer.Expect('l13', 'VQ r=H2|0|N|1 x=H2|0|N|0');
        Observer.Expect('l14', 'NR r=H2|0|N|1 x=|0||0');
        Observer.Expect('l15', 'NR r=H2|0||0 x=|0||0');
        Observer.Expect('l16', 'VN r=H2|0||0 x=|0||0');
        Observer.Expect('l17', 'VD r=H2|0|N|0 x=H2|0||0');
        Observer.Expect('l18', 'VQ r=H2|0|N|1 x=H2|0|N|0');
        Observer.Expect('l19', 'NR r=H2|0|N|1 x=|0||0');
        Observer.Verify();
    end;

    [Test]
    procedure Nest_SubSub_LineOnFirst_GoToKey()
    var
        Host: TestPage "TBL QXL Nest Doc";
    begin
        InitializeNest(true, 'Sub', 'Sub');
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        ObserveLog();
        Observer.Expect('l1', '#H2');
        Observer.Expect('l2', 'VN r=H2|0||0 x=H1|10000|A|0');
        Observer.Expect('l3', 'VD r=H2|0|N|0 x=H2|0||0');
        Observer.Expect('l4', 'VQ r=H2|0|N|1 x=H2|0|N|0');
        Observer.Expect('l5', 'NR r=H2|0|N|1 x=H1|10000|A|0');
        Observer.Expect('l6', 'NR r=H2|0||0 x=|0||0');
        Observer.Expect('l7', 'VN r=H2|0||0 x=H1|10000|A|0');
        Observer.Expect('l8', 'VD r=H2|0|N|0 x=H2|0||0');
        Observer.Expect('l9', 'VQ r=H2|0|N|1 x=H2|0|N|0');
        Observer.Expect('l10', 'NR r=H2|0|N|1 x=H1|10000|A|0');
        Observer.Verify();
    end;

    [Test]
    procedure Nest_SubOwn_NoLines_Open()
    var
        Host: TestPage "TBL QXL Nest Doc";
    begin
        InitializeNest(false, 'Sub', 'Own');
        Host.OpenEdit();
        ObserveLog();
        Observer.Expect('l1', 'VN r=H1|0||0 x=|0||0');
        Observer.Expect('l2', 'VD r=H1|0|N|0 x=H1|0||0');
        Observer.Expect('l3', 'VQ r=H1|0|N|1 x=H1|0||0');
        Observer.Expect('l4', 'NR r=H1|0|N|1 x=|0||0');
        Observer.Expect('l5', 'NR r=H1|0||0 x=|0||0');
        Observer.Expect('l6', 'VN r=H1|0||0 x=|0||0');
        Observer.Expect('l7', 'VD r=H1|0|N|0 x=H1|0||0');
        Observer.Expect('l8', 'VQ r=H1|0|N|1 x=H1|0||0');
        Observer.Expect('l9', 'NR r=H1|0|N|1 x=|0||0');
        Observer.Verify();
    end;

    [Test]
    procedure Nest_SubOwn_NoLines_GoToKey()
    var
        Host: TestPage "TBL QXL Nest Doc";
    begin
        InitializeNest(false, 'Sub', 'Own');
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        ObserveLog();
        Observer.Expect('l1', 'VN r=H1|0||0 x=|0||0');
        Observer.Expect('l2', 'VD r=H1|0|N|0 x=H1|0||0');
        Observer.Expect('l3', 'VQ r=H1|0|N|1 x=H1|0||0');
        Observer.Expect('l4', 'NR r=H1|0|N|1 x=|0||0');
        Observer.Expect('l5', 'NR r=H1|0||0 x=|0||0');
        Observer.Expect('l6', 'VN r=H1|0||0 x=|0||0');
        Observer.Expect('l7', 'VD r=H1|0|N|0 x=H1|0||0');
        Observer.Expect('l8', 'VQ r=H1|0|N|1 x=H1|0||0');
        Observer.Expect('l9', 'NR r=H1|0|N|1 x=|0||0');
        Observer.Expect('l10', '#H2');
        Observer.Expect('l11', 'VN r=H2|0||0 x=|0||0');
        Observer.Expect('l12', 'VD r=H2|0|N|0 x=H2|0||0');
        Observer.Expect('l13', 'VQ r=H2|0|N|1 x=H2|0||0');
        Observer.Expect('l14', 'NR r=H2|0|N|1 x=|0||0');
        Observer.Expect('l15', 'NR r=H2|0||0 x=|0||0');
        Observer.Expect('l16', 'VN r=H2|0||0 x=|0||0');
        Observer.Expect('l17', 'VD r=H2|0|N|0 x=H2|0||0');
        Observer.Expect('l18', 'VQ r=H2|0|N|1 x=H2|0||0');
        Observer.Expect('l19', 'NR r=H2|0|N|1 x=|0||0');
        Observer.Verify();
    end;

    [Test]
    procedure Nest_SubOwn_LineOnFirst_GoToKey()
    var
        Host: TestPage "TBL QXL Nest Doc";
    begin
        InitializeNest(true, 'Sub', 'Own');
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        ObserveLog();
        Observer.Expect('l1', '#H2');
        Observer.Expect('l2', 'VN r=H2|0||0 x=H1|10000|A|0');
        Observer.Expect('l3', 'VD r=H2|0|N|0 x=H2|0||0');
        Observer.Expect('l4', 'VQ r=H2|0|N|1 x=H2|0||0');
        Observer.Expect('l5', 'NR r=H2|0|N|1 x=H1|10000|A|0');
        Observer.Expect('l6', 'NR r=H2|0||0 x=|0||0');
        Observer.Expect('l7', 'VN r=H2|0||0 x=H1|10000|A|0');
        Observer.Expect('l8', 'VD r=H2|0|N|0 x=H2|0||0');
        Observer.Expect('l9', 'VQ r=H2|0|N|1 x=H2|0||0');
        Observer.Expect('l10', 'NR r=H2|0|N|1 x=H1|10000|A|0');
        Observer.Verify();
    end;

    [Test]
    procedure Nest_OwnSub_NoLines_Open()
    var
        Host: TestPage "TBL QXL Nest Doc";
    begin
        InitializeNest(false, 'Own', 'Sub');
        Host.OpenEdit();
        ObserveLog();
        Observer.Expect('l1', 'VN r=H1|0||0 x=|0||0');
        Observer.Expect('l2', 'VD r=H1|0|N|0 x=|0||0');
        Observer.Expect('l3', 'VQ r=H1|0|N|1 x=H1|0|N|0');
        Observer.Expect('l4', 'NR r=H1|0|N|1 x=|0||0');
        Observer.Expect('l5', 'NR r=H1|0||0 x=|0||0');
        Observer.Expect('l6', 'VN r=H1|0||0 x=|0||0');
        Observer.Expect('l7', 'VD r=H1|0|N|0 x=|0||0');
        Observer.Expect('l8', 'VQ r=H1|0|N|1 x=H1|0|N|0');
        Observer.Expect('l9', 'NR r=H1|0|N|1 x=|0||0');
        Observer.Verify();
    end;

    [Test]
    procedure Nest_OwnSub_NoLines_GoToKey()
    var
        Host: TestPage "TBL QXL Nest Doc";
    begin
        InitializeNest(false, 'Own', 'Sub');
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        ObserveLog();
        Observer.Expect('l1', 'VN r=H1|0||0 x=|0||0');
        Observer.Expect('l2', 'VD r=H1|0|N|0 x=|0||0');
        Observer.Expect('l3', 'VQ r=H1|0|N|1 x=H1|0|N|0');
        Observer.Expect('l4', 'NR r=H1|0|N|1 x=|0||0');
        Observer.Expect('l5', 'NR r=H1|0||0 x=|0||0');
        Observer.Expect('l6', 'VN r=H1|0||0 x=|0||0');
        Observer.Expect('l7', 'VD r=H1|0|N|0 x=|0||0');
        Observer.Expect('l8', 'VQ r=H1|0|N|1 x=H1|0|N|0');
        Observer.Expect('l9', 'NR r=H1|0|N|1 x=|0||0');
        Observer.Expect('l10', '#H2');
        Observer.Expect('l11', 'VN r=H2|0||0 x=|0||0');
        Observer.Expect('l12', 'VD r=H2|0|N|0 x=|0||0');
        Observer.Expect('l13', 'VQ r=H2|0|N|1 x=H2|0|N|0');
        Observer.Expect('l14', 'NR r=H2|0|N|1 x=|0||0');
        Observer.Expect('l15', 'NR r=H2|0||0 x=|0||0');
        Observer.Expect('l16', 'VN r=H2|0||0 x=|0||0');
        Observer.Expect('l17', 'VD r=H2|0|N|0 x=|0||0');
        Observer.Expect('l18', 'VQ r=H2|0|N|1 x=H2|0|N|0');
        Observer.Expect('l19', 'NR r=H2|0|N|1 x=|0||0');
        Observer.Verify();
    end;

    [Test]
    procedure Nest_OwnSub_LineOnFirst_GoToKey()
    var
        Host: TestPage "TBL QXL Nest Doc";
    begin
        InitializeNest(true, 'Own', 'Sub');
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        ObserveLog();
        Observer.Expect('l1', '#H2');
        Observer.Expect('l2', 'VN r=H2|0||0 x=H1|10000|A|0');
        Observer.Expect('l3', 'VD r=H2|0|N|0 x=H1|10000|A|0');
        Observer.Expect('l4', 'VQ r=H2|0|N|1 x=H2|0|N|0');
        Observer.Expect('l5', 'NR r=H2|0|N|1 x=H1|10000|A|0');
        Observer.Expect('l6', 'NR r=H2|0||0 x=|0||0');
        Observer.Expect('l7', 'VN r=H2|0||0 x=H1|10000|A|0');
        Observer.Expect('l8', 'VD r=H2|0|N|0 x=H1|10000|A|0');
        Observer.Expect('l9', 'VQ r=H2|0|N|1 x=H2|0|N|0');
        Observer.Expect('l10', 'NR r=H2|0|N|1 x=H1|10000|A|0');
        Observer.Verify();
    end;

    [Test]
    procedure Nest_OwnOwn_NoLines_Open()
    var
        Host: TestPage "TBL QXL Nest Doc";
    begin
        InitializeNest(false, 'Own', 'Own');
        Host.OpenEdit();
        ObserveLog();
        Observer.Expect('l1', 'VN r=H1|0||0 x=|0||0');
        Observer.Expect('l2', 'VD r=H1|0|N|0 x=|0||0');
        Observer.Expect('l3', 'VQ r=H1|0|N|1 x=|0||0');
        Observer.Expect('l4', 'NR r=H1|0|N|1 x=|0||0');
        Observer.Expect('l5', 'NR r=H1|0||0 x=|0||0');
        Observer.Expect('l6', 'VN r=H1|0||0 x=|0||0');
        Observer.Expect('l7', 'VD r=H1|0|N|0 x=|0||0');
        Observer.Expect('l8', 'VQ r=H1|0|N|1 x=|0||0');
        Observer.Expect('l9', 'NR r=H1|0|N|1 x=|0||0');
        Observer.Verify();
    end;

    [Test]
    procedure Nest_OwnOwn_NoLines_GoToKey()
    var
        Host: TestPage "TBL QXL Nest Doc";
    begin
        InitializeNest(false, 'Own', 'Own');
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        ObserveLog();
        Observer.Expect('l1', 'VN r=H1|0||0 x=|0||0');
        Observer.Expect('l2', 'VD r=H1|0|N|0 x=|0||0');
        Observer.Expect('l3', 'VQ r=H1|0|N|1 x=|0||0');
        Observer.Expect('l4', 'NR r=H1|0|N|1 x=|0||0');
        Observer.Expect('l5', 'NR r=H1|0||0 x=|0||0');
        Observer.Expect('l6', 'VN r=H1|0||0 x=|0||0');
        Observer.Expect('l7', 'VD r=H1|0|N|0 x=|0||0');
        Observer.Expect('l8', 'VQ r=H1|0|N|1 x=|0||0');
        Observer.Expect('l9', 'NR r=H1|0|N|1 x=|0||0');
        Observer.Expect('l10', '#H2');
        Observer.Expect('l11', 'VN r=H2|0||0 x=|0||0');
        Observer.Expect('l12', 'VD r=H2|0|N|0 x=|0||0');
        Observer.Expect('l13', 'VQ r=H2|0|N|1 x=|0||0');
        Observer.Expect('l14', 'NR r=H2|0|N|1 x=|0||0');
        Observer.Expect('l15', 'NR r=H2|0||0 x=|0||0');
        Observer.Expect('l16', 'VN r=H2|0||0 x=|0||0');
        Observer.Expect('l17', 'VD r=H2|0|N|0 x=|0||0');
        Observer.Expect('l18', 'VQ r=H2|0|N|1 x=|0||0');
        Observer.Expect('l19', 'NR r=H2|0|N|1 x=|0||0');
        Observer.Verify();
    end;

    [Test]
    procedure Nest_OwnOwn_LineOnFirst_GoToKey()
    var
        Host: TestPage "TBL QXL Nest Doc";
    begin
        InitializeNest(true, 'Own', 'Own');
        Host.OpenEdit();
        QxlLog.Step('H2');
        Host.GoToKey('H2');
        ObserveLog();
        Observer.Expect('l1', '#H2');
        Observer.Expect('l2', 'VN r=H2|0||0 x=H1|10000|A|0');
        Observer.Expect('l3', 'VD r=H2|0|N|0 x=H1|10000|A|0');
        Observer.Expect('l4', 'VQ r=H2|0|N|1 x=H1|10000|A|0');
        Observer.Expect('l5', 'NR r=H2|0|N|1 x=H1|10000|A|0');
        Observer.Expect('l6', 'NR r=H2|0||0 x=|0||0');
        Observer.Expect('l7', 'VN r=H2|0||0 x=H1|10000|A|0');
        Observer.Expect('l8', 'VD r=H2|0|N|0 x=H1|10000|A|0');
        Observer.Expect('l9', 'VQ r=H2|0|N|1 x=H1|10000|A|0');
        Observer.Expect('l10', 'NR r=H2|0|N|1 x=H1|10000|A|0');
        Observer.Verify();
    end;

    local procedure Initialize(LineOnFirst: Boolean)
    var
        Head: Record "TBL QXL Head";
        QxlLine: Record "TBL QXL Line";
        No: Integer;
    begin
        Clear(Observer);
        QxlLine.DeleteAll(false);
        Head.DeleteAll(false);
        for No := 1 to 3 do
            InsertHead('H' + Format(No), 'T' + Format(No), 'S' + Format(No));
        if LineOnFirst then begin
            QxlLine."Doc No." := 'H1';
            QxlLine."Line No." := 10000;
            QxlLine.Descr := 'A';
            QxlLine."Doc Type" := 'T1';
            QxlLine."Sub No." := 'S1';
            // The one-link part filters "Doc No." only, the two-link part "Doc Type" and "Doc No.": the same stored line belongs to H1 for each.
            QxlLine.Insert(false);
        end;
        QxlLog.Reset();
    end;

    local procedure InitializeBlank(FirstType: Code[10])
    var
        Head: Record "TBL QXL Head";
        QxlLine: Record "TBL QXL Line";
    begin
        Clear(Observer);
        QxlLine.DeleteAll(false);
        Head.DeleteAll(false);
        InsertHead('', FirstType, '');
        InsertHead('H2', 'T2', 'S2');
        QxlLog.Reset();
    end;

    local procedure InitializeNest(LineOnFirst: Boolean; FirstBy: Text; SecondBy: Text)
    var
        NestLine: Record "TBL QXL Nest Line";
    begin
        Initialize(false);
        NestLine.DeleteAll(false);
        if LineOnFirst then begin
            NestLine."Doc No." := 'H1';
            NestLine."Line No." := 10000;
            NestLine.Descr := 'A';
            NestLine.Insert(false);
        end;
        QxlLog.SetNest(FirstBy, SecondBy);
    end;

    local procedure InsertHead(HeadCode: Code[10]; HeadType: Code[10]; SubCode: Code[10])
    var
        Head: Record "TBL QXL Head";
    begin
        Head.Code := HeadCode;
        Head.Type := HeadType;
        Head."Sub Code" := SubCode;
        Head.Insert(false);
    end;

    local procedure ObserveLog()
    var
        No: Integer;
    begin
        for No := 1 to QxlLog.Count() do
            Observer.Observe('l' + Format(No), QxlLog.Line(No));
    end;
}
