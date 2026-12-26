// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-extension-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); from XApp A (tests/al-language-xapp-a/ModVarPTXaObjects.al): table "XA ModVarPT Row" and
//   enum "XA ModVarPT Period"; from XApp A (tests/al-language-xapp-a/ModVarPRXaObjects.al): codeunit "XA ModVarPR Log",
//   table "XA ModVarPR Line", page "XA ModVarPR Lines" and page "XA ModVarPR ListPlus"
// local object: the pages' controls and parts and the page extensions' modify() triggers and parts are under test (pages
//   77680-77682, page extensions 77683 and 77684).
// Area: OnAfterValidate in a pageextension modify() of a control bound to a page VARIABLE of a ListPlus page, set by a TestPage
//   after the test read Visible() or Editable() of one of the page's parts or of a control of a part (al-runner issue 10400: page
//   99000887 "Work Center Load" of Base Application is a ListPlus page with the controls `field(PeriodType; PeriodType)` and
//   `field(AmountType; AmountType)` over page variables, each with its own OnValidate, and the ListPart MachineCenterLoadLines;
//   another app's pageextension adds modify(PeriodType) with an OnAfterValidate and a chart CardPart with `Visible = <a page
//   variable>`; that app's ModalPageHandler, under Page.RunModal(Page::"Work Center Load", WorkCenter), reads AmountType's
//   Value() and Editable(), may set AmountType, reads Visible() of columns of MachineCenterLoadLines and of the chart part, and
//   then sets PeriodType). The reads of the page's own variable-bound controls are pinned by ModifyVariableControlPageTypes.al
//   (ModifyVariableControl_AfterReads_*).
//   Cells, each with one extension that gives ViewBy an OnAfterValidate and adds three CardParts: ExtCard (`Visible =` a
//   variable of the extension, false), ExtShown (no Visible) and ExtExpr (`Visible =` an expression of that variable, true):
//   - ListPlus page of this app with a ListPart of this app, OpenEdit, one read each: Visible() and Editable() of the ListPart's
//     Capacity column, of the ListPart, of ExtCard, of ExtShown and of ExtExpr; Visible() of the column of a ListPart that
//     shows no row; the reads between two SetValues.
//   - The same page on the other routes (OpenView, OpenNew, OpenEdit on an empty table, Page.Run(Id, Rec) behind TestPage.Trap
//     or under a PageHandler, Page.RunModal(Id, Rec) and Page.RunModal(Id) under a ModalPageHandler): Visible() and Editable()
//     of the column and of the ListPart, Visible() of ExtCard and of ExtShown. On OpenNew also one read each, with the rows of
//     the table right after it: Visible() of the column, of the ListPart and of ExtCard.
//   - XApp A's ListPlus page with XApp A's ListPart, extended by this app (the reported apps): OpenEdit with the same reads, and
//     the reported sequence in a ModalPageHandler under Page.RunModal(Id, Rec): ViewAs's Value() and Editable(), its SetValue,
//     Visible() of the column and of ExtCard, then the SetValue of ViewBy.
//   In every cell the read runs no trigger and the SetValue runs the page's OnValidate, then the extension's OnAfterValidate.
//   Visible() answers what the part declares (ExtCard false, the others true); Editable() answers true, also for the hidden
//   ExtCard and ExtExpr, except on OpenView, where the ListPart and its column answer false. On OpenNew any one of the reads
//   inserts the new row, at the read: one row at the open, two right after a single Visible() of the column, of the ListPart or
//   of the hidden ExtCard, two after Close (a SetValue without a part read inserts none: ModifyVariableControlPageTypes.al
//   ModifyVariableControl_AfterReads_ListPlus_OpenNew); OpenEdit on an empty table inserts none.
// Already pinned elsewhere: the SetValue after reads of the page's own variable-bound controls
//   (ModifyVariableControlPageTypes.al).
// Skipped: Enabled(), Caption() and the value of a part's control; a part's control outside a repeater; a part bound by
//   SubPageLink (its first Visible() or Editable() can try to insert the host: pages/parts); other page types (the reported
//   page is a ListPlus page); an error in a trigger.
// BC versions: 27-29
page 77680 "PAG ModVarPR Card"
{
    PageType = CardPart;
    SourceTable = "XA ModVarPR Line";
    SourceTableTemporary = true;
    UsageCategory = None;
    Caption = 'PAG ModVarPR Card';

    layout
    {
        area(Content)
        {
            field(Capacity; Rec.Capacity)
            {
                ApplicationArea = All;
            }
        }
    }
}

page 77681 "PAG ModVarPR Lines"
{
    PageType = ListPart;
    SourceTable = "XA ModVarPR Line";
    UsageCategory = None;
    Caption = 'PAG ModVarPR Lines';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.")
                {
                    ApplicationArea = All;
                }
                field(Capacity; Rec.Capacity)
                {
                    ApplicationArea = All;
                }
            }
        }
    }
}

page 77682 "PAG ModVarPR ListPlus"
{
    PageType = ListPlus;
    SourceTable = "XA ModVarPT Row";
    UsageCategory = None;
    Caption = 'PAG ModVarPR ListPlus';

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(ViewBy; ViewBy)
                {
                    ApplicationArea = All;
                    Caption = 'View by';

                    trigger OnValidate()
                    begin
                        Log.Add('page.ViewBy(' + Format(ViewBy) + ')');
                    end;
                }
                field(ViewAs; ViewAs)
                {
                    ApplicationArea = All;
                    Caption = 'View as';

                    trigger OnValidate()
                    begin
                        Log.Add('page.ViewAs(' + Format(ViewAs) + ')');
                    end;
                }
            }
            part(Lines; "PAG ModVarPR Lines")
            {
                ApplicationArea = All;
            }
        }
    }

    var
        Log: Codeunit "XA ModVarPR Log";

    protected var
        ViewBy: Enum "XA ModVarPT Period";
        ViewAs: Enum "XA ModVarPT Period";
}

pageextension 77683 "PAG ModVarPR ListPlus Ext" extends "PAG ModVarPR ListPlus"
{
    layout
    {
        modify(ViewBy)
        {
            trigger OnAfterValidate()
            begin
                Log.Add('ext.after.ViewBy(' + Format(ViewBy) + ')');
            end;
        }
        addlast(Content)
        {
            part(ExtCard; "PAG ModVarPR Card")
            {
                ApplicationArea = All;
                Visible = ShowExtCard;
            }
            part(ExtShown; "PAG ModVarPR Card")
            {
                ApplicationArea = All;
            }
            part(ExtExpr; "PAG ModVarPR Card")
            {
                ApplicationArea = All;
                Visible = not ShowExtCard;
            }
        }
    }

    var
        Log: Codeunit "XA ModVarPR Log";
        ShowExtCard: Boolean;
}

// The reported apps: XApp A's ListPlus page (its variables are not protected, so the trigger cannot read ViewBy), extended by
// this app.
pageextension 77684 "PAG ModVarPR XA ListPlus Ext" extends "XA ModVarPR ListPlus"
{
    layout
    {
        modify(ViewBy)
        {
            trigger OnAfterValidate()
            begin
                Log.Add('ext.after.ViewBy');
            end;
        }
        addlast(Content)
        {
            part(ExtCard; "PAG ModVarPR Card")
            {
                ApplicationArea = All;
                Visible = ShowExtCard;
            }
            part(ExtShown; "PAG ModVarPR Card")
            {
                ApplicationArea = All;
            }
            part(ExtExpr; "PAG ModVarPR Card")
            {
                ApplicationArea = All;
                Visible = not ShowExtCard;
            }
        }
    }

    var
        Log: Codeunit "XA ModVarPR Log";
        ShowExtCard: Boolean;
}

codeunit 77685 "PAG ModVarPR Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "XA ModVarPR Log";

    local procedure Initialize()
    var
        Row: Record "XA ModVarPT Row";
        Line: Record "XA ModVarPR Line";
    begin
        Row.DeleteAll();
        Line.DeleteAll();
        Log.Take();
        // Each test starts with no observation left by an earlier one (a runner that stops a test mid-way leaves its pairs).
        Clear(Observer);
    end;

    local procedure InsertRow(var Row: Record "XA ModVarPT Row")
    begin
        Row.Init();
        Row."No." := 'ROW';
        Row.Insert();
        Row.SetRecFilter();
    end;

    local procedure InsertLines()
    var
        Line: Record "XA ModVarPR Line";
    begin
        Line.Init();
        Line."Line No." := 1;
        Line.Capacity := 8;
        Line.Insert();
        Line.Init();
        Line."Line No." := 2;
        Line.Capacity := 16;
        Line.Insert();
    end;

    local procedure ReadAnswer(Value: Boolean): Text
    begin
        if Value then
            exit('true');
        exit('false');
    end;

    // The reads of the route cells: Visible() and Editable() of the ListPart's column and of the ListPart, Visible() of ExtCard
    // and of ExtShown.
    local procedure PartReads(var LP: TestPage "PAG ModVarPR ListPlus"): Text
    begin
        exit(
          ReadAnswer(LP.Lines.Capacity.Visible()) + ',' + ReadAnswer(LP.Lines.Capacity.Editable()) + ',' +
          ReadAnswer(LP.Lines.Visible()) + ',' + ReadAnswer(LP.Lines.Editable()) + ',' +
          ReadAnswer(LP.ExtCard.Visible()) + ',' + ReadAnswer(LP.ExtShown.Visible()));
    end;

    local procedure XAppPartReads(var XP: TestPage "XA ModVarPR ListPlus"): Text
    begin
        exit(
          ReadAnswer(XP.Lines.Capacity.Visible()) + ',' + ReadAnswer(XP.Lines.Capacity.Editable()) + ',' +
          ReadAnswer(XP.Lines.Visible()) + ',' + ReadAnswer(XP.Lines.Editable()) + ',' +
          ReadAnswer(XP.ExtCard.Visible()) + ',' + ReadAnswer(XP.ExtShown.Visible()));
    end;
    // ---- The ListPlus page of this app, OpenEdit: one read before the SetValue ----

    [Test]
    procedure ModifyVariableControl_AfterPartReads_ListPlus_OpenEdit_VisibleOfPartColumn()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPR ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        InsertLines();
        LP.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', ReadAnswer(LP.Lines.Capacity.Visible()));
        Observer.Observe('after read', Log.Take());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('read', 'true');
        Observer.Expect('after read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterPartReads_ListPlus_OpenEdit_EditableOfPartColumn()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPR ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        InsertLines();
        LP.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', ReadAnswer(LP.Lines.Capacity.Editable()));
        Observer.Observe('after read', Log.Take());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('read', 'true');
        Observer.Expect('after read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterPartReads_ListPlus_OpenEdit_VisibleOfPart()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPR ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        InsertLines();
        LP.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', ReadAnswer(LP.Lines.Visible()));
        Observer.Observe('after read', Log.Take());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('read', 'true');
        Observer.Expect('after read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterPartReads_ListPlus_OpenEdit_EditableOfPart()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPR ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        InsertLines();
        LP.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', ReadAnswer(LP.Lines.Editable()));
        Observer.Observe('after read', Log.Take());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('read', 'true');
        Observer.Expect('after read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterPartReads_ListPlus_OpenEdit_VisibleOfHiddenExtensionPart()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPR ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        InsertLines();
        LP.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', ReadAnswer(LP.ExtCard.Visible()));
        Observer.Observe('after read', Log.Take());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('read', 'false');
        Observer.Expect('after read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterPartReads_ListPlus_OpenEdit_EditableOfHiddenExtensionPart()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPR ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        InsertLines();
        LP.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', ReadAnswer(LP.ExtCard.Editable()));
        Observer.Observe('after read', Log.Take());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('read', 'true');
        Observer.Expect('after read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterPartReads_ListPlus_OpenEdit_VisibleOfExtensionPart()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPR ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        InsertLines();
        LP.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', ReadAnswer(LP.ExtShown.Visible()));
        Observer.Observe('after read', Log.Take());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('read', 'true');
        Observer.Expect('after read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterPartReads_ListPlus_OpenEdit_EditableOfExtensionPart()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPR ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        InsertLines();
        LP.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', ReadAnswer(LP.ExtShown.Editable()));
        Observer.Observe('after read', Log.Take());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('read', 'true');
        Observer.Expect('after read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // ExtExpr's Visible is an expression of the extension's variable (not ShowExtCard: true).
    [Test]
    procedure ModifyVariableControl_AfterPartReads_ListPlus_OpenEdit_VisibleOfExtensionPartWithExpression()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPR ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        InsertLines();
        LP.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', ReadAnswer(LP.ExtExpr.Visible()));
        Observer.Observe('after read', Log.Take());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('read', 'true');
        Observer.Expect('after read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // Editable() of ExtExpr, whose Visible is that expression.
    [Test]
    procedure ModifyVariableControl_AfterPartReads_ListPlus_OpenEdit_EditableOfExtensionPartWithExpression()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPR ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        InsertLines();
        LP.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', ReadAnswer(LP.ExtExpr.Editable()));
        Observer.Observe('after read', Log.Take());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('read', 'true');
        Observer.Expect('after read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The ListPart shows no row.
    [Test]
    procedure ModifyVariableControl_AfterPartReads_ListPlus_OpenEdit_VisibleOfColumnOfEmptyPart()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPR ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        LP.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('read', ReadAnswer(LP.Lines.Capacity.Visible()));
        Observer.Observe('after read', Log.Take());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('read', 'true');
        Observer.Expect('after read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterPartReads_ListPlus_OpenEdit_ReadsBetweenTwoSets()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPR ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        InsertLines();
        LP.OpenEdit();
        Observer.Observe('open', Log.Take());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Week);
        Observer.Observe('set week', Log.Take());
        Observer.Observe('reads', PartReads(LP));
        Observer.Observe('after reads', Log.Take());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('set week', 'page.ViewBy(Week);ext.after.ViewBy(Week);');
        Observer.Expect('reads', 'true,true,true,true,false,true');
        Observer.Expect('after reads', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // ---- The ListPlus page of this app on the other routes ----

    [Test]
    procedure ModifyVariableControl_AfterPartReads_ListPlus_OpenView()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPR ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        InsertLines();
        LP.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('reads', PartReads(LP));
        Observer.Observe('after reads', Log.Take());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('reads', 'true,false,true,false,false,true');
        Observer.Expect('after reads', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterPartReads_ListPlus_OpenNew()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPR ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        InsertLines();
        LP.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('reads', PartReads(LP));
        Observer.Observe('after reads', Log.Take());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Row.Reset();
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('open', '');
        Observer.Expect('reads', 'true,true,true,true,false,true');
        Observer.Expect('after reads', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    // ---- OpenNew, one read each: which read inserts the new row ----

    [Test]
    procedure ModifyVariableControl_AfterPartReads_ListPlus_OpenNew_VisibleOfPartColumn()
    begin
        Initialize();
        OpenNewOneRead(1, 'true', '2', '2');
    end;

    [Test]
    procedure ModifyVariableControl_AfterPartReads_ListPlus_OpenNew_VisibleOfPart()
    begin
        Initialize();
        OpenNewOneRead(2, 'true', '2', '2');
    end;

    [Test]
    procedure ModifyVariableControl_AfterPartReads_ListPlus_OpenNew_VisibleOfHiddenExtensionPart()
    begin
        Initialize();
        OpenNewOneRead(3, 'false', '2', '2');
    end;

    // One read on a page opened with OpenNew (1: Visible() of the ListPart's column, 2: of the ListPart, 3: of ExtCard), then
    // the SetValue: the rows of the table right after the read, while the page is open, and after Close. The test calls Initialize().
    local procedure OpenNewOneRead(Read: Integer; ReadValue: Text; RowsAfterRead: Text; RowsAfterClose: Text)
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPR ListPlus";
    begin
        InsertRow(Row);
        InsertLines();
        LP.OpenNew();
        Observer.Observe('open', Log.Take());
        Row.Reset();
        Observer.Observe('rows at open', Format(Row.Count()));
        case Read of
            1:
                Observer.Observe('read', ReadAnswer(LP.Lines.Capacity.Visible()));
            2:
                Observer.Observe('read', ReadAnswer(LP.Lines.Visible()));
            3:
                Observer.Observe('read', ReadAnswer(LP.ExtCard.Visible()));
        end;
        Observer.Observe('after read', Log.Take());
        Observer.Observe('rows after read', Format(Row.Count()));
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('open', '');
        Observer.Expect('rows at open', '1');
        Observer.Expect('read', ReadValue);
        Observer.Expect('after read', '');
        Observer.Expect('rows after read', RowsAfterRead);
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('close', '');
        Observer.Expect('rows', RowsAfterClose);
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterPartReads_ListPlus_OpenEditNoRow()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPR ListPlus";
    begin
        Initialize();
        InsertLines();
        LP.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('reads', PartReads(LP));
        Observer.Observe('after reads', Log.Take());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('open', '');
        Observer.Expect('reads', 'true,true,true,true,false,true');
        Observer.Expect('after reads', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterPartReads_ListPlus_TrapRunWithRecord()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPR ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        InsertLines();
        LP.Trap();
        Page.Run(Page::"PAG ModVarPR ListPlus", Row);
        Observer.Observe('open', Log.Take());
        Observer.Observe('reads', PartReads(LP));
        Observer.Observe('after reads', Log.Take());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('reads', 'true,true,true,true,false,true');
        Observer.Expect('after reads', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PartReadsListPlusPageHandler')]
    procedure ModifyVariableControl_AfterPartReads_ListPlus_PageHandlerRunWithRecord()
    var
        Row: Record "XA ModVarPT Row";
    begin
        Initialize();
        InsertRow(Row);
        InsertLines();
        Page.Run(Page::"PAG ModVarPR ListPlus", Row);
        Observer.Observe('close', Log.Take());
        ExpectHandlerReads();
    end;

    [Test]
    [HandlerFunctions('PartReadsListPlusModalHandler')]
    procedure ModifyVariableControl_AfterPartReads_ListPlus_ModalHandlerRunModalWithRecord()
    var
        Row: Record "XA ModVarPT Row";
    begin
        Initialize();
        InsertRow(Row);
        InsertLines();
        Page.RunModal(Page::"PAG ModVarPR ListPlus", Row);
        Observer.Observe('close', Log.Take());
        ExpectHandlerReads();
    end;

    [Test]
    [HandlerFunctions('PartReadsListPlusModalHandler')]
    procedure ModifyVariableControl_AfterPartReads_ListPlus_ModalHandlerRunModalWithoutRecord()
    var
        Row: Record "XA ModVarPT Row";
    begin
        Initialize();
        InsertRow(Row);
        InsertLines();
        Page.RunModal(Page::"PAG ModVarPR ListPlus");
        Observer.Observe('close', Log.Take());
        ExpectHandlerReads();
    end;

    local procedure ExpectHandlerReads()
    begin
        Observer.Expect('open', '');
        Observer.Expect('reads', 'true,true,true,true,false,true');
        Observer.Expect('after reads', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // ---- XApp A's ListPlus page with its ListPart, extended by this app (the reported apps) ----

    [Test]
    procedure ModifyVariableControl_AfterPartReads_XAppListPlus_OpenEdit()
    var
        Row: Record "XA ModVarPT Row";
        XP: TestPage "XA ModVarPR ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        InsertLines();
        XP.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('reads', XAppPartReads(XP));
        Observer.Observe('after reads', Log.Take());
        XP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', XP.ViewBy.Value());
        XP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('reads', 'true,true,true,true,false,true');
        Observer.Expect('after reads', '');
        Observer.Expect('set month', 'xa.ViewBy(Month);ext.after.ViewBy;');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The reported sequence: Page.RunModal with the record after SetRecFilter, as a statement; in the ModalPageHandler ViewAs's
    // Value() and Editable(), its SetValue, Visible() of the ListPart's column and of the hidden CardPart, then the SetValue of
    // ViewBy.
    [Test]
    [HandlerFunctions('ReportedSequenceModalHandler')]
    procedure ModifyVariableControl_AfterPartReads_XAppListPlus_ModalHandlerReportedSequence()
    var
        Row: Record "XA ModVarPT Row";
    begin
        Initialize();
        InsertRow(Row);
        InsertLines();
        Page.RunModal(Page::"XA ModVarPR ListPlus", Row);
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('viewas value', 'Day');
        Observer.Expect('viewas editable', 'true');
        Observer.Expect('set viewas', 'xa.ViewAs(Week);');
        Observer.Expect('reads', 'true,false');
        Observer.Expect('after reads', '');
        Observer.Expect('set month', 'xa.ViewBy(Month);ext.after.ViewBy;');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [PageHandler]
    procedure PartReadsListPlusPageHandler(var LP: TestPage "PAG ModVarPR ListPlus")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('reads', PartReads(LP));
        Observer.Observe('after reads', Log.Take());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
    end;

    [ModalPageHandler]
    procedure PartReadsListPlusModalHandler(var LP: TestPage "PAG ModVarPR ListPlus")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('reads', PartReads(LP));
        Observer.Observe('after reads', Log.Take());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
    end;

    [ModalPageHandler]
    procedure ReportedSequenceModalHandler(var XP: TestPage "XA ModVarPR ListPlus")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('viewas value', XP.ViewAs.Value());
        Observer.Observe('viewas editable', ReadAnswer(XP.ViewAs.Editable()));
        XP.ViewAs.SetValue(Enum::"XA ModVarPT Period"::Week);
        Observer.Observe('set viewas', Log.Take());
        Observer.Observe('reads', ReadAnswer(XP.Lines.Capacity.Visible()) + ',' + ReadAnswer(XP.ExtCard.Visible()));
        Observer.Observe('after reads', Log.Take());
        XP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', XP.ViewBy.Value());
    end;
}
