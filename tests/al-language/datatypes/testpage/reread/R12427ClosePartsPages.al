// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onqueryclosepage-page-trigger
// Scope: in-scope
// Fixtures used: none
// Probe: al-runner issues 12427 and 12428. Objects of the tests in R12427CloseTests.al about pages with parts, hidden
//   parts, subscribers and a page without OnFindRecord. Faults is a list of "<trigger><tag>=<answer>;", for example
//   "Qa=no;" or "Zas=err;". Tags: a, b, c, p = part, h = page, s = sub card subscriber; a final s = subscriber.
//   Q = OnQueryClosePage, Z = OnClosePage. No tests here.
// BC versions: 27, 28, 29

table 86620 "RCP Row"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Txt; Text[30]) { }
        field(3; Kind; Code[10]) { }
    }
    keys { key(PK; "No.") { } }
}

table 86621 "RCP Line"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Txt; Text[30]) { }
    }
    keys { key(PK; "No.", "Line No.") { } }
}

codeunit 86620 "RCP State"
{
    SingleInstance = true;

    var
        Buf: Text;
        Faults: Text;

    procedure Setup(NewFaults: Text)
    begin
        Faults := ';' + NewFaults;
        Buf := '';
    end;

    procedure ClearFaults()
    begin
        Faults := '';
    end;

    procedure Add(T: Text)
    begin
        Buf += T + ' ';
    end;

    procedure Take() T: Text
    begin
        T := Buf.Trim();
        Buf := '';
    end;

    local procedure Has(Where: Text; Answer: Text): Boolean
    begin
        exit(Faults.Contains(';' + Where + '=' + Answer + ';'));
    end;

    local procedure Raise(Where: Text)
    var
        Row: Record "RCP Row";
    begin
        if Has(Where, 'err') then
            Error('%1 raised', Where);
        if Has(Where, 'empty') then
            Error('');
        if Has(Where, 'get') then
            Row.Get('NONE');
    end;

    procedure QueryClose(Tag: Text; CloseAction: Text): Boolean
    begin
        Add('Q' + Tag + ':' + CloseAction);
        Raise('Q' + Tag);
        if Has('Q' + Tag, 'confirm') then
            exit(Confirm('close?'));
        exit(not Has('Q' + Tag, 'no'));
    end;

    procedure Closing(Tag: Text)
    begin
        Add('Z' + Tag);
        Raise('Z' + Tag);
    end;
}

codeunit 86621 "RCP Subscriber"
{
    var
        State: Codeunit "RCP State";

    [EventSubscriber(ObjectType::Page, Page::"RCP Sub Card", 'OnQueryClosePageEvent', '', false, false)]
    local procedure OnQuerySub(var Rec: Record "RCP Row"; var AllowClose: Boolean)
    begin
        if not State.QueryClose('s', Rec."No.") then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"RCP Sub Card", 'OnClosePageEvent', '', false, false)]
    local procedure OnCloseSub(var Rec: Record "RCP Row")
    begin
        State.Closing('s');
    end;

    [EventSubscriber(ObjectType::Page, Page::"RCP Host", 'OnClosePageEvent', '', false, false)]
    local procedure OnCloseHost(var Rec: Record "RCP Row")
    begin
        State.Closing('hs');
    end;

    [EventSubscriber(ObjectType::Page, Page::"RCP Part A", 'OnQueryClosePageEvent', '', false, false)]
    local procedure OnQueryPart(var Rec: Record "RCP Line"; var AllowClose: Boolean)
    begin
        if not State.QueryClose('as', Rec."No.") then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"RCP Part A", 'OnClosePageEvent', '', false, false)]
    local procedure OnClosePart(var Rec: Record "RCP Line")
    begin
        State.Closing('as');
    end;
}

codeunit 86622 "RCP More State"
{
    SingleInstance = true;

    var
        Faults: Text;

    procedure Setup(NewFaults: Text)
    begin
        Faults := ';' + NewFaults;
    end;

    procedure Has(Fault: Text): Boolean
    begin
        exit(Faults.Contains(';' + Fault + ';'));
    end;

    procedure Extra(Where: Text)
    var
        Line: Record "RCP Line";
    begin
        if Has(Where + '=msg') then
            Message('%1 says', Where);
        if Has(Where + '=wrerr') then begin
            Line."No." := 'W';
            Line."Line No." := 1;
            Line.Insert();
            Error('%1 wrote', Where);
        end;
    end;
}

// Logs the AllowClose it is given and answers it unless a fault is set.
codeunit 86623 "RCP More Subscriber"
{
    var
        State: Codeunit "RCP State";
        More: Codeunit "RCP More State";

    local procedure Query(Tag: Text; No: Code[10]; var AllowClose: Boolean)
    begin
        State.Add('Q' + Tag + ':' + No + ':' + Format(AllowClose, 0, 9));
        if More.Has('Q' + Tag + '=no') then
            AllowClose := false;
        if More.Has('Q' + Tag + '=force') then
            AllowClose := true;
    end;

    [EventSubscriber(ObjectType::Page, Page::"RCP Both Host", 'OnQueryClosePageEvent', '', false, false)]
    local procedure OnQueryHost(var Rec: Record "RCP Row"; var AllowClose: Boolean)
    begin
        Query('bs', Rec."No.", AllowClose);
    end;

    [EventSubscriber(ObjectType::Page, Page::"RCP Both Part", 'OnQueryClosePageEvent', '', false, false)]
    local procedure OnQueryPart(var Rec: Record "RCP Line"; var AllowClose: Boolean)
    begin
        Query('ps', Rec."No.", AllowClose);
    end;
}

page 86620 "RCP Part A"
{
    PageType = ListPart;
    SourceTable = "RCP Line";
    layout
    {
        area(Content)
        {
            repeater(R) { field(Txt; Rec.Txt) { ApplicationArea = All; } }
        }
    }
    var
        State: Codeunit "RCP State";

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(State.QueryClose('a', Format(CloseAction)));
    end;

    trigger OnClosePage()
    begin
        State.Closing('a');
    end;
}

page 86621 "RCP Part B"
{
    PageType = CardPart;
    SourceTable = "RCP Line";
    layout
    {
        area(Content)
        {
            field(Txt; Rec.Txt) { ApplicationArea = All; }
        }
    }
    var
        State: Codeunit "RCP State";

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(State.QueryClose('b', Format(CloseAction)));
    end;

    trigger OnClosePage()
    begin
        State.Closing('b');
    end;
}

page 86622 "RCP Part C"
{
    PageType = CardPart;
    SourceTable = "RCP Line";
    layout
    {
        area(Content)
        {
            field(Txt; Rec.Txt) { ApplicationArea = All; }
        }
    }
    var
        State: Codeunit "RCP State";

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(State.QueryClose('c', Format(CloseAction)));
    end;

    trigger OnClosePage()
    begin
        State.Closing('c');
    end;
}

page 86623 "RCP Sub Card"
{
    PageType = Card;
    SourceTable = "RCP Row";
    SourceTableView = where(Kind = const('A'));
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Own) { ApplicationArea = All; trigger OnAction() begin State.Add('own'); end; }
        }
    }
    var
        State: Codeunit "RCP State";

    trigger OnAfterGetRecord()
    begin
        State.Add('G' + Rec."No.");
    end;
}

page 86624 "RCP Host"
{
    PageType = Card;
    SourceTable = "RCP Row";
    SourceTableView = where(Kind = const('A'));
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(A; "RCP Part A") { ApplicationArea = All; SubPageLink = "No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Own) { ApplicationArea = All; trigger OnAction() begin State.Add('own'); end; }
        }
    }
    var
        State: Codeunit "RCP State";

    trigger OnAfterGetRecord()
    begin
        State.Add('G' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        State.Add('C' + Rec."No.");
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(State.QueryClose('h', Format(CloseAction)));
    end;

    trigger OnClosePage()
    begin
        State.Closing('h');
    end;
}

page 86625 "RCP Doc"
{
    PageType = Document;
    SourceTable = "RCP Row";
    SourceTableView = where(Kind = const('A'));
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(A; "RCP Part A") { ApplicationArea = All; SubPageLink = "No." = field("No."); }
            part(B; "RCP Part B") { ApplicationArea = All; SubPageLink = "No." = field("No."); }
        }
        area(FactBoxes)
        {
            part(C; "RCP Part C") { ApplicationArea = All; SubPageLink = "No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Own) { ApplicationArea = All; trigger OnAction() begin State.Add('own'); end; }
        }
    }
    var
        State: Codeunit "RCP State";

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(State.QueryClose('h', Format(CloseAction)));
    end;

    trigger OnClosePage()
    begin
        State.Closing('h');
    end;
}

page 86626 "RCP Hidden Last"
{
    PageType = Card;
    SourceTable = "RCP Row";
    SourceTableView = where(Kind = const('A'));
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(A; "RCP Part A") { ApplicationArea = All; SubPageLink = "No." = field("No."); }
            part(B; "RCP Part B") { ApplicationArea = All; SubPageLink = "No." = field("No."); Visible = ShowIt; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Own) { ApplicationArea = All; trigger OnAction() begin State.Add('own'); end; }
        }
    }
    var
        State: Codeunit "RCP State";
        ShowIt: Boolean;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(State.QueryClose('h', Format(CloseAction)));
    end;

    trigger OnClosePage()
    begin
        State.Closing('h');
    end;
}

page 86627 "RCP Hidden First"
{
    PageType = Card;
    SourceTable = "RCP Row";
    SourceTableView = where(Kind = const('A'));
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(B; "RCP Part B") { ApplicationArea = All; SubPageLink = "No." = field("No."); Visible = ShowIt; }
            part(A; "RCP Part A") { ApplicationArea = All; SubPageLink = "No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Own) { ApplicationArea = All; trigger OnAction() begin State.Add('own'); end; }
        }
    }
    var
        State: Codeunit "RCP State";
        ShowIt: Boolean;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(State.QueryClose('h', Format(CloseAction)));
    end;

    trigger OnClosePage()
    begin
        State.Closing('h');
    end;
}

page 86628 "RCP No Find"
{
    PageType = Card;
    SourceTable = "RCP Row";
    SourceTableView = where(Kind = const('A'));
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Txt; Rec.Txt) { ApplicationArea = All; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Own) { ApplicationArea = All; trigger OnAction() begin State.Add('own' + Rec."No."); end; }
        }
    }
    var
        State: Codeunit "RCP State";

    trigger OnAfterGetRecord()
    begin
        State.Add('G' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        State.Add('C' + Rec."No.");
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(State.QueryClose('h', Format(CloseAction)));
    end;

    trigger OnClosePage()
    begin
        State.Closing('h');
    end;
}

page 86629 "RCP Writer"
{
    PageType = Card;
    SourceTable = "RCP Row";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Del)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Row: Record "RCP Row";
                begin
                    Row.Get('X');
                    Row.Delete();
                    Commit();
                end;
            }
            action(Out)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Row: Record "RCP Row";
                begin
                    Row.Get('X');
                    Row.Kind := 'B';
                    Row.Modify();
                    Commit();
                end;
            }
        }
    }
}

page 86630 "RCP Both Part"
{
    PageType = ListPart;
    SourceTable = "RCP Line";
    layout
    {
        area(Content)
        {
            repeater(R) { field("No."; Rec."No.") { ApplicationArea = All; } }
        }
    }
    var
        State: Codeunit "RCP State";
        More: Codeunit "RCP More State";

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        More.Extra('Qp');
        exit(State.QueryClose('p', Format(CloseAction)));
    end;

    trigger OnClosePage()
    begin
        More.Extra('Zp');
        State.Closing('p');
    end;
}

page 86631 "RCP Both Host"
{
    PageType = Card;
    SourceTable = "RCP Row";
    SourceTableView = where(Kind = const('A'));
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(P; "RCP Both Part") { ApplicationArea = All; SubPageLink = "No." = field("No."); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Own) { ApplicationArea = All; trigger OnAction() begin State.Add('own' + Rec."No."); end; }
        }
    }
    var
        State: Codeunit "RCP State";
        More: Codeunit "RCP More State";

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        More.Extra('Qh');
        exit(State.QueryClose('h', Format(CloseAction)));
    end;

    trigger OnClosePage()
    begin
        More.Extra('Zh');
        State.Closing('h');
    end;
}

page 86632 "RCP Quiet Part"
{
    PageType = ListPart;
    SourceTable = "RCP Line";
    layout
    {
        area(Content)
        {
            repeater(R) { field("No."; Rec."No.") { ApplicationArea = All; } }
        }
    }
}

page 86633 "RCP Quiet Host"
{
    PageType = Card;
    SourceTable = "RCP Row";
    SourceTableView = where(Kind = const('A'));
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(P; "RCP Quiet Part") { ApplicationArea = All; SubPageLink = "No." = field("No."); }
        }
    }
}

page 86634 "RCP Quiet Hidden"
{
    PageType = Card;
    SourceTable = "RCP Row";
    SourceTableView = where(Kind = const('A'));
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(P; "RCP Quiet Part") { ApplicationArea = All; SubPageLink = "No." = field("No."); Visible = ShowIt; }
        }
    }
    var
        ShowIt: Boolean;
}

page 86635 "RCP Quiet Never"
{
    PageType = Card;
    SourceTable = "RCP Row";
    SourceTableView = where(Kind = const('A'));
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(P; "RCP Both Part") { ApplicationArea = All; SubPageLink = "No." = field("No."); Visible = false; }
        }
    }
}
