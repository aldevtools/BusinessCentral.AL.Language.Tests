// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-extension-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); from XApp A (tests/al-language-xapp-a/ModVarPTXaObjects.al): table "XA ModVarPT Row"
//   and enum "XA ModVarPT Period"; from XApp A (tests/al-language-xapp-a/ModVarLPXaObjects.al): codeunit "XA ModVarLP Log",
//   table "XA ModVarLP Line", pages "XA ModVarLP Lines", "XA ModVarLP Bare Lines", "XA ModVarLP ListPlus" and
//   "XA ModVarLP Bare ListPlus"
// local object: the page extensions' modify() triggers and properties, their parts, fields and actions, and the parts' pages
//   are under test (pages 78833, 78834 and 78837, page extensions 78830-78832); codeunit 78836 stands for the codeunit the
//   reported extensions read their flag from, and the test sets it.
// Area: OnAfterValidate in a pageextension modify() of a control bound to a page VARIABLE of a ListPlus page, set by a TestPage
//   after the test read Visible() or Editable() of a part or of a part's column, where the parts have the facts of the load pages
//   of Base Application (al-runner issue 10470, a widening of issue 10400 and of ModifyVariableControlPartReads.al): page 99000887
//   "Work Center Load" is a ListPlus page with `field(PeriodType; PeriodType)` and `field(AmountType; AmountType)` over
//   protected page variables and the ListPart MachineCenterLoadLines, page 99000888 "Work Center Load Lines", which declares
//   Editable = false, SourceTableTemporary, DeleteAllowed, InsertAllowed, LinksAllowed and SaveValues, has OnOpenPage,
//   OnFindRecord, OnNextRecord and OnAfterGetRecord, and fields with Caption, ToolTip, DecimalPlaces and OnDrillDown. Another
//   app extends the host (modify(PeriodType) with an OnAfterValidate, modify(AmountType) with `Editable = not Flag`, a ListPart
//   with `Visible = Flag`, two actions with `Visible` and `Enabled` from a Boolean, OnOpenPage, OnAfterGetRecord and OnClosePage
//   that exit while Flag is false) and the lines (modify(CapacityAvailable) with `Visible = not Flag`, two fields with
//   `Visible = Flag` after AllocatedQty, one bound to an extension variable and one to a field of Rec; OnOpenPage and
//   OnAfterGetRecord). Flag is false in the reported tests. Its ModalPageHandler, under Page.RunModal(Page::"Work Center Load", WorkCenter), reads
//   AmountType's Value() and Editable(), Visible() of the lines' added fields, of CapacityAvailable and of the extension's part,
//   then sets PeriodType.
//   Cells, the pages in XApp A and the extensions in this app (the reported apps):
//   - "XA ModVarLP ListPlus" (lines extended), OpenEdit, one read each: Visible() and Editable() of the lines' own column
//     Capacity, of the modified column Available, of the added columns ExtQty (an extension variable) and ExtLoad (a field of
//     Rec), of the lines part, of the hidden plain ListPart Chart, of the hidden ListPart CodedChart (the lines' facts) and of
//     the shown CodedShown (a copy of that page, no Visible); and all reads between two SetValues (all reads: every one of these
//     but Editable() of ExtQty).
//   - The same page on the other routes (OpenView, OpenNew, OpenEdit on an empty table, Page.Run(Id, Rec) behind TestPage.Trap
//     or under a PageHandler, Page.RunModal(Id, Rec) and Page.RunModal(Id) under a ModalPageHandler), all reads, and the rows
//     of the table after them.
//   - The same page, OpenEdit then Close with nothing between: the part triggers the open and the close run, with Flag false and
//     true.
//   - Flag true (the extensions' other way): OpenEdit, ViewAs Editable() and the actions' Visible() at the open, all reads, the
//     SetValue of ViewBy (whose OnAfterValidate shows the actions), the actions' Visible() after it; and the reported sequence.
//   - "XA ModVarLP Bare ListPlus" (lines not extended), OpenEdit, one read each: Visible() and Editable() of the column and of
//     the lines part.
//   - The reported sequence in a ModalPageHandler under Page.RunModal(Id, Rec) with a filtered record, with and without the
//     SetValue of ViewAs, then Visible() of the extension's actions and OK.
//   Each cell logs the validate triggers and, apart, every trigger of the ListParts and of the lines' extension; it asserts the
//   parts' log of the reads, of the SetValue and of the close. The part triggers the open runs are asserted in the
//   PartTriggersAtOpenAndClose cells only: the read cells take them and do not assert them (they are the open's, not the read's).
// Already pinned elsewhere: the reads of a ListPart and a CardPart that have no code (ModifyVariableControlPartReads.al), the
//   reads of the page's own variable-bound controls (ModifyVariableControlPageTypes.al).
// Skipped: Enabled(), Caption() and the value of a part's column; a column of an extension's part; a part bound by SubPageLink;
//   other page types; an error in a trigger.
// BC versions: 27-29

page 78833 "PAG ModVarLP Chart"
{
    PageType = ListPart;
    SourceTable = "XA ModVarLP Line";
    UsageCategory = None;
    Caption = 'PAG ModVarLP Chart';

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

page 78834 "PAG ModVarLP Coded Chart"
{
    Caption = 'PAG ModVarLP Coded Chart';
    DeleteAllowed = false;
    Editable = false;
    InsertAllowed = false;
    LinksAllowed = false;
    PageType = ListPart;
    SaveValues = true;
    SourceTable = "XA ModVarLP Line";
    SourceTableTemporary = true;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                ShowCaption = false;
                field("Line No."; Rec."Line No.")
                {
                    ApplicationArea = All;
                    Caption = 'Line No.';
                    ToolTip = 'The line.';
                }
                field(Capacity; Rec.Capacity)
                {
                    ApplicationArea = All;
                    Caption = 'Capacity';
                    DecimalPlaces = 0 : 5;
                    ToolTip = 'The capacity of the line.';

                    trigger OnDrillDown()
                    begin
                        Log.AddPart('coded.Capacity.OnDrillDown');
                    end;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.AddPart('coded.OnOpenPage');
        Rec.FillLines();
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Log.AddPart('coded.OnFindRecord(' + Which + ')');
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        Log.AddPart('coded.OnNextRecord(' + Format(Steps) + ')');
        exit(Rec.Next(Steps));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.AddPart('coded.OnAfterGetRecord(' + Format(Rec."Line No.") + ')');
    end;

    var
        Log: Codeunit "XA ModVarLP Log";
}

// The coded chart again, for the shown part: its own log name tells its triggers from the hidden one's.
page 78837 "PAG ModVarLP Shown Chart"
{
    Caption = 'PAG ModVarLP Shown Chart';
    DeleteAllowed = false;
    Editable = false;
    InsertAllowed = false;
    LinksAllowed = false;
    PageType = ListPart;
    SaveValues = true;
    SourceTable = "XA ModVarLP Line";
    SourceTableTemporary = true;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                ShowCaption = false;
                field("Line No."; Rec."Line No.")
                {
                    ApplicationArea = All;
                    Caption = 'Line No.';
                    ToolTip = 'The line.';
                }
                field(Capacity; Rec.Capacity)
                {
                    ApplicationArea = All;
                    Caption = 'Capacity';
                    DecimalPlaces = 0 : 5;
                    ToolTip = 'The capacity of the line.';

                    trigger OnDrillDown()
                    begin
                        Log.AddPart('shown.Capacity.OnDrillDown');
                    end;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.AddPart('shown.OnOpenPage');
        Rec.FillLines();
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Log.AddPart('shown.OnFindRecord(' + Which + ')');
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        Log.AddPart('shown.OnNextRecord(' + Format(Steps) + ')');
        exit(Rec.Next(Steps));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.AddPart('shown.OnAfterGetRecord(' + Format(Rec."Line No.") + ')');
    end;

    var
        Log: Codeunit "XA ModVarLP Log";
}

pageextension 78830 "PAG ModVarLP ListPlus Ext" extends "XA ModVarLP ListPlus"
{
    layout
    {
        modify(ViewBy)
        {
            trigger OnAfterValidate()
            begin
                Log.Add('ext.after.ViewBy(' + Format(ViewBy) + ')');
                if Flag and (ViewBy <> ViewBy::Day) then
                    UpdateParts();
            end;
        }
        modify(ViewAs)
        {
            Editable = not Flag;
        }
        addlast(Content)
        {
            part(Chart; "PAG ModVarLP Chart")
            {
                ApplicationArea = All;
                Visible = Flag;
            }
            part(CodedChart; "PAG ModVarLP Coded Chart")
            {
                ApplicationArea = All;
                Caption = 'Coded chart';
                Visible = Flag;
            }
            part(CodedShown; "PAG ModVarLP Shown Chart")
            {
                ApplicationArea = All;
            }
        }
    }

    actions
    {
        addlast(Processing)
        {
            action(PreviousSet)
            {
                ApplicationArea = All;
                Caption = 'Previous Set';
                Visible = PreviousFound;
                Enabled = PreviousFound;

                trigger OnAction()
                begin
                    Log.Add('ext.PreviousSet');
                end;
            }
            action(NextSet)
            {
                ApplicationArea = All;
                Caption = 'Next Set';
                Visible = PreviousFound;
                Enabled = PreviousFound;

                trigger OnAction()
                begin
                    Log.Add('ext.NextSet');
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Flag := Way.ExtensionsWay();
        if not Flag then
            exit;
        SavedViewAs := ViewAs;
    end;

    trigger OnAfterGetRecord()
    begin
        if not Flag then
            exit;
        UpdateParts();
    end;

    trigger OnClosePage()
    begin
        if not Flag then
            exit;
        ViewAs := SavedViewAs;
    end;

    local procedure UpdateParts()
    begin
        PreviousFound := true;
    end;

    var
        Log: Codeunit "XA ModVarLP Log";
        Way: Codeunit "PAG ModVarLP Way";
        Flag: Boolean;
        PreviousFound: Boolean;
        SavedViewAs: Enum "XA ModVarPT Period";
}

pageextension 78831 "PAG ModVarLP Lines Ext" extends "XA ModVarLP Lines"
{
    layout
    {
        modify(Available)
        {
            Visible = not Flag;
        }
        addafter(Allocated)
        {
            field(ExtQty; ExtQty)
            {
                ApplicationArea = All;
                Caption = 'Ext Qty.';
                DecimalPlaces = 0 : 5;
                ToolTip = 'The quantity the extension shows.';
                Visible = Flag;
            }
            field(ExtLoad; Rec.Load)
            {
                ApplicationArea = All;
                Caption = 'Ext Load';
                ToolTip = 'The load the extension shows.';
                Visible = Flag;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.AddPart('linesext.OnOpenPage');
        Flag := Way.ExtensionsWay();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.AddPart('linesext.OnAfterGetRecord(' + Format(Rec."Line No.") + ')');
        if not Flag then
            exit;
        ExtQty := Rec.Capacity;
    end;

    var
        Log: Codeunit "XA ModVarLP Log";
        Way: Codeunit "PAG ModVarLP Way";
        Flag: Boolean;
        ExtQty: Decimal;
}

pageextension 78832 "PAG ModVarLP Bare ListPlus Ext" extends "XA ModVarLP Bare ListPlus"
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
    }

    var
        Log: Codeunit "XA ModVarLP Log";
}

// Whether the pages are opened the extensions' way (the extensions' Flag): the test sets it, false unless a FlagTrue cell.
codeunit 78836 "PAG ModVarLP Way"
{
    SingleInstance = true;

    var
        Way: Boolean;

    procedure SetExtensionsWay(NewWay: Boolean)
    begin
        Way := NewWay;
    end;

    procedure ExtensionsWay(): Boolean
    begin
        exit(Way);
    end;
}

codeunit 78835 "PAG ModVarLP Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "XA ModVarLP Log";
        Way: Codeunit "PAG ModVarLP Way";
        SetViewAs: Boolean;

    local procedure Initialize()
    var
        Row: Record "XA ModVarPT Row";
    begin
        Row.DeleteAll();
        Log.Take();
        Log.TakePart();
        Way.SetExtensionsWay(false);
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

    local procedure ReadAnswer(Value: Boolean): Text
    begin
        if Value then
            exit('true');
        exit('false');
    end;

    // One read of the extended page: 1-8 Visible() and Editable() of the lines' columns Capacity, Available, ExtQty and ExtLoad,
    // 9-10 of the lines part, 11-16 of Chart, CodedChart and CodedShown.
    local procedure OneRead(var LP: TestPage "XA ModVarLP ListPlus"; Read: Integer): Boolean
    begin
        case Read of
            1:
                exit(LP.Lines.Capacity.Visible());
            2:
                exit(LP.Lines.Capacity.Editable());
            3:
                exit(LP.Lines.Available.Visible());
            4:
                exit(LP.Lines.Available.Editable());
            5:
                exit(LP.Lines.ExtQty.Visible());
            6:
                exit(LP.Lines.ExtQty.Editable());
            7:
                exit(LP.Lines.ExtLoad.Visible());
            8:
                exit(LP.Lines.ExtLoad.Editable());
            9:
                exit(LP.Lines.Visible());
            10:
                exit(LP.Lines.Editable());
            11:
                exit(LP.Chart.Visible());
            12:
                exit(LP.Chart.Editable());
            13:
                exit(LP.CodedChart.Visible());
            14:
                exit(LP.CodedChart.Editable());
            15:
                exit(LP.CodedShown.Visible());
            16:
                exit(LP.CodedShown.Editable());
        end;
    end;

    // Every read of OneRead, in its order, but Editable() of the added column bound to a variable (6): a control bound to a page
    // variable on a page that says Editable = false is a question of its own (OpenEdit_EditableOfAddedVariableColumn, where it
    // answers false and runs no trigger), kept out of the route cells so that they ask only about the reads of parts.
    local procedure AllReads(var LP: TestPage "XA ModVarLP ListPlus"): Text
    var
        Read: Integer;
        Answers: Text;
    begin
        for Read := 1 to 16 do
            if Read <> 6 then begin
                if Answers <> '' then
                    Answers += ',';
                Answers += ReadAnswer(OneRead(LP, Read));
            end;
        exit(Answers);
    end;

    // OpenEdit of the extended page, one read, the SetValue of ViewBy, Close.
    local procedure OpenEditOneRead(Read: Integer)
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "XA ModVarLP ListPlus";
    begin
        InsertRow(Row);
        LP.OpenEdit();
        Observer.Observe('open', Log.Take());
        Log.TakePart();
        Observer.Observe('read', ReadAnswer(OneRead(LP, Read)));
        Observer.Observe('after read', Log.Take());
        Observer.Observe('parts at read', Log.TakePart());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('parts at set month', Log.TakePart());
        Observer.Observe('value month', LP.ViewBy.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('parts at close', Log.TakePart());
    end;

    // The rest of a route cell after the page opened: every read, the rows of the table after them, the SetValue of ViewBy.
    local procedure ReadsThenSet(var LP: TestPage "XA ModVarLP ListPlus")
    var
        Row: Record "XA ModVarPT Row";
    begin
        Observer.Observe('open', Log.Take());
        Log.TakePart();
        Observer.Observe('reads', AllReads(LP));
        Observer.Observe('after reads', Log.Take());
        Observer.Observe('parts at reads', Log.TakePart());
        Observer.Observe('rows after reads', Format(Row.Count()));
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('parts at set month', Log.TakePart());
        Observer.Observe('value month', LP.ViewBy.Value());
    end;

    // ---- "XA ModVarLP ListPlus", the lines extended, OpenEdit: one read before the SetValue ----

    [Test]
    procedure ModifyVariableControl_AfterLoadPartReads_OpenEdit_VisibleOfLinesColumn()
    begin
        Initialize();
        OpenEditOneRead(1);
        Observer.Expect('open', '');
        Observer.Expect('read', 'true');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterLoadPartReads_OpenEdit_EditableOfLinesColumn()
    begin
        Initialize();
        OpenEditOneRead(2);
        Observer.Expect('open', '');
        Observer.Expect('read', 'false');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterLoadPartReads_OpenEdit_VisibleOfModifiedColumn()
    begin
        Initialize();
        OpenEditOneRead(3);
        Observer.Expect('open', '');
        Observer.Expect('read', 'true');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterLoadPartReads_OpenEdit_EditableOfModifiedColumn()
    begin
        Initialize();
        OpenEditOneRead(4);
        Observer.Expect('open', '');
        Observer.Expect('read', 'false');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterLoadPartReads_OpenEdit_VisibleOfAddedVariableColumn()
    begin
        Initialize();
        OpenEditOneRead(5);
        Observer.Expect('open', '');
        Observer.Expect('read', 'false');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterLoadPartReads_OpenEdit_EditableOfAddedVariableColumn()
    begin
        Initialize();
        OpenEditOneRead(6);
        Observer.Expect('open', '');
        Observer.Expect('read', 'false');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterLoadPartReads_OpenEdit_VisibleOfAddedFieldColumn()
    begin
        Initialize();
        OpenEditOneRead(7);
        Observer.Expect('open', '');
        Observer.Expect('read', 'false');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterLoadPartReads_OpenEdit_EditableOfAddedFieldColumn()
    begin
        Initialize();
        OpenEditOneRead(8);
        Observer.Expect('open', '');
        Observer.Expect('read', 'false');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterLoadPartReads_OpenEdit_VisibleOfLines()
    begin
        Initialize();
        OpenEditOneRead(9);
        Observer.Expect('open', '');
        Observer.Expect('read', 'true');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterLoadPartReads_OpenEdit_EditableOfLines()
    begin
        Initialize();
        OpenEditOneRead(10);
        Observer.Expect('open', '');
        Observer.Expect('read', 'false');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterLoadPartReads_OpenEdit_VisibleOfHiddenPlainListPart()
    begin
        Initialize();
        OpenEditOneRead(11);
        Observer.Expect('open', '');
        Observer.Expect('read', 'false');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterLoadPartReads_OpenEdit_EditableOfHiddenPlainListPart()
    begin
        Initialize();
        OpenEditOneRead(12);
        Observer.Expect('open', '');
        Observer.Expect('read', 'true');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterLoadPartReads_OpenEdit_VisibleOfHiddenCodedListPart()
    begin
        Initialize();
        OpenEditOneRead(13);
        Observer.Expect('open', '');
        Observer.Expect('read', 'false');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterLoadPartReads_OpenEdit_EditableOfHiddenCodedListPart()
    begin
        Initialize();
        OpenEditOneRead(14);
        Observer.Expect('open', '');
        Observer.Expect('read', 'false');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterLoadPartReads_OpenEdit_VisibleOfShownCodedListPart()
    begin
        Initialize();
        OpenEditOneRead(15);
        Observer.Expect('open', '');
        Observer.Expect('read', 'true');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterLoadPartReads_OpenEdit_EditableOfShownCodedListPart()
    begin
        Initialize();
        OpenEditOneRead(16);
        Observer.Expect('open', '');
        Observer.Expect('read', 'false');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterLoadPartReads_OpenEdit_ReadsBetweenTwoSets()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "XA ModVarLP ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        LP.OpenEdit();
        Observer.Observe('open', Log.Take());
        Log.TakePart();
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Week);
        Observer.Observe('set week', Log.Take());
        Observer.Observe('parts at set week', Log.TakePart());
        Observer.Observe('reads', AllReads(LP));
        Observer.Observe('after reads', Log.Take());
        Observer.Observe('parts at reads', Log.TakePart());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('parts at set month', Log.TakePart());
        Observer.Observe('value month', LP.ViewBy.Value());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('parts at close', Log.TakePart());
        Observer.Expect('open', '');
        Observer.Expect('set week', 'page.ViewBy(Week);ext.after.ViewBy(Week);');
        Observer.Expect('parts at set week', '');
        Observer.Expect('reads', 'true,false,true,false,false,false,false,true,false,false,true,false,false,true,false');
        Observer.Expect('after reads', '');
        Observer.Expect('parts at reads', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    // ---- The same page on the other routes, every read ----

    [Test]
    procedure ModifyVariableControl_AfterLoadPartReads_OpenView()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "XA ModVarLP ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        LP.OpenView();
        ReadsThenSet(LP);
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('parts at close', Log.TakePart());
        Observer.Expect('open', '');
        Observer.Expect('reads', 'true,false,true,false,false,false,false,true,false,false,false,false,false,true,false');
        Observer.Expect('after reads', '');
        Observer.Expect('parts at reads', '');
        Observer.Expect('rows after reads', '1');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterLoadPartReads_OpenNew()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "XA ModVarLP ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        LP.OpenNew();
        Row.Reset();
        Observer.Observe('rows at open', Format(Row.Count()));
        ReadsThenSet(LP);
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('parts at close', Log.TakePart());
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('rows at open', '1');
        Observer.Expect('open', '');
        Observer.Expect('reads', 'true,false,true,false,false,false,false,true,false,false,true,false,false,true,false');
        Observer.Expect('after reads', '');
        Observer.Expect('parts at reads', '');
        Observer.Expect('rows after reads', '2');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Expect('rows', '2');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterLoadPartReads_OpenEditNoRow()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "XA ModVarLP ListPlus";
    begin
        Initialize();
        LP.OpenEdit();
        ReadsThenSet(LP);
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('parts at close', Log.TakePart());
        Observer.Observe('rows', Format(Row.Count()));
        Observer.Expect('open', '');
        Observer.Expect('reads', 'true,false,true,false,false,false,false,true,false,false,true,false,false,true,false');
        Observer.Expect('after reads', '');
        Observer.Expect('parts at reads', '');
        Observer.Expect('rows after reads', '0');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Expect('rows', '0');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterLoadPartReads_TrapRunWithRecord()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "XA ModVarLP ListPlus";
    begin
        Initialize();
        InsertRow(Row);
        LP.Trap();
        Page.Run(Page::"XA ModVarLP ListPlus", Row);
        ReadsThenSet(LP);
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('parts at close', Log.TakePart());
        Observer.Expect('open', '');
        Observer.Expect('reads', 'true,false,true,false,false,false,false,true,false,false,true,false,false,true,false');
        Observer.Expect('after reads', '');
        Observer.Expect('parts at reads', '');
        Observer.Expect('rows after reads', '1');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LoadReadsPageHandler')]
    procedure ModifyVariableControl_AfterLoadPartReads_PageHandlerRunWithRecord()
    var
        Row: Record "XA ModVarPT Row";
    begin
        Initialize();
        InsertRow(Row);
        Page.Run(Page::"XA ModVarLP ListPlus", Row);
        Observer.Observe('close', Log.Take());
        Observer.Observe('parts at close', Log.TakePart());
        Observer.Expect('open', '');
        Observer.Expect('reads', 'true,false,true,false,false,false,false,true,false,false,true,false,false,true,false');
        Observer.Expect('after reads', '');
        Observer.Expect('parts at reads', '');
        Observer.Expect('rows after reads', '1');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LoadReadsModalHandler')]
    procedure ModifyVariableControl_AfterLoadPartReads_ModalHandlerRunModalWithRecord()
    var
        Row: Record "XA ModVarPT Row";
    begin
        Initialize();
        InsertRow(Row);
        Page.RunModal(Page::"XA ModVarLP ListPlus", Row);
        Observer.Observe('close', Log.Take());
        Observer.Observe('parts at close', Log.TakePart());
        Observer.Expect('open', '');
        Observer.Expect('reads', 'true,false,true,false,false,false,false,true,false,false,true,false,false,true,false');
        Observer.Expect('after reads', '');
        Observer.Expect('parts at reads', '');
        Observer.Expect('rows after reads', '1');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('LoadReadsModalHandler')]
    procedure ModifyVariableControl_AfterLoadPartReads_ModalHandlerRunModalWithoutRecord()
    var
        Row: Record "XA ModVarPT Row";
    begin
        Initialize();
        InsertRow(Row);
        Page.RunModal(Page::"XA ModVarLP ListPlus");
        Observer.Observe('close', Log.Take());
        Observer.Observe('parts at close', Log.TakePart());
        Observer.Expect('open', '');
        Observer.Expect('reads', 'true,false,true,false,false,false,false,true,false,false,true,false,false,true,false');
        Observer.Expect('after reads', '');
        Observer.Expect('parts at reads', '');
        Observer.Expect('rows after reads', '1');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    // ---- "XA ModVarLP Bare ListPlus", the lines not extended, OpenEdit: one read before the SetValue ----

    [Test]
    procedure ModifyVariableControl_AfterLoadPartReads_Bare_VisibleOfLinesColumn()
    begin
        Initialize();
        BareOneRead(1);
        Observer.Expect('open', '');
        Observer.Expect('read', 'true');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterLoadPartReads_Bare_EditableOfLinesColumn()
    begin
        Initialize();
        BareOneRead(2);
        Observer.Expect('open', '');
        Observer.Expect('read', 'false');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterLoadPartReads_Bare_VisibleOfLines()
    begin
        Initialize();
        BareOneRead(3);
        Observer.Expect('open', '');
        Observer.Expect('read', 'true');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterLoadPartReads_Bare_EditableOfLines()
    begin
        Initialize();
        BareOneRead(4);
        Observer.Expect('open', '');
        Observer.Expect('read', 'false');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    // OpenEdit of the page whose lines are not extended, one read (1-2 Visible() and Editable() of the column Capacity, 3-4 of the
    // lines part), the SetValue of ViewBy, Close.
    local procedure BareOneRead(Read: Integer)
    var
        Row: Record "XA ModVarPT Row";
        BP: TestPage "XA ModVarLP Bare ListPlus";
        Answer: Boolean;
    begin
        InsertRow(Row);
        BP.OpenEdit();
        Observer.Observe('open', Log.Take());
        Log.TakePart();
        case Read of
            1:
                Answer := BP.Lines.Capacity.Visible();
            2:
                Answer := BP.Lines.Capacity.Editable();
            3:
                Answer := BP.Lines.Visible();
            4:
                Answer := BP.Lines.Editable();
        end;
        Observer.Observe('read', ReadAnswer(Answer));
        Observer.Observe('after read', Log.Take());
        Observer.Observe('parts at read', Log.TakePart());
        BP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('parts at set month', Log.TakePart());
        Observer.Observe('value month', BP.ViewBy.Value());
        BP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('parts at close', Log.TakePart());
    end;

    // ---- The reported sequence: Page.RunModal with a filtered record, the reads and the SetValue in a ModalPageHandler ----

    [Test]
    [HandlerFunctions('ReportedSequenceModalHandler')]
    procedure ModifyVariableControl_AfterLoadPartReads_ReportedSequence_SetViewAs()
    begin
        Initialize();
        RunReportedSequence(true);
        Observer.Expect('open', '');
        Observer.Expect('viewas value', 'Day');
        Observer.Expect('viewas editable', 'true');
        Observer.Expect('set viewas', 'page.ViewAs(Week);');
        Observer.Expect('reads', 'false,false,true,false');
        Observer.Expect('after reads', '');
        Observer.Expect('parts at reads', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('value month', 'Month');
        Observer.Expect('actions', 'false,false');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReportedSequenceModalHandler')]
    procedure ModifyVariableControl_AfterLoadPartReads_ReportedSequence_ViewAsUnset()
    begin
        Initialize();
        RunReportedSequence(false);
        Observer.Expect('open', '');
        Observer.Expect('viewas value', 'Day');
        Observer.Expect('viewas editable', 'true');
        Observer.Expect('set viewas', '');
        Observer.Expect('reads', 'false,false,true,false');
        Observer.Expect('after reads', '');
        Observer.Expect('parts at reads', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('value month', 'Month');
        Observer.Expect('actions', 'false,false');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    local procedure RunReportedSequence(NewSetViewAs: Boolean)
    var
        Row: Record "XA ModVarPT Row";
    begin
        InsertRow(Row);
        SetViewAs := NewSetViewAs;
        Row.SetRange("No.", Row."No.");
        Page.RunModal(Page::"XA ModVarLP ListPlus", Row);
        Observer.Observe('close', Log.Take());
        Observer.Observe('parts at close', Log.TakePart());
    end;

    // ---- The part triggers the open and the close run (the read cells take the open's and do not assert it) ----

    [Test]
    procedure ModifyVariableControl_AfterLoadPartReads_OpenEdit_PartTriggersAtOpenAndClose()
    begin
        Initialize();
        OpenThenClose();
        Observer.Expect('open', '');
        Observer.Expect('open parts', 'lines.OnOpenPage;linesext.OnOpenPage;coded.OnOpenPage;shown.OnOpenPage;lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);coded.OnFindRecord(=>);coded.OnAfterGetRecord(1);coded.OnNextRecord(1);coded.OnAfterGetRecord(2);coded.OnNextRecord(1);coded.OnAfterGetRecord(1);coded.OnNextRecord(-1);shown.OnFindRecord(=>);shown.OnAfterGetRecord(1);shown.OnNextRecord(1);shown.OnAfterGetRecord(2);shown.OnNextRecord(1);shown.OnAfterGetRecord(1);shown.OnNextRecord(-1);');
        Observer.Expect('close', '');
        Observer.Expect('close parts', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterLoadPartReads_FlagTrue_OpenEdit_PartTriggersAtOpenAndClose()
    begin
        Initialize();
        Way.SetExtensionsWay(true);
        OpenThenClose();
        Observer.Expect('open', '');
        Observer.Expect('open parts', 'lines.OnOpenPage;linesext.OnOpenPage;coded.OnOpenPage;shown.OnOpenPage;lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);coded.OnFindRecord(=>);coded.OnAfterGetRecord(1);coded.OnNextRecord(1);coded.OnAfterGetRecord(2);coded.OnNextRecord(1);coded.OnAfterGetRecord(1);coded.OnNextRecord(-1);shown.OnFindRecord(=>);shown.OnAfterGetRecord(1);shown.OnNextRecord(1);shown.OnAfterGetRecord(2);shown.OnNextRecord(1);shown.OnAfterGetRecord(1);shown.OnNextRecord(-1);');
        Observer.Expect('close', '');
        Observer.Expect('close parts', '');
        Observer.Verify();
    end;

    // OpenEdit of the extended page and Close, nothing between: the parts' log of each.
    local procedure OpenThenClose()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "XA ModVarLP ListPlus";
    begin
        InsertRow(Row);
        LP.OpenEdit();
        Observer.Observe('open', Log.Take());
        Observer.Observe('open parts', Log.TakePart());
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('close parts', Log.TakePart());
    end;

    // ---- The extensions' Flag true: the added columns and the hidden parts shown, ViewAs not editable, and the actions shown by
    // the extension's code ----

    [Test]
    procedure ModifyVariableControl_AfterLoadPartReads_FlagTrue_OpenEdit_AllReads()
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "XA ModVarLP ListPlus";
    begin
        Initialize();
        Way.SetExtensionsWay(true);
        InsertRow(Row);
        LP.OpenEdit();
        Observer.Observe('viewas editable', ReadAnswer(LP.ViewAs.Editable()));
        Observer.Observe('actions at open', ReadAnswer(LP.PreviousSet.Visible()) + ',' + ReadAnswer(LP.NextSet.Visible()));
        ReadsThenSet(LP);
        Observer.Observe('actions', ReadAnswer(LP.PreviousSet.Visible()) + ',' + ReadAnswer(LP.NextSet.Visible()));
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('parts at close', Log.TakePart());
        Observer.Expect('viewas editable', 'false');
        Observer.Expect('actions at open', 'true,true');
        Observer.Expect('open', '');
        Observer.Expect('reads', 'true,false,false,false,true,true,false,true,false,true,true,true,false,true,false');
        Observer.Expect('after reads', '');
        Observer.Expect('parts at reads', '');
        Observer.Expect('rows after reads', '1');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('value month', 'Month');
        Observer.Expect('actions', 'true,true');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ReportedSequenceModalHandler')]
    procedure ModifyVariableControl_AfterLoadPartReads_FlagTrue_ReportedSequence_SetViewAs()
    begin
        Initialize();
        Way.SetExtensionsWay(true);
        RunReportedSequence(true);
        Observer.Expect('open', '');
        Observer.Expect('viewas value', 'Day');
        Observer.Expect('viewas editable', 'false');
        Observer.Expect('set viewas', '');
        Observer.Expect('reads', 'true,true,false,true');
        Observer.Expect('after reads', '');
        Observer.Expect('parts at reads', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('value month', 'Month');
        Observer.Expect('actions', 'true,true');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [PageHandler]
    procedure LoadReadsPageHandler(var LP: TestPage "XA ModVarLP ListPlus")
    begin
        ReadsThenSet(LP);
    end;

    [ModalPageHandler]
    procedure LoadReadsModalHandler(var LP: TestPage "XA ModVarLP ListPlus")
    begin
        ReadsThenSet(LP);
    end;

    [ModalPageHandler]
    procedure ReportedSequenceModalHandler(var LP: TestPage "XA ModVarLP ListPlus")
    begin
        Observer.Observe('open', Log.Take());
        Log.TakePart();
        Observer.Observe('viewas value', LP.ViewAs.Value());
        Observer.Observe('viewas editable', ReadAnswer(LP.ViewAs.Editable()));
        if LP.ViewAs.Editable() and SetViewAs then
            LP.ViewAs.SetValue(Enum::"XA ModVarPT Period"::Week);
        Observer.Observe('set viewas', Log.Take());
        Observer.Observe('reads',
          ReadAnswer(LP.Lines.ExtQty.Visible()) + ',' + ReadAnswer(LP.Lines.ExtLoad.Visible()) + ',' +
          ReadAnswer(LP.Lines.Available.Visible()) + ',' + ReadAnswer(LP.Chart.Visible()));
        Observer.Observe('after reads', Log.Take());
        Observer.Observe('parts at reads', Log.TakePart());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('parts at set month', Log.TakePart());
        Observer.Observe('value month', LP.ViewBy.Value());
        Observer.Observe('actions', ReadAnswer(LP.PreviousSet.Visible()) + ',' + ReadAnswer(LP.NextSet.Visible()));
        LP.OK().Invoke();
    end;

}
