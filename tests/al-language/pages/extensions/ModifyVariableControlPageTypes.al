// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-extension-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); from XApp A (tests/al-language-xapp-a/ModVarPTXaObjects.al): table "XA ModVarPT Row",
//   enum "XA ModVarPT Period", codeunit "XA ModVarPT Log" and page "XA ModVarPT ListPlus"
// local object: the pages' controls and the page extensions' modify() triggers are under test (pages 77651-77667, 77670, 77672
//   and 77674, page extensions 77650-77668, 77671, 77673 and 77675).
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
//   - The cells above after Editable() and Visible() reads of a control bound to a page variable (al-runner issue 10254: the
//     tests of an app that extends Work Center Load read a control's Editable() or Visible() before they set PeriodType): on
//     the ListPlus page with OpenEdit, Editable() and Visible() of the other control and of the control set (one cell each),
//     both reads between two SetValues, the Text control set after reads of the Enum control; Editable() and Visible() of a
//     control before the SetValue on every other route and page type above and before each control of the control types page.
//     Every read answers true (OpenView included) and runs no trigger.
//   - The same reads of a control whose Editable or Visible is set (the reported extension of Work Center Load sets Editable on
//     AmountType): Editable = false on the page, Editable = a page variable that OnOpenPage sets to false, Editable = false and
//     Editable = an expression from the extension's modify(), Visible = false on the page, Visible = a variable of the
//     extension from its modify() (ListPlus page 77672 and extension 77673, OpenEdit); and Editable() of the control that is
//     set, which the extension's modify() makes not editable (page 77674 and extension 77675).
//   Every cell gives the same answer: the extensions' OnBeforeValidate in extension order, the control's own OnValidate (and
//   what it calls), the extensions' OnAfterValidate in extension order; every trigger reads the new value; OnAfterGetRecord
//   does not run again; the control shows the new value; OpenView lets the variable control be set.
// Already pinned elsewhere: a Card with a temporary source table opened with OpenEdit (pages/extensions/W2ExtModify.al,
//   Validate_VariableControl) and a StandardDialog without a source table (pages/extensions/ModifyVariableControlOnDialog.al).
// Skipped: Enabled(), HideValue(), ShowMandatory(), Caption() and the page's own Editable() before the SetValue, and a read of a
//   control bound to a field of Rec, of a part's control or of an action (the reported tests read Editable() and Visible() of
//   variable-bound controls); a part as the page that holds the control (CardPart, ListPart), RoleCenter, HeadlinePart, API and PromptDialog
//   pages (no TestPage control to set or not the reported shape); other control types (Time, DateTime, BigInteger, Guid,
//   Duration, a record or array element); an error in a trigger; SaveValues (Work Center Load sets it; it keeps a value
//   between opens and is not this area). The values a Boolean, Decimal or Date control shows are not read: the test client
//   formats them in the session's language (a local container answered Ja for Yes).
// BC versions: 27-29
page 77651 "PAG ModVarPT ListPlus"
{
    PageType = ListPlus;
    SourceTable = "XA ModVarPT Row";
    UsageCategory = None;
    Caption = 'PAG ModVarPT ListPlus';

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
                        CurrPage.Lines.Page.Show(ViewBy);
                    end;
                }
                field(Note; NoteText)
                {
                    ApplicationArea = All;
                    Caption = 'Note';
                }
            }
            part(Lines; "PAG ModVarPT Lines")
            {
                ApplicationArea = All;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('page.OnAfterGetRecord(' + Format(ViewBy) + ')');
    end;

    var
        Log: Codeunit "XA ModVarPT Log";

    protected var
        ViewBy: Enum "XA ModVarPT Period";
        NoteText: Text;
}

page 77652 "PAG ModVarPT Lines"
{
    PageType = ListPart;
    SourceTable = "XA ModVarPT Row";
    SourceTableTemporary = true;
    UsageCategory = None;
    Caption = 'PAG ModVarPT Lines';

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        Log: Codeunit "XA ModVarPT Log";

    procedure Show(NewViewBy: Enum "XA ModVarPT Period")
    begin
        Log.Add('part.Show(' + Format(NewViewBy) + ')');
    end;
}

pageextension 77653 "PAG ModVarPT ListPlus Low" extends "PAG ModVarPT ListPlus"
{
    layout
    {
        modify(ViewBy)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('low.before.ViewBy(' + Format(ViewBy) + ')');
            end;

            trigger OnAfterValidate()
            begin
                Log.Add('low.after.ViewBy(' + Format(ViewBy) + ')');
            end;
        }
        modify(Note)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('low.before.Note(' + NoteText + ')');
            end;

            trigger OnAfterValidate()
            begin
                Log.Add('low.after.Note(' + NoteText + ')');
            end;
        }
    }

    var
        Log: Codeunit "XA ModVarPT Log";
}

// Only OnAfterValidate on ViewBy, as the reported extension of Work Center Load has.
pageextension 77654 "PAG ModVarPT ListPlus High" extends "PAG ModVarPT ListPlus"
{
    layout
    {
        modify(ViewBy)
        {
            trigger OnAfterValidate()
            begin
                Log.Add('high.after.ViewBy(' + Format(ViewBy) + ')');
            end;
        }
        modify(Note)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('high.before.Note(' + NoteText + ')');
            end;

            trigger OnAfterValidate()
            begin
                Log.Add('high.after.Note(' + NoteText + ')');
            end;
        }
    }

    var
        Log: Codeunit "XA ModVarPT Log";
}

// The cross-app cell: XApp A's ListPlus page, extended by this app.
pageextension 77650 "PAG ModVarPT XA ListPlus Ext" extends "XA ModVarPT ListPlus"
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
        modify(Note)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('ext.before.Note(' + NoteText + ')');
            end;

            trigger OnAfterValidate()
            begin
                Log.Add('ext.after.Note(' + NoteText + ')');
            end;
        }
    }

    var
        Log: Codeunit "XA ModVarPT Log";
}

page 77655 "PAG ModVarPT List"
{
    PageType = List;
    SourceTable = "XA ModVarPT Row";
    UsageCategory = None;
    Caption = 'PAG ModVarPT List';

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
            }
            repeater(Rows)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        Log: Codeunit "XA ModVarPT Log";

    protected var
        ViewBy: Enum "XA ModVarPT Period";
}

pageextension 77656 "PAG ModVarPT List Ext" extends "PAG ModVarPT List"
{
    layout
    {
        modify(ViewBy)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('ext.before.ViewBy(' + Format(ViewBy) + ')');
            end;

            trigger OnAfterValidate()
            begin
                Log.Add('ext.after.ViewBy(' + Format(ViewBy) + ')');
            end;
        }
    }

    var
        Log: Codeunit "XA ModVarPT Log";
}

page 77657 "PAG ModVarPT Document"
{
    PageType = Document;
    SourceTable = "XA ModVarPT Row";
    UsageCategory = None;
    Caption = 'PAG ModVarPT Document';

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
                field(ViewBy; ViewBy)
                {
                    ApplicationArea = All;
                    Caption = 'View by';

                    trigger OnValidate()
                    begin
                        Log.Add('page.ViewBy(' + Format(ViewBy) + ')');
                    end;
                }
            }
        }
    }

    var
        Log: Codeunit "XA ModVarPT Log";

    protected var
        ViewBy: Enum "XA ModVarPT Period";
}

pageextension 77658 "PAG ModVarPT Document Ext" extends "PAG ModVarPT Document"
{
    layout
    {
        modify(ViewBy)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('ext.before.ViewBy(' + Format(ViewBy) + ')');
            end;

            trigger OnAfterValidate()
            begin
                Log.Add('ext.after.ViewBy(' + Format(ViewBy) + ')');
            end;
        }
    }

    var
        Log: Codeunit "XA ModVarPT Log";
}

page 77659 "PAG ModVarPT Worksheet"
{
    PageType = Worksheet;
    SourceTable = "XA ModVarPT Row";
    UsageCategory = None;
    Caption = 'PAG ModVarPT Worksheet';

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
            }
            repeater(Rows)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        Log: Codeunit "XA ModVarPT Log";

    protected var
        ViewBy: Enum "XA ModVarPT Period";
}

pageextension 77660 "PAG ModVarPT Worksheet Ext" extends "PAG ModVarPT Worksheet"
{
    layout
    {
        modify(ViewBy)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('ext.before.ViewBy(' + Format(ViewBy) + ')');
            end;

            trigger OnAfterValidate()
            begin
                Log.Add('ext.after.ViewBy(' + Format(ViewBy) + ')');
            end;
        }
    }

    var
        Log: Codeunit "XA ModVarPT Log";
}

page 77661 "PAG ModVarPT Navigate"
{
    PageType = NavigatePage;
    SourceTable = "XA ModVarPT Row";
    UsageCategory = None;
    Caption = 'PAG ModVarPT Navigate';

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
            }
        }
    }

    var
        Log: Codeunit "XA ModVarPT Log";

    protected var
        ViewBy: Enum "XA ModVarPT Period";
}

pageextension 77662 "PAG ModVarPT Navigate Ext" extends "PAG ModVarPT Navigate"
{
    layout
    {
        modify(ViewBy)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('ext.before.ViewBy(' + Format(ViewBy) + ')');
            end;

            trigger OnAfterValidate()
            begin
                Log.Add('ext.after.ViewBy(' + Format(ViewBy) + ')');
            end;
        }
    }

    var
        Log: Codeunit "XA ModVarPT Log";
}

page 77663 "PAG ModVarPT Confirm"
{
    PageType = ConfirmationDialog;
    SourceTable = "XA ModVarPT Row";
    UsageCategory = None;
    Caption = 'PAG ModVarPT Confirm';

    layout
    {
        area(Content)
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
        }
    }

    var
        Log: Codeunit "XA ModVarPT Log";

    protected var
        ViewBy: Enum "XA ModVarPT Period";
}

pageextension 77664 "PAG ModVarPT Confirm Ext" extends "PAG ModVarPT Confirm"
{
    layout
    {
        modify(ViewBy)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('ext.before.ViewBy(' + Format(ViewBy) + ')');
            end;

            trigger OnAfterValidate()
            begin
                Log.Add('ext.after.ViewBy(' + Format(ViewBy) + ')');
            end;
        }
    }

    var
        Log: Codeunit "XA ModVarPT Log";
}

page 77665 "PAG ModVarPT Dialog"
{
    PageType = StandardDialog;
    SourceTable = "XA ModVarPT Row";
    UsageCategory = None;
    Caption = 'PAG ModVarPT Dialog';

    layout
    {
        area(Content)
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
        }
    }

    var
        Log: Codeunit "XA ModVarPT Log";

    protected var
        ViewBy: Enum "XA ModVarPT Period";
}

pageextension 77666 "PAG ModVarPT Dialog Ext" extends "PAG ModVarPT Dialog"
{
    layout
    {
        modify(ViewBy)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('ext.before.ViewBy(' + Format(ViewBy) + ')');
            end;

            trigger OnAfterValidate()
            begin
                Log.Add('ext.after.ViewBy(' + Format(ViewBy) + ')');
            end;
        }
    }

    var
        Log: Codeunit "XA ModVarPT Log";
}

page 77667 "PAG ModVarPT Card"
{
    PageType = Card;
    SourceTable = "XA ModVarPT Row";
    UsageCategory = None;
    Caption = 'PAG ModVarPT Card';

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
                field(ViewBy; ViewBy)
                {
                    ApplicationArea = All;
                    Caption = 'View by';

                    trigger OnValidate()
                    begin
                        Log.Add('page.ViewBy(' + Format(ViewBy) + ')');
                    end;
                }
            }
        }
    }

    var
        Log: Codeunit "XA ModVarPT Log";

    protected var
        ViewBy: Enum "XA ModVarPT Period";
}

pageextension 77668 "PAG ModVarPT Card Ext" extends "PAG ModVarPT Card"
{
    layout
    {
        modify(ViewBy)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('ext.before.ViewBy(' + Format(ViewBy) + ')');
            end;

            trigger OnAfterValidate()
            begin
                Log.Add('ext.after.ViewBy(' + Format(ViewBy) + ')');
            end;
        }
    }

    var
        Log: Codeunit "XA ModVarPT Log";
}

codeunit 77669 "PAG ModVarPT Tests"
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

    // ---- The ListPlus page of this app (Work Center Load's shape: a part the control's OnValidate refreshes, OnAfterGetRecord) ----

    [Test]
    procedure ModifyVariableControl_ListPlus_OpenEdit_BeforePageAfterInExtensionOrder()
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
        Observer.Observe('value month', LP.ViewBy.Value());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Week);
        Observer.Observe('set week', Log.Take());
        Observer.Observe('value week', LP.ViewBy.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'page.OnAfterGetRecord(Day);');
        Observer.Expect('set month', 'low.before.ViewBy(Month);page.ViewBy(Month);part.Show(Month);low.after.ViewBy(Month);high.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('set week', 'low.before.ViewBy(Week);page.ViewBy(Week);part.Show(Week);low.after.ViewBy(Week);high.after.ViewBy(Week);');
        Observer.Expect('value week', 'Week');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_ListPlus_OpenEdit_WithoutOwnTrigger_BeforeAfter()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPT ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        LP.OpenEdit();
        Log.Take();
        LP.Note.SetValue('first');
        Observer.Observe('set first', Log.Take());
        Observer.Observe('value first', LP.Note.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('set first', 'low.before.Note(first);high.before.Note(first);low.after.Note(first);high.after.Note(first);');
        Observer.Expect('value first', 'first');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_ListPlus_OpenView_BeforePageAfter()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPT ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        LP.OpenView();
        Observer.Observe('open', Log.Take());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set log', Log.Take());
        Observer.Observe('value', LP.ViewBy.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', 'page.OnAfterGetRecord(Day);');
        Observer.Expect('set log', 'low.before.ViewBy(Month);page.ViewBy(Month);part.Show(Month);low.after.ViewBy(Month);high.after.ViewBy(Month);');
        Observer.Expect('value', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_ListPlus_OpenNew_BeforePageAfter()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPT ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        LP.OpenNew();
        Observer.Observe('open', Log.Take());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Row.Reset();
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('open', '');
        Observer.Expect('set month', 'low.before.ViewBy(Month);page.ViewBy(Month);part.Show(Month);low.after.ViewBy(Month);high.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Expect('rows', '1');
        Observer.Verify();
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

    // ---- The ListPlus page of XApp A, extended by this app (the reported apps) ----

    [Test]
    procedure ModifyVariableControl_XAppListPlus_OpenEdit_PageThenExtension()
    var
        Row: Record "XA ModVarPT Row";
        XP: TestPage "XA ModVarPT ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        XP.OpenEdit();
        Observer.Observe('open', Log.Take());
        XP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', XP.ViewBy.Value());
        XP.Note.SetValue('first');
        Observer.Observe('set note', Log.Take());
        Observer.Observe('value note', XP.Note.Value());
        XP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('set month', 'xa.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('set note', 'ext.before.Note(first);ext.after.Note(first);');
        Observer.Expect('value note', 'first');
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

    // ---- Other page types, opened with OpenEdit on a row ----

    [Test]
    procedure ModifyVariableControl_List_OpenEdit_BeforePageAfter()
    var
        Row: Record "XA ModVarPT Row";
        P: TestPage "PAG ModVarPT List";
    begin
        Initialize();
        InsertRow(Row);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        P.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', P.ViewBy.Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('set month', 'ext.before.ViewBy(Month);page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_Document_OpenEdit_BeforePageAfter()
    var
        Row: Record "XA ModVarPT Row";
        P: TestPage "PAG ModVarPT Document";
    begin
        Initialize();
        InsertRow(Row);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        P.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', P.ViewBy.Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('set month', 'ext.before.ViewBy(Month);page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_Worksheet_OpenEdit_BeforePageAfter()
    var
        Row: Record "XA ModVarPT Row";
        P: TestPage "PAG ModVarPT Worksheet";
    begin
        Initialize();
        InsertRow(Row);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        P.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', P.ViewBy.Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('set month', 'ext.before.ViewBy(Month);page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_NavigatePage_OpenEdit_BeforePageAfter()
    var
        Row: Record "XA ModVarPT Row";
        P: TestPage "PAG ModVarPT Navigate";
    begin
        Initialize();
        InsertRow(Row);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        P.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', P.ViewBy.Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('set month', 'ext.before.ViewBy(Month);page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_ConfirmationDialog_OpenEdit_BeforePageAfter()
    var
        Row: Record "XA ModVarPT Row";
        P: TestPage "PAG ModVarPT Confirm";
    begin
        Initialize();
        InsertRow(Row);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        P.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', P.ViewBy.Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('set month', 'ext.before.ViewBy(Month);page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_StandardDialogWithSource_OpenEdit_BeforePageAfter()
    var
        Row: Record "XA ModVarPT Row";
        P: TestPage "PAG ModVarPT Dialog";
    begin
        Initialize();
        InsertRow(Row);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        P.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', P.ViewBy.Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('set month', 'ext.before.ViewBy(Month);page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // ---- A Card run by AL code and answered by a handler (the Card with OpenEdit: pages/extensions/W2ExtModify.al) ----

    [Test]
    [HandlerFunctions('CardPageHandler')]
    procedure ModifyVariableControl_Card_PageHandlerRunWithRecord_BeforePageAfter()
    var
        Row: Record "XA ModVarPT Row";
    begin
        Initialize();
        InsertRow(Row);
        Page.Run(Page::"PAG ModVarPT Card", Row);
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('set month', 'ext.before.ViewBy(Month);page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardModalHandler')]
    procedure ModifyVariableControl_Card_ModalHandlerRunModalWithRecord_BeforePageAfter()
    var
        Row: Record "XA ModVarPT Row";
    begin
        Initialize();
        InsertRow(Row);
        Page.RunModal(Page::"PAG ModVarPT Card", Row);
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('set month', 'ext.before.ViewBy(Month);page.ViewBy(Month);ext.after.ViewBy(Month);');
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

    [PageHandler]
    procedure CardPageHandler(var P: TestPage "PAG ModVarPT Card")
    begin
        Observer.Observe('open', Log.Take());
        P.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', P.ViewBy.Value());
    end;

    [ModalPageHandler]
    procedure CardModalHandler(var P: TestPage "PAG ModVarPT Card")
    begin
        Observer.Observe('open', Log.Take());
        P.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', P.ViewBy.Value());
    end;

    // One control of each further type on a ListPlus page opened with OpenEdit, each with an OnValidate of its own, wrapped by
    // one extension's OnBeforeValidate and OnAfterValidate; the last control is bound to a page variable that is not protected.
    [Test]
    procedure ModifyVariableControl_ListPlus_OpenEdit_ControlTypes_BeforePageAfter()
    var
        Row: Record "XA ModVarPT Row";
        TP: TestPage "PAG ModVarPT Types";
    begin
        Initialize();
        InsertRow(Row);
        TP.OpenEdit();
        Observer.Observe('open', Log.Take());
        TP.FlagCtl.SetValue(true);
        Observer.Observe('flag', Log.Take());
        TP.CountCtl.SetValue(7);
        Observer.Observe('count', Log.Take());
        Observer.Observe('count value', TP.CountCtl.Value());
        TP.AmountCtl.SetValue(2.5);
        Observer.Observe('amount', Log.Take());
        TP.DayCtl.SetValue(DMY2Date(3, 2, 2025));
        Observer.Observe('day', Log.Take());
        TP.CodeCtl.SetValue('ab');
        Observer.Observe('code', Log.Take());
        Observer.Observe('code value', TP.CodeCtl.Value());
        TP.OptCtl.SetValue('Beta');
        Observer.Observe('option', Log.Take());
        Observer.Observe('option value', TP.OptCtl.Value());
        TP.PlainCtl.SetValue(Enum::"XA ModVarPT Period"::Week);
        Observer.Observe('plain', Log.Take());
        Observer.Observe('plain value', TP.PlainCtl.Value());
        TP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Expect('open', '');
        Observer.Expect('flag', 'ext.before.FlagCtl(Yes);page.FlagCtl(Yes);ext.after.FlagCtl(Yes);');
        Observer.Expect('count', 'ext.before.CountCtl(7);page.CountCtl(7);ext.after.CountCtl(7);');
        Observer.Expect('count value', '7');
        Observer.Expect('amount', 'ext.before.AmountCtl(2.5);page.AmountCtl(2.5);ext.after.AmountCtl(2.5);');
        Observer.Expect('day', 'ext.before.DayCtl(02/03/25);page.DayCtl(02/03/25);ext.after.DayCtl(02/03/25);');
        Observer.Expect('code', 'ext.before.CodeCtl(AB);page.CodeCtl(AB);ext.after.CodeCtl(AB);');
        Observer.Expect('code value', 'AB');
        Observer.Expect('option', 'ext.before.OptCtl(Beta);page.OptCtl(Beta);ext.after.OptCtl(Beta);');
        Observer.Expect('option value', 'Beta');
        Observer.Expect('plain', 'ext.before.PlainCtl;page.PlainCtl(Week);ext.after.PlainCtl;');
        Observer.Expect('plain value', 'Week');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // ---- The same SetValue after Editable() and Visible() reads of a control bound to a page variable (al-runner issue 10254:
    // the tests of an app that extends Work Center Load read a control's Editable() or Visible() before they set PeriodType).
    // Each cell is a cell above with the reads added; the reads run no trigger. ----

    // The Boolean a TestField method answered, independent of the session's language.
    local procedure ReadAnswer(Value: Boolean): Text
    begin
        if Value then
            exit('true');
        exit('false');
    end;

    // ---- The ListPlus page of this app, OpenEdit: one read before the SetValue ----

    [Test]
    procedure ModifyVariableControl_AfterReads_ListPlus_OpenEdit_EditableOfOtherControl()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPT ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        LP.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('note editable', ReadAnswer(LP.Note.Editable()));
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
    procedure ModifyVariableControl_AfterReads_ListPlus_OpenEdit_VisibleOfOtherControl()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPT ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        LP.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('note visible', ReadAnswer(LP.Note.Visible()));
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
    procedure ModifyVariableControl_AfterReads_ListPlus_OpenEdit_EditableOfSameControl()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPT ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        LP.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('viewby editable', ReadAnswer(LP.ViewBy.Editable()));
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
    procedure ModifyVariableControl_AfterReads_ListPlus_OpenEdit_VisibleOfSameControl()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPT ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        LP.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('viewby visible', ReadAnswer(LP.ViewBy.Visible()));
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
    procedure ModifyVariableControl_AfterReads_ListPlus_OpenEdit_ReadsBetweenTwoSets()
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
        Observer.Observe('note editable', ReadAnswer(LP.Note.Editable()));
        Observer.Observe('note visible', ReadAnswer(LP.Note.Visible()));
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
    procedure ModifyVariableControl_AfterReads_ListPlus_OpenEdit_TextControlWithoutOwnTrigger()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPT ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        LP.OpenEdit();
        Log.Take();
        Observer.Observe('viewby editable', ReadAnswer(LP.ViewBy.Editable()));
        Observer.Observe('viewby visible', ReadAnswer(LP.ViewBy.Visible()));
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
    procedure ModifyVariableControl_AfterReads_ListPlus_OpenView()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPT ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        LP.OpenView();
        Observer.Observe('open', Log.Take());
        Observer.Observe('note editable', ReadAnswer(LP.Note.Editable()));
        Observer.Observe('note visible', ReadAnswer(LP.Note.Visible()));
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
    procedure ModifyVariableControl_AfterReads_ListPlus_OpenNew()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPT ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        LP.OpenNew();
        Observer.Observe('open', Log.Take());
        Observer.Observe('note editable', ReadAnswer(LP.Note.Editable()));
        Observer.Observe('note visible', ReadAnswer(LP.Note.Visible()));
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
    procedure ModifyVariableControl_AfterReads_ListPlus_OpenEditNoRow()
    var
        LP: TestPage "PAG ModVarPT ListPlus";
    begin
        Initialize();
        LP.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('note editable', ReadAnswer(LP.Note.Editable()));
        Observer.Observe('note visible', ReadAnswer(LP.Note.Visible()));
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
    procedure ModifyVariableControl_AfterReads_ListPlus_TrapRunWithRecord()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPT ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        LP.Trap();
        Page.Run(Page::"PAG ModVarPT ListPlus", Row);
        Observer.Observe('open', Log.Take());
        Observer.Observe('note editable', ReadAnswer(LP.Note.Editable()));
        Observer.Observe('note visible', ReadAnswer(LP.Note.Visible()));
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
    [HandlerFunctions('ReadsListPlusPageHandler')]
    procedure ModifyVariableControl_AfterReads_ListPlus_PageHandlerRunWithRecord()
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
    [HandlerFunctions('ReadsListPlusModalHandler')]
    procedure ModifyVariableControl_AfterReads_ListPlus_ModalHandlerRunModalWithRecord()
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
    [HandlerFunctions('ReadsListPlusModalHandler')]
    procedure ModifyVariableControl_AfterReads_ListPlus_ModalHandlerRunModalWithoutRecord()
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
    procedure ModifyVariableControl_AfterReads_XAppListPlus_OpenEdit()
    var
        Row: Record "XA ModVarPT Row";
        XP: TestPage "XA ModVarPT ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        XP.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('note editable', ReadAnswer(XP.Note.Editable()));
        Observer.Observe('note visible', ReadAnswer(XP.Note.Visible()));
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
    [HandlerFunctions('ReadsXAppListPlusModalHandler')]
    procedure ModifyVariableControl_AfterReads_XAppListPlus_ModalHandlerRunModalWithRecord()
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
    procedure ModifyVariableControl_AfterReads_List_OpenEdit()
    var
        Row: Record "XA ModVarPT Row";
        P: TestPage "PAG ModVarPT List";
    begin
        Initialize();
        InsertRow(Row);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('viewby editable', ReadAnswer(P.ViewBy.Editable()));
        Observer.Observe('viewby visible', ReadAnswer(P.ViewBy.Visible()));
        P.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', P.ViewBy.Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        ExpectAfterReadsOtherPageType();
    end;

    [Test]
    procedure ModifyVariableControl_AfterReads_Document_OpenEdit()
    var
        Row: Record "XA ModVarPT Row";
        P: TestPage "PAG ModVarPT Document";
    begin
        Initialize();
        InsertRow(Row);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('viewby editable', ReadAnswer(P.ViewBy.Editable()));
        Observer.Observe('viewby visible', ReadAnswer(P.ViewBy.Visible()));
        P.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', P.ViewBy.Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        ExpectAfterReadsOtherPageType();
    end;

    [Test]
    procedure ModifyVariableControl_AfterReads_Worksheet_OpenEdit()
    var
        Row: Record "XA ModVarPT Row";
        P: TestPage "PAG ModVarPT Worksheet";
    begin
        Initialize();
        InsertRow(Row);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('viewby editable', ReadAnswer(P.ViewBy.Editable()));
        Observer.Observe('viewby visible', ReadAnswer(P.ViewBy.Visible()));
        P.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', P.ViewBy.Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        ExpectAfterReadsOtherPageType();
    end;

    [Test]
    procedure ModifyVariableControl_AfterReads_NavigatePage_OpenEdit()
    var
        Row: Record "XA ModVarPT Row";
        P: TestPage "PAG ModVarPT Navigate";
    begin
        Initialize();
        InsertRow(Row);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('viewby editable', ReadAnswer(P.ViewBy.Editable()));
        Observer.Observe('viewby visible', ReadAnswer(P.ViewBy.Visible()));
        P.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', P.ViewBy.Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        ExpectAfterReadsOtherPageType();
    end;

    [Test]
    procedure ModifyVariableControl_AfterReads_ConfirmationDialog_OpenEdit()
    var
        Row: Record "XA ModVarPT Row";
        P: TestPage "PAG ModVarPT Confirm";
    begin
        Initialize();
        InsertRow(Row);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('viewby editable', ReadAnswer(P.ViewBy.Editable()));
        Observer.Observe('viewby visible', ReadAnswer(P.ViewBy.Visible()));
        P.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', P.ViewBy.Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        ExpectAfterReadsOtherPageType();
    end;

    [Test]
    procedure ModifyVariableControl_AfterReads_StandardDialogWithSource_OpenEdit()
    var
        Row: Record "XA ModVarPT Row";
        P: TestPage "PAG ModVarPT Dialog";
    begin
        Initialize();
        InsertRow(Row);
        P.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('viewby editable', ReadAnswer(P.ViewBy.Editable()));
        Observer.Observe('viewby visible', ReadAnswer(P.ViewBy.Visible()));
        P.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', P.ViewBy.Value());
        P.Close();
        Observer.Observe('close', Log.Take());
        ExpectAfterReadsOtherPageType();
    end;

    // ---- A Card, run under a handler ----

    [Test]
    [HandlerFunctions('ReadsCardPageHandler')]
    procedure ModifyVariableControl_AfterReads_Card_PageHandlerRunWithRecord()
    var
        Row: Record "XA ModVarPT Row";
    begin
        Initialize();
        InsertRow(Row);
        Page.Run(Page::"PAG ModVarPT Card", Row);
        Observer.Observe('close', Log.Take());
        ExpectAfterReadsOtherPageType();
    end;

    [Test]
    [HandlerFunctions('ReadsCardModalHandler')]
    procedure ModifyVariableControl_AfterReads_Card_ModalHandlerRunModalWithRecord()
    var
        Row: Record "XA ModVarPT Row";
    begin
        Initialize();
        InsertRow(Row);
        Page.RunModal(Page::"PAG ModVarPT Card", Row);
        Observer.Observe('close', Log.Take());
        ExpectAfterReadsOtherPageType();
    end;

    // ---- The control types page, OpenEdit: Editable() and Visible() of each control before it is set ----

    [Test]
    procedure ModifyVariableControl_AfterReads_ListPlus_OpenEdit_ControlTypes()
    var
        Row: Record "XA ModVarPT Row";
        TP: TestPage "PAG ModVarPT Types";
    begin
        Initialize();
        InsertRow(Row);
        TP.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('flag reads', ReadAnswer(TP.FlagCtl.Editable()) + ReadAnswer(TP.FlagCtl.Visible()));
        TP.FlagCtl.SetValue(true);
        Observer.Observe('flag', Log.Take());
        Observer.Observe('count reads', ReadAnswer(TP.CountCtl.Editable()) + ReadAnswer(TP.CountCtl.Visible()));
        TP.CountCtl.SetValue(7);
        Observer.Observe('count', Log.Take());
        Observer.Observe('amount reads', ReadAnswer(TP.AmountCtl.Editable()) + ReadAnswer(TP.AmountCtl.Visible()));
        TP.AmountCtl.SetValue(2.5);
        Observer.Observe('amount', Log.Take());
        Observer.Observe('day reads', ReadAnswer(TP.DayCtl.Editable()) + ReadAnswer(TP.DayCtl.Visible()));
        TP.DayCtl.SetValue(DMY2Date(3, 2, 2025));
        Observer.Observe('day', Log.Take());
        Observer.Observe('code reads', ReadAnswer(TP.CodeCtl.Editable()) + ReadAnswer(TP.CodeCtl.Visible()));
        TP.CodeCtl.SetValue('ab');
        Observer.Observe('code', Log.Take());
        Observer.Observe('option reads', ReadAnswer(TP.OptCtl.Editable()) + ReadAnswer(TP.OptCtl.Visible()));
        TP.OptCtl.SetValue('Beta');
        Observer.Observe('option', Log.Take());
        Observer.Observe('plain reads', ReadAnswer(TP.PlainCtl.Editable()) + ReadAnswer(TP.PlainCtl.Visible()));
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

    // ---- Reads of a control whose Editable or Visible is set, on the page or by the extension's modify(), as the reported
    // extension of Work Center Load sets Editable on AmountType (page 77672, its extension 77673, OpenEdit) ----

    // Editable = false on the page.
    [Test]
    procedure ModifyVariableControl_AfterReads_Props_EditableFalseOnPage()
    var
        Row: Record "XA ModVarPT Row";
        PP: TestPage "PAG ModVarPT Props";
        Answer: Boolean;
        Obs: Text;
    begin
        Initialize();
        InsertRow(Row);
        PP.OpenEdit();
        Obs := 'open=' + Log.Take();
        asserterror begin
            Answer := PP.LockedNote.Editable();
            Error('read ok');
        end;
        if GetLastErrorText() = 'read ok' then
            Obs += ' read=' + ReadAnswer(Answer)
        else
            Obs += ' readerr=' + GetLastErrorText() + '/' + GetLastErrorCode();
        Obs += ' after=' + Log.Take();
        asserterror begin
            PP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
            Error('set ok');
        end;
        Obs += ' set=' + GetLastErrorText() + '/' + Log.Take() + ' value=' + PP.ViewBy.Value();
        PP.Close();
        Obs += ' close=' + Log.Take();
        Error('OBS %1', Obs);
    end;

    // Editable = a page variable that OnOpenPage sets to false.
    [Test]
    procedure ModifyVariableControl_AfterReads_Props_EditableVariableSetInOnOpenPage()
    var
        Row: Record "XA ModVarPT Row";
        PP: TestPage "PAG ModVarPT Props";
        Answer: Boolean;
        Obs: Text;
    begin
        Initialize();
        InsertRow(Row);
        PP.OpenEdit();
        Obs := 'open=' + Log.Take();
        asserterror begin
            Answer := PP.GatedNote.Editable();
            Error('read ok');
        end;
        if GetLastErrorText() = 'read ok' then
            Obs += ' read=' + ReadAnswer(Answer)
        else
            Obs += ' readerr=' + GetLastErrorText() + '/' + GetLastErrorCode();
        Obs += ' after=' + Log.Take();
        asserterror begin
            PP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
            Error('set ok');
        end;
        Obs += ' set=' + GetLastErrorText() + '/' + Log.Take() + ' value=' + PP.ViewBy.Value();
        PP.Close();
        Obs += ' close=' + Log.Take();
        Error('OBS %1', Obs);
    end;

    // Editable = false from the extension's modify().
    [Test]
    procedure ModifyVariableControl_AfterReads_Props_EditableFalseFromModify()
    var
        Row: Record "XA ModVarPT Row";
        PP: TestPage "PAG ModVarPT Props";
        Answer: Boolean;
        Obs: Text;
    begin
        Initialize();
        InsertRow(Row);
        PP.OpenEdit();
        Obs := 'open=' + Log.Take();
        asserterror begin
            Answer := PP.ExtLockedNote.Editable();
            Error('read ok');
        end;
        if GetLastErrorText() = 'read ok' then
            Obs += ' read=' + ReadAnswer(Answer)
        else
            Obs += ' readerr=' + GetLastErrorText() + '/' + GetLastErrorCode();
        Obs += ' after=' + Log.Take();
        asserterror begin
            PP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
            Error('set ok');
        end;
        Obs += ' set=' + GetLastErrorText() + '/' + Log.Take() + ' value=' + PP.ViewBy.Value();
        PP.Close();
        Obs += ' close=' + Log.Take();
        Error('OBS %1', Obs);
    end;

    // Editable = ViewBy = ViewBy::Week from the extension's modify(); ViewBy holds Day.
    [Test]
    procedure ModifyVariableControl_AfterReads_Props_EditableExpressionFromModify()
    var
        Row: Record "XA ModVarPT Row";
        PP: TestPage "PAG ModVarPT Props";
        Answer: Boolean;
        Obs: Text;
    begin
        Initialize();
        InsertRow(Row);
        PP.OpenEdit();
        Obs := 'open=' + Log.Take();
        asserterror begin
            Answer := PP.ExtExprNote.Editable();
            Error('read ok');
        end;
        if GetLastErrorText() = 'read ok' then
            Obs += ' read=' + ReadAnswer(Answer)
        else
            Obs += ' readerr=' + GetLastErrorText() + '/' + GetLastErrorCode();
        Obs += ' after=' + Log.Take();
        asserterror begin
            PP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
            Error('set ok');
        end;
        Obs += ' set=' + GetLastErrorText() + '/' + Log.Take() + ' value=' + PP.ViewBy.Value();
        PP.Close();
        Obs += ' close=' + Log.Take();
        Error('OBS %1', Obs);
    end;

    // Visible = false on the page.
    [Test]
    procedure ModifyVariableControl_AfterReads_Props_VisibleFalseOnPage()
    var
        Row: Record "XA ModVarPT Row";
        PP: TestPage "PAG ModVarPT Props";
        Answer: Boolean;
        Obs: Text;
    begin
        Initialize();
        InsertRow(Row);
        PP.OpenEdit();
        Obs := 'open=' + Log.Take();
        asserterror begin
            Answer := PP.HiddenNote.Visible();
            Error('read ok');
        end;
        if GetLastErrorText() = 'read ok' then
            Obs += ' read=' + ReadAnswer(Answer)
        else
            Obs += ' readerr=' + GetLastErrorText() + '/' + GetLastErrorCode();
        Obs += ' after=' + Log.Take();
        asserterror begin
            PP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
            Error('set ok');
        end;
        Obs += ' set=' + GetLastErrorText() + '/' + Log.Take() + ' value=' + PP.ViewBy.Value();
        PP.Close();
        Obs += ' close=' + Log.Take();
        Error('OBS %1', Obs);
    end;

    // Visible = a variable of the extension, false, from the extension's modify().
    [Test]
    procedure ModifyVariableControl_AfterReads_Props_VisibleVariableFromModify()
    var
        Row: Record "XA ModVarPT Row";
        PP: TestPage "PAG ModVarPT Props";
        Answer: Boolean;
        Obs: Text;
    begin
        Initialize();
        InsertRow(Row);
        PP.OpenEdit();
        Obs := 'open=' + Log.Take();
        asserterror begin
            Answer := PP.ExtHiddenNote.Visible();
            Error('read ok');
        end;
        if GetLastErrorText() = 'read ok' then
            Obs += ' read=' + ReadAnswer(Answer)
        else
            Obs += ' readerr=' + GetLastErrorText() + '/' + GetLastErrorCode();
        Obs += ' after=' + Log.Take();
        asserterror begin
            PP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
            Error('set ok');
        end;
        Obs += ' set=' + GetLastErrorText() + '/' + Log.Take() + ' value=' + PP.ViewBy.Value();
        PP.Close();
        Obs += ' close=' + Log.Take();
        Error('OBS %1', Obs);
    end;

    // What every cell of page 77672 observes: the read answers false and runs no trigger; the SetValue runs the triggers it runs
    // without the read.
    local procedure ExpectAfterPropertyRead()
    begin
        Observer.Expect('open', 'page.OnOpenPage;');
        Observer.Expect('read', 'false');
        Observer.Expect('after read', '');
        Observer.Expect('set month', 'ext.before.ViewBy(Month);page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // The control that is set has Editable = false from the extension's modify() (page 77674, its extension 77675, OpenEdit).
    [Test]
    procedure ModifyVariableControl_AfterReads_EditableFalseFromModifyOnTheControlSet()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "PAG ModVarPT Locked";
        Obs: Text;
    begin
        Initialize();
        InsertRow(Row);
        LP.OpenEdit();
        Obs := 'open=' + Log.Take();
        Obs += ' read=' + ReadAnswer(LP.ViewBy.Editable()) + ' after=' + Log.Take();
        asserterror begin
            LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
            Error('set ok');
        end;
        Obs += ' set=' + GetLastErrorText() + '/' + GetLastErrorCode() + '/' + Log.Take() + ' value=' + LP.ViewBy.Value();
        LP.Close();
        Obs += ' close=' + Log.Take();
        Error('OBS %1', Obs);
    end;

    // What the cells of the other page types and the Card observe.
    local procedure ExpectAfterReadsOtherPageType()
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
    procedure ReadsListPlusPageHandler(var LP: TestPage "PAG ModVarPT ListPlus")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('note editable', ReadAnswer(LP.Note.Editable()));
        Observer.Observe('note visible', ReadAnswer(LP.Note.Visible()));
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
    end;

    [ModalPageHandler]
    procedure ReadsListPlusModalHandler(var LP: TestPage "PAG ModVarPT ListPlus")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('note editable', ReadAnswer(LP.Note.Editable()));
        Observer.Observe('note visible', ReadAnswer(LP.Note.Visible()));
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', LP.ViewBy.Value());
    end;

    [ModalPageHandler]
    procedure ReadsXAppListPlusModalHandler(var XP: TestPage "XA ModVarPT ListPlus")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('note editable', ReadAnswer(XP.Note.Editable()));
        Observer.Observe('note visible', ReadAnswer(XP.Note.Visible()));
        XP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', XP.ViewBy.Value());
    end;

    [PageHandler]
    procedure ReadsCardPageHandler(var P: TestPage "PAG ModVarPT Card")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('viewby editable', ReadAnswer(P.ViewBy.Editable()));
        Observer.Observe('viewby visible', ReadAnswer(P.ViewBy.Visible()));
        P.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', P.ViewBy.Value());
    end;

    [ModalPageHandler]
    procedure ReadsCardModalHandler(var P: TestPage "PAG ModVarPT Card")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('viewby editable', ReadAnswer(P.ViewBy.Editable()));
        Observer.Observe('viewby visible', ReadAnswer(P.ViewBy.Visible()));
        P.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('value month', P.ViewBy.Value());
    end;
}

// The control types of ModifyVariableControl_ListPlus_OpenEdit_ControlTypes_BeforePageAfter.
page 77670 "PAG ModVarPT Types"
{
    PageType = ListPlus;
    SourceTable = "XA ModVarPT Row";
    UsageCategory = None;
    Caption = 'PAG ModVarPT Types';

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(FlagCtl; FlagValue)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('page.FlagCtl(' + Format(FlagValue) + ')');
                    end;
                }
                field(CountCtl; CountValue)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('page.CountCtl(' + Format(CountValue) + ')');
                    end;
                }
                field(AmountCtl; AmountValue)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('page.AmountCtl(' + Format(AmountValue) + ')');
                    end;
                }
                field(DayCtl; DayValue)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('page.DayCtl(' + Format(DayValue) + ')');
                    end;
                }
                field(CodeCtl; CodeValue)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('page.CodeCtl(' + CodeValue + ')');
                    end;
                }
                field(OptCtl; OptValue)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('page.OptCtl(' + Format(OptValue) + ')');
                    end;
                }
                field(PlainCtl; PlainViewBy)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('page.PlainCtl(' + Format(PlainViewBy) + ')');
                    end;
                }
            }
        }
    }

    var
        Log: Codeunit "XA ModVarPT Log";
        PlainViewBy: Enum "XA ModVarPT Period";

    protected var
        FlagValue: Boolean;
        CountValue: Integer;
        AmountValue: Decimal;
        DayValue: Date;
        CodeValue: Code[20];
        OptValue: Option Alpha,Beta,Gamma;
}

pageextension 77671 "PAG ModVarPT Types Ext" extends "PAG ModVarPT Types"
{
    layout
    {
        modify(FlagCtl)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('ext.before.FlagCtl(' + Format(FlagValue) + ')');
            end;

            trigger OnAfterValidate()
            begin
                Log.Add('ext.after.FlagCtl(' + Format(FlagValue) + ')');
            end;
        }
        modify(CountCtl)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('ext.before.CountCtl(' + Format(CountValue) + ')');
            end;

            trigger OnAfterValidate()
            begin
                Log.Add('ext.after.CountCtl(' + Format(CountValue) + ')');
            end;
        }
        modify(AmountCtl)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('ext.before.AmountCtl(' + Format(AmountValue) + ')');
            end;

            trigger OnAfterValidate()
            begin
                Log.Add('ext.after.AmountCtl(' + Format(AmountValue) + ')');
            end;
        }
        modify(DayCtl)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('ext.before.DayCtl(' + Format(DayValue) + ')');
            end;

            trigger OnAfterValidate()
            begin
                Log.Add('ext.after.DayCtl(' + Format(DayValue) + ')');
            end;
        }
        modify(CodeCtl)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('ext.before.CodeCtl(' + CodeValue + ')');
            end;

            trigger OnAfterValidate()
            begin
                Log.Add('ext.after.CodeCtl(' + CodeValue + ')');
            end;
        }
        modify(OptCtl)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('ext.before.OptCtl(' + Format(OptValue) + ')');
            end;

            trigger OnAfterValidate()
            begin
                Log.Add('ext.after.OptCtl(' + Format(OptValue) + ')');
            end;
        }
        modify(PlainCtl)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('ext.before.PlainCtl');
            end;

            trigger OnAfterValidate()
            begin
                Log.Add('ext.after.PlainCtl');
            end;
        }
    }

    var
        Log: Codeunit "XA ModVarPT Log";
}

// The page of the ModifyVariableControl_AfterReads_Props_* cells: ViewBy as on page 77651, and one control bound to a page
// variable for each way the cells give a control Editable or Visible. Extension 77673 sets the rest.
page 77672 "PAG ModVarPT Props"
{
    PageType = ListPlus;
    SourceTable = "XA ModVarPT Row";
    UsageCategory = None;
    Caption = 'PAG ModVarPT Props';

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(ViewBy; ViewBy)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('page.ViewBy(' + Format(ViewBy) + ')');
                    end;
                }
                field(LockedNote; LockedText)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field(GatedNote; GatedText)
                {
                    ApplicationArea = All;
                    Editable = GatedEditable;
                }
                field(ExtLockedNote; ExtLockedText)
                {
                    ApplicationArea = All;
                }
                field(ExtExprNote; ExtExprText)
                {
                    ApplicationArea = All;
                }
                field(HiddenNote; HiddenText)
                {
                    ApplicationArea = All;
                    Visible = false;
                }
                field(ExtHiddenNote; ExtHiddenText)
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        GatedEditable := false;
        Log.Add('page.OnOpenPage');
    end;

    var
        Log: Codeunit "XA ModVarPT Log";
        GatedEditable: Boolean;

    protected var
        ViewBy: Enum "XA ModVarPT Period";
        LockedText: Text;
        GatedText: Text;
        ExtLockedText: Text;
        ExtExprText: Text;
        HiddenText: Text;
        ExtHiddenText: Text;
}

pageextension 77673 "PAG ModVarPT Props Ext" extends "PAG ModVarPT Props"
{
    layout
    {
        modify(ViewBy)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('ext.before.ViewBy(' + Format(ViewBy) + ')');
            end;

            trigger OnAfterValidate()
            begin
                Log.Add('ext.after.ViewBy(' + Format(ViewBy) + ')');
            end;
        }
        modify(ExtLockedNote)
        {
            Editable = false;
        }
        modify(ExtExprNote)
        {
            Editable = ViewBy = ViewBy::Week;
        }
        modify(ExtHiddenNote)
        {
            Visible = ShowExtHidden;
        }
    }

    var
        Log: Codeunit "XA ModVarPT Log";
        ShowExtHidden: Boolean;
}

// The page of ModifyVariableControl_AfterReads_EditableFalseFromModifyOnTheControlSet: ViewBy as on page 77651; extension 77675
// makes it not editable and wraps its validate.
page 77674 "PAG ModVarPT Locked"
{
    PageType = ListPlus;
    SourceTable = "XA ModVarPT Row";
    UsageCategory = None;
    Caption = 'PAG ModVarPT Locked';

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(ViewBy; ViewBy)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('page.ViewBy(' + Format(ViewBy) + ')');
                    end;
                }
            }
        }
    }

    var
        Log: Codeunit "XA ModVarPT Log";

    protected var
        ViewBy: Enum "XA ModVarPT Period";
}

pageextension 77675 "PAG ModVarPT Locked Ext" extends "PAG ModVarPT Locked"
{
    layout
    {
        modify(ViewBy)
        {
            Editable = false;

            trigger OnBeforeValidate()
            begin
                Log.Add('ext.before.ViewBy(' + Format(ViewBy) + ')');
            end;

            trigger OnAfterValidate()
            begin
                Log.Add('ext.after.ViewBy(' + Format(ViewBy) + ')');
            end;
        }
    }

    var
        Log: Codeunit "XA ModVarPT Log";
}
