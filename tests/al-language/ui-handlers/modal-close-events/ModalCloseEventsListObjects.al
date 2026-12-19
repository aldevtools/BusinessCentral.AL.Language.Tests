// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects in ModalCloseEventsFixtures.al, ModalCloseEventsSubs.al, ModalCloseEventsListObjects.al
//   (names start with LT MX): trace codeunits, host pages, part pages, page extensions, event subscribers
// Probe: from al-runner issue 6924, runner pull request 10934 (modal handler error close, review round 4, HIGH 1 and HIGH 2). Steps, not the
//   product: each fact (part count 0 to 3, part trigger, OnQueryClosePageEvent and OnClosePageEvent subscribers, page extension triggers, part
//   kind, host trigger, host subscriber, host extension, host page type, close action of the handler, run form, who refuses) is varied once
//   against a base (Card host with OnQueryClosePage and OnClosePage, two ListParts with both triggers), plus the crossings that show two
//   facts do not depend on each other: subscriber and extension against every run form, subscriber against a refusal at each place, a List
//   host against the part facts, a List host with 0 to 3 parts against all forms.
// Area: the order of OnQueryClosePage, OnQueryClosePageEvent, OnClosePage, OnClosePageEvent and the page extension triggers of a host and
//   its parts when a modal handler closes the page, raises an error, or answers through a typed Response.
// What BC did (identical on 27.5, 28.5 and 29.0 in every cell):
//   - Query phase: the parts are asked last declared first, the host last. Per element: OnQueryClosePage (a part gets CloseAction None, the
//     host gets the close action of the run), then the extension trigger, then the OnQueryClosePageEvent subscribers (AllowClose arrives Yes
//     even when the trigger returned false). Close phase, same order: OnClosePage, extension OnClosePage, OnClosePageEvent subscribers.
//     A part without a trigger but with a subscriber runs its events in the same slot. Parts of both kinds (ListPart, CardPart) and 0 to 3 parts.
//   - The handler error (Error in a TestPage handler) closes the page through the same walk: the host action is OK, or LookupCancel in a
//     lookup run form (LookupMode(true), Page.RunModal as an Action in a lookup form). A refusal (trigger returns false, subscriber sets
//     AllowClose false) stops the query phase after that element's own events; the error text is 'The page cannot be closed at this time.',
//     code FormCloseNotAllowed. A refused OK close without an error runs the whole query walk twice and the action is None; in a lookup form the
//     host action of the second walk is LookupCancel (List host: 'Page.q(OK)' or 'Page.q(LookupOK)' then the same parts then 'Page.q(LookupCancel)').
//   - A typed handler (var Page; var Response: Action) does not run the page at all: no OnOpenPage, no close trigger, no event, for Cancel,
//     LookupOK and LookupCancel, in the variable and the static form, with and without parts (the trace is empty, the action is the Response).
//   - A TestPage handler that calls OK() in a lookup run form returns LookupOK; the host action in the query phase is LookupOK.
//   - A List host (with a source table) behaves like the Card host in every cell; so does a Field.Lookup of a header card (OK: the same
//     walk, LookupOK).
//   - Not measurable: a typed handler on Field.Lookup raises a CLR TargetParameterCountException on all three versions.
//   - A List host (own source table) with a TestPage handler OK() in a run form of lookup mode: the call fails with 'The built-in action = OK
//     is not found on the page' for host pages whose parts use the host's own table; not measured further.
// BC versions: 27.5, 28.5, 29.0

codeunit 75603 "LT MX Trace B"
{
    SingleInstance = true;

    procedure Reset(RefuseSet: Text; VetoSet: Text)
    begin
        Trace := '';
        Refuse := ',' + RefuseSet + ',';
        Veto := ',' + VetoSet + ',';
    end;

    // The trigger of a page or part: logs label.q(close action) and answers true unless the label is in the refuse set.
    procedure Query(Label: Text; CloseAction: Action): Boolean
    begin
        Mark(Label + '.q(' + Format(CloseAction, 0, 9) + ')');
        exit(StrPos(Refuse, ',' + Label + ',') = 0);
    end;

    // The trigger of a page extension: logs label.xq(close action); its refuse label is label + 'x'.
    procedure QueryExt(Label: Text; CloseAction: Action): Boolean
    begin
        Mark(Label + '.xq(' + Format(CloseAction, 0, 9) + ')');
        exit(StrPos(Refuse, ',' + Label + 'x,') = 0);
    end;

    // The OnQueryClosePageEvent subscriber: logs label.qe(AllowClose as it arrives) and sets it false for a label in the veto set.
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

table 75604 "LT MX LRow0"
{
    DataClassification = SystemMetadata;
    LookupPageId = "LT MX LH0";
    fields { field(1; Code; Code[20]) { } }
    keys { key(PK; Code) { Clustered = true; } }
}

table 75605 "LT MX LRow1"
{
    DataClassification = SystemMetadata;
    LookupPageId = "LT MX LH1";
    fields { field(1; Code; Code[20]) { } }
    keys { key(PK; Code) { Clustered = true; } }
}

table 75606 "LT MX LRow2"
{
    DataClassification = SystemMetadata;
    LookupPageId = "LT MX LH2";
    fields { field(1; Code; Code[20]) { } }
    keys { key(PK; Code) { Clustered = true; } }
}

table 75607 "LT MX LRow3"
{
    DataClassification = SystemMetadata;
    LookupPageId = "LT MX LH3";
    fields { field(1; Code; Code[20]) { } }
    keys { key(PK; Code) { Clustered = true; } }
}

table 75608 "LT MX Hdr"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; Id; Code[20]) { }
        field(2; F0; Code[20]) { TableRelation = "LT MX LRow0"; }
        field(3; F1; Code[20]) { TableRelation = "LT MX LRow1"; }
        field(4; F2; Code[20]) { TableRelation = "LT MX LRow2"; }
        field(5; F3; Code[20]) { TableRelation = "LT MX LRow3"; }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 75609 "LT MX Hdr Card"
{
    PageType = Card;
    SourceTable = "LT MX Hdr";
    layout { area(Content) {
        field(Id; Rec.Id) { ApplicationArea = All; }
        field(F0; Rec.F0) { ApplicationArea = All; }
        field(F1; Rec.F1) { ApplicationArea = All; }
        field(F2; Rec.F2) { ApplicationArea = All; }
        field(F3; Rec.F3) { ApplicationArea = All; }
    } }
}

page 75614 "LT MX LP1"
{
    PageType = ListPart;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace B";
    begin
        exit(T.Query('L1', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace B";
    begin
        T.Mark('L1.c');
    end;
}

page 75615 "LT MX LP2"
{
    PageType = ListPart;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace B";
    begin
        exit(T.Query('L2', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace B";
    begin
        T.Mark('L2.c');
    end;
}

page 75616 "LT MX LP3"
{
    PageType = ListPart;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace B";
    begin
        exit(T.Query('L3', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace B";
    begin
        T.Mark('L3.c');
    end;
}

page 75617 "LT MX LH0"
{
    PageType = List;
    SourceTable = "LT MX LRow0";
    layout { area(Content) { repeater(R) { field(Code; Rec.Code) { ApplicationArea = All; } }  } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace B";
    begin
        exit(T.Query('Page', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace B";
    begin
        T.Mark('Page.c');
    end;
}

page 75618 "LT MX LH1"
{
    PageType = List;
    SourceTable = "LT MX LRow1";
    layout { area(Content) { repeater(R) { field(Code; Rec.Code) { ApplicationArea = All; } } part(P1; "LT MX LP1") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace B";
    begin
        exit(T.Query('Page', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace B";
    begin
        T.Mark('Page.c');
    end;
}

page 75619 "LT MX LH2"
{
    PageType = List;
    SourceTable = "LT MX LRow2";
    layout { area(Content) { repeater(R) { field(Code; Rec.Code) { ApplicationArea = All; } } part(P1; "LT MX LP1") { ApplicationArea = All; } part(P2; "LT MX LP2") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace B";
    begin
        exit(T.Query('Page', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace B";
    begin
        T.Mark('Page.c');
    end;
}

page 75624 "LT MX LH3"
{
    PageType = List;
    SourceTable = "LT MX LRow3";
    layout { area(Content) { repeater(R) { field(Code; Rec.Code) { ApplicationArea = All; } } part(P1; "LT MX LP1") { ApplicationArea = All; } part(P2; "LT MX LP2") { ApplicationArea = All; } part(P3; "LT MX LP3") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace B";
    begin
        exit(T.Query('Page', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace B";
    begin
        T.Mark('Page.c');
    end;
}
