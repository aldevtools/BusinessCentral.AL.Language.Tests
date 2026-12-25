// Which open TestPages close when their test method ends. Host pages of five types over one table in four forms:
// P = no close code of its own, one part with OnQueryClosePage and OnClosePage; S = the same with a part that only event subscribers
// watch; H = no part, event subscribers watch the page; V = nothing. An A test opens the page and leaves it open; the B test after it
// reads what ran since: the close code, and the name of the row the test changed. The New_* tests do the same for a page on a new row
// whose field takes a value by a lookup or by SetValue, with a blank key. The *_Fail_* tests leave a page open whose own row cannot be saved,
// *_Invalid_* one whose last entry was refused, *_Gone_* one whose row the test deleted. InsFail_*: a page over a temporary table
// whose Close() already failed on the insert of its new row, left open at the test end (_End) or closed a second time first (_Close).
// The TestPage of every A test is a local variable of the test method. *_Global_*: a card opened on a TestPage the codeunit declares; no
// close code runs when the method ends (B), it runs when a later method calls Close() on it (C).
// BC documentation: learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope
// Fixtures used: own objects, and codeunit "Assert" of the corpus app.
// Probe: written against al-runner issues 11616 and 11128.
// Measured on BC 28.5. BC 27, 28 and 29 are checked by the CI of the pull request that added this file.
// BC versions: 27.5, 28.5, 29.0
// local object: the close triggers and the subscribers of these pages are what the tests check.
table 67103 "PG CloseEnd Row"
{
    fields
    {
        field(1; Code; Code[10]) { }
        field(2; Name; Text[30]) { }
        field(3; Rel; Code[10]) { TableRelation = "PG CloseEnd Look"; }
    }
    keys
    {
        key(PK; Code) { Clustered = true; }
    }

    trigger OnModify()
    var
        Log: Codeunit "PG CloseEnd Log";
    begin
        case Log.Failing() of
            'Error':
                begin
                    Log.Add('t.mod');
                    Error('raise t.mod');
                end;
            'Empty':
                begin
                    Log.Add('t.mod');
                    Error('');
                end;
            'TestField':
                begin
                    Log.Add('t.mod');
                    TestField(Rel);
                end;
        end;
    end;
}

table 67105 "PG CloseEnd Look"
{
    LookupPageId = "PG CloseEnd Look List";
    fields
    {
        field(1; Code; Code[10]) { }
    }
    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

codeunit 67117 "PG CloseEnd Log"
{
    SingleInstance = true;

    var
        Trace: Text;
        Fails: Text;

    procedure Fail(What: Text)
    begin
        Fails := What;
    end;

    procedure Failing(): Text
    begin
        exit(Fails);
    end;

    procedure Add(T: Text)
    begin
        Trace += T + ';';
    end;

    procedure Take() T: Text
    begin
        T := Trace;
        Trace := '';
    end;
}

page 67221 "PG CloseEnd Look List"
{
    PageType = List;
    SourceTable = "PG CloseEnd Look";
    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
            }
        }
    }
}

page 67222 "PG CloseEnd Trigger Part"
{
    PageType = CardPart;
    SourceTable = "PG CloseEnd Row";
    layout
    {
        area(Content)
        {
            field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PG CloseEnd Log";

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('p.q ' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('p.c');
    end;
}

page 67223 "PG CloseEnd Event Part"
{
    PageType = CardPart;
    SourceTable = "PG CloseEnd Row";
    layout
    {
        area(Content)
        {
            field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }
}

page 67225 "PG CloseEnd Card P"
{
    PageType = Card;
    SourceTable = "PG CloseEnd Row";
    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Rel; Rec.Rel) { ApplicationArea = All; }
            part(Sub; "PG CloseEnd Trigger Part") { ApplicationArea = All; }
        }
    }
}

page 67226 "PG CloseEnd Card S"
{
    PageType = Card;
    SourceTable = "PG CloseEnd Row";
    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Rel; Rec.Rel) { ApplicationArea = All; }
            part(Sub; "PG CloseEnd Event Part") { ApplicationArea = All; }
        }
    }
}

page 67227 "PG CloseEnd Card H"
{
    PageType = Card;
    SourceTable = "PG CloseEnd Row";
    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Checked; Rec.Name)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Error('refused');
                end;
            }
            field(Rel; Rec.Rel) { ApplicationArea = All; }
        }
    }
}

page 67228 "PG CloseEnd Card V"
{
    PageType = Card;
    SourceTable = "PG CloseEnd Row";
    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Rel; Rec.Rel) { ApplicationArea = All; }
        }
    }
}

page 67248 "PG CloseEnd Document P"
{
    PageType = Document;
    SourceTable = "PG CloseEnd Row";
    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Rel; Rec.Rel) { ApplicationArea = All; }
            part(Sub; "PG CloseEnd Trigger Part") { ApplicationArea = All; }
        }
    }
}

page 67249 "PG CloseEnd Document S"
{
    PageType = Document;
    SourceTable = "PG CloseEnd Row";
    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Rel; Rec.Rel) { ApplicationArea = All; }
            part(Sub; "PG CloseEnd Event Part") { ApplicationArea = All; }
        }
    }
}

page 67250 "PG CloseEnd Document H"
{
    PageType = Document;
    SourceTable = "PG CloseEnd Row";
    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Checked; Rec.Name)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Error('refused');
                end;
            }
            field(Rel; Rec.Rel) { ApplicationArea = All; }
        }
    }
}

page 67269 "PG CloseEnd Document V"
{
    PageType = Document;
    SourceTable = "PG CloseEnd Row";
    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Rel; Rec.Rel) { ApplicationArea = All; }
        }
    }
}

page 67270 "PG CloseEnd List P"
{
    PageType = List;
    SourceTable = "PG CloseEnd Row";
    layout
    {
        area(Content)
        {
            repeater(R)
            {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Rel; Rec.Rel) { ApplicationArea = All; }
            }
            part(Sub; "PG CloseEnd Trigger Part") { ApplicationArea = All; }
        }
    }
}

page 67273 "PG CloseEnd List S"
{
    PageType = List;
    SourceTable = "PG CloseEnd Row";
    layout
    {
        area(Content)
        {
            repeater(R)
            {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Rel; Rec.Rel) { ApplicationArea = All; }
            }
            part(Sub; "PG CloseEnd Event Part") { ApplicationArea = All; }
        }
    }
}

page 67274 "PG CloseEnd List H"
{
    PageType = List;
    SourceTable = "PG CloseEnd Row";
    layout
    {
        area(Content)
        {
            repeater(R)
            {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Checked; Rec.Name)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Error('refused');
                end;
            }
            field(Rel; Rec.Rel) { ApplicationArea = All; }
            }
        }
    }
}

page 67275 "PG CloseEnd List V"
{
    PageType = List;
    SourceTable = "PG CloseEnd Row";
    layout
    {
        area(Content)
        {
            repeater(R)
            {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Rel; Rec.Rel) { ApplicationArea = All; }
            }
        }
    }
}

page 67276 "PG CloseEnd ListPlus P"
{
    PageType = ListPlus;
    SourceTable = "PG CloseEnd Row";
    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Rel; Rec.Rel) { ApplicationArea = All; }
            part(Sub; "PG CloseEnd Trigger Part") { ApplicationArea = All; }
        }
    }
}

page 67277 "PG CloseEnd ListPlus H"
{
    PageType = ListPlus;
    SourceTable = "PG CloseEnd Row";
    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Checked; Rec.Name)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Error('refused');
                end;
            }
            field(Rel; Rec.Rel) { ApplicationArea = All; }
        }
    }
}

page 67278 "PG CloseEnd Worksheet P"
{
    PageType = Worksheet;
    SourceTable = "PG CloseEnd Row";
    layout
    {
        area(Content)
        {
            repeater(R)
            {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Rel; Rec.Rel) { ApplicationArea = All; }
            }
            part(Sub; "PG CloseEnd Trigger Part") { ApplicationArea = All; }
        }
    }
}

page 67279 "PG CloseEnd Worksheet H"
{
    PageType = Worksheet;
    SourceTable = "PG CloseEnd Row";
    layout
    {
        area(Content)
        {
            repeater(R)
            {
            field(Code; Rec.Code) { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            field(Checked; Rec.Name)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    Error('refused');
                end;
            }
            field(Rel; Rec.Rel) { ApplicationArea = All; }
            }
        }
    }
}

table 67106 "PG CloseEnd Temp Row"
{
    fields
    {
        field(1; Id; Guid) { }
        field(2; Label; Text[30]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

page 67280 "PG CloseEnd Temp Card"
{
    PageType = Card;
    SourceTable = "PG CloseEnd Temp Row";
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PG CloseEnd Log";

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('ins ' + Rec.Label);
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('mod ' + Rec.Label);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('q ' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('c');
    end;
}

page 67281 "PG CloseEnd Temp Document"
{
    PageType = Document;
    SourceTable = "PG CloseEnd Temp Row";
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PG CloseEnd Log";

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('ins ' + Rec.Label);
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('mod ' + Rec.Label);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('q ' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('c');
    end;
}

page 67282 "PG CloseEnd Temp List"
{
    PageType = List;
    SourceTable = "PG CloseEnd Temp Row";
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            repeater(R) { field(Label; Rec.Label) { ApplicationArea = All; } }
        }
    }

    var
        Log: Codeunit "PG CloseEnd Log";

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('ins ' + Rec.Label);
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('mod ' + Rec.Label);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('q ' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('c');
    end;
}

page 67283 "PG CloseEnd Temp ListPlus"
{
    PageType = ListPlus;
    SourceTable = "PG CloseEnd Temp Row";
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PG CloseEnd Log";

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('ins ' + Rec.Label);
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('mod ' + Rec.Label);
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('q ' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('c');
    end;
}

codeunit 67118 "PG CloseEnd Subs"
{
    var
        Log: Codeunit "PG CloseEnd Log";

    [EventSubscriber(ObjectType::Page, Page::"PG CloseEnd Event Part", OnQueryClosePageEvent, '', false, false)]
    local procedure Q0(var AllowClose: Boolean)
    begin
        Log.Add('p.qe');
    end;

    [EventSubscriber(ObjectType::Page, Page::"PG CloseEnd Event Part", OnClosePageEvent, '', false, false)]
    local procedure C1()
    begin
        Log.Add('p.ce');
    end;

    [EventSubscriber(ObjectType::Page, Page::"PG CloseEnd Card H", OnQueryClosePageEvent, '', false, false)]
    local procedure Q2(var AllowClose: Boolean)
    begin
        Log.Add('h.qe');
    end;

    [EventSubscriber(ObjectType::Page, Page::"PG CloseEnd Card H", OnClosePageEvent, '', false, false)]
    local procedure C3()
    begin
        Log.Add('h.ce');
    end;

    [EventSubscriber(ObjectType::Page, Page::"PG CloseEnd Document H", OnQueryClosePageEvent, '', false, false)]
    local procedure Q4(var AllowClose: Boolean)
    begin
        Log.Add('h.qe');
    end;

    [EventSubscriber(ObjectType::Page, Page::"PG CloseEnd Document H", OnClosePageEvent, '', false, false)]
    local procedure C5()
    begin
        Log.Add('h.ce');
    end;

    [EventSubscriber(ObjectType::Page, Page::"PG CloseEnd List H", OnQueryClosePageEvent, '', false, false)]
    local procedure Q6(var AllowClose: Boolean)
    begin
        Log.Add('h.qe');
    end;

    [EventSubscriber(ObjectType::Page, Page::"PG CloseEnd List H", OnClosePageEvent, '', false, false)]
    local procedure C7()
    begin
        Log.Add('h.ce');
    end;

    [EventSubscriber(ObjectType::Page, Page::"PG CloseEnd ListPlus H", OnQueryClosePageEvent, '', false, false)]
    local procedure Q8(var AllowClose: Boolean)
    begin
        Log.Add('h.qe');
    end;

    [EventSubscriber(ObjectType::Page, Page::"PG CloseEnd ListPlus H", OnClosePageEvent, '', false, false)]
    local procedure C9()
    begin
        Log.Add('h.ce');
    end;

    [EventSubscriber(ObjectType::Page, Page::"PG CloseEnd Worksheet H", OnQueryClosePageEvent, '', false, false)]
    local procedure Q10(var AllowClose: Boolean)
    begin
        Log.Add('h.qe');
    end;

    [EventSubscriber(ObjectType::Page, Page::"PG CloseEnd Worksheet H", OnClosePageEvent, '', false, false)]
    local procedure C11()
    begin
        Log.Add('h.ce');
    end;
}

codeunit 67119 "PG CloseEnd Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "PG CloseEnd Log";
        HeldP: TestPage "PG CloseEnd Card P";
        HeldS: TestPage "PG CloseEnd Card S";
        HeldH: TestPage "PG CloseEnd Card H";
        HeldV: TestPage "PG CloseEnd Card V";

    // CLAIM: PG CloseEnd, Card, P, Edit, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_P_Edit_A()
    var
        P: TestPage "PG CloseEnd Card P";
    begin
        Init();
        P.OpenEdit();
        P.First();
    end;

    // CLAIM: PG CloseEnd, Card, P, Edit, B: BC gives p.q None;p.c;|X1=one/ 
    [Test]
    procedure Card_P_Edit_B()
    begin
        Check(Log.Take() + '|' + Names(), 'p.q None;p.c;|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, Card, S, Edit, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_S_Edit_A()
    var
        P: TestPage "PG CloseEnd Card S";
    begin
        Init();
        P.OpenEdit();
        P.First();
    end;

    // CLAIM: PG CloseEnd, Card, S, Edit, B: BC gives p.qe;p.ce;|X1=one/ 
    [Test]
    procedure Card_S_Edit_B()
    begin
        Check(Log.Take() + '|' + Names(), 'p.qe;p.ce;|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, Card, H, Edit, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_H_Edit_A()
    var
        P: TestPage "PG CloseEnd Card H";
    begin
        Init();
        P.OpenEdit();
        P.First();
    end;

    // CLAIM: PG CloseEnd, Card, H, Edit, B: BC gives h.qe;h.ce;|X1=one/ 
    [Test]
    procedure Card_H_Edit_B()
    begin
        Check(Log.Take() + '|' + Names(), 'h.qe;h.ce;|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, Card, V, Edit, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_V_Edit_A()
    var
        P: TestPage "PG CloseEnd Card V";
    begin
        Init();
        P.OpenEdit();
        P.First();
    end;

    // CLAIM: PG CloseEnd, Card, V, Edit, B: BC gives |X1=one/ 
    [Test]
    procedure Card_V_Edit_B()
    begin
        Check(Log.Take() + '|' + Names(), '|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, Document, P, Edit, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Document_P_Edit_A()
    var
        P: TestPage "PG CloseEnd Document P";
    begin
        Init();
        P.OpenEdit();
        P.First();
    end;

    // CLAIM: PG CloseEnd, Document, P, Edit, B: BC gives p.q None;p.c;|X1=one/ 
    [Test]
    procedure Document_P_Edit_B()
    begin
        Check(Log.Take() + '|' + Names(), 'p.q None;p.c;|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, List, P, Edit, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure List_P_Edit_A()
    var
        P: TestPage "PG CloseEnd List P";
    begin
        Init();
        P.OpenEdit();
        P.First();
    end;

    // CLAIM: PG CloseEnd, List, P, Edit, B: BC gives p.q None;p.c;|X1=one/ 
    [Test]
    procedure List_P_Edit_B()
    begin
        Check(Log.Take() + '|' + Names(), 'p.q None;p.c;|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, List, S, Edit, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure List_S_Edit_A()
    var
        P: TestPage "PG CloseEnd List S";
    begin
        Init();
        P.OpenEdit();
        P.First();
    end;

    // CLAIM: PG CloseEnd, List, S, Edit, B: BC gives p.qe;p.ce;|X1=one/ 
    [Test]
    procedure List_S_Edit_B()
    begin
        Check(Log.Take() + '|' + Names(), 'p.qe;p.ce;|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, List, H, Edit, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure List_H_Edit_A()
    var
        P: TestPage "PG CloseEnd List H";
    begin
        Init();
        P.OpenEdit();
        P.First();
    end;

    // CLAIM: PG CloseEnd, List, H, Edit, B: BC gives h.qe;h.ce;|X1=one/ 
    [Test]
    procedure List_H_Edit_B()
    begin
        Check(Log.Take() + '|' + Names(), 'h.qe;h.ce;|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, List, V, Edit, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure List_V_Edit_A()
    var
        P: TestPage "PG CloseEnd List V";
    begin
        Init();
        P.OpenEdit();
        P.First();
    end;

    // CLAIM: PG CloseEnd, List, V, Edit, B: BC gives |X1=one/ 
    [Test]
    procedure List_V_Edit_B()
    begin
        Check(Log.Take() + '|' + Names(), '|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, ListPlus, P, Edit, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure ListPlus_P_Edit_A()
    var
        P: TestPage "PG CloseEnd ListPlus P";
    begin
        Init();
        P.OpenEdit();
        P.First();
    end;

    // CLAIM: PG CloseEnd, ListPlus, P, Edit, B: BC gives p.q None;p.c;|X1=one/ 
    [Test]
    procedure ListPlus_P_Edit_B()
    begin
        Check(Log.Take() + '|' + Names(), 'p.q None;p.c;|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, Worksheet, P, Edit, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Worksheet_P_Edit_A()
    var
        P: TestPage "PG CloseEnd Worksheet P";
    begin
        Init();
        P.OpenEdit();
        P.First();
    end;

    // CLAIM: PG CloseEnd, Worksheet, P, Edit, B: BC gives p.q None;p.c;|X1=one/ 
    [Test]
    procedure Worksheet_P_Edit_B()
    begin
        Check(Log.Take() + '|' + Names(), 'p.q None;p.c;|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, Card, P, View, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_P_View_A()
    var
        P: TestPage "PG CloseEnd Card P";
    begin
        Init();
        P.OpenView();
    end;

    // CLAIM: PG CloseEnd, Card, P, View, B: BC gives p.q None;p.c;|X1=one/ 
    [Test]
    procedure Card_P_View_B()
    begin
        Check(Log.Take() + '|' + Names(), 'p.q None;p.c;|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, Card, P, New, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_P_New_A()
    var
        P: TestPage "PG CloseEnd Card P";
    begin
        Init();
        P.OpenNew();
    end;

    // CLAIM: PG CloseEnd, Card, P, New, B: BC gives p.q None;p.c;|X1=one/ 
    [Test]
    procedure Card_P_New_B()
    begin
        Check(Log.Take() + '|' + Names(), 'p.q None;p.c;|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, Document, P, View, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Document_P_View_A()
    var
        P: TestPage "PG CloseEnd Document P";
    begin
        Init();
        P.OpenView();
    end;

    // CLAIM: PG CloseEnd, Document, P, View, B: BC gives p.q None;p.c;|X1=one/ 
    [Test]
    procedure Document_P_View_B()
    begin
        Check(Log.Take() + '|' + Names(), 'p.q None;p.c;|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, Document, P, New, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Document_P_New_A()
    var
        P: TestPage "PG CloseEnd Document P";
    begin
        Init();
        P.OpenNew();
    end;

    // CLAIM: PG CloseEnd, Document, P, New, B: BC gives p.q None;p.c;|X1=one/ 
    [Test]
    procedure Document_P_New_B()
    begin
        Check(Log.Take() + '|' + Names(), 'p.q None;p.c;|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, List, P, View, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure List_P_View_A()
    var
        P: TestPage "PG CloseEnd List P";
    begin
        Init();
        P.OpenView();
    end;

    // CLAIM: PG CloseEnd, List, P, View, B: BC gives p.q None;p.c;|X1=one/ 
    [Test]
    procedure List_P_View_B()
    begin
        Check(Log.Take() + '|' + Names(), 'p.q None;p.c;|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, List, P, New, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure List_P_New_A()
    var
        P: TestPage "PG CloseEnd List P";
    begin
        Init();
        P.OpenNew();
    end;

    // CLAIM: PG CloseEnd, List, P, New, B: BC gives p.q None;p.c;|X1=one/ 
    [Test]
    procedure List_P_New_B()
    begin
        Check(Log.Take() + '|' + Names(), 'p.q None;p.c;|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, Document, P, Value, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Document_P_Value_A()
    var
        P: TestPage "PG CloseEnd Document P";
    begin
        Init();
        P.OpenEdit();
        P.First();
        P.Name.SetValue('two');
    end;

    // CLAIM: PG CloseEnd, Document, P, Value, B: BC gives p.q None;p.c;|X1=two/ 
    [Test]
    procedure Document_P_Value_B()
    begin
        Check(Log.Take() + '|' + Names(), 'p.q None;p.c;|X1=two/ ');
    end;

    // CLAIM: PG CloseEnd, Document, S, Value, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Document_S_Value_A()
    var
        P: TestPage "PG CloseEnd Document S";
    begin
        Init();
        P.OpenEdit();
        P.First();
        P.Name.SetValue('two');
    end;

    // CLAIM: PG CloseEnd, Document, S, Value, B: BC gives p.qe;p.ce;|X1=two/ 
    [Test]
    procedure Document_S_Value_B()
    begin
        Check(Log.Take() + '|' + Names(), 'p.qe;p.ce;|X1=two/ ');
    end;

    // CLAIM: PG CloseEnd, Document, H, Value, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Document_H_Value_A()
    var
        P: TestPage "PG CloseEnd Document H";
    begin
        Init();
        P.OpenEdit();
        P.First();
        P.Name.SetValue('two');
    end;

    // CLAIM: PG CloseEnd, Document, H, Value, B: BC gives h.qe;h.ce;|X1=two/ 
    [Test]
    procedure Document_H_Value_B()
    begin
        Check(Log.Take() + '|' + Names(), 'h.qe;h.ce;|X1=two/ ');
    end;

    // CLAIM: PG CloseEnd, Document, V, Value, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Document_V_Value_A()
    var
        P: TestPage "PG CloseEnd Document V";
    begin
        Init();
        P.OpenEdit();
        P.First();
        P.Name.SetValue('two');
    end;

    // CLAIM: PG CloseEnd, Document, V, Value, B: BC gives |X1=two/ 
    [Test]
    procedure Document_V_Value_B()
    begin
        Check(Log.Take() + '|' + Names(), '|X1=two/ ');
    end;

    // CLAIM: PG CloseEnd, List, P, Value, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure List_P_Value_A()
    var
        P: TestPage "PG CloseEnd List P";
    begin
        Init();
        P.OpenEdit();
        P.First();
        P.Name.SetValue('two');
    end;

    // CLAIM: PG CloseEnd, List, P, Value, B: BC gives p.q None;p.c;|X1=two/ 
    [Test]
    procedure List_P_Value_B()
    begin
        Check(Log.Take() + '|' + Names(), 'p.q None;p.c;|X1=two/ ');
    end;

    // CLAIM: PG CloseEnd, ListPlus, P, Value, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure ListPlus_P_Value_A()
    var
        P: TestPage "PG CloseEnd ListPlus P";
    begin
        Init();
        P.OpenEdit();
        P.First();
        P.Name.SetValue('two');
    end;

    // CLAIM: PG CloseEnd, ListPlus, P, Value, B: BC gives p.q None;p.c;|X1=two/ 
    [Test]
    procedure ListPlus_P_Value_B()
    begin
        Check(Log.Take() + '|' + Names(), 'p.q None;p.c;|X1=two/ ');
    end;

    // CLAIM: PG CloseEnd, Worksheet, P, Value, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Worksheet_P_Value_A()
    var
        P: TestPage "PG CloseEnd Worksheet P";
    begin
        Init();
        P.OpenEdit();
        P.First();
        P.Name.SetValue('two');
    end;

    // CLAIM: PG CloseEnd, Worksheet, P, Value, B: BC gives p.q None;p.c;|X1=two/ 
    [Test]
    procedure Worksheet_P_Value_B()
    begin
        Check(Log.Take() + '|' + Names(), 'p.q None;p.c;|X1=two/ ');
    end;

    // CLAIM: PG CloseEnd, New, Card, Lookup, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    [HandlerFunctions('LookOk')]
    procedure New_Card_Lookup_A()
    var
        P: TestPage "PG CloseEnd Card H";
    begin
        Init();
        P.OpenNew();
        P.Rel.Lookup();
        Log.Add('T:' + Names());
    end;

    // CLAIM: PG CloseEnd, New, Card, Lookup, B: BC gives T:X1=one/ ;h.qe;h.ce;|=/L1 X1=one/ 
    [Test]
    procedure New_Card_Lookup_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:X1=one/ ;h.qe;h.ce;|=/L1 X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, New, Card, SetValue, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure New_Card_SetValue_A()
    var
        P: TestPage "PG CloseEnd Card H";
    begin
        Init();
        P.OpenNew();
        P.Rel.SetValue('L1');
        Log.Add('T:' + Names());
    end;

    // CLAIM: PG CloseEnd, New, Card, SetValue, B: BC gives T:=/ X1=one/ ;h.qe;h.ce;|=/L1 X1=one/ 
    [Test]
    procedure New_Card_SetValue_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:=/ X1=one/ ;h.qe;h.ce;|=/L1 X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, New, Card, Name, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure New_Card_Name_A()
    var
        P: TestPage "PG CloseEnd Card H";
    begin
        Init();
        P.OpenNew();
        P.Name.SetValue('new');
        Log.Add('T:' + Names());
    end;

    // CLAIM: PG CloseEnd, New, Card, Name, B: BC gives T:=/ X1=one/ ;h.qe;h.ce;|=new/ X1=one/ 
    [Test]
    procedure New_Card_Name_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:=/ X1=one/ ;h.qe;h.ce;|=new/ X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, New, Card, Key, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure New_Card_Key_A()
    var
        P: TestPage "PG CloseEnd Card H";
    begin
        Init();
        P.OpenNew();
        P.Code.SetValue('X2');
        Log.Add('T:' + Names());
    end;

    // CLAIM: PG CloseEnd, New, Card, Key, B: BC gives T:X1=one/ ;h.qe;h.ce;|X1=one/ X2=/ 
    [Test]
    procedure New_Card_Key_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:X1=one/ ;h.qe;h.ce;|X1=one/ X2=/ ');
    end;

    // CLAIM: PG CloseEnd, New, Document, Lookup, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    [HandlerFunctions('LookOk')]
    procedure New_Document_Lookup_A()
    var
        P: TestPage "PG CloseEnd Document H";
    begin
        Init();
        P.OpenNew();
        P.Rel.Lookup();
        Log.Add('T:' + Names());
    end;

    // CLAIM: PG CloseEnd, New, Document, Lookup, B: BC gives T:X1=one/ ;h.qe;h.ce;|=/L1 X1=one/ 
    [Test]
    procedure New_Document_Lookup_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:X1=one/ ;h.qe;h.ce;|=/L1 X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, New, Document, SetValue, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure New_Document_SetValue_A()
    var
        P: TestPage "PG CloseEnd Document H";
    begin
        Init();
        P.OpenNew();
        P.Rel.SetValue('L1');
        Log.Add('T:' + Names());
    end;

    // CLAIM: PG CloseEnd, New, Document, SetValue, B: BC gives T:=/ X1=one/ ;h.qe;h.ce;|=/L1 X1=one/ 
    [Test]
    procedure New_Document_SetValue_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:=/ X1=one/ ;h.qe;h.ce;|=/L1 X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, New, Document, Name, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure New_Document_Name_A()
    var
        P: TestPage "PG CloseEnd Document H";
    begin
        Init();
        P.OpenNew();
        P.Name.SetValue('new');
        Log.Add('T:' + Names());
    end;

    // CLAIM: PG CloseEnd, New, Document, Name, B: BC gives T:=/ X1=one/ ;h.qe;h.ce;|=new/ X1=one/ 
    [Test]
    procedure New_Document_Name_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:=/ X1=one/ ;h.qe;h.ce;|=new/ X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, New, Document, Key, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure New_Document_Key_A()
    var
        P: TestPage "PG CloseEnd Document H";
    begin
        Init();
        P.OpenNew();
        P.Code.SetValue('X2');
        Log.Add('T:' + Names());
    end;

    // CLAIM: PG CloseEnd, New, Document, Key, B: BC gives T:X1=one/ ;h.qe;h.ce;|X1=one/ X2=/ 
    [Test]
    procedure New_Document_Key_B()
    begin
        Check(Log.Take() + '|' + Names(), 'T:X1=one/ ;h.qe;h.ce;|X1=one/ X2=/ ');
    end;

    // CLAIM: PG CloseEnd, Card, Fail, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_Fail_A()
    var
        P: TestPage "PG CloseEnd Card H";
    begin
        Init();
        P.OpenEdit();
        P.First();
        Log.Fail('Error');
        P.Name.SetValue('two');
    end;

    // CLAIM: PG CloseEnd, Card, Fail, B: BC gives t.mod;|X1=one/ 
    [Test]
    procedure Card_Fail_B()
    begin
        Check(Log.Take() + '|' + Names(), 't.mod;|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, Card, FailField, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_FailField_A()
    var
        P: TestPage "PG CloseEnd Card H";
    begin
        Init();
        P.OpenEdit();
        P.First();
        Log.Fail('TestField');
        P.Name.SetValue('two');
    end;

    // CLAIM: PG CloseEnd, Card, FailField, B: BC gives t.mod;|X1=one/ 
    [Test]
    procedure Card_FailField_B()
    begin
        Check(Log.Take() + '|' + Names(), 't.mod;|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, Card, FailEmpty, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_FailEmpty_A()
    var
        P: TestPage "PG CloseEnd Card H";
    begin
        Init();
        P.OpenEdit();
        P.First();
        Log.Fail('Empty');
        P.Name.SetValue('two');
    end;

    // CLAIM: PG CloseEnd, Card, FailEmpty, B: BC gives t.mod;|X1=one/ 
    [Test]
    procedure Card_FailEmpty_B()
    begin
        Check(Log.Take() + '|' + Names(), 't.mod;|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, Card, Invalid, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_Invalid_A()
    var
        P: TestPage "PG CloseEnd Card H";
    begin
        Init();
        P.OpenEdit();
        P.First();
        asserterror P.Checked.SetValue('bad');
    end;

    // CLAIM: PG CloseEnd, Card, Invalid, B: BC gives |X1=one/ 
    [Test]
    procedure Card_Invalid_B()
    begin
        Check(Log.Take() + '|' + Names(), '|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, Card, ValidInvalid, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_ValidInvalid_A()
    var
        P: TestPage "PG CloseEnd Card H";
    begin
        Init();
        P.OpenEdit();
        P.First();
        P.Name.SetValue('two');
        asserterror P.Checked.SetValue('bad');
    end;

    // CLAIM: PG CloseEnd, Card, ValidInvalid, B: BC gives |X1=one/ 
    [Test]
    procedure Card_ValidInvalid_B()
    begin
        Check(Log.Take() + '|' + Names(), '|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, Card, Gone, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Card_Gone_A()
    var
        P: TestPage "PG CloseEnd Card H";
        Row: Record "PG CloseEnd Row";
    begin
        Init();
        P.OpenEdit();
        P.First();
        Row.Get('X1');
        Row.Delete();
    end;

    // CLAIM: PG CloseEnd, Card, Gone, B: BC gives h.qe;h.ce;|
    [Test]
    procedure Card_Gone_B()
    begin
        Check(Log.Take() + '|' + Names(), 'h.qe;h.ce;|');
    end;

    // CLAIM: PG CloseEnd, Document, Fail, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Document_Fail_A()
    var
        P: TestPage "PG CloseEnd Document H";
    begin
        Init();
        P.OpenEdit();
        P.First();
        Log.Fail('Error');
        P.Name.SetValue('two');
    end;

    // CLAIM: PG CloseEnd, Document, Fail, B: BC gives t.mod;|X1=one/ 
    [Test]
    procedure Document_Fail_B()
    begin
        Check(Log.Take() + '|' + Names(), 't.mod;|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, Document, FailField, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Document_FailField_A()
    var
        P: TestPage "PG CloseEnd Document H";
    begin
        Init();
        P.OpenEdit();
        P.First();
        Log.Fail('TestField');
        P.Name.SetValue('two');
    end;

    // CLAIM: PG CloseEnd, Document, FailField, B: BC gives t.mod;|X1=one/ 
    [Test]
    procedure Document_FailField_B()
    begin
        Check(Log.Take() + '|' + Names(), 't.mod;|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, Document, FailEmpty, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Document_FailEmpty_A()
    var
        P: TestPage "PG CloseEnd Document H";
    begin
        Init();
        P.OpenEdit();
        P.First();
        Log.Fail('Empty');
        P.Name.SetValue('two');
    end;

    // CLAIM: PG CloseEnd, Document, FailEmpty, B: BC gives t.mod;|X1=one/ 
    [Test]
    procedure Document_FailEmpty_B()
    begin
        Check(Log.Take() + '|' + Names(), 't.mod;|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, Document, Invalid, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Document_Invalid_A()
    var
        P: TestPage "PG CloseEnd Document H";
    begin
        Init();
        P.OpenEdit();
        P.First();
        asserterror P.Checked.SetValue('bad');
    end;

    // CLAIM: PG CloseEnd, Document, Invalid, B: BC gives |X1=one/ 
    [Test]
    procedure Document_Invalid_B()
    begin
        Check(Log.Take() + '|' + Names(), '|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, Document, ValidInvalid, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Document_ValidInvalid_A()
    var
        P: TestPage "PG CloseEnd Document H";
    begin
        Init();
        P.OpenEdit();
        P.First();
        P.Name.SetValue('two');
        asserterror P.Checked.SetValue('bad');
    end;

    // CLAIM: PG CloseEnd, Document, ValidInvalid, B: BC gives |X1=one/ 
    [Test]
    procedure Document_ValidInvalid_B()
    begin
        Check(Log.Take() + '|' + Names(), '|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, Document, Gone, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Document_Gone_A()
    var
        P: TestPage "PG CloseEnd Document H";
        Row: Record "PG CloseEnd Row";
    begin
        Init();
        P.OpenEdit();
        P.First();
        Row.Get('X1');
        Row.Delete();
    end;

    // CLAIM: PG CloseEnd, Document, Gone, B: BC gives h.qe;h.ce;|
    [Test]
    procedure Document_Gone_B()
    begin
        Check(Log.Take() + '|' + Names(), 'h.qe;h.ce;|');
    end;

    // CLAIM: PG CloseEnd, List, Fail, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure List_Fail_A()
    var
        P: TestPage "PG CloseEnd List H";
    begin
        Init();
        P.OpenEdit();
        P.First();
        Log.Fail('Error');
        P.Name.SetValue('two');
    end;

    // CLAIM: PG CloseEnd, List, Fail, B: BC gives t.mod;|X1=one/ 
    [Test]
    procedure List_Fail_B()
    begin
        Check(Log.Take() + '|' + Names(), 't.mod;|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, List, Invalid, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure List_Invalid_A()
    var
        P: TestPage "PG CloseEnd List H";
    begin
        Init();
        P.OpenEdit();
        P.First();
        asserterror P.Checked.SetValue('bad');
    end;

    // CLAIM: PG CloseEnd, List, Invalid, B: BC gives |X1=one/ 
    [Test]
    procedure List_Invalid_B()
    begin
        Check(Log.Take() + '|' + Names(), '|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, List, Gone, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure List_Gone_A()
    var
        P: TestPage "PG CloseEnd List H";
        Row: Record "PG CloseEnd Row";
    begin
        Init();
        P.OpenEdit();
        P.First();
        Row.Get('X1');
        Row.Delete();
    end;

    // CLAIM: PG CloseEnd, List, Gone, B: BC gives h.qe;h.ce;|
    [Test]
    procedure List_Gone_B()
    begin
        Check(Log.Take() + '|' + Names(), 'h.qe;h.ce;|');
    end;

    // CLAIM: PG CloseEnd, ListPlus, Fail, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure ListPlus_Fail_A()
    var
        P: TestPage "PG CloseEnd ListPlus H";
    begin
        Init();
        P.OpenEdit();
        P.First();
        Log.Fail('Error');
        P.Name.SetValue('two');
    end;

    // CLAIM: PG CloseEnd, ListPlus, Fail, B: BC gives t.mod;|X1=one/ 
    [Test]
    procedure ListPlus_Fail_B()
    begin
        Check(Log.Take() + '|' + Names(), 't.mod;|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, ListPlus, Invalid, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure ListPlus_Invalid_A()
    var
        P: TestPage "PG CloseEnd ListPlus H";
    begin
        Init();
        P.OpenEdit();
        P.First();
        asserterror P.Checked.SetValue('bad');
    end;

    // CLAIM: PG CloseEnd, ListPlus, Invalid, B: BC gives |X1=one/ 
    [Test]
    procedure ListPlus_Invalid_B()
    begin
        Check(Log.Take() + '|' + Names(), '|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, ListPlus, Gone, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure ListPlus_Gone_A()
    var
        P: TestPage "PG CloseEnd ListPlus H";
        Row: Record "PG CloseEnd Row";
    begin
        Init();
        P.OpenEdit();
        P.First();
        Row.Get('X1');
        Row.Delete();
    end;

    // CLAIM: PG CloseEnd, ListPlus, Gone, B: BC gives h.qe;h.ce;|
    [Test]
    procedure ListPlus_Gone_B()
    begin
        Check(Log.Take() + '|' + Names(), 'h.qe;h.ce;|');
    end;

    // CLAIM: PG CloseEnd, Worksheet, Fail, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Worksheet_Fail_A()
    var
        P: TestPage "PG CloseEnd Worksheet H";
    begin
        Init();
        P.OpenEdit();
        P.First();
        Log.Fail('Error');
        P.Name.SetValue('two');
    end;

    // CLAIM: PG CloseEnd, Worksheet, Fail, B: BC gives t.mod;|X1=one/ 
    [Test]
    procedure Worksheet_Fail_B()
    begin
        Check(Log.Take() + '|' + Names(), 't.mod;|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, Worksheet, Invalid, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Worksheet_Invalid_A()
    var
        P: TestPage "PG CloseEnd Worksheet H";
    begin
        Init();
        P.OpenEdit();
        P.First();
        asserterror P.Checked.SetValue('bad');
    end;

    // CLAIM: PG CloseEnd, Worksheet, Invalid, B: BC gives |X1=one/ 
    [Test]
    procedure Worksheet_Invalid_B()
    begin
        Check(Log.Take() + '|' + Names(), '|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, Worksheet, Gone, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure Worksheet_Gone_A()
    var
        P: TestPage "PG CloseEnd Worksheet H";
        Row: Record "PG CloseEnd Row";
    begin
        Init();
        P.OpenEdit();
        P.First();
        Row.Get('X1');
        Row.Delete();
    end;

    // CLAIM: PG CloseEnd, Worksheet, Gone, B: BC gives h.qe;h.ce;|
    [Test]
    procedure Worksheet_Gone_B()
    begin
        Check(Log.Take() + '|' + Names(), 'h.qe;h.ce;|');
    end;

    [ModalPageHandler]
    procedure LookOk(var P: TestPage "PG CloseEnd Look List")
    begin
        P.First();
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCloseTempCard(var P: TestPage "PG CloseEnd Temp Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCloseTempDocument(var P: TestPage "PG CloseEnd Temp Document")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCloseTempList(var P: TestPage "PG CloseEnd Temp List")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCloseTempListPlus(var P: TestPage "PG CloseEnd Temp ListPlus")
    begin
        P.Close();
    end;

    // CLAIM: PG CloseEnd, InsFail, Card, End, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure InsFail_Card_End_A()
    var
        P: TestPage "PG CloseEnd Temp Card";
    begin
        Init();
        P.OpenNew();
        P.Label.SetValue('Draft');
        TraceClose(TryCloseTempCard(P));
        Log.Add('T:--');
    end;

    // CLAIM: PG CloseEnd, InsFail, Card, End, B: BC gives ins Draft;T:TestWrapped:The record in table PG CloseEnd Temp Row already exists. Identification fields and values: Id='{00000000-0000-0000-0000-000000000000}';T:--;
    [Test]
    procedure InsFail_Card_End_B()
    begin
        Check(Log.Take(), 'ins Draft;T:TestWrapped:The record in table PG CloseEnd Temp Row already exists. Identification fields and values: Id=''{00000000-0000-0000-0000-000000000000}'';T:--;');
    end;

    // CLAIM: PG CloseEnd, InsFail, Card, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure InsFail_Card_Close_A()
    var
        P: TestPage "PG CloseEnd Temp Card";
    begin
        Init();
        P.OpenNew();
        P.Label.SetValue('Draft');
        TraceClose(TryCloseTempCard(P));
        Log.Add('T:--');
        TraceClose(TryCloseTempCard(P));
        Log.Add('T:--');
    end;

    // CLAIM: PG CloseEnd, InsFail, Card, Close, B: BC gives ins Draft;T:TestWrapped:The record in table PG CloseEnd Temp Row already exists. Identification fields and values: Id='{00000000-0000-0000-0000-000000000000}';T:--;T:ok;T:--;
    [Test]
    procedure InsFail_Card_Close_B()
    begin
        Check(Log.Take(), 'ins Draft;T:TestWrapped:The record in table PG CloseEnd Temp Row already exists. Identification fields and values: Id=''{00000000-0000-0000-0000-000000000000}'';T:--;T:ok;T:--;');
    end;

    // CLAIM: PG CloseEnd, InsFail, Document, End, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure InsFail_Document_End_A()
    var
        P: TestPage "PG CloseEnd Temp Document";
    begin
        Init();
        P.OpenNew();
        P.Label.SetValue('Draft');
        TraceClose(TryCloseTempDocument(P));
        Log.Add('T:--');
    end;

    // CLAIM: PG CloseEnd, InsFail, Document, End, B: BC gives ins Draft;T:TestWrapped:The record in table PG CloseEnd Temp Row already exists. Identification fields and values: Id='{00000000-0000-0000-0000-000000000000}';T:--;
    [Test]
    procedure InsFail_Document_End_B()
    begin
        Check(Log.Take(), 'ins Draft;T:TestWrapped:The record in table PG CloseEnd Temp Row already exists. Identification fields and values: Id=''{00000000-0000-0000-0000-000000000000}'';T:--;');
    end;

    // CLAIM: PG CloseEnd, InsFail, Document, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure InsFail_Document_Close_A()
    var
        P: TestPage "PG CloseEnd Temp Document";
    begin
        Init();
        P.OpenNew();
        P.Label.SetValue('Draft');
        TraceClose(TryCloseTempDocument(P));
        Log.Add('T:--');
        TraceClose(TryCloseTempDocument(P));
        Log.Add('T:--');
    end;

    // CLAIM: PG CloseEnd, InsFail, Document, Close, B: BC gives ins Draft;T:TestWrapped:The record in table PG CloseEnd Temp Row already exists. Identification fields and values: Id='{00000000-0000-0000-0000-000000000000}';T:--;T:ok;T:--;
    [Test]
    procedure InsFail_Document_Close_B()
    begin
        Check(Log.Take(), 'ins Draft;T:TestWrapped:The record in table PG CloseEnd Temp Row already exists. Identification fields and values: Id=''{00000000-0000-0000-0000-000000000000}'';T:--;T:ok;T:--;');
    end;

    // CLAIM: PG CloseEnd, InsFail, List, End, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure InsFail_List_End_A()
    var
        P: TestPage "PG CloseEnd Temp List";
    begin
        Init();
        P.OpenNew();
        P.Label.SetValue('Draft');
        TraceClose(TryCloseTempList(P));
        Log.Add('T:--');
    end;

    // CLAIM: PG CloseEnd, InsFail, List, End, B: BC gives ins Draft;T:TestWrapped:The record in table PG CloseEnd Temp Row already exists. Identification fields and values: Id='{00000000-0000-0000-0000-000000000000}';T:--;
    [Test]
    procedure InsFail_List_End_B()
    begin
        Check(Log.Take(), 'ins Draft;T:TestWrapped:The record in table PG CloseEnd Temp Row already exists. Identification fields and values: Id=''{00000000-0000-0000-0000-000000000000}'';T:--;');
    end;

    // CLAIM: PG CloseEnd, InsFail, List, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure InsFail_List_Close_A()
    var
        P: TestPage "PG CloseEnd Temp List";
    begin
        Init();
        P.OpenNew();
        P.Label.SetValue('Draft');
        TraceClose(TryCloseTempList(P));
        Log.Add('T:--');
        TraceClose(TryCloseTempList(P));
        Log.Add('T:--');
    end;

    // CLAIM: PG CloseEnd, InsFail, List, Close, B: BC gives ins Draft;T:TestWrapped:The record in table PG CloseEnd Temp Row already exists. Identification fields and values: Id='{00000000-0000-0000-0000-000000000000}';T:--;T:ok;T:--;
    [Test]
    procedure InsFail_List_Close_B()
    begin
        Check(Log.Take(), 'ins Draft;T:TestWrapped:The record in table PG CloseEnd Temp Row already exists. Identification fields and values: Id=''{00000000-0000-0000-0000-000000000000}'';T:--;T:ok;T:--;');
    end;

    // CLAIM: PG CloseEnd, InsFail, ListPlus, End, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure InsFail_ListPlus_End_A()
    var
        P: TestPage "PG CloseEnd Temp ListPlus";
    begin
        Init();
        P.OpenNew();
        P.Label.SetValue('Draft');
        TraceClose(TryCloseTempListPlus(P));
        Log.Add('T:--');
    end;

    // CLAIM: PG CloseEnd, InsFail, ListPlus, End, B: BC gives ins Draft;T:TestWrapped:The record in table PG CloseEnd Temp Row already exists. Identification fields and values: Id='{00000000-0000-0000-0000-000000000000}';T:--;
    [Test]
    procedure InsFail_ListPlus_End_B()
    begin
        Check(Log.Take(), 'ins Draft;T:TestWrapped:The record in table PG CloseEnd Temp Row already exists. Identification fields and values: Id=''{00000000-0000-0000-0000-000000000000}'';T:--;');
    end;

    // CLAIM: PG CloseEnd, InsFail, ListPlus, Close, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure InsFail_ListPlus_Close_A()
    var
        P: TestPage "PG CloseEnd Temp ListPlus";
    begin
        Init();
        P.OpenNew();
        P.Label.SetValue('Draft');
        TraceClose(TryCloseTempListPlus(P));
        Log.Add('T:--');
        TraceClose(TryCloseTempListPlus(P));
        Log.Add('T:--');
    end;

    // CLAIM: PG CloseEnd, InsFail, ListPlus, Close, B: BC gives ins Draft;T:TestWrapped:The record in table PG CloseEnd Temp Row already exists. Identification fields and values: Id='{00000000-0000-0000-0000-000000000000}';T:--;T:ok;T:--;
    [Test]
    procedure InsFail_ListPlus_Close_B()
    begin
        Check(Log.Take(), 'ins Draft;T:TestWrapped:The record in table PG CloseEnd Temp Row already exists. Identification fields and values: Id=''{00000000-0000-0000-0000-000000000000}'';T:--;T:ok;T:--;');
    end;

    local procedure TraceClose(Closed: Boolean)
    begin
        if Closed then
            Log.Add('T:ok')
        else
            Log.Add('T:' + GetLastErrorCode() + ':' + GetLastErrorText());
    end;

    // CLAIM: PG CloseEnd, Card, P, Global, A: opens the page on a TestPage the codeunit declares and leaves it open.
    [Test]
    procedure Card_P_Global_A()
    begin
        Init();
        HeldP.OpenEdit();
        HeldP.First();
    end;

    // CLAIM: PG CloseEnd, Card, P, Global, B: BC gives |X1=one/ 
    [Test]
    procedure Card_P_Global_B()
    begin
        Check(Log.Take() + '|' + Names(), '|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, Card, P, Global, C: Close() on that TestPage in the next test method; BC gives p.q None;p.c;|X1=one/ 
    [Test]
    procedure Card_P_Global_C()
    begin
        HeldP.Close();
        Check(Log.Take() + '|' + Names(), 'p.q None;p.c;|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, Card, S, Global, A: opens the page on a TestPage the codeunit declares and leaves it open.
    [Test]
    procedure Card_S_Global_A()
    begin
        Init();
        HeldS.OpenEdit();
        HeldS.First();
    end;

    // CLAIM: PG CloseEnd, Card, S, Global, B: BC gives |X1=one/ 
    [Test]
    procedure Card_S_Global_B()
    begin
        Check(Log.Take() + '|' + Names(), '|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, Card, S, Global, C: Close() on that TestPage in the next test method; BC gives p.qe;p.ce;|X1=one/ 
    [Test]
    procedure Card_S_Global_C()
    begin
        HeldS.Close();
        Check(Log.Take() + '|' + Names(), 'p.qe;p.ce;|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, Card, H, Global, A: opens the page on a TestPage the codeunit declares and leaves it open.
    [Test]
    procedure Card_H_Global_A()
    begin
        Init();
        HeldH.OpenEdit();
        HeldH.First();
    end;

    // CLAIM: PG CloseEnd, Card, H, Global, B: BC gives |X1=one/ 
    [Test]
    procedure Card_H_Global_B()
    begin
        Check(Log.Take() + '|' + Names(), '|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, Card, H, Global, C: Close() on that TestPage in the next test method; BC gives h.qe;h.ce;|X1=one/ 
    [Test]
    procedure Card_H_Global_C()
    begin
        HeldH.Close();
        Check(Log.Take() + '|' + Names(), 'h.qe;h.ce;|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, Card, V, Global, A: opens the page on a TestPage the codeunit declares and leaves it open.
    [Test]
    procedure Card_V_Global_A()
    begin
        Init();
        HeldV.OpenEdit();
        HeldV.First();
    end;

    // CLAIM: PG CloseEnd, Card, V, Global, B: BC gives |X1=one/ 
    [Test]
    procedure Card_V_Global_B()
    begin
        Check(Log.Take() + '|' + Names(), '|X1=one/ ');
    end;

    // CLAIM: PG CloseEnd, Card, V, Global, C: Close() on that TestPage in the next test method; BC gives |X1=one/ 
    [Test]
    procedure Card_V_Global_C()
    begin
        HeldV.Close();
        Check(Log.Take() + '|' + Names(), '|X1=one/ ');
    end;

    local procedure Init()
    var
        Row: Record "PG CloseEnd Row";
        Look: Record "PG CloseEnd Look";
    begin
        Log.Fail('');
        Row.DeleteAll();
        Row.Code := 'X1';
        Row.Name := 'one';
        Row.Insert();
        Look.DeleteAll();
        Look.Code := 'L1';
        Look.Insert();
        Log.Take();
    end;

    local procedure Names() T: Text
    var
        Row: Record "PG CloseEnd Row";
    begin
        if Row.FindSet() then
            repeat
                T += Row.Code + '=' + Row.Name + '/' + Row.Rel + ' ';
            until Row.Next() = 0;
    end;

    local procedure Check(Actual: Text; Expected: Text)
    begin
        Assert.AreEqual(Expected, Actual, 'What ran');
    end;
}
