// The close of a page whose close code, or whose parts' close code, raises an error or refuses the close.
// Host "PG CloseErr Host" (Card) shows part "PG CloseErr A", then part "PG CloseErr B". A test arms a point (B.c = OnClosePage of B, B.ce = a subscriber of
// its OnClosePageEvent, B.q / B.qe = the two query points, H = the host) with a kind of failure and closes the page. Each test
// compares: the points that ran | the error text ~ its code | the last error after the close | what a second Close raises.
// BC documentation: learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: an error or a refusal in the close code of a page or of its parts.
// Fixtures used: own objects, and codeunit "Assert" of the corpus app.
// Probe: written against al-runner issues 11616 and 11128.
// Measured on BC 28.5. BC 27, 28 and 29 are checked by the CI of the pull request that added this file.
// local object: the close triggers and the subscribers of these pages are what the tests check.
table 67102 "PG CloseErr Row"
{
    fields
    {
        field(1; Code; Code[10]) { }
    }
    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

codeunit 67113 "PG CloseErr Log"
{
    SingleInstance = true;

    var
        Armed: Dictionary of [Text, Text];
        Trace: Text;

    procedure Arm(Point: Text; Kind: Text)
    begin
        Armed.Set(Point, Kind);
    end;

    procedure Reset()
    begin
        Clear(Armed);
        Trace := '';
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

    procedure Hit(Point: Text): Boolean
    var
        Zero: Integer;
        Kind: Text;
    begin
        Add(Point);
        if not Armed.Get(Point, Kind) then
            exit(true);
        case Kind of
            'error':
                Error('raise %1', Point);
            'empty':
                Error('');
            'div':
                Zero := 1 div Zero;
            'confirm':
                if Confirm('ask %1', false, Point) then
                    exit(true);
            'false':
                exit(false);
        end;
        exit(true);
    end;
}

page 67218 "PG CloseErr A"
{
    PageType = CardPart;
    SourceTable = "PG CloseErr Row";

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PG CloseErr Log";

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('A.q'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('A.c');
    end;
}

page 67219 "PG CloseErr B"
{
    PageType = CardPart;
    SourceTable = "PG CloseErr Row";

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PG CloseErr Log";

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('B.q'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('B.c');
    end;
}

page 67220 "PG CloseErr Host"
{
    PageType = Card;
    SourceTable = "PG CloseErr Row";

    layout
    {
        area(Content)
        {
            field(Code; Rec.Code) { ApplicationArea = All; }
            part(PartA; "PG CloseErr A") { ApplicationArea = All; }
            part(PartB; "PG CloseErr B") { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PG CloseErr Log";

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        exit(Log.Hit('H.q'));
    end;

    trigger OnClosePage()
    begin
        Log.Hit('H.c');
    end;
}

codeunit 67114 "PG CloseErr Subs"
{
    var
        Log: Codeunit "PG CloseErr Log";

    [EventSubscriber(ObjectType::Page, Page::"PG CloseErr A", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QueryA(var Rec: Record "PG CloseErr Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('A.qe') then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"PG CloseErr A", 'OnClosePageEvent', '', false, false)]
    local procedure CloseA(var Rec: Record "PG CloseErr Row")
    begin
        Log.Hit('A.ce');
    end;

    [EventSubscriber(ObjectType::Page, Page::"PG CloseErr B", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QueryB(var Rec: Record "PG CloseErr Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('B.qe') then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"PG CloseErr B", 'OnClosePageEvent', '', false, false)]
    local procedure CloseB(var Rec: Record "PG CloseErr Row")
    begin
        Log.Hit('B.ce');
    end;

    [EventSubscriber(ObjectType::Page, Page::"PG CloseErr Host", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QueryH(var Rec: Record "PG CloseErr Row"; var AllowClose: Boolean)
    begin
        if not Log.Hit('H.qe') then
            AllowClose := false;
    end;

    [EventSubscriber(ObjectType::Page, Page::"PG CloseErr Host", 'OnClosePageEvent', '', false, false)]
    local procedure CloseH(var Rec: Record "PG CloseErr Row")
    begin
        Log.Hit('H.ce');
    end;
}

codeunit 67116 "PG CloseErr Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "PG CloseErr Log";
        Way: Text;

    // CLAIM: PG CloseErr, Close, PartsBothFail: BC gives B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;A.c;H.c;H.ce;|error|One or more errors occurred while closing the page.\\raise B.c~TestWrapped|again TestPageNotOpened
    [Test]
    procedure Close_PartsBothFail()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('B.c', 'error');
        Log.Arm('A.c', 'error');
        P.OpenView();
        ClearLastError();
        Result(TryClose(P));
        Again(TryClose(P));
        Check('B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;A.c;H.c;H.ce;|error|One or more errors occurred while closing the page.\\raise B.c~TestWrapped|again TestPageNotOpened');
    end;

    // CLAIM: PG CloseErr, Close, PartAndHostFail: BC gives B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;H.c;|error|One or more errors occurred while closing the page.\\raise A.c~TestWrapped|again TestPageNotOpened
    [Test]
    procedure Close_PartAndHostFail()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('A.c', 'error');
        Log.Arm('H.c', 'error');
        P.OpenView();
        ClearLastError();
        Result(TryClose(P));
        Again(TryClose(P));
        Check('B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;H.c;|error|One or more errors occurred while closing the page.\\raise A.c~TestWrapped|again TestPageNotOpened');
    end;

    // CLAIM: PG CloseErr, Close, PartAndHostEventFail: BC gives B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;H.c;H.ce;|error|One or more errors occurred while closing the page.\\raise A.c~TestWrapped|again TestPageNotOpened
    [Test]
    procedure Close_PartAndHostEventFail()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('A.c', 'error');
        Log.Arm('H.ce', 'error');
        P.OpenView();
        ClearLastError();
        Result(TryClose(P));
        Again(TryClose(P));
        Check('B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;H.c;H.ce;|error|One or more errors occurred while closing the page.\\raise A.c~TestWrapped|again TestPageNotOpened');
    end;

    // CLAIM: PG CloseErr, Close, HostEventFail: BC gives B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;A.ce;H.c;H.ce;|error|One or more errors occurred while closing the page.\\raise H.ce~TestWrapped|again TestPageNotOpened
    [Test]
    procedure Close_HostEventFail()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('H.ce', 'error');
        P.OpenView();
        ClearLastError();
        Result(TryClose(P));
        Again(TryClose(P));
        Check('B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;A.ce;H.c;H.ce;|error|One or more errors occurred while closing the page.\\raise H.ce~TestWrapped|again TestPageNotOpened');
    end;

    // CLAIM: PG CloseErr, Close, HostFail: BC gives B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;A.ce;H.c;|error|One or more errors occurred while closing the page.\\raise H.c~TestWrapped|again TestPageNotOpened
    [Test]
    procedure Close_HostFail()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('H.c', 'error');
        P.OpenView();
        ClearLastError();
        Result(TryClose(P));
        Again(TryClose(P));
        Check('B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;A.ce;H.c;|error|One or more errors occurred while closing the page.\\raise H.c~TestWrapped|again TestPageNotOpened');
    end;

    // CLAIM: PG CloseErr, Close, PartEmptyError: BC gives B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;H.c;H.ce;|error|One or more errors occurred while closing the page.\\Exception of type 'Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException' was thrown.~TestWrapped|again TestPageNotOpened
    [Test]
    procedure Close_PartEmptyError()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('A.c', 'empty');
        P.OpenView();
        ClearLastError();
        Result(TryClose(P));
        Again(TryClose(P));
        Check('B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;H.c;H.ce;|error|One or more errors occurred while closing the page.\\Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown.~TestWrapped|again TestPageNotOpened');
    end;

    // CLAIM: PG CloseErr, Close, PartDivision: BC gives B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;H.c;H.ce;|error|One or more errors occurred while closing the page.\\Attempted to divide by zero.~TestWrapped|again TestPageNotOpened
    [Test]
    procedure Close_PartDivision()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('A.c', 'div');
        P.OpenView();
        ClearLastError();
        Result(TryClose(P));
        Again(TryClose(P));
        Check('B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;H.c;H.ce;|error|One or more errors occurred while closing the page.\\Attempted to divide by zero.~TestWrapped|again TestPageNotOpened');
    end;

    // CLAIM: PG CloseErr, Close, PartConfirm: BC gives B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;H.c;H.ce;|error|One or more errors occurred while closing the page.\\Unhandled UI: Confirm ask %1~TestWrapped|again TestPageNotOpened
    [Test]
    procedure Close_PartConfirm()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('A.c', 'confirm');
        P.OpenView();
        ClearLastError();
        Result(TryClose(P));
        Again(TryClose(P));
        Check('B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;H.c;H.ce;|error|One or more errors occurred while closing the page.\\Unhandled UI: Confirm ask %1~TestWrapped|again TestPageNotOpened');
    end;

    // CLAIM: PG CloseErr, Close, PartQueryMessageHandled: BC gives B.q;msg raise B.q;|ok|raise B.q~Dialog|again TestPageNotOpened
    [Test]
    [HandlerFunctions('MessageHandler')]
    procedure Close_PartQueryMessageHandled()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('B.q', 'error');
        P.OpenView();
        ClearLastError();
        Result(TryClose(P));
        Again(TryClose(P));
        Check('B.q;msg raise B.q;|ok|raise B.q~Dialog|again TestPageNotOpened');
    end;

    // CLAIM: PG CloseErr, Close, PartQueryConfirm: BC gives B.q;|error|Unhandled UI: Confirm ask %1~TestWrapped|again TestPageNotOpened
    [Test]
    procedure Close_PartQueryConfirm()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('B.q', 'confirm');
        P.OpenView();
        ClearLastError();
        Result(TryClose(P));
        Again(TryClose(P));
        Check('B.q;|error|Unhandled UI: Confirm ask %1~TestWrapped|again TestPageNotOpened');
    end;

    // CLAIM: PG CloseErr, Close, PartQueryDivision: BC gives B.q;|error|Unhandled UI: Message Attempted to divide by zero.~MissingUIHandler|again TestPageNotOpened
    [Test]
    procedure Close_PartQueryDivision()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('B.q', 'div');
        P.OpenView();
        ClearLastError();
        Result(TryClose(P));
        Again(TryClose(P));
        Check('B.q;|error|Unhandled UI: Message Attempted to divide by zero.~MissingUIHandler|again TestPageNotOpened');
    end;

    // CLAIM: PG CloseErr, Close, PartQueryEmptyError: BC gives B.q;|ok|~Dialog|again TestPageNotOpened
    [Test]
    procedure Close_PartQueryEmptyError()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('B.q', 'empty');
        P.OpenView();
        ClearLastError();
        Result(TryClose(P));
        Again(TryClose(P));
        Check('B.q;|ok|~Dialog|again TestPageNotOpened');
    end;

    // CLAIM: PG CloseErr, Close, PartQueryFalse: BC gives B.q;B.qe;|ok|The page cannot be closed at this time.~FormCloseNotAllowed|again TestPageNotOpened
    [Test]
    procedure Close_PartQueryFalse()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('B.q', 'false');
        P.OpenView();
        ClearLastError();
        Result(TryClose(P));
        Again(TryClose(P));
        Check('B.q;B.qe;|ok|The page cannot be closed at this time.~FormCloseNotAllowed|again TestPageNotOpened');
    end;

    // CLAIM: PG CloseErr, Close, PartQueryEventFalse: BC gives B.q;B.qe;A.q;A.qe;|ok|The page cannot be closed at this time.~FormCloseNotAllowed|again TestPageNotOpened
    [Test]
    procedure Close_PartQueryEventFalse()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('A.qe', 'false');
        P.OpenView();
        ClearLastError();
        Result(TryClose(P));
        Again(TryClose(P));
        Check('B.q;B.qe;A.q;A.qe;|ok|The page cannot be closed at this time.~FormCloseNotAllowed|again TestPageNotOpened');
    end;

    // CLAIM: PG CloseErr, Close, HostQueryFalse: BC gives B.q;B.qe;A.q;A.qe;H.q;H.qe;|ok|The page cannot be closed at this time.~FormCloseNotAllowed|again TestPageNotOpened
    [Test]
    procedure Close_HostQueryFalse()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('H.q', 'false');
        P.OpenView();
        ClearLastError();
        Result(TryClose(P));
        Again(TryClose(P));
        Check('B.q;B.qe;A.q;A.qe;H.q;H.qe;|ok|The page cannot be closed at this time.~FormCloseNotAllowed|again TestPageNotOpened');
    end;

    // CLAIM: PG CloseErr, Close, HostQueryEventFalse: BC gives B.q;B.qe;A.q;A.qe;H.q;H.qe;|ok|The page cannot be closed at this time.~FormCloseNotAllowed|again TestPageNotOpened
    [Test]
    procedure Close_HostQueryEventFalse()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('H.qe', 'false');
        P.OpenView();
        ClearLastError();
        Result(TryClose(P));
        Again(TryClose(P));
        Check('B.q;B.qe;A.q;A.qe;H.q;H.qe;|ok|The page cannot be closed at this time.~FormCloseNotAllowed|again TestPageNotOpened');
    end;

    // CLAIM: PG CloseErr, Close, HostQueryEventFail: BC gives B.q;B.qe;A.q;A.qe;H.q;H.qe;|error|Unhandled UI: Message raise H.qe~MissingUIHandler|again TestPageNotOpened
    [Test]
    procedure Close_HostQueryEventFail()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('H.qe', 'error');
        P.OpenView();
        ClearLastError();
        Result(TryClose(P));
        Again(TryClose(P));
        Check('B.q;B.qe;A.q;A.qe;H.q;H.qe;|error|Unhandled UI: Message raise H.qe~MissingUIHandler|again TestPageNotOpened');
    end;

    // CLAIM: PG CloseErr, Ok, PartFail: BC gives B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;H.c;H.ce;|error|One or more errors occurred while closing the page.\\raise A.c~TestWrapped|again TestPageNotOpened
    [Test]
    procedure Ok_PartFail()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('A.c', 'error');
        P.OpenView();
        ClearLastError();
        Result(TryOk(P));
        Again(TryClose(P));
        Check('B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;H.c;H.ce;|error|One or more errors occurred while closing the page.\\raise A.c~TestWrapped|again TestPageNotOpened');
    end;

    // CLAIM: PG CloseErr, Ok, PartQueryFail: BC gives B.q;B.qe;A.q;|error|Unhandled UI: Message raise A.q~TestWrapped:MissingUIHandler|again TestPageNotOpened
    [Test]
    procedure Ok_PartQueryFail()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('A.q', 'error');
        P.OpenView();
        ClearLastError();
        Result(TryOk(P));
        Again(TryClose(P));
        Check('B.q;B.qe;A.q;|error|Unhandled UI: Message raise A.q~TestWrapped:MissingUIHandler|again TestPageNotOpened');
    end;

    // CLAIM: PG CloseErr, Ok, PartQueryFalse: BC gives B.q;B.qe;A.q;A.qe;B.q;B.qe;A.q;A.qe;|ok|The page cannot be closed at this time.~FormCloseNotAllowed|again ok
    [Test]
    procedure Ok_PartQueryFalse()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('A.q', 'false');
        P.OpenView();
        ClearLastError();
        Result(TryOk(P));
        Again(TryClose(P));
        Check('B.q;B.qe;A.q;A.qe;B.q;B.qe;A.q;A.qe;|ok|The page cannot be closed at this time.~FormCloseNotAllowed|again ok');
    end;

    // CLAIM: PG CloseErr, Ok, HostFail: BC gives B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;A.ce;H.c;|error|One or more errors occurred while closing the page.\\raise H.c~TestWrapped|again TestPageNotOpened
    [Test]
    procedure Ok_HostFail()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('H.c', 'error');
        P.OpenView();
        ClearLastError();
        Result(TryOk(P));
        Again(TryClose(P));
        Check('B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;A.ce;H.c;|error|One or more errors occurred while closing the page.\\raise H.c~TestWrapped|again TestPageNotOpened');
    end;

    // CLAIM: PG CloseErr, Ok, HostEventFail: BC gives B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;A.ce;H.c;H.ce;|error|One or more errors occurred while closing the page.\\raise H.ce~TestWrapped|again TestPageNotOpened
    [Test]
    procedure Ok_HostEventFail()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('H.ce', 'error');
        P.OpenView();
        ClearLastError();
        Result(TryOk(P));
        Again(TryClose(P));
        Check('B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;A.ce;H.c;H.ce;|error|One or more errors occurred while closing the page.\\raise H.ce~TestWrapped|again TestPageNotOpened');
    end;

    // CLAIM: PG CloseErr, Run, HandlerReturn, PartFail: BC gives handler;B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;H.c;H.ce;|ok|One or more errors occurred while closing the page.\\raise A.c~TestWrapped
    [Test]
    [HandlerFunctions('RunReturn')]
    procedure Run_HandlerReturn_PartFail()
    begin
        Init();
        Log.Arm('A.c', 'error');
        ClearLastError();
        Result(TryRun());
        Check('handler;B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;H.c;H.ce;|ok|One or more errors occurred while closing the page.\\raise A.c~TestWrapped');
    end;

    // CLAIM: PG CloseErr, Run, HandlerReturn, PartQueryFail: BC gives handler;B.q;B.qe;A.q;|ok|Unhandled UI: Message raise A.q~MissingUIHandler
    [Test]
    [HandlerFunctions('RunReturn')]
    procedure Run_HandlerReturn_PartQueryFail()
    begin
        Init();
        Log.Arm('A.q', 'error');
        ClearLastError();
        Result(TryRun());
        Check('handler;B.q;B.qe;A.q;|ok|Unhandled UI: Message raise A.q~MissingUIHandler');
    end;

    // CLAIM: PG CloseErr, Run, HandlerReturn, PartQueryFalse: BC gives handler;B.q;B.qe;A.q;A.qe;|ok|The page cannot be closed at this time.~FormCloseNotAllowed
    [Test]
    [HandlerFunctions('RunReturn')]
    procedure Run_HandlerReturn_PartQueryFalse()
    begin
        Init();
        Log.Arm('A.q', 'false');
        ClearLastError();
        Result(TryRun());
        Check('handler;B.q;B.qe;A.q;A.qe;|ok|The page cannot be closed at this time.~FormCloseNotAllowed');
    end;

    // CLAIM: PG CloseErr, Run, HandlerClose, PartFail: BC gives handler;B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;H.c;H.ce;|error|One or more errors occurred while closing the page.\\raise A.c~TestWrapped
    [Test]
    [HandlerFunctions('RunClose')]
    procedure Run_HandlerClose_PartFail()
    begin
        Init();
        Log.Arm('A.c', 'error');
        ClearLastError();
        Result(TryRun());
        Check('handler;B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;H.c;H.ce;|error|One or more errors occurred while closing the page.\\raise A.c~TestWrapped');
    end;

    // CLAIM: PG CloseErr, Modal, HandlerOk, PartFail: BC gives handler;B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;H.c;H.ce;|error|One or more errors occurred while closing the page.\\raise A.c~TestWrapped
    [Test]
    [HandlerFunctions('ModalOk')]
    procedure Modal_HandlerOk_PartFail()
    begin
        Init();
        Log.Arm('A.c', 'error');
        ClearLastError();
        Result(TryModal());
        Check('handler;B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;H.c;H.ce;|error|One or more errors occurred while closing the page.\\raise A.c~TestWrapped');
    end;

    // CLAIM: PG CloseErr, Modal, HandlerOk, PartQueryFail: BC gives handler;B.q;B.qe;A.q;|error|Unhandled UI: Message raise A.q~TestWrapped:MissingUIHandler
    [Test]
    [HandlerFunctions('ModalOk')]
    procedure Modal_HandlerOk_PartQueryFail()
    begin
        Init();
        Log.Arm('A.q', 'error');
        ClearLastError();
        Result(TryModal());
        Check('handler;B.q;B.qe;A.q;|error|Unhandled UI: Message raise A.q~TestWrapped:MissingUIHandler');
    end;

    // CLAIM: PG CloseErr, Modal, HandlerOk, PartQueryFalse: BC gives handler;B.q;B.qe;A.q;A.qe;B.q;B.qe;A.q;A.qe;|ok|The page cannot be closed at this time.~FormCloseNotAllowed
    [Test]
    [HandlerFunctions('ModalOk')]
    procedure Modal_HandlerOk_PartQueryFalse()
    begin
        Init();
        Log.Arm('A.q', 'false');
        ClearLastError();
        Result(TryModal());
        Check('handler;B.q;B.qe;A.q;A.qe;B.q;B.qe;A.q;A.qe;|ok|The page cannot be closed at this time.~FormCloseNotAllowed');
    end;

    // CLAIM: PG CloseErr, Modal, HandlerClose, PartFail: BC gives handler;B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;H.c;H.ce;|error|One or more errors occurred while closing the page.\\raise A.c~TestWrapped
    [Test]
    [HandlerFunctions('ModalClose')]
    procedure Modal_HandlerClose_PartFail()
    begin
        Init();
        Log.Arm('A.c', 'error');
        ClearLastError();
        Result(TryModal());
        Check('handler;B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;H.c;H.ce;|error|One or more errors occurred while closing the page.\\raise A.c~TestWrapped');
    end;

    // CLAIM: PG CloseErr, Ok, HostQueryFalse: BC gives B.q;B.qe;A.q;A.qe;H.q;H.qe;B.q;B.qe;A.q;A.qe;H.q;H.qe;|ok|The page cannot be closed at this time.~FormCloseNotAllowed|again ok
    [Test]
    procedure Ok_HostQueryFalse()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('H.q', 'false');
        P.OpenView();
        ClearLastError();
        Result(TryOk(P));
        Again(TryClose(P));
        Check('B.q;B.qe;A.q;A.qe;H.q;H.qe;B.q;B.qe;A.q;A.qe;H.q;H.qe;|ok|The page cannot be closed at this time.~FormCloseNotAllowed|again ok');
    end;

    // CLAIM: PG CloseErr, Ok, HostQueryFail: BC gives B.q;B.qe;A.q;A.qe;H.q;|error|Unhandled UI: Message raise H.q~TestWrapped:MissingUIHandler|again TestPageNotOpened
    [Test]
    procedure Ok_HostQueryFail()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('H.q', 'error');
        P.OpenView();
        ClearLastError();
        Result(TryOk(P));
        Again(TryClose(P));
        Check('B.q;B.qe;A.q;A.qe;H.q;|error|Unhandled UI: Message raise H.q~TestWrapped:MissingUIHandler|again TestPageNotOpened');
    end;

    // CLAIM: PG CloseErr, Ok, PartQueryMessageHandled: BC gives B.q;B.qe;A.q;msg raise A.q;B.q;B.qe;A.q;msg raise A.q;|ok|raise A.q~Dialog|again ok
    [Test]
    [HandlerFunctions('MessageHandler')]
    procedure Ok_PartQueryMessageHandled()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('A.q', 'error');
        P.OpenView();
        ClearLastError();
        Result(TryOk(P));
        Again(TryClose(P));
        Check('B.q;B.qe;A.q;msg raise A.q;B.q;B.qe;A.q;msg raise A.q;|ok|raise A.q~Dialog|again ok');
    end;

    // CLAIM: PG CloseErr, Ok, PartQueryConfirm: BC gives B.q;B.qe;A.q;|error|Unhandled UI: Confirm ask %1~TestWrapped|again TestPageNotOpened
    [Test]
    procedure Ok_PartQueryConfirm()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('A.q', 'confirm');
        P.OpenView();
        ClearLastError();
        Result(TryOk(P));
        Again(TryClose(P));
        Check('B.q;B.qe;A.q;|error|Unhandled UI: Confirm ask %1~TestWrapped|again TestPageNotOpened');
    end;

    // CLAIM: PG CloseErr, Ok, PartQueryEmptyError: BC gives B.q;B.qe;A.q;B.q;B.qe;A.q;|ok|~Dialog|again ok
    [Test]
    procedure Ok_PartQueryEmptyError()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('A.q', 'empty');
        P.OpenView();
        ClearLastError();
        Result(TryOk(P));
        Again(TryClose(P));
        Check('B.q;B.qe;A.q;B.q;B.qe;A.q;|ok|~Dialog|again ok');
    end;

    // CLAIM: PG CloseErr, Ok, PartConfirm: BC gives B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;H.c;H.ce;|error|One or more errors occurred while closing the page.\\Unhandled UI: Confirm ask %1~TestWrapped|again TestPageNotOpened
    [Test]
    procedure Ok_PartConfirm()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('A.c', 'confirm');
        P.OpenView();
        ClearLastError();
        Result(TryOk(P));
        Again(TryClose(P));
        Check('B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;H.c;H.ce;|error|One or more errors occurred while closing the page.\\Unhandled UI: Confirm ask %1~TestWrapped|again TestPageNotOpened');
    end;

    // CLAIM: PG CloseErr, Ok, PartEmptyError: BC gives B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;H.c;H.ce;|error|One or more errors occurred while closing the page.\\Exception of type 'Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException' was thrown.~TestWrapped|again TestPageNotOpened
    [Test]
    procedure Ok_PartEmptyError()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('A.c', 'empty');
        P.OpenView();
        ClearLastError();
        Result(TryOk(P));
        Again(TryClose(P));
        Check('B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;H.c;H.ce;|error|One or more errors occurred while closing the page.\\Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown.~TestWrapped|again TestPageNotOpened');
    end;

    // CLAIM: PG CloseErr, Run, HandlerReturn, HostFail: BC gives handler;B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;A.ce;H.c;|ok|One or more errors occurred while closing the page.\\raise H.c~TestWrapped
    [Test]
    [HandlerFunctions('RunReturn')]
    procedure Run_HandlerReturn_HostFail()
    begin
        Init();
        Log.Arm('H.c', 'error');
        ClearLastError();
        Result(TryRun());
        Check('handler;B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;A.ce;H.c;|ok|One or more errors occurred while closing the page.\\raise H.c~TestWrapped');
    end;

    // CLAIM: PG CloseErr, Run, HandlerReturn, HostEventFail: BC gives handler;B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;A.ce;H.c;H.ce;|ok|One or more errors occurred while closing the page.\\raise H.ce~TestWrapped
    [Test]
    [HandlerFunctions('RunReturn')]
    procedure Run_HandlerReturn_HostEventFail()
    begin
        Init();
        Log.Arm('H.ce', 'error');
        ClearLastError();
        Result(TryRun());
        Check('handler;B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;A.ce;H.c;H.ce;|ok|One or more errors occurred while closing the page.\\raise H.ce~TestWrapped');
    end;

    // CLAIM: PG CloseErr, Run, HandlerReturn, HostQueryFalse: BC gives handler;B.q;B.qe;A.q;A.qe;H.q;H.qe;|ok|The page cannot be closed at this time.~FormCloseNotAllowed
    [Test]
    [HandlerFunctions('RunReturn')]
    procedure Run_HandlerReturn_HostQueryFalse()
    begin
        Init();
        Log.Arm('H.q', 'false');
        ClearLastError();
        Result(TryRun());
        Check('handler;B.q;B.qe;A.q;A.qe;H.q;H.qe;|ok|The page cannot be closed at this time.~FormCloseNotAllowed');
    end;

    // CLAIM: PG CloseErr, Run, HandlerReturn, HostQueryFail: BC gives handler;B.q;B.qe;A.q;A.qe;H.q;|ok|Unhandled UI: Message raise H.q~MissingUIHandler
    [Test]
    [HandlerFunctions('RunReturn')]
    procedure Run_HandlerReturn_HostQueryFail()
    begin
        Init();
        Log.Arm('H.q', 'error');
        ClearLastError();
        Result(TryRun());
        Check('handler;B.q;B.qe;A.q;A.qe;H.q;|ok|Unhandled UI: Message raise H.q~MissingUIHandler');
    end;

    // CLAIM: PG CloseErr, Run, HandlerReturn, PartQueryConfirm: BC gives handler;B.q;B.qe;A.q;|ok|Unhandled UI: Confirm ask %1~TestWrapped
    [Test]
    [HandlerFunctions('RunReturn')]
    procedure Run_HandlerReturn_PartQueryConfirm()
    begin
        Init();
        Log.Arm('A.q', 'confirm');
        ClearLastError();
        Result(TryRun());
        Check('handler;B.q;B.qe;A.q;|ok|Unhandled UI: Confirm ask %1~TestWrapped');
    end;

    // CLAIM: PG CloseErr, Run, HandlerReturn, PartQueryEmptyError: BC gives handler;B.q;B.qe;A.q;|ok|~Dialog
    [Test]
    [HandlerFunctions('RunReturn')]
    procedure Run_HandlerReturn_PartQueryEmptyError()
    begin
        Init();
        Log.Arm('A.q', 'empty');
        ClearLastError();
        Result(TryRun());
        Check('handler;B.q;B.qe;A.q;|ok|~Dialog');
    end;

    // CLAIM: PG CloseErr, Run, HandlerReturn, PartQueryMessageHandled: BC gives handler;B.q;B.qe;A.q;msg raise A.q;|ok|raise A.q~Dialog
    [Test]
    [HandlerFunctions('RunReturn,MessageHandler')]
    procedure Run_HandlerReturn_PartQueryMessageHandled()
    begin
        Init();
        Log.Arm('A.q', 'error');
        ClearLastError();
        Result(TryRun());
        Check('handler;B.q;B.qe;A.q;msg raise A.q;|ok|raise A.q~Dialog');
    end;

    // CLAIM: PG CloseErr, Run, HandlerClose, PartQueryFail: BC gives handler;B.q;B.qe;A.q;|error|Unhandled UI: Message raise A.q~MissingUIHandler
    [Test]
    [HandlerFunctions('RunClose')]
    procedure Run_HandlerClose_PartQueryFail()
    begin
        Init();
        Log.Arm('A.q', 'error');
        ClearLastError();
        Result(TryRun());
        Check('handler;B.q;B.qe;A.q;|error|Unhandled UI: Message raise A.q~MissingUIHandler');
    end;

    // CLAIM: PG CloseErr, Run, HandlerClose, PartQueryFalse: BC gives handler;B.q;B.qe;A.q;A.qe;|ok|The page cannot be closed at this time.~FormCloseNotAllowed
    [Test]
    [HandlerFunctions('RunClose')]
    procedure Run_HandlerClose_PartQueryFalse()
    begin
        Init();
        Log.Arm('A.q', 'false');
        ClearLastError();
        Result(TryRun());
        Check('handler;B.q;B.qe;A.q;A.qe;|ok|The page cannot be closed at this time.~FormCloseNotAllowed');
    end;

    // CLAIM: PG CloseErr, Run, HandlerOk, PartFail: BC gives handler;B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;H.c;H.ce;|error|One or more errors occurred while closing the page.\\raise A.c~TestWrapped
    [Test]
    [HandlerFunctions('RunOk')]
    procedure Run_HandlerOk_PartFail()
    begin
        Init();
        Log.Arm('A.c', 'error');
        ClearLastError();
        Result(TryRun());
        Check('handler;B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;H.c;H.ce;|error|One or more errors occurred while closing the page.\\raise A.c~TestWrapped');
    end;

    // CLAIM: PG CloseErr, Run, HandlerOk, PartQueryFail: BC gives handler;B.q;B.qe;A.q;|error|Unhandled UI: Message raise A.q~TestWrapped:MissingUIHandler
    [Test]
    [HandlerFunctions('RunOk')]
    procedure Run_HandlerOk_PartQueryFail()
    begin
        Init();
        Log.Arm('A.q', 'error');
        ClearLastError();
        Result(TryRun());
        Check('handler;B.q;B.qe;A.q;|error|Unhandled UI: Message raise A.q~TestWrapped:MissingUIHandler');
    end;

    // CLAIM: PG CloseErr, Run, HandlerOk, PartQueryFalse: BC gives handler;B.q;B.qe;A.q;A.qe;B.q;B.qe;A.q;A.qe;|ok|The page cannot be closed at this time.~FormCloseNotAllowed
    [Test]
    [HandlerFunctions('RunOk')]
    procedure Run_HandlerOk_PartQueryFalse()
    begin
        Init();
        Log.Arm('A.q', 'false');
        ClearLastError();
        Result(TryRun());
        Check('handler;B.q;B.qe;A.q;A.qe;B.q;B.qe;A.q;A.qe;|ok|The page cannot be closed at this time.~FormCloseNotAllowed');
    end;

    // CLAIM: PG CloseErr, Modal, HandlerReturn, PartFail: BC gives handler;B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;H.c;H.ce;|error|One or more errors occurred while closing the page.\\raise A.c~TestWrapped
    [Test]
    [HandlerFunctions('ModalReturn')]
    procedure Modal_HandlerReturn_PartFail()
    begin
        Init();
        Log.Arm('A.c', 'error');
        ClearLastError();
        Result(TryModal());
        Check('handler;B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;H.c;H.ce;|error|One or more errors occurred while closing the page.\\raise A.c~TestWrapped');
    end;

    // CLAIM: PG CloseErr, Modal, HandlerReturn, HostFail: BC gives handler;B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;A.ce;H.c;|error|One or more errors occurred while closing the page.\\raise H.c~TestWrapped
    [Test]
    [HandlerFunctions('ModalReturn')]
    procedure Modal_HandlerReturn_HostFail()
    begin
        Init();
        Log.Arm('H.c', 'error');
        ClearLastError();
        Result(TryModal());
        Check('handler;B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;A.ce;H.c;|error|One or more errors occurred while closing the page.\\raise H.c~TestWrapped');
    end;

    // CLAIM: PG CloseErr, Modal, HandlerReturn, HostEventFail: BC gives handler;B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;A.ce;H.c;H.ce;|error|One or more errors occurred while closing the page.\\raise H.ce~TestWrapped
    [Test]
    [HandlerFunctions('ModalReturn')]
    procedure Modal_HandlerReturn_HostEventFail()
    begin
        Init();
        Log.Arm('H.ce', 'error');
        ClearLastError();
        Result(TryModal());
        Check('handler;B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;A.ce;H.c;H.ce;|error|One or more errors occurred while closing the page.\\raise H.ce~TestWrapped');
    end;

    // CLAIM: PG CloseErr, Modal, HandlerReturn, PartQueryFail: BC gives handler;B.q;B.qe;A.q;|error|Unhandled UI: Message raise A.q~MissingUIHandler
    [Test]
    [HandlerFunctions('ModalReturn')]
    procedure Modal_HandlerReturn_PartQueryFail()
    begin
        Init();
        Log.Arm('A.q', 'error');
        ClearLastError();
        Result(TryModal());
        Check('handler;B.q;B.qe;A.q;|error|Unhandled UI: Message raise A.q~MissingUIHandler');
    end;

    // CLAIM: PG CloseErr, Modal, HandlerReturn, HostQueryFail: BC gives handler;B.q;B.qe;A.q;A.qe;H.q;|error|Unhandled UI: Message raise H.q~MissingUIHandler
    [Test]
    [HandlerFunctions('ModalReturn')]
    procedure Modal_HandlerReturn_HostQueryFail()
    begin
        Init();
        Log.Arm('H.q', 'error');
        ClearLastError();
        Result(TryModal());
        Check('handler;B.q;B.qe;A.q;A.qe;H.q;|error|Unhandled UI: Message raise H.q~MissingUIHandler');
    end;

    // CLAIM: PG CloseErr, Modal, HandlerReturn, PartQueryFalse: BC gives handler;B.q;B.qe;A.q;A.qe;|ok|The page cannot be closed at this time.~FormCloseNotAllowed
    [Test]
    [HandlerFunctions('ModalReturn')]
    procedure Modal_HandlerReturn_PartQueryFalse()
    begin
        Init();
        Log.Arm('A.q', 'false');
        ClearLastError();
        Result(TryModal());
        Check('handler;B.q;B.qe;A.q;A.qe;|ok|The page cannot be closed at this time.~FormCloseNotAllowed');
    end;

    // CLAIM: PG CloseErr, Modal, HandlerReturn, PartQueryConfirm: BC gives handler;B.q;B.qe;A.q;|error|Unhandled UI: Confirm ask %1~TestWrapped
    [Test]
    [HandlerFunctions('ModalReturn')]
    procedure Modal_HandlerReturn_PartQueryConfirm()
    begin
        Init();
        Log.Arm('A.q', 'confirm');
        ClearLastError();
        Result(TryModal());
        Check('handler;B.q;B.qe;A.q;|error|Unhandled UI: Confirm ask %1~TestWrapped');
    end;

    // CLAIM: PG CloseErr, Modal, HandlerReturn, PartQueryEmptyError: BC gives handler;B.q;B.qe;A.q;|ok|~Dialog
    [Test]
    [HandlerFunctions('ModalReturn')]
    procedure Modal_HandlerReturn_PartQueryEmptyError()
    begin
        Init();
        Log.Arm('A.q', 'empty');
        ClearLastError();
        Result(TryModal());
        Check('handler;B.q;B.qe;A.q;|ok|~Dialog');
    end;

    // CLAIM: PG CloseErr, Modal, HandlerReturn, PartQueryMessageHandled: BC gives handler;B.q;B.qe;A.q;msg raise A.q;|ok|raise A.q~Dialog
    [Test]
    [HandlerFunctions('ModalReturn,MessageHandler')]
    procedure Modal_HandlerReturn_PartQueryMessageHandled()
    begin
        Init();
        Log.Arm('A.q', 'error');
        ClearLastError();
        Result(TryModal());
        Check('handler;B.q;B.qe;A.q;msg raise A.q;|ok|raise A.q~Dialog');
    end;

    // CLAIM: PG CloseErr, Modal, HandlerOk, HostFail: BC gives handler;B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;A.ce;H.c;|error|One or more errors occurred while closing the page.\\raise H.c~TestWrapped
    [Test]
    [HandlerFunctions('ModalOk')]
    procedure Modal_HandlerOk_HostFail()
    begin
        Init();
        Log.Arm('H.c', 'error');
        ClearLastError();
        Result(TryModal());
        Check('handler;B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;A.ce;H.c;|error|One or more errors occurred while closing the page.\\raise H.c~TestWrapped');
    end;

    // CLAIM: PG CloseErr, Modal, HandlerOk, HostEventFail: BC gives handler;B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;A.ce;H.c;H.ce;|error|One or more errors occurred while closing the page.\\raise H.ce~TestWrapped
    [Test]
    [HandlerFunctions('ModalOk')]
    procedure Modal_HandlerOk_HostEventFail()
    begin
        Init();
        Log.Arm('H.ce', 'error');
        ClearLastError();
        Result(TryModal());
        Check('handler;B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;A.ce;H.c;H.ce;|error|One or more errors occurred while closing the page.\\raise H.ce~TestWrapped');
    end;

    // CLAIM: PG CloseErr, Modal, HandlerOk, PartQueryMessageHandled: BC gives handler;B.q;B.qe;A.q;msg raise A.q;B.q;B.qe;A.q;msg raise A.q;|ok|raise A.q~Dialog
    [Test]
    [HandlerFunctions('ModalOk,MessageHandler')]
    procedure Modal_HandlerOk_PartQueryMessageHandled()
    begin
        Init();
        Log.Arm('A.q', 'error');
        ClearLastError();
        Result(TryModal());
        Check('handler;B.q;B.qe;A.q;msg raise A.q;B.q;B.qe;A.q;msg raise A.q;|ok|raise A.q~Dialog');
    end;

    // CLAIM: PG CloseErr, Modal, HandlerClose, PartQueryFail: BC gives handler;B.q;B.qe;A.q;|error|Unhandled UI: Message raise A.q~MissingUIHandler
    [Test]
    [HandlerFunctions('ModalClose')]
    procedure Modal_HandlerClose_PartQueryFail()
    begin
        Init();
        Log.Arm('A.q', 'error');
        ClearLastError();
        Result(TryModal());
        Check('handler;B.q;B.qe;A.q;|error|Unhandled UI: Message raise A.q~MissingUIHandler');
    end;

    // CLAIM: PG CloseErr, Modal, HandlerClose, PartQueryFalse: BC gives handler;B.q;B.qe;A.q;A.qe;|error|The RunModal procedure could not close the page 78664 as it has already been closed.~TestCodeUnit
    [Test]
    [HandlerFunctions('ModalClose')]
    procedure Modal_HandlerClose_PartQueryFalse()
    begin
        Init();
        Log.Arm('A.q', 'false');
        ClearLastError();
        Result(TryModal());
        Check('handler;B.q;B.qe;A.q;A.qe;|error|The RunModal procedure could not close the page 78664 as it has already been closed.~TestCodeUnit');
    end;

    // CLAIM: PG CloseErr, End, PartsFail, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure End_PartsFail_A()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('B.c', 'error');
        P.OpenView();
    end;

    // CLAIM: PG CloseErr, End, PartsFail, B: BC gives B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;A.c;A.ce;H.c;H.ce;|
    [Test]
    procedure End_PartsFail_B()
    begin
        Check('B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;A.c;A.ce;H.c;H.ce;|');
    end;

    // CLAIM: PG CloseErr, End, HostFail, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure End_HostFail_A()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('H.c', 'error');
        P.OpenView();
    end;

    // CLAIM: PG CloseErr, End, HostFail, B: BC gives B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;A.ce;H.c;|
    [Test]
    procedure End_HostFail_B()
    begin
        Check('B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;A.ce;H.c;|');
    end;

    // CLAIM: PG CloseErr, End, HostEventFail, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure End_HostEventFail_A()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('H.ce', 'error');
        P.OpenView();
    end;

    // CLAIM: PG CloseErr, End, HostEventFail, B: BC gives B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;A.ce;H.c;H.ce;|
    [Test]
    procedure End_HostEventFail_B()
    begin
        Check('B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;A.ce;H.c;H.ce;|');
    end;

    // CLAIM: PG CloseErr, End, PartConfirm, A: opens the page and leaves it open or closes it; the test after it reads what ran.
    [Test]
    procedure End_PartConfirm_A()
    var
        P: TestPage "PG CloseErr Host";
    begin
        Init();
        Log.Arm('A.c', 'confirm');
        P.OpenView();
    end;

    // CLAIM: PG CloseErr, End, PartConfirm, B: BC gives B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;H.c;H.ce;|
    [Test]
    procedure End_PartConfirm_B()
    begin
        Check('B.q;B.qe;A.q;A.qe;H.q;H.qe;B.c;B.ce;A.c;H.c;H.ce;|');
    end;

    [TryFunction]
    local procedure TryClose(var P: TestPage "PG CloseErr Host")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryOk(var P: TestPage "PG CloseErr Host")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryRun()
    begin
        Page.Run(Page::"PG CloseErr Host");
    end;

    [TryFunction]
    local procedure TryModal()
    begin
        if Page.RunModal(Page::"PG CloseErr Host") = Action::OK then;
    end;

    local procedure Result(Ok: Boolean)
    begin
        if Ok then
            Way := 'ok'
        else
            Way := 'error';
        Way += '|' + GetLastErrorText() + '~' + GetLastErrorCode();
        ClearLastError();
    end;

    local procedure Again(Ok: Boolean)
    begin
        Way += '|again ';
        if Ok then
            Way += 'ok'
        else
            Way += GetLastErrorCode();
    end;

    local procedure Init()
    var
        Row: Record "PG CloseErr Row";
    begin
        Row.DeleteAll();
        Row.Code := 'X1';
        Row.Insert();
        Way := '';
        Log.Reset();
    end;

    local procedure Check(Expected: Text)
    var
        Actual: Text;
    begin
        Actual := Log.Take() + '|' + Way;
        Way := '';
        Log.Reset();
        Assert.AreEqual(Expected, Actual, 'What ran');
    end;

    [MessageHandler]
    procedure MessageHandler(Msg: Text[1024])
    begin
        Log.Add('msg ' + Msg);
    end;

    [PageHandler]
    procedure RunReturn(var P: TestPage "PG CloseErr Host")
    begin
        Log.Add('handler');
    end;

    [PageHandler]
    procedure RunClose(var P: TestPage "PG CloseErr Host")
    begin
        Log.Add('handler');
        P.Close();
    end;

    [PageHandler]
    procedure RunOk(var P: TestPage "PG CloseErr Host")
    begin
        Log.Add('handler');
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure ModalReturn(var P: TestPage "PG CloseErr Host")
    begin
        Log.Add('handler');
    end;

    [ModalPageHandler]
    procedure ModalOk(var P: TestPage "PG CloseErr Host")
    begin
        Log.Add('handler');
        P.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure ModalClose(var P: TestPage "PG CloseErr Host")
    begin
        Log.Add('handler');
        P.Close();
    end;
}
