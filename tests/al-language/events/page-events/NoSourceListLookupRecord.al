// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: written against a BC service tier (al-runner pull request 10434); every literal asserted below is what that tier produced.
// local object: the test codeunit only; its two pages, its log and its subscribers are in this file.
// Facts: Page.RunModal(Id) and Page.RunModal(Id, Rec) of a List page WITHOUT a SourceTable, with Editable unset and with
//   Editable = false, the return value used and discarded, a handler that answers OK and one that answers Cancel, the Rec a record of an
//   unrelated table with no row and with one row; and Page.Run(Id, Rec).
// Result (BC 27.5, 28.5 and 29.0, the same on each):
//   - Page.RunModal(Id) opens the page exactly as NoSourcePageEvents.al pins for a List with Editable unset, also with Editable = false:
//     OK reads LookupOK and the log is the open events, the handler, then the close events; Cancel reads LookupCancel and the log has an
//     OnAfterGetCurrRecord and its event once more after the handler.
//   - A record of another table than the page's, handed to Page.RunModal(Id, Rec) (used, as a statement, in an if) or to Page.Run(Id, Rec) of a
//     page without a SourceTable, fails before anything opens with 'The table IDs do not match.' (code TableIdMismatch): no trigger,
//     no event and no handler runs. The record having a row or not changes nothing; neither does Editable.
// BC versions: 27 to 29 (CI matrix)

codeunit 97824 "LT SLR Log"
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

table 97825 "LT SLR Row"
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

page 97826 "LT SLR List Unset"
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
        Log: Codeunit "LT SLR Log";
}

page 97827 "LT SLR List False"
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
        Log: Codeunit "LT SLR Log";
}

codeunit 97828 "LT SLR Subscribers"
{
    var
        Log: Codeunit "LT SLR Log";

    [EventSubscriber(ObjectType::Page, Page::"LT SLR List Unset", 'OnOpenPageEvent', '', false, false)]
    local procedure UnsetOpen()
    begin
        Log.Add('U.OnOpenPageEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT SLR List Unset", 'OnClosePageEvent', '', false, false)]
    local procedure UnsetClose()
    begin
        Log.Add('U.OnClosePageEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT SLR List Unset", 'OnQueryClosePageEvent', '', false, false)]
    local procedure UnsetQueryClose()
    begin
        Log.Add('U.OnQueryClosePageEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT SLR List Unset", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure UnsetAfterGetCurr()
    begin
        Log.Add('U.OnAfterGetCurrRecordEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT SLR List False", 'OnOpenPageEvent', '', false, false)]
    local procedure FalseOpen()
    begin
        Log.Add('F.OnOpenPageEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT SLR List False", 'OnClosePageEvent', '', false, false)]
    local procedure FalseClose()
    begin
        Log.Add('F.OnClosePageEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT SLR List False", 'OnQueryClosePageEvent', '', false, false)]
    local procedure FalseQueryClose()
    begin
        Log.Add('F.OnQueryClosePageEvent');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT SLR List False", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure FalseAfterGetCurr()
    begin
        Log.Add('F.OnAfterGetCurrRecordEvent');
    end;
}

codeunit 97829 "LT SLR Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "LT SLR Log";

    [ModalPageHandler]
    procedure HandleUnset(var P: TestPage "LT SLR List Unset")
    begin
        Log.Add('handler U');
        if Log.Mode() = 'OK' then
            P.OK().Invoke();
        if Log.Mode() = 'Cancel' then
            P.Cancel().Invoke();
    end;

    [ModalPageHandler]
    procedure HandleFalse(var P: TestPage "LT SLR List False")
    begin
        Log.Add('handler F');
        if Log.Mode() = 'OK' then
            P.OK().Invoke();
        if Log.Mode() = 'Cancel' then
            P.Cancel().Invoke();
    end;

    local procedure Initialize()
    var
        Row: Record "LT SLR Row";
    begin
        Row.DeleteAll();
    end;

    [Test]
    [HandlerFunctions('HandleUnset')]
    procedure Unset_RunModalId_OK_ActionAndEventLog()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        Act := Page.RunModal(Page::"LT SLR List Unset");
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler U;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleUnset')]
    procedure Unset_RunModalId_Cancel_ActionAndEventLog()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Cancel');
        Act := Page.RunModal(Page::"LT SLR List Unset");
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'U.page.OnOpenPage;U.OnOpenPageEvent;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;handler U;U.page.OnAfterGetCurrRecord;U.OnAfterGetCurrRecordEvent;U.page.OnQueryClosePage;U.OnQueryClosePageEvent;U.page.OnClosePage;U.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleFalse')]
    procedure False_RunModalId_OK_ActionAndEventLog()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        Act := Page.RunModal(Page::"LT SLR List False");
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupOK');
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler F;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleFalse')]
    procedure False_RunModalId_Cancel_ActionAndEventLog()
    var
        Observer: Codeunit "Probe Observer";
        Act: Action;
    begin
        Initialize();
        Log.Start('Cancel');
        Act := Page.RunModal(Page::"LT SLR List False");
        Observer.Observe('action', Format(Act));
        Observer.Observe('log', Log.Dump());
        Observer.Expect('action', 'LookupCancel');
        Observer.Expect('log', 'F.page.OnOpenPage;F.OnOpenPageEvent;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;handler F;F.page.OnAfterGetCurrRecord;F.OnAfterGetCurrRecordEvent;F.page.OnQueryClosePage;F.OnQueryClosePageEvent;F.page.OnClosePage;F.OnClosePageEvent;');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunModalIdRec_ResultUsed_NoRow_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLR Row";
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        asserterror Act := Page.RunModal(Page::"LT SLR List Unset", Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunModalIdRec_ResultUsed_WithRow_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLR Row";
        Act: Action;
    begin
        Initialize();
        Row.Id := 7;
        Row.Insert();
        Log.Start('OK');
        asserterror Act := Page.RunModal(Page::"LT SLR List Unset", Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunModalIdRec_Statement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLR Row";
    begin
        Initialize();
        Log.Start('OK');
        asserterror Page.RunModal(Page::"LT SLR List Unset", Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunModalIdRec_InIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLR Row";
    begin
        Initialize();
        Log.Start('OK');
        asserterror if Page.RunModal(Page::"LT SLR List Unset", Row) = Action::LookupOK then;
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunIdRec_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLR Row";
    begin
        Initialize();
        Log.Start('OK');
        asserterror Page.Run(Page::"LT SLR List Unset", Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure False_RunModalIdRec_ResultUsed_NoRow_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLR Row";
        Act: Action;
    begin
        Initialize();
        Log.Start('OK');
        asserterror Act := Page.RunModal(Page::"LT SLR List False", Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure False_RunModalIdRec_ResultUsed_WithRow_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLR Row";
        Act: Action;
    begin
        Initialize();
        Row.Id := 7;
        Row.Insert();
        Log.Start('OK');
        asserterror Act := Page.RunModal(Page::"LT SLR List False", Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure False_RunModalIdRec_Statement_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLR Row";
    begin
        Initialize();
        Log.Start('OK');
        asserterror Page.RunModal(Page::"LT SLR List False", Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure False_RunModalIdRec_InIf_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLR Row";
    begin
        Initialize();
        Log.Start('OK');
        asserterror if Page.RunModal(Page::"LT SLR List False", Row) = Action::LookupOK then;
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure False_RunIdRec_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLR Row";
    begin
        Initialize();
        Log.Start('OK');
        asserterror Page.Run(Page::"LT SLR List False", Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunModalIdRec_Statement_WithRow_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLR Row";
    begin
        Initialize();
        Row.Id := 7;
        Row.Insert();
        Log.Start('OK');
        asserterror Page.RunModal(Page::"LT SLR List Unset", Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunModalIdRec_InIf_WithRow_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLR Row";
    begin
        Initialize();
        Row.Id := 7;
        Row.Insert();
        Log.Start('OK');
        asserterror if Page.RunModal(Page::"LT SLR List Unset", Row) = Action::LookupOK then;
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure Unset_RunIdRec_WithRow_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLR Row";
    begin
        Initialize();
        Row.Id := 7;
        Row.Insert();
        Log.Start('OK');
        asserterror Page.Run(Page::"LT SLR List Unset", Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure False_RunModalIdRec_Statement_WithRow_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLR Row";
    begin
        Initialize();
        Row.Id := 7;
        Row.Insert();
        Log.Start('OK');
        asserterror Page.RunModal(Page::"LT SLR List False", Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure False_RunModalIdRec_InIf_WithRow_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLR Row";
    begin
        Initialize();
        Row.Id := 7;
        Row.Insert();
        Log.Start('OK');
        asserterror if Page.RunModal(Page::"LT SLR List False", Row) = Action::LookupOK then;
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;

    [Test]
    procedure False_RunIdRec_WithRow_TableIdMismatch()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT SLR Row";
    begin
        Initialize();
        Row.Id := 7;
        Row.Insert();
        Log.Start('OK');
        asserterror Page.Run(Page::"LT SLR List False", Row);
        Observer.ObserveError('error');
        Observer.Observe('log', Log.Dump());
        Observer.Expect('error|text', 'The table IDs do not match.');
        Observer.Expect('error|code', 'TableIdMismatch');
        Observer.Expect('log', '');
        Observer.Verify();
    end;
}
