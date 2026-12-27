// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: in-scope
// Fixtures of ModalCloseRoutes.al. The page shapes copy those of codeunits 75625 and 75626 (ModalCloseEventsFixtures.al): every part
// and host logs "<label>.q(<close action>)" from OnQueryClosePage and "<label>.c" from OnClosePage. The log is a separate
// SingleInstance codeunit because a SingleInstance log belongs to one test codeunit.
table 98171 "LT MXR Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[20]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 98172 "LT MXR Hdr"
{
    DataClassification = SystemMetadata;
    fields { field(1; Id; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 98171 "LT MXR Trace"
{
    SingleInstance = true;

    procedure Reset(RefuseSet: Text; VetoSet: Text)
    begin
        Trace := '';
        Refuse := ',' + RefuseSet + ',';
        Veto := ',' + VetoSet + ',';
    end;

    procedure Query(Label: Text; CloseAction: Action): Boolean
    begin
        Mark(Label + '.q(' + Format(CloseAction, 0, 9) + ')');
        exit(StrPos(Refuse, ',' + Label + ',') = 0);
    end;

    procedure QueryEvent(Label: Text; var AllowClose: Boolean)
    begin
        Mark(Label + '.qe(' + Format(AllowClose) + ')');
        if StrPos(Veto, ',' + Label + ',') > 0 then
            AllowClose := false;
    end;

    procedure Mark(Text: Text)
    begin
        if Trace <> '' then
            Trace += '|';
        Trace += Text;
    end;

    procedure GetTrace(): Text
    begin
        exit(Trace);
    end;

    var
        Trace: Text;
        Refuse: Text;
        Veto: Text;
}

page 98171 "LT MXR P1"
{
    PageType = ListPart;
    SourceTable = "LT MXR Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MXR Trace";
    begin
        exit(T.Query('1P', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MXR Trace";
    begin
        T.Mark('1P.c');
    end;
}

page 98172 "LT MXR P2"
{
    PageType = ListPart;
    SourceTable = "LT MXR Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MXR Trace";
    begin
        exit(T.Query('2P', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MXR Trace";
    begin
        T.Mark('2P.c');
    end;
}

page 98173 "LT MXR P3"
{
    PageType = ListPart;
    SourceTable = "LT MXR Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MXR Trace";
    begin
        exit(T.Query('3P', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MXR Trace";
    begin
        T.Mark('3P.c');
    end;
}

page 98174 "LT MXR V1"
{
    PageType = ListPart;
    SourceTable = "LT MXR Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MXR Trace";
    begin
        exit(T.Query('1V', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MXR Trace";
    begin
        T.Mark('1V.c');
    end;
}

page 98175 "LT MXR V2"
{
    PageType = ListPart;
    SourceTable = "LT MXR Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MXR Trace";
    begin
        exit(T.Query('2V', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MXR Trace";
    begin
        T.Mark('2V.c');
    end;
}

// One page object used by two part controls: the log names the row of the instance.
page 98176 "LT MXR PK"
{
    PageType = ListPart;
    SourceTable = "LT MXR Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MXR Trace";
    begin
        exit(T.Query('K' + Rec."No.", CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MXR Trace";
    begin
        T.Mark('K' + Rec."No." + '.c');
    end;
}

codeunit 98172 "LT MXR Subs"
{
    [EventSubscriber(ObjectType::Page, Page::"LT MXR V1", 'OnQueryClosePageEvent', '', false, false)]
    local procedure Q1V(var AllowClose: Boolean)
    var
        T: Codeunit "LT MXR Trace";
    begin
        T.QueryEvent('1V', AllowClose);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MXR V1", 'OnClosePageEvent', '', false, false)]
    local procedure C1V()
    var
        T: Codeunit "LT MXR Trace";
    begin
        T.Mark('1V.ce');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MXR V2", 'OnQueryClosePageEvent', '', false, false)]
    local procedure Q2V(var AllowClose: Boolean)
    var
        T: Codeunit "LT MXR Trace";
    begin
        T.QueryEvent('2V', AllowClose);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MXR V2", 'OnClosePageEvent', '', false, false)]
    local procedure C2V()
    var
        T: Codeunit "LT MXR Trace";
    begin
        T.Mark('2V.ce');
    end;
}

page 98177 "LT MXR HC"
{
    PageType = Card;
    SourceTable = "LT MXR Hdr";
    layout { area(Content) { part(P1; "LT MXR P1") { ApplicationArea = All; } part(P2; "LT MXR P2") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MXR Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MXR Trace";
    begin
        T.Mark('H.c');
    end;
}

page 98178 "LT MXR HD"
{
    PageType = Document;
    SourceTable = "LT MXR Hdr";
    layout { area(Content) { part(P1; "LT MXR P1") { ApplicationArea = All; } part(P2; "LT MXR P2") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MXR Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MXR Trace";
    begin
        T.Mark('H.c');
    end;
}

page 98179 "LT MXR HL"
{
    PageType = List;
    SourceTable = "LT MXR Hdr";
    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { ApplicationArea = All; } } part(P1; "LT MXR P1") { ApplicationArea = All; } part(P2; "LT MXR P2") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MXR Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MXR Trace";
    begin
        T.Mark('H.c');
    end;
}

page 98180 "LT MXR HP"
{
    PageType = ListPlus;
    SourceTable = "LT MXR Hdr";
    layout { area(Content) { part(P1; "LT MXR P1") { ApplicationArea = All; } part(P2; "LT MXR P2") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MXR Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MXR Trace";
    begin
        T.Mark('H.c');
    end;
}

page 98181 "LT MXR HW"
{
    PageType = Worksheet;
    SourceTable = "LT MXR Hdr";
    layout { area(Content) { part(P1; "LT MXR P1") { ApplicationArea = All; } part(P2; "LT MXR P2") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MXR Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MXR Trace";
    begin
        T.Mark('H.c');
    end;
}

page 98182 "LT MXR H3"
{
    PageType = Card;
    SourceTable = "LT MXR Hdr";
    layout { area(Content) { part(P1; "LT MXR P1") { ApplicationArea = All; } part(P2; "LT MXR P2") { ApplicationArea = All; } part(P3; "LT MXR P3") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MXR Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MXR Trace";
    begin
        T.Mark('H.c');
    end;
}

// Content part declared first, FactBox part second.
page 98183 "LT MXR HF"
{
    PageType = Card;
    SourceTable = "LT MXR Hdr";
    layout
    {
        area(Content) { part(P1; "LT MXR P1") { ApplicationArea = All; } }
        area(FactBoxes) { part(P2; "LT MXR P2") { ApplicationArea = All; } }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MXR Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MXR Trace";
    begin
        T.Mark('H.c');
    end;
}

// FactBox part declared first, content part second.
page 98184 "LT MXR HG"
{
    PageType = Card;
    SourceTable = "LT MXR Hdr";
    layout
    {
        area(FactBoxes) { part(P1; "LT MXR P1") { ApplicationArea = All; } }
        area(Content) { part(P2; "LT MXR P2") { ApplicationArea = All; } }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MXR Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MXR Trace";
    begin
        T.Mark('H.c');
    end;
}

page 98185 "LT MXR HK"
{
    PageType = Card;
    SourceTable = "LT MXR Hdr";
    layout
    {
        area(Content)
        {
            part(P1; "LT MXR PK") { ApplicationArea = All; SubPageView = where("No." = const('A')); }
            part(P2; "LT MXR PK") { ApplicationArea = All; SubPageView = where("No." = const('B')); }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MXR Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MXR Trace";
    begin
        T.Mark('H.c');
    end;
}

page 98186 "LT MXR HV"
{
    PageType = Card;
    SourceTable = "LT MXR Hdr";
    layout { area(Content) { part(P1; "LT MXR V1") { ApplicationArea = All; } part(P2; "LT MXR V2") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MXR Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MXR Trace";
    begin
        T.Mark('H.c');
    end;
}
