// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onqueryclosepage-page-trigger
// Scope: in-scope
// Fixtures used: none
// Probe: al-runner issues 12427 and 12428. Objects of R12427CloseTests.al: pages whose close triggers, extension triggers
//   or event subscribers log, and a helper that answers or raises. No tests here.
// BC versions: 27, 28, 29

table 86482 "RC Row"
{
    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Txt; Text[30]) { }
        field(3; Kind; Code[10]) { }
    }
    keys { key(PK; "No.") { } }
}

codeunit 86484 "RC State"
{
    SingleInstance = true;

    var
        Buf: Text;
        Query: Text;
        Close: Text;

    procedure Add(T: Text)
    begin
        Buf += T + ' ';
    end;

    procedure Take() T: Text
    begin
        T := Buf.Trim();
        Buf := '';
    end;

    procedure Setup(NewQuery: Text; NewClose: Text)
    begin
        Query := NewQuery;
        Close := NewClose;
        Buf := '';
    end;

    procedure QueryClose(Tag: Text; CloseAction: Text): Boolean
    begin
        Add(Tag + 'Q:' + CloseAction);
        if Query = 'err' then
            Error('qerr');
        exit(Query <> 'no');
    end;

    procedure Closing(Tag: Text)
    begin
        Add(Tag + 'Z');
        if Close = 'err' then
            Error('zerr');
    end;
}

codeunit 86485 "RC Change"
{
    procedure Delete(No: Code[10])
    var
        Row: Record "RC Row";
    begin
        Row.Get(No);
        Row.Delete();
    end;

    procedure Kind(No: Code[10]; NewKind: Code[10])
    var
        Row: Record "RC Row";
    begin
        Row.Get(No);
        Row.Kind := NewKind;
        Row.Txt := 'kind';
        Row.Modify();
    end;

    procedure Txt(No: Code[10]; NewTxt: Text)
    var
        Row: Record "RC Row";
    begin
        Row.Get(No);
        Row.Txt := CopyStr(NewTxt, 1, 30);
        Row.Modify();
    end;

    procedure Reinsert(No: Code[10])
    var
        Row: Record "RC Row";
    begin
        Row.Get(No);
        Row.Delete();
        Row.Txt := 'new';
        Row.Insert();
    end;
}

page 86492 "RC Card"
{
    PageType = Card;
    SourceTable = "RC Row";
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
            action(Own)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    State.Add('own');
                end;
            }
        }
    }

    var
        State: Codeunit "RC State";

    trigger OnFindRecord(Which: Text): Boolean
    var
        Row: Record "RC Row";
    begin
        State.Add('F(' + Which + ')');
        if Row.Get('X') and (Row.Txt = 'jump') and (Which = '=') then begin
            Rec.Get('Y');
            exit(true);
        end;
        exit(Rec.Find(Which));
    end;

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
        exit(State.QueryClose('', Format(CloseAction)));
    end;

    trigger OnClosePage()
    begin
        State.Closing('');
    end;
}

page 86493 "RC Ext Card"
{
    PageType = Card;
    SourceTable = "RC Row";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Txt; Rec.Txt) { ApplicationArea = All; }
        }
    }
}

pageextension 86481 "RC Ext Card Ext" extends "RC Ext Card"
{
    var
        State: Codeunit "RC State";

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(State.QueryClose('x', Format(CloseAction)));
    end;

    trigger OnClosePage()
    begin
        State.Closing('x');
    end;
}

page 86494 "RC Sub Card"
{
    PageType = Card;
    SourceTable = "RC Row";

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field(Txt; Rec.Txt) { ApplicationArea = All; }
        }
    }
}

codeunit 86486 "RC Subscriber"
{
    [EventSubscriber(ObjectType::Page, Page::"RC Sub Card", 'OnQueryClosePageEvent', '', false, false)]
    local procedure OnQuery(var Rec: Record "RC Row"; var AllowClose: Boolean)
    var
        State: Codeunit "RC State";
    begin
        AllowClose := State.QueryClose('s', Rec."No.");
    end;

    [EventSubscriber(ObjectType::Page, Page::"RC Sub Card", 'OnClosePageEvent', '', false, false)]
    local procedure OnClosed(var Rec: Record "RC Row")
    var
        State: Codeunit "RC State";
    begin
        State.Closing('s');
    end;
}

page 86495 "RC Writer"
{
    PageType = Card;
    SourceTable = "RC Row";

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
                begin
                    Change.Delete('X');
                    Commit();
                end;
            }
            action(Out)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Change.Kind('X', 'B');
                    Commit();
                end;
            }
            action(Put)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Change.Txt('X', 'var');
                    Commit();
                end;
            }
            action(Jump)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Change.Txt('X', 'jump');
                    Commit();
                end;
            }
            action(Reins)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Change.Reinsert('X');
                    Commit();
                end;
            }
            action(Modal)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Commit();
                    Page.RunModal(Page::"RC Dialog");
                end;
            }
        }
    }

    var
        Change: Codeunit "RC Change";
}

page 86496 "RC Dialog"
{
    PageType = Card;

    layout
    {
        area(Content)
        {
            field(Dummy; Dummy) { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PutX)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Change: Codeunit "RC Change";
                begin
                    Change.Txt('X', 'modal');
                    Commit();
                end;
            }
        }
    }

    var
        Dummy: Text;
}

page 86497 "RC Temp Card"
{
    PageType = Card;
    SourceTable = "RC Row";
    SourceTableTemporary = true;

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
            action(Drop)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Rec.Delete();
                end;
            }
        }
    }

    var
        State: Codeunit "RC State";

    trigger OnOpenPage()
    var
        Row: Record "RC Row";
    begin
        if Row.FindSet() then
            repeat
                Rec := Row;
                Rec.Insert();
            until Row.Next() = 0;
        Rec.FindFirst();
    end;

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
        exit(State.QueryClose('', Format(CloseAction)));
    end;

    trigger OnClosePage()
    begin
        State.Closing('');
    end;
}

page 86498 "RC List"
{
    PageType = List;
    SourceTable = "RC Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field(Txt; Rec.Txt) { ApplicationArea = All; }
            }
        }
    }

    var
        State: Codeunit "RC State";

    trigger OnFindRecord(Which: Text): Boolean
    var
        Row: Record "RC Row";
    begin
        State.Add('F(' + Which + ')');
        if Row.Get('X') and (Row.Txt = 'jump') and (Which = '=') then begin
            Rec.Get('Y');
            exit(true);
        end;
        exit(Rec.Find(Which));
    end;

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
        exit(State.QueryClose('', Format(CloseAction)));
    end;

    trigger OnClosePage()
    begin
        State.Closing('');
    end;
}
