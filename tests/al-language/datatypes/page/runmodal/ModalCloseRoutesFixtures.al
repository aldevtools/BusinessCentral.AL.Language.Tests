// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: in-scope
// Fixtures of ModalCloseRoutes.al. The page shapes copy those of codeunits 75625 and 75626 (ModalCloseEventsFixtures.al): every part
// and host logs "<label>.q(<close action>)" from OnQueryClosePage and "<label>.c" from OnClosePage. The log is a separate
// SingleInstance codeunit because a SingleInstance log belongs to one test codeunit.
table 95551 "LT MXR Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[20]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 95552 "LT MXR Hdr"
{
    DataClassification = SystemMetadata;
    fields { field(1; Id; Code[20]) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 87015 "LT MXR Trace"
{
    SingleInstance = true;

    procedure Reset(RefuseSet: Text; VetoSet: Text)
    begin
        Trace := '';
        Refuse := ',' + RefuseSet + ',';
        Veto := ',' + VetoSet + ',';
        Mode := '';
    end;

    // What part 1V does when it is asked: 'trigger-error' (its OnQueryClosePage raises), 'error' or 'confirm' (its subscriber).
    procedure SetMode(NewMode: Text)
    begin
        Mode := NewMode;
    end;

    procedure Query(Label: Text; CloseAction: Action): Boolean
    begin
        Mark(Label + '.q(' + Format(CloseAction, 0, 9) + ')');
        if (Mode = 'trigger-error') and (Label = '1V') then
            Error('TRIGERR');
        exit(StrPos(Refuse, ',' + Label + ',') = 0);
    end;

    procedure QueryEvent(Label: Text; var AllowClose: Boolean)
    begin
        Mark(Label + '.qe(' + Format(AllowClose) + ')');
        if StrPos(Veto, ',' + Label + ',') > 0 then
            AllowClose := false;
        if (Label <> '1V') and (Label <> '1C') then
            exit;
        if Mode = 'error' then
            Error('SUBERR');
        // The same raise after the subscriber inserted a row, so a test can see whether the write stays.
        if Mode = 'error-write' then
            WriteThenRaise();
        if Mode = 'confirm' then
            if Confirm('SUBQ') then
                Mark('answer=Yes');
    end;

    local procedure WriteThenRaise()
    var
        Row: Record "LT MXR Row";
    begin
        Row."No." := 'W' + Format(Row.Count());
        Row.Insert();
        Error('SUBERR');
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
        Mode: Text;
}

page 95551 "LT MXR P1"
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

page 95552 "LT MXR P2"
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

page 95553 "LT MXR P3"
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

page 95554 "LT MXR V1"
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

page 95555 "LT MXR V2"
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
page 95556 "LT MXR PK"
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

codeunit 87016 "LT MXR Subs"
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

    [EventSubscriber(ObjectType::Page, Page::"LT MXR C1", 'OnQueryClosePageEvent', '', false, false)]
    local procedure Q1C(var AllowClose: Boolean)
    var
        T: Codeunit "LT MXR Trace";
    begin
        T.QueryEvent('1C', AllowClose);
    end;
}

page 95557 "LT MXR HC"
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

page 95558 "LT MXR HD"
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

page 95559 "LT MXR HL"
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

page 95560 "LT MXR HP"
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

page 95561 "LT MXR HW"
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

page 95562 "LT MXR H3"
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
page 95563 "LT MXR HF"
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
page 95564 "LT MXR HG"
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

page 95565 "LT MXR HK"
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

page 95566 "LT MXR HV"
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

page 95567 "LT MXR C1"
{
    PageType = CardPart;
    SourceTable = "LT MXR Row";
    layout { area(Content) { field(No; Rec."No.") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MXR Trace";
    begin
        exit(T.Query('1C', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MXR Trace";
    begin
        T.Mark('1C.c');
    end;
}

page 95568 "LT MXR HA"
{
    PageType = Card;
    SourceTable = "LT MXR Hdr";
    layout { area(Content) { part(P1; "LT MXR C1") { ApplicationArea = All; } part(P2; "LT MXR V2") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MXR Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;
}

page 95569 "LT MXR HB"
{
    PageType = Card;
    SourceTable = "LT MXR Hdr";
    layout
    {
        area(Content) { part(P2; "LT MXR V2") { ApplicationArea = All; } }
        area(FactBoxes) { part(P1; "LT MXR V1") { ApplicationArea = All; } }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MXR Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;
}

page 95570 "LT MXR VD"
{
    PageType = Document;
    SourceTable = "LT MXR Hdr";
    layout { area(Content) { part(P1; "LT MXR V1") { ApplicationArea = All; } part(P2; "LT MXR V2") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MXR Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;
}

page 95571 "LT MXR VL"
{
    PageType = List;
    SourceTable = "LT MXR Hdr";
    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { ApplicationArea = All; } } part(P1; "LT MXR V1") { ApplicationArea = All; } part(P2; "LT MXR V2") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MXR Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;
}

page 95572 "LT MXR VP"
{
    PageType = ListPlus;
    SourceTable = "LT MXR Hdr";
    layout { area(Content) { part(P1; "LT MXR V1") { ApplicationArea = All; } part(P2; "LT MXR V2") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MXR Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;
}

page 95573 "LT MXR VW"
{
    PageType = Worksheet;
    SourceTable = "LT MXR Hdr";
    layout { area(Content) { part(P1; "LT MXR V1") { ApplicationArea = All; } part(P2; "LT MXR V2") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MXR Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;
}
