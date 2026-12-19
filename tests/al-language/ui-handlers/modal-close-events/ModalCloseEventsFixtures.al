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

table 75578 "LT MX Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[20]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

codeunit 75579 "LT MX Trace"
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

page 75038 "LT MX P1KTBN"
{
    PageType = CardPart;
    layout { area(Content) { field(Dummy; Dummy) { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('1KTBN', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('1KTBN.c');
    end;

    var
        Dummy: Text;
}

page 75040 "LT MX P1KTNN"
{
    PageType = CardPart;
    layout { area(Content) { field(Dummy; Dummy) { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('1KTNN', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('1KTNN.c');
    end;

    var
        Dummy: Text;
}

page 75044 "LT MX P1KUBN"
{
    PageType = CardPart;
    layout { area(Content) { field(Dummy; Dummy) { ApplicationArea = All; } } }

    var
        Dummy: Text;
}

page 75045 "LT MX P1LTBE"
{
    PageType = ListPart;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('1LTBE', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('1LTBE.c');
    end;
}

pageextension 75046 "LT MX X1LTBE" extends "LT MX P1LTBE"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.QueryExt('1LTBE', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('1LTBE.xc');
    end;
}

page 75047 "LT MX P1LTBN"
{
    PageType = ListPart;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('1LTBN', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('1LTBN.c');
    end;
}

page 75048 "LT MX P1LTCE"
{
    PageType = ListPart;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('1LTCE', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('1LTCE.c');
    end;
}

pageextension 75049 "LT MX X1LTCE" extends "LT MX P1LTCE"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.QueryExt('1LTCE', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('1LTCE.xc');
    end;
}

page 75061 "LT MX P1LTCN"
{
    PageType = ListPart;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('1LTCN', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('1LTCN.c');
    end;
}

page 75069 "LT MX P1LTNE"
{
    PageType = ListPart;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('1LTNE', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('1LTNE.c');
    end;
}

pageextension 75071 "LT MX X1LTNE" extends "LT MX P1LTNE"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.QueryExt('1LTNE', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('1LTNE.xc');
    end;
}

page 75072 "LT MX P1LTNN"
{
    PageType = ListPart;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('1LTNN', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('1LTNN.c');
    end;
}

page 75115 "LT MX P1LTQE"
{
    PageType = ListPart;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('1LTQE', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('1LTQE.c');
    end;
}

pageextension 75119 "LT MX X1LTQE" extends "LT MX P1LTQE"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.QueryExt('1LTQE', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('1LTQE.xc');
    end;
}

page 75156 "LT MX P1LTQN"
{
    PageType = ListPart;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('1LTQN', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('1LTQN.c');
    end;
}

page 75157 "LT MX P1LUBE"
{
    PageType = ListPart;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }
}

pageextension 75158 "LT MX X1LUBE" extends "LT MX P1LUBE"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.QueryExt('1LUBE', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('1LUBE.xc');
    end;
}

page 75159 "LT MX P1LUBN"
{
    PageType = ListPart;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }
}

page 75179 "LT MX P1LUCE"
{
    PageType = ListPart;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }
}

pageextension 75198 "LT MX X1LUCE" extends "LT MX P1LUCE"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.QueryExt('1LUCE', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('1LUCE.xc');
    end;
}

page 75199 "LT MX P1LUCN"
{
    PageType = ListPart;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }
}

page 75216 "LT MX P1LUNE"
{
    PageType = ListPart;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }
}

pageextension 75217 "LT MX X1LUNE" extends "LT MX P1LUNE"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.QueryExt('1LUNE', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('1LUNE.xc');
    end;
}

page 75218 "LT MX P1LUNN"
{
    PageType = ListPart;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }
}

page 75219 "LT MX P1LUQE"
{
    PageType = ListPart;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }
}

pageextension 75223 "LT MX X1LUQE" extends "LT MX P1LUQE"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.QueryExt('1LUQE', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('1LUQE.xc');
    end;
}

page 75224 "LT MX P1LUQN"
{
    PageType = ListPart;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }
}

page 75226 "LT MX P2KTNN"
{
    PageType = CardPart;
    layout { area(Content) { field(Dummy; Dummy) { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('2KTNN', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('2KTNN.c');
    end;

    var
        Dummy: Text;
}

page 75227 "LT MX P2LTBE"
{
    PageType = ListPart;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('2LTBE', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('2LTBE.c');
    end;
}

pageextension 75228 "LT MX X2LTBE" extends "LT MX P2LTBE"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.QueryExt('2LTBE', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('2LTBE.xc');
    end;
}

page 75229 "LT MX P2LTBN"
{
    PageType = ListPart;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('2LTBN', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('2LTBN.c');
    end;
}

page 75233 "LT MX P2LTCN"
{
    PageType = ListPart;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('2LTCN', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('2LTCN.c');
    end;
}

page 75234 "LT MX P2LTNE"
{
    PageType = ListPart;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('2LTNE', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('2LTNE.c');
    end;
}

pageextension 75239 "LT MX X2LTNE" extends "LT MX P2LTNE"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.QueryExt('2LTNE', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('2LTNE.xc');
    end;
}

page 75263 "LT MX P2LTNN"
{
    PageType = ListPart;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('2LTNN', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('2LTNN.c');
    end;
}

page 75264 "LT MX P2LTQN"
{
    PageType = ListPart;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('2LTQN', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('2LTQN.c');
    end;
}

page 75265 "LT MX P2LUBN"
{
    PageType = ListPart;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }
}

page 75266 "LT MX P2LUNN"
{
    PageType = ListPart;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }
}

page 75267 "LT MX P3LTBE"
{
    PageType = ListPart;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('3LTBE', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('3LTBE.c');
    end;
}

pageextension 75268 "LT MX X3LTBE" extends "LT MX P3LTBE"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.QueryExt('3LTBE', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('3LTBE.xc');
    end;
}

page 75269 "LT MX P3LTBN"
{
    PageType = ListPart;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('3LTBN', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('3LTBN.c');
    end;
}

page 75277 "LT MX P3LTNN"
{
    PageType = ListPart;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('3LTNN', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('3LTNN.c');
    end;
}

page 75278 "LT MX H0"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTNN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75279 "LT MX H1"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTNE") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75288 "LT MX H2"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTBN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75289 "LT MX H3"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTBE") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75337 "LT MX H4"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTQN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75338 "LT MX H5"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTQE") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75339 "LT MX H6"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTCN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75347 "LT MX H7"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTCE") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75348 "LT MX H8"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LUNN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75349 "LT MX H9"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LUNE") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75356 "LT MX H10"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LUBN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75357 "LT MX H11"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LUBE") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75358 "LT MX H12"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LUQN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75359 "LT MX H13"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LUQE") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75368 "LT MX H14"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LUCN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75369 "LT MX H15"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LUCE") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75376 "LT MX H16"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1KTNN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75377 "LT MX H18"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1KTBN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75378 "LT MX H26"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1KUBN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75379 "LT MX H32"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTNN") { ApplicationArea = All; } part(P2; "LT MX P2LTNN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75394 "LT MX H33"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTNN") { ApplicationArea = All; } part(P2; "LT MX P2LTBN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75395 "LT MX H34"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTNN") { ApplicationArea = All; } part(P2; "LT MX P2LUNN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75396 "LT MX H35"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTNN") { ApplicationArea = All; } part(P2; "LT MX P2LUBN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75397 "LT MX H36"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTNN") { ApplicationArea = All; } part(P2; "LT MX P2LTNE") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75398 "LT MX H38"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTBN") { ApplicationArea = All; } part(P2; "LT MX P2LTNN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75399 "LT MX H39"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTBN") { ApplicationArea = All; } part(P2; "LT MX P2LTBN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75409 "LT MX H44"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LUNN") { ApplicationArea = All; } part(P2; "LT MX P2LTNN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75423 "LT MX H46"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LUNN") { ApplicationArea = All; } part(P2; "LT MX P2LUNN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75424 "LT MX H50"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LUBN") { ApplicationArea = All; } part(P2; "LT MX P2LTNN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75425 "LT MX H51"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LUBN") { ApplicationArea = All; } part(P2; "LT MX P2LTBN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75426 "LT MX H53"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LUBN") { ApplicationArea = All; } part(P2; "LT MX P2LUBN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75427 "LT MX H56"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTNE") { ApplicationArea = All; } part(P2; "LT MX P2LTNN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75428 "LT MX H60"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTNE") { ApplicationArea = All; } part(P2; "LT MX P2LTNE") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75429 "LT MX H62"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTBE") { ApplicationArea = All; } part(P2; "LT MX P2LTNN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75437 "LT MX H67"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTBE") { ApplicationArea = All; } part(P2; "LT MX P2LTBE") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75438 "LT MX H68"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTQN") { ApplicationArea = All; } part(P2; "LT MX P2LTQN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75439 "LT MX H69"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTCN") { ApplicationArea = All; } part(P2; "LT MX P2LTCN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75447 "LT MX H70"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTQN") { ApplicationArea = All; } part(P2; "LT MX P2LTNN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75448 "LT MX H71"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTNN") { ApplicationArea = All; } part(P2; "LT MX P2LTQN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75449 "LT MX H72"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTCN") { ApplicationArea = All; } part(P2; "LT MX P2LTNN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75454 "LT MX H73"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTNN") { ApplicationArea = All; } part(P2; "LT MX P2LTCN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75455 "LT MX H78"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTNN") { ApplicationArea = All; } part(P2; "LT MX P2KTNN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75456 "LT MX H79"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1KTNN") { ApplicationArea = All; } part(P2; "LT MX P2LTNN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75457 "LT MX H80"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTNN") { ApplicationArea = All; } part(P2; "LT MX P2LTNN") { ApplicationArea = All; } part(P3; "LT MX P3LTNN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75458 "LT MX H84"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTNN") { ApplicationArea = All; } part(P2; "LT MX P2LTBN") { ApplicationArea = All; } part(P3; "LT MX P3LTNN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75459 "LT MX H101"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTBN") { ApplicationArea = All; } part(P2; "LT MX P2LTBN") { ApplicationArea = All; } part(P3; "LT MX P3LTBN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75469 "LT MX H128"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LUBN") { ApplicationArea = All; } part(P2; "LT MX P2LTNN") { ApplicationArea = All; } part(P3; "LT MX P3LTNN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75475 "LT MX H150"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTNN") { ApplicationArea = All; } part(P2; "LT MX P2LTNN") { ApplicationArea = All; } part(P3; "LT MX P3LTBE") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75476 "LT MX H158"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTNN") { ApplicationArea = All; } part(P2; "LT MX P2LTNN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75477 "LT MX H161"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTBN") { ApplicationArea = All; } part(P2; "LT MX P2LTBN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75478 "LT MX H172"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTNN") { ApplicationArea = All; } part(P2; "LT MX P2LTNN") { ApplicationArea = All; } } }
}

page 75479 "LT MX H175"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTBN") { ApplicationArea = All; } part(P2; "LT MX P2LTBN") { ApplicationArea = All; } } }
}

page 75486 "LT MX H186"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTNN") { ApplicationArea = All; } part(P2; "LT MX P2LTNN") { ApplicationArea = All; } } }
}

page 75487 "LT MX H189"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTBN") { ApplicationArea = All; } part(P2; "LT MX P2LTBN") { ApplicationArea = All; } } }
}

page 75488 "LT MX H200"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTNN") { ApplicationArea = All; } part(P2; "LT MX P2LTNN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

pageextension 75489 "LT MX XH200" extends "LT MX H200"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.QueryExt('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.xc');
    end;
}

page 75496 "LT MX H203"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTBN") { ApplicationArea = All; } part(P2; "LT MX P2LTBN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

pageextension 75497 "LT MX XH203" extends "LT MX H203"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.QueryExt('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.xc');
    end;
}

page 75498 "LT MX H212"
{
    PageType = Card;
    layout { area(Content) {  } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75499 "LT MX H213"
{
    PageType = Card;
    layout { area(Content) {  } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75508 "LT MX H214"
{
    PageType = Card;
    layout { area(Content) {  } }
}

page 75509 "LT MX H215"
{
    PageType = Card;
    layout { area(Content) {  } }
}

page 75516 "LT MX H216"
{
    PageType = Card;
    layout { area(Content) {  } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

pageextension 75519 "LT MX XH216" extends "LT MX H216"
{
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.QueryExt('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.xc');
    end;
}

page 75528 "LT MX H217"
{
    PageType = Card;
    layout { area(Content) { part(P1; "LT MX P1LTNN") { ApplicationArea = All; } part(P2; "LT MX P2LTNN") { ApplicationArea = All; } } }

    trigger OnOpenPage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.o');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75529 "LT MX H218"
{
    PageType = Card;
    layout { area(Content) {  } }

    trigger OnOpenPage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.o');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75547 "LT MX H219"
{
    PageType = List;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } part(P1; "LT MX P1LTNN") { ApplicationArea = All; } part(P2; "LT MX P2LTNN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75548 "LT MX H220"
{
    PageType = List;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } part(P1; "LT MX P1LTBN") { ApplicationArea = All; } part(P2; "LT MX P2LTBN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75549 "LT MX H221"
{
    PageType = List;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } part(P1; "LT MX P1LTNE") { ApplicationArea = All; } part(P2; "LT MX P2LTNN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}

page 75569 "LT MX H222"
{
    PageType = List;
    SourceTable = "LT MX Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { ApplicationArea = All; } } part(P1; "LT MX P1LUBN") { ApplicationArea = All; } part(P2; "LT MX P2LTBN") { ApplicationArea = All; } } }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        T: Codeunit "LT MX Trace";
    begin
        exit(T.Query('H', CloseAction));
    end;

    trigger OnClosePage()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.c');
    end;
}
