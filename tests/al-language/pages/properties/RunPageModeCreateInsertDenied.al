// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-runpagemode-property
// Scope: in-scope (Cloud). Page actions, TestPage.
// Fixtures used: Probe Observer (69160); own table 81460, pages 81461 to 81476 and 81480, page extension 81479, codeunits
//   81477 (a SingleInstance trigger log) and 81478
// local object: the pages under test (their page types, properties, triggers and extensions are what the cells measure), the
//   launcher pages whose actions run them, the table they show and the log their triggers write to.
// Probe (al-runner issue 10776): the neighbourhood of an action with RunPageMode = Create whose target page says
//   InsertAllowed = false. pages/properties/OpenNewReadOnlyNeighbours.al (corpus PR 2212) measured one shape: a Card over a
//   table with two rows, caught by TestPage.Trap, opens on the first row by key and is editable, while TestPage.OpenNew of the
//   same Card is denied. This file varies the facts that cell keeps fixed, one at a time and in pairs:
//   - the page type of the target: Document, List, ListPlus, Worksheet, StandardDialog (answered by a ModalPageHandler);
//   - how the property is set: by a page extension;
//   - the properties together: Editable = false, ModifyAllowed = false beside InsertAllowed = false; ModifyAllowed = false
//     alone and no property (controls);
//   - the source: an empty table, a SourceTableView that sorts descending, a temporary source table filled by OnOpenPage;
//   - the page's code: every page trigger writing to a log, next to OpenEdit of the same page;
//   - the action: RunPageLink and RunPageOnRec from a launcher standing on R2; a List as the launcher;
//   - the route: a PageHandler instead of TestPage.Trap;
//   - the calls after the open: SetValue then Close (with and without the trigger log), New(), Caption;
//   - controls beside them: a Worksheet without the property, OpenEdit of the same Card (New(), Caption, an empty table).
//   Table 81460 "LT RCI Row" holds R2, then R1 (the first row by key is not the first one inserted). Each test opens the
//   launcher with OpenEdit, invokes the action, reads what its steps name ("No.", Name, Editable() of "No." and of the page,
//   Next() and "No." after it), closes the page and the launcher and counts the table's rows; every call that may raise goes
//   through a TryFunction, so an error is recorded and the test goes on. The action that opens the temporary Card and the
//   Close that saves a typed value run outside one, since they write.
// Fact: an action with RunPageMode = Create whose target says InsertAllowed = false opens the target as OpenEdit does: on
//   the first row of its view (or the row RunPageLink or RunPageOnRec hands it), with OpenEdit's triggers and no
//   OnNewRecord, editable unless the page says Editable = false or ModifyAllowed = false; the caption keeps "New - " in front
//   ("New - <name> - <key>" on the Card, "New - <name>" on the List), and a denied New() names that caption. Page type
//   (Card, Document, List, ListPlus, StandardDialog), a page extension, the source, the launcher and the handler route do not
//   change that. A Worksheet target refuses the Create view mode, with InsertAllowed = false and without it. Without the
//   property (ModifyAllowed = false alone, or none) a Card target opens a new record.
// Result: (BC 27.5, 28.5 and 29.0 the same, every asserted cell)
//   - InsertAllowed = false (InsOffCard, InsOffDoc, InsOffList, InsOffListPlus, ExtInsOffCard, InsOffTrigCard, ListHost,
//     PageHandler, the StandardDialog by its ModalPageHandler): R1 (Name First), "No." and the page read Editable() Yes,
//     Next() moves to R2, the table keeps 2 rows. The trigger log is init;open;agr R1;agcr R1;agr R2;agcr R2;queryclose;close,
//     the same as OpenEdit of that page.
//   - with Editable = false: R1, "No." and the page read Editable() No; with ModifyAllowed = false: R1, "No." reads No, the
//     page Yes.
//   - the empty table: blank values, "No." reads Editable() No, the page Yes, Next() is false.
//   - the descending view: R2 (Name Second), Next() moves to R1; the temporary source: T1 (TFirst), Next() moves to T2.
//   - RunPageLink and RunPageOnRec from the launcher on R2: R2 (Name Second), Next() is false.
//   - SetValue then Close saves R1 (Name Typed, 2 rows); the trigger log is init;open;agr R1;agcr R1;modify;queryclose;close.
//   - New(): "New method failed because Insert is not allowed. Page = New - LT RCI InsOff Card - R1, Id = 81461."
//     (DB:ClientInsertDenied); the page stays on R1, "No." reads Editable() Yes.
//   - the caption: "New - LT RCI InsOff Card - R1", after Next() "New - LT RCI InsOff Card - R2"; the List "New - LT RCI InsOff
//     List", and its New() error "Page = New - LT RCI InsOff List, Id = 81463." (the page stays on R1).
//   - the Worksheet, with InsertAllowed = false and without it: "The view mode 'Create' is not supported by the page ID
//     '81465'." ('81480' for the plain one, TestWrapped:NotSupportedPageViewMode), the TestPage stays closed ("The TestPage
//     is not open.", TestPageNotOpened).
//   - controls: ModifyAllowed = false alone opens a new record whose "No." reads Editable() No, the page Yes, Next() moves to
//     R1; no property opens a new record, editable, Next() moves to R1, its caption "New - LT RCI Plain Card".
//   - OpenEdit of the same Card: the caption "LT RCI InsOff Card - R1", New() fails with "... Page = LT RCI InsOff Card - R1,
//     Id = 81461."; on the empty table the same values as the Create action.
//   Not measured: other page types (NavigatePage, ListPart, CardPart, API), parts on the target, OnFindRecord, OnNextRecord
//   and OnDeleteRecord, a SourceTableView with a where filter, a page Caption, DataCaptionFields, RunPageView, a link on a
//   target other than a Card, a target nobody answers, two extensions that set the property, actions or field triggers on
//   the target, a Worksheet with triggers or other properties, Page.Run and Page.RunModal.
// BC versions: 27-29

table 81460 "LT RCI Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 81461 "LT RCI InsOff Card"
{
    PageType = Card;
    SourceTable = "LT RCI Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81462 "LT RCI InsOff Doc"
{
    PageType = Document;
    SourceTable = "LT RCI Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81463 "LT RCI InsOff List"
{
    PageType = List;
    SourceTable = "LT RCI Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81464 "LT RCI InsOff ListPlus"
{
    PageType = ListPlus;
    SourceTable = "LT RCI Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81465 "LT RCI InsOff Worksheet"
{
    PageType = Worksheet;
    SourceTable = "LT RCI Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81466 "LT RCI Ext InsOff Card"
{
    PageType = Card;
    SourceTable = "LT RCI Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81467 "LT RCI RO InsOff Card"
{
    PageType = Card;
    SourceTable = "LT RCI Row";
    Editable = false;
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81468 "LT RCI ModOff InsOff Card"
{
    PageType = Card;
    SourceTable = "LT RCI Row";
    InsertAllowed = false;
    ModifyAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81469 "LT RCI ModOff Card"
{
    PageType = Card;
    SourceTable = "LT RCI Row";
    ModifyAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81470 "LT RCI InsOff Trig Card"
{
    PageType = Card;
    SourceTable = "LT RCI Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    trigger OnInit()
    begin
        Log.Add('init');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('open');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('new');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr ' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('agcr ' + Rec."No.");
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('insert');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('modify');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('queryclose');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    var
        Log: Codeunit "LT RCI Log";
}

page 81471 "LT RCI InsOff View Desc Card"
{
    PageType = Card;
    SourceTable = "LT RCI Row";
    InsertAllowed = false;
    SourceTableView = sorting("No.") order(descending);
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81472 "LT RCI InsOff Temp Card"
{
    PageType = Card;
    SourceTable = "LT RCI Row";
    InsertAllowed = false;
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec."No." := 'T2';
        Rec.Name := 'TSecond';
        Rec.Insert();
        Rec."No." := 'T1';
        Rec.Name := 'TFirst';
        Rec.Insert();
    end;
}

page 81473 "LT RCI InsOff Dialog"
{
    PageType = StandardDialog;
    SourceTable = "LT RCI Row";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81475 "LT RCI Plain Card"
{
    PageType = Card;
    SourceTable = "LT RCI Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81480 "LT RCI Plain Worksheet"
{
    PageType = Worksheet;
    SourceTable = "LT RCI Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("No."; Rec."No.") { }
                field(Name; Rec.Name) { }
            }
        }
    }
}

page 81474 "LT RCI Launch Card"
{
    PageType = Card;
    SourceTable = "LT RCI Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.") { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CreateInsOffCard)
            {
                RunObject = page "LT RCI InsOff Card";
                RunPageMode = Create;
            }
            action(CreateInsOffDoc)
            {
                RunObject = page "LT RCI InsOff Doc";
                RunPageMode = Create;
            }
            action(CreateInsOffList)
            {
                RunObject = page "LT RCI InsOff List";
                RunPageMode = Create;
            }
            action(CreateInsOffListPlus)
            {
                RunObject = page "LT RCI InsOff ListPlus";
                RunPageMode = Create;
            }
            action(CreateInsOffWs)
            {
                RunObject = page "LT RCI InsOff Worksheet";
                RunPageMode = Create;
            }
            action(CreateExtInsOffCard)
            {
                RunObject = page "LT RCI Ext InsOff Card";
                RunPageMode = Create;
            }
            action(CreateRoInsOffCard)
            {
                RunObject = page "LT RCI RO InsOff Card";
                RunPageMode = Create;
            }
            action(CreateModOffInsOffCard)
            {
                RunObject = page "LT RCI ModOff InsOff Card";
                RunPageMode = Create;
            }
            action(CreateModOffCard)
            {
                RunObject = page "LT RCI ModOff Card";
                RunPageMode = Create;
            }
            action(CreateInsOffTrigCard)
            {
                RunObject = page "LT RCI InsOff Trig Card";
                RunPageMode = Create;
            }
            action(CreateInsOffViewDescCard)
            {
                RunObject = page "LT RCI InsOff View Desc Card";
                RunPageMode = Create;
            }
            action(CreateInsOffTempCard)
            {
                RunObject = page "LT RCI InsOff Temp Card";
                RunPageMode = Create;
            }
            action(CreateInsOffDialog)
            {
                RunObject = page "LT RCI InsOff Dialog";
                RunPageMode = Create;
            }
            action(CreatePlainCard)
            {
                RunObject = page "LT RCI Plain Card";
                RunPageMode = Create;
            }
            action(CreatePlainWs)
            {
                RunObject = page "LT RCI Plain Worksheet";
                RunPageMode = Create;
            }
            action(CreateLinkInsOff)
            {
                RunObject = page "LT RCI InsOff Card";
                RunPageMode = Create;
                RunPageLink = "No." = field("No.");
            }
            action(CreateOnRecInsOff)
            {
                RunObject = page "LT RCI InsOff Card";
                RunPageMode = Create;
                RunPageOnRec = true;
            }
        }
    }
}

page 81476 "LT RCI Launch List"
{
    PageType = List;
    SourceTable = "LT RCI Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("No."; Rec."No.") { }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CreateInsOffCard)
            {
                RunObject = page "LT RCI InsOff Card";
                RunPageMode = Create;
            }
        }
    }
}

pageextension 81479 "LT RCI Ext InsOff" extends "LT RCI Ext InsOff Card"
{
    InsertAllowed = false;
}

codeunit 81477 "LT RCI Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        if Entries <> '' then
            Entries += ';';
        Entries += Entry;
    end;

    procedure Get(): Text
    begin
        exit(Entries);
    end;

    procedure Reset()
    begin
        Entries := '';
    end;
}

codeunit 81478 "LT RCI Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        HandlerReads: Text;

    [Test]
    procedure Create_InsOffCard_TwoRows()
    var
        P: TestPage "LT RCI InsOff Card";
        Launch: TestPage "LT RCI Launch Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RCI Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryLaunchCard(Launch, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'launch', Read, Result);
        P.Trap();
        Read := TryLaunchCard(Launch, 'action:CreateInsOffCard', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryInsOffCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryInsOffCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryInsOffCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryInsOffCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryInsOffCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryInsOffCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryInsOffCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Read := TryLaunchCard(Launch, 'close', Result);
        ObserveRead(Observer, 'launchClose', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('launch', '');
        Observer.Expect('open', '');
        Observer.Expect('No', 'R1');
        Observer.Expect('Name', 'First');
        Observer.Expect('NoEditable', 'Yes');
        Observer.Expect('PageEditable', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('NoAfterNext', 'R2');
        Observer.Expect('close', '');
        Observer.Expect('launchClose', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Create_InsOffCard_Empty()
    var
        P: TestPage "LT RCI InsOff Card";
        Launch: TestPage "LT RCI Launch Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RCI Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(0);
        Read := TryLaunchCard(Launch, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'launch', Read, Result);
        P.Trap();
        Read := TryLaunchCard(Launch, 'action:CreateInsOffCard', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryInsOffCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryInsOffCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryInsOffCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryInsOffCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryInsOffCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryInsOffCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryInsOffCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Read := TryLaunchCard(Launch, 'close', Result);
        ObserveRead(Observer, 'launchClose', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('launch', '');
        Observer.Expect('open', '');
        Observer.Expect('No', '');
        Observer.Expect('Name', '');
        Observer.Expect('NoEditable', 'No');
        Observer.Expect('PageEditable', 'Yes');
        Observer.Expect('next', 'No');
        Observer.Expect('NoAfterNext', '');
        Observer.Expect('close', '');
        Observer.Expect('launchClose', '');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure Create_InsOffDoc_TwoRows()
    var
        P: TestPage "LT RCI InsOff Doc";
        Launch: TestPage "LT RCI Launch Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RCI Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryLaunchCard(Launch, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'launch', Read, Result);
        P.Trap();
        Read := TryLaunchCard(Launch, 'action:CreateInsOffDoc', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryInsOffDoc(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryInsOffDoc(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryInsOffDoc(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryInsOffDoc(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryInsOffDoc(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryInsOffDoc(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryInsOffDoc(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Read := TryLaunchCard(Launch, 'close', Result);
        ObserveRead(Observer, 'launchClose', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('launch', '');
        Observer.Expect('open', '');
        Observer.Expect('No', 'R1');
        Observer.Expect('Name', 'First');
        Observer.Expect('NoEditable', 'Yes');
        Observer.Expect('PageEditable', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('NoAfterNext', 'R2');
        Observer.Expect('close', '');
        Observer.Expect('launchClose', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Create_InsOffList_TwoRows()
    var
        P: TestPage "LT RCI InsOff List";
        Launch: TestPage "LT RCI Launch Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RCI Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryLaunchCard(Launch, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'launch', Read, Result);
        P.Trap();
        Read := TryLaunchCard(Launch, 'action:CreateInsOffList', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryInsOffList(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryInsOffList(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryInsOffList(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryInsOffList(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryInsOffList(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryInsOffList(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryInsOffList(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Read := TryLaunchCard(Launch, 'close', Result);
        ObserveRead(Observer, 'launchClose', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('launch', '');
        Observer.Expect('open', '');
        Observer.Expect('No', 'R1');
        Observer.Expect('Name', 'First');
        Observer.Expect('NoEditable', 'Yes');
        Observer.Expect('PageEditable', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('NoAfterNext', 'R2');
        Observer.Expect('close', '');
        Observer.Expect('launchClose', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Create_InsOffListPlus_TwoRows()
    var
        P: TestPage "LT RCI InsOff ListPlus";
        Launch: TestPage "LT RCI Launch Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RCI Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryLaunchCard(Launch, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'launch', Read, Result);
        P.Trap();
        Read := TryLaunchCard(Launch, 'action:CreateInsOffListPlus', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryInsOffListPlus(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryInsOffListPlus(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryInsOffListPlus(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryInsOffListPlus(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryInsOffListPlus(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryInsOffListPlus(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryInsOffListPlus(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Read := TryLaunchCard(Launch, 'close', Result);
        ObserveRead(Observer, 'launchClose', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('launch', '');
        Observer.Expect('open', '');
        Observer.Expect('No', 'R1');
        Observer.Expect('Name', 'First');
        Observer.Expect('NoEditable', 'Yes');
        Observer.Expect('PageEditable', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('NoAfterNext', 'R2');
        Observer.Expect('close', '');
        Observer.Expect('launchClose', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Create_InsOffWorksheet_TwoRows()
    var
        P: TestPage "LT RCI InsOff Worksheet";
        Launch: TestPage "LT RCI Launch Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RCI Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryLaunchCard(Launch, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'launch', Read, Result);
        P.Trap();
        Read := TryLaunchCard(Launch, 'action:CreateInsOffWs', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryInsOffWs(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryInsOffWs(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryInsOffWs(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryInsOffWs(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryInsOffWs(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryInsOffWs(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryInsOffWs(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Read := TryLaunchCard(Launch, 'close', Result);
        ObserveRead(Observer, 'launchClose', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('launch', '');
        Observer.Expect('open|text', 'The view mode ''Create'' is not supported by the page ID ''81465''.');
        Observer.Expect('open|code', 'TestWrapped:NotSupportedPageViewMode');
        Observer.Expect('No|text', 'The TestPage is not open.');
        Observer.Expect('No|code', 'TestPageNotOpened');
        Observer.Expect('Name|text', 'The TestPage is not open.');
        Observer.Expect('Name|code', 'TestPageNotOpened');
        Observer.Expect('NoEditable|text', 'The TestPage is not open.');
        Observer.Expect('NoEditable|code', 'TestPageNotOpened');
        Observer.Expect('PageEditable|text', 'The TestPage is not open.');
        Observer.Expect('PageEditable|code', 'TestPageNotOpened');
        Observer.Expect('next|text', 'The TestPage is not open.');
        Observer.Expect('next|code', 'TestPageNotOpened');
        Observer.Expect('NoAfterNext|text', 'The TestPage is not open.');
        Observer.Expect('NoAfterNext|code', 'TestPageNotOpened');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('launchClose', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Create_ExtInsOffCard_TwoRows()
    var
        P: TestPage "LT RCI Ext InsOff Card";
        Launch: TestPage "LT RCI Launch Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RCI Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryLaunchCard(Launch, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'launch', Read, Result);
        P.Trap();
        Read := TryLaunchCard(Launch, 'action:CreateExtInsOffCard', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryExtInsOffCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryExtInsOffCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryExtInsOffCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryExtInsOffCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryExtInsOffCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryExtInsOffCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryExtInsOffCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Read := TryLaunchCard(Launch, 'close', Result);
        ObserveRead(Observer, 'launchClose', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('launch', '');
        Observer.Expect('open', '');
        Observer.Expect('No', 'R1');
        Observer.Expect('Name', 'First');
        Observer.Expect('NoEditable', 'Yes');
        Observer.Expect('PageEditable', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('NoAfterNext', 'R2');
        Observer.Expect('close', '');
        Observer.Expect('launchClose', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Create_RoInsOffCard_TwoRows()
    var
        P: TestPage "LT RCI RO InsOff Card";
        Launch: TestPage "LT RCI Launch Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RCI Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryLaunchCard(Launch, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'launch', Read, Result);
        P.Trap();
        Read := TryLaunchCard(Launch, 'action:CreateRoInsOffCard', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryRoInsOffCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryRoInsOffCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryRoInsOffCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryRoInsOffCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryRoInsOffCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryRoInsOffCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryRoInsOffCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Read := TryLaunchCard(Launch, 'close', Result);
        ObserveRead(Observer, 'launchClose', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('launch', '');
        Observer.Expect('open', '');
        Observer.Expect('No', 'R1');
        Observer.Expect('Name', 'First');
        Observer.Expect('NoEditable', 'No');
        Observer.Expect('PageEditable', 'No');
        Observer.Expect('next', 'Yes');
        Observer.Expect('NoAfterNext', 'R2');
        Observer.Expect('close', '');
        Observer.Expect('launchClose', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Create_ModOffInsOffCard_TwoRows()
    var
        P: TestPage "LT RCI ModOff InsOff Card";
        Launch: TestPage "LT RCI Launch Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RCI Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryLaunchCard(Launch, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'launch', Read, Result);
        P.Trap();
        Read := TryLaunchCard(Launch, 'action:CreateModOffInsOffCard', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryModOffInsOffCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryModOffInsOffCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryModOffInsOffCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryModOffInsOffCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryModOffInsOffCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryModOffInsOffCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryModOffInsOffCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Read := TryLaunchCard(Launch, 'close', Result);
        ObserveRead(Observer, 'launchClose', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('launch', '');
        Observer.Expect('open', '');
        Observer.Expect('No', 'R1');
        Observer.Expect('Name', 'First');
        Observer.Expect('NoEditable', 'No');
        Observer.Expect('PageEditable', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('NoAfterNext', 'R2');
        Observer.Expect('close', '');
        Observer.Expect('launchClose', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Create_ModOffCard_TwoRows()
    var
        P: TestPage "LT RCI ModOff Card";
        Launch: TestPage "LT RCI Launch Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RCI Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryLaunchCard(Launch, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'launch', Read, Result);
        P.Trap();
        Read := TryLaunchCard(Launch, 'action:CreateModOffCard', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryModOffCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryModOffCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryModOffCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryModOffCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryModOffCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryModOffCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryModOffCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Read := TryLaunchCard(Launch, 'close', Result);
        ObserveRead(Observer, 'launchClose', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('launch', '');
        Observer.Expect('open', '');
        Observer.Expect('No', '');
        Observer.Expect('Name', '');
        Observer.Expect('NoEditable', 'No');
        Observer.Expect('PageEditable', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('NoAfterNext', 'R1');
        Observer.Expect('close', '');
        Observer.Expect('launchClose', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Create_PlainCard_TwoRows()
    var
        P: TestPage "LT RCI Plain Card";
        Launch: TestPage "LT RCI Launch Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RCI Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryLaunchCard(Launch, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'launch', Read, Result);
        P.Trap();
        Read := TryLaunchCard(Launch, 'action:CreatePlainCard', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryPlainCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryPlainCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryPlainCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryPlainCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryPlainCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryPlainCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryPlainCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Read := TryLaunchCard(Launch, 'close', Result);
        ObserveRead(Observer, 'launchClose', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('launch', '');
        Observer.Expect('open', '');
        Observer.Expect('No', '');
        Observer.Expect('Name', '');
        Observer.Expect('NoEditable', 'Yes');
        Observer.Expect('PageEditable', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('NoAfterNext', 'R1');
        Observer.Expect('close', '');
        Observer.Expect('launchClose', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Create_InsOffTrigCard_TwoRows()
    var
        P: TestPage "LT RCI InsOff Trig Card";
        Launch: TestPage "LT RCI Launch Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RCI Row";
        Log: Codeunit "LT RCI Log";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryLaunchCard(Launch, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'launch', Read, Result);
        P.Trap();
        Read := TryLaunchCard(Launch, 'action:CreateInsOffTrigCard', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryInsOffTrigCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryInsOffTrigCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryInsOffTrigCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryInsOffTrigCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryInsOffTrigCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryInsOffTrigCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryInsOffTrigCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Read := TryLaunchCard(Launch, 'close', Result);
        ObserveRead(Observer, 'launchClose', Read, Result);
        Observer.Observe('log', Log.Get());
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('launch', '');
        Observer.Expect('open', '');
        Observer.Expect('No', 'R1');
        Observer.Expect('Name', 'First');
        Observer.Expect('NoEditable', 'Yes');
        Observer.Expect('PageEditable', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('NoAfterNext', 'R2');
        Observer.Expect('close', '');
        Observer.Expect('launchClose', '');
        Observer.Expect('log', 'init;open;agr R1;agcr R1;agr R2;agcr R2;queryclose;close');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_InsOffTrigCard_TwoRows()
    var
        P: TestPage "LT RCI InsOff Trig Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RCI Row";
        Log: Codeunit "LT RCI Log";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryInsOffTrigCard(P, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryInsOffTrigCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryInsOffTrigCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryInsOffTrigCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryInsOffTrigCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryInsOffTrigCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryInsOffTrigCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryInsOffTrigCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('log', Log.Get());
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('open', '');
        Observer.Expect('No', 'R1');
        Observer.Expect('Name', 'First');
        Observer.Expect('NoEditable', 'Yes');
        Observer.Expect('PageEditable', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('NoAfterNext', 'R2');
        Observer.Expect('close', '');
        Observer.Expect('log', 'init;open;agr R1;agcr R1;agr R2;agcr R2;queryclose;close');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Create_InsOffViewDescCard_TwoRows()
    var
        P: TestPage "LT RCI InsOff View Desc Card";
        Launch: TestPage "LT RCI Launch Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RCI Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryLaunchCard(Launch, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'launch', Read, Result);
        P.Trap();
        Read := TryLaunchCard(Launch, 'action:CreateInsOffViewDescCard', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryInsOffViewDescCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryInsOffViewDescCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryInsOffViewDescCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryInsOffViewDescCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryInsOffViewDescCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryInsOffViewDescCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryInsOffViewDescCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Read := TryLaunchCard(Launch, 'close', Result);
        ObserveRead(Observer, 'launchClose', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('launch', '');
        Observer.Expect('open', '');
        Observer.Expect('No', 'R2');
        Observer.Expect('Name', 'Second');
        Observer.Expect('NoEditable', 'Yes');
        Observer.Expect('PageEditable', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('NoAfterNext', 'R1');
        Observer.Expect('close', '');
        Observer.Expect('launchClose', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Create_InsOffTempCard_TwoRows()
    var
        P: TestPage "LT RCI InsOff Temp Card";
        Launch: TestPage "LT RCI Launch Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RCI Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryLaunchCard(Launch, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'launch', Read, Result);
        P.Trap();
        Launch.CreateInsOffTempCard.Invoke();
        Observer.Observe('open', '');
        Read := TryInsOffTempCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryInsOffTempCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryInsOffTempCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryInsOffTempCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryInsOffTempCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryInsOffTempCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryInsOffTempCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Read := TryLaunchCard(Launch, 'close', Result);
        ObserveRead(Observer, 'launchClose', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('launch', '');
        Observer.Expect('open', '');
        Observer.Expect('No', 'T1');
        Observer.Expect('Name', 'TFirst');
        Observer.Expect('NoEditable', 'Yes');
        Observer.Expect('PageEditable', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('NoAfterNext', 'T2');
        Observer.Expect('close', '');
        Observer.Expect('launchClose', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Create_InsOffCard_LinkFromR2()
    var
        P: TestPage "LT RCI InsOff Card";
        Launch: TestPage "LT RCI Launch Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RCI Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryLaunchCard(Launch, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'launch', Read, Result);
        Read := TryLaunchCard(Launch, 'goto:R2', Result);
        ObserveRead(Observer, 'launchGoTo', Read, Result);
        P.Trap();
        Read := TryLaunchCard(Launch, 'action:CreateLinkInsOff', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryInsOffCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryInsOffCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryInsOffCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryInsOffCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryInsOffCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryInsOffCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryInsOffCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Read := TryLaunchCard(Launch, 'close', Result);
        ObserveRead(Observer, 'launchClose', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('launch', '');
        Observer.Expect('launchGoTo', 'Yes');
        Observer.Expect('open', '');
        Observer.Expect('No', 'R2');
        Observer.Expect('Name', 'Second');
        Observer.Expect('NoEditable', 'Yes');
        Observer.Expect('PageEditable', 'Yes');
        Observer.Expect('next', 'No');
        Observer.Expect('NoAfterNext', 'R2');
        Observer.Expect('close', '');
        Observer.Expect('launchClose', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Create_InsOffCard_OnRecFromR2()
    var
        P: TestPage "LT RCI InsOff Card";
        Launch: TestPage "LT RCI Launch Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RCI Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryLaunchCard(Launch, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'launch', Read, Result);
        Read := TryLaunchCard(Launch, 'goto:R2', Result);
        ObserveRead(Observer, 'launchGoTo', Read, Result);
        P.Trap();
        Read := TryLaunchCard(Launch, 'action:CreateOnRecInsOff', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryInsOffCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryInsOffCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryInsOffCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryInsOffCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryInsOffCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryInsOffCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryInsOffCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Read := TryLaunchCard(Launch, 'close', Result);
        ObserveRead(Observer, 'launchClose', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('launch', '');
        Observer.Expect('launchGoTo', 'Yes');
        Observer.Expect('open', '');
        Observer.Expect('No', 'R2');
        Observer.Expect('Name', 'Second');
        Observer.Expect('NoEditable', 'Yes');
        Observer.Expect('PageEditable', 'Yes');
        Observer.Expect('next', 'No');
        Observer.Expect('NoAfterNext', 'R2');
        Observer.Expect('close', '');
        Observer.Expect('launchClose', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Create_InsOffCard_ListHost()
    var
        P: TestPage "LT RCI InsOff Card";
        Launch: TestPage "LT RCI Launch List";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RCI Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryLaunchList(Launch, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'launch', Read, Result);
        P.Trap();
        Read := TryLaunchList(Launch, 'action:CreateInsOffCard', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryInsOffCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryInsOffCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryInsOffCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryInsOffCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryInsOffCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryInsOffCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryInsOffCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Read := TryLaunchList(Launch, 'close', Result);
        ObserveRead(Observer, 'launchClose', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('launch', '');
        Observer.Expect('open', '');
        Observer.Expect('No', 'R1');
        Observer.Expect('Name', 'First');
        Observer.Expect('NoEditable', 'Yes');
        Observer.Expect('PageEditable', 'Yes');
        Observer.Expect('next', 'Yes');
        Observer.Expect('NoAfterNext', 'R2');
        Observer.Expect('close', '');
        Observer.Expect('launchClose', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Create_InsOffCard_SetValueClose()
    var
        P: TestPage "LT RCI InsOff Card";
        Launch: TestPage "LT RCI Launch Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RCI Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryLaunchCard(Launch, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'launch', Read, Result);
        P.Trap();
        Read := TryLaunchCard(Launch, 'action:CreateInsOffCard', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryInsOffCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryInsOffCard(P, 'setName', Result);
        ObserveRead(Observer, 'setName', Read, Result);
        Read := TryInsOffCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        P.Close();
        Observer.Observe('close', '');
        Read := TryLaunchCard(Launch, 'close', Result);
        ObserveRead(Observer, 'launchClose', Read, Result);
        Row.Get('R1');
        Observer.Observe('R1Name', Row.Name);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('launch', '');
        Observer.Expect('open', '');
        Observer.Expect('No', 'R1');
        Observer.Expect('setName', '');
        Observer.Expect('Name', 'Typed');
        Observer.Expect('close', '');
        Observer.Expect('launchClose', '');
        Observer.Expect('R1Name', 'Typed');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Create_InsOffTrigCard_SetValueClose()
    var
        P: TestPage "LT RCI InsOff Trig Card";
        Launch: TestPage "LT RCI Launch Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RCI Row";
        Log: Codeunit "LT RCI Log";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryLaunchCard(Launch, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'launch', Read, Result);
        P.Trap();
        Read := TryLaunchCard(Launch, 'action:CreateInsOffTrigCard', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryInsOffTrigCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryInsOffTrigCard(P, 'setName', Result);
        ObserveRead(Observer, 'setName', Read, Result);
        Read := TryInsOffTrigCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        P.Close();
        Observer.Observe('close', '');
        Read := TryLaunchCard(Launch, 'close', Result);
        ObserveRead(Observer, 'launchClose', Read, Result);
        Observer.Observe('log', Log.Get());
        Row.Get('R1');
        Observer.Observe('R1Name', Row.Name);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('launch', '');
        Observer.Expect('open', '');
        Observer.Expect('No', 'R1');
        Observer.Expect('setName', '');
        Observer.Expect('Name', 'Typed');
        Observer.Expect('close', '');
        Observer.Expect('launchClose', '');
        Observer.Expect('log', 'init;open;agr R1;agcr R1;modify;queryclose;close');
        Observer.Expect('R1Name', 'Typed');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Create_InsOffCard_New()
    var
        P: TestPage "LT RCI InsOff Card";
        Launch: TestPage "LT RCI Launch Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RCI Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryLaunchCard(Launch, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'launch', Read, Result);
        P.Trap();
        Read := TryLaunchCard(Launch, 'action:CreateInsOffCard', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryInsOffCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryInsOffCard(P, 'new', Result);
        ObserveRead(Observer, 'new', Read, Result);
        Read := TryInsOffCard(P, 'NoAfterNew', Result);
        ObserveRead(Observer, 'NoAfterNew', Read, Result);
        Read := TryInsOffCard(P, 'NoEditableAfterNew', Result);
        ObserveRead(Observer, 'NoEditableAfterNew', Read, Result);
        Read := TryInsOffCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Read := TryLaunchCard(Launch, 'close', Result);
        ObserveRead(Observer, 'launchClose', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('launch', '');
        Observer.Expect('open', '');
        Observer.Expect('No', 'R1');
        Observer.Expect('new|text', 'New method failed because Insert is not allowed. Page = New - LT RCI InsOff Card - R1, Id = 81461.');
        Observer.Expect('new|code', 'DB:ClientInsertDenied');
        Observer.Expect('NoAfterNew', 'R1');
        Observer.Expect('NoEditableAfterNew', 'Yes');
        Observer.Expect('close', '');
        Observer.Expect('launchClose', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('InsOffCardHandler')]
    procedure Create_InsOffCard_PageHandler()
    var
        P: TestPage "LT RCI InsOff Card";
        Launch: TestPage "LT RCI Launch Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RCI Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryLaunchCard(Launch, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'launch', Read, Result);
        Read := TryLaunchCard(Launch, 'action:CreateInsOffCard', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Observer.Observe('handler', HandlerReads);
        Read := TryLaunchCard(Launch, 'close', Result);
        ObserveRead(Observer, 'launchClose', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('launch', '');
        Observer.Expect('open', '');
        Observer.Expect('handler', 'No=R1;Name=First;NoEditable=Yes;PageEditable=Yes;next=Yes;NoAfterNext=R2;');
        Observer.Expect('launchClose', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('InsOffDialogHandler')]
    procedure Create_InsOffDialog_ModalHandler()
    var
        P: TestPage "LT RCI InsOff Dialog";
        Launch: TestPage "LT RCI Launch Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RCI Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryLaunchCard(Launch, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'launch', Read, Result);
        Read := TryLaunchCard(Launch, 'action:CreateInsOffDialog', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Observer.Observe('handler', HandlerReads);
        Read := TryLaunchCard(Launch, 'close', Result);
        ObserveRead(Observer, 'launchClose', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('launch', '');
        Observer.Expect('open', '');
        Observer.Expect('handler', 'No=R1;Name=First;NoEditable=Yes;PageEditable=Yes;next=Yes;NoAfterNext=R2;');
        Observer.Expect('launchClose', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Create_InsOffCard_Caption()
    var
        P: TestPage "LT RCI InsOff Card";
        Launch: TestPage "LT RCI Launch Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RCI Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryLaunchCard(Launch, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'launch', Read, Result);
        P.Trap();
        Read := TryLaunchCard(Launch, 'action:CreateInsOffCard', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryInsOffCard(P, 'Caption', Result);
        ObserveRead(Observer, 'Caption', Read, Result);
        Read := TryInsOffCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryInsOffCard(P, 'CaptionAfterNext', Result);
        ObserveRead(Observer, 'CaptionAfterNext', Read, Result);
        Read := TryInsOffCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Read := TryLaunchCard(Launch, 'close', Result);
        ObserveRead(Observer, 'launchClose', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('launch', '');
        Observer.Expect('open', '');
        Observer.Expect('Caption', 'New - LT RCI InsOff Card - R1');
        Observer.Expect('next', 'Yes');
        Observer.Expect('CaptionAfterNext', 'New - LT RCI InsOff Card - R2');
        Observer.Expect('close', '');
        Observer.Expect('launchClose', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Create_InsOffList_Caption()
    var
        P: TestPage "LT RCI InsOff List";
        Launch: TestPage "LT RCI Launch Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RCI Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryLaunchCard(Launch, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'launch', Read, Result);
        P.Trap();
        Read := TryLaunchCard(Launch, 'action:CreateInsOffList', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryInsOffList(P, 'Caption', Result);
        ObserveRead(Observer, 'Caption', Read, Result);
        Read := TryInsOffList(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Read := TryLaunchCard(Launch, 'close', Result);
        ObserveRead(Observer, 'launchClose', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('launch', '');
        Observer.Expect('open', '');
        Observer.Expect('Caption', 'New - LT RCI InsOff List');
        Observer.Expect('close', '');
        Observer.Expect('launchClose', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Create_PlainCard_Caption()
    var
        P: TestPage "LT RCI Plain Card";
        Launch: TestPage "LT RCI Launch Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RCI Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryLaunchCard(Launch, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'launch', Read, Result);
        P.Trap();
        Read := TryLaunchCard(Launch, 'action:CreatePlainCard', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryPlainCard(P, 'Caption', Result);
        ObserveRead(Observer, 'Caption', Read, Result);
        Read := TryPlainCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Read := TryLaunchCard(Launch, 'close', Result);
        ObserveRead(Observer, 'launchClose', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('launch', '');
        Observer.Expect('open', '');
        Observer.Expect('Caption', 'New - LT RCI Plain Card');
        Observer.Expect('close', '');
        Observer.Expect('launchClose', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_InsOffCard_Caption()
    var
        P: TestPage "LT RCI InsOff Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RCI Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryInsOffCard(P, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryInsOffCard(P, 'Caption', Result);
        ObserveRead(Observer, 'Caption', Read, Result);
        Read := TryInsOffCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('open', '');
        Observer.Expect('Caption', 'LT RCI InsOff Card - R1');
        Observer.Expect('close', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_InsOffCard_New()
    var
        P: TestPage "LT RCI InsOff Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RCI Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryInsOffCard(P, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryInsOffCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryInsOffCard(P, 'new', Result);
        ObserveRead(Observer, 'new', Read, Result);
        Read := TryInsOffCard(P, 'NoAfterNew', Result);
        ObserveRead(Observer, 'NoAfterNew', Read, Result);
        Read := TryInsOffCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('open', '');
        Observer.Expect('No', 'R1');
        Observer.Expect('new|text', 'New method failed because Insert is not allowed. Page = LT RCI InsOff Card - R1, Id = 81461.');
        Observer.Expect('new|code', 'DB:ClientInsertDenied');
        Observer.Expect('NoAfterNew', 'R1');
        Observer.Expect('close', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Create_InsOffList_New()
    var
        P: TestPage "LT RCI InsOff List";
        Launch: TestPage "LT RCI Launch Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RCI Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryLaunchCard(Launch, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'launch', Read, Result);
        P.Trap();
        Read := TryLaunchCard(Launch, 'action:CreateInsOffList', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryInsOffList(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryInsOffList(P, 'new', Result);
        ObserveRead(Observer, 'new', Read, Result);
        Read := TryInsOffList(P, 'NoAfterNew', Result);
        ObserveRead(Observer, 'NoAfterNew', Read, Result);
        Read := TryInsOffList(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Read := TryLaunchCard(Launch, 'close', Result);
        ObserveRead(Observer, 'launchClose', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('launch', '');
        Observer.Expect('open', '');
        Observer.Expect('No', 'R1');
        Observer.Expect('new|text', 'New method failed because Insert is not allowed. Page = New - LT RCI InsOff List, Id = 81463.');
        Observer.Expect('new|code', 'DB:ClientInsertDenied');
        Observer.Expect('NoAfterNew', 'R1');
        Observer.Expect('close', '');
        Observer.Expect('launchClose', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure Create_PlainWorksheet_TwoRows()
    var
        P: TestPage "LT RCI Plain Worksheet";
        Launch: TestPage "LT RCI Launch Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RCI Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(2);
        Read := TryLaunchCard(Launch, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'launch', Read, Result);
        P.Trap();
        Read := TryLaunchCard(Launch, 'action:CreatePlainWs', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryPlainWs(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryPlainWs(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryPlainWs(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryPlainWs(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryPlainWs(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryPlainWs(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryPlainWs(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Read := TryLaunchCard(Launch, 'close', Result);
        ObserveRead(Observer, 'launchClose', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('launch', '');
        Observer.Expect('open|text', 'The view mode ''Create'' is not supported by the page ID ''81480''.');
        Observer.Expect('open|code', 'TestWrapped:NotSupportedPageViewMode');
        Observer.Expect('No|text', 'The TestPage is not open.');
        Observer.Expect('No|code', 'TestPageNotOpened');
        Observer.Expect('Name|text', 'The TestPage is not open.');
        Observer.Expect('Name|code', 'TestPageNotOpened');
        Observer.Expect('NoEditable|text', 'The TestPage is not open.');
        Observer.Expect('NoEditable|code', 'TestPageNotOpened');
        Observer.Expect('PageEditable|text', 'The TestPage is not open.');
        Observer.Expect('PageEditable|code', 'TestPageNotOpened');
        Observer.Expect('next|text', 'The TestPage is not open.');
        Observer.Expect('next|code', 'TestPageNotOpened');
        Observer.Expect('NoAfterNext|text', 'The TestPage is not open.');
        Observer.Expect('NoAfterNext|code', 'TestPageNotOpened');
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Expect('launchClose', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure OpenEdit_InsOffCard_Empty()
    var
        P: TestPage "LT RCI InsOff Card";
        Observer: Codeunit "Probe Observer";
        Row: Record "LT RCI Row";
        Result: Text;
        Read: Boolean;
    begin
        Initialize(0);
        Read := TryInsOffCard(P, 'open:OpenEdit', Result);
        ObserveRead(Observer, 'open', Read, Result);
        Read := TryInsOffCard(P, 'No', Result);
        ObserveRead(Observer, 'No', Read, Result);
        Read := TryInsOffCard(P, 'Name', Result);
        ObserveRead(Observer, 'Name', Read, Result);
        Read := TryInsOffCard(P, 'NoEditable', Result);
        ObserveRead(Observer, 'NoEditable', Read, Result);
        Read := TryInsOffCard(P, 'PageEditable', Result);
        ObserveRead(Observer, 'PageEditable', Read, Result);
        Read := TryInsOffCard(P, 'next', Result);
        ObserveRead(Observer, 'next', Read, Result);
        Read := TryInsOffCard(P, 'NoAfterNext', Result);
        ObserveRead(Observer, 'NoAfterNext', Read, Result);
        Read := TryInsOffCard(P, 'close', Result);
        ObserveRead(Observer, 'close', Read, Result);
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('open', '');
        Observer.Expect('No', '');
        Observer.Expect('Name', '');
        Observer.Expect('NoEditable', 'No');
        Observer.Expect('PageEditable', 'Yes');
        Observer.Expect('next', 'No');
        Observer.Expect('NoAfterNext', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    local procedure Initialize(RowCount: Integer)
    var
        Row: Record "LT RCI Row";
        Log: Codeunit "LT RCI Log";
    begin
        Row.DeleteAll();
        Log.Reset();
        HandlerReads := '';
        // Inserted in reverse, so the first row by key (R1) is not the first one inserted.
        if RowCount >= 2 then begin
            Row."No." := 'R2';
            Row.Name := 'Second';
            Row.Insert();
        end;
        if RowCount >= 1 then begin
            Row."No." := 'R1';
            Row.Name := 'First';
            Row.Insert();
        end;
    end;

    local procedure ObserveRead(var Observer: Codeunit "Probe Observer"; ObservedName: Text; Read: Boolean; Result: Text)
    begin
        if Read then
            Observer.Observe(ObservedName, Result)
        else
            Observer.ObserveError(ObservedName);
    end;

    [PageHandler]
    procedure InsOffCardHandler(var P: TestPage "LT RCI InsOff Card")
    var
        Result: Text;
    begin
        if TryInsOffCard(P, 'No', Result) then
            HandlerReads += 'No=' + Result + ';'
        else begin
            HandlerReads += 'No!' + GetLastErrorText() + ';';
            ClearLastError();
        end;
        if TryInsOffCard(P, 'Name', Result) then
            HandlerReads += 'Name=' + Result + ';'
        else begin
            HandlerReads += 'Name!' + GetLastErrorText() + ';';
            ClearLastError();
        end;
        if TryInsOffCard(P, 'NoEditable', Result) then
            HandlerReads += 'NoEditable=' + Result + ';'
        else begin
            HandlerReads += 'NoEditable!' + GetLastErrorText() + ';';
            ClearLastError();
        end;
        if TryInsOffCard(P, 'PageEditable', Result) then
            HandlerReads += 'PageEditable=' + Result + ';'
        else begin
            HandlerReads += 'PageEditable!' + GetLastErrorText() + ';';
            ClearLastError();
        end;
        if TryInsOffCard(P, 'next', Result) then
            HandlerReads += 'next=' + Result + ';'
        else begin
            HandlerReads += 'next!' + GetLastErrorText() + ';';
            ClearLastError();
        end;
        if TryInsOffCard(P, 'NoAfterNext', Result) then
            HandlerReads += 'NoAfterNext=' + Result + ';'
        else begin
            HandlerReads += 'NoAfterNext!' + GetLastErrorText() + ';';
            ClearLastError();
        end;
    end;

    [ModalPageHandler]
    procedure InsOffDialogHandler(var P: TestPage "LT RCI InsOff Dialog")
    var
        Result: Text;
    begin
        if TryInsOffDialog(P, 'No', Result) then
            HandlerReads += 'No=' + Result + ';'
        else begin
            HandlerReads += 'No!' + GetLastErrorText() + ';';
            ClearLastError();
        end;
        if TryInsOffDialog(P, 'Name', Result) then
            HandlerReads += 'Name=' + Result + ';'
        else begin
            HandlerReads += 'Name!' + GetLastErrorText() + ';';
            ClearLastError();
        end;
        if TryInsOffDialog(P, 'NoEditable', Result) then
            HandlerReads += 'NoEditable=' + Result + ';'
        else begin
            HandlerReads += 'NoEditable!' + GetLastErrorText() + ';';
            ClearLastError();
        end;
        if TryInsOffDialog(P, 'PageEditable', Result) then
            HandlerReads += 'PageEditable=' + Result + ';'
        else begin
            HandlerReads += 'PageEditable!' + GetLastErrorText() + ';';
            ClearLastError();
        end;
        if TryInsOffDialog(P, 'next', Result) then
            HandlerReads += 'next=' + Result + ';'
        else begin
            HandlerReads += 'next!' + GetLastErrorText() + ';';
            ClearLastError();
        end;
        if TryInsOffDialog(P, 'NoAfterNext', Result) then
            HandlerReads += 'NoAfterNext=' + Result + ';'
        else begin
            HandlerReads += 'NoAfterNext!' + GetLastErrorText() + ';';
            ClearLastError();
        end;
    end;

    [TryFunction]
    local procedure TryLaunchCard(var P: TestPage "LT RCI Launch Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenEdit':
                P.OpenEdit();
            'goto:R2':
                Result := Format(P.GoToKey('R2'));
            'close':
                P.Close();
            'action:CreateInsOffCard':
                P.CreateInsOffCard.Invoke();
            'action:CreateInsOffDoc':
                P.CreateInsOffDoc.Invoke();
            'action:CreateInsOffList':
                P.CreateInsOffList.Invoke();
            'action:CreateInsOffListPlus':
                P.CreateInsOffListPlus.Invoke();
            'action:CreateInsOffWs':
                P.CreateInsOffWs.Invoke();
            'action:CreateExtInsOffCard':
                P.CreateExtInsOffCard.Invoke();
            'action:CreateRoInsOffCard':
                P.CreateRoInsOffCard.Invoke();
            'action:CreateModOffInsOffCard':
                P.CreateModOffInsOffCard.Invoke();
            'action:CreateModOffCard':
                P.CreateModOffCard.Invoke();
            'action:CreateInsOffTrigCard':
                P.CreateInsOffTrigCard.Invoke();
            'action:CreateInsOffViewDescCard':
                P.CreateInsOffViewDescCard.Invoke();
            'action:CreateInsOffTempCard':
                P.CreateInsOffTempCard.Invoke();
            'action:CreateInsOffDialog':
                P.CreateInsOffDialog.Invoke();
            'action:CreatePlainCard':
                P.CreatePlainCard.Invoke();
            'action:CreatePlainWs':
                P.CreatePlainWs.Invoke();
            'action:CreateLinkInsOff':
                P.CreateLinkInsOff.Invoke();
            'action:CreateOnRecInsOff':
                P.CreateOnRecInsOff.Invoke();
        end;
    end;

    [TryFunction]
    local procedure TryLaunchList(var P: TestPage "LT RCI Launch List"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenEdit':
                P.OpenEdit();
            'goto:R2':
                Result := Format(P.GoToKey('R2'));
            'close':
                P.Close();
            'action:CreateInsOffCard':
                P.CreateInsOffCard.Invoke();
        end;
    end;

    [TryFunction]
    local procedure TryInsOffCard(var P: TestPage "LT RCI InsOff Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenEdit':
                P.OpenEdit();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'Caption', 'CaptionAfterNext':
                Result := P.Caption();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryInsOffDoc(var P: TestPage "LT RCI InsOff Doc"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenEdit':
                P.OpenEdit();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'Caption', 'CaptionAfterNext':
                Result := P.Caption();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryInsOffList(var P: TestPage "LT RCI InsOff List"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenEdit':
                P.OpenEdit();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'Caption', 'CaptionAfterNext':
                Result := P.Caption();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryInsOffListPlus(var P: TestPage "LT RCI InsOff ListPlus"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenEdit':
                P.OpenEdit();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'Caption', 'CaptionAfterNext':
                Result := P.Caption();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryInsOffWs(var P: TestPage "LT RCI InsOff Worksheet"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenEdit':
                P.OpenEdit();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'Caption', 'CaptionAfterNext':
                Result := P.Caption();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryExtInsOffCard(var P: TestPage "LT RCI Ext InsOff Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenEdit':
                P.OpenEdit();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'Caption', 'CaptionAfterNext':
                Result := P.Caption();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryRoInsOffCard(var P: TestPage "LT RCI RO InsOff Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenEdit':
                P.OpenEdit();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'Caption', 'CaptionAfterNext':
                Result := P.Caption();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryModOffInsOffCard(var P: TestPage "LT RCI ModOff InsOff Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenEdit':
                P.OpenEdit();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'Caption', 'CaptionAfterNext':
                Result := P.Caption();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryModOffCard(var P: TestPage "LT RCI ModOff Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenEdit':
                P.OpenEdit();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'Caption', 'CaptionAfterNext':
                Result := P.Caption();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryInsOffTrigCard(var P: TestPage "LT RCI InsOff Trig Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenEdit':
                P.OpenEdit();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'Caption', 'CaptionAfterNext':
                Result := P.Caption();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryInsOffViewDescCard(var P: TestPage "LT RCI InsOff View Desc Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenEdit':
                P.OpenEdit();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'Caption', 'CaptionAfterNext':
                Result := P.Caption();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryInsOffTempCard(var P: TestPage "LT RCI InsOff Temp Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenEdit':
                P.OpenEdit();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'Caption', 'CaptionAfterNext':
                Result := P.Caption();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryInsOffDialog(var P: TestPage "LT RCI InsOff Dialog"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenEdit':
                P.OpenEdit();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'Caption', 'CaptionAfterNext':
                Result := P.Caption();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryPlainCard(var P: TestPage "LT RCI Plain Card"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenEdit':
                P.OpenEdit();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'Caption', 'CaptionAfterNext':
                Result := P.Caption();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;

    [TryFunction]
    local procedure TryPlainWs(var P: TestPage "LT RCI Plain Worksheet"; What: Text; var Result: Text)
    begin
        Result := '';
        case What of
            'open:OpenEdit':
                P.OpenEdit();
            'No', 'NoAfterNext', 'NoAfterNew':
                Result := P."No.".Value();
            'Name':
                Result := P.Name.Value();
            'Caption', 'CaptionAfterNext':
                Result := P.Caption();
            'NoEditable', 'NoEditableAfterNew':
                Result := Format(P."No.".Editable());
            'PageEditable':
                Result := Format(P.Editable());
            'next':
                Result := Format(P.Next());
            'new':
                P.New();
            'setName':
                P.Name.SetValue('Typed');
            'close':
                P.Close();
        end;
    end;
}
