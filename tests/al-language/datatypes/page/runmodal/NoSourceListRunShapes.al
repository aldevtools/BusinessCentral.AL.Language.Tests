// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a BC service tier (al-runner pull request 10434); every literal asserted below is what that tier produced.
// local object: the test codeunit only; its pages, tables, log and subscribers are in this file.
// Facts: NoSourceListLookupRecord.al pins Page.RunModal(Id) and Page.RunModal(Id, Rec) of a List page without a SourceTable. This file adds
//   the neighbors: (1) a page handler that invokes nothing (and one that calls Close), for RunModal and Run; (2) the page named
//   (Page::Name), a numeric literal, an integer variable and a Page variable; (3) a Variant that holds a record, passed as the record argument.
// Results (BC 27.5, 28.5 and 29.0, the same on each; "sourceless" = a page without a SourceTable; Unset = Editable unset, False = Editable = false):
//   - A modal page handler that invokes nothing: Page.RunModal(Id) returns LookupCancel and the log is the open events, the handler, then the close
//     events, without the extra OnAfterGetCurrRecord pair that an explicit Cancel.Invoke() adds. Same for a sourceless Card and a sourced List, with the
//     result used or discarded; running it twice in one test opens a fresh page each time. Page.Run(Id) with a page handler that does nothing logs the same.
//   - A handler that calls Close() on the TestPage: Page.RunModal fails with 'The RunModal procedure could not close the page <id> as it has already been
//     closed.' (code TestCodeUnit) after the full close log; with Page.Run the Close() call raises nothing.
//   - Page::Name, a numeric literal and an integer variable give the same result and log for RunModal and for Run; Page.RunModal through a Page variable
//     returns OK where the static call returns LookupOK. A record handed by literal or variable id raises TableIdMismatch as by Page::Name;
//     SetRecord and SetTableView on a Page variable of a sourceless page raise FormSourceTable ('The source table on the <name> page (page number Page <name>)
//     cannot be accessed because it does not exist.').
//   - A Variant holding a Record is treated as the Record: an empty, one-row, filtered, temporary or other-table record in a Variant, and a Record variable,
//     all raise TableIdMismatch on a sourceless page for RunModal and Run (also with a field argument) and open a sourced page of the same table.
//     A RecordRef in a Variant does the same (mismatch on the sourceless page, opens the sourced one). A Variant holding an Integer raises code Conversion, an empty
//     Variant code NotInitialized (the texts name .NET types and are not asserted).
// BC versions: 27 to 29 (CI matrix)

codeunit 74481 "LT SLS Log"
{
    SingleInstance = true;

    var
        Lines: Text;
        ModeText: Text;

    procedure Add(Line: Text)
    begin
        Lines += Line + ';';
    end;

    procedure Dump(): Text
    begin
        exit(Lines);
    end;

    procedure Start(NewMode: Text)
    begin
        Lines := '';
        ModeText := NewMode;
    end;

    procedure Mode(): Text
    begin
        exit(ModeText);
    end;
}

table 74482 "LT SLS Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

table 74483 "LT SLS Other"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

page 74484 "LT SLS List Unset"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(TxtF; Txt) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('U.page.OnOpenPage');
    end;

    trigger OnClosePage()
    begin
        Log.Add('U.page.OnClosePage');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('U.page.OnQueryClosePage');
        exit(true);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('U.page.OnAfterGetCurrRecord');
    end;

    var
        Txt: Text;
        Log: Codeunit "LT SLS Log";
}

page 74485 "LT SLS List False"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            field(TxtF; Txt) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('F.page.OnOpenPage');
    end;

    trigger OnClosePage()
    begin
        Log.Add('F.page.OnClosePage');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('F.page.OnQueryClosePage');
        exit(true);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('F.page.OnAfterGetCurrRecord');
    end;

    var
        Txt: Text;
        Log: Codeunit "LT SLS Log";
}

page 74486 "LT SLS Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(TxtF; Txt) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('C.page.OnOpenPage');
    end;

    trigger OnClosePage()
    begin
        Log.Add('C.page.OnClosePage');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('C.page.OnQueryClosePage');
        exit(true);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C.page.OnAfterGetCurrRecord');
    end;

    var
        Txt: Text;
        Log: Codeunit "LT SLS Log";
}

page 74487 "LT SLS Src List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT SLS Row";

    layout
    {
        area(Content)
        {
            field(IdF; Rec.Id) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('S.page.OnOpenPage');
    end;

    trigger OnClosePage()
    begin
        Log.Add('S.page.OnClosePage');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('S.page.OnQueryClosePage');
        exit(true);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('S.page.OnAfterGetCurrRecord');
    end;

    var
        Txt: Text;
        Log: Codeunit "LT SLS Log";
}

codeunit 74488 "LT SLS Subscribers"
{
    var
        Log: Codeunit "LT SLS Log";

    [EventSubscriber(ObjectType::Page, Page::"LT SLS List Unset", 'OnOpenPageEvent', '', false, false)]
    local procedure UOnOpenPageEvent()
    begin
        Log.Add('U.OnOpenPageEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT SLS List Unset", 'OnClosePageEvent', '', false, false)]
    local procedure UOnClosePageEvent()
    begin
        Log.Add('U.OnClosePageEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT SLS List Unset", 'OnQueryClosePageEvent', '', false, false)]
    local procedure UOnQueryClosePageEvent()
    begin
        Log.Add('U.OnQueryClosePageEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT SLS List Unset", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure UOnAfterGetCurrRecordEvent()
    begin
        Log.Add('U.OnAfterGetCurrRecordEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT SLS List False", 'OnOpenPageEvent', '', false, false)]
    local procedure FOnOpenPageEvent()
    begin
        Log.Add('F.OnOpenPageEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT SLS List False", 'OnClosePageEvent', '', false, false)]
    local procedure FOnClosePageEvent()
    begin
        Log.Add('F.OnClosePageEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT SLS List False", 'OnQueryClosePageEvent', '', false, false)]
    local procedure FOnQueryClosePageEvent()
    begin
        Log.Add('F.OnQueryClosePageEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT SLS List False", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure FOnAfterGetCurrRecordEvent()
    begin
        Log.Add('F.OnAfterGetCurrRecordEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT SLS Card", 'OnOpenPageEvent', '', false, false)]
    local procedure COnOpenPageEvent()
    begin
        Log.Add('C.OnOpenPageEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT SLS Card", 'OnClosePageEvent', '', false, false)]
    local procedure COnClosePageEvent()
    begin
        Log.Add('C.OnClosePageEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT SLS Card", 'OnQueryClosePageEvent', '', false, false)]
    local procedure COnQueryClosePageEvent()
    begin
        Log.Add('C.OnQueryClosePageEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT SLS Card", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure COnAfterGetCurrRecordEvent()
    begin
        Log.Add('C.OnAfterGetCurrRecordEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT SLS Src List", 'OnOpenPageEvent', '', false, false)]
    local procedure SOnOpenPageEvent()
    begin
        Log.Add('S.OnOpenPageEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT SLS Src List", 'OnClosePageEvent', '', false, false)]
    local procedure SOnClosePageEvent()
    begin
        Log.Add('S.OnClosePageEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT SLS Src List", 'OnQueryClosePageEvent', '', false, false)]
    local procedure SOnQueryClosePageEvent()
    begin
        Log.Add('S.OnQueryClosePageEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT SLS Src List", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure SOnAfterGetCurrRecordEvent()
    begin
        Log.Add('S.OnAfterGetCurrRecordEvent');
    end;
}

codeunit 74489 "LT SLS Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "LT SLS Log";

    [ModalPageHandler]
    procedure MHU(var P: TestPage "LT SLS List Unset")
    begin
        Log.Add('handler U');
        if Log.Mode() = 'OK' then
            P.OK().Invoke();
        if Log.Mode() = 'Cancel' then
            P.Cancel().Invoke();
        if Log.Mode() = 'Close' then
            P.Close();
    end;

    [PageHandler]
    procedure PHU(var P: TestPage "LT SLS List Unset")
    begin
        Log.Add('handler U');
        if Log.Mode() = 'Close' then
            P.Close();
    end;

    [ModalPageHandler]
    procedure MHF(var P: TestPage "LT SLS List False")
    begin
        Log.Add('handler F');
        if Log.Mode() = 'OK' then
            P.OK().Invoke();
        if Log.Mode() = 'Cancel' then
            P.Cancel().Invoke();
        if Log.Mode() = 'Close' then
            P.Close();
    end;

    [PageHandler]
    procedure PHF(var P: TestPage "LT SLS List False")
    begin
        Log.Add('handler F');
        if Log.Mode() = 'Close' then
            P.Close();
    end;

    [ModalPageHandler]
    procedure MHC(var P: TestPage "LT SLS Card")
    begin
        Log.Add('handler C');
        if Log.Mode() = 'OK' then
            P.OK().Invoke();
        if Log.Mode() = 'Cancel' then
            P.Cancel().Invoke();
        if Log.Mode() = 'Close' then
            P.Close();
    end;

    [PageHandler]
    procedure PHC(var P: TestPage "LT SLS Card")
    begin
        Log.Add('handler C');
        if Log.Mode() = 'Close' then
            P.Close();
    end;

    [ModalPageHandler]
    procedure MHS(var P: TestPage "LT SLS Src List")
    begin
        Log.Add('handler S');
        if Log.Mode() = 'OK' then
            P.OK().Invoke();
        if Log.Mode() = 'Cancel' then
            P.Cancel().Invoke();
        if Log.Mode() = 'Close' then
            P.Close();
    end;

    [PageHandler]
    procedure PHS(var P: TestPage "LT SLS Src List")
    begin
        Log.Add('handler S');
        if Log.Mode() = 'Close' then
            P.Close();
    end;

    local procedure Initialize()
    var
        Row: Record "LT SLS Row";
        Other: Record "LT SLS Other";
    begin
        Row.DeleteAll();
        Other.DeleteAll();
    end;

    [Test]
    [HandlerFunctions('MHU')]
    procedure Unset_RunModalId_HandlerNothing_ResultUsed()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Nothing');
        Act := Page.RunModal(Page::"LT SLS List Unset");
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler U;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PHU')]
    procedure Unset_RunId_HandlerNothing()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Log.Start('Nothing');
        Page.Run(Page::"LT SLS List Unset");
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler U;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MHU')]
    procedure Unset_RunModalId_HandlerClose_ResultUsed()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Close');
        asserterror Act := Page.RunModal(Page::"LT SLS List Unset");
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The RunModal procedure could not close the page 74484 as it has already been closed.');
        Observer.Expect('error|code', 'TestCodeUnit');
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler U;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PHU')]
    procedure Unset_RunId_HandlerClose()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Log.Start('Close');
        Page.Run(Page::"LT SLS List Unset");
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler U;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MHF')]
    procedure False_RunModalId_HandlerNothing_ResultUsed()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Nothing');
        Act := Page.RunModal(Page::"LT SLS List False");
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler F;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PHF')]
    procedure False_RunId_HandlerNothing()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Log.Start('Nothing');
        Page.Run(Page::"LT SLS List False");
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler F;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MHF')]
    procedure False_RunModalId_HandlerClose_ResultUsed()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Close');
        asserterror Act := Page.RunModal(Page::"LT SLS List False");
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The RunModal procedure could not close the page 74485 as it has already been closed.');
        Observer.Expect('error|code', 'TestCodeUnit');
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler F;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PHF')]
    procedure False_RunId_HandlerClose()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Log.Start('Close');
        Page.Run(Page::"LT SLS List False");
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler F;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MHC')]
    procedure Card_RunModalId_HandlerNothing_ResultUsed()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Nothing');
        Act := Page.RunModal(Page::"LT SLS Card");
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'C.page.OnOpenPage;C.OnOpenPageEvent;C.page.OnAfterGetCurrRecord;C.OnAfterGetCurrRecordEvent;handler C;C.page.OnQueryClosePage;C.OnQueryClosePageEvent;C.page.OnClosePage;C.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PHC')]
    procedure Card_RunId_HandlerNothing()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Log.Start('Nothing');
        Page.Run(Page::"LT SLS Card");
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'C.page.OnOpenPage;C.OnOpenPageEvent;C.page.OnAfterGetCurrRecord;C.OnAfterGetCurrRecordEvent;handler C;C.page.OnQueryClosePage;C.OnQueryClosePageEvent;C.page.OnClosePage;C.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MHC')]
    procedure Card_RunModalId_HandlerClose_ResultUsed()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Close');
        asserterror Act := Page.RunModal(Page::"LT SLS Card");
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The RunModal procedure could not close the page 74486 as it has already been closed.');
        Observer.Expect('error|code', 'TestCodeUnit');
        Observer.Expect('log', 'C.page.OnOpenPage;C.OnOpenPageEvent;C.page.OnAfterGetCurrRecord;C.OnAfterGetCurrRecordEvent;handler C;C.page.OnQueryClosePage;C.OnQueryClosePageEvent;C.page.OnClosePage;C.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PHC')]
    procedure Card_RunId_HandlerClose()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Log.Start('Close');
        Page.Run(Page::"LT SLS Card");
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'C.page.OnOpenPage;C.OnOpenPageEvent;C.page.OnAfterGetCurrRecord;C.OnAfterGetCurrRecordEvent;handler C;C.page.OnQueryClosePage;C.OnQueryClosePageEvent;C.page.OnClosePage;C.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MHS')]
    procedure Src_RunModalId_HandlerNothing_ResultUsed()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Nothing');
        Act := Page.RunModal(Page::"LT SLS Src List");
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'S.page.OnOpenPage;S.OnOpenPageEvent;S.page.OnAfterGetCurrRecord;S.OnAfterGetCurrRecordEvent;handler S;S.page.OnQueryClosePage;S.OnQueryClosePageEvent;S.page.OnClosePage;S.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PHS')]
    procedure Src_RunId_HandlerNothing()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Log.Start('Nothing');
        Page.Run(Page::"LT SLS Src List");
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'S.page.OnOpenPage;S.OnOpenPageEvent;S.page.OnAfterGetCurrRecord;S.OnAfterGetCurrRecordEvent;handler S;S.page.OnQueryClosePage;S.OnQueryClosePageEvent;S.page.OnClosePage;S.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MHS')]
    procedure Src_RunModalId_HandlerClose_ResultUsed()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Close');
        asserterror Act := Page.RunModal(Page::"LT SLS Src List");
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The RunModal procedure could not close the page 74487 as it has already been closed.');
        Observer.Expect('error|code', 'TestCodeUnit');
        Observer.Expect('log', 'S.page.OnOpenPage;S.OnOpenPageEvent;S.page.OnAfterGetCurrRecord;S.OnAfterGetCurrRecordEvent;handler S;S.page.OnQueryClosePage;S.OnQueryClosePageEvent;S.page.OnClosePage;S.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PHS')]
    procedure Src_RunId_HandlerClose()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Log.Start('Close');
        Page.Run(Page::"LT SLS Src List");
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'S.page.OnOpenPage;S.OnOpenPageEvent;S.page.OnAfterGetCurrRecord;S.OnAfterGetCurrRecordEvent;handler S;S.page.OnQueryClosePage;S.OnQueryClosePageEvent;S.page.OnClosePage;S.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MHU')]
    procedure Unset_RunModalId_HandlerNothing_ResultDiscarded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Log.Start('Nothing');
        Page.RunModal(Page::"LT SLS List Unset");
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler U;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MHU')]
    procedure Unset_RunModalId_HandlerNothing_TwiceInOneTest()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Nothing');
        Act := Page.RunModal(Page::"LT SLS List Unset");
        Observer.Observe('action1', Format(Act));
        Act := Page.RunModal(Page::"LT SLS List Unset");
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action1', 'LookupCancel');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler U;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler U;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MHF')]
    procedure False_RunModalId_HandlerNothing_ResultDiscarded()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Log.Start('Nothing');
        Page.RunModal(Page::"LT SLS List False");
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler F;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MHF')]
    procedure False_RunModalId_HandlerNothing_TwiceInOneTest()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Nothing');
        Act := Page.RunModal(Page::"LT SLS List False");
        Observer.Observe('action1', Format(Act));
        Act := Page.RunModal(Page::"LT SLS List False");
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action1', 'LookupCancel');
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler F;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler F;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MHU')]
    procedure Unset_RunModal_PageName_ModeOK()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        Act := Page.RunModal(Page::"LT SLS List Unset");
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler U;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MHU')]
    procedure Unset_RunModal_NumericLiteral_ModeOK()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        Act := Page.RunModal(74484);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler U;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MHU')]
    procedure Unset_RunModal_IntegerVariable_ModeOK()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        IdVar: Integer;
    begin
        Initialize();
        Log.Start('OK');
        IdVar := 74484;
        Act := Page.RunModal(IdVar);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler U;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MHU')]
    procedure Unset_RunModal_PageVariable_ModeOK()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        PageVar: Page "LT SLS List Unset";
    begin
        Initialize();
        Log.Start('OK');
        Act := PageVar.RunModal();
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'OK');
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler U;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PHU')]
    procedure Unset_Run_PageName_ModeOK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Log.Start('Nothing');
        Page.Run(Page::"LT SLS List Unset");
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler U;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PHU')]
    procedure Unset_Run_NumericLiteral_ModeOK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Log.Start('Nothing');
        Page.Run(74484);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler U;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PHU')]
    procedure Unset_Run_IntegerVariable_ModeOK()
    var
        Observer: Codeunit "Probe Observer";
        IdVar: Integer;
    begin
        Initialize();
        Log.Start('Nothing');
        IdVar := 74484;
        Page.Run(IdVar);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler U;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PHU')]
    procedure Unset_Run_PageVariable_ModeOK()
    var
        Observer: Codeunit "Probe Observer";
        PageVar: Page "LT SLS List Unset";
    begin
        Initialize();
        Log.Start('Nothing');
        PageVar.Run();
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler U;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunModal_NumericLiteral_Rec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Row: Record "LT SLS Row";
    begin
        Initialize();
        Log.Start('OK');
        asserterror Act := Page.RunModal(74484, Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunModal_IntegerVariable_Rec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        IdVar: Integer;
        Row: Record "LT SLS Row";
    begin
        Initialize();
        Log.Start('OK');
        IdVar := 74484;
        asserterror Act := Page.RunModal(IdVar, Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_Run_NumericLiteral_Rec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
    begin
        Initialize();
        Log.Start('OK');
        asserterror Page.Run(74484, Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_Run_IntegerVariable_Rec()
    var
        Observer: Codeunit "Probe Observer";
        IdVar: Integer;
        Row: Record "LT SLS Row";
    begin
        Initialize();
        Log.Start('OK');
        IdVar := 74484;
        asserterror Page.Run(IdVar, Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_PageVariable_SetRecord()
    var
        Observer: Codeunit "Probe Observer";
        PageVar: Page "LT SLS List Unset";
        Row: Record "LT SLS Row";
    begin
        Initialize();
        Log.Start('OK');
        asserterror PageVar.SetRecord(Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The source table on the LT SLS List Unset page (page number Page LT SLS List Unset) cannot be accessed because it does not exist.');
        Observer.Expect('error|code', 'FormSourceTable');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_PageVariable_SetTableView()
    var
        Observer: Codeunit "Probe Observer";
        PageVar: Page "LT SLS List Unset";
        Row: Record "LT SLS Row";
    begin
        Initialize();
        Log.Start('OK');
        asserterror PageVar.SetTableView(Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The source table on the LT SLS List Unset page (page number Page LT SLS List Unset) cannot be accessed because it does not exist.');
        Observer.Expect('error|code', 'FormSourceTable');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MHF')]
    procedure False_RunModal_PageName_ModeOK()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        Act := Page.RunModal(Page::"LT SLS List False");
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler F;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MHF')]
    procedure False_RunModal_NumericLiteral_ModeOK()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        Act := Page.RunModal(74485);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler F;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MHF')]
    procedure False_RunModal_IntegerVariable_ModeOK()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        IdVar: Integer;
    begin
        Initialize();
        Log.Start('OK');
        IdVar := 74485;
        Act := Page.RunModal(IdVar);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler F;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MHF')]
    procedure False_RunModal_PageVariable_ModeOK()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        PageVar: Page "LT SLS List False";
    begin
        Initialize();
        Log.Start('OK');
        Act := PageVar.RunModal();
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'OK');
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler F;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PHF')]
    procedure False_Run_PageName_ModeOK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Log.Start('Nothing');
        Page.Run(Page::"LT SLS List False");
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler F;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PHF')]
    procedure False_Run_NumericLiteral_ModeOK()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Log.Start('Nothing');
        Page.Run(74485);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler F;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PHF')]
    procedure False_Run_IntegerVariable_ModeOK()
    var
        Observer: Codeunit "Probe Observer";
        IdVar: Integer;
    begin
        Initialize();
        Log.Start('Nothing');
        IdVar := 74485;
        Page.Run(IdVar);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler F;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PHF')]
    procedure False_Run_PageVariable_ModeOK()
    var
        Observer: Codeunit "Probe Observer";
        PageVar: Page "LT SLS List False";
    begin
        Initialize();
        Log.Start('Nothing');
        PageVar.Run();
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler F;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure False_RunModal_NumericLiteral_Rec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Row: Record "LT SLS Row";
    begin
        Initialize();
        Log.Start('OK');
        asserterror Act := Page.RunModal(74485, Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure False_RunModal_IntegerVariable_Rec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        IdVar: Integer;
        Row: Record "LT SLS Row";
    begin
        Initialize();
        Log.Start('OK');
        IdVar := 74485;
        asserterror Act := Page.RunModal(IdVar, Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure False_Run_NumericLiteral_Rec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
    begin
        Initialize();
        Log.Start('OK');
        asserterror Page.Run(74485, Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure False_Run_IntegerVariable_Rec()
    var
        Observer: Codeunit "Probe Observer";
        IdVar: Integer;
        Row: Record "LT SLS Row";
    begin
        Initialize();
        Log.Start('OK');
        IdVar := 74485;
        asserterror Page.Run(IdVar, Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure False_PageVariable_SetRecord()
    var
        Observer: Codeunit "Probe Observer";
        PageVar: Page "LT SLS List False";
        Row: Record "LT SLS Row";
    begin
        Initialize();
        Log.Start('OK');
        asserterror PageVar.SetRecord(Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The source table on the LT SLS List False page (page number Page LT SLS List False) cannot be accessed because it does not exist.');
        Observer.Expect('error|code', 'FormSourceTable');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure False_PageVariable_SetTableView()
    var
        Observer: Codeunit "Probe Observer";
        PageVar: Page "LT SLS List False";
        Row: Record "LT SLS Row";
    begin
        Initialize();
        Log.Start('OK');
        asserterror PageVar.SetTableView(Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The source table on the LT SLS List False page (page number Page LT SLS List False) cannot be accessed because it does not exist.');
        Observer.Expect('error|code', 'FormSourceTable');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunModalId_RecVar()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        asserterror Act := Page.RunModal(Page::"LT SLS List Unset", Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunId_RecVar()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
    begin
        Initialize();
        Log.Start('OK');
        asserterror Page.Run(Page::"LT SLS List Unset", Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunModalId_RecVar_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        Row.Id := 7;
        Row.Insert();
        asserterror Act := Page.RunModal(Page::"LT SLS List Unset", Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunId_RecVar_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
    begin
        Initialize();
        Log.Start('OK');
        Row.Id := 7;
        Row.Insert();
        asserterror Page.Run(Page::"LT SLS List Unset", Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunModalId_Variant_Rec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        V := Row;
        asserterror Act := Page.RunModal(Page::"LT SLS List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunId_Variant_Rec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
    begin
        Initialize();
        Log.Start('OK');
        V := Row;
        asserterror Page.Run(Page::"LT SLS List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunModalId_Variant_Rec_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        Row.Id := 7;
        Row.Insert();
        V := Row;
        asserterror Act := Page.RunModal(Page::"LT SLS List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunId_Variant_Rec_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
    begin
        Initialize();
        Log.Start('OK');
        Row.Id := 7;
        Row.Insert();
        V := Row;
        asserterror Page.Run(Page::"LT SLS List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunModalId_TempRecVar()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        asserterror Act := Page.RunModal(Page::"LT SLS List Unset", TempRow);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunId_TempRecVar()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
    begin
        Initialize();
        Log.Start('OK');
        asserterror Page.Run(Page::"LT SLS List Unset", TempRow);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunModalId_Variant_TempRec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        TempRow.Id := 7;
        TempRow.Insert();
        V := TempRow;
        asserterror Act := Page.RunModal(Page::"LT SLS List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunId_Variant_TempRec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
    begin
        Initialize();
        Log.Start('OK');
        TempRow.Id := 7;
        TempRow.Insert();
        V := TempRow;
        asserterror Page.Run(Page::"LT SLS List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunModalId_FilteredRecVar()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        Row.Id := 7;
        Row.Insert();
        Row.SetRange(Id, 7);
        asserterror Act := Page.RunModal(Page::"LT SLS List Unset", Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunId_FilteredRecVar()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
    begin
        Initialize();
        Log.Start('OK');
        Row.Id := 7;
        Row.Insert();
        Row.SetRange(Id, 7);
        asserterror Page.Run(Page::"LT SLS List Unset", Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunModalId_Variant_FilteredRec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        Row.Id := 7;
        Row.Insert();
        Row.SetRange(Id, 7);
        V := Row;
        asserterror Act := Page.RunModal(Page::"LT SLS List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunId_Variant_FilteredRec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
    begin
        Initialize();
        Log.Start('OK');
        Row.Id := 7;
        Row.Insert();
        Row.SetRange(Id, 7);
        V := Row;
        asserterror Page.Run(Page::"LT SLS List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunModalId_Variant_OtherTableRec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        V := Other;
        asserterror Act := Page.RunModal(Page::"LT SLS List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunId_Variant_OtherTableRec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
    begin
        Initialize();
        Log.Start('OK');
        V := Other;
        asserterror Page.Run(Page::"LT SLS List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunModalId_Variant_RecordRef()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        RecRef.GetTable(Row);
        V := RecRef;
        asserterror Act := Page.RunModal(Page::"LT SLS List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunId_Variant_RecordRef()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
    begin
        Initialize();
        Log.Start('OK');
        RecRef.GetTable(Row);
        V := RecRef;
        asserterror Page.Run(Page::"LT SLS List Unset", V);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunModalId_Variant_Integer()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        V := 5;
        asserterror Act := Page.RunModal(Page::"LT SLS List Unset", V);
        Observer.Observe('error|code', GetLastErrorCode());
        ClearLastError();
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|code', 'Conversion');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunId_Variant_Integer()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
    begin
        Initialize();
        Log.Start('OK');
        V := 5;
        asserterror Page.Run(Page::"LT SLS List Unset", V);
        Observer.Observe('error|code', GetLastErrorCode());
        ClearLastError();
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|code', 'Conversion');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunModalId_Variant_Empty()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        asserterror Act := Page.RunModal(Page::"LT SLS List Unset", V);
        Observer.Observe('error|code', GetLastErrorCode());
        ClearLastError();
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|code', 'NotInitialized');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunId_Variant_Empty()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
    begin
        Initialize();
        Log.Start('OK');
        asserterror Page.Run(Page::"LT SLS List Unset", V);
        Observer.Observe('error|code', GetLastErrorCode());
        ClearLastError();
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|code', 'NotInitialized');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure False_RunModalId_RecVar()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        asserterror Act := Page.RunModal(Page::"LT SLS List False", Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure False_RunId_RecVar()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
    begin
        Initialize();
        Log.Start('OK');
        asserterror Page.Run(Page::"LT SLS List False", Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure False_RunModalId_Variant_Rec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        V := Row;
        asserterror Act := Page.RunModal(Page::"LT SLS List False", V);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure False_RunId_Variant_Rec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
    begin
        Initialize();
        Log.Start('OK');
        V := Row;
        asserterror Page.Run(Page::"LT SLS List False", V);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure False_RunModalId_Variant_Rec_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        Row.Id := 7;
        Row.Insert();
        V := Row;
        asserterror Act := Page.RunModal(Page::"LT SLS List False", V);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure False_RunId_Variant_Rec_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
    begin
        Initialize();
        Log.Start('OK');
        Row.Id := 7;
        Row.Insert();
        V := Row;
        asserterror Page.Run(Page::"LT SLS List False", V);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure False_RunModalId_Variant_TempRec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        TempRow.Id := 7;
        TempRow.Insert();
        V := TempRow;
        asserterror Act := Page.RunModal(Page::"LT SLS List False", V);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure False_RunId_Variant_TempRec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
    begin
        Initialize();
        Log.Start('OK');
        TempRow.Id := 7;
        TempRow.Insert();
        V := TempRow;
        asserterror Page.Run(Page::"LT SLS List False", V);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MHS')]
    procedure Src_RunModalId_RecVar()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
        Act: Action;
    begin
        Initialize();
        Log.Start('Cancel');
        Act := Page.RunModal(Page::"LT SLS Src List", Row);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'S.page.OnOpenPage;S.OnOpenPageEvent;S.page.OnAfterGetCurrRecord;S.OnAfterGetCurrRecordEvent;handler S;S.page.OnQueryClosePage;S.OnQueryClosePageEvent;S.page.OnClosePage;S.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MHS')]
    procedure Src_RunModalId_RecVar_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
        Act: Action;
    begin
        Initialize();
        Log.Start('Cancel');
        Row.Id := 7;
        Row.Insert();
        Act := Page.RunModal(Page::"LT SLS Src List", Row);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'S.page.OnOpenPage;S.OnOpenPageEvent;S.page.OnAfterGetCurrRecord;S.OnAfterGetCurrRecordEvent;handler S;S.page.OnAfterGetCurrRecord;S.OnAfterGetCurrRecordEvent;S.page.OnQueryClosePage;S.OnQueryClosePageEvent;S.page.OnClosePage;S.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MHS')]
    procedure Src_RunModalId_Variant_Rec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
        Act: Action;
    begin
        Initialize();
        Log.Start('Cancel');
        V := Row;
        Act := Page.RunModal(Page::"LT SLS Src List", V);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'S.page.OnOpenPage;S.OnOpenPageEvent;S.page.OnAfterGetCurrRecord;S.OnAfterGetCurrRecordEvent;handler S;S.page.OnQueryClosePage;S.OnQueryClosePageEvent;S.page.OnClosePage;S.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MHS')]
    procedure Src_RunModalId_Variant_Rec_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
        Act: Action;
    begin
        Initialize();
        Log.Start('Cancel');
        Row.Id := 7;
        Row.Insert();
        V := Row;
        Act := Page.RunModal(Page::"LT SLS Src List", V);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'S.page.OnOpenPage;S.OnOpenPageEvent;S.page.OnAfterGetCurrRecord;S.OnAfterGetCurrRecordEvent;handler S;S.page.OnAfterGetCurrRecord;S.OnAfterGetCurrRecordEvent;S.page.OnQueryClosePage;S.OnQueryClosePageEvent;S.page.OnClosePage;S.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MHS')]
    procedure Src_RunModalId_TempRecVar()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
        Act: Action;
    begin
        Initialize();
        Log.Start('Cancel');
        Act := Page.RunModal(Page::"LT SLS Src List", TempRow);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'S.page.OnOpenPage;S.OnOpenPageEvent;S.page.OnAfterGetCurrRecord;S.OnAfterGetCurrRecordEvent;handler S;S.page.OnQueryClosePage;S.OnQueryClosePageEvent;S.page.OnClosePage;S.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MHS')]
    procedure Src_RunModalId_Variant_TempRec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
        Act: Action;
    begin
        Initialize();
        Log.Start('Cancel');
        TempRow.Id := 7;
        TempRow.Insert();
        V := TempRow;
        Act := Page.RunModal(Page::"LT SLS Src List", V);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'S.page.OnOpenPage;S.OnOpenPageEvent;S.page.OnAfterGetCurrRecord;S.OnAfterGetCurrRecordEvent;handler S;S.page.OnQueryClosePage;S.OnQueryClosePageEvent;S.page.OnClosePage;S.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MHS')]
    procedure Src_RunModalId_FilteredRecVar()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
        Act: Action;
    begin
        Initialize();
        Log.Start('Cancel');
        Row.Id := 7;
        Row.Insert();
        Row.SetRange(Id, 7);
        Act := Page.RunModal(Page::"LT SLS Src List", Row);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'S.page.OnOpenPage;S.OnOpenPageEvent;S.page.OnAfterGetCurrRecord;S.OnAfterGetCurrRecordEvent;handler S;S.page.OnAfterGetCurrRecord;S.OnAfterGetCurrRecordEvent;S.page.OnQueryClosePage;S.OnQueryClosePageEvent;S.page.OnClosePage;S.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MHS')]
    procedure Src_RunModalId_Variant_FilteredRec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
        Act: Action;
    begin
        Initialize();
        Log.Start('Cancel');
        Row.Id := 7;
        Row.Insert();
        Row.SetRange(Id, 7);
        V := Row;
        Act := Page.RunModal(Page::"LT SLS Src List", V);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'S.page.OnOpenPage;S.OnOpenPageEvent;S.page.OnAfterGetCurrRecord;S.OnAfterGetCurrRecordEvent;handler S;S.page.OnAfterGetCurrRecord;S.OnAfterGetCurrRecordEvent;S.page.OnQueryClosePage;S.OnQueryClosePageEvent;S.page.OnClosePage;S.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure Src_RunModalId_Variant_OtherTableRec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        V := Other;
        asserterror Act := Page.RunModal(Page::"LT SLS Src List", V);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MHS')]
    procedure Src_RunModalId_Variant_RecordRef()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
        Act: Action;
    begin
        Initialize();
        Log.Start('Cancel');
        RecRef.GetTable(Row);
        V := RecRef;
        Act := Page.RunModal(Page::"LT SLS Src List", V);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'S.page.OnOpenPage;S.OnOpenPageEvent;S.page.OnAfterGetCurrRecord;S.OnAfterGetCurrRecordEvent;handler S;S.page.OnQueryClosePage;S.OnQueryClosePageEvent;S.page.OnClosePage;S.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure Src_RunModalId_Variant_Integer()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        V := 5;
        asserterror Act := Page.RunModal(Page::"LT SLS Src List", V);
        Observer.Observe('error|code', GetLastErrorCode());
        ClearLastError();
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|code', 'Conversion');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Src_RunModalId_Variant_Empty()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        asserterror Act := Page.RunModal(Page::"LT SLS Src List", V);
        Observer.Observe('error|code', GetLastErrorCode());
        ClearLastError();
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|code', 'NotInitialized');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PHS')]
    procedure Src_RunId_RecVar()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
    begin
        Initialize();
        Log.Start('Nothing');
        Page.Run(Page::"LT SLS Src List", Row);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'S.page.OnOpenPage;S.OnOpenPageEvent;S.page.OnAfterGetCurrRecord;S.OnAfterGetCurrRecordEvent;handler S;S.page.OnQueryClosePage;S.OnQueryClosePageEvent;S.page.OnClosePage;S.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PHS')]
    procedure Src_RunId_Variant_Rec_OneRow()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
    begin
        Initialize();
        Log.Start('Nothing');
        Row.Id := 7;
        Row.Insert();
        V := Row;
        Page.Run(Page::"LT SLS Src List", V);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'S.page.OnOpenPage;S.OnOpenPageEvent;S.page.OnAfterGetCurrRecord;S.OnAfterGetCurrRecordEvent;handler S;S.page.OnQueryClosePage;S.OnQueryClosePageEvent;S.page.OnClosePage;S.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PHS')]
    procedure Src_RunId_Variant_TempRec()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        TempRow: Record "LT SLS Row" temporary;
        Other: Record "LT SLS Other";
        V: Variant;
        RecRef: RecordRef;
    begin
        Initialize();
        Log.Start('Nothing');
        TempRow.Id := 7;
        TempRow.Insert();
        V := TempRow;
        Page.Run(Page::"LT SLS Src List", V);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'S.page.OnOpenPage;S.OnOpenPageEvent;S.page.OnAfterGetCurrRecord;S.OnAfterGetCurrRecordEvent;handler S;S.page.OnQueryClosePage;S.OnQueryClosePageEvent;S.page.OnClosePage;S.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunModalId_RecVar_FieldArg()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        V: Variant;
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        asserterror Act := Page.RunModal(Page::"LT SLS List Unset", Row, Row.Id);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunModalId_Variant_Rec_FieldArg()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        V: Variant;
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        V := Row;
        asserterror Act := Page.RunModal(Page::"LT SLS List Unset", V, Row.Id);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure False_RunModalId_RecVar_FieldArg()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        V: Variant;
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        asserterror Act := Page.RunModal(Page::"LT SLS List False", Row, Row.Id);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure False_RunModalId_Variant_Rec_FieldArg()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        V: Variant;
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        V := Row;
        asserterror Act := Page.RunModal(Page::"LT SLS List False", V, Row.Id);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MHS')]
    procedure Src_RunModalId_RecVar_FieldArg()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        V: Variant;
        Act: Action;
    begin
        Initialize();
        Log.Start('Cancel');
        Act := Page.RunModal(Page::"LT SLS Src List", Row, Row.Id);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'S.page.OnOpenPage;S.OnOpenPageEvent;S.page.OnAfterGetCurrRecord;S.OnAfterGetCurrRecordEvent;handler S;S.page.OnQueryClosePage;S.OnQueryClosePageEvent;S.page.OnClosePage;S.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MHS')]
    procedure Src_RunModalId_Variant_Rec_FieldArg()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLS Row";
        V: Variant;
        Act: Action;
    begin
        Initialize();
        Log.Start('Cancel');
        V := Row;
        Act := Page.RunModal(Page::"LT SLS Src List", V, Row.Id);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'S.page.OnOpenPage;S.OnOpenPageEvent;S.page.OnAfterGetCurrRecord;S.OnAfterGetCurrRecordEvent;handler S;S.page.OnQueryClosePage;S.OnQueryClosePageEvent;S.page.OnClosePage;S.OnClosePageEvent;');
        Observer.Verify();
    end;
}

