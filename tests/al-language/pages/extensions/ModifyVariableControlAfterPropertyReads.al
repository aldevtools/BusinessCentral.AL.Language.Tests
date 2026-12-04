// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (69160); from XApp A (tests/al-language-xapp-a/ModVarPTXaObjects.al): table "XA ModVarPT Row",
//   enum "XA ModVarPT Period", codeunit "XA ModVarPT Log" and page "XA ModVarPT ListPlus"; from
//   pages/extensions/ModifyVariableControlPageTypes.al: the pages 77651, 77655, 77657, 77659, 77661, 77663, 77665, 77667 and
//   77670 and their page extensions.
// local object: the test codeunit only; its handlers read the controls of the pages under test before they set one.
// Area: OnBeforeValidate and OnAfterValidate in a pageextension modify() of a control bound to a page VARIABLE, set after the
//   test read Editable() or Visible() of a control bound to a page variable (al-runner issue 10254: the tests of an app that
//   extends page 99000887 "Work Center Load" with modify(PeriodType) read a control's Editable() or Visible() before they set
//   PeriodType). ModifyVariableControlPageTypes.al measures the same SetValue after Value() reads only.
//   Cells (each reads Editable() and Visible() of a control bound to a page variable, then sets a control bound to a page variable):
//   - ListPlus page 77651 (two extensions of this app), OpenEdit: Editable() of the other control, Visible() of the other control,
//     Editable() of the control set, Visible() of the control set (one cell each); both reads between two SetValues; the Text
//     control without an OnValidate of its own set after Editable() and Visible() of the Enum control.
//   - The same page on every other route ModifyVariableControlPageTypes.al measures: OpenView, OpenNew, OpenEdit on an empty
//     table, Page.Run(Id, Rec) behind TestPage.Trap, Page.Run(Id, Rec) under a PageHandler, Page.RunModal(Id, Rec) and
//     Page.RunModal(Id) under a ModalPageHandler.
//   - XApp A's ListPlus page, extended by this app: OpenEdit, and Page.RunModal(Id, Rec) under a ModalPageHandler.
//   - List, Document, Worksheet, NavigatePage, ConfirmationDialog and StandardDialog pages with a source table: OpenEdit.
//   - A Card run by Page.Run(Id, Rec) under a PageHandler and by Page.RunModal(Id, Rec) under a ModalPageHandler.
//   - The control types page 77670, OpenEdit: Editable() and Visible() of each control before it is set.
// Skipped: Enabled(), HideValue(), ShowMandatory(), Caption() and the page's own Editable(); a read of a control bound to a field
//   of Rec, of a part's control or of an action; the reads run no trigger in any cell, the values read are asserted.
// BC versions: 27-29
codeunit 77672 "PAG ModVarPT Reads Tests"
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

    // The Boolean a TestField method answered, independent of the session's language.
    local procedure Bool(Value: Boolean): Text
    begin
        if Value then
            exit('true');
        exit('false');
    end;

    // ---- The ListPlus page of this app, OpenEdit: one read before the SetValue ----

    [Test]
    procedure ReadsThenSet_ListPlus_OpenEdit_EditableOfOtherControl()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPT ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        LP.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('note editable', Bool(LP.Note.Editable()));
        Observer.Observe('after read', Log.Take());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'page.OnAfterGetRecord(Day);');
        Observer.Expect('note editable', 'true');
        Observer.Expect('after read', '');
        Observer.Expect('set month', 'low.before.ViewBy(Month);page.ViewBy(Month);part.Show(Month);low.after.ViewBy(Month);high.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ReadsThenSet_ListPlus_OpenEdit_VisibleOfOtherControl()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPT ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        LP.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('note visible', Bool(LP.Note.Visible()));
        Observer.Observe('after read', Log.Take());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'page.OnAfterGetRecord(Day);');
        Observer.Expect('note visible', 'true');
        Observer.Expect('after read', '');
        Observer.Expect('set month', 'low.before.ViewBy(Month);page.ViewBy(Month);part.Show(Month);low.after.ViewBy(Month);high.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ReadsThenSet_ListPlus_OpenEdit_EditableOfSameControl()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPT ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        LP.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('viewby editable', Bool(LP.ViewBy.Editable()));
        Observer.Observe('after read', Log.Take());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'page.OnAfterGetRecord(Day);');
        Observer.Expect('viewby editable', 'true');
        Observer.Expect('after read', '');
        Observer.Expect('set month', 'low.before.ViewBy(Month);page.ViewBy(Month);part.Show(Month);low.after.ViewBy(Month);high.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ReadsThenSet_ListPlus_OpenEdit_VisibleOfSameControl()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPT ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        LP.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('viewby visible', Bool(LP.ViewBy.Visible()));
        Observer.Observe('after read', Log.Take());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'page.OnAfterGetRecord(Day);');
        Observer.Expect('viewby visible', 'true');
        Observer.Expect('after read', '');
        Observer.Expect('set month', 'low.before.ViewBy(Month);page.ViewBy(Month);part.Show(Month);low.after.ViewBy(Month);high.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Both reads between two SetValues of the Enum control.
    [Test]
    procedure ReadsThenSet_ListPlus_OpenEdit_ReadsBetweenTwoSets()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPT ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        LP.OpenEdit();
        Observer.Observe('open', Log.Take());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('note editable', Bool(LP.Note.Editable()));
        Observer.Observe('note visible', Bool(LP.Note.Visible()));
        Observer.Observe('after reads', Log.Take());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Week);
        Observer.Observe('set week', Log.Take());
        Observer.Observe('value week', LP.ViewBy.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'page.OnAfterGetRecord(Day);');
        Observer.Expect('set month', 'low.before.ViewBy(Month);page.ViewBy(Month);part.Show(Month);low.after.ViewBy(Month);high.after.ViewBy(Month);');
        Observer.Expect('note editable', 'true');
        Observer.Expect('note visible', 'true');
        Observer.Expect('after reads', '');
        Observer.Expect('set week', 'low.before.ViewBy(Week);page.ViewBy(Week);part.Show(Week);low.after.ViewBy(Week);high.after.ViewBy(Week);');
        Observer.Expect('value week', 'Week');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The Text control, which has no OnValidate of its own, set after Editable() and Visible() of the Enum control.
    [Test]
    procedure ReadsThenSet_ListPlus_OpenEdit_TextControlWithoutOwnTrigger()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPT ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        LP.OpenEdit();
        Log.Take();
        Observer.Observe('viewby editable', Bool(LP.ViewBy.Editable()));
        Observer.Observe('viewby visible', Bool(LP.ViewBy.Visible()));
        LP.Note.SetValue('first');
        Observer.Observe('set first', Log.Take());
        Observer.Observe('value first', LP.Note.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('viewby editable', 'true');
        Observer.Expect('viewby visible', 'true');
        Observer.Expect('set first', 'low.before.Note(first);high.before.Note(first);low.after.Note(first);high.after.Note(first);');
        Observer.Expect('value first', 'first');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // ---- The same ListPlus page on the other routes: Editable() and Visible() of the other control, then the SetValue ----

    [Test]
    procedure ReadsThenSet_ListPlus_OpenView()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPT ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        LP.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('note editable', Bool(LP.Note.Editable()));
        Observer.Observe('note visible', Bool(LP.Note.Visible()));
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'page.OnAfterGetRecord(Day);');
        Observer.Expect('note editable', 'false');
        Observer.Expect('note visible', 'true');
        Observer.Expect('set month', 'low.before.ViewBy(Month);page.ViewBy(Month);part.Show(Month);low.after.ViewBy(Month);high.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ReadsThenSet_ListPlus_OpenNew()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPT ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        LP.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('note editable', Bool(LP.Note.Editable()));
        Observer.Observe('note visible', Bool(LP.Note.Visible()));
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Row.Reset();
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('open', '');
        Observer.Expect('note editable', 'true');
        Observer.Expect('note visible', 'true');
        Observer.Expect('set month', 'low.before.ViewBy(Month);page.ViewBy(Month);part.Show(Month);low.after.ViewBy(Month);high.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Expect('rows', '1');
        Observer.Verify();
    end;

    [Test]
    procedure ReadsThenSet_ListPlus_OpenEditNoRow()
    var
        LP: TestPage "PAG ModVarPT ListPlus";
    begin
        Initialize();
        LP.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('note editable', Bool(LP.Note.Editable()));
        Observer.Observe('note visible', Bool(LP.Note.Visible()));
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('note editable', 'true');
        Observer.Expect('note visible', 'true');
        Observer.Expect('set month', 'low.before.ViewBy(Month);page.ViewBy(Month);part.Show(Month);low.after.ViewBy(Month);high.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ReadsThenSet_ListPlus_TrapRunWithRecord()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPT ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        LP.Trap();
        Page.Run(Page::"PAG ModVarPT ListPlus", Row);
        Observer.Observe('open', Log.Take());
        Observer.Observe('note editable', Bool(LP.Note.Editable()));
        Observer.Observe('note visible', Bool(LP.Note.Visible()));
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'page.OnAfterGetRecord(Day);');
        Observer.Expect('note editable', 'true');
        Observer.Expect('note visible', 'true');
        Observer.Expect('set month', 'low.before.ViewBy(Month);page.ViewBy(Month);part.Show(Month);low.after.ViewBy(Month);high.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListPlusPageHandler')]
    procedure ReadsThenSet_ListPlus_PageHandlerRunWithRecord()
    var
        Row: Record "XA ModVarPT Row";
    begin
        Initialize();
        InsertRow(Row);
        Page.Run(Page::"PAG ModVarPT ListPlus", Row);
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'page.OnAfterGetRecord(Day);');
        Observer.Expect('note editable', 'true');
        Observer.Expect('note visible', 'true');
        Observer.Expect('set month', 'low.before.ViewBy(Month);page.ViewBy(Month);part.Show(Month);low.after.ViewBy(Month);high.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Work Center Load's reported route: Page.RunModal with the record after SetRecFilter, as a statement.
    [Test]
    [HandlerFunctions('ListPlusModalHandler')]
    procedure ReadsThenSet_ListPlus_ModalHandlerRunModalWithRecord()
    var
        Row: Record "XA ModVarPT Row";
    begin
        Initialize();
        InsertRow(Row);
        Page.RunModal(Page::"PAG ModVarPT ListPlus", Row);
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'page.OnAfterGetRecord(Day);');
        Observer.Expect('note editable', 'true');
        Observer.Expect('note visible', 'true');
        Observer.Expect('set month', 'low.before.ViewBy(Month);page.ViewBy(Month);part.Show(Month);low.after.ViewBy(Month);high.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ListPlusModalHandler')]
    procedure ReadsThenSet_ListPlus_ModalHandlerRunModalWithoutRecord()
    var
        Row: Record "XA ModVarPT Row";
    begin
        Initialize();
        InsertRow(Row);
        Page.RunModal(Page::"PAG ModVarPT ListPlus");
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'page.OnAfterGetRecord(Day);');
        Observer.Expect('note editable', 'true');
        Observer.Expect('note visible', 'true');
        Observer.Expect('set month', 'low.before.ViewBy(Month);page.ViewBy(Month);part.Show(Month);low.after.ViewBy(Month);high.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // ---- The ListPlus page of XApp A, extended by this app ----

    [Test]
    procedure ReadsThenSet_XAppListPlus_OpenEdit()
    var
        Row: Record "XA ModVarPT Row";
        XP: TestPage "XA ModVarPT ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        XP.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('note editable', Bool(XP.Note.Editable()));
        Observer.Observe('note visible', Bool(XP.Note.Visible()));
        XP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', XP.ViewBy.Value());
        XP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('note editable', 'true');
        Observer.Expect('note visible', 'true');
        Observer.Expect('set month', 'xa.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('XAppListPlusModalHandler')]
    procedure ReadsThenSet_XAppListPlus_ModalHandlerRunModalWithRecord()
    var
        Row: Record "XA ModVarPT Row";
    begin
        Initialize();
        InsertRow(Row);
        Page.RunModal(Page::"XA ModVarPT ListPlus", Row);
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('note editable', 'true');
        Observer.Expect('note visible', 'true');
        Observer.Expect('set month', 'xa.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // ---- Other page types, opened with OpenEdit on a row: Editable() and Visible() of the control set ----

    [Test]
    procedure ReadsThenSet_List_OpenEdit()
    var
        Row: Record "XA ModVarPT Row";
        P: TestPage "PAG ModVarPT List";
    begin
        Initialize();
        InsertRow(Row);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('viewby editable', Bool(P.ViewBy.Editable()));
        Observer.Observe('viewby visible', Bool(P.ViewBy.Visible()));
        P.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', P.ViewBy.Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        ExpectOtherPageType();
    end;

    [Test]
    procedure ReadsThenSet_Document_OpenEdit()
    var
        Row: Record "XA ModVarPT Row";
        P: TestPage "PAG ModVarPT Document";
    begin
        Initialize();
        InsertRow(Row);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('viewby editable', Bool(P.ViewBy.Editable()));
        Observer.Observe('viewby visible', Bool(P.ViewBy.Visible()));
        P.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', P.ViewBy.Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        ExpectOtherPageType();
    end;

    [Test]
    procedure ReadsThenSet_Worksheet_OpenEdit()
    var
        Row: Record "XA ModVarPT Row";
        P: TestPage "PAG ModVarPT Worksheet";
    begin
        Initialize();
        InsertRow(Row);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('viewby editable', Bool(P.ViewBy.Editable()));
        Observer.Observe('viewby visible', Bool(P.ViewBy.Visible()));
        P.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', P.ViewBy.Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        ExpectOtherPageType();
    end;

    [Test]
    procedure ReadsThenSet_NavigatePage_OpenEdit()
    var
        Row: Record "XA ModVarPT Row";
        P: TestPage "PAG ModVarPT Navigate";
    begin
        Initialize();
        InsertRow(Row);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('viewby editable', Bool(P.ViewBy.Editable()));
        Observer.Observe('viewby visible', Bool(P.ViewBy.Visible()));
        P.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', P.ViewBy.Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        ExpectOtherPageType();
    end;

    [Test]
    procedure ReadsThenSet_ConfirmationDialog_OpenEdit()
    var
        Row: Record "XA ModVarPT Row";
        P: TestPage "PAG ModVarPT Confirm";
    begin
        Initialize();
        InsertRow(Row);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('viewby editable', Bool(P.ViewBy.Editable()));
        Observer.Observe('viewby visible', Bool(P.ViewBy.Visible()));
        P.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', P.ViewBy.Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        ExpectOtherPageType();
    end;

    [Test]
    procedure ReadsThenSet_StandardDialogWithSource_OpenEdit()
    var
        Row: Record "XA ModVarPT Row";
        P: TestPage "PAG ModVarPT Dialog";
    begin
        Initialize();
        InsertRow(Row);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('viewby editable', Bool(P.ViewBy.Editable()));
        Observer.Observe('viewby visible', Bool(P.ViewBy.Visible()));
        P.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', P.ViewBy.Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        ExpectOtherPageType();
    end;

    // ---- A Card, run under a handler ----

    [Test]
    [HandlerFunctions('CardPageHandler')]
    procedure ReadsThenSet_Card_PageHandlerRunWithRecord()
    var
        Row: Record "XA ModVarPT Row";
    begin
        Initialize();
        InsertRow(Row);
        Page.Run(Page::"PAG ModVarPT Card", Row);
        Observer.Observe('close', Log.Take());
        ExpectOtherPageType();
    end;

    [Test]
    [HandlerFunctions('CardModalHandler')]
    procedure ReadsThenSet_Card_ModalHandlerRunModalWithRecord()
    var
        Row: Record "XA ModVarPT Row";
    begin
        Initialize();
        InsertRow(Row);
        Page.RunModal(Page::"PAG ModVarPT Card", Row);
        Observer.Observe('close', Log.Take());
        ExpectOtherPageType();
    end;

    // ---- The control types page, OpenEdit: Editable() and Visible() of each control before it is set ----

    [Test]
    procedure ReadsThenSet_ListPlus_OpenEdit_ControlTypes()
    var
        Row: Record "XA ModVarPT Row";
        TP: TestPage "PAG ModVarPT Types";
    begin
        Initialize();
        InsertRow(Row);
        TP.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('flag reads', Bool(TP.FlagCtl.Editable()) + Bool(TP.FlagCtl.Visible()));
        TP.FlagCtl.SetValue(true);
        Observer.Observe('flag', Log.Take());
        Observer.Observe('count reads', Bool(TP.CountCtl.Editable()) + Bool(TP.CountCtl.Visible()));
        TP.CountCtl.SetValue(7);
        Observer.Observe('count', Log.Take());
        Observer.Observe('amount reads', Bool(TP.AmountCtl.Editable()) + Bool(TP.AmountCtl.Visible()));
        TP.AmountCtl.SetValue(2.5);
        Observer.Observe('amount', Log.Take());
        Observer.Observe('day reads', Bool(TP.DayCtl.Editable()) + Bool(TP.DayCtl.Visible()));
        TP.DayCtl.SetValue(DMY2Date(3, 2, 2025));
        Observer.Observe('day', Log.Take());
        Observer.Observe('code reads', Bool(TP.CodeCtl.Editable()) + Bool(TP.CodeCtl.Visible()));
        TP.CodeCtl.SetValue('ab');
        Observer.Observe('code', Log.Take());
        Observer.Observe('option reads', Bool(TP.OptCtl.Editable()) + Bool(TP.OptCtl.Visible()));
        TP.OptCtl.SetValue('Beta');
        Observer.Observe('option', Log.Take());
        Observer.Observe('plain reads', Bool(TP.PlainCtl.Editable()) + Bool(TP.PlainCtl.Visible()));
        TP.PlainCtl.SetValue(Enum::"XA ModVarPT Period"::Week);
        Observer.Observe('plain', Log.Take());
        Observer.Observe('plain value', TP.PlainCtl.Value());
        TP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('flag reads', 'truetrue');
        Observer.Expect('flag', 'ext.before.FlagCtl(Yes);page.FlagCtl(Yes);ext.after.FlagCtl(Yes);');
        Observer.Expect('count reads', 'truetrue');
        Observer.Expect('count', 'ext.before.CountCtl(7);page.CountCtl(7);ext.after.CountCtl(7);');
        Observer.Expect('amount reads', 'truetrue');
        Observer.Expect('amount', 'ext.before.AmountCtl(2.5);page.AmountCtl(2.5);ext.after.AmountCtl(2.5);');
        Observer.Expect('day reads', 'truetrue');
        Observer.Expect('day', 'ext.before.DayCtl(02/03/25);page.DayCtl(02/03/25);ext.after.DayCtl(02/03/25);');
        Observer.Expect('code reads', 'truetrue');
        Observer.Expect('code', 'ext.before.CodeCtl(AB);page.CodeCtl(AB);ext.after.CodeCtl(AB);');
        Observer.Expect('option reads', 'truetrue');
        Observer.Expect('option', 'ext.before.OptCtl(Beta);page.OptCtl(Beta);ext.after.OptCtl(Beta);');
        Observer.Expect('plain reads', 'truetrue');
        Observer.Expect('plain', 'ext.before.PlainCtl;page.PlainCtl(Week);ext.after.PlainCtl;');
        Observer.Expect('plain value', 'Week');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // What the cells of the other page types and the Card observe.
    local procedure ExpectOtherPageType()
    begin
        Observer.Expect('open', '');
        Observer.Expect('viewby editable', 'true');
        Observer.Expect('viewby visible', 'true');
        Observer.Expect('set month', 'ext.before.ViewBy(Month);page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [PageHandler]
    procedure ListPlusPageHandler(var LP: TestPage "PAG ModVarPT ListPlus")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('note editable', Bool(LP.Note.Editable()));
        Observer.Observe('note visible', Bool(LP.Note.Visible()));
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
    end;

    [ModalPageHandler]
    procedure ListPlusModalHandler(var LP: TestPage "PAG ModVarPT ListPlus")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('note editable', Bool(LP.Note.Editable()));
        Observer.Observe('note visible', Bool(LP.Note.Visible()));
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
    end;

    [ModalPageHandler]
    procedure XAppListPlusModalHandler(var XP: TestPage "XA ModVarPT ListPlus")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('note editable', Bool(XP.Note.Editable()));
        Observer.Observe('note visible', Bool(XP.Note.Visible()));
        XP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', XP.ViewBy.Value());
    end;

    [PageHandler]
    procedure CardPageHandler(var P: TestPage "PAG ModVarPT Card")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('viewby editable', Bool(P.ViewBy.Editable()));
        Observer.Observe('viewby visible', Bool(P.ViewBy.Visible()));
        P.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', P.ViewBy.Value());
    end;

    [ModalPageHandler]
    procedure CardModalHandler(var P: TestPage "PAG ModVarPT Card")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('viewby editable', Bool(P.ViewBy.Editable()));
        Observer.Observe('viewby visible', Bool(P.ViewBy.Visible()));
        P.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', P.ViewBy.Value());
    end;
}
