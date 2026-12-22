// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a BC service tier (al-runner pull request 10434, review round 3); every literal asserted below is what that tier produced.
// local object: the test codeunit only; its pages, tables, log and subscribers are in this file.
// Facts: static Page.RunModal and Page.Run of a List without a SourceTable (Editable unset and false), and of a List with a SourceTable, crossed with
//   (1) a fresh database record of an unrelated table as the record argument, by the kind of handler (none, a TestPage handler that invokes OK, Cancel or
//   nothing, a Page-typed handler that sets Response to LookupOK, LookupCancel or leaves it), against the same call without a record;
//   (2) the page id as the constant Page::"Name", a numeric literal, a local Integer variable, a global Integer variable and the result of a function,
//   for RunModal and Run with and without the record and with each handler kind.
// Results (BC 27.5, 28.5 and 29.0, the same on each):
//   - The record of another table is refused with 'The table IDs do not match.' (code TableIdMismatch) before anything opens and before a handler is
//     chosen: a TestPage handler, a Page-typed handler and no handler all give the same error, the log is empty (no page trigger, no event, no handler),
//     with or without a row in the record, for RunModal and Run, and on the sourced List when the record is of another table. The sourced List with its own
//     table opens as usual.
//   - Without a record, a Page-typed handler runs without the page opening (no page trigger or event): its Response is the result (LookupOK, LookupCancel,
//     and None when left unset). A TestPage handler opens the page as NoSourcePageEvents.al pins. With no handler the call raises 'Unhandled UI: ModalPage <id>'
//     (code MissingUIHandler).
//   - The tests that would attach a handler to a call that is refused are not here: BC reports the unexecuted handler as a failure of the test
//     (the runner's text), so the refused cells with a handler are measured and listed in the pull request only.
//   - Writing the page id as a constant, a literal, a local or global Integer variable or a function result changes nothing in the result or the log, for every
//     call and handler above.
// BC versions: 27 to 29 (CI matrix)

codeunit 74490 "LT R3 Log"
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

table 74491 "LT R3 Row"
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

table 74492 "LT R3 Other"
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

page 74493 "LT R3 List Unset"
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
        Log: Codeunit "LT R3 Log";
}

page 74494 "LT R3 List False"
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
        Log: Codeunit "LT R3 Log";
}

page 74495 "LT R3 Src List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT R3 Row";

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
        Log: Codeunit "LT R3 Log";
}

codeunit 74496 "LT R3 Subscribers"
{
    var
        Log: Codeunit "LT R3 Log";

    [EventSubscriber(ObjectType::Page, Page::"LT R3 List Unset", 'OnOpenPageEvent', '', false, false)]
    local procedure UOnOpenPageEvent()
    begin
        Log.Add('U.OnOpenPageEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT R3 List Unset", 'OnClosePageEvent', '', false, false)]
    local procedure UOnClosePageEvent()
    begin
        Log.Add('U.OnClosePageEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT R3 List Unset", 'OnQueryClosePageEvent', '', false, false)]
    local procedure UOnQueryClosePageEvent()
    begin
        Log.Add('U.OnQueryClosePageEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT R3 List Unset", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure UOnAfterGetCurrRecordEvent()
    begin
        Log.Add('U.OnAfterGetCurrRecordEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT R3 List False", 'OnOpenPageEvent', '', false, false)]
    local procedure FOnOpenPageEvent()
    begin
        Log.Add('F.OnOpenPageEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT R3 List False", 'OnClosePageEvent', '', false, false)]
    local procedure FOnClosePageEvent()
    begin
        Log.Add('F.OnClosePageEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT R3 List False", 'OnQueryClosePageEvent', '', false, false)]
    local procedure FOnQueryClosePageEvent()
    begin
        Log.Add('F.OnQueryClosePageEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT R3 List False", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure FOnAfterGetCurrRecordEvent()
    begin
        Log.Add('F.OnAfterGetCurrRecordEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT R3 Src List", 'OnOpenPageEvent', '', false, false)]
    local procedure SOnOpenPageEvent()
    begin
        Log.Add('S.OnOpenPageEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT R3 Src List", 'OnClosePageEvent', '', false, false)]
    local procedure SOnClosePageEvent()
    begin
        Log.Add('S.OnClosePageEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT R3 Src List", 'OnQueryClosePageEvent', '', false, false)]
    local procedure SOnQueryClosePageEvent()
    begin
        Log.Add('S.OnQueryClosePageEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT R3 Src List", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure SOnAfterGetCurrRecordEvent()
    begin
        Log.Add('S.OnAfterGetCurrRecordEvent');
    end;
}

codeunit 74497 "LT R3 Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "LT R3 Log";
        GId: Integer;

    [ModalPageHandler]
    procedure MU(var P: TestPage "LT R3 List Unset")
    begin
        Log.Add('handler testpage U');
        if Log.Mode() = 'OK' then
            P.OK().Invoke();
        if Log.Mode() = 'Cancel' then
            P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure TU(var P: Page "LT R3 List Unset"; var Response: Action)
    begin
        Log.Add('handler typed U');
        if Log.Mode() = 'OK' then
            Response := Action::LookupOK;
        if Log.Mode() = 'Cancel' then
            Response := Action::LookupCancel;
    end;

    [PageHandler]
    procedure PU(var P: TestPage "LT R3 List Unset")
    begin
        Log.Add('handler pagehandler U');
    end;

    local procedure IdOfU(): Integer
    begin
        exit(Page::"LT R3 List Unset");
    end;

    [ModalPageHandler]
    procedure MF(var P: TestPage "LT R3 List False")
    begin
        Log.Add('handler testpage F');
        if Log.Mode() = 'OK' then
            P.OK().Invoke();
        if Log.Mode() = 'Cancel' then
            P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure TF(var P: Page "LT R3 List False"; var Response: Action)
    begin
        Log.Add('handler typed F');
        if Log.Mode() = 'OK' then
            Response := Action::LookupOK;
        if Log.Mode() = 'Cancel' then
            Response := Action::LookupCancel;
    end;

    [PageHandler]
    procedure PF(var P: TestPage "LT R3 List False")
    begin
        Log.Add('handler pagehandler F');
    end;

    local procedure IdOfF(): Integer
    begin
        exit(Page::"LT R3 List False");
    end;

    [ModalPageHandler]
    procedure MS(var P: TestPage "LT R3 Src List")
    begin
        Log.Add('handler testpage S');
        if Log.Mode() = 'OK' then
            P.OK().Invoke();
        if Log.Mode() = 'Cancel' then
            P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure TS(var P: Page "LT R3 Src List"; var Response: Action)
    begin
        Log.Add('handler typed S');
        if Log.Mode() = 'OK' then
            Response := Action::LookupOK;
        if Log.Mode() = 'Cancel' then
            Response := Action::LookupCancel;
    end;

    [PageHandler]
    procedure PS(var P: TestPage "LT R3 Src List")
    begin
        Log.Add('handler pagehandler S');
    end;

    local procedure IdOfS(): Integer
    begin
        exit(Page::"LT R3 Src List");
    end;

    local procedure Initialize()
    var
        Row: Record "LT R3 Row";
        Other: Record "LT R3 Other";
    begin
        Row.DeleteAll();
        Other.DeleteAll();
        GId := 0;
    end;

    [Test]
    procedure Unset_RunModalRec_Const_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Row: Record "LT R3 Row";
    begin
        Initialize();
        Log.Start('OK');
        asserterror Act := Page.RunModal(Page::"LT R3 List Unset", Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunModal_Const_NoHandler_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        asserterror Act := Page.RunModal(Page::"LT R3 List Unset");
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'Unhandled UI: ModalPage 74493');
        Observer.Expect('error|code', 'MissingUIHandler');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MU')]
    procedure Unset_RunModal_Const_TestPageOK_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        Act := Page.RunModal(Page::"LT R3 List Unset");
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler testpage U;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MU')]
    procedure Unset_RunModal_Const_TestPageCancel_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Cancel');
        Act := Page.RunModal(Page::"LT R3 List Unset");
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler testpage U;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MU')]
    procedure Unset_RunModal_Const_TestPageNothing_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Nothing');
        Act := Page.RunModal(Page::"LT R3 List Unset");
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler testpage U;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TU')]
    procedure Unset_RunModal_Const_TypedOK_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        Act := Page.RunModal(Page::"LT R3 List Unset");
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'handler typed U;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TU')]
    procedure Unset_RunModal_Const_TypedCancel_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Cancel');
        Act := Page.RunModal(Page::"LT R3 List Unset");
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'handler typed U;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TU')]
    procedure Unset_RunModal_Const_TypedNothing_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Nothing');
        Act := Page.RunModal(Page::"LT R3 List Unset");
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'None');
        Observer.Expect('log', 'handler typed U;');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunRec_Const_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT R3 Row";
    begin
        Initialize();
        Log.Start('OK');
        asserterror Page.Run(Page::"LT R3 List Unset", Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PU')]
    procedure Unset_Run_Const_PageHandler_NoRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Log.Start('Nothing');
        Page.Run(Page::"LT R3 List Unset");
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler pagehandler U;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MU')]
    procedure Unset_RunModal_Literal_TestPageOK_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        Act := Page.RunModal(74493);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler testpage U;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MU')]
    procedure Unset_RunModal_Literal_TestPageCancel_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Cancel');
        Act := Page.RunModal(74493);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler testpage U;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MU')]
    procedure Unset_RunModal_Literal_TestPageNothing_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Nothing');
        Act := Page.RunModal(74493);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler testpage U;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TU')]
    procedure Unset_RunModal_Literal_TypedOK_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        Act := Page.RunModal(74493);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'handler typed U;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TU')]
    procedure Unset_RunModal_Literal_TypedCancel_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Cancel');
        Act := Page.RunModal(74493);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'handler typed U;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PU')]
    procedure Unset_Run_Literal_PageHandler_NoRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Log.Start('Nothing');
        Page.Run(74493);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler pagehandler U;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunModalRec_Literal_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Row: Record "LT R3 Row";
    begin
        Initialize();
        Log.Start('OK');
        asserterror Act := Page.RunModal(74493, Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunRec_Literal_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT R3 Row";
    begin
        Initialize();
        Log.Start('OK');
        asserterror Page.Run(74493, Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MU')]
    procedure Unset_RunModal_Local_TestPageOK_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Id: Integer;
    begin
        Initialize();
        Log.Start('OK');
        Id := Page::"LT R3 List Unset";
        Act := Page.RunModal(Id);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler testpage U;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MU')]
    procedure Unset_RunModal_Local_TestPageCancel_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Id: Integer;
    begin
        Initialize();
        Log.Start('Cancel');
        Id := Page::"LT R3 List Unset";
        Act := Page.RunModal(Id);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler testpage U;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MU')]
    procedure Unset_RunModal_Local_TestPageNothing_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Id: Integer;
    begin
        Initialize();
        Log.Start('Nothing');
        Id := Page::"LT R3 List Unset";
        Act := Page.RunModal(Id);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler testpage U;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TU')]
    procedure Unset_RunModal_Local_TypedOK_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Id: Integer;
    begin
        Initialize();
        Log.Start('OK');
        Id := Page::"LT R3 List Unset";
        Act := Page.RunModal(Id);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'handler typed U;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TU')]
    procedure Unset_RunModal_Local_TypedCancel_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Id: Integer;
    begin
        Initialize();
        Log.Start('Cancel');
        Id := Page::"LT R3 List Unset";
        Act := Page.RunModal(Id);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'handler typed U;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PU')]
    procedure Unset_Run_Local_PageHandler_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Id: Integer;
    begin
        Initialize();
        Log.Start('Nothing');
        Id := Page::"LT R3 List Unset";
        Page.Run(Id);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler pagehandler U;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunModalRec_Local_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Id: Integer;
        Row: Record "LT R3 Row";
    begin
        Initialize();
        Log.Start('OK');
        Id := Page::"LT R3 List Unset";
        asserterror Act := Page.RunModal(Id, Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunRec_Local_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        Id: Integer;
        Row: Record "LT R3 Row";
    begin
        Initialize();
        Log.Start('OK');
        Id := Page::"LT R3 List Unset";
        asserterror Page.Run(Id, Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MU')]
    procedure Unset_RunModal_Global_TestPageOK_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        GId := Page::"LT R3 List Unset";
        Act := Page.RunModal(GId);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler testpage U;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MU')]
    procedure Unset_RunModal_Global_TestPageCancel_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Cancel');
        GId := Page::"LT R3 List Unset";
        Act := Page.RunModal(GId);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler testpage U;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MU')]
    procedure Unset_RunModal_Global_TestPageNothing_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Nothing');
        GId := Page::"LT R3 List Unset";
        Act := Page.RunModal(GId);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler testpage U;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TU')]
    procedure Unset_RunModal_Global_TypedOK_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        GId := Page::"LT R3 List Unset";
        Act := Page.RunModal(GId);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'handler typed U;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TU')]
    procedure Unset_RunModal_Global_TypedCancel_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Cancel');
        GId := Page::"LT R3 List Unset";
        Act := Page.RunModal(GId);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'handler typed U;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PU')]
    procedure Unset_Run_Global_PageHandler_NoRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Log.Start('Nothing');
        GId := Page::"LT R3 List Unset";
        Page.Run(GId);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler pagehandler U;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunModalRec_Global_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Row: Record "LT R3 Row";
    begin
        Initialize();
        Log.Start('OK');
        GId := Page::"LT R3 List Unset";
        asserterror Act := Page.RunModal(GId, Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunRec_Global_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT R3 Row";
    begin
        Initialize();
        Log.Start('OK');
        GId := Page::"LT R3 List Unset";
        asserterror Page.Run(GId, Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MU')]
    procedure Unset_RunModal_Func_TestPageOK_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        Act := Page.RunModal(IdOfU());
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler testpage U;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MU')]
    procedure Unset_RunModal_Func_TestPageCancel_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Cancel');
        Act := Page.RunModal(IdOfU());
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler testpage U;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MU')]
    procedure Unset_RunModal_Func_TestPageNothing_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Nothing');
        Act := Page.RunModal(IdOfU());
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler testpage U;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TU')]
    procedure Unset_RunModal_Func_TypedOK_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        Act := Page.RunModal(IdOfU());
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'handler typed U;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TU')]
    procedure Unset_RunModal_Func_TypedCancel_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Cancel');
        Act := Page.RunModal(IdOfU());
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'handler typed U;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PU')]
    procedure Unset_Run_Func_PageHandler_NoRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Log.Start('Nothing');
        Page.Run(IdOfU());
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler pagehandler U;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunModalRec_Func_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Row: Record "LT R3 Row";
    begin
        Initialize();
        Log.Start('OK');
        asserterror Act := Page.RunModal(IdOfU(), Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunRec_Func_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT R3 Row";
    begin
        Initialize();
        Log.Start('OK');
        asserterror Page.Run(IdOfU(), Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure False_RunModalRec_Const_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Row: Record "LT R3 Row";
    begin
        Initialize();
        Log.Start('OK');
        asserterror Act := Page.RunModal(Page::"LT R3 List False", Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure False_RunModal_Const_NoHandler_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        asserterror Act := Page.RunModal(Page::"LT R3 List False");
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'Unhandled UI: ModalPage 74494');
        Observer.Expect('error|code', 'MissingUIHandler');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MF')]
    procedure False_RunModal_Const_TestPageOK_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        Act := Page.RunModal(Page::"LT R3 List False");
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler testpage F;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MF')]
    procedure False_RunModal_Const_TestPageCancel_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Cancel');
        Act := Page.RunModal(Page::"LT R3 List False");
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler testpage F;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MF')]
    procedure False_RunModal_Const_TestPageNothing_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Nothing');
        Act := Page.RunModal(Page::"LT R3 List False");
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler testpage F;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TF')]
    procedure False_RunModal_Const_TypedOK_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        Act := Page.RunModal(Page::"LT R3 List False");
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'handler typed F;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TF')]
    procedure False_RunModal_Const_TypedCancel_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Cancel');
        Act := Page.RunModal(Page::"LT R3 List False");
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'handler typed F;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TF')]
    procedure False_RunModal_Const_TypedNothing_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Nothing');
        Act := Page.RunModal(Page::"LT R3 List False");
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'None');
        Observer.Expect('log', 'handler typed F;');
        Observer.Verify();
    end;

    [Test]
    procedure False_RunRec_Const_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT R3 Row";
    begin
        Initialize();
        Log.Start('OK');
        asserterror Page.Run(Page::"LT R3 List False", Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PF')]
    procedure False_Run_Const_PageHandler_NoRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Log.Start('Nothing');
        Page.Run(Page::"LT R3 List False");
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler pagehandler F;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MF')]
    procedure False_RunModal_Literal_TestPageOK_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        Act := Page.RunModal(74494);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler testpage F;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MF')]
    procedure False_RunModal_Literal_TestPageCancel_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Cancel');
        Act := Page.RunModal(74494);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler testpage F;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MF')]
    procedure False_RunModal_Literal_TestPageNothing_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Nothing');
        Act := Page.RunModal(74494);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler testpage F;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TF')]
    procedure False_RunModal_Literal_TypedOK_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        Act := Page.RunModal(74494);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'handler typed F;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TF')]
    procedure False_RunModal_Literal_TypedCancel_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Cancel');
        Act := Page.RunModal(74494);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'handler typed F;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PF')]
    procedure False_Run_Literal_PageHandler_NoRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Log.Start('Nothing');
        Page.Run(74494);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler pagehandler F;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure False_RunModalRec_Literal_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Row: Record "LT R3 Row";
    begin
        Initialize();
        Log.Start('OK');
        asserterror Act := Page.RunModal(74494, Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure False_RunRec_Literal_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT R3 Row";
    begin
        Initialize();
        Log.Start('OK');
        asserterror Page.Run(74494, Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MF')]
    procedure False_RunModal_Local_TestPageOK_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Id: Integer;
    begin
        Initialize();
        Log.Start('OK');
        Id := Page::"LT R3 List False";
        Act := Page.RunModal(Id);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler testpage F;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MF')]
    procedure False_RunModal_Local_TestPageCancel_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Id: Integer;
    begin
        Initialize();
        Log.Start('Cancel');
        Id := Page::"LT R3 List False";
        Act := Page.RunModal(Id);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler testpage F;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MF')]
    procedure False_RunModal_Local_TestPageNothing_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Id: Integer;
    begin
        Initialize();
        Log.Start('Nothing');
        Id := Page::"LT R3 List False";
        Act := Page.RunModal(Id);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler testpage F;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TF')]
    procedure False_RunModal_Local_TypedOK_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Id: Integer;
    begin
        Initialize();
        Log.Start('OK');
        Id := Page::"LT R3 List False";
        Act := Page.RunModal(Id);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'handler typed F;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TF')]
    procedure False_RunModal_Local_TypedCancel_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Id: Integer;
    begin
        Initialize();
        Log.Start('Cancel');
        Id := Page::"LT R3 List False";
        Act := Page.RunModal(Id);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'handler typed F;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PF')]
    procedure False_Run_Local_PageHandler_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Id: Integer;
    begin
        Initialize();
        Log.Start('Nothing');
        Id := Page::"LT R3 List False";
        Page.Run(Id);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler pagehandler F;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure False_RunModalRec_Local_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Id: Integer;
        Row: Record "LT R3 Row";
    begin
        Initialize();
        Log.Start('OK');
        Id := Page::"LT R3 List False";
        asserterror Act := Page.RunModal(Id, Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure False_RunRec_Local_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        Id: Integer;
        Row: Record "LT R3 Row";
    begin
        Initialize();
        Log.Start('OK');
        Id := Page::"LT R3 List False";
        asserterror Page.Run(Id, Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MF')]
    procedure False_RunModal_Global_TestPageOK_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        GId := Page::"LT R3 List False";
        Act := Page.RunModal(GId);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler testpage F;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MF')]
    procedure False_RunModal_Global_TestPageCancel_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Cancel');
        GId := Page::"LT R3 List False";
        Act := Page.RunModal(GId);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler testpage F;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MF')]
    procedure False_RunModal_Global_TestPageNothing_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Nothing');
        GId := Page::"LT R3 List False";
        Act := Page.RunModal(GId);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler testpage F;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TF')]
    procedure False_RunModal_Global_TypedOK_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        GId := Page::"LT R3 List False";
        Act := Page.RunModal(GId);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'handler typed F;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TF')]
    procedure False_RunModal_Global_TypedCancel_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Cancel');
        GId := Page::"LT R3 List False";
        Act := Page.RunModal(GId);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'handler typed F;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PF')]
    procedure False_Run_Global_PageHandler_NoRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Log.Start('Nothing');
        GId := Page::"LT R3 List False";
        Page.Run(GId);
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler pagehandler F;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure False_RunModalRec_Global_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Row: Record "LT R3 Row";
    begin
        Initialize();
        Log.Start('OK');
        GId := Page::"LT R3 List False";
        asserterror Act := Page.RunModal(GId, Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure False_RunRec_Global_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT R3 Row";
    begin
        Initialize();
        Log.Start('OK');
        GId := Page::"LT R3 List False";
        asserterror Page.Run(GId, Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MF')]
    procedure False_RunModal_Func_TestPageOK_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        Act := Page.RunModal(IdOfF());
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler testpage F;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MF')]
    procedure False_RunModal_Func_TestPageCancel_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Cancel');
        Act := Page.RunModal(IdOfF());
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler testpage F;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MF')]
    procedure False_RunModal_Func_TestPageNothing_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Nothing');
        Act := Page.RunModal(IdOfF());
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler testpage F;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TF')]
    procedure False_RunModal_Func_TypedOK_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        Act := Page.RunModal(IdOfF());
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'handler typed F;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TF')]
    procedure False_RunModal_Func_TypedCancel_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Cancel');
        Act := Page.RunModal(IdOfF());
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'handler typed F;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PF')]
    procedure False_Run_Func_PageHandler_NoRec()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        Log.Start('Nothing');
        Page.Run(IdOfF());
        Observer.Observe('log', Log.Dump());
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler pagehandler F;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure False_RunModalRec_Func_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Row: Record "LT R3 Row";
    begin
        Initialize();
        Log.Start('OK');
        asserterror Act := Page.RunModal(IdOfF(), Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure False_RunRec_Func_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT R3 Row";
    begin
        Initialize();
        Log.Start('OK');
        asserterror Page.Run(IdOfF(), Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Src_RunModalRec_Const_SameTable_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Row: Record "LT R3 Row";
    begin
        Initialize();
        Log.Start('OK');
        Row.Id := 7; Row.Insert();
        asserterror Act := Page.RunModal(Page::"LT R3 Src List", Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'Unhandled UI: ModalPage 74495');
        Observer.Expect('error|code', 'MissingUIHandler');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MS')]
    procedure Src_RunModalRec_Const_SameTable_TestPageOK()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Row: Record "LT R3 Row";
    begin
        Initialize();
        Log.Start('OK');
        Row.Id := 7; Row.Insert();
        Act := Page.RunModal(Page::"LT R3 Src List", Row);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'S.page.OnOpenPage;S.OnOpenPageEvent;S.page.OnAfterGetCurrRecord;S.OnAfterGetCurrRecordEvent;handler testpage S;S.page.OnQueryClosePage;S.OnQueryClosePageEvent;S.page.OnClosePage;S.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MS')]
    procedure Src_RunModalRec_Const_SameTable_TestPageCancel()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Row: Record "LT R3 Row";
    begin
        Initialize();
        Log.Start('Cancel');
        Row.Id := 7; Row.Insert();
        Act := Page.RunModal(Page::"LT R3 Src List", Row);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'S.page.OnOpenPage;S.OnOpenPageEvent;S.page.OnAfterGetCurrRecord;S.OnAfterGetCurrRecordEvent;handler testpage S;S.page.OnAfterGetCurrRecord;S.OnAfterGetCurrRecordEvent;S.page.OnQueryClosePage;S.OnQueryClosePageEvent;S.page.OnClosePage;S.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TS')]
    procedure Src_RunModalRec_Const_SameTable_TypedOK()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Row: Record "LT R3 Row";
    begin
        Initialize();
        Log.Start('OK');
        Row.Id := 7; Row.Insert();
        Act := Page.RunModal(Page::"LT R3 Src List", Row);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'handler typed S;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TS')]
    procedure Src_RunModalRec_Const_SameTable_TypedCancel()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Row: Record "LT R3 Row";
    begin
        Initialize();
        Log.Start('Cancel');
        Row.Id := 7; Row.Insert();
        Act := Page.RunModal(Page::"LT R3 Src List", Row);
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'handler typed S;');
        Observer.Verify();
    end;

    [Test]
    procedure Src_RunModalRec_Const_OtherTable_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Row: Record "LT R3 Row";
        Other: Record "LT R3 Other";
    begin
        Initialize();
        Log.Start('OK');
        Row.Id := 7; Row.Insert();
        asserterror Act := Page.RunModal(Page::"LT R3 Src List", Other);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MS')]
    procedure Src_RunModal_Const_TestPageCancel_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Row: Record "LT R3 Row";
    begin
        Initialize();
        Log.Start('Cancel');
        Row.Id := 7; Row.Insert();
        Act := Page.RunModal(Page::"LT R3 Src List");
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'S.page.OnOpenPage;S.OnOpenPageEvent;S.page.OnAfterGetCurrRecord;S.OnAfterGetCurrRecordEvent;handler testpage S;S.page.OnAfterGetCurrRecord;S.OnAfterGetCurrRecordEvent;S.page.OnQueryClosePage;S.OnQueryClosePageEvent;S.page.OnClosePage;S.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TS')]
    procedure Src_RunModal_Const_TypedOK_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Row: Record "LT R3 Row";
    begin
        Initialize();
        Log.Start('OK');
        Row.Id := 7; Row.Insert();
        Act := Page.RunModal(Page::"LT R3 Src List");
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'handler typed S;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TS')]
    procedure Src_RunModal_Const_TypedCancel_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Row: Record "LT R3 Row";
    begin
        Initialize();
        Log.Start('Cancel');
        Row.Id := 7; Row.Insert();
        Act := Page.RunModal(Page::"LT R3 Src List");
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'handler typed S;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TS')]
    procedure Src_RunModal_Const_TypedNothing_NoRec()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
        Row: Record "LT R3 Row";
    begin
        Initialize();
        Log.Start('Nothing');
        Row.Id := 7; Row.Insert();
        Act := Page.RunModal(Page::"LT R3 Src List");
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'None');
        Observer.Expect('log', 'handler typed S;');
        Observer.Verify();
    end;
}
