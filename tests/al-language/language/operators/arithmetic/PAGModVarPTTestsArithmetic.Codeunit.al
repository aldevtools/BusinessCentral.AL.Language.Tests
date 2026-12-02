// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-extension-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); from XApp A (tests/al-language-xapp-a/ModVarPTXaObjects.al): table "XA ModVarPT Row",
//   enum "XA ModVarPT Period", codeunit "XA ModVarPT Log" and page "XA ModVarPT ListPlus"
// local object: the pages' controls and the page extensions' modify() triggers are under test (pages 77651-77667 and 77670,
//   page extensions 77650-77668 and 77671).
// Area: OnBeforeValidate and OnAfterValidate in a pageextension modify() of a control bound to a page VARIABLE, by page type and
//   by the route that opened the page (al-runner issue 9956: page 99000887 "Work Center Load" of Base Application is a ListPlus
//   page with a source table and the control `field(PeriodType; PeriodType)` over a protected page variable of an enum type with
//   its own OnValidate, which refreshes a part; another app's modify(PeriodType) adds an OnAfterValidate; that app's tests run
//   the page with Page.RunModal(Page::"Work Center Load", WorkCenter) after SetRecFilter and set the control from a
//   ModalPageHandler).
//   Cells:
//   - ListPlus page of this app (Work Center Load's shape: a part the control's OnValidate calls, an OnAfterGetRecord trigger),
//     two extensions of this app (Low: OnBeforeValidate and OnAfterValidate; High: OnAfterValidate alone on the enum control,
//     both on the Text control): OpenEdit (two values; the Text control without an OnValidate of its own), OpenView, OpenNew,
//     OpenEdit on an empty table, Page.Run(Id, Rec) behind TestPage.Trap, Page.Run(Id, Rec) under a PageHandler,
//     Page.RunModal(Id, Rec) and Page.RunModal(Id) under a ModalPageHandler.
//   - XApp A's ListPlus page, extended by this app: OpenEdit, and Page.RunModal(Id, Rec) after SetRecFilter under a
//     ModalPageHandler (the reported apps and route).
//   - List, Document, Worksheet, NavigatePage, ConfirmationDialog and StandardDialog pages with a source table: OpenEdit.
//   - A Card run by Page.Run(Id, Rec) under a PageHandler and by Page.RunModal(Id, Rec) under a ModalPageHandler.
//   - A ListPlus page with one control of each further type (Boolean, Integer, Decimal, Date, Code, Option, and an Enum in a
//     page variable that is not protected), each with an OnValidate of its own, one extension, OpenEdit (page 77670, last).
//   Every cell gives the same answer: the extensions' OnBeforeValidate in extension order, the control's own OnValidate (and
//   what it calls), the extensions' OnAfterValidate in extension order; every trigger reads the new value; OnAfterGetRecord
//   does not run again; the control shows the new value; OpenView lets the variable control be set.
// Already pinned elsewhere: a Card with a temporary source table opened with OpenEdit (pages/extensions/W2ExtModify.al,
//   Validate_VariableControl) and a StandardDialog without a source table (pages/extensions/ModifyVariableControlOnDialog.al).
// Skipped: a part as the page that holds the control (CardPart, ListPart), RoleCenter, HeadlinePart, API and PromptDialog
//   pages (no TestPage control to set or not the reported shape); other control types (Time, DateTime, BigInteger, Guid,
//   Duration, a record or array element); an error in a trigger; SaveValues (Work Center Load sets it; it keeps a value
//   between opens and is not this area). The values a Boolean, Decimal or Date control shows are not read: the test client
//   formats them in the session's language (a local container answered Ja for Yes).
// BC versions: 27-29
codeunit 56414 "PAG ModVarPT Tests Arithmetic"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "XA ModVarPT Log";

    local procedure Initialize()
    var
        Row: Record "XA ModVarPT Row";
    begin
        Row.DeleteAll();
        Log.Take();
    end;

    local procedure InsertRow(var Row: Record "XA ModVarPT Row")
    begin
        Row.Init();
        Row."No." := 'ROW';
        Row.Insert();
        Row.SetRecFilter();
    end;

    [Test]
    procedure ModifyVariableControl_ListPlus_OpenEditNoRow_BeforePageAfter()
    var
        LP: TestPage "PAG ModVarPT ListPlus";
    begin
        Initialize();
        LP.OpenEdit();
        Observer.Observe('open', Log.Take());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('set month', 'low.before.ViewBy(Month);page.ViewBy(Month);part.Show(Month);low.after.ViewBy(Month);high.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_ListPlus_TrapRunWithRecord_BeforePageAfter()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPT ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        LP.Trap();
        Page.Run(Page::"PAG ModVarPT ListPlus", Row);
        Observer.Observe('open', Log.Take());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'page.OnAfterGetRecord(Day);');
        Observer.Expect('set month', 'low.before.ViewBy(Month);page.ViewBy(Month);part.Show(Month);low.after.ViewBy(Month);high.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListPlusPageHandler')]
    procedure ModifyVariableControl_ListPlus_PageHandlerRunWithRecord_BeforePageAfter()
    var
        Row: Record "XA ModVarPT Row";
    begin
        Initialize();
        InsertRow(Row);
        Page.Run(Page::"PAG ModVarPT ListPlus", Row);
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'page.OnAfterGetRecord(Day);');
        Observer.Expect('set month', 'low.before.ViewBy(Month);page.ViewBy(Month);part.Show(Month);low.after.ViewBy(Month);high.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The reported route: Page.RunModal with the record after SetRecFilter, as a statement, set from a ModalPageHandler.
    [Test]
    [HandlerFunctions('ListPlusModalHandler')]
    procedure ModifyVariableControl_ListPlus_ModalHandlerRunModalWithRecord_BeforePageAfter()
    var
        Row: Record "XA ModVarPT Row";
    begin
        Initialize();
        InsertRow(Row);
        Page.RunModal(Page::"PAG ModVarPT ListPlus", Row);
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'page.OnAfterGetRecord(Day);');
        Observer.Expect('set month', 'low.before.ViewBy(Month);page.ViewBy(Month);part.Show(Month);low.after.ViewBy(Month);high.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListPlusModalHandler')]
    procedure ModifyVariableControl_ListPlus_ModalHandlerRunModalWithoutRecord_BeforePageAfter()
    var
        Row: Record "XA ModVarPT Row";
    begin
        Initialize();
        InsertRow(Row);
        Page.RunModal(Page::"PAG ModVarPT ListPlus");
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'page.OnAfterGetRecord(Day);');
        Observer.Expect('set month', 'low.before.ViewBy(Month);page.ViewBy(Month);part.Show(Month);low.after.ViewBy(Month);high.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XAppListPlusModalHandler')]
    procedure ModifyVariableControl_XAppListPlus_ModalHandlerRunModalWithRecord_PageThenExtension()
    var
        Row: Record "XA ModVarPT Row";
    begin
        Initialize();
        InsertRow(Row);
        Page.RunModal(Page::"XA ModVarPT ListPlus", Row);
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('set month', 'xa.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [PageHandler]
    procedure ListPlusPageHandler(var LP: TestPage "PAG ModVarPT ListPlus")
    begin
        Observer.Observe('open', Log.Take());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
    end;

    [ModalPageHandler]
    procedure ListPlusModalHandler(var LP: TestPage "PAG ModVarPT ListPlus")
    begin
        Observer.Observe('open', Log.Take());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
    end;

    [ModalPageHandler]
    procedure XAppListPlusModalHandler(var XP: TestPage "XA ModVarPT ListPlus")
    begin
        Observer.Observe('open', Log.Take());
        XP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', XP.ViewBy.Value());
    end;
}
