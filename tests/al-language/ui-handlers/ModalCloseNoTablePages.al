// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onqueryclosepage-page-trigger
// Scope: in-scope
// Fixtures used: none
// Probe: al-runner issue 6924. Objects of ModalCloseNoTableTests.al: host pages without a SourceTable, with 0 or 2 parts, page extensions and subscribers.
// PageTypes Worksheet, List, Document and ListPlus.

table 70011 "LT MCN Row"
{
    fields { field(1; Code; Code[20]) { } }
    keys { key(PK; Code) { Clustered = true; } }
}

table 70012 "LT MCN Src"
{
    fields { field(1; Code; Code[20]) { } }
    keys { key(PK; Code) { Clustered = true; } }
}

codeunit 70140 "LT MCN Cfg"
{
    SingleInstance = true;

    var
        Plan: Dictionary of [Text, Text];
        TraceTxt: Text;
        ErrTxt: Text;
        ActionMode: Boolean;

    procedure Start(PlanTxt: Text; Mode: Text)
    var
        Row: Record "LT MCN Row";
        Src: Record "LT MCN Src";
        Item: Text;
        P: Integer;
    begin
        Clear(Plan);
        TraceTxt := '';
        ErrTxt := '';
        ActionMode := Mode.Contains('AA');
        Row.DeleteAll();
        Src.DeleteAll();
        if not Mode.Contains('ZZ') then begin
            Src.Code := 'S1';
            Src.Insert();
        end;
        Commit();
        Row.Code := 'PRE';
        Row.Insert();
        if PlanTxt.Contains('=M') then
            Message('prime');
        if PlanTxt <> '' then
            foreach Item in PlanTxt.Split(';') do begin
                P := StrPos(Item, '=');
                Plan.Add(Item.Substring(1, P - 1), Item.Substring(P + 1));
            end;
    end;

    procedure Hit(Slot: Text; Info: Text): Boolean
    var
        Row: Record "LT MCN Row";
        Steps: Text;
        I: Integer;
    begin
        TraceTxt += Slot + Info + ' ';
        if not Plan.Get(Slot, Steps) then
            exit(true);
        for I := 1 to StrLen(Steps) do
            case Steps[I] of
                'W':
                    begin
                        Row.Init();
                        Row.Code := CopyStr(Slot, 1, 20);
                        if Row.Insert() then;
                    end;
                'K':
                    Commit();
                'M':
                    Message('M:%1', Slot);
                'F':
                    exit(false);
                'E':
                    Error('E:%1', Slot);
            end;
        exit(true);
    end;

    procedure Note(What: Text)
    begin
        TraceTxt += What + ' ';
    end;

    procedure InActionMode(): Boolean
    begin
        exit(ActionMode);
    end;

    procedure Caught()
    begin
        ErrTxt := GetLastErrorCode() + ':' + GetLastErrorText();
    end;

    procedure Result(G: Integer): Text
    var
        Row: Record "LT MCN Row";
        R: Text;
    begin
        R := 'err=' + ErrTxt + '|t=' + TraceTxt.TrimEnd() + '|rows=';
        if Row.FindSet() then
            repeat
                R += Row.Code + ',';
            until Row.Next() = 0;
        R += '|g=' + Format(G);
        exit(R);
    end;
}

page 70055 "LT MCN PA"
{
    PageType = ListPart;
    SourceTable = "LT MCN Src";
    layout { area(Content) { repeater(R) { field(Code; Rec.Code) { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Hit('A.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Cfg.Hit('A.c', '');
    end;

    var
        Cfg: Codeunit "LT MCN Cfg";
        Txt: Text;
}

pageextension 70032 "LT MCN PA X" extends "LT MCN PA"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Hit('A.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Cfg.Hit('A.cx', '');
    end;

    var
        Cfg: Codeunit "LT MCN Cfg";
}

page 70056 "LT MCN PB"
{
    PageType = CardPart;
    layout { area(Content) { field(F; Txt) { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Hit('B.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Cfg.Hit('B.c', '');
    end;

    var
        Cfg: Codeunit "LT MCN Cfg";
        Txt: Text;
}

pageextension 70033 "LT MCN PB X" extends "LT MCN PB"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Hit('B.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Cfg.Hit('B.cx', '');
    end;

    var
        Cfg: Codeunit "LT MCN Cfg";
}

page 70057 "LT MCN PC"
{
    PageType = ListPart;
    SourceTable = "LT MCN Src";
    layout { area(Content) { repeater(R) { field(Code; Rec.Code) { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Hit('C.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Cfg.Hit('C.c', '');
    end;

    var
        Cfg: Codeunit "LT MCN Cfg";
        Txt: Text;
}

pageextension 70034 "LT MCN PC X" extends "LT MCN PC"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Hit('C.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Cfg.Hit('C.cx', '');
    end;

    var
        Cfg: Codeunit "LT MCN Cfg";
}

page 70058 "LT MCN M0"
{
    PageType = List;
    layout { area(Content) { group(Gr) { field(F; Txt) { ApplicationArea = All; } } } }
    actions { area(Processing) { action(Fail) { ApplicationArea = All; trigger OnAction() begin Error('AERR'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1; exit(Cfg.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1; Cfg.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Cfg: Codeunit "LT MCN Cfg";
        Txt: Text;
        G: Integer;
}

pageextension 70035 "LT MCN M0 X" extends "LT MCN M0"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Cfg.Hit('H.cx', '');
    end;

    var
        Cfg: Codeunit "LT MCN Cfg";
}

page 70059 "LT MCN M2"
{
    PageType = List;
    layout { area(Content) { group(Gr) { field(F; Txt) { ApplicationArea = All; } } } area(FactBoxes) { part(A; "LT MCN PA") { ApplicationArea = All; } part(B; "LT MCN PB") { ApplicationArea = All; } } }
    actions { area(Processing) { action(Fail) { ApplicationArea = All; trigger OnAction() begin Error('AERR'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1; exit(Cfg.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1; Cfg.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Cfg: Codeunit "LT MCN Cfg";
        Txt: Text;
        G: Integer;
}

pageextension 70036 "LT MCN M2 X" extends "LT MCN M2"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Cfg.Hit('H.cx', '');
    end;

    var
        Cfg: Codeunit "LT MCN Cfg";
}

page 70060 "LT MCN X0"
{
    PageType = Worksheet;
    layout { area(Content) { group(Gr) { field(F; Txt) { ApplicationArea = All; } } } }
    actions { area(Processing) { action(Fail) { ApplicationArea = All; trigger OnAction() begin Error('AERR'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1; exit(Cfg.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1; Cfg.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Cfg: Codeunit "LT MCN Cfg";
        Txt: Text;
        G: Integer;
}

pageextension 70037 "LT MCN X0 X" extends "LT MCN X0"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Cfg.Hit('H.cx', '');
    end;

    var
        Cfg: Codeunit "LT MCN Cfg";
}

page 70061 "LT MCN X2"
{
    PageType = Worksheet;
    layout { area(Content) { group(Gr) { field(F; Txt) { ApplicationArea = All; } } } area(FactBoxes) { part(A; "LT MCN PA") { ApplicationArea = All; } part(B; "LT MCN PB") { ApplicationArea = All; } } }
    actions { area(Processing) { action(Fail) { ApplicationArea = All; trigger OnAction() begin Error('AERR'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1; exit(Cfg.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1; Cfg.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Cfg: Codeunit "LT MCN Cfg";
        Txt: Text;
        G: Integer;
}

pageextension 70038 "LT MCN X2 X" extends "LT MCN X2"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Cfg.Hit('H.cx', '');
    end;

    var
        Cfg: Codeunit "LT MCN Cfg";
}

page 70062 "LT MCN Y0"
{
    PageType = Document;
    layout { area(Content) { group(Gr) { field(F; Txt) { ApplicationArea = All; } }  } }
    actions { area(Processing) { action(Fail) { ApplicationArea = All; trigger OnAction() begin Error('AERR'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1; exit(Cfg.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1; Cfg.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Cfg: Codeunit "LT MCN Cfg";
        Txt: Text;
        G: Integer;
}

pageextension 70039 "LT MCN Y0 X" extends "LT MCN Y0"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Cfg.Hit('H.cx', '');
    end;

    var
        Cfg: Codeunit "LT MCN Cfg";
}

page 70063 "LT MCN Y2"
{
    PageType = Document;
    layout { area(Content) { group(Gr) { field(F; Txt) { ApplicationArea = All; } } part(A; "LT MCN PA") { ApplicationArea = All; } part(B; "LT MCN PB") { ApplicationArea = All; } } }
    actions { area(Processing) { action(Fail) { ApplicationArea = All; trigger OnAction() begin Error('AERR'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1; exit(Cfg.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1; Cfg.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Cfg: Codeunit "LT MCN Cfg";
        Txt: Text;
        G: Integer;
}

pageextension 70040 "LT MCN Y2 X" extends "LT MCN Y2"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Cfg.Hit('H.cx', '');
    end;

    var
        Cfg: Codeunit "LT MCN Cfg";
}

page 70064 "LT MCN R0"
{
    PageType = ListPlus;
    layout { area(Content) { group(Gr) { field(F; Txt) { ApplicationArea = All; } }  } }
    actions { area(Processing) { action(Fail) { ApplicationArea = All; trigger OnAction() begin Error('AERR'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1; exit(Cfg.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1; Cfg.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Cfg: Codeunit "LT MCN Cfg";
        Txt: Text;
        G: Integer;
}

pageextension 70041 "LT MCN R0 X" extends "LT MCN R0"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Cfg.Hit('H.cx', '');
    end;

    var
        Cfg: Codeunit "LT MCN Cfg";
}

page 70065 "LT MCN R2"
{
    PageType = ListPlus;
    layout { area(Content) { group(Gr) { field(F; Txt) { ApplicationArea = All; } } part(A; "LT MCN PA") { ApplicationArea = All; } part(B; "LT MCN PB") { ApplicationArea = All; } } }
    actions { area(Processing) { action(Fail) { ApplicationArea = All; trigger OnAction() begin Error('AERR'); end; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        G += 1; exit(Cfg.Hit('H.q', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        G += 1; Cfg.Hit('H.c', '');
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;

    var
        Cfg: Codeunit "LT MCN Cfg";
        Txt: Text;
        G: Integer;
}

pageextension 70042 "LT MCN R2 X" extends "LT MCN R2"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Cfg.Hit('H.qx', '(' + Format(CloseAction) + ')'));
    end;

    trigger OnClosePage()
    begin
        Cfg.Hit('H.cx', '');
    end;

    var
        Cfg: Codeunit "LT MCN Cfg";
}

codeunit 70141 "LT MCN Subs 1"
{
    var
        Cfg: Codeunit "LT MCN Cfg";

    local procedure Fmt(B: Boolean): Text
    begin
        if B then
            exit('(1)');
        exit('(0)');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN PA", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCNPAQ(var Rec: Record "LT MCN Src"; var AllowClose: Boolean)
    begin
        if not Cfg.Hit('A.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN PA", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCNPAC(var Rec: Record "LT MCN Src")
    begin
        Cfg.Hit('A.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN PB", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCNPBQ(var AllowClose: Boolean)
    begin
        if not Cfg.Hit('B.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN PB", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCNPBC()
    begin
        Cfg.Hit('B.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN PC", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCNPCQ(var Rec: Record "LT MCN Src"; var AllowClose: Boolean)
    begin
        if not Cfg.Hit('C.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN PC", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCNPCC(var Rec: Record "LT MCN Src")
    begin
        Cfg.Hit('C.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN M0", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCNM0Q(var AllowClose: Boolean)
    begin
        if not Cfg.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN M0", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCNM0C()
    begin
        Cfg.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN M2", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCNM2Q(var AllowClose: Boolean)
    begin
        if not Cfg.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN M2", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCNM2C()
    begin
        Cfg.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN X0", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCNX0Q(var AllowClose: Boolean)
    begin
        if not Cfg.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN X0", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCNX0C()
    begin
        Cfg.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN X2", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCNX2Q(var AllowClose: Boolean)
    begin
        if not Cfg.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN X2", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCNX2C()
    begin
        Cfg.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN Y0", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCNY0Q(var AllowClose: Boolean)
    begin
        if not Cfg.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN Y0", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCNY0C()
    begin
        Cfg.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN Y2", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCNY2Q(var AllowClose: Boolean)
    begin
        if not Cfg.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN Y2", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCNY2C()
    begin
        Cfg.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN R0", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCNR0Q(var AllowClose: Boolean)
    begin
        if not Cfg.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN R0", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCNR0C()
    begin
        Cfg.Hit('H.ce', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN R2", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCNR2Q(var AllowClose: Boolean)
    begin
        if not Cfg.Hit('H.qe', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN R2", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCNR2C()
    begin
        Cfg.Hit('H.ce', '');
    end;
}

codeunit 70142 "LT MCN Subs 2"
{
    var
        Cfg: Codeunit "LT MCN Cfg";

    local procedure Fmt(B: Boolean): Text
    begin
        if B then
            exit('(1)');
        exit('(0)');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN PA", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCNPAQ(var Rec: Record "LT MCN Src"; var AllowClose: Boolean)
    begin
        if not Cfg.Hit('A.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN PA", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCNPAC(var Rec: Record "LT MCN Src")
    begin
        Cfg.Hit('A.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN PB", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCNPBQ(var AllowClose: Boolean)
    begin
        if not Cfg.Hit('B.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN PB", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCNPBC()
    begin
        Cfg.Hit('B.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN PC", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCNPCQ(var Rec: Record "LT MCN Src"; var AllowClose: Boolean)
    begin
        if not Cfg.Hit('C.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN PC", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCNPCC(var Rec: Record "LT MCN Src")
    begin
        Cfg.Hit('C.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN M0", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCNM0Q(var AllowClose: Boolean)
    begin
        if not Cfg.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN M0", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCNM0C()
    begin
        Cfg.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN M2", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCNM2Q(var AllowClose: Boolean)
    begin
        if not Cfg.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN M2", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCNM2C()
    begin
        Cfg.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN X0", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCNX0Q(var AllowClose: Boolean)
    begin
        if not Cfg.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN X0", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCNX0C()
    begin
        Cfg.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN X2", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCNX2Q(var AllowClose: Boolean)
    begin
        if not Cfg.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN X2", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCNX2C()
    begin
        Cfg.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN Y0", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCNY0Q(var AllowClose: Boolean)
    begin
        if not Cfg.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN Y0", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCNY0C()
    begin
        Cfg.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN Y2", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCNY2Q(var AllowClose: Boolean)
    begin
        if not Cfg.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN Y2", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCNY2C()
    begin
        Cfg.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN R0", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCNR0Q(var AllowClose: Boolean)
    begin
        if not Cfg.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN R0", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCNR0C()
    begin
        Cfg.Hit('H.cf', '');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN R2", 'OnQueryClosePageEvent', '', false, false)]
    local procedure LTMCNR2Q(var AllowClose: Boolean)
    begin
        if not Cfg.Hit('H.qf', Fmt(AllowClose)) then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MCN R2", 'OnClosePageEvent', '', false, false)]
    local procedure LTMCNR2C()
    begin
        Cfg.Hit('H.cf', '');
    end;
}
