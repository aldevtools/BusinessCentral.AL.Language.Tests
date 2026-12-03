// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-openedit-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own table 78925, pages 78926-78945, page extension 78946, codeunit 78947, reports 78927 and 78948,
//   tests 78950-78956; LT RPO Dep Preview (78999) and LT RPO Dep Row (78998) in the internals fixture app
// Probe (al-runner PR 9774, review findings): where a ReportPreview page opens on BC 27 and 28, and what the test sees after it.
//   Continues the measurement in GetFieldByControlId.al (ReportPreview_GetFieldMissingId, page 97741). Local BC 27.5, 28.5 and 29.0
//   agreed with a standalone app before this file was written; every literal below is what BC produced.
//   Facts:
//   - BC 27 and 28: every TestPage open (OpenEdit, OpenView, OpenNew) of a ReportPreview page raises 'The identifier
//     ''ReportLayoutFormat'' could not be found.' with GetLastErrorCode 'Expression'. The layout (two groups, three fields, a
//     repeater, a part, actions), the rows in the table (0, 1, 3), SourceTableTemporary, SourceTableView, Editable = false,
//     InsertAllowed = false, OnOpenPage, OnInit, a field OnValidate, no source table, a page extension, an OnOpenPageEvent subscriber
//     and a page declared in a dependency app do not change it. Trap + Page.Run raises the same; so does OpenEdit of a Card that has
//     the ReportPreview page as a part. BC 29 opens all of them.
//   - After the raised open the TestPage is not open: Close and a field read raise 'The TestPage is not open.'
//     (TestPageNotOpened); a second OpenEdit raises the ReportLayoutFormat error again; another page opens normally.
//   - BC 29: OpenNew of the InsertAllowed = false page and of the page without a source table raise ClientInsertDenied.
//     OpenEdit of the Card with the ReportPreview part raises: 'Server page is not open.' (NSFormNotOpened) when asserterror
//     wraps the OpenEdit itself, 'Server page is already open.' (FormAlreadyOpened) when the OpenEdit is in a procedure that
//     asserterror calls. The temporary-source page opens without rows.
//   - Page.Run without Trap raises 'Unhandled UI: Page <id>' (MissingUIHandler) on every version.
//   - Page.RunModal of a ReportPreview page is handled as a request page: without a handler it raises
//     'Unhandled UI: RequestPage <id>' on every version. A RequestPageHandler whose report has the same id as the page takes it:
//     on BC 29 the handler runs once and RunModal returns Cancel; on BC 27 and 28 RunModal raises the ReportLayoutFormat error before
//     the handler runs, and the test still passes (the handler counts as used). A RequestPageHandler of a report with another id is
//     not used. ReportProcessingOnly and Card pages of the same shape open on every version.
// BC versions: 27, 28, 29

table 78925 "LT RPO Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "No."; Integer) { }
        field(2; Name; Text[50]) { }
        field(3; Note; Text[50]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

page 78926 "LT RPO Sub"
{
    PageType = ListPart;
    SourceTable = "LT RPO Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

// The shape of page 97741: one group with one field.
page 78927 "LT RPO Pinned"
{
    PageType = ReportPreview;
    SourceTable = "LT RPO Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

// Two groups.
page 78928 "LT RPO Two Groups"
{
    PageType = ReportPreview;
    SourceTable = "LT RPO Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            group(Second)
            {
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }
}

// Three fields.
page 78929 "LT RPO Three Fields"
{
    PageType = ReportPreview;
    SourceTable = "LT RPO Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }
}

// A repeater instead of a group.
page 78930 "LT RPO Repeater"
{
    PageType = ReportPreview;
    SourceTable = "LT RPO Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

// A group and a part.
page 78931 "LT RPO Part"
{
    PageType = ReportPreview;
    SourceTable = "LT RPO Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Sub; "LT RPO Sub") { ApplicationArea = All; }
        }
    }
}

// An action.
page 78932 "LT RPO Actions"
{
    PageType = ReportPreview;
    SourceTable = "LT RPO Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(DoIt)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
        }
    }
}

// A temporary source table.
page 78933 "LT RPO Temporary"
{
    PageType = ReportPreview;
    SourceTable = "LT RPO Row";
    ApplicationArea = All;
    UsageCategory = None;
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

// A SourceTableView.
page 78934 "LT RPO Table View"
{
    PageType = ReportPreview;
    SourceTable = "LT RPO Row";
    ApplicationArea = All;
    UsageCategory = None;
    SourceTableView = sorting("No.") where("No." = filter(> 0));

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

// Editable = false.
page 78935 "LT RPO Not Editable"
{
    PageType = ReportPreview;
    SourceTable = "LT RPO Row";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

// InsertAllowed = false.
page 78936 "LT RPO No Insert"
{
    PageType = ReportPreview;
    SourceTable = "LT RPO Row";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

// An OnOpenPage trigger.
page 78937 "LT RPO On Open"
{
    PageType = ReportPreview;
    SourceTable = "LT RPO Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Opened := true;
    end;

    var
        Opened: Boolean;
}

// An OnInit trigger.
page 78938 "LT RPO On Init"
{
    PageType = ReportPreview;
    SourceTable = "LT RPO Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInit()
    begin
        Inited := true;
    end;

    var
        Inited: Boolean;
}

// A field with an OnValidate trigger.
page 78939 "LT RPO On Validate"
{
    PageType = ReportPreview;
    SourceTable = "LT RPO Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Note := 'v';
                    end;
                }
            }
        }
    }
}

// No source table.
page 78940 "LT RPO No Source"
{
    PageType = ReportPreview;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Name; NameText) { ApplicationArea = All; }
            }
        }
    }

    var
        NameText: Text;
}

// Extended by page extension 78946.
page 78941 "LT RPO Extended"
{
    PageType = ReportPreview;
    SourceTable = "LT RPO Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

// Its OnOpenPageEvent has a subscriber (codeunit 78947).
page 78942 "LT RPO Subscribed"
{
    PageType = ReportPreview;
    SourceTable = "LT RPO Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

// A Card of the same shape.
page 78943 "LT RPO Card"
{
    PageType = Card;
    SourceTable = "LT RPO Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

// A ReportProcessingOnly page of the same shape.
page 78944 "LT RPO Processing Only"
{
    PageType = ReportProcessingOnly;
    SourceTable = "LT RPO Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

// A Card with the ReportPreview page as a part.
page 78945 "LT RPO Host Card"
{
    PageType = Card;
    SourceTable = "LT RPO Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
            part(Preview; "LT RPO Pinned") { ApplicationArea = All; }
        }
    }
}

pageextension 78946 "LT RPO Ext" extends "LT RPO Extended"
{
    layout
    {
        addlast(General)
        {
            field(Note; Rec.Note) { ApplicationArea = All; }
        }
    }
}

codeunit 78947 "LT RPO Subscriber"
{
    [EventSubscriber(ObjectType::Page, Page::"LT RPO Subscribed", 'OnOpenPageEvent', '', false, false)]
    local procedure OnOpen()
    begin
    end;
}

// Same id as page 78927: its request page handler takes Page.RunModal of that page.
report 78927 "LT RPO Same Id Report"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "LT RPO Row") { }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options) { }
            }
        }
    }
}

report 78948 "LT RPO Other Id Report"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "LT RPO Row") { }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options) { }
            }
        }
    }
}

codeunit 78950 "LT RPO Open Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Pinned_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Pinned";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenEdit();
        Observer.ObserveError('open');
#else
        Pg.OpenEdit();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Pinned_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Pinned";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenView();
        Observer.ObserveError('open');
#else
        Pg.OpenView();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Pinned_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Pinned";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenNew();
        Observer.ObserveError('open');
#else
        Pg.OpenNew();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', '');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure TwoGroups_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Two Groups";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenEdit();
        Observer.ObserveError('open');
#else
        Pg.OpenEdit();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure TwoGroups_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Two Groups";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenView();
        Observer.ObserveError('open');
#else
        Pg.OpenView();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure TwoGroups_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Two Groups";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenNew();
        Observer.ObserveError('open');
#else
        Pg.OpenNew();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', '');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure ThreeFields_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Three Fields";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenEdit();
        Observer.ObserveError('open');
#else
        Pg.OpenEdit();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure ThreeFields_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Three Fields";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenView();
        Observer.ObserveError('open');
#else
        Pg.OpenView();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure ThreeFields_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Three Fields";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenNew();
        Observer.ObserveError('open');
#else
        Pg.OpenNew();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', '');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Repeater_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Repeater";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenEdit();
        Observer.ObserveError('open');
#else
        Pg.OpenEdit();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Repeater_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Repeater";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenView();
        Observer.ObserveError('open');
#else
        Pg.OpenView();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Repeater_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Repeater";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenNew();
        Observer.ObserveError('open');
#else
        Pg.OpenNew();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', '');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Part_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Part";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenEdit();
        Observer.ObserveError('open');
#else
        Pg.OpenEdit();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Part_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Part";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenView();
        Observer.ObserveError('open');
#else
        Pg.OpenView();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Part_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Part";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenNew();
        Observer.ObserveError('open');
#else
        Pg.OpenNew();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', '');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Actions_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Actions";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenEdit();
        Observer.ObserveError('open');
#else
        Pg.OpenEdit();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Actions_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Actions";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenView();
        Observer.ObserveError('open');
#else
        Pg.OpenView();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Actions_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Actions";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenNew();
        Observer.ObserveError('open');
#else
        Pg.OpenNew();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', '');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Temporary_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Temporary";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenEdit();
        Observer.ObserveError('open');
#else
        Pg.OpenEdit();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', '');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Temporary_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Temporary";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenView();
        Observer.ObserveError('open');
#else
        Pg.OpenView();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', '');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Temporary_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Temporary";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenNew();
        Observer.ObserveError('open');
#else
        Pg.OpenNew();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', '');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure TableView_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Table View";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenEdit();
        Observer.ObserveError('open');
#else
        Pg.OpenEdit();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure TableView_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Table View";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenView();
        Observer.ObserveError('open');
#else
        Pg.OpenView();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure TableView_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Table View";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenNew();
        Observer.ObserveError('open');
#else
        Pg.OpenNew();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', '');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure NotEditable_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Not Editable";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenEdit();
        Observer.ObserveError('open');
#else
        Pg.OpenEdit();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure NotEditable_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Not Editable";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenView();
        Observer.ObserveError('open');
#else
        Pg.OpenView();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure NotEditable_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Not Editable";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenNew();
        Observer.ObserveError('open');
#else
        Pg.OpenNew();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure NoInsert_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO No Insert";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenEdit();
        Observer.ObserveError('open');
#else
        Pg.OpenEdit();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure NoInsert_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO No Insert";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenView();
        Observer.ObserveError('open');
#else
        Pg.OpenView();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure NoInsert_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO No Insert";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenNew();
        Observer.ObserveError('open');
#else
        asserterror Pg.OpenNew();
        Observer.ObserveError('open');
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('open|text', 'Sorry, the current permissions prevented the action. (Page 78936 LT RPO No Insert Insert: AL Language Coverage Tests)');
        Observer.Expect('open|code', 'DB:ClientInsertDenied');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure OnOpenPage_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO On Open";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenEdit();
        Observer.ObserveError('open');
#else
        Pg.OpenEdit();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure OnOpenPage_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO On Open";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenView();
        Observer.ObserveError('open');
#else
        Pg.OpenView();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure OnOpenPage_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO On Open";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenNew();
        Observer.ObserveError('open');
#else
        Pg.OpenNew();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', '');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure OnInit_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO On Init";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenEdit();
        Observer.ObserveError('open');
#else
        Pg.OpenEdit();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure OnInit_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO On Init";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenView();
        Observer.ObserveError('open');
#else
        Pg.OpenView();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure OnInit_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO On Init";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenNew();
        Observer.ObserveError('open');
#else
        Pg.OpenNew();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', '');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure FieldOnValidate_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO On Validate";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenEdit();
        Observer.ObserveError('open');
#else
        Pg.OpenEdit();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure FieldOnValidate_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO On Validate";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenView();
        Observer.ObserveError('open');
#else
        Pg.OpenView();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure FieldOnValidate_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO On Validate";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenNew();
        Observer.ObserveError('open');
#else
        Pg.OpenNew();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', '');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure NoSource_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO No Source";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenEdit();
        Observer.ObserveError('open');
#else
        Pg.OpenEdit();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', '');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure NoSource_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO No Source";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenView();
        Observer.ObserveError('open');
#else
        Pg.OpenView();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', '');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure NoSource_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO No Source";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenNew();
        Observer.ObserveError('open');
#else
        asserterror Pg.OpenNew();
        Observer.ObserveError('open');
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('open|text', 'Sorry, the current permissions prevented the action. (Page 78940 LT RPO No Source Insert: AL Language Coverage Tests)');
        Observer.Expect('open|code', 'DB:ClientInsertDenied');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Extended_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Extended";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenEdit();
        Observer.ObserveError('open');
#else
        Pg.OpenEdit();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Extended_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Extended";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenView();
        Observer.ObserveError('open');
#else
        Pg.OpenView();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Extended_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Extended";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenNew();
        Observer.ObserveError('open');
#else
        Pg.OpenNew();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', '');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Subscribed_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Subscribed";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenEdit();
        Observer.ObserveError('open');
#else
        Pg.OpenEdit();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Subscribed_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Subscribed";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenView();
        Observer.ObserveError('open');
#else
        Pg.OpenView();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Subscribed_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Subscribed";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenNew();
        Observer.ObserveError('open');
#else
        Pg.OpenNew();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', '');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Card_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Card";
    begin
        Rows(1);
        Pg.OpenEdit();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
        Observer.Expect('name', 'Name1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Card";
    begin
        Rows(1);
        Pg.OpenView();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
        Observer.Expect('name', 'Name1');
        Observer.Verify();
    end;

    [Test]
    procedure Card_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Card";
    begin
        Rows(1);
        Pg.OpenNew();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
        Observer.Expect('name', '');
        Observer.Verify();
    end;

    [Test]
    procedure ProcessingOnly_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Processing Only";
    begin
        Rows(1);
        Pg.OpenEdit();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
        Observer.Expect('name', 'Name1');
        Observer.Verify();
    end;

    [Test]
    procedure ProcessingOnly_OpenView()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Processing Only";
    begin
        Rows(1);
        Pg.OpenView();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
        Observer.Expect('name', 'Name1');
        Observer.Verify();
    end;

    [Test]
    procedure ProcessingOnly_OpenNew()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Processing Only";
    begin
        Rows(1);
        Pg.OpenNew();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
        Observer.Expect('name', '');
        Observer.Verify();
    end;

    local procedure Rows(N: Integer)
    var
        Row: Record "LT RPO Row";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to N do begin
            Row.Init();
            Row."No." := I;
            Row.Name := 'Name' + Format(I);
            Row.Insert();
        end;
        Commit();
    end;
}

codeunit 78951 "LT RPO Rows Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Pinned_OpenEdit_Rows0()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Pinned";
    begin
        Rows(0);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenEdit();
        Observer.ObserveError('open');
#else
        Pg.OpenEdit();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', '');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Pinned_OpenView_Rows0()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Pinned";
    begin
        Rows(0);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenView();
        Observer.ObserveError('open');
#else
        Pg.OpenView();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', '');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Pinned_OpenNew_Rows0()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Pinned";
    begin
        Rows(0);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenNew();
        Observer.ObserveError('open');
#else
        Pg.OpenNew();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', '');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Pinned_OpenEdit_Rows3()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Pinned";
    begin
        Rows(3);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenEdit();
        Observer.ObserveError('open');
#else
        Pg.OpenEdit();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Pinned_OpenView_Rows3()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Pinned";
    begin
        Rows(3);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenView();
        Observer.ObserveError('open');
#else
        Pg.OpenView();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Pinned_OpenNew_Rows3()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Pinned";
    begin
        Rows(3);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenNew();
        Observer.ObserveError('open');
#else
        Pg.OpenNew();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', '');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Temporary_OpenEdit_Rows0()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Temporary";
    begin
        Rows(0);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenEdit();
        Observer.ObserveError('open');
#else
        Pg.OpenEdit();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', '');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Temporary_OpenView_Rows0()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Temporary";
    begin
        Rows(0);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenView();
        Observer.ObserveError('open');
#else
        Pg.OpenView();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', '');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Temporary_OpenNew_Rows0()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Temporary";
    begin
        Rows(0);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenNew();
        Observer.ObserveError('open');
#else
        Pg.OpenNew();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', '');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Temporary_OpenEdit_Rows3()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Temporary";
    begin
        Rows(3);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenEdit();
        Observer.ObserveError('open');
#else
        Pg.OpenEdit();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', '');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Temporary_OpenView_Rows3()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Temporary";
    begin
        Rows(3);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenView();
        Observer.ObserveError('open');
#else
        Pg.OpenView();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', '');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure Temporary_OpenNew_Rows3()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Temporary";
    begin
        Rows(3);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenNew();
        Observer.ObserveError('open');
#else
        Pg.OpenNew();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', '');
        Observer.Verify();
#endif
    end;

    local procedure Rows(N: Integer)
    var
        Row: Record "LT RPO Row";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to N do begin
            Row.Init();
            Row."No." := I;
            Row.Name := 'Name' + Format(I);
            Row.Insert();
        end;
        Commit();
    end;
}

codeunit 78952 "LT RPO Run Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Trap_PageRun()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Pinned";
    begin
        Rows(1);
        Pg.Trap();
#if BC27PLUS and not BC29PLUS
        asserterror Page.Run(Page::"LT RPO Pinned");
        Observer.ObserveError('run');
#else
        Page.Run(Page::"LT RPO Pinned");
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('run|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('run|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure PageRun_NoTrap()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Rows(1);
        asserterror Page.Run(Page::"LT RPO Pinned");
        Observer.ObserveError('run');
        Observer.Expect('run|text', 'Unhandled UI: Page 78927');
        Observer.Expect('run|code', 'MissingUIHandler');
        Observer.Verify();
    end;

    local procedure Rows(N: Integer)
    var
        Row: Record "LT RPO Row";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to N do begin
            Row.Init();
            Row."No." := I;
            Row.Name := 'Name' + Format(I);
            Row.Insert();
        end;
        Commit();
    end;
}

codeunit 78953 "LT RPO State Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // The error of the raised open (BC 27, 28); BC 29 opens.
    [Test]
    procedure OpenEdit_ErrorTextAndCode()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Pinned";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenEdit();
        Observer.Observe('text', GetLastErrorText());
        Observer.Observe('code', GetLastErrorCode());
#else
        Pg.OpenEdit();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure OpenEdit_ThenClose()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Pinned";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenEdit();
        ClearLastError();
        asserterror Pg.Close();
        Observer.ObserveError('close');
#else
        Pg.OpenEdit();
        Pg.Close();
        Observer.Observe('close', 'no error');
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('close|text', 'The TestPage is not open.');
        Observer.Expect('close|code', 'TestPageNotOpened');
        Observer.Verify();
#else
        Observer.Expect('close', 'no error');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure OpenEdit_ThenFieldRead()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Pinned";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenEdit();
        ClearLastError();
        asserterror ReadName(Pg);
        Observer.ObserveError('read');
#else
        Pg.OpenEdit();
        Observer.Observe('read', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('read|text', 'The TestPage is not open.');
        Observer.Expect('read|code', 'TestPageNotOpened');
        Observer.Verify();
#else
        Observer.Expect('read', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure OpenEdit_ThenSecondOpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Pinned";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenEdit();
        ClearLastError();
        asserterror Pg.OpenEdit();
        Observer.ObserveError('second');
#else
        Pg.OpenEdit();
        Pg.Close();
        Pg.OpenEdit();
        Observer.Observe('second', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('second|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('second|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('second', 'Name1');
        Observer.Verify();
#endif
    end;

    [Test]
    procedure OpenEdit_ThenOtherPageOpens()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Pinned";
        Card: TestPage "LT RPO Card";
    begin
        Rows(1);
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenEdit();
        ClearLastError();
#else
        Pg.OpenEdit();
        Pg.Close();
#endif
        Card.OpenEdit();
        Observer.Observe('card', Card.Name.Value());
        Card.Close();
        Observer.Expect('card', 'Name1');
        Observer.Verify();
    end;

    local procedure ReadName(var Pg: TestPage "LT RPO Pinned")
    var
        Value: Text;
    begin
        Value := Pg.Name.Value();
    end;

    local procedure Rows(N: Integer)
    var
        Row: Record "LT RPO Row";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to N do begin
            Row.Init();
            Row."No." := I;
            Row.Name := 'Name' + Format(I);
            Row.Insert();
        end;
        Commit();
    end;
}

codeunit 78954 "LT RPO Host Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // A Card with the ReportPreview page as a part.
    [Test]
    procedure HostCard_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Host Card";
    begin
        Rows(1);
        asserterror Pg.OpenEdit();
        Observer.ObserveError('open');
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('open|text', 'Server page is not open.');
        Observer.Expect('open|code', 'NSFormNotOpened');
        Observer.Verify();
#endif
    end;

    // The same open inside a procedure that asserterror calls.
    [Test]
    procedure HostCard_OpenEditInProcedure()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Host Card";
    begin
        Rows(1);
        asserterror OpenHost(Pg);
        Observer.ObserveError('open');
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('open|text', 'Server page is already open.');
        Observer.Expect('open|code', 'FormAlreadyOpened');
        Observer.Verify();
#endif
    end;

    local procedure OpenHost(var Pg: TestPage "LT RPO Host Card")
    begin
        Pg.OpenEdit();
        Error('opened');
    end;

    local procedure Rows(N: Integer)
    var
        Row: Record "LT RPO Row";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to N do begin
            Row.Init();
            Row."No." := I;
            Row.Name := 'Name' + Format(I);
            Row.Insert();
        end;
        Commit();
    end;
}

codeunit 78955 "LT RPO RunModal Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Calls: Integer;

    [Test]
    procedure RunModal_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Rows(1);
        asserterror Page.RunModal(Page::"LT RPO Pinned");
        Observer.ObserveError('runmodal');
        Observer.Expect('runmodal|text', 'Unhandled UI: RequestPage 78927');
        Observer.Expect('runmodal|code', 'MissingUIHandler');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SameIdHandler')]
    procedure RunModal_SameIdRequestPageHandler()
    var
        Observer: Codeunit "Probe Observer";
        Result: Action;
    begin
        Rows(1);
        Calls := 0;
#if BC27PLUS and not BC29PLUS
        asserterror Page.RunModal(Page::"LT RPO Pinned");
        Observer.ObserveError('runmodal');
#else
        Result := Page.RunModal(Page::"LT RPO Pinned");
        Observer.Observe('action', Format(Result));
#endif
        Observer.Observe('calls', Format(Calls));
#if BC27PLUS and not BC29PLUS
        Observer.Expect('runmodal|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('runmodal|code', 'Expression');
        Observer.Expect('calls', '0');
        Observer.Verify();
#else
        Observer.Expect('action', 'Cancel');
        Observer.Expect('calls', '1');
        Observer.Verify();
#endif
    end;

    // The other report's handler is not used by the page; the report's own RunModal uses it after.
    [Test]
    [HandlerFunctions('OtherIdHandler')]
    procedure RunModal_OtherIdRequestPageHandler()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Rows(1);
        Calls := 0;
        asserterror Page.RunModal(Page::"LT RPO Pinned");
        Observer.ObserveError('runmodal');
        Observer.Observe('callsAfterPage', Format(Calls));
        Report.RunModal(Report::"LT RPO Other Id Report");
        Observer.Observe('callsAfterReport', Format(Calls));
        Observer.Expect('runmodal|text', 'Unhandled UI: RequestPage 78927');
        Observer.Expect('runmodal|code', 'MissingUIHandler');
        Observer.Expect('callsAfterPage', '0');
        Observer.Expect('callsAfterReport', '1');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure SameIdHandler(var RequestPage: TestRequestPage "LT RPO Same Id Report")
    begin
        Calls += 1;
    end;

    [RequestPageHandler]
    procedure OtherIdHandler(var RequestPage: TestRequestPage "LT RPO Other Id Report")
    begin
        Calls += 1;
    end;

    local procedure Rows(N: Integer)
    var
        Row: Record "LT RPO Row";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to N do begin
            Row.Init();
            Row."No." := I;
            Row.Name := 'Name' + Format(I);
            Row.Insert();
        end;
        Commit();
    end;
}

codeunit 78956 "LT RPO Dep Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    // A ReportPreview page declared in the internals fixture app (a dependency of this app).
    [Test]
    procedure DependencyPage_OpenEdit()
    var
        Observer: Codeunit "Probe Observer";
        Pg: TestPage "LT RPO Dep Preview";
        Row: Record "LT RPO Dep Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Name := 'Dep1';
        Row.Insert();
        Commit();
#if BC27PLUS and not BC29PLUS
        asserterror Pg.OpenEdit();
        Observer.ObserveError('open');
#else
        Pg.OpenEdit();
        Observer.Observe('name', Pg.Name.Value());
        Pg.Close();
#endif
#if BC27PLUS and not BC29PLUS
        Observer.Expect('open|text', 'The identifier ''ReportLayoutFormat'' could not be found.');
        Observer.Expect('open|code', 'Expression');
        Observer.Verify();
#else
        Observer.Expect('name', 'Dep1');
        Observer.Verify();
#endif
    end;
}
