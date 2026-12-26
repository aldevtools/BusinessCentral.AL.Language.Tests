// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-page-extension-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); from XApp A (tests/al-language-xapp-a/ModVarPTXaObjects.al): table "XA ModVarPT Row"
//   and enum "XA ModVarPT Period"; from XApp A (tests/al-language-xapp-a/ModVarLPXaObjects.al): codeunit "XA ModVarLP Log",
//   table "XA ModVarLP Line", pages "XA ModVarLP Lines", "XA ModVarLP Bare Lines", "XA ModVarLP ListPlus",
//   "XA ModVarLP Bare ListPlus", "XA ModVarCP Lines" and "XA ModVarCP ListPlus"
// local object: the page extensions' modify() triggers and properties, their parts, fields and actions, and the parts' pages
//   are under test (pages 78833, 78834, 78837 and 78839-78851, table 78838, control add-in "PAG ModVarLP AddIn", page
//   extensions 78830-78832, 78844 and 78845); codeunit 78836 stands for the codeunit the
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
//   PartTriggersAtOpenAndClose cells and in every AfterChartPartReads cell; the other read cells take them and do not assert them (they are the open's, not the read's).
//   - AfterChartPartReads_* (al-runner issue 10470, the remaining part reads): "XA ModVarCP ListPlus" (78827), a copy of the
//     ListPlus page, where the lines' extension adds columns that declare AutoFormatType (0 and 2), and the host's extension adds
//     two actions as 78830 has, an OnClosePage that only logs while the Flag is true (78830's sets ViewAs back), and eleven CardParts with `Visible = Flag`: LoadChart, with a chart control add-in, three actions and a separator, a hidden field over a page
//     variable, procedures and a temporary table, as the reported extension's chart, and one copy per fact without it (add-in,
//     all actions, temporary table, Editable = false); and copies with another count (0, 2 and 5 hidden fields; 2 and 3 control
//     add-ins) and one without procedures. With the Flag true the host's extension calls LoadChart's procedures.
//     Result: a read runs no trigger and no procedure, and the SetValue and Close after it run what they run without a read
//     (the NoRead cells); the number of fields and add-ins and the procedures make no difference to a card's Visible().
//     Editable() of the lines' Capacity, of Available and of the Lines part answers false. Editable() of a chart card that declares Editable = false answers false; of the copy without it, true
//     with OpenEdit and false with OpenView.
//     Editable() of the copies with another count (0, 2 and 5 hidden fields; 2 and 3 control add-ins) and of the one without
//     procedures, read with OpenEdit, answers false as the chart card's does.
//     LoadChart's UpdateChart inserts a row into its temporary table (Flag true); CardNormal's table holds one row.
//   Not measured there: a part with page triggers or a page extension, a ListPart chart, OpenNew, Page.Run routes, a read
//     alone of the copies without add-in, without actions, with a normal table and without Editable = false (they are read
//     only among all reads), Visible() of the modified column Available read alone, Editable() of the added columns bound to
//     a variable, of CardNoActions and of CardNormal, a single read or no read with OpenView, a read alone of Lines.Visible()
//     and, with the Flag true, of Capacity.Visible(), ExtLoad.Editable(), ExtMoney.Visible() and LoadChart.Editable() (read
//     only among all reads), and Enabled(), Caption() or a value of a column.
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

// Cells for al-runner issue 10470's remaining part reads: the reported extensions of the load pages add line columns that declare
// AutoFormatType = 0, and a CardPart with a chart control add-in over a temporary table. Pages "XA ModVarCP ListPlus" and
// "XA ModVarCP Lines" are copies of "XA ModVarLP ListPlus" and its lines (a page takes one pageextension per app). The chart
// parts differ from the reported one (LoadChart) by one fact each: no control add-in, no actions, a normal table, no
// Editable = false, another number of hidden fields or add-ins, no procedures.
controladdin "PAG ModVarLP AddIn"
{
    MaximumHeight = 500;
    MaximumWidth = 600;
    MinimumHeight = 100;
    MinimumWidth = 120;
    RequestedHeight = 300;
    RequestedWidth = 400;

    event Ready();
    event Clicked(Point: JsonObject);
}

table 78838 "PAG ModVarLP Chart Buffer"
{
    TableType = Temporary;
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
    }

    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }
}

page 78839 "PAG ModVarLP Chart Card"
{
    ApplicationArea = All;
    Caption = 'PAG ModVarLP Chart Card';
    Editable = false;
    Extensible = true;
    PageType = CardPart;
    SourceTable = "PAG ModVarLP Chart Buffer";
    UsageCategory = Tasks;

    layout
    {
        area(Content)
        {
            field("Status Text"; StatusText)
            {
                ApplicationArea = All;
                Caption = 'Status Text';
                Style = StrongAccent;
                StyleExpr = true;
                Visible = false;
            }
            usercontrol(BusinessChart; "PAG ModVarLP AddIn")
            {
                ApplicationArea = All;

                trigger Ready()
                begin
                    Log.AddPart('chart.AddInReady');
                    ChartIsReady := true;
                end;

                trigger Clicked(Point: JsonObject)
                begin
                end;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PreviousPeriod)
            {
                ApplicationArea = All;
                Caption = 'Previous Period';
                Image = PreviousRecord;

                trigger OnAction()
                begin
                    Log.AddPart('chart.PreviousPeriod');
                end;
            }
            action(NextPeriod)
            {
                ApplicationArea = All;
                Caption = 'Next Period';
                Image = NextRecord;

                trigger OnAction()
                begin
                    Log.AddPart('chart.NextPeriod');
                end;
            }
            separator(ChartSeparator)
            {
            }
            action(Refresh)
            {
                ApplicationArea = All;
                Caption = 'Refresh';
                Image = Refresh;

                trigger OnAction()
                begin
                    Log.AddPart('chart.Refresh');
                end;
            }
        }
    }

    var
        Log: Codeunit "XA ModVarLP Log";
        StatusText: Text[250];
        ChartIsReady: Boolean;

    procedure SetNo(NewNo: Code[20])
    begin
        Log.AddPart('chart.SetNo(' + NewNo + ')');
    end;

    procedure UpdateChart()
    begin
        Log.AddPart('chart.UpdateChart(' + Format(ChartIsReady) + ')');
        if not Rec.Get(1) then begin
            Rec."Line No." := 1;
            Rec.Insert();
        end;
    end;
}

page 78840 "PAG ModVarLP Card NoAddIn"
{
    ApplicationArea = All;
    Caption = 'PAG ModVarLP Card NoAddIn';
    Editable = false;
    Extensible = true;
    PageType = CardPart;
    SourceTable = "PAG ModVarLP Chart Buffer";
    UsageCategory = Tasks;

    layout
    {
        area(Content)
        {
            field("Status Text"; StatusText)
            {
                ApplicationArea = All;
                Caption = 'Status Text';
                Style = StrongAccent;
                StyleExpr = true;
                Visible = false;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PreviousPeriod)
            {
                ApplicationArea = All;
                Caption = 'Previous Period';
                Image = PreviousRecord;

                trigger OnAction()
                begin
                    Log.AddPart('noaddin.PreviousPeriod');
                end;
            }
            action(NextPeriod)
            {
                ApplicationArea = All;
                Caption = 'Next Period';
                Image = NextRecord;

                trigger OnAction()
                begin
                    Log.AddPart('noaddin.NextPeriod');
                end;
            }
            separator(ChartSeparator)
            {
            }
            action(Refresh)
            {
                ApplicationArea = All;
                Caption = 'Refresh';
                Image = Refresh;

                trigger OnAction()
                begin
                    Log.AddPart('noaddin.Refresh');
                end;
            }
        }
    }

    var
        Log: Codeunit "XA ModVarLP Log";
        StatusText: Text[250];
        ChartIsReady: Boolean;

    procedure SetNo(NewNo: Code[20])
    begin
        Log.AddPart('noaddin.SetNo(' + NewNo + ')');
    end;

    procedure UpdateChart()
    begin
        Log.AddPart('noaddin.UpdateChart(' + Format(ChartIsReady) + ')');
        if not Rec.Get(1) then begin
            Rec."Line No." := 1;
            Rec.Insert();
        end;
    end;
}

page 78841 "PAG ModVarLP Card NoActions"
{
    ApplicationArea = All;
    Caption = 'PAG ModVarLP Card NoActions';
    Editable = false;
    Extensible = true;
    PageType = CardPart;
    SourceTable = "PAG ModVarLP Chart Buffer";
    UsageCategory = Tasks;

    layout
    {
        area(Content)
        {
            field("Status Text"; StatusText)
            {
                ApplicationArea = All;
                Caption = 'Status Text';
                Style = StrongAccent;
                StyleExpr = true;
                Visible = false;
            }
            usercontrol(BusinessChart; "PAG ModVarLP AddIn")
            {
                ApplicationArea = All;

                trigger Ready()
                begin
                    Log.AddPart('noactions.AddInReady');
                    ChartIsReady := true;
                end;

                trigger Clicked(Point: JsonObject)
                begin
                end;
            }
        }
    }

    var
        Log: Codeunit "XA ModVarLP Log";
        StatusText: Text[250];
        ChartIsReady: Boolean;

    procedure SetNo(NewNo: Code[20])
    begin
        Log.AddPart('noactions.SetNo(' + NewNo + ')');
    end;

    procedure UpdateChart()
    begin
        Log.AddPart('noactions.UpdateChart(' + Format(ChartIsReady) + ')');
        if not Rec.Get(1) then begin
            Rec."Line No." := 1;
            Rec.Insert();
        end;
    end;
}

page 78842 "PAG ModVarLP Card Normal"
{
    ApplicationArea = All;
    Caption = 'PAG ModVarLP Card Normal';
    Editable = false;
    Extensible = true;
    PageType = CardPart;
    SourceTable = "XA ModVarLP Line";
    UsageCategory = Tasks;

    layout
    {
        area(Content)
        {
            field("Status Text"; StatusText)
            {
                ApplicationArea = All;
                Caption = 'Status Text';
                Style = StrongAccent;
                StyleExpr = true;
                Visible = false;
            }
            usercontrol(BusinessChart; "PAG ModVarLP AddIn")
            {
                ApplicationArea = All;

                trigger Ready()
                begin
                    Log.AddPart('normal.AddInReady');
                    ChartIsReady := true;
                end;

                trigger Clicked(Point: JsonObject)
                begin
                end;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PreviousPeriod)
            {
                ApplicationArea = All;
                Caption = 'Previous Period';
                Image = PreviousRecord;

                trigger OnAction()
                begin
                    Log.AddPart('normal.PreviousPeriod');
                end;
            }
            action(NextPeriod)
            {
                ApplicationArea = All;
                Caption = 'Next Period';
                Image = NextRecord;

                trigger OnAction()
                begin
                    Log.AddPart('normal.NextPeriod');
                end;
            }
            separator(ChartSeparator)
            {
            }
            action(Refresh)
            {
                ApplicationArea = All;
                Caption = 'Refresh';
                Image = Refresh;

                trigger OnAction()
                begin
                    Log.AddPart('normal.Refresh');
                end;
            }
        }
    }

    var
        Log: Codeunit "XA ModVarLP Log";
        StatusText: Text[250];
        ChartIsReady: Boolean;

    procedure SetNo(NewNo: Code[20])
    begin
        Log.AddPart('normal.SetNo(' + NewNo + ')');
    end;

    procedure UpdateChart()
    begin
        Log.AddPart('normal.UpdateChart(' + Format(ChartIsReady) + ')');
        if not Rec.Get(1) then begin
            Rec."Line No." := 1;
            Rec.Insert();
        end;
    end;
}

page 78843 "PAG ModVarLP Card Editable"
{
    ApplicationArea = All;
    Caption = 'PAG ModVarLP Card Editable';
    Extensible = true;
    PageType = CardPart;
    SourceTable = "PAG ModVarLP Chart Buffer";
    UsageCategory = Tasks;

    layout
    {
        area(Content)
        {
            field("Status Text"; StatusText)
            {
                ApplicationArea = All;
                Caption = 'Status Text';
                Style = StrongAccent;
                StyleExpr = true;
                Visible = false;
            }
            usercontrol(BusinessChart; "PAG ModVarLP AddIn")
            {
                ApplicationArea = All;

                trigger Ready()
                begin
                    Log.AddPart('editable.AddInReady');
                    ChartIsReady := true;
                end;

                trigger Clicked(Point: JsonObject)
                begin
                end;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PreviousPeriod)
            {
                ApplicationArea = All;
                Caption = 'Previous Period';
                Image = PreviousRecord;

                trigger OnAction()
                begin
                    Log.AddPart('editable.PreviousPeriod');
                end;
            }
            action(NextPeriod)
            {
                ApplicationArea = All;
                Caption = 'Next Period';
                Image = NextRecord;

                trigger OnAction()
                begin
                    Log.AddPart('editable.NextPeriod');
                end;
            }
            separator(ChartSeparator)
            {
            }
            action(Refresh)
            {
                ApplicationArea = All;
                Caption = 'Refresh';
                Image = Refresh;

                trigger OnAction()
                begin
                    Log.AddPart('editable.Refresh');
                end;
            }
        }
    }

    var
        Log: Codeunit "XA ModVarLP Log";
        StatusText: Text[250];
        ChartIsReady: Boolean;

    procedure SetNo(NewNo: Code[20])
    begin
        Log.AddPart('editable.SetNo(' + NewNo + ')');
    end;

    procedure UpdateChart()
    begin
        Log.AddPart('editable.UpdateChart(' + Format(ChartIsReady) + ')');
        if not Rec.Get(1) then begin
            Rec."Line No." := 1;
            Rec.Insert();
        end;
    end;
}

page 78846 "PAG ModVarLP Card NoField"
{
    ApplicationArea = All;
    Caption = 'PAG ModVarLP Card NoField';
    Editable = false;
    Extensible = true;
    PageType = CardPart;
    SourceTable = "PAG ModVarLP Chart Buffer";
    UsageCategory = Tasks;

    layout
    {
        area(Content)
        {
            usercontrol(BusinessChart; "PAG ModVarLP AddIn")
            {
                ApplicationArea = All;

                trigger Ready()
                begin
                    Log.AddPart('nofield.AddInReady');
                    ChartIsReady := true;
                end;

                trigger Clicked(Point: JsonObject)
                begin
                end;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PreviousPeriod)
            {
                ApplicationArea = All;
                Caption = 'Previous Period';
                Image = PreviousRecord;

                trigger OnAction()
                begin
                    Log.AddPart('nofield.PreviousPeriod');
                end;
            }
            action(NextPeriod)
            {
                ApplicationArea = All;
                Caption = 'Next Period';
                Image = NextRecord;

                trigger OnAction()
                begin
                    Log.AddPart('nofield.NextPeriod');
                end;
            }
            separator(ChartSeparator)
            {
            }
            action(Refresh)
            {
                ApplicationArea = All;
                Caption = 'Refresh';
                Image = Refresh;

                trigger OnAction()
                begin
                    Log.AddPart('nofield.Refresh');
                end;
            }
        }
    }

    var
        Log: Codeunit "XA ModVarLP Log";
        StatusText: Text[250];
        ChartIsReady: Boolean;

    procedure SetNo(NewNo: Code[20])
    begin
        Log.AddPart('nofield.SetNo(' + NewNo + ')');
    end;

    procedure UpdateChart()
    begin
        Log.AddPart('nofield.UpdateChart(' + Format(ChartIsReady) + ')');
        if not Rec.Get(1) then begin
            Rec."Line No." := 1;
            Rec.Insert();
        end;
    end;
}

page 78847 "PAG ModVarLP Card TwoFields"
{
    ApplicationArea = All;
    Caption = 'PAG ModVarLP Card TwoFields';
    Editable = false;
    Extensible = true;
    PageType = CardPart;
    SourceTable = "PAG ModVarLP Chart Buffer";
    UsageCategory = Tasks;

    layout
    {
        area(Content)
        {
            field("Status Text"; StatusText)
            {
                ApplicationArea = All;
                Caption = 'Status Text';
                Style = StrongAccent;
                StyleExpr = true;
                Visible = false;
            }
            field("Status Text 2"; StatusText)
            {
                ApplicationArea = All;
                Caption = 'Status Text 2';
                Style = StrongAccent;
                StyleExpr = true;
                Visible = false;
            }
            usercontrol(BusinessChart; "PAG ModVarLP AddIn")
            {
                ApplicationArea = All;

                trigger Ready()
                begin
                    Log.AddPart('twofields.AddInReady');
                    ChartIsReady := true;
                end;

                trigger Clicked(Point: JsonObject)
                begin
                end;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PreviousPeriod)
            {
                ApplicationArea = All;
                Caption = 'Previous Period';
                Image = PreviousRecord;

                trigger OnAction()
                begin
                    Log.AddPart('twofields.PreviousPeriod');
                end;
            }
            action(NextPeriod)
            {
                ApplicationArea = All;
                Caption = 'Next Period';
                Image = NextRecord;

                trigger OnAction()
                begin
                    Log.AddPart('twofields.NextPeriod');
                end;
            }
            separator(ChartSeparator)
            {
            }
            action(Refresh)
            {
                ApplicationArea = All;
                Caption = 'Refresh';
                Image = Refresh;

                trigger OnAction()
                begin
                    Log.AddPart('twofields.Refresh');
                end;
            }
        }
    }

    var
        Log: Codeunit "XA ModVarLP Log";
        StatusText: Text[250];
        ChartIsReady: Boolean;

    procedure SetNo(NewNo: Code[20])
    begin
        Log.AddPart('twofields.SetNo(' + NewNo + ')');
    end;

    procedure UpdateChart()
    begin
        Log.AddPart('twofields.UpdateChart(' + Format(ChartIsReady) + ')');
        if not Rec.Get(1) then begin
            Rec."Line No." := 1;
            Rec.Insert();
        end;
    end;
}

page 78848 "PAG ModVarLP Card FiveFields"
{
    ApplicationArea = All;
    Caption = 'PAG ModVarLP Card FiveFields';
    Editable = false;
    Extensible = true;
    PageType = CardPart;
    SourceTable = "PAG ModVarLP Chart Buffer";
    UsageCategory = Tasks;

    layout
    {
        area(Content)
        {
            field("Status Text"; StatusText)
            {
                ApplicationArea = All;
                Caption = 'Status Text';
                Style = StrongAccent;
                StyleExpr = true;
                Visible = false;
            }
            field("Status Text 2"; StatusText)
            {
                ApplicationArea = All;
                Caption = 'Status Text 2';
                Style = StrongAccent;
                StyleExpr = true;
                Visible = false;
            }
            field("Status Text 3"; StatusText)
            {
                ApplicationArea = All;
                Caption = 'Status Text 3';
                Style = StrongAccent;
                StyleExpr = true;
                Visible = false;
            }
            field("Status Text 4"; StatusText)
            {
                ApplicationArea = All;
                Caption = 'Status Text 4';
                Style = StrongAccent;
                StyleExpr = true;
                Visible = false;
            }
            field("Status Text 5"; StatusText)
            {
                ApplicationArea = All;
                Caption = 'Status Text 5';
                Style = StrongAccent;
                StyleExpr = true;
                Visible = false;
            }
            usercontrol(BusinessChart; "PAG ModVarLP AddIn")
            {
                ApplicationArea = All;

                trigger Ready()
                begin
                    Log.AddPart('fivefields.AddInReady');
                    ChartIsReady := true;
                end;

                trigger Clicked(Point: JsonObject)
                begin
                end;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PreviousPeriod)
            {
                ApplicationArea = All;
                Caption = 'Previous Period';
                Image = PreviousRecord;

                trigger OnAction()
                begin
                    Log.AddPart('fivefields.PreviousPeriod');
                end;
            }
            action(NextPeriod)
            {
                ApplicationArea = All;
                Caption = 'Next Period';
                Image = NextRecord;

                trigger OnAction()
                begin
                    Log.AddPart('fivefields.NextPeriod');
                end;
            }
            separator(ChartSeparator)
            {
            }
            action(Refresh)
            {
                ApplicationArea = All;
                Caption = 'Refresh';
                Image = Refresh;

                trigger OnAction()
                begin
                    Log.AddPart('fivefields.Refresh');
                end;
            }
        }
    }

    var
        Log: Codeunit "XA ModVarLP Log";
        StatusText: Text[250];
        ChartIsReady: Boolean;

    procedure SetNo(NewNo: Code[20])
    begin
        Log.AddPart('fivefields.SetNo(' + NewNo + ')');
    end;

    procedure UpdateChart()
    begin
        Log.AddPart('fivefields.UpdateChart(' + Format(ChartIsReady) + ')');
        if not Rec.Get(1) then begin
            Rec."Line No." := 1;
            Rec.Insert();
        end;
    end;
}

page 78849 "PAG ModVarLP Card TwoAddIns"
{
    ApplicationArea = All;
    Caption = 'PAG ModVarLP Card TwoAddIns';
    Editable = false;
    Extensible = true;
    PageType = CardPart;
    SourceTable = "PAG ModVarLP Chart Buffer";
    UsageCategory = Tasks;

    layout
    {
        area(Content)
        {
            field("Status Text"; StatusText)
            {
                ApplicationArea = All;
                Caption = 'Status Text';
                Style = StrongAccent;
                StyleExpr = true;
                Visible = false;
            }
            usercontrol(BusinessChart; "PAG ModVarLP AddIn")
            {
                ApplicationArea = All;

                trigger Ready()
                begin
                    Log.AddPart('twoaddins.AddInReady');
                    ChartIsReady := true;
                end;

                trigger Clicked(Point: JsonObject)
                begin
                end;
            }
            usercontrol(BusinessChart2; "PAG ModVarLP AddIn")
            {
                ApplicationArea = All;

                trigger Ready()
                begin
                    Log.AddPart('twoaddins.AddInReady');
                    ChartIsReady := true;
                end;

                trigger Clicked(Point: JsonObject)
                begin
                end;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PreviousPeriod)
            {
                ApplicationArea = All;
                Caption = 'Previous Period';
                Image = PreviousRecord;

                trigger OnAction()
                begin
                    Log.AddPart('twoaddins.PreviousPeriod');
                end;
            }
            action(NextPeriod)
            {
                ApplicationArea = All;
                Caption = 'Next Period';
                Image = NextRecord;

                trigger OnAction()
                begin
                    Log.AddPart('twoaddins.NextPeriod');
                end;
            }
            separator(ChartSeparator)
            {
            }
            action(Refresh)
            {
                ApplicationArea = All;
                Caption = 'Refresh';
                Image = Refresh;

                trigger OnAction()
                begin
                    Log.AddPart('twoaddins.Refresh');
                end;
            }
        }
    }

    var
        Log: Codeunit "XA ModVarLP Log";
        StatusText: Text[250];
        ChartIsReady: Boolean;

    procedure SetNo(NewNo: Code[20])
    begin
        Log.AddPart('twoaddins.SetNo(' + NewNo + ')');
    end;

    procedure UpdateChart()
    begin
        Log.AddPart('twoaddins.UpdateChart(' + Format(ChartIsReady) + ')');
        if not Rec.Get(1) then begin
            Rec."Line No." := 1;
            Rec.Insert();
        end;
    end;
}

page 78850 "PAG ModVarLP Card ThreeAddIns"
{
    ApplicationArea = All;
    Caption = 'PAG ModVarLP Card ThreeAddIns';
    Editable = false;
    Extensible = true;
    PageType = CardPart;
    SourceTable = "PAG ModVarLP Chart Buffer";
    UsageCategory = Tasks;

    layout
    {
        area(Content)
        {
            field("Status Text"; StatusText)
            {
                ApplicationArea = All;
                Caption = 'Status Text';
                Style = StrongAccent;
                StyleExpr = true;
                Visible = false;
            }
            usercontrol(BusinessChart; "PAG ModVarLP AddIn")
            {
                ApplicationArea = All;

                trigger Ready()
                begin
                    Log.AddPart('threeaddins.AddInReady');
                    ChartIsReady := true;
                end;

                trigger Clicked(Point: JsonObject)
                begin
                end;
            }
            usercontrol(BusinessChart2; "PAG ModVarLP AddIn")
            {
                ApplicationArea = All;

                trigger Ready()
                begin
                    Log.AddPart('threeaddins.AddInReady');
                    ChartIsReady := true;
                end;

                trigger Clicked(Point: JsonObject)
                begin
                end;
            }
            usercontrol(BusinessChart3; "PAG ModVarLP AddIn")
            {
                ApplicationArea = All;

                trigger Ready()
                begin
                    Log.AddPart('threeaddins.AddInReady');
                    ChartIsReady := true;
                end;

                trigger Clicked(Point: JsonObject)
                begin
                end;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PreviousPeriod)
            {
                ApplicationArea = All;
                Caption = 'Previous Period';
                Image = PreviousRecord;

                trigger OnAction()
                begin
                    Log.AddPart('threeaddins.PreviousPeriod');
                end;
            }
            action(NextPeriod)
            {
                ApplicationArea = All;
                Caption = 'Next Period';
                Image = NextRecord;

                trigger OnAction()
                begin
                    Log.AddPart('threeaddins.NextPeriod');
                end;
            }
            separator(ChartSeparator)
            {
            }
            action(Refresh)
            {
                ApplicationArea = All;
                Caption = 'Refresh';
                Image = Refresh;

                trigger OnAction()
                begin
                    Log.AddPart('threeaddins.Refresh');
                end;
            }
        }
    }

    var
        Log: Codeunit "XA ModVarLP Log";
        StatusText: Text[250];
        ChartIsReady: Boolean;

    procedure SetNo(NewNo: Code[20])
    begin
        Log.AddPart('threeaddins.SetNo(' + NewNo + ')');
    end;

    procedure UpdateChart()
    begin
        Log.AddPart('threeaddins.UpdateChart(' + Format(ChartIsReady) + ')');
        if not Rec.Get(1) then begin
            Rec."Line No." := 1;
            Rec.Insert();
        end;
    end;
}

page 78851 "PAG ModVarLP Card NoProcs"
{
    ApplicationArea = All;
    Caption = 'PAG ModVarLP Card NoProcs';
    Editable = false;
    Extensible = true;
    PageType = CardPart;
    SourceTable = "PAG ModVarLP Chart Buffer";
    UsageCategory = Tasks;

    layout
    {
        area(Content)
        {
            field("Status Text"; StatusText)
            {
                ApplicationArea = All;
                Caption = 'Status Text';
                Style = StrongAccent;
                StyleExpr = true;
                Visible = false;
            }
            usercontrol(BusinessChart; "PAG ModVarLP AddIn")
            {
                ApplicationArea = All;

                trigger Ready()
                begin
                    Log.AddPart('noprocs.AddInReady');
                    ChartIsReady := true;
                end;

                trigger Clicked(Point: JsonObject)
                begin
                end;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PreviousPeriod)
            {
                ApplicationArea = All;
                Caption = 'Previous Period';
                Image = PreviousRecord;

                trigger OnAction()
                begin
                    Log.AddPart('noprocs.PreviousPeriod');
                end;
            }
            action(NextPeriod)
            {
                ApplicationArea = All;
                Caption = 'Next Period';
                Image = NextRecord;

                trigger OnAction()
                begin
                    Log.AddPart('noprocs.NextPeriod');
                end;
            }
            separator(ChartSeparator)
            {
            }
            action(Refresh)
            {
                ApplicationArea = All;
                Caption = 'Refresh';
                Image = Refresh;

                trigger OnAction()
                begin
                    Log.AddPart('noprocs.Refresh');
                end;
            }
        }
    }

    var
        Log: Codeunit "XA ModVarLP Log";
        StatusText: Text[250];
        ChartIsReady: Boolean;
}

pageextension 78844 "PAG ModVarCP ListPlus Ext" extends "XA ModVarCP ListPlus"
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
            part(LoadChart; "PAG ModVarLP Chart Card")
            {
                ApplicationArea = All;
                Visible = Flag;
            }
            part(CardNoAddIn; "PAG ModVarLP Card NoAddIn")
            {
                ApplicationArea = All;
                Visible = Flag;
            }
            part(CardNoActions; "PAG ModVarLP Card NoActions")
            {
                ApplicationArea = All;
                Visible = Flag;
            }
            part(CardNormal; "PAG ModVarLP Card Normal")
            {
                ApplicationArea = All;
                Visible = Flag;
            }
            part(CardEditable; "PAG ModVarLP Card Editable")
            {
                ApplicationArea = All;
                Visible = Flag;
            }
            part(CardNoField; "PAG ModVarLP Card NoField")
            {
                ApplicationArea = All;
                Visible = Flag;
            }
            part(CardTwoFields; "PAG ModVarLP Card TwoFields")
            {
                ApplicationArea = All;
                Visible = Flag;
            }
            part(CardFiveFields; "PAG ModVarLP Card FiveFields")
            {
                ApplicationArea = All;
                Visible = Flag;
            }
            part(CardTwoAddIns; "PAG ModVarLP Card TwoAddIns")
            {
                ApplicationArea = All;
                Visible = Flag;
            }
            part(CardThreeAddIns; "PAG ModVarLP Card ThreeAddIns")
            {
                ApplicationArea = All;
                Visible = Flag;
            }
            part(CardNoProcs; "PAG ModVarLP Card NoProcs")
            {
                ApplicationArea = All;
                Visible = Flag;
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
        Log.Add('ext.OnClosePage');
    end;

    local procedure UpdateParts()
    begin
        PreviousFound := true;
        CurrPage.LoadChart.Page.SetNo(Rec."No.");
        CurrPage.LoadChart.Page.UpdateChart();
    end;

    var
        Log: Codeunit "XA ModVarLP Log";
        Way: Codeunit "PAG ModVarLP Way";
        Flag: Boolean;
        PreviousFound: Boolean;
}

pageextension 78845 "PAG ModVarCP Lines Ext" extends "XA ModVarCP Lines"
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
                AutoFormatType = 0;
                Caption = 'Ext Qty.';
                DecimalPlaces = 0 : 5;
                ToolTip = 'The quantity the extension shows.';
                Visible = Flag;
            }
            field(ExtLoad; Rec.Load)
            {
                ApplicationArea = All;
                AutoFormatType = 0;
                Caption = 'Ext Load';
                DecimalPlaces = 0 : 5;
                ToolTip = 'The load the extension shows.';
                Visible = Flag;
            }
            field(ExtMoney; ExtQty)
            {
                ApplicationArea = All;
                AutoFormatType = 2;
                Caption = 'Ext Money';
                DecimalPlaces = 0 : 5;
                ToolTip = 'The amount the extension shows.';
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
        Line: Record "XA ModVarLP Line";
    begin
        Row.DeleteAll();
        Line.DeleteAll();
        // One row in the table of CardNormal, the chart card over a normal table.
        Line."Line No." := 1;
        Line.Insert();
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

    // ---- "XA ModVarCP ListPlus": AutoFormatType columns and chart CardParts ----

    [Test]
    procedure ModifyVariableControl_AfterChartPartReads_OpenEdit_VisibleOfCardNoField()
    begin
        Initialize();
        ChartOpenEdit(16, false);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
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
    procedure ModifyVariableControl_AfterChartPartReads_FlagTrue_OpenEdit_VisibleOfCardNoField()
    begin
        Initialize();
        ChartOpenEdit(16, true);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;chart.SetNo(ROW);chart.UpdateChart(No);lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
        Observer.Expect('read', 'true');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', 'chart.SetNo(ROW);chart.UpdateChart(No);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', 'ext.OnClosePage;');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterChartPartReads_OpenEdit_VisibleOfCardTwoFields()
    begin
        Initialize();
        ChartOpenEdit(17, false);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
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
    procedure ModifyVariableControl_AfterChartPartReads_FlagTrue_OpenEdit_VisibleOfCardTwoFields()
    begin
        Initialize();
        ChartOpenEdit(17, true);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;chart.SetNo(ROW);chart.UpdateChart(No);lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
        Observer.Expect('read', 'true');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', 'chart.SetNo(ROW);chart.UpdateChart(No);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', 'ext.OnClosePage;');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterChartPartReads_OpenEdit_VisibleOfCardFiveFields()
    begin
        Initialize();
        ChartOpenEdit(18, false);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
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
    procedure ModifyVariableControl_AfterChartPartReads_FlagTrue_OpenEdit_VisibleOfCardFiveFields()
    begin
        Initialize();
        ChartOpenEdit(18, true);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;chart.SetNo(ROW);chart.UpdateChart(No);lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
        Observer.Expect('read', 'true');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', 'chart.SetNo(ROW);chart.UpdateChart(No);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', 'ext.OnClosePage;');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterChartPartReads_OpenEdit_VisibleOfCardTwoAddIns()
    begin
        Initialize();
        ChartOpenEdit(19, false);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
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
    procedure ModifyVariableControl_AfterChartPartReads_FlagTrue_OpenEdit_VisibleOfCardTwoAddIns()
    begin
        Initialize();
        ChartOpenEdit(19, true);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;chart.SetNo(ROW);chart.UpdateChart(No);lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
        Observer.Expect('read', 'true');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', 'chart.SetNo(ROW);chart.UpdateChart(No);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', 'ext.OnClosePage;');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterChartPartReads_OpenEdit_VisibleOfCardThreeAddIns()
    begin
        Initialize();
        ChartOpenEdit(20, false);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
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
    procedure ModifyVariableControl_AfterChartPartReads_FlagTrue_OpenEdit_VisibleOfCardThreeAddIns()
    begin
        Initialize();
        ChartOpenEdit(20, true);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;chart.SetNo(ROW);chart.UpdateChart(No);lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
        Observer.Expect('read', 'true');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', 'chart.SetNo(ROW);chart.UpdateChart(No);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', 'ext.OnClosePage;');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterChartPartReads_OpenEdit_VisibleOfCardNoProcs()
    begin
        Initialize();
        ChartOpenEdit(21, false);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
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
    procedure ModifyVariableControl_AfterChartPartReads_FlagTrue_OpenEdit_VisibleOfCardNoProcs()
    begin
        Initialize();
        ChartOpenEdit(21, true);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;chart.SetNo(ROW);chart.UpdateChart(No);lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
        Observer.Expect('read', 'true');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', 'chart.SetNo(ROW);chart.UpdateChart(No);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', 'ext.OnClosePage;');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterChartPartReads_OpenEdit_EditableOfLinesColumn()
    begin
        Initialize();
        ChartOpenEdit(22, false);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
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
    procedure ModifyVariableControl_AfterChartPartReads_FlagTrue_OpenEdit_EditableOfLinesColumn()
    begin
        Initialize();
        ChartOpenEdit(22, true);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;chart.SetNo(ROW);chart.UpdateChart(No);lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
        Observer.Expect('read', 'false');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', 'chart.SetNo(ROW);chart.UpdateChart(No);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', 'ext.OnClosePage;');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterChartPartReads_OpenEdit_EditableOfModifiedColumn()
    begin
        Initialize();
        ChartOpenEdit(23, false);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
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
    procedure ModifyVariableControl_AfterChartPartReads_FlagTrue_OpenEdit_EditableOfModifiedColumn()
    begin
        Initialize();
        ChartOpenEdit(23, true);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;chart.SetNo(ROW);chart.UpdateChart(No);lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
        Observer.Expect('read', 'false');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', 'chart.SetNo(ROW);chart.UpdateChart(No);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', 'ext.OnClosePage;');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterChartPartReads_OpenEdit_EditableOfLines()
    begin
        Initialize();
        ChartOpenEdit(24, false);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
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
    procedure ModifyVariableControl_AfterChartPartReads_FlagTrue_OpenEdit_EditableOfLines()
    begin
        Initialize();
        ChartOpenEdit(24, true);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;chart.SetNo(ROW);chart.UpdateChart(No);lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
        Observer.Expect('read', 'false');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', 'chart.SetNo(ROW);chart.UpdateChart(No);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', 'ext.OnClosePage;');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterChartPartReads_OpenEdit_EditableOfCardNoField()
    begin
        Initialize();
        ChartOpenEdit(25, false);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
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
    procedure ModifyVariableControl_AfterChartPartReads_FlagTrue_OpenEdit_EditableOfCardNoField()
    begin
        Initialize();
        ChartOpenEdit(25, true);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;chart.SetNo(ROW);chart.UpdateChart(No);lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
        Observer.Expect('read', 'false');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', 'chart.SetNo(ROW);chart.UpdateChart(No);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', 'ext.OnClosePage;');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterChartPartReads_OpenEdit_EditableOfCardTwoFields()
    begin
        Initialize();
        ChartOpenEdit(26, false);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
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
    procedure ModifyVariableControl_AfterChartPartReads_FlagTrue_OpenEdit_EditableOfCardTwoFields()
    begin
        Initialize();
        ChartOpenEdit(26, true);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;chart.SetNo(ROW);chart.UpdateChart(No);lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
        Observer.Expect('read', 'false');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', 'chart.SetNo(ROW);chart.UpdateChart(No);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', 'ext.OnClosePage;');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterChartPartReads_OpenEdit_EditableOfCardFiveFields()
    begin
        Initialize();
        ChartOpenEdit(27, false);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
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
    procedure ModifyVariableControl_AfterChartPartReads_FlagTrue_OpenEdit_EditableOfCardFiveFields()
    begin
        Initialize();
        ChartOpenEdit(27, true);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;chart.SetNo(ROW);chart.UpdateChart(No);lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
        Observer.Expect('read', 'false');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', 'chart.SetNo(ROW);chart.UpdateChart(No);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', 'ext.OnClosePage;');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterChartPartReads_OpenEdit_EditableOfCardTwoAddIns()
    begin
        Initialize();
        ChartOpenEdit(28, false);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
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
    procedure ModifyVariableControl_AfterChartPartReads_FlagTrue_OpenEdit_EditableOfCardTwoAddIns()
    begin
        Initialize();
        ChartOpenEdit(28, true);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;chart.SetNo(ROW);chart.UpdateChart(No);lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
        Observer.Expect('read', 'false');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', 'chart.SetNo(ROW);chart.UpdateChart(No);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', 'ext.OnClosePage;');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterChartPartReads_OpenEdit_EditableOfCardThreeAddIns()
    begin
        Initialize();
        ChartOpenEdit(29, false);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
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
    procedure ModifyVariableControl_AfterChartPartReads_FlagTrue_OpenEdit_EditableOfCardThreeAddIns()
    begin
        Initialize();
        ChartOpenEdit(29, true);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;chart.SetNo(ROW);chart.UpdateChart(No);lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
        Observer.Expect('read', 'false');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', 'chart.SetNo(ROW);chart.UpdateChart(No);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', 'ext.OnClosePage;');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterChartPartReads_OpenEdit_EditableOfCardNoProcs()
    begin
        Initialize();
        ChartOpenEdit(30, false);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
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
    procedure ModifyVariableControl_AfterChartPartReads_FlagTrue_OpenEdit_EditableOfCardNoProcs()
    begin
        Initialize();
        ChartOpenEdit(30, true);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;chart.SetNo(ROW);chart.UpdateChart(No);lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
        Observer.Expect('read', 'false');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', 'chart.SetNo(ROW);chart.UpdateChart(No);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', 'ext.OnClosePage;');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    local procedure ChartRead(var LP: TestPage "XA ModVarCP ListPlus"; Read: Integer): Boolean
    begin
        case Read of
            1:
                exit(LP.Lines.Capacity.Visible());
            2:
                exit(LP.Lines.ExtQty.Visible());
            3:
                exit(LP.Lines.ExtLoad.Visible());
            4:
                exit(LP.Lines.ExtLoad.Editable());
            5:
                exit(LP.Lines.ExtMoney.Visible());
            6:
                exit(LP.Lines.Visible());
            7:
                exit(LP.LoadChart.Visible());
            8:
                exit(LP.LoadChart.Editable());
            9:
                exit(LP.CardNoAddIn.Visible());
            10:
                exit(LP.CardNoAddIn.Editable());
            11:
                exit(LP.CardNoActions.Visible());
            12:
                exit(LP.CardNormal.Visible());
            13:
                exit(LP.CardEditable.Visible());
            14:
                exit(LP.CardEditable.Editable());
            16:
                exit(LP.CardNoField.Visible());
            17:
                exit(LP.CardTwoFields.Visible());
            18:
                exit(LP.CardFiveFields.Visible());
            19:
                exit(LP.CardTwoAddIns.Visible());
            20:
                exit(LP.CardThreeAddIns.Visible());
            21:
                exit(LP.CardNoProcs.Visible());
            22:
                exit(LP.Lines.Capacity.Editable());
            23:
                exit(LP.Lines.Available.Editable());
            24:
                exit(LP.Lines.Editable());
            25:
                exit(LP.CardNoField.Editable());
            26:
                exit(LP.CardTwoFields.Editable());
            27:
                exit(LP.CardFiveFields.Editable());
            28:
                exit(LP.CardTwoAddIns.Editable());
            29:
                exit(LP.CardThreeAddIns.Editable());
            30:
                exit(LP.CardNoProcs.Editable());
        end;
    end;

    local procedure ChartAllReads(var LP: TestPage "XA ModVarCP ListPlus"): Text
    var
        Read: Integer;
        Answers: Text;
    begin
        for Read := 1 to 14 do begin
            if Answers <> '' then
                Answers += ',';
            Answers += ReadAnswer(ChartRead(LP, Read));
        end;
        exit(Answers);
    end;

    // Read 0: no read; 15: every read.
    local procedure ChartCell(var LP: TestPage "XA ModVarCP ListPlus"; Read: Integer)
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('parts at open', Log.TakePart());
        case Read of
            0:
                ;
            15:
                Observer.Observe('reads', ChartAllReads(LP));
            else
                Observer.Observe('read', ReadAnswer(ChartRead(LP, Read)));
        end;
        Observer.Observe('after read', Log.Take());
        Observer.Observe('parts at read', Log.TakePart());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('parts at set month', Log.TakePart());
        Observer.Observe('value month', LP.ViewBy.Value());
    end;

    local procedure ChartOpenEdit(Read: Integer; ExtensionsWay: Boolean)
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "XA ModVarCP ListPlus";
    begin
        Way.SetExtensionsWay(ExtensionsWay);
        InsertRow(Row);
        LP.OpenEdit();
        ChartCell(LP, Read);
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('parts at close', Log.TakePart());
    end;

    local procedure ChartOpenView(ExtensionsWay: Boolean)
    var
        Row: Record "XA ModVarPT Row";
        LP: TestPage "XA ModVarCP ListPlus";
    begin
        Way.SetExtensionsWay(ExtensionsWay);
        InsertRow(Row);
        LP.OpenView();
        ChartCell(LP, 15);
        LP.Close();
        Observer.Observe('close', Log.Take());
        Observer.Observe('parts at close', Log.TakePart());
    end;

    local procedure RunChartSequence()
    var
        Row: Record "XA ModVarPT Row";
    begin
        InsertRow(Row);
        Page.RunModal(Page::"XA ModVarCP ListPlus", Row);
        Observer.Observe('close', Log.Take());
        Observer.Observe('parts at close', Log.TakePart());
    end;

    [Test]
    procedure ModifyVariableControl_AfterChartPartReads_OpenEdit_NoRead()
    begin
        Initialize();
        ChartOpenEdit(0, false);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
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
    procedure ModifyVariableControl_AfterChartPartReads_OpenEdit_VisibleOfLinesColumn()
    begin
        Initialize();
        ChartOpenEdit(1, false);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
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
    procedure ModifyVariableControl_AfterChartPartReads_OpenEdit_VisibleOfAddedVariableColumn()
    begin
        Initialize();
        ChartOpenEdit(2, false);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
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
    procedure ModifyVariableControl_AfterChartPartReads_OpenEdit_VisibleOfAddedFieldColumn()
    begin
        Initialize();
        ChartOpenEdit(3, false);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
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
    procedure ModifyVariableControl_AfterChartPartReads_OpenEdit_EditableOfAddedFieldColumn()
    begin
        Initialize();
        ChartOpenEdit(4, false);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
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
    procedure ModifyVariableControl_AfterChartPartReads_OpenEdit_VisibleOfAddedAutoFormat2Column()
    begin
        Initialize();
        ChartOpenEdit(5, false);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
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
    procedure ModifyVariableControl_AfterChartPartReads_OpenEdit_VisibleOfChartPart()
    begin
        Initialize();
        ChartOpenEdit(7, false);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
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
    procedure ModifyVariableControl_AfterChartPartReads_OpenEdit_EditableOfChartPart()
    begin
        Initialize();
        ChartOpenEdit(8, false);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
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
    procedure ModifyVariableControl_AfterChartPartReads_OpenEdit_AllReads()
    begin
        Initialize();
        ChartOpenEdit(15, false);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
        Observer.Expect('reads', 'true,false,false,false,false,true,false,false,false,false,false,false,false,true');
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
    procedure ModifyVariableControl_AfterChartPartReads_OpenView_AllReads()
    begin
        Initialize();
        ChartOpenView(false);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
        Observer.Expect('reads', 'true,false,false,false,false,true,false,false,false,false,false,false,false,false');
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
    [HandlerFunctions('ChartSequenceModalHandler')]
    procedure ModifyVariableControl_AfterChartPartReads_ReportedSequence()
    begin
        Initialize();
        Way.SetExtensionsWay(false);
        RunChartSequence();
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
        Observer.Expect('viewas value', 'Day');
        Observer.Expect('viewas editable', 'true');
        Observer.Expect('set viewas', 'page.ViewAs(Week);');
        Observer.Expect('reads', 'false,false,true,false');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', '');
        Observer.Expect('close', '');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterChartPartReads_FlagTrue_OpenEdit_NoRead()
    begin
        Initialize();
        ChartOpenEdit(0, true);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;chart.SetNo(ROW);chart.UpdateChart(No);lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', 'chart.SetNo(ROW);chart.UpdateChart(No);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', 'ext.OnClosePage;');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterChartPartReads_FlagTrue_OpenEdit_VisibleOfAddedVariableColumn()
    begin
        Initialize();
        ChartOpenEdit(2, true);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;chart.SetNo(ROW);chart.UpdateChart(No);lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
        Observer.Expect('read', 'true');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', 'chart.SetNo(ROW);chart.UpdateChart(No);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', 'ext.OnClosePage;');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterChartPartReads_FlagTrue_OpenEdit_VisibleOfAddedFieldColumn()
    begin
        Initialize();
        ChartOpenEdit(3, true);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;chart.SetNo(ROW);chart.UpdateChart(No);lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
        Observer.Expect('read', 'true');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', 'chart.SetNo(ROW);chart.UpdateChart(No);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', 'ext.OnClosePage;');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterChartPartReads_FlagTrue_OpenEdit_VisibleOfChartPart()
    begin
        Initialize();
        ChartOpenEdit(7, true);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;chart.SetNo(ROW);chart.UpdateChart(No);lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
        Observer.Expect('read', 'true');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', 'chart.SetNo(ROW);chart.UpdateChart(No);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', 'ext.OnClosePage;');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterChartPartReads_FlagTrue_OpenEdit_AllReads()
    begin
        Initialize();
        ChartOpenEdit(15, true);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;chart.SetNo(ROW);chart.UpdateChart(No);lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
        Observer.Expect('reads', 'true,true,true,false,true,true,true,false,true,false,true,true,true,true');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', 'chart.SetNo(ROW);chart.UpdateChart(No);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', 'ext.OnClosePage;');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    procedure ModifyVariableControl_AfterChartPartReads_FlagTrue_OpenView_AllReads()
    begin
        Initialize();
        ChartOpenView(true);
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;chart.SetNo(ROW);chart.UpdateChart(No);lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
        Observer.Expect('reads', 'true,true,true,false,true,true,true,false,true,false,true,true,true,false');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', 'chart.SetNo(ROW);chart.UpdateChart(No);');
        Observer.Expect('value month', 'Month');
        Observer.Expect('close', 'ext.OnClosePage;');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ChartSequenceModalHandler')]
    procedure ModifyVariableControl_AfterChartPartReads_FlagTrue_ReportedSequence()
    begin
        Initialize();
        Way.SetExtensionsWay(true);
        RunChartSequence();
        Observer.Expect('open', '');
        Observer.Expect('parts at open', 'lines.OnOpenPage;linesext.OnOpenPage;chart.SetNo(ROW);chart.UpdateChart(No);lines.OnFindRecord(=>);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(1);lines.OnAfterGetRecord(2);linesext.OnAfterGetRecord(2);lines.OnNextRecord(1);lines.OnAfterGetRecord(1);linesext.OnAfterGetRecord(1);lines.OnNextRecord(-1);');
        Observer.Expect('viewas value', 'Day');
        Observer.Expect('viewas editable', 'false');
        Observer.Expect('set viewas', '');
        Observer.Expect('reads', 'true,true,false,true');
        Observer.Expect('after read', '');
        Observer.Expect('parts at read', '');
        Observer.Expect('set month', 'page.ViewBy(Month);ext.after.ViewBy(Month);');
        Observer.Expect('parts at set month', 'chart.SetNo(ROW);chart.UpdateChart(No);');
        Observer.Expect('close', 'ext.OnClosePage;');
        Observer.Expect('parts at close', '');
        Observer.Verify();
    end;

    // The reported handler's order: ViewAs, then the added columns, the modified column and the chart, then ViewBy.
    [ModalPageHandler]
    procedure ChartSequenceModalHandler(var LP: TestPage "XA ModVarCP ListPlus")
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('parts at open', Log.TakePart());
        Observer.Observe('viewas value', LP.ViewAs.Value());
        Observer.Observe('viewas editable', ReadAnswer(LP.ViewAs.Editable()));
        if LP.ViewAs.Editable() then
            LP.ViewAs.SetValue(Enum::"XA ModVarPT Period"::Week);
        Observer.Observe('set viewas', Log.Take());
        Observer.Observe('reads',
          ReadAnswer(LP.Lines.ExtQty.Visible()) + ',' + ReadAnswer(LP.Lines.ExtLoad.Visible()) + ',' +
          ReadAnswer(LP.Lines.Available.Visible()) + ',' + ReadAnswer(LP.LoadChart.Visible()));
        Observer.Observe('after read', Log.Take());
        Observer.Observe('parts at read', Log.TakePart());
        LP.ViewBy.SetValue(Enum::"XA ModVarPT Period"::Month);
        Observer.Observe('set month', Log.Take());
        Observer.Observe('parts at set month', Log.TakePart());
        LP.OK().Invoke();
    end;
}
