// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-markedonly-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
//
// Probe: written against BC 27.5, 28.5 and 29.0; values measured on 28.5. A generated matrix: one test codeunit per cell,
// each asserting the whole event log of the cell.
// Topic: a page action turns MarkedOnly on. Axes: route, source, page properties, number of marked rows, row
// callbacks, the operation after the action.
// BC versions: 27, 28, 29
// local object: the pages, their triggers and the log are the thing under test (standing rule 2).

codeunit 96468 "MOA Log"
{
    SingleInstance = true;

    var
        Trace: Text;
        Total: Integer;
        Preset: Text;
        Mode: Text;
        Armed: Boolean;
        Done: Boolean;

    procedure Reset(NewTotal: Integer; NewPreset: Text; NewMode: Text)
    begin
        Trace := '';
        Total := NewTotal;
        Preset := NewPreset;
        Mode := NewMode;
        Armed := false;
        Done := false;
    end;

    procedure Add(EventText: Text)
    begin
        if Trace <> '' then
            Trace += ' ';
        Trace += EventText;
    end;

    procedure Get(): Text
    begin
        exit(Trace);
    end;

    procedure Rows(): Integer
    begin
        exit(Total);
    end;

    procedure PresetMarks(): Text
    begin
        exit(Preset);
    end;

    procedure Arm(On: Boolean)
    begin
        Armed := On;
    end;

    // A row callback after the action: reads, unmarks the row once, or narrows the filter once.
    procedure Callback(var R: Record Integer)
    begin
        if (not Armed) or Done then
            exit;
        if Mode = 'mark' then begin
            Done := true;
            R.Mark(false);
            Add('unmark' + Format(R.Number));
        end;
        if Mode = 'filter' then begin
            Done := true;
            R.SetRange(Number, 1, 2);
            Add('filter');
        end;
    end;
}

table 96469 "MOA Int"
{
    fields
    {
        field(1; No; Integer) { }
        field(2; Alt; Integer) { }
    }
    keys
    {
        key(PK; No) { Clustered = true; }
        key(K2; Alt) { }
    }
}

table 96472 "MOA Code"
{
    fields
    {
        field(1; Code; Code[20]) { }
        field(2; No; Integer) { }
    }
    keys
    {
        key(PK; Code) { Clustered = true; }
    }
}

page 96473 "MOA Part"
{
    PageType = ListPart;
    SourceTable = Integer;
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Number; Rec.Number) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    var
        i: Integer;
    begin
        for i := 1 to 2 do begin
            Rec.Number := i;
            Rec.Insert(false);
        end;
        Rec.FindFirst();
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "MOA Log";
    begin
        Log.Add('part' + Format(Rec.Number));
    end;
}
page 96474 "MOA P0"
{
    PageType = List;
    SourceTable = Integer;
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Mark; Marked)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Mark(Marked);
                        Log.Add('val' + Format(Rec.Number) + Format(Marked, 0, 2));
                    end;
                }
                field(Number; Rec.Number)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Show)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                end;
            }
            action(ShowUpdF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update(false);
                end;
            }
            action(ShowUpdT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        i: Integer;
        Part: Text;
    begin
        Log.Add('open');
        for i := 1 to Log.Rows() do begin
            Rec.Number := i;
            Rec.Insert(false);
        end;
        if Log.PresetMarks() <> '' then
            foreach Part in Log.PresetMarks().Split(',') do begin
                Evaluate(i, Part);
                Rec.Get(i);
                Rec.Mark(true);
            end;
        if Rec.FindFirst() then;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr' + Format(Rec.Number));
        Marked := Rec.Mark();
        Log.Callback(Rec);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    local procedure Toggle()
    begin
        ShowMarkedOnly := not ShowMarkedOnly;
        Rec.MarkedOnly(ShowMarkedOnly);
        Log.Add('act' + Format(ShowMarkedOnly, 0, 2));
        Log.Arm(ShowMarkedOnly);
    end;

    // What the caller of the page variable sees after the call.
    procedure Caller(): Text
    var
        T: Text;
    begin
        T := 'cur=' + Format(Rec.Number) + ' curmark=' + Format(Rec.Mark(), 0, 2) + ' mo=' + Format(Rec.MarkedOnly(), 0, 2) + ' count=' + Format(Rec.Count()) + ' rows=';
        if Rec.FindSet() then
            repeat
                T += Format(Rec.Number) + ';';
            until Rec.Next() = 0;
        exit(T);
    end;

    var
        Log: Codeunit "MOA Log";
        Marked: Boolean;
        ShowMarkedOnly: Boolean;
}

page 96475 "MOA P1"
{
    PageType = List;
    SourceTable = "MOA Int";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Mark; Marked)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Mark(Marked);
                        Log.Add('val' + Format(Rec.No) + Format(Marked, 0, 2));
                    end;
                }
                field(Number; Rec.No)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Show)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                end;
            }
            action(ShowUpdF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update(false);
                end;
            }
            action(ShowUpdT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        i: Integer;
        Part: Text;
    begin
        Log.Add('open');
        if Log.PresetMarks() <> '' then
            foreach Part in Log.PresetMarks().Split(',') do begin
                Evaluate(i, Part);
                Rec.Get(i);
                Rec.Mark(true);
            end;
        if Rec.FindFirst() then;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr' + Format(Rec.No));
        Marked := Rec.Mark();
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    local procedure Toggle()
    begin
        ShowMarkedOnly := not ShowMarkedOnly;
        Rec.MarkedOnly(ShowMarkedOnly);
        Log.Add('act' + Format(ShowMarkedOnly, 0, 2));
        Log.Arm(ShowMarkedOnly);
    end;

    // What the caller of the page variable sees after the call.
    procedure Caller(): Text
    var
        T: Text;
    begin
        T := 'cur=' + Format(Rec.No) + ' curmark=' + Format(Rec.Mark(), 0, 2) + ' mo=' + Format(Rec.MarkedOnly(), 0, 2) + ' count=' + Format(Rec.Count()) + ' rows=';
        if Rec.FindSet() then
            repeat
                T += Format(Rec.No) + ';';
            until Rec.Next() = 0;
        exit(T);
    end;

    var
        Log: Codeunit "MOA Log";
        Marked: Boolean;
        ShowMarkedOnly: Boolean;
}

page 96476 "MOA P2"
{
    PageType = List;
    SourceTable = "MOA Code";
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Mark; Marked)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Mark(Marked);
                        Log.Add('val' + Format(Rec.No) + Format(Marked, 0, 2));
                    end;
                }
                field(Number; Rec.Code)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Show)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                end;
            }
            action(ShowUpdF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update(false);
                end;
            }
            action(ShowUpdT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        i: Integer;
        Part: Text;
    begin
        Log.Add('open');
        if Log.PresetMarks() <> '' then
            foreach Part in Log.PresetMarks().Split(',') do begin
                Evaluate(i, Part);
                Rec.Get('C' + Format(1000 + i));
                Rec.Mark(true);
            end;
        if Rec.FindFirst() then;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr' + Format(Rec.No));
        Marked := Rec.Mark();
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    local procedure Toggle()
    begin
        ShowMarkedOnly := not ShowMarkedOnly;
        Rec.MarkedOnly(ShowMarkedOnly);
        Log.Add('act' + Format(ShowMarkedOnly, 0, 2));
        Log.Arm(ShowMarkedOnly);
    end;

    // What the caller of the page variable sees after the call.
    procedure Caller(): Text
    var
        T: Text;
    begin
        T := 'cur=' + Format(Rec.No) + ' curmark=' + Format(Rec.Mark(), 0, 2) + ' mo=' + Format(Rec.MarkedOnly(), 0, 2) + ' count=' + Format(Rec.Count()) + ' rows=';
        if Rec.FindSet() then
            repeat
                T += Format(Rec.No) + ';';
            until Rec.Next() = 0;
        exit(T);
    end;

    var
        Log: Codeunit "MOA Log";
        Marked: Boolean;
        ShowMarkedOnly: Boolean;
}

page 96477 "MOA P3"
{
    PageType = List;
    SourceTable = "MOA Int";
    SourceTableView = sorting(Alt);
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Mark; Marked)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Mark(Marked);
                        Log.Add('val' + Format(Rec.No) + Format(Marked, 0, 2));
                    end;
                }
                field(Number; Rec.No)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Show)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                end;
            }
            action(ShowUpdF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update(false);
                end;
            }
            action(ShowUpdT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        i: Integer;
        Part: Text;
    begin
        Log.Add('open');
        if Log.PresetMarks() <> '' then
            foreach Part in Log.PresetMarks().Split(',') do begin
                Evaluate(i, Part);
                Rec.Get(i);
                Rec.Mark(true);
            end;
        if Rec.FindFirst() then;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr' + Format(Rec.No));
        Marked := Rec.Mark();
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    local procedure Toggle()
    begin
        ShowMarkedOnly := not ShowMarkedOnly;
        Rec.MarkedOnly(ShowMarkedOnly);
        Log.Add('act' + Format(ShowMarkedOnly, 0, 2));
        Log.Arm(ShowMarkedOnly);
    end;

    // What the caller of the page variable sees after the call.
    procedure Caller(): Text
    var
        T: Text;
    begin
        T := 'cur=' + Format(Rec.No) + ' curmark=' + Format(Rec.Mark(), 0, 2) + ' mo=' + Format(Rec.MarkedOnly(), 0, 2) + ' count=' + Format(Rec.Count()) + ' rows=';
        if Rec.FindSet() then
            repeat
                T += Format(Rec.No) + ';';
            until Rec.Next() = 0;
        exit(T);
    end;

    var
        Log: Codeunit "MOA Log";
        Marked: Boolean;
        ShowMarkedOnly: Boolean;
}

page 96478 "MOA P4"
{
    PageType = List;
    SourceTable = "MOA Int";
    SourceTableView = sorting(No) order(descending);
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Mark; Marked)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Mark(Marked);
                        Log.Add('val' + Format(Rec.No) + Format(Marked, 0, 2));
                    end;
                }
                field(Number; Rec.No)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Show)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                end;
            }
            action(ShowUpdF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update(false);
                end;
            }
            action(ShowUpdT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        i: Integer;
        Part: Text;
    begin
        Log.Add('open');
        if Log.PresetMarks() <> '' then
            foreach Part in Log.PresetMarks().Split(',') do begin
                Evaluate(i, Part);
                Rec.Get(i);
                Rec.Mark(true);
            end;
        if Rec.FindFirst() then;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr' + Format(Rec.No));
        Marked := Rec.Mark();
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    local procedure Toggle()
    begin
        ShowMarkedOnly := not ShowMarkedOnly;
        Rec.MarkedOnly(ShowMarkedOnly);
        Log.Add('act' + Format(ShowMarkedOnly, 0, 2));
        Log.Arm(ShowMarkedOnly);
    end;

    // What the caller of the page variable sees after the call.
    procedure Caller(): Text
    var
        T: Text;
    begin
        T := 'cur=' + Format(Rec.No) + ' curmark=' + Format(Rec.Mark(), 0, 2) + ' mo=' + Format(Rec.MarkedOnly(), 0, 2) + ' count=' + Format(Rec.Count()) + ' rows=';
        if Rec.FindSet() then
            repeat
                T += Format(Rec.No) + ';';
            until Rec.Next() = 0;
        exit(T);
    end;

    var
        Log: Codeunit "MOA Log";
        Marked: Boolean;
        ShowMarkedOnly: Boolean;
}

page 96479 "MOA P5"
{
    PageType = List;
    SourceTable = Integer;
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    Editable = false;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Mark; Marked)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Mark(Marked);
                        Log.Add('val' + Format(Rec.Number) + Format(Marked, 0, 2));
                    end;
                }
                field(Number; Rec.Number)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Show)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                end;
            }
            action(ShowUpdF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update(false);
                end;
            }
            action(ShowUpdT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        i: Integer;
        Part: Text;
    begin
        Log.Add('open');
        for i := 1 to Log.Rows() do begin
            Rec.Number := i;
            Rec.Insert(false);
        end;
        if Log.PresetMarks() <> '' then
            foreach Part in Log.PresetMarks().Split(',') do begin
                Evaluate(i, Part);
                Rec.Get(i);
                Rec.Mark(true);
            end;
        if Rec.FindFirst() then;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr' + Format(Rec.Number));
        Marked := Rec.Mark();
        Log.Callback(Rec);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    local procedure Toggle()
    begin
        ShowMarkedOnly := not ShowMarkedOnly;
        Rec.MarkedOnly(ShowMarkedOnly);
        Log.Add('act' + Format(ShowMarkedOnly, 0, 2));
        Log.Arm(ShowMarkedOnly);
    end;

    // What the caller of the page variable sees after the call.
    procedure Caller(): Text
    var
        T: Text;
    begin
        T := 'cur=' + Format(Rec.Number) + ' curmark=' + Format(Rec.Mark(), 0, 2) + ' mo=' + Format(Rec.MarkedOnly(), 0, 2) + ' count=' + Format(Rec.Count()) + ' rows=';
        if Rec.FindSet() then
            repeat
                T += Format(Rec.Number) + ';';
            until Rec.Next() = 0;
        exit(T);
    end;

    var
        Log: Codeunit "MOA Log";
        Marked: Boolean;
        ShowMarkedOnly: Boolean;
}

page 96488 "MOA P6"
{
    PageType = List;
    SourceTable = Integer;
    SourceTableTemporary = true;
    InsertAllowed = false;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Mark; Marked)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Mark(Marked);
                        Log.Add('val' + Format(Rec.Number) + Format(Marked, 0, 2));
                    end;
                }
                field(Number; Rec.Number)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Show)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                end;
            }
            action(ShowUpdF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update(false);
                end;
            }
            action(ShowUpdT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        i: Integer;
        Part: Text;
    begin
        Log.Add('open');
        for i := 1 to Log.Rows() do begin
            Rec.Number := i;
            Rec.Insert(false);
        end;
        if Log.PresetMarks() <> '' then
            foreach Part in Log.PresetMarks().Split(',') do begin
                Evaluate(i, Part);
                Rec.Get(i);
                Rec.Mark(true);
            end;
        if Rec.FindFirst() then;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr' + Format(Rec.Number));
        Marked := Rec.Mark();
        Log.Callback(Rec);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    local procedure Toggle()
    begin
        ShowMarkedOnly := not ShowMarkedOnly;
        Rec.MarkedOnly(ShowMarkedOnly);
        Log.Add('act' + Format(ShowMarkedOnly, 0, 2));
        Log.Arm(ShowMarkedOnly);
    end;

    // What the caller of the page variable sees after the call.
    procedure Caller(): Text
    var
        T: Text;
    begin
        T := 'cur=' + Format(Rec.Number) + ' curmark=' + Format(Rec.Mark(), 0, 2) + ' mo=' + Format(Rec.MarkedOnly(), 0, 2) + ' count=' + Format(Rec.Count()) + ' rows=';
        if Rec.FindSet() then
            repeat
                T += Format(Rec.Number) + ';';
            until Rec.Next() = 0;
        exit(T);
    end;

    var
        Log: Codeunit "MOA Log";
        Marked: Boolean;
        ShowMarkedOnly: Boolean;
}

page 96489 "MOA P7"
{
    PageType = List;
    SourceTable = Integer;
    SourceTableTemporary = true;
    InsertAllowed = false;
    Editable = false;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Mark; Marked)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Mark(Marked);
                        Log.Add('val' + Format(Rec.Number) + Format(Marked, 0, 2));
                    end;
                }
                field(Number; Rec.Number)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Show)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                end;
            }
            action(ShowUpdF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update(false);
                end;
            }
            action(ShowUpdT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        i: Integer;
        Part: Text;
    begin
        Log.Add('open');
        for i := 1 to Log.Rows() do begin
            Rec.Number := i;
            Rec.Insert(false);
        end;
        if Log.PresetMarks() <> '' then
            foreach Part in Log.PresetMarks().Split(',') do begin
                Evaluate(i, Part);
                Rec.Get(i);
                Rec.Mark(true);
            end;
        if Rec.FindFirst() then;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr' + Format(Rec.Number));
        Marked := Rec.Mark();
        Log.Callback(Rec);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    local procedure Toggle()
    begin
        ShowMarkedOnly := not ShowMarkedOnly;
        Rec.MarkedOnly(ShowMarkedOnly);
        Log.Add('act' + Format(ShowMarkedOnly, 0, 2));
        Log.Arm(ShowMarkedOnly);
    end;

    // What the caller of the page variable sees after the call.
    procedure Caller(): Text
    var
        T: Text;
    begin
        T := 'cur=' + Format(Rec.Number) + ' curmark=' + Format(Rec.Mark(), 0, 2) + ' mo=' + Format(Rec.MarkedOnly(), 0, 2) + ' count=' + Format(Rec.Count()) + ' rows=';
        if Rec.FindSet() then
            repeat
                T += Format(Rec.Number) + ';';
            until Rec.Next() = 0;
        exit(T);
    end;

    var
        Log: Codeunit "MOA Log";
        Marked: Boolean;
        ShowMarkedOnly: Boolean;
}

page 96490 "MOA P8"
{
    PageType = List;
    SourceTable = Integer;
    SourceTableTemporary = true;
    DeleteAllowed = false;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Mark; Marked)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Mark(Marked);
                        Log.Add('val' + Format(Rec.Number) + Format(Marked, 0, 2));
                    end;
                }
                field(Number; Rec.Number)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Show)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                end;
            }
            action(ShowUpdF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update(false);
                end;
            }
            action(ShowUpdT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        i: Integer;
        Part: Text;
    begin
        Log.Add('open');
        for i := 1 to Log.Rows() do begin
            Rec.Number := i;
            Rec.Insert(false);
        end;
        if Log.PresetMarks() <> '' then
            foreach Part in Log.PresetMarks().Split(',') do begin
                Evaluate(i, Part);
                Rec.Get(i);
                Rec.Mark(true);
            end;
        if Rec.FindFirst() then;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr' + Format(Rec.Number));
        Marked := Rec.Mark();
        Log.Callback(Rec);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    local procedure Toggle()
    begin
        ShowMarkedOnly := not ShowMarkedOnly;
        Rec.MarkedOnly(ShowMarkedOnly);
        Log.Add('act' + Format(ShowMarkedOnly, 0, 2));
        Log.Arm(ShowMarkedOnly);
    end;

    // What the caller of the page variable sees after the call.
    procedure Caller(): Text
    var
        T: Text;
    begin
        T := 'cur=' + Format(Rec.Number) + ' curmark=' + Format(Rec.Mark(), 0, 2) + ' mo=' + Format(Rec.MarkedOnly(), 0, 2) + ' count=' + Format(Rec.Count()) + ' rows=';
        if Rec.FindSet() then
            repeat
                T += Format(Rec.Number) + ';';
            until Rec.Next() = 0;
        exit(T);
    end;

    var
        Log: Codeunit "MOA Log";
        Marked: Boolean;
        ShowMarkedOnly: Boolean;
}

page 96491 "MOA P9"
{
    PageType = List;
    SourceTable = Integer;
    SourceTableTemporary = true;
    DeleteAllowed = false;
    Editable = false;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Mark; Marked)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Mark(Marked);
                        Log.Add('val' + Format(Rec.Number) + Format(Marked, 0, 2));
                    end;
                }
                field(Number; Rec.Number)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Show)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                end;
            }
            action(ShowUpdF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update(false);
                end;
            }
            action(ShowUpdT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        i: Integer;
        Part: Text;
    begin
        Log.Add('open');
        for i := 1 to Log.Rows() do begin
            Rec.Number := i;
            Rec.Insert(false);
        end;
        if Log.PresetMarks() <> '' then
            foreach Part in Log.PresetMarks().Split(',') do begin
                Evaluate(i, Part);
                Rec.Get(i);
                Rec.Mark(true);
            end;
        if Rec.FindFirst() then;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr' + Format(Rec.Number));
        Marked := Rec.Mark();
        Log.Callback(Rec);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    local procedure Toggle()
    begin
        ShowMarkedOnly := not ShowMarkedOnly;
        Rec.MarkedOnly(ShowMarkedOnly);
        Log.Add('act' + Format(ShowMarkedOnly, 0, 2));
        Log.Arm(ShowMarkedOnly);
    end;

    // What the caller of the page variable sees after the call.
    procedure Caller(): Text
    var
        T: Text;
    begin
        T := 'cur=' + Format(Rec.Number) + ' curmark=' + Format(Rec.Mark(), 0, 2) + ' mo=' + Format(Rec.MarkedOnly(), 0, 2) + ' count=' + Format(Rec.Count()) + ' rows=';
        if Rec.FindSet() then
            repeat
                T += Format(Rec.Number) + ';';
            until Rec.Next() = 0;
        exit(T);
    end;

    var
        Log: Codeunit "MOA Log";
        Marked: Boolean;
        ShowMarkedOnly: Boolean;
}

page 96492 "MOA P10"
{
    PageType = List;
    SourceTable = Integer;
    SourceTableTemporary = true;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Mark; Marked)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Mark(Marked);
                        Log.Add('val' + Format(Rec.Number) + Format(Marked, 0, 2));
                    end;
                }
                field(Number; Rec.Number)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Show)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                end;
            }
            action(ShowUpdF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update(false);
                end;
            }
            action(ShowUpdT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        i: Integer;
        Part: Text;
    begin
        Log.Add('open');
        for i := 1 to Log.Rows() do begin
            Rec.Number := i;
            Rec.Insert(false);
        end;
        if Log.PresetMarks() <> '' then
            foreach Part in Log.PresetMarks().Split(',') do begin
                Evaluate(i, Part);
                Rec.Get(i);
                Rec.Mark(true);
            end;
        if Rec.FindFirst() then;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr' + Format(Rec.Number));
        Marked := Rec.Mark();
        Log.Callback(Rec);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    local procedure Toggle()
    begin
        ShowMarkedOnly := not ShowMarkedOnly;
        Rec.MarkedOnly(ShowMarkedOnly);
        Log.Add('act' + Format(ShowMarkedOnly, 0, 2));
        Log.Arm(ShowMarkedOnly);
    end;

    // What the caller of the page variable sees after the call.
    procedure Caller(): Text
    var
        T: Text;
    begin
        T := 'cur=' + Format(Rec.Number) + ' curmark=' + Format(Rec.Mark(), 0, 2) + ' mo=' + Format(Rec.MarkedOnly(), 0, 2) + ' count=' + Format(Rec.Count()) + ' rows=';
        if Rec.FindSet() then
            repeat
                T += Format(Rec.Number) + ';';
            until Rec.Next() = 0;
        exit(T);
    end;

    var
        Log: Codeunit "MOA Log";
        Marked: Boolean;
        ShowMarkedOnly: Boolean;
}

page 96493 "MOA P11"
{
    PageType = List;
    SourceTable = Integer;
    SourceTableTemporary = true;
    Editable = false;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Mark; Marked)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Mark(Marked);
                        Log.Add('val' + Format(Rec.Number) + Format(Marked, 0, 2));
                    end;
                }
                field(Number; Rec.Number)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Show)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                end;
            }
            action(ShowUpdF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update(false);
                end;
            }
            action(ShowUpdT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        i: Integer;
        Part: Text;
    begin
        Log.Add('open');
        for i := 1 to Log.Rows() do begin
            Rec.Number := i;
            Rec.Insert(false);
        end;
        if Log.PresetMarks() <> '' then
            foreach Part in Log.PresetMarks().Split(',') do begin
                Evaluate(i, Part);
                Rec.Get(i);
                Rec.Mark(true);
            end;
        if Rec.FindFirst() then;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr' + Format(Rec.Number));
        Marked := Rec.Mark();
        Log.Callback(Rec);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    local procedure Toggle()
    begin
        ShowMarkedOnly := not ShowMarkedOnly;
        Rec.MarkedOnly(ShowMarkedOnly);
        Log.Add('act' + Format(ShowMarkedOnly, 0, 2));
        Log.Arm(ShowMarkedOnly);
    end;

    // What the caller of the page variable sees after the call.
    procedure Caller(): Text
    var
        T: Text;
    begin
        T := 'cur=' + Format(Rec.Number) + ' curmark=' + Format(Rec.Mark(), 0, 2) + ' mo=' + Format(Rec.MarkedOnly(), 0, 2) + ' count=' + Format(Rec.Count()) + ' rows=';
        if Rec.FindSet() then
            repeat
                T += Format(Rec.Number) + ';';
            until Rec.Next() = 0;
        exit(T);
    end;

    var
        Log: Codeunit "MOA Log";
        Marked: Boolean;
        ShowMarkedOnly: Boolean;
}

page 96494 "MOA P12"
{
    PageType = List;
    SourceTable = Integer;
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Mark; Marked)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Mark(Marked);
                        Log.Add('val' + Format(Rec.Number) + Format(Marked, 0, 2));
                    end;
                }
                field(Number; Rec.Number)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Show)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                end;
            }
            action(ShowUpdF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update(false);
                end;
            }
            action(ShowUpdT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        i: Integer;
        Part: Text;
    begin
        Log.Add('open');
        for i := 1 to Log.Rows() do begin
            Rec.Number := i;
            Rec.Insert(false);
        end;
        if Log.PresetMarks() <> '' then
            foreach Part in Log.PresetMarks().Split(',') do begin
                Evaluate(i, Part);
                Rec.Get(i);
                Rec.Mark(true);
            end;
        if Rec.FindFirst() then;
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    local procedure Toggle()
    begin
        ShowMarkedOnly := not ShowMarkedOnly;
        Rec.MarkedOnly(ShowMarkedOnly);
        Log.Add('act' + Format(ShowMarkedOnly, 0, 2));
        Log.Arm(ShowMarkedOnly);
    end;

    // What the caller of the page variable sees after the call.
    procedure Caller(): Text
    var
        T: Text;
    begin
        T := 'cur=' + Format(Rec.Number) + ' curmark=' + Format(Rec.Mark(), 0, 2) + ' mo=' + Format(Rec.MarkedOnly(), 0, 2) + ' count=' + Format(Rec.Count()) + ' rows=';
        if Rec.FindSet() then
            repeat
                T += Format(Rec.Number) + ';';
            until Rec.Next() = 0;
        exit(T);
    end;

    var
        Log: Codeunit "MOA Log";
        Marked: Boolean;
        ShowMarkedOnly: Boolean;
}

page 96495 "MOA P13"
{
    PageType = List;
    SourceTable = Integer;
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Mark; Marked)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Mark(Marked);
                        Log.Add('val' + Format(Rec.Number) + Format(Marked, 0, 2));
                    end;
                }
                field(Number; Rec.Number)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Show)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                end;
            }
            action(ShowUpdF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update(false);
                end;
            }
            action(ShowUpdT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        i: Integer;
        Part: Text;
    begin
        Log.Add('open');
        for i := 1 to Log.Rows() do begin
            Rec.Number := i;
            Rec.Insert(false);
        end;
        if Log.PresetMarks() <> '' then
            foreach Part in Log.PresetMarks().Split(',') do begin
                Evaluate(i, Part);
                Rec.Get(i);
                Rec.Mark(true);
            end;
        if Rec.FindFirst() then;
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    local procedure Toggle()
    begin
        ShowMarkedOnly := not ShowMarkedOnly;
        Rec.MarkedOnly(ShowMarkedOnly);
        Log.Add('act' + Format(ShowMarkedOnly, 0, 2));
        Log.Arm(ShowMarkedOnly);
    end;

    // What the caller of the page variable sees after the call.
    procedure Caller(): Text
    var
        T: Text;
    begin
        T := 'cur=' + Format(Rec.Number) + ' curmark=' + Format(Rec.Mark(), 0, 2) + ' mo=' + Format(Rec.MarkedOnly(), 0, 2) + ' count=' + Format(Rec.Count()) + ' rows=';
        if Rec.FindSet() then
            repeat
                T += Format(Rec.Number) + ';';
            until Rec.Next() = 0;
        exit(T);
    end;

    var
        Log: Codeunit "MOA Log";
        Marked: Boolean;
        ShowMarkedOnly: Boolean;
}

pageextension 96496 "MOA P13 Ext" extends "MOA P13"
{
    trigger OnAfterGetRecord()
    var
        Log: Codeunit "MOA Log";
    begin
        Log.Add('extagr' + Format(Rec.Number));
        Log.Callback(Rec);
    end;
}

page 96497 "MOA P14"
{
    PageType = List;
    SourceTable = Integer;
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Mark; Marked)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Mark(Marked);
                        Log.Add('val' + Format(Rec.Number) + Format(Marked, 0, 2));
                    end;
                }
                field(Number; Rec.Number)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Show)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                end;
            }
            action(ShowUpdF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update(false);
                end;
            }
            action(ShowUpdT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        i: Integer;
        Part: Text;
    begin
        Log.Add('open');
        for i := 1 to Log.Rows() do begin
            Rec.Number := i;
            Rec.Insert(false);
        end;
        if Log.PresetMarks() <> '' then
            foreach Part in Log.PresetMarks().Split(',') do begin
                Evaluate(i, Part);
                Rec.Get(i);
                Rec.Mark(true);
            end;
        if Rec.FindFirst() then;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr' + Format(Rec.Number));
        Marked := Rec.Mark();
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    local procedure Toggle()
    begin
        ShowMarkedOnly := not ShowMarkedOnly;
        Rec.MarkedOnly(ShowMarkedOnly);
        Log.Add('act' + Format(ShowMarkedOnly, 0, 2));
        Log.Arm(ShowMarkedOnly);
    end;

    // What the caller of the page variable sees after the call.
    procedure Caller(): Text
    var
        T: Text;
    begin
        T := 'cur=' + Format(Rec.Number) + ' curmark=' + Format(Rec.Mark(), 0, 2) + ' mo=' + Format(Rec.MarkedOnly(), 0, 2) + ' count=' + Format(Rec.Count()) + ' rows=';
        if Rec.FindSet() then
            repeat
                T += Format(Rec.Number) + ';';
            until Rec.Next() = 0;
        exit(T);
    end;

    var
        Log: Codeunit "MOA Log";
        Marked: Boolean;
        ShowMarkedOnly: Boolean;
}

pageextension 96498 "MOA P14 Ext" extends "MOA P14"
{
    trigger OnAfterGetRecord()
    var
        Log: Codeunit "MOA Log";
    begin
        Log.Add('extagr' + Format(Rec.Number));
        Log.Callback(Rec);
    end;
}

page 96499 "MOA P15"
{
    PageType = List;
    SourceTable = Integer;
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Mark; Marked)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Mark(Marked);
                        Log.Add('val' + Format(Rec.Number) + Format(Marked, 0, 2));
                    end;
                }
                field(Number; Rec.Number)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Show)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                end;
            }
            action(ShowUpdF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update(false);
                end;
            }
            action(ShowUpdT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        i: Integer;
        Part: Text;
    begin
        Log.Add('open');
        for i := 1 to Log.Rows() do begin
            Rec.Number := i;
            Rec.Insert(false);
        end;
        if Log.PresetMarks() <> '' then
            foreach Part in Log.PresetMarks().Split(',') do begin
                Evaluate(i, Part);
                Rec.Get(i);
                Rec.Mark(true);
            end;
        if Rec.FindFirst() then;
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    local procedure Toggle()
    begin
        ShowMarkedOnly := not ShowMarkedOnly;
        Rec.MarkedOnly(ShowMarkedOnly);
        Log.Add('act' + Format(ShowMarkedOnly, 0, 2));
        Log.Arm(ShowMarkedOnly);
    end;

    // What the caller of the page variable sees after the call.
    procedure Caller(): Text
    var
        T: Text;
    begin
        T := 'cur=' + Format(Rec.Number) + ' curmark=' + Format(Rec.Mark(), 0, 2) + ' mo=' + Format(Rec.MarkedOnly(), 0, 2) + ' count=' + Format(Rec.Count()) + ' rows=';
        if Rec.FindSet() then
            repeat
                T += Format(Rec.Number) + ';';
            until Rec.Next() = 0;
        exit(T);
    end;

    var
        Log: Codeunit "MOA Log";
        Marked: Boolean;
        ShowMarkedOnly: Boolean;
}

codeunit 96505 "MOA P15 Sub"
{
    [EventSubscriber(ObjectType::Page, Page::"MOA P15", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure OnAGR(var Rec: Record Integer)
    var
        Log: Codeunit "MOA Log";
    begin
        Log.Add('subagr' + Format(Rec.Number));
        Log.Callback(Rec);
    end;
}

page 96519 "MOA P16"
{
    PageType = List;
    SourceTable = Integer;
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Mark; Marked)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Mark(Marked);
                        Log.Add('val' + Format(Rec.Number) + Format(Marked, 0, 2));
                    end;
                }
                field(Number; Rec.Number)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Show)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                end;
            }
            action(ShowUpdF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update(false);
                end;
            }
            action(ShowUpdT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        i: Integer;
        Part: Text;
    begin
        Log.Add('open');
        for i := 1 to Log.Rows() do begin
            Rec.Number := i;
            Rec.Insert(false);
        end;
        if Log.PresetMarks() <> '' then
            foreach Part in Log.PresetMarks().Split(',') do begin
                Evaluate(i, Part);
                Rec.Get(i);
                Rec.Mark(true);
            end;
        if Rec.FindFirst() then;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr' + Format(Rec.Number));
        Marked := Rec.Mark();
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    local procedure Toggle()
    begin
        ShowMarkedOnly := not ShowMarkedOnly;
        Rec.MarkedOnly(ShowMarkedOnly);
        Log.Add('act' + Format(ShowMarkedOnly, 0, 2));
        Log.Arm(ShowMarkedOnly);
    end;

    // What the caller of the page variable sees after the call.
    procedure Caller(): Text
    var
        T: Text;
    begin
        T := 'cur=' + Format(Rec.Number) + ' curmark=' + Format(Rec.Mark(), 0, 2) + ' mo=' + Format(Rec.MarkedOnly(), 0, 2) + ' count=' + Format(Rec.Count()) + ' rows=';
        if Rec.FindSet() then
            repeat
                T += Format(Rec.Number) + ';';
            until Rec.Next() = 0;
        exit(T);
    end;

    var
        Log: Codeunit "MOA Log";
        Marked: Boolean;
        ShowMarkedOnly: Boolean;
}

codeunit 96522 "MOA P16 Sub"
{
    [EventSubscriber(ObjectType::Page, Page::"MOA P16", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure OnAGR(var Rec: Record Integer)
    var
        Log: Codeunit "MOA Log";
    begin
        Log.Add('subagr' + Format(Rec.Number));
        Log.Callback(Rec);
    end;
}

page 96535 "MOA P17"
{
    PageType = List;
    SourceTable = Integer;
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Mark; Marked)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Mark(Marked);
                        Log.Add('val' + Format(Rec.Number) + Format(Marked, 0, 2));
                    end;
                }
                field(Number; Rec.Number)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Show)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                end;
            }
            action(ShowUpdF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update(false);
                end;
            }
            action(ShowUpdT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        i: Integer;
        Part: Text;
    begin
        Log.Add('open');
        for i := 1 to Log.Rows() do begin
            Rec.Number := i;
            Rec.Insert(false);
        end;
        if Log.PresetMarks() <> '' then
            foreach Part in Log.PresetMarks().Split(',') do begin
                Evaluate(i, Part);
                Rec.Get(i);
                Rec.Mark(true);
            end;
        if Rec.FindFirst() then;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('agcr' + Format(Rec.Number));
        Log.Callback(Rec);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    local procedure Toggle()
    begin
        ShowMarkedOnly := not ShowMarkedOnly;
        Rec.MarkedOnly(ShowMarkedOnly);
        Log.Add('act' + Format(ShowMarkedOnly, 0, 2));
        Log.Arm(ShowMarkedOnly);
    end;

    // What the caller of the page variable sees after the call.
    procedure Caller(): Text
    var
        T: Text;
    begin
        T := 'cur=' + Format(Rec.Number) + ' curmark=' + Format(Rec.Mark(), 0, 2) + ' mo=' + Format(Rec.MarkedOnly(), 0, 2) + ' count=' + Format(Rec.Count()) + ' rows=';
        if Rec.FindSet() then
            repeat
                T += Format(Rec.Number) + ';';
            until Rec.Next() = 0;
        exit(T);
    end;

    var
        Log: Codeunit "MOA Log";
        Marked: Boolean;
        ShowMarkedOnly: Boolean;
}

page 96536 "MOA P18"
{
    PageType = List;
    SourceTable = Integer;
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Mark; Marked)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Mark(Marked);
                        Log.Add('val' + Format(Rec.Number) + Format(Marked, 0, 2));
                    end;
                }
                field(Number; Rec.Number)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Show)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                end;
            }
            action(ShowUpdF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update(false);
                end;
            }
            action(ShowUpdT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        i: Integer;
        Part: Text;
    begin
        Log.Add('open');
        for i := 1 to Log.Rows() do begin
            Rec.Number := i;
            Rec.Insert(false);
        end;
        if Log.PresetMarks() <> '' then
            foreach Part in Log.PresetMarks().Split(',') do begin
                Evaluate(i, Part);
                Rec.Get(i);
                Rec.Mark(true);
            end;
        if Rec.FindFirst() then;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr' + Format(Rec.Number));
        Marked := Rec.Mark();
        Log.Callback(Rec);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('agcr' + Format(Rec.Number));
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    local procedure Toggle()
    begin
        ShowMarkedOnly := not ShowMarkedOnly;
        Rec.MarkedOnly(ShowMarkedOnly);
        Log.Add('act' + Format(ShowMarkedOnly, 0, 2));
        Log.Arm(ShowMarkedOnly);
    end;

    // What the caller of the page variable sees after the call.
    procedure Caller(): Text
    var
        T: Text;
    begin
        T := 'cur=' + Format(Rec.Number) + ' curmark=' + Format(Rec.Mark(), 0, 2) + ' mo=' + Format(Rec.MarkedOnly(), 0, 2) + ' count=' + Format(Rec.Count()) + ' rows=';
        if Rec.FindSet() then
            repeat
                T += Format(Rec.Number) + ';';
            until Rec.Next() = 0;
        exit(T);
    end;

    var
        Log: Codeunit "MOA Log";
        Marked: Boolean;
        ShowMarkedOnly: Boolean;
}

page 96537 "MOA P19"
{
    PageType = List;
    SourceTable = Integer;
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    UsageCategory = None;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Mark; Marked)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Rec.Mark(Marked);
                        Log.Add('val' + Format(Rec.Number) + Format(Marked, 0, 2));
                    end;
                }
                field(Number; Rec.Number)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
            }
            part(Hidden; "MOA Part")
            {
                ApplicationArea = All;
                Visible = false;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Show)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                end;
            }
            action(ShowUpdF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update(false);
                end;
            }
            action(ShowUpdT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Toggle();
                    CurrPage.Update();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        i: Integer;
        Part: Text;
    begin
        Log.Add('open');
        for i := 1 to Log.Rows() do begin
            Rec.Number := i;
            Rec.Insert(false);
        end;
        if Log.PresetMarks() <> '' then
            foreach Part in Log.PresetMarks().Split(',') do begin
                Evaluate(i, Part);
                Rec.Get(i);
                Rec.Mark(true);
            end;
        if Rec.FindFirst() then;
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr' + Format(Rec.Number));
        Marked := Rec.Mark();
        Log.Callback(Rec);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('qc:' + Format(CloseAction));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('close');
    end;

    local procedure Toggle()
    begin
        ShowMarkedOnly := not ShowMarkedOnly;
        Rec.MarkedOnly(ShowMarkedOnly);
        Log.Add('act' + Format(ShowMarkedOnly, 0, 2));
        Log.Arm(ShowMarkedOnly);
    end;

    // What the caller of the page variable sees after the call.
    procedure Caller(): Text
    var
        T: Text;
    begin
        T := 'cur=' + Format(Rec.Number) + ' curmark=' + Format(Rec.Mark(), 0, 2) + ' mo=' + Format(Rec.MarkedOnly(), 0, 2) + ' count=' + Format(Rec.Count()) + ' rows=';
        if Rec.FindSet() then
            repeat
                T += Format(Rec.Number) + ';';
            until Rec.Next() = 0;
        exit(T);
    end;

    var
        Log: Codeunit "MOA Log";
        Marked: Boolean;
        ShowMarkedOnly: Boolean;
}

codeunit 96538 "MOA T 96538"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_route_vl_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 shown h2 r1=/ ok!TestActionNotFound:The built-in action = OK is not found on the page. hend qc:Looku' +
            'pCancel close ans=LookupCancel cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96539 "MOA T 96539"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_route_vl_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes qc:LookupOK close ok hend ans=LookupOK cur=1 curmark=1 mo=1 ' +
            'count=1 rows=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96540 "MOA T 96540"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_route_vl_m3()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 agr2 val21 set2 agr3 val31 set3 r0=3/Yes agr3 act1 agr3 agr3 agr2 agr1 shown h2 r1=3/Yes agr3 qc:LookupOK c' +
            'lose ok hend ans=LookupOK cur=3 curmark=1 mo=1 count=3 rows=1;2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try4(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try5(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.GoToKey(3);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96541 "MOA T 96541"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_route_vl_m1_enum()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes row1 enumdone r3=1/Yes qc:LookupOK close ok hend ans=LookupO' +
            'K cur=1 curmark=1 mo=1 count=1 rows=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96555 "MOA T 96555"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_route_vl_m0_enum()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 shown h2 r1=/ enumdone r3=/ ok!TestActionNotFound:The built-in action = OK is not found on the page.' +
            ' hend qc:LookupCancel close ans=LookupCancel cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96556 "MOA T 96556"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_route_vl_m1_cancel()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes agr1 qc:LookupCancel close cancel hend ans=LookupCancel cur=' +
            '1 curmark=1 mo=1 count=1 rows=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('cancel') else Log.Add('cancel!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.Cancel().Invoke();
    end;
}

codeunit 96557 "MOA T 96557"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_route_vm_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 agr1 shown h2 r1=/ qc:OK close ok hend ans=OK cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96558 "MOA T 96558"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_route_vm_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes qc:OK close ok hend ans=OK cur=1 curmark=1 mo=1 count=1 rows' +
            '=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96559 "MOA T 96559"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_route_vm_m3()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 agr2 val21 set2 agr3 val31 set3 r0=3/Yes agr3 act1 agr3 agr3 agr2 agr1 shown h2 r1=3/Yes agr3 qc:OK close o' +
            'k hend ans=OK cur=3 curmark=1 mo=1 count=3 rows=1;2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try4(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try5(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.GoToKey(3);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96600 "MOA T 96600"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_route_vm_m1_enum()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes row1 enumdone r3=1/Yes qc:OK close ok hend ans=OK cur=1 curm' +
            'ark=1 mo=1 count=1 rows=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96601 "MOA T 96601"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_route_vm_m0_enum()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 agr1 shown h2 r1=/ enumdone r3=/ qc:OK close ok hend ans=OK cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96602 "MOA T 96602"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_route_vm_m1_cancel()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes cancel!TestActionNotFound:The built-in action = Cancel is no' +
            't found on the page. hend qc:OK close ans=OK cur=1 curmark=1 mo=1 count=1 rows=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('cancel') else Log.Add('cancel!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.Cancel().Invoke();
    end;
}

codeunit 96603 "MOA T 96603"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    procedure B_route_oe_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        P: TestPage "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        P.OpenEdit();
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
        Log.Add('end');
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 agr1 shown h2 r1=/ qc:OK close ok hend end');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96604 "MOA T 96604"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    procedure B_route_oe_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        P: TestPage "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        P.OpenEdit();
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
        Log.Add('end');
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes qc:OK close ok hend end');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96610 "MOA T 96610"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    procedure B_route_oe_m3()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        P: TestPage "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        P.OpenEdit();
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try4(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try5(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
        Log.Add('end');
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 agr2 val21 set2 agr3 val31 set3 r0=3/Yes agr3 act1 agr3 agr3 agr2 agr1 shown h2 r1=3/Yes agr3 qc:OK close o' +
            'k hend end');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.GoToKey(3);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96612 "MOA T 96612"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    procedure B_route_oe_m1_enum()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        P: TestPage "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        P.OpenEdit();
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
        Log.Add('end');
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes row1 enumdone r3=1/Yes qc:OK close ok hend end');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96613 "MOA T 96613"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    procedure B_route_oe_m0_enum()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        P: TestPage "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        P.OpenEdit();
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
        Log.Add('end');
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 agr1 shown h2 r1=/ enumdone r3=/ qc:OK close ok hend end');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96616 "MOA T 96616"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    procedure B_route_oe_m1_cancel()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        P: TestPage "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        P.OpenEdit();
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('cancel') else Log.Add('cancel!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
        Log.Add('end');
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes cancel!TestActionNotFound:The built-in action = Cancel is no' +
            't found on the page. hend end');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.Cancel().Invoke();
    end;
}

codeunit 96617 "MOA T 96617"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    procedure B_route_ov_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        P: TestPage "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        P.OpenView();
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
        Log.Add('end');
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 shown h2 r1=/ qc:OK close ok hend end');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96618 "MOA T 96618"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    procedure B_route_ov_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        P: TestPage "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        P.OpenView();
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
        Log.Add('end');
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes qc:OK close ok hend end');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96619 "MOA T 96619"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    procedure B_route_ov_m3()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        P: TestPage "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        P.OpenView();
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try4(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try5(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
        Log.Add('end');
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 agr2 val21 set2 agr3 val31 set3 r0=3/Yes agr3 act1 agr3 agr3 agr2 agr1 shown h2 r1=3/Yes agr3 qc:OK close o' +
            'k hend end');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.GoToKey(3);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96621 "MOA T 96621"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    procedure B_route_ov_m1_enum()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        P: TestPage "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        P.OpenView();
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
        Log.Add('end');
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes row1 enumdone r3=1/Yes qc:OK close ok hend end');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96622 "MOA T 96622"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    procedure B_route_ov_m0_enum()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        P: TestPage "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        P.OpenView();
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
        Log.Add('end');
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 shown h2 r1=/ enumdone r3=/ qc:OK close ok hend end');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96623 "MOA T 96623"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    procedure B_route_ov_m1_cancel()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        P: TestPage "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        P.OpenView();
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('cancel') else Log.Add('cancel!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
        Log.Add('end');
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes cancel!TestActionNotFound:The built-in action = Cancel is no' +
            't found on the page. hend end');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.Cancel().Invoke();
    end;
}

codeunit 96625 "MOA T 96625"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_route_vr_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.Run();
        Log.Add('ran');
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 agr1 shown h2 r1=/ qc:OK close ok hend ran cur=0 curmark=0 mo=0 count=0 rows=');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96626 "MOA T 96626"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_route_vr_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.Run();
        Log.Add('ran');
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes qc:OK close ok hend ran cur=0 curmark=0 mo=0 count=0 rows=');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96627 "MOA T 96627"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_route_vr_m3()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.Run();
        Log.Add('ran');
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 agr2 val21 set2 agr3 val31 set3 r0=3/Yes agr3 act1 agr3 agr3 agr2 agr1 shown h2 r1=3/Yes agr3 qc:OK close o' +
            'k hend ran cur=0 curmark=0 mo=0 count=0 rows=');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try4(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try5(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.GoToKey(3);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96628 "MOA T 96628"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_route_vr_m1_enum()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.Run();
        Log.Add('ran');
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes row1 enumdone r3=1/Yes qc:OK close ok hend ran cur=0 curmark' +
            '=0 mo=0 count=0 rows=');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96629 "MOA T 96629"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_route_vr_m0_enum()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.Run();
        Log.Add('ran');
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 agr1 shown h2 r1=/ enumdone r3=/ qc:OK close ok hend ran cur=0 curmark=0 mo=0 count=0 rows=');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96631 "MOA T 96631"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_route_vr_m1_cancel()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.Run();
        Log.Add('ran');
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes cancel!TestActionNotFound:The built-in action = Cancel is no' +
            't found on the page. hend qc:OK close ran cur=0 curmark=0 mo=0 count=0 rows=');
        Observer.Verify();
    end;

    [PageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('cancel') else Log.Add('cancel!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.Cancel().Invoke();
    end;
}

codeunit 96632 "MOA T 96632"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_src_S_vl_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P1";
    begin
        Log.Reset(4, '', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            Row.No := I;
            Row.Alt := 1000 - I;
            Row.Insert();
        end;
        Commit();
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 shown h2 r1=/ ok!TestActionNotFound:The built-in action = OK is not found on the page. hend qc:Looku' +
            'pCancel close ans=LookupCancel cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P1")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P1")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P1")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P1")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96633 "MOA T 96633"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_src_S_vl_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P1";
    begin
        Log.Reset(4, '', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            Row.No := I;
            Row.Alt := 1000 - I;
            Row.Insert();
        end;
        Commit();
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes qc:LookupOK close ok hend ans=LookupOK cur=1 curmark=1 mo=1 ' +
            'count=1 rows=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P1")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P1")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P1")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P1")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P1")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96634 "MOA T 96634"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_src_S_vl_m3()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P1";
    begin
        Log.Reset(4, '', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            Row.No := I;
            Row.Alt := 1000 - I;
            Row.Insert();
        end;
        Commit();
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 agr2 val21 set2 agr3 val31 set3 r0=3/Yes agr3 act1 agr3 agr3 agr2 agr1 shown h2 r1=3/Yes agr3 qc:LookupOK c' +
            'lose ok hend ans=LookupOK cur=3 curmark=1 mo=1 count=3 rows=1;2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P1")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try4(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try5(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P1")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P1")
    begin
        P.GoToKey(2);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P1")
    begin
        P.GoToKey(3);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P1")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P1")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P1")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96635 "MOA T 96635"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    procedure B_src_S_oe_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        P: TestPage "MOA P1";
    begin
        Log.Reset(4, '', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            Row.No := I;
            Row.Alt := 1000 - I;
            Row.Insert();
        end;
        Commit();
        P.OpenEdit();
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
        Log.Add('end');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 shown h2 r1=/ qc:OK close ok hend end');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P1")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P1")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P1")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96636 "MOA T 96636"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    procedure B_src_S_oe_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        P: TestPage "MOA P1";
    begin
        Log.Reset(4, '', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            Row.No := I;
            Row.Alt := 1000 - I;
            Row.Insert();
        end;
        Commit();
        P.OpenEdit();
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
        Log.Add('end');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes qc:OK close ok hend end');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P1")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P1")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P1")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P1")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96637 "MOA T 96637"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    procedure B_src_S_oe_m3()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        P: TestPage "MOA P1";
    begin
        Log.Reset(4, '', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            Row.No := I;
            Row.Alt := 1000 - I;
            Row.Insert();
        end;
        Commit();
        P.OpenEdit();
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try4(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try5(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
        Log.Add('end');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 agr2 val21 set2 agr3 val31 set3 r0=3/Yes agr3 act1 agr3 agr3 agr2 agr1 shown h2 r1=3/Yes agr3 qc:OK close o' +
            'k hend end');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P1")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P1")
    begin
        P.GoToKey(2);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P1")
    begin
        P.GoToKey(3);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P1")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P1")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P1")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96638 "MOA T 96638"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_src_S_vl_m3_enum()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P1";
    begin
        Log.Reset(4, '', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            Row.No := I;
            Row.Alt := 1000 - I;
            Row.Insert();
        end;
        Commit();
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 agr2 val21 set2 agr3 val31 set3 r0=3/Yes agr3 act1 agr3 agr3 agr2 agr1 shown h2 r1=3/Yes row1 row2 row3 enu' +
            'mdone r3=3/Yes agr3 qc:LookupOK close ok hend ans=LookupOK cur=3 curmark=1 mo=1 count=3 rows=1;2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P1")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try4(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try5(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try6(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P1")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P1")
    begin
        P.GoToKey(2);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P1")
    begin
        P.GoToKey(3);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P1")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P1")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P1")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try6(var P: TestPage "MOA P1")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96639 "MOA T 96639"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_src_S_vl_later()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P1";
    begin
        Log.Reset(4, '2,3', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            Row.No := I;
            Row.Alt := 1000 - I;
            Row.Insert();
        end;
        Commit();
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h goto3 r0=3/Yes agr3 agr3 act1 agr3 agr3 agr2 shown h2 r1=3/Yes agr3 qc:LookupOK close ok hend ans=LookupOK cur=3 curma' +
            'rk=1 mo=1 count=2 rows=2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P1")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto3') else Log.Add('goto3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P1")
    begin
        P.GoToKey(3);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P1")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P1")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P1")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96641 "MOA T 96641"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_src_S_vl_unmarked()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P1";
    begin
        Log.Reset(4, '2,3', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            Row.No := I;
            Row.Alt := 1000 - I;
            Row.Insert();
        end;
        Commit();
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 agr2 agr2 agr3 agr2 shown h2 r1=2/Yes qc:LookupOK close ok hend ans=LookupOK cur=2 curmark=1 mo=1 co' +
            'unt=2 rows=2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P1")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P1")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P1")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P1")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96642 "MOA T 96642"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_src_CD_vl_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P2";
    begin
        Log.Reset(4, '', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            CodeRow.Code := 'C' + Format(1000 + I);
            CodeRow.No := I;
            CodeRow.Insert();
        end;
        Commit();
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=C1001/No agr1 act1 shown h2 r1=/ ok!TestActionNotFound:The built-in action = OK is not found on the page. hend qc:L' +
            'ookupCancel close ans=LookupCancel cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P2")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P2")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P2")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P2")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96644 "MOA T 96644"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_src_CD_vl_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P2";
    begin
        Log.Reset(4, '', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            CodeRow.Code := 'C' + Format(1000 + I);
            CodeRow.No := I;
            CodeRow.Insert();
        end;
        Commit();
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=C1001/Yes agr1 act1 agr1 agr1 shown h2 r1=C1001/Yes qc:LookupOK close ok hend ans=LookupOK cur=1 curmark' +
            '=1 mo=1 count=1 rows=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P2")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P2")
    begin
        P.GoToKey('C1001');
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P2")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P2")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P2")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96645 "MOA T 96645"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_src_CD_vl_m3()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P2";
    begin
        Log.Reset(4, '', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            CodeRow.Code := 'C' + Format(1000 + I);
            CodeRow.No := I;
            CodeRow.Insert();
        end;
        Commit();
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 agr2 val21 set2 agr3 val31 set3 r0=C1003/Yes agr3 act1 agr3 agr3 agr2 agr1 shown h2 r1=C1003/Yes agr3 qc:Lo' +
            'okupOK close ok hend ans=LookupOK cur=3 curmark=1 mo=1 count=3 rows=1;2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P2")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try4(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try5(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P2")
    begin
        P.GoToKey('C1001');
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P2")
    begin
        P.GoToKey('C1002');
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P2")
    begin
        P.GoToKey('C1003');
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P2")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P2")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P2")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96646 "MOA T 96646"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    procedure B_src_CD_oe_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        P: TestPage "MOA P2";
    begin
        Log.Reset(4, '', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            CodeRow.Code := 'C' + Format(1000 + I);
            CodeRow.No := I;
            CodeRow.Insert();
        end;
        Commit();
        P.OpenEdit();
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
        Log.Add('end');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=C1001/No agr1 act1 shown h2 r1=/ qc:OK close ok hend end');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P2")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P2")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P2")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96647 "MOA T 96647"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    procedure B_src_CD_oe_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        P: TestPage "MOA P2";
    begin
        Log.Reset(4, '', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            CodeRow.Code := 'C' + Format(1000 + I);
            CodeRow.No := I;
            CodeRow.Insert();
        end;
        Commit();
        P.OpenEdit();
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
        Log.Add('end');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=C1001/Yes agr1 act1 agr1 agr1 shown h2 r1=C1001/Yes qc:OK close ok hend end');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P2")
    begin
        P.GoToKey('C1001');
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P2")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P2")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P2")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96648 "MOA T 96648"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    procedure B_src_CD_oe_m3()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        P: TestPage "MOA P2";
    begin
        Log.Reset(4, '', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            CodeRow.Code := 'C' + Format(1000 + I);
            CodeRow.No := I;
            CodeRow.Insert();
        end;
        Commit();
        P.OpenEdit();
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try4(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try5(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
        Log.Add('end');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 agr2 val21 set2 agr3 val31 set3 r0=C1003/Yes agr3 act1 agr3 agr3 agr2 agr1 shown h2 r1=C1003/Yes agr3 qc:OK' +
            ' close ok hend end');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P2")
    begin
        P.GoToKey('C1001');
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P2")
    begin
        P.GoToKey('C1002');
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P2")
    begin
        P.GoToKey('C1003');
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P2")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P2")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P2")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96649 "MOA T 96649"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_src_CD_vl_m3_enum()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P2";
    begin
        Log.Reset(4, '', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            CodeRow.Code := 'C' + Format(1000 + I);
            CodeRow.No := I;
            CodeRow.Insert();
        end;
        Commit();
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 agr2 val21 set2 agr3 val31 set3 r0=C1003/Yes agr3 act1 agr3 agr3 agr2 agr1 shown h2 r1=C1003/Yes rowC1001 r' +
            'owC1002 rowC1003 enumdone r3=C1003/Yes agr3 qc:LookupOK close ok hend ans=LookupOK cur=3 curmark=1 mo=1 count=3 rows=1;2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P2")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try4(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try5(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try6(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P2")
    begin
        P.GoToKey('C1001');
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P2")
    begin
        P.GoToKey('C1002');
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P2")
    begin
        P.GoToKey('C1003');
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P2")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P2")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P2")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try6(var P: TestPage "MOA P2")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96650 "MOA T 96650"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_src_CD_vl_later()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P2";
    begin
        Log.Reset(4, '2,3', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            CodeRow.Code := 'C' + Format(1000 + I);
            CodeRow.No := I;
            CodeRow.Insert();
        end;
        Commit();
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h goto3 r0=C1003/Yes agr3 agr3 act1 agr3 agr3 agr2 shown h2 r1=C1003/Yes agr3 qc:LookupOK close ok hend ans=LookupOK cur' +
            '=3 curmark=1 mo=1 count=2 rows=2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P2")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto3') else Log.Add('goto3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P2")
    begin
        P.GoToKey('C1003');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P2")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P2")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P2")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96651 "MOA T 96651"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_src_CD_vl_unmarked()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P2";
    begin
        Log.Reset(4, '2,3', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            CodeRow.Code := 'C' + Format(1000 + I);
            CodeRow.No := I;
            CodeRow.Insert();
        end;
        Commit();
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=C1001/No agr1 act1 agr2 agr2 agr3 agr2 shown h2 r1=C1002/Yes qc:LookupOK close ok hend ans=LookupOK cur=2 curmark=1' +
            ' mo=1 count=2 rows=2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P2")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P2")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P2")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P2")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96653 "MOA T 96653"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_src_K2_vl_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P3";
    begin
        Log.Reset(4, '', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            Row.No := I;
            Row.Alt := 1000 - I;
            Row.Insert();
        end;
        Commit();
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr4 agr4 agr3 agr2 agr1 agr4 h r0=4/No agr4 act1 agr3 shown h2 r1=/ ok!TestActionNotFound:The built-in action = OK is not found on the page. hen' +
            'd qc:LookupCancel close ans=LookupCancel cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P3")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P3")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P3")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P3")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96654 "MOA T 96654"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_src_K2_vl_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P3";
    begin
        Log.Reset(4, '', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            Row.No := I;
            Row.Alt := 1000 - I;
            Row.Insert();
        end;
        Commit();
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr4 agr4 agr3 agr2 agr1 agr4 h agr1 val11 set1 r0=1/Yes agr1 act1 agr1 agr1 agr1 shown h2 r1=1/Yes qc:LookupOK close ok hend ans=LookupOK cur=1 ' +
            'curmark=1 mo=1 count=1 rows=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P3")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P3")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P3")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P3")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P3")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96655 "MOA T 96655"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_src_K2_vl_m3()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P3";
    begin
        Log.Reset(4, '', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            Row.No := I;
            Row.Alt := 1000 - I;
            Row.Insert();
        end;
        Commit();
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr4 agr4 agr3 agr2 agr1 agr4 h agr1 val11 set1 agr2 val21 set2 agr3 val31 set3 r0=3/Yes agr3 act1 agr3 agr3 agr3 agr2 agr1 agr3 shown h2 r1=3/Ye' +
            's qc:LookupOK close ok hend ans=LookupOK cur=3 curmark=1 mo=1 count=3 rows=3;2;1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P3")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try4(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try5(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P3")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P3")
    begin
        P.GoToKey(2);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P3")
    begin
        P.GoToKey(3);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P3")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P3")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P3")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96656 "MOA T 96656"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    procedure B_src_K2_oe_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        P: TestPage "MOA P3";
    begin
        Log.Reset(4, '', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            Row.No := I;
            Row.Alt := 1000 - I;
            Row.Insert();
        end;
        Commit();
        P.OpenEdit();
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
        Log.Add('end');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr4 agr4 agr3 agr2 agr1 agr4 h r0=4/No agr4 act1 agr3 shown h2 r1=/ qc:OK close ok hend end');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P3")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P3")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P3")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96657 "MOA T 96657"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    procedure B_src_K2_oe_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        P: TestPage "MOA P3";
    begin
        Log.Reset(4, '', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            Row.No := I;
            Row.Alt := 1000 - I;
            Row.Insert();
        end;
        Commit();
        P.OpenEdit();
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
        Log.Add('end');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr4 agr4 agr3 agr2 agr1 agr4 h agr1 val11 set1 r0=1/Yes agr1 act1 agr1 agr1 agr1 shown h2 r1=1/Yes qc:OK close ok hend end');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P3")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P3")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P3")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P3")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96658 "MOA T 96658"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    procedure B_src_K2_oe_m3()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        P: TestPage "MOA P3";
    begin
        Log.Reset(4, '', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            Row.No := I;
            Row.Alt := 1000 - I;
            Row.Insert();
        end;
        Commit();
        P.OpenEdit();
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try4(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try5(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
        Log.Add('end');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr4 agr4 agr3 agr2 agr1 agr4 h agr1 val11 set1 agr2 val21 set2 agr3 val31 set3 r0=3/Yes agr3 act1 agr3 agr3 agr3 agr2 agr1 agr3 shown h2 r1=3/Ye' +
            's qc:OK close ok hend end');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P3")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P3")
    begin
        P.GoToKey(2);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P3")
    begin
        P.GoToKey(3);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P3")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P3")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P3")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96659 "MOA T 96659"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_src_K2_vl_m3_enum()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P3";
    begin
        Log.Reset(4, '', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            Row.No := I;
            Row.Alt := 1000 - I;
            Row.Insert();
        end;
        Commit();
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr4 agr4 agr3 agr2 agr1 agr4 h agr1 val11 set1 agr2 val21 set2 agr3 val31 set3 r0=3/Yes agr3 act1 agr3 agr3 agr3 agr2 agr1 agr3 shown h2 r1=3/Ye' +
            's row3 row2 row1 enumdone r3=1/Yes agr1 qc:LookupOK close ok hend ans=LookupOK cur=1 curmark=1 mo=1 count=3 rows=3;2;1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P3")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try4(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try5(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try6(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P3")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P3")
    begin
        P.GoToKey(2);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P3")
    begin
        P.GoToKey(3);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P3")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P3")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P3")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try6(var P: TestPage "MOA P3")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96661 "MOA T 96661"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_src_K2_vl_later()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P3";
    begin
        Log.Reset(4, '2,3', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            Row.No := I;
            Row.Alt := 1000 - I;
            Row.Insert();
        end;
        Commit();
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr4 agr4 agr3 agr2 agr1 agr4 h goto3 r0=3/Yes agr3 agr3 act1 agr3 agr3 agr3 agr2 agr3 shown h2 r1=3/Yes qc:LookupOK close ok hend ans=LookupOK c' +
            'ur=3 curmark=1 mo=1 count=2 rows=3;2;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P3")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto3') else Log.Add('goto3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P3")
    begin
        P.GoToKey(3);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P3")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P3")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P3")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96662 "MOA T 96662"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_src_K2_vl_unmarked()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P3";
    begin
        Log.Reset(4, '2,3', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            Row.No := I;
            Row.Alt := 1000 - I;
            Row.Insert();
        end;
        Commit();
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr4 agr4 agr3 agr2 agr1 agr4 h r0=4/No agr4 act1 agr3 agr3 agr3 agr2 agr3 shown h2 r1=3/Yes qc:LookupOK close ok hend ans=LookupOK cur=3 curmark' +
            '=1 mo=1 count=2 rows=3;2;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P3")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P3")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P3")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P3")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96663 "MOA T 96663"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_src_DESC_vl_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P4";
    begin
        Log.Reset(4, '', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            Row.No := I;
            Row.Alt := 1000 - I;
            Row.Insert();
        end;
        Commit();
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr4 agr3 agr2 agr1 agr4 h r0=4/No agr4 act1 shown h2 r1=/ ok!TestActionNotFound:The built-in action = OK is not found on the page. hend qc:Looku' +
            'pCancel close ans=LookupCancel cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P4")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P4")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P4")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P4")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96664 "MOA T 96664"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_src_DESC_vl_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P4";
    begin
        Log.Reset(4, '', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            Row.No := I;
            Row.Alt := 1000 - I;
            Row.Insert();
        end;
        Commit();
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr4 agr3 agr2 agr1 agr4 h agr1 val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes qc:LookupOK close ok hend ans=LookupOK cur=1 curmark=1 ' +
            'mo=1 count=1 rows=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P4")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P4")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P4")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P4")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P4")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96665 "MOA T 96665"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_src_DESC_vl_m3()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P4";
    begin
        Log.Reset(4, '', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            Row.No := I;
            Row.Alt := 1000 - I;
            Row.Insert();
        end;
        Commit();
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr4 agr3 agr2 agr1 agr4 h agr1 val11 set1 agr2 val21 set2 agr3 val31 set3 r0=3/Yes agr3 act1 agr3 agr3 agr2 agr1 agr3 shown h2 r1=3/Yes qc:Looku' +
            'pOK close ok hend ans=LookupOK cur=3 curmark=1 mo=1 count=3 rows=3;2;1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P4")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try4(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try5(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P4")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P4")
    begin
        P.GoToKey(2);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P4")
    begin
        P.GoToKey(3);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P4")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P4")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P4")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96666 "MOA T 96666"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    procedure B_src_DESC_oe_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        P: TestPage "MOA P4";
    begin
        Log.Reset(4, '', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            Row.No := I;
            Row.Alt := 1000 - I;
            Row.Insert();
        end;
        Commit();
        P.OpenEdit();
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
        Log.Add('end');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr4 agr3 agr2 agr1 agr4 h r0=4/No agr4 act1 shown h2 r1=/ qc:OK close ok hend end');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P4")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P4")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P4")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96667 "MOA T 96667"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    procedure B_src_DESC_oe_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        P: TestPage "MOA P4";
    begin
        Log.Reset(4, '', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            Row.No := I;
            Row.Alt := 1000 - I;
            Row.Insert();
        end;
        Commit();
        P.OpenEdit();
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
        Log.Add('end');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr4 agr3 agr2 agr1 agr4 h agr1 val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes qc:OK close ok hend end');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P4")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P4")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P4")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P4")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96668 "MOA T 96668"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    procedure B_src_DESC_oe_m3()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        P: TestPage "MOA P4";
    begin
        Log.Reset(4, '', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            Row.No := I;
            Row.Alt := 1000 - I;
            Row.Insert();
        end;
        Commit();
        P.OpenEdit();
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try4(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try5(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
        Log.Add('end');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr4 agr3 agr2 agr1 agr4 h agr1 val11 set1 agr2 val21 set2 agr3 val31 set3 r0=3/Yes agr3 act1 agr3 agr3 agr2 agr1 agr3 shown h2 r1=3/Yes qc:OK cl' +
            'ose ok hend end');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P4")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P4")
    begin
        P.GoToKey(2);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P4")
    begin
        P.GoToKey(3);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P4")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P4")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P4")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96669 "MOA T 96669"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_src_DESC_vl_m3_enum()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P4";
    begin
        Log.Reset(4, '', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            Row.No := I;
            Row.Alt := 1000 - I;
            Row.Insert();
        end;
        Commit();
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr4 agr3 agr2 agr1 agr4 h agr1 val11 set1 agr2 val21 set2 agr3 val31 set3 r0=3/Yes agr3 act1 agr3 agr3 agr2 agr1 agr3 shown h2 r1=3/Yes row3 row' +
            '2 row1 enumdone r3=1/Yes agr1 qc:LookupOK close ok hend ans=LookupOK cur=1 curmark=1 mo=1 count=3 rows=3;2;1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P4")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try4(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try5(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try6(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P4")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P4")
    begin
        P.GoToKey(2);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P4")
    begin
        P.GoToKey(3);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P4")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P4")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P4")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try6(var P: TestPage "MOA P4")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96671 "MOA T 96671"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_src_DESC_vl_later()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P4";
    begin
        Log.Reset(4, '2,3', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            Row.No := I;
            Row.Alt := 1000 - I;
            Row.Insert();
        end;
        Commit();
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr4 agr3 agr2 agr1 agr4 h goto3 r0=3/Yes agr3 agr3 act1 agr3 agr3 agr2 agr3 shown h2 r1=3/Yes qc:LookupOK close ok hend ans=LookupOK cur=3 curma' +
            'rk=1 mo=1 count=2 rows=3;2;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P4")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto3') else Log.Add('goto3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P4")
    begin
        P.GoToKey(3);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P4")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P4")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P4")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96672 "MOA T 96672"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_src_DESC_vl_unmarked()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P4";
    begin
        Log.Reset(4, '2,3', 'read');
        Row.DeleteAll();
        CodeRow.DeleteAll();
        for I := 1 to 4 do begin
            Row.No := I;
            Row.Alt := 1000 - I;
            Row.Insert();
        end;
        Commit();
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Row.DeleteAll();
        CodeRow.DeleteAll();
        Commit();
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr4 agr3 agr2 agr1 agr4 h r0=4/No agr4 act1 agr3 agr3 agr2 agr3 shown h2 r1=3/Yes qc:LookupOK close ok hend ans=LookupOK cur=3 curmark=1 mo=1 co' +
            'unt=2 rows=3;2;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P4")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P4")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P4")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P4")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96673 "MOA T 96673"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_prop_i0_d0_e0_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P5";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 shown h2 r1=/ ok!TestActionNotFound:The built-in action = OK is not found on the page. hend qc:Looku' +
            'pCancel close ans=LookupCancel cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P5")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P5")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P5")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P5")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96674 "MOA T 96674"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_prop_i0_d0_e0_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P5";
    begin
        Log.Reset(4, '1', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes qc:LookupOK close ok hend ans=LookupOK cur=1 curmark=1 mo=1 count=1 row' +
            's=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P5")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P5")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P5")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P5")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96675 "MOA T 96675"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_prop_i0_d1_e1_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P6";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 shown h2 r1=/ ok!TestActionNotFound:The built-in action = OK is not found on the page. hend qc:Looku' +
            'pCancel close ans=LookupCancel cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P6")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P6")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P6")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P6")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96676 "MOA T 96676"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_prop_i0_d1_e1_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P6";
    begin
        Log.Reset(4, '1', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes qc:LookupOK close ok hend ans=LookupOK cur=1 curmark=1 mo=1 count=1 row' +
            's=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P6")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P6")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P6")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P6")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96677 "MOA T 96677"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_prop_i0_d1_e0_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P7";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 shown h2 r1=/ ok!TestActionNotFound:The built-in action = OK is not found on the page. hend qc:Looku' +
            'pCancel close ans=LookupCancel cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P7")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P7")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P7")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P7")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96678 "MOA T 96678"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_prop_i0_d1_e0_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P7";
    begin
        Log.Reset(4, '1', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes qc:LookupOK close ok hend ans=LookupOK cur=1 curmark=1 mo=1 count=1 row' +
            's=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P7")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P7")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P7")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P7")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96679 "MOA T 96679"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_prop_i1_d0_e1_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P8";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 shown h2 r1=/ ok!TestActionNotFound:The built-in action = OK is not found on the page. hend qc:Looku' +
            'pCancel close ans=LookupCancel cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P8")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P8")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P8")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P8")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96681 "MOA T 96681"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_prop_i1_d0_e1_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P8";
    begin
        Log.Reset(4, '1', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes qc:LookupOK close ok hend ans=LookupOK cur=1 curmark=1 mo=1 count=1 row' +
            's=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P8")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P8")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P8")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P8")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96682 "MOA T 96682"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_prop_i1_d0_e0_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P9";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 shown h2 r1=/ ok!TestActionNotFound:The built-in action = OK is not found on the page. hend qc:Looku' +
            'pCancel close ans=LookupCancel cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P9")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P9")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P9")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P9")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96683 "MOA T 96683"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_prop_i1_d0_e0_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P9";
    begin
        Log.Reset(4, '1', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes qc:LookupOK close ok hend ans=LookupOK cur=1 curmark=1 mo=1 count=1 row' +
            's=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P9")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P9")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P9")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P9")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96684 "MOA T 96684"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_prop_i1_d1_e1_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P10";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 shown h2 r1=/ ok!TestActionNotFound:The built-in action = OK is not found on the page. hend qc:Looku' +
            'pCancel close ans=LookupCancel cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P10")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P10")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P10")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P10")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96686 "MOA T 96686"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_prop_i1_d1_e1_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P10";
    begin
        Log.Reset(4, '1', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes qc:LookupOK close ok hend ans=LookupOK cur=1 curmark=1 mo=1 count=1 row' +
            's=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P10")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P10")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P10")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P10")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96687 "MOA T 96687"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_prop_i1_d1_e0_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P11";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 shown h2 r1=/ ok!TestActionNotFound:The built-in action = OK is not found on the page. hend qc:Looku' +
            'pCancel close ans=LookupCancel cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P11")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P11")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P11")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P11")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96688 "MOA T 96688"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_prop_i1_d1_e0_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P11";
    begin
        Log.Reset(4, '1', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes qc:LookupOK close ok hend ans=LookupOK cur=1 curmark=1 mo=1 count=1 row' +
            's=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P11")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P11")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P11")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P11")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96689 "MOA T 96689"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt1_first()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(6, '2', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr1 h goto2 r0=2/Yes agr2 agr2 act1 agr2 agr2 shown h2 r1=2/Yes qc:LookupOK close ok hend ans=LookupOK cur=2 curma' +
            'rk=1 mo=1 count=1 rows=2;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96691 "MOA T 96691"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt1_first_enum()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(6, '2', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr1 h goto2 r0=2/Yes agr2 agr2 act1 agr2 agr2 shown h2 r1=2/Yes row2 enumdone r3=2/Yes qc:LookupOK close ok hend a' +
            'ns=LookupOK cur=2 curmark=1 mo=1 count=1 rows=2;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96692 "MOA T 96692"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt1_unm()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(6, '2', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr1 h r0=1/No agr1 act1 agr2 agr2 shown h2 r1=2/Yes qc:LookupOK close ok hend ans=LookupOK cur=2 curmark=1 mo=1 co' +
            'unt=1 rows=2;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96693 "MOA T 96693"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt1_unm_enum()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(6, '2', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr1 h r0=1/No agr1 act1 agr2 agr2 shown h2 r1=2/Yes row2 enumdone r3=2/Yes qc:LookupOK close ok hend ans=LookupOK ' +
            'cur=2 curmark=1 mo=1 count=1 rows=2;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96694 "MOA T 96694"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt1_none_first()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P12";
    begin
        Log.Reset(6, '2', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open h goto2 r0=2/No act1 shown h2 r1=2/No qc:LookupOK close ok hend ans=LookupOK cur=2 curmark=1 mo=1 count=1 rows=2;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P12")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P12")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P12")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P12")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P12")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96740 "MOA T 96740"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt2_first()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(7, '2,3', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 h goto2 r0=2/Yes agr2 agr2 act1 agr2 agr2 agr3 agr2 shown h2 r1=2/Yes qc:LookupOK close ok hend ans=Looku' +
            'pOK cur=2 curmark=1 mo=1 count=2 rows=2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96742 "MOA T 96742"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt2_first_enum()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(7, '2,3', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 h goto2 r0=2/Yes agr2 agr2 act1 agr2 agr2 agr3 agr2 shown h2 r1=2/Yes row2 row3 enumdone r3=3/Yes agr3 qc' +
            ':LookupOK close ok hend ans=LookupOK cur=3 curmark=1 mo=1 count=2 rows=2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96746 "MOA T 96746"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt2_later()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(7, '2,3', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 h goto3 r0=3/Yes agr3 agr3 act1 agr3 agr3 agr2 shown h2 r1=3/Yes agr3 qc:LookupOK close ok hend ans=Looku' +
            'pOK cur=3 curmark=1 mo=1 count=2 rows=2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto3') else Log.Add('goto3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(3);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96749 "MOA T 96749"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt2_later_enum()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(7, '2,3', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 h goto3 r0=3/Yes agr3 agr3 act1 agr3 agr3 agr2 shown h2 r1=3/Yes row2 row3 enumdone r3=3/Yes agr3 qc:Look' +
            'upOK close ok hend ans=LookupOK cur=3 curmark=1 mo=1 count=2 rows=2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto3') else Log.Add('goto3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(3);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96750 "MOA T 96750"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt2_unm()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(7, '2,3', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 h r0=1/No agr1 act1 agr2 agr2 agr3 agr2 shown h2 r1=2/Yes qc:LookupOK close ok hend ans=LookupOK cur=2 cu' +
            'rmark=1 mo=1 count=2 rows=2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96751 "MOA T 96751"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt2_unm_enum()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(7, '2,3', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 h r0=1/No agr1 act1 agr2 agr2 agr3 agr2 shown h2 r1=2/Yes row2 row3 enumdone r3=3/Yes agr3 qc:LookupOK cl' +
            'ose ok hend ans=LookupOK cur=3 curmark=1 mo=1 count=2 rows=2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96752 "MOA T 96752"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt2_none_first()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P12";
    begin
        Log.Reset(7, '2,3', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open h goto2 r0=2/No act1 shown h2 r1=2/No qc:LookupOK close ok hend ans=LookupOK cur=2 curmark=1 mo=1 count=2 rows=2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P12")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P12")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P12")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P12")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P12")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96753 "MOA T 96753"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt19_first()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(24, '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr1 h goto2 r0=2/Yes agr2 agr2 ac' +
            't1 agr2 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr2 shown h2 r1=2/Yes qc:LookupOK c' +
            'lose ok hend ans=LookupOK cur=2 curmark=1 mo=1 count=19 rows=2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96754 "MOA T 96754"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt19_first_enum()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(24, '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr1 h goto2 r0=2/Yes agr2 agr2 ac' +
            't1 agr2 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr2 shown h2 r1=2/Yes row2 row3 row' +
            '4 row5 row6 row7 row8 row9 row10 row11 row12 row13 row14 row15 row16 row17 row18 row19 row20 enumdone r3=20/Yes agr20 qc:LookupOK close ok hend ans=Lo' +
            'okupOK cur=20 curmark=1 mo=1 count=19 rows=2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96755 "MOA T 96755"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt19_later()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(24, '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr1 h agr19 agr20 agr21 agr22 agr' +
            '23 agr24 goto20 r0=20/Yes agr20 agr20 act1 agr20 agr20 agr19 agr18 agr17 agr16 agr15 agr14 agr13 agr12 agr11 agr10 agr9 agr8 agr7 agr6 agr5 agr4 agr3 ' +
            'agr2 shown h2 r1=20/Yes agr20 qc:LookupOK close ok hend ans=LookupOK cur=20 curmark=1 mo=1 count=19 rows=2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19' +
            ';20;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto20') else Log.Add('goto20!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(20);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96756 "MOA T 96756"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt19_later_enum()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(24, '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr1 h agr19 agr20 agr21 agr22 agr' +
            '23 agr24 goto20 r0=20/Yes agr20 agr20 act1 agr20 agr20 agr19 agr18 agr17 agr16 agr15 agr14 agr13 agr12 agr11 agr10 agr9 agr8 agr7 agr6 agr5 agr4 agr3 ' +
            'agr2 shown h2 r1=20/Yes row2 row3 row4 row5 row6 row7 row8 row9 row10 row11 row12 row13 row14 row15 row16 row17 row18 row19 row20 enumdone r3=20/Yes a' +
            'gr20 qc:LookupOK close ok hend ans=LookupOK cur=20 curmark=1 mo=1 count=19 rows=2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto20') else Log.Add('goto20!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(20);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96757 "MOA T 96757"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt19_unm()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(24, '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr1 h r0=1/No agr1 act1 agr2 agr2' +
            ' agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr2 shown h2 r1=2/Yes qc:LookupOK close ok hend' +
            ' ans=LookupOK cur=2 curmark=1 mo=1 count=19 rows=2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96758 "MOA T 96758"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt19_unm_enum()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(24, '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr1 h r0=1/No agr1 act1 agr2 agr2' +
            ' agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr2 shown h2 r1=2/Yes row2 row3 row4 row5 row6 ' +
            'row7 row8 row9 row10 row11 row12 row13 row14 row15 row16 row17 row18 row19 row20 enumdone r3=20/Yes agr20 qc:LookupOK close ok hend ans=LookupOK cur=2' +
            '0 curmark=1 mo=1 count=19 rows=2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96759 "MOA T 96759"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt19_none_first()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P12";
    begin
        Log.Reset(24, '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open h goto2 r0=2/No act1 shown h2 r1=2/No qc:LookupOK close ok hend ans=LookupOK cur=2 curmark=1 mo=1 count=19 rows=2;3;4;5;6;7;8;9;10;11;12;13;14;15' +
            ';16;17;18;19;20;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P12")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P12")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P12")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P12")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P12")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96760 "MOA T 96760"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt20_first()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(25, '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr1 h goto2 r0=2/Yes agr2 agr2 ac' +
            't1 agr2 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr21 agr2 shown h2 r1=2/Yes qc:Look' +
            'upOK close ok hend ans=LookupOK cur=2 curmark=1 mo=1 count=20 rows=2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;21;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96761 "MOA T 96761"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt20_first_enum()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(25, '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr1 h goto2 r0=2/Yes agr2 agr2 ac' +
            't1 agr2 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr21 agr2 shown h2 r1=2/Yes row2 ro' +
            'w3 row4 row5 row6 row7 row8 row9 row10 row11 row12 row13 row14 row15 row16 row17 row18 row19 row20 row21 enumdone r3=21/Yes agr21 qc:LookupOK close ok' +
            ' hend ans=LookupOK cur=21 curmark=1 mo=1 count=20 rows=2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;21;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96762 "MOA T 96762"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt20_later()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(25, '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr1 h agr19 agr20 agr21 agr22 agr' +
            '23 agr24 agr25 goto21 r0=21/Yes agr21 agr21 act1 agr21 agr21 agr20 agr19 agr18 agr17 agr16 agr15 agr14 agr13 agr12 agr11 agr10 agr9 agr8 agr7 agr6 agr' +
            '5 agr4 agr3 agr2 shown h2 r1=21/Yes agr21 qc:LookupOK close ok hend ans=LookupOK cur=21 curmark=1 mo=1 count=20 rows=2;3;4;5;6;7;8;9;10;11;12;13;14;15' +
            ';16;17;18;19;20;21;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto21') else Log.Add('goto21!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(21);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96763 "MOA T 96763"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt20_later_enum()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(25, '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr1 h agr19 agr20 agr21 agr22 agr' +
            '23 agr24 agr25 goto21 r0=21/Yes agr21 agr21 act1 agr21 agr21 agr20 agr19 agr18 agr17 agr16 agr15 agr14 agr13 agr12 agr11 agr10 agr9 agr8 agr7 agr6 agr' +
            '5 agr4 agr3 agr2 shown h2 r1=21/Yes row2 row3 row4 row5 row6 row7 row8 row9 row10 row11 row12 row13 row14 row15 row16 row17 row18 row19 row20 row21 en' +
            'umdone r3=21/Yes agr21 qc:LookupOK close ok hend ans=LookupOK cur=21 curmark=1 mo=1 count=20 rows=2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;21;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto21') else Log.Add('goto21!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(21);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96764 "MOA T 96764"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt20_unm()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(25, '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr1 h r0=1/No agr1 act1 agr2 agr2' +
            ' agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr21 agr2 shown h2 r1=2/Yes qc:LookupOK close o' +
            'k hend ans=LookupOK cur=2 curmark=1 mo=1 count=20 rows=2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;21;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96766 "MOA T 96766"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt20_unm_enum()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(25, '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr1 h r0=1/No agr1 act1 agr2 agr2' +
            ' agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr21 agr2 shown h2 r1=2/Yes row2 row3 row4 row5' +
            ' row6 row7 row8 row9 row10 row11 row12 row13 row14 row15 row16 row17 row18 row19 row20 row21 enumdone r3=21/Yes agr21 qc:LookupOK close ok hend ans=Lo' +
            'okupOK cur=21 curmark=1 mo=1 count=20 rows=2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;21;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96767 "MOA T 96767"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt20_none_first()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P12";
    begin
        Log.Reset(25, '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open h goto2 r0=2/No act1 shown h2 r1=2/No qc:LookupOK close ok hend ans=LookupOK cur=2 curmark=1 mo=1 count=20 rows=2;3;4;5;6;7;8;9;10;11;12;13;14;15' +
            ';16;17;18;19;20;21;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P12")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P12")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P12")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P12")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P12")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96768 "MOA T 96768"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt21_first()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(26, '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr1 h goto2 r0=2/Yes agr2 agr2 ac' +
            't1 agr2 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr21 agr2 shown h2 r1=2/Yes qc:Look' +
            'upOK close ok hend ans=LookupOK cur=2 curmark=1 mo=1 count=21 rows=2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;21;22;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96769 "MOA T 96769"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt21_first_enum()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(26, '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr1 h goto2 r0=2/Yes agr2 agr2 ac' +
            't1 agr2 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr21 agr2 shown h2 r1=2/Yes row2 ro' +
            'w3 row4 row5 row6 row7 row8 row9 row10 row11 row12 row13 row14 row15 row16 row17 row18 row19 row20 agr20 agr21 agr22 row21 row22 enumdone r3=22/Yes qc' +
            ':LookupOK close ok hend ans=LookupOK cur=22 curmark=1 mo=1 count=21 rows=2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;21;22;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96770 "MOA T 96770"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt21_later()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(26, '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr1 h agr19 agr20 agr21 agr22 agr' +
            '23 agr24 agr25 agr26 goto22 r0=22/Yes agr22 agr22 act1 agr22 agr22 agr21 agr20 agr19 agr18 agr17 agr16 agr15 agr14 agr13 agr12 agr11 agr10 agr9 agr8 a' +
            'gr7 agr6 agr5 agr4 agr3 agr2 shown h2 r1=22/Yes agr22 qc:LookupOK close ok hend ans=LookupOK cur=22 curmark=1 mo=1 count=21 rows=2;3;4;5;6;7;8;9;10;11' +
            ';12;13;14;15;16;17;18;19;20;21;22;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto22') else Log.Add('goto22!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(22);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96771 "MOA T 96771"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt21_later_enum()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(26, '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr1 h agr19 agr20 agr21 agr22 agr' +
            '23 agr24 agr25 agr26 goto22 r0=22/Yes agr22 agr22 act1 agr22 agr22 agr21 agr20 agr19 agr18 agr17 agr16 agr15 agr14 agr13 agr12 agr11 agr10 agr9 agr8 a' +
            'gr7 agr6 agr5 agr4 agr3 agr2 shown h2 r1=22/Yes row2 row3 row4 row5 row6 row7 row8 row9 row10 row11 row12 row13 row14 row15 row16 row17 row18 row19 ro' +
            'w20 row21 row22 enumdone r3=22/Yes agr22 qc:LookupOK close ok hend ans=LookupOK cur=22 curmark=1 mo=1 count=21 rows=2;3;4;5;6;7;8;9;10;11;12;13;14;15;' +
            '16;17;18;19;20;21;22;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto22') else Log.Add('goto22!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(22);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96773 "MOA T 96773"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt21_unm()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(26, '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr1 h r0=1/No agr1 act1 agr2 agr2' +
            ' agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr21 agr2 shown h2 r1=2/Yes qc:LookupOK close o' +
            'k hend ans=LookupOK cur=2 curmark=1 mo=1 count=21 rows=2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;21;22;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96774 "MOA T 96774"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt21_unm_enum()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(26, '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr1 h r0=1/No agr1 act1 agr2 agr2' +
            ' agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr21 agr2 shown h2 r1=2/Yes row2 row3 row4 row5' +
            ' row6 row7 row8 row9 row10 row11 row12 row13 row14 row15 row16 row17 row18 row19 row20 agr20 agr21 agr22 row21 row22 enumdone r3=22/Yes qc:LookupOK cl' +
            'ose ok hend ans=LookupOK cur=22 curmark=1 mo=1 count=21 rows=2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;21;22;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96776 "MOA T 96776"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt21_none_first()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P12";
    begin
        Log.Reset(26, '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open h goto2 r0=2/No act1 shown h2 r1=2/No qc:LookupOK close ok hend ans=LookupOK cur=2 curmark=1 mo=1 count=21 rows=2;3;4;5;6;7;8;9;10;11;12;13;14;15' +
            ';16;17;18;19;20;21;22;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P12")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P12")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P12")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P12")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P12")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96777 "MOA T 96777"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt60_first()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(65, '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr1 h goto2 r0=2/Yes agr2 agr2 ac' +
            't1 agr2 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr21 agr2 shown h2 r1=2/Yes qc:Look' +
            'upOK close ok hend ans=LookupOK cur=2 curmark=1 mo=1 count=60 rows=2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;21;22;23;24;25;26;27;28;29;30;31;3' +
            '2;33;34;35;36;37;38;39;40;41;42;43;44;45;46;47;48;49;50;51;52;53;54;55;56;57;58;59;60;61;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96778 "MOA T 96778"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt60_first_enum()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(65, '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr1 h goto2 r0=2/Yes agr2 agr2 ac' +
            't1 agr2 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr21 agr2 shown h2 r1=2/Yes row2 ro' +
            'w3 row4 row5 row6 row7 row8 row9 row10 row11 row12 row13 row14 row15 row16 row17 row18 row19 row20 agr20 agr21 agr22 agr23 agr24 agr25 agr26 agr27 agr' +
            '28 agr29 agr30 agr31 agr32 agr33 agr34 agr35 agr36 agr37 agr38 agr39 agr40 agr41 row21 row22 row23 row24 row25 row26 row27 row28 row29 row30 row31 row' +
            '32 row33 row34 row35 row36 row37 row38 row39 row40 agr40 agr41 agr42 agr43 agr44 agr45 agr46 agr47 agr48 agr49 agr50 agr51 agr52 agr53 agr54 agr55 agr' +
            '56 agr57 agr58 agr59 agr60 agr61 row41 row42 row43 row44 row45 row46 row47 row48 row49 row50 row51 row52 row53 row54 row55 row56 row57 row58 row59 row' +
            '60 agr60 agr61 row61 enumdone r3=61/Yes agr61 qc:LookupOK close ok hend ans=LookupOK cur=61 curmark=1 mo=1 count=60 rows=2;3;4;5;6;7;8;9;10;11;12;13;1' +
            '4;15;16;17;18;19;20;21;22;23;24;25;26;27;28;29;30;31;32;33;34;35;36;37;38;39;40;41;42;43;44;45;46;47;48;49;50;51;52;53;54;55;56;57;58;59;60;61;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96779 "MOA T 96779"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt60_later()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(65, '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr1 h agr19 agr20 agr21 agr22 agr' +
            '23 agr24 agr25 agr26 agr27 agr28 agr29 agr30 agr31 agr32 agr33 agr34 agr35 agr36 agr37 agr38 agr39 agr40 agr39 agr40 agr41 agr42 agr43 agr44 agr45 agr' +
            '46 agr47 agr48 agr49 agr50 agr51 agr52 agr53 agr54 agr55 agr56 agr57 agr58 agr59 agr60 agr59 agr60 agr61 agr62 agr63 agr64 agr65 goto61 r0=61/Yes agr6' +
            '1 agr61 act1 agr61 agr61 agr60 agr59 agr58 agr57 agr56 agr55 agr54 agr53 agr52 agr51 agr50 agr49 agr48 agr47 agr46 agr45 agr44 agr43 agr42 agr41 shown' +
            ' h2 r1=61/Yes agr61 qc:LookupOK close ok hend ans=LookupOK cur=61 curmark=1 mo=1 count=60 rows=2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;21;22;' +
            '23;24;25;26;27;28;29;30;31;32;33;34;35;36;37;38;39;40;41;42;43;44;45;46;47;48;49;50;51;52;53;54;55;56;57;58;59;60;61;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto61') else Log.Add('goto61!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(61);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96780 "MOA T 96780"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt60_later_enum()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(65, '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr1 h agr19 agr20 agr21 agr22 agr' +
            '23 agr24 agr25 agr26 agr27 agr28 agr29 agr30 agr31 agr32 agr33 agr34 agr35 agr36 agr37 agr38 agr39 agr40 agr39 agr40 agr41 agr42 agr43 agr44 agr45 agr' +
            '46 agr47 agr48 agr49 agr50 agr51 agr52 agr53 agr54 agr55 agr56 agr57 agr58 agr59 agr60 agr59 agr60 agr61 agr62 agr63 agr64 agr65 goto61 r0=61/Yes agr6' +
            '1 agr61 act1 agr61 agr61 agr60 agr59 agr58 agr57 agr56 agr55 agr54 agr53 agr52 agr51 agr50 agr49 agr48 agr47 agr46 agr45 agr44 agr43 agr42 agr41 shown' +
            ' h2 r1=61/Yes agr61 agr41 agr40 agr39 agr38 agr37 agr36 agr35 agr34 agr33 agr32 agr31 agr30 agr29 agr28 agr27 agr26 agr25 agr24 agr23 agr22 agr21 agr2' +
            '0 agr19 agr18 agr17 agr16 agr15 agr14 agr13 agr12 agr11 agr10 agr9 agr8 agr7 agr6 agr5 agr4 agr3 agr2 row2 row3 row4 row5 row6 row7 row8 row9 row10 ro' +
            'w11 row12 row13 row14 row15 row16 row17 row18 row19 row20 row21 row22 row23 row24 row25 row26 row27 row28 row29 row30 row31 row32 row33 row34 row35 ro' +
            'w36 row37 row38 row39 row40 row41 row42 row43 row44 row45 row46 row47 row48 row49 row50 row51 row52 row53 row54 row55 row56 row57 row58 row59 row60 ro' +
            'w61 enumdone r3=61/Yes agr61 qc:LookupOK close ok hend ans=LookupOK cur=61 curmark=1 mo=1 count=60 rows=2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;' +
            '20;21;22;23;24;25;26;27;28;29;30;31;32;33;34;35;36;37;38;39;40;41;42;43;44;45;46;47;48;49;50;51;52;53;54;55;56;57;58;59;60;61;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto61') else Log.Add('goto61!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(61);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96781 "MOA T 96781"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt60_unm()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(65, '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr1 h r0=1/No agr1 act1 agr2 agr2' +
            ' agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr21 agr2 shown h2 r1=2/Yes qc:LookupOK close o' +
            'k hend ans=LookupOK cur=2 curmark=1 mo=1 count=60 rows=2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;21;22;23;24;25;26;27;28;29;30;31;32;33;34;35;3' +
            '6;37;38;39;40;41;42;43;44;45;46;47;48;49;50;51;52;53;54;55;56;57;58;59;60;61;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96782 "MOA T 96782"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt60_unm_enum()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(65, '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr1 h r0=1/No agr1 act1 agr2 agr2' +
            ' agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr21 agr2 shown h2 r1=2/Yes row2 row3 row4 row5' +
            ' row6 row7 row8 row9 row10 row11 row12 row13 row14 row15 row16 row17 row18 row19 row20 agr20 agr21 agr22 agr23 agr24 agr25 agr26 agr27 agr28 agr29 agr' +
            '30 agr31 agr32 agr33 agr34 agr35 agr36 agr37 agr38 agr39 agr40 agr41 row21 row22 row23 row24 row25 row26 row27 row28 row29 row30 row31 row32 row33 row' +
            '34 row35 row36 row37 row38 row39 row40 agr40 agr41 agr42 agr43 agr44 agr45 agr46 agr47 agr48 agr49 agr50 agr51 agr52 agr53 agr54 agr55 agr56 agr57 agr' +
            '58 agr59 agr60 agr61 row41 row42 row43 row44 row45 row46 row47 row48 row49 row50 row51 row52 row53 row54 row55 row56 row57 row58 row59 row60 agr60 agr' +
            '61 row61 enumdone r3=61/Yes agr61 qc:LookupOK close ok hend ans=LookupOK cur=61 curmark=1 mo=1 count=60 rows=2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;1' +
            '8;19;20;21;22;23;24;25;26;27;28;29;30;31;32;33;34;35;36;37;38;39;40;41;42;43;44;45;46;47;48;49;50;51;52;53;54;55;56;57;58;59;60;61;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96783 "MOA T 96783"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt60_none_first()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P12";
    begin
        Log.Reset(65, '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open h goto2 r0=2/No act1 shown h2 r1=2/No qc:LookupOK close ok hend ans=LookupOK cur=2 curmark=1 mo=1 count=60 rows=2;3;4;5;6;7;8;9;10;11;12;13;14;15' +
            ';16;17;18;19;20;21;22;23;24;25;26;27;28;29;30;31;32;33;34;35;36;37;38;39;40;41;42;43;44;45;46;47;48;49;50;51;52;53;54;55;56;57;58;59;60;61;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P12")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P12")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P12")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P12")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P12")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96784 "MOA T 96784"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt1_noact()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(6, '2', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr1 h goto2 r0=2/Yes h2 r1=2/Yes agr2 qc:LookupOK close ok hend ans=LookupOK cur=2 curmark=1 mo=0 count=6 rows=1;2' +
            ';3;4;5;6;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96786 "MOA T 96786"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt21_noact()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(26, '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr1 h goto2 r0=2/Yes h2 r1=2/Yes ' +
            'agr2 qc:LookupOK close ok hend ans=LookupOK cur=2 curmark=1 mo=0 count=26 rows=1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;21;22;23;24;25;26;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96787 "MOA T 96787"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt60_noact()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(65, '2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr1 h goto2 r0=2/Yes h2 r1=2/Yes ' +
            'agr2 qc:LookupOK close ok hend ans=LookupOK cur=2 curmark=1 mo=0 count=65 rows=1;2;3;4;5;6;7;8;9;10;11;12;13;14;15;16;17;18;19;20;21;22;23;24;25;26;27' +
            ';28;29;30;31;32;33;34;35;36;37;38;39;40;41;42;43;44;45;46;47;48;49;50;51;52;53;54;55;56;57;58;59;60;61;62;63;64;65;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96788 "MOA T 96788"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cnt0_unm()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(5, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr1 h r0=1/No agr1 act1 shown h2 r1=/ ok!TestActionNotFound:The built-in action = OK is not found on the page. hend qc:' +
            'LookupCancel close ans=LookupCancel cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96789 "MOA T 96789"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cb_ext_none_read()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P13";
    begin
        Log.Reset(5, '2,3', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open extagr1 extagr2 extagr3 extagr4 extagr5 extagr1 h goto2 r0=2/No extagr2 extagr2 act1 extagr2 extagr2 extagr3 extagr2 shown h2 r1=2/No row2 row3 e' +
            'numdone r3=3/No extagr3 qc:LookupOK close ok hend ans=LookupOK cur=3 curmark=1 mo=1 count=2 rows=2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P13")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P13")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P13")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P13")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P13")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P13")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96792 "MOA T 96792"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cb_ext_none_mark()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P13";
    begin
        Log.Reset(5, '2,3', 'mark');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open extagr1 extagr2 extagr3 extagr4 extagr5 extagr1 h goto2 r0=2/No extagr2 extagr2 act1 extagr2 unmark2 extagr3 shown h2 r1=3/No row3 enumdone r3=3/' +
            'No qc:LookupOK close ok hend ans=LookupOK cur=3 curmark=1 mo=1 count=1 rows=3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P13")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P13")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P13")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P13")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P13")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P13")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96793 "MOA T 96793"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cb_ext_none_filter()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P13";
    begin
        Log.Reset(5, '2,3', 'filter');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open extagr1 extagr2 extagr3 extagr4 extagr5 extagr1 h goto2 r0=2/No extagr2 extagr2 act1 extagr2 filter extagr2 shown h2 r1=2/No row2 enumdone r3=2/N' +
            'o qc:LookupOK close ok hend ans=LookupOK cur=2 curmark=1 mo=1 count=1 rows=2;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P13")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P13")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P13")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P13")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P13")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P13")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96794 "MOA T 96794"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cb_ext_none_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P13";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open extagr1 extagr2 extagr3 extagr4 extagr1 h r0=1/No extagr1 act1 shown h2 r1=/ ok!TestActionNotFound:The built-in action = OK is not found on the p' +
            'age. hend qc:LookupCancel close ans=LookupCancel cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P13")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P13")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P13")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P13")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96795 "MOA T 96795"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cb_ext_none_m1set()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P13";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open extagr1 extagr2 extagr3 extagr4 extagr1 h val11 set1 r0=1/Yes extagr1 act1 extagr1 extagr1 shown h2 r1=1/Yes qc:LookupOK close ok hend ans=Lookup' +
            'OK cur=1 curmark=1 mo=1 count=1 rows=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P13")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P13")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P13")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P13")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P13")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96796 "MOA T 96796"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cb_ext_agr_read()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P14";
    begin
        Log.Reset(5, '2,3', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 extagr1 agr2 extagr2 agr3 extagr3 agr4 extagr4 agr5 extagr5 agr1 extagr1 h goto2 r0=2/Yes agr2 extagr2 agr2 extagr2 act1 agr2 extagr2 agr2 e' +
            'xtagr2 agr3 extagr3 agr2 extagr2 shown h2 r1=2/Yes row2 row3 enumdone r3=3/Yes agr3 extagr3 qc:LookupOK close ok hend ans=LookupOK cur=3 curmark=1 mo=' +
            '1 count=2 rows=2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P14")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P14")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P14")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P14")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P14")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P14")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96797 "MOA T 96797"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cb_ext_agr_mark()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P14";
    begin
        Log.Reset(5, '2,3', 'mark');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 extagr1 agr2 extagr2 agr3 extagr3 agr4 extagr4 agr5 extagr5 agr1 extagr1 h goto2 r0=2/Yes agr2 extagr2 agr2 extagr2 act1 agr2 extagr2 unmark' +
            '2 agr3 extagr3 shown h2 r1=3/Yes row3 enumdone r3=3/Yes qc:LookupOK close ok hend ans=LookupOK cur=3 curmark=1 mo=1 count=1 rows=3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P14")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P14")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P14")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P14")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P14")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P14")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96798 "MOA T 96798"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cb_ext_agr_filter()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P14";
    begin
        Log.Reset(5, '2,3', 'filter');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 extagr1 agr2 extagr2 agr3 extagr3 agr4 extagr4 agr5 extagr5 agr1 extagr1 h goto2 r0=2/Yes agr2 extagr2 agr2 extagr2 act1 agr2 extagr2 filter' +
            ' agr2 extagr2 shown h2 r1=2/Yes row2 enumdone r3=2/Yes qc:LookupOK close ok hend ans=LookupOK cur=2 curmark=1 mo=1 count=1 rows=2;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P14")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P14")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P14")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P14")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P14")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P14")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96799 "MOA T 96799"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cb_ext_agr_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P14";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 extagr1 agr2 extagr2 agr3 extagr3 agr4 extagr4 agr1 extagr1 h r0=1/No agr1 extagr1 act1 shown h2 r1=/ ok!TestActionNotFound:The built-in act' +
            'ion = OK is not found on the page. hend qc:LookupCancel close ans=LookupCancel cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P14")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P14")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P14")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P14")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96800 "MOA T 96800"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cb_ext_agr_m1set()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P14";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 extagr1 agr2 extagr2 agr3 extagr3 agr4 extagr4 agr1 extagr1 h val11 set1 r0=1/Yes agr1 extagr1 act1 agr1 extagr1 agr1 extagr1 shown h2 r1=1/' +
            'Yes qc:LookupOK close ok hend ans=LookupOK cur=1 curmark=1 mo=1 count=1 rows=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P14")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P14")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P14")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P14")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P14")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96801 "MOA T 96801"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cb_sub_none_read()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P15";
    begin
        Log.Reset(5, '2,3', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open subagr1 subagr2 subagr3 subagr4 subagr5 subagr1 h goto2 r0=2/No subagr2 subagr2 act1 subagr2 subagr2 subagr3 subagr2 shown h2 r1=2/No row2 row3 e' +
            'numdone r3=3/No subagr3 qc:LookupOK close ok hend ans=LookupOK cur=3 curmark=1 mo=1 count=2 rows=2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P15")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P15")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P15")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P15")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P15")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P15")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96802 "MOA T 96802"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cb_sub_none_mark()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P15";
    begin
        Log.Reset(5, '2,3', 'mark');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open subagr1 subagr2 subagr3 subagr4 subagr5 subagr1 h goto2 r0=2/No subagr2 subagr2 act1 subagr2 unmark2 subagr3 shown h2 r1=3/No row3 enumdone r3=3/' +
            'No qc:LookupOK close ok hend ans=LookupOK cur=3 curmark=1 mo=1 count=1 rows=3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P15")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P15")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P15")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P15")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P15")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P15")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96803 "MOA T 96803"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cb_sub_none_filter()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P15";
    begin
        Log.Reset(5, '2,3', 'filter');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open subagr1 subagr2 subagr3 subagr4 subagr5 subagr1 h goto2 r0=2/No subagr2 subagr2 act1 subagr2 filter subagr2 shown h2 r1=2/No row2 enumdone r3=2/N' +
            'o qc:LookupOK close ok hend ans=LookupOK cur=2 curmark=1 mo=1 count=1 rows=2;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P15")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P15")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P15")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P15")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P15")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P15")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96804 "MOA T 96804"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cb_sub_none_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P15";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open subagr1 subagr2 subagr3 subagr4 subagr1 h r0=1/No subagr1 act1 shown h2 r1=/ ok!TestActionNotFound:The built-in action = OK is not found on the p' +
            'age. hend qc:LookupCancel close ans=LookupCancel cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P15")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P15")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P15")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P15")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96805 "MOA T 96805"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cb_sub_none_m1set()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P15";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open subagr1 subagr2 subagr3 subagr4 subagr1 h val11 set1 r0=1/Yes subagr1 act1 subagr1 subagr1 shown h2 r1=1/Yes qc:LookupOK close ok hend ans=Lookup' +
            'OK cur=1 curmark=1 mo=1 count=1 rows=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P15")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P15")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P15")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P15")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P15")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96806 "MOA T 96806"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cb_sub_agr_read()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P16";
    begin
        Log.Reset(5, '2,3', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 subagr1 agr2 subagr2 agr3 subagr3 agr4 subagr4 agr5 subagr5 agr1 subagr1 h goto2 r0=2/Yes agr2 subagr2 agr2 subagr2 act1 agr2 subagr2 agr2 s' +
            'ubagr2 agr3 subagr3 agr2 subagr2 shown h2 r1=2/Yes row2 row3 enumdone r3=3/Yes agr3 subagr3 qc:LookupOK close ok hend ans=LookupOK cur=3 curmark=1 mo=' +
            '1 count=2 rows=2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P16")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P16")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P16")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P16")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P16")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P16")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96807 "MOA T 96807"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cb_sub_agr_mark()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P16";
    begin
        Log.Reset(5, '2,3', 'mark');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 subagr1 agr2 subagr2 agr3 subagr3 agr4 subagr4 agr5 subagr5 agr1 subagr1 h goto2 r0=2/Yes agr2 subagr2 agr2 subagr2 act1 agr2 subagr2 unmark' +
            '2 agr3 subagr3 shown h2 r1=3/Yes row3 enumdone r3=3/Yes qc:LookupOK close ok hend ans=LookupOK cur=3 curmark=1 mo=1 count=1 rows=3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P16")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P16")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P16")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P16")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P16")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P16")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96823 "MOA T 96823"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cb_sub_agr_filter()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P16";
    begin
        Log.Reset(5, '2,3', 'filter');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 subagr1 agr2 subagr2 agr3 subagr3 agr4 subagr4 agr5 subagr5 agr1 subagr1 h goto2 r0=2/Yes agr2 subagr2 agr2 subagr2 act1 agr2 subagr2 filter' +
            ' agr2 subagr2 shown h2 r1=2/Yes row2 enumdone r3=2/Yes qc:LookupOK close ok hend ans=LookupOK cur=2 curmark=1 mo=1 count=1 rows=2;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P16")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P16")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P16")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P16")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P16")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P16")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96824 "MOA T 96824"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cb_sub_agr_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P16";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 subagr1 agr2 subagr2 agr3 subagr3 agr4 subagr4 agr1 subagr1 h r0=1/No agr1 subagr1 act1 shown h2 r1=/ ok!TestActionNotFound:The built-in act' +
            'ion = OK is not found on the page. hend qc:LookupCancel close ans=LookupCancel cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P16")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P16")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P16")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P16")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96825 "MOA T 96825"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cb_sub_agr_m1set()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P16";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 subagr1 agr2 subagr2 agr3 subagr3 agr4 subagr4 agr1 subagr1 h val11 set1 r0=1/Yes agr1 subagr1 act1 agr1 subagr1 agr1 subagr1 shown h2 r1=1/' +
            'Yes qc:LookupOK close ok hend ans=LookupOK cur=1 curmark=1 mo=1 count=1 rows=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P16")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P16")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P16")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P16")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P16")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96826 "MOA T 96826"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cb_page_agr_read()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(5, '2,3', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr1 h goto2 r0=2/Yes agr2 agr2 act1 agr2 agr2 agr3 agr2 shown h2 r1=2/Yes row2 row3 enumdone r3=3/Yes agr3 qc:LookupOK ' +
            'close ok hend ans=LookupOK cur=3 curmark=1 mo=1 count=2 rows=2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96827 "MOA T 96827"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cb_page_agr_mark()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(5, '2,3', 'mark');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr1 h goto2 r0=2/Yes agr2 agr2 act1 agr2 unmark2 agr3 shown h2 r1=3/Yes row3 enumdone r3=3/Yes qc:LookupOK close ok hen' +
            'd ans=LookupOK cur=3 curmark=1 mo=1 count=1 rows=3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96828 "MOA T 96828"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cb_page_agr_filter()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(5, '2,3', 'filter');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr5 agr1 h goto2 r0=2/Yes agr2 agr2 act1 agr2 filter agr2 shown h2 r1=2/Yes row2 enumdone r3=2/Yes qc:LookupOK close ok hend' +
            ' ans=LookupOK cur=2 curmark=1 mo=1 count=1 rows=2;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96829 "MOA T 96829"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cb_page_agr_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 shown h2 r1=/ ok!TestActionNotFound:The built-in action = OK is not found on the page. hend qc:Looku' +
            'pCancel close ans=LookupCancel cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96846 "MOA T 96846"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cb_page_agr_m1set()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes qc:LookupOK close ok hend ans=LookupOK cur=1 curmark=1 mo=1 ' +
            'count=1 rows=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96870 "MOA T 96870"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cb_page_agcr_read()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P17";
    begin
        Log.Reset(5, '2,3', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agcr1 h agcr2 goto2 r0=2/No act1 agcr2 shown h2 r1=2/No row2 agcr3 row3 enumdone r3=3/No qc:LookupOK close ok hend ans=LookupOK cur=3 curmark=1 m' +
            'o=1 count=2 rows=2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P17")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P17")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P17")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P17")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P17")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P17")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96871 "MOA T 96871"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cb_page_agcr_mark()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P17";
    begin
        Log.Reset(5, '2,3', 'mark');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agcr1 h agcr2 goto2 r0=2/No act1 agcr2 unmark2 shown h2 r1=2/No row2 agcr3 row3 enumdone r3=3/No qc:LookupOK close ok hend ans=LookupOK cur=3 cur' +
            'mark=1 mo=1 count=1 rows=3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P17")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P17")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P17")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P17")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P17")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P17")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96872 "MOA T 96872"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cb_page_agcr_filter()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P17";
    begin
        Log.Reset(5, '2,3', 'filter');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agcr1 h agcr2 goto2 r0=2/No act1 agcr2 filter shown h2 r1=2/No row2 agcr2 row2 enumdone r3=2/No qc:LookupOK close ok hend ans=LookupOK cur=2 curm' +
            'ark=1 mo=1 count=1 rows=2;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P17")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('goto2') else Log.Add('goto2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P17")
    begin
        P.GoToKey(2);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P17")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P17")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P17")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P17")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96873 "MOA T 96873"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cb_page_agcr_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P17";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agcr1 h r0=1/No act1 agcr0 shown h2 r1=/ ok!TestActionNotFound:The built-in action = OK is not found on the page. hend qc:LookupCancel close ans=' +
            'LookupCancel cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P17")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P17")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P17")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P17")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96874 "MOA T 96874"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_cb_page_agcr_m1set()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P17";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agcr1 h val11 set1 r0=1/Yes act1 agcr1 shown h2 r1=1/Yes qc:LookupOK close ok hend ans=LookupOK cur=1 curmark=1 mo=1 count=1 rows=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P17")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P17")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P17")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P17")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P17")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96875 "MOA T 96875"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_trig_none_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P12";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open h r0=1/No act1 shown h2 r1=/ ok!TestActionNotFound:The built-in action = OK is not found on the page. hend qc:LookupCancel close ans=LookupCancel' +
            ' cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P12")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P12")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P12")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P12")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96876 "MOA T 96876"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_trig_none_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P12";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open h val11 set1 r0=1/Yes act1 shown h2 r1=1/Yes qc:LookupOK close ok hend ans=LookupOK cur=1 curmark=1 mo=1 count=1 rows=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P12")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P12")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P12")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P12")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P12")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96877 "MOA T 96877"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_trig_none_m3()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P12";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open h val11 set1 val21 set2 val31 set3 r0=3/Yes act1 shown h2 r1=3/Yes qc:LookupOK close ok hend ans=LookupOK cur=3 curmark=1 mo=1 count=3 rows=1;2;3' +
            ';');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P12")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try4(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try5(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P12")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P12")
    begin
        P.GoToKey(2);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P12")
    begin
        P.GoToKey(3);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P12")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P12")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P12")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96878 "MOA T 96878"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_trig_agcr_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P17";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agcr1 h r0=1/No act1 agcr0 shown h2 r1=/ ok!TestActionNotFound:The built-in action = OK is not found on the page. hend qc:LookupCancel close ans=' +
            'LookupCancel cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P17")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P17")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P17")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P17")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96879 "MOA T 96879"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_trig_agcr_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P17";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agcr1 h val11 set1 r0=1/Yes act1 agcr1 shown h2 r1=1/Yes qc:LookupOK close ok hend ans=LookupOK cur=1 curmark=1 mo=1 count=1 rows=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P17")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P17")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P17")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P17")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P17")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96880 "MOA T 96880"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_trig_agcr_m3()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P17";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agcr1 h val11 set1 agcr2 val21 set2 agcr1 agcr2 agcr3 val31 set3 r0=3/Yes act1 agcr3 shown h2 r1=3/Yes qc:LookupOK close ok hend ans=LookupOK cur' +
            '=3 curmark=1 mo=1 count=3 rows=1;2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P17")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try4(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try5(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P17")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P17")
    begin
        P.GoToKey(2);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P17")
    begin
        P.GoToKey(3);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P17")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P17")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P17")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96881 "MOA T 96881"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_trig_both_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P18";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 agr1 agcr1 h r0=1/No agr1 act1 agcr0 shown h2 r1=/ ok!TestActionNotFound:The built-in action = OK is not found on the pa' +
            'ge. hend qc:LookupCancel close ans=LookupCancel cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P18")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P18")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P18")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P18")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96882 "MOA T 96882"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_trig_both_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P18";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 agr1 agcr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 agr1 agcr1 shown h2 r1=1/Yes qc:LookupOK close ok hend ans=LookupOK' +
            ' cur=1 curmark=1 mo=1 count=1 rows=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P18")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P18")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P18")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P18")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P18")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96883 "MOA T 96883"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_trig_both_m3()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P18";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 agr1 agcr1 h val11 set1 agr2 agr2 agcr2 val21 set2 agr1 agr1 agcr1 agr2 agr2 agcr2 agr3 agr3 agcr3 val31 set3 r0=3/Yes a' +
            'gr3 act1 agr3 agr3 agr2 agr1 agr3 agr3 agcr3 shown h2 r1=3/Yes qc:LookupOK close ok hend ans=LookupOK cur=3 curmark=1 mo=1 count=3 rows=1;2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P18")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try4(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try5(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P18")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P18")
    begin
        P.GoToKey(2);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P18")
    begin
        P.GoToKey(3);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P18")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P18")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P18")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96884 "MOA T 96884"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_part_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P19";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 shown h2 r1=/ ok!TestActionNotFound:The built-in action = OK is not found on the page. hend qc:Looku' +
            'pCancel close ans=LookupCancel cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P19")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P19")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P19")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P19")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96885 "MOA T 96885"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_part_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P19";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes qc:LookupOK close ok hend ans=LookupOK cur=1 curmark=1 mo=1 ' +
            'count=1 rows=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P19")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P19")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P19")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P19")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P19")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96886 "MOA T 96886"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_part_m3()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P19";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 agr2 val21 set2 agr3 val31 set3 r0=3/Yes agr3 act1 agr3 agr3 agr2 agr1 shown h2 r1=3/Yes agr3 qc:LookupOK c' +
            'lose ok hend ans=LookupOK cur=3 curmark=1 mo=1 count=3 rows=1;2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P19")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try4(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try5(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P19")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P19")
    begin
        P.GoToKey(2);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P19")
    begin
        P.GoToKey(3);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P19")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P19")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P19")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96887 "MOA T 96887"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_part_m1_enum()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P19";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes row1 enumdone r3=1/Yes qc:LookupOK close ok hend ans=LookupO' +
            'K cur=1 curmark=1 mo=1 count=1 rows=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P19")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('enumdone') else Log.Add('enumdone!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P19")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P19")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P19")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P19")
    begin
        if P.First() then
            repeat
                Log.Add('row' + P.Number.Value());
            until not P.Next();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P19")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96888 "MOA T 96888"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_first_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 shown h2 r1=/ 0 first r3=/ ok!TestActionNotFound:The built-in action = OK is not found on the page. ' +
            'hend qc:LookupCancel close ans=LookupCancel cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('first') else Log.Add('first!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        Log.Add(Format(P.First(), 0, 2));
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96889 "MOA T 96889"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_first_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes 1 first r3=1/Yes qc:LookupOK close ok hend ans=LookupOK cur=' +
            '1 curmark=1 mo=1 count=1 rows=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('first') else Log.Add('first!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        Log.Add(Format(P.First(), 0, 2));
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96890 "MOA T 96890"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_first_m3()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 agr2 val21 set2 agr3 val31 set3 r0=3/Yes agr3 act1 agr3 agr3 agr2 agr1 shown h2 r1=3/Yes 1 first r3=1/Yes q' +
            'c:LookupOK close ok hend ans=LookupOK cur=1 curmark=1 mo=1 count=3 rows=1;2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try4(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try5(P) then Log.Add('first') else Log.Add('first!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try6(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.GoToKey(3);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P0")
    begin
        Log.Add(Format(P.First(), 0, 2));
    end;

    [TryFunction]
    local procedure Try6(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96891 "MOA T 96891"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_next_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 shown h2 r1=/ 0 next r3=/ ok!TestActionNotFound:The built-in action = OK is not found on the page. h' +
            'end qc:LookupCancel close ans=LookupCancel cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('next') else Log.Add('next!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        Log.Add(Format(P.Next(), 0, 2));
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96892 "MOA T 96892"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_next_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes 0 next r3=1/Yes qc:LookupOK close ok hend ans=LookupOK cur=1' +
            ' curmark=1 mo=1 count=1 rows=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('next') else Log.Add('next!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        Log.Add(Format(P.Next(), 0, 2));
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96893 "MOA T 96893"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_next_m3()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 agr2 val21 set2 agr3 val31 set3 r0=3/Yes agr3 act1 agr3 agr3 agr2 agr1 shown h2 r1=3/Yes 0 next r3=3/Yes ag' +
            'r3 qc:LookupOK close ok hend ans=LookupOK cur=3 curmark=1 mo=1 count=3 rows=1;2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try4(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try5(P) then Log.Add('next') else Log.Add('next!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try6(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.GoToKey(3);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P0")
    begin
        Log.Add(Format(P.Next(), 0, 2));
    end;

    [TryFunction]
    local procedure Try6(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96894 "MOA T 96894"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_last_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 shown h2 r1=/ 0 last r3=/ ok!TestActionNotFound:The built-in action = OK is not found on the page. h' +
            'end qc:LookupCancel close ans=LookupCancel cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('last') else Log.Add('last!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        Log.Add(Format(P.Last(), 0, 2));
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96898 "MOA T 96898"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_last_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes 1 last r3=1/Yes qc:LookupOK close ok hend ans=LookupOK cur=1' +
            ' curmark=1 mo=1 count=1 rows=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('last') else Log.Add('last!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        Log.Add(Format(P.Last(), 0, 2));
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96899 "MOA T 96899"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_last_m3()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 agr2 val21 set2 agr3 val31 set3 r0=3/Yes agr3 act1 agr3 agr3 agr2 agr1 shown h2 r1=3/Yes 1 last r3=3/Yes ag' +
            'r3 qc:LookupOK close ok hend ans=LookupOK cur=3 curmark=1 mo=1 count=3 rows=1;2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try4(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try5(P) then Log.Add('last') else Log.Add('last!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try6(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.GoToKey(3);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P0")
    begin
        Log.Add(Format(P.Last(), 0, 2));
    end;

    [TryFunction]
    local procedure Try6(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96905 "MOA T 96905"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_gomarked_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 shown h2 r1=/ 0 gomarked r3=/ ok!TestActionNotFound:The built-in action = OK is not found on the pag' +
            'e. hend qc:LookupCancel close ans=LookupCancel cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('gomarked') else Log.Add('gomarked!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        Log.Add(Format(P.GoToKey(2), 0, 2));
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96906 "MOA T 96906"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_gomarked_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes 1 gomarked r3=1/Yes qc:LookupOK close ok hend ans=LookupOK c' +
            'ur=1 curmark=1 mo=1 count=1 rows=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('gomarked') else Log.Add('gomarked!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        Log.Add(Format(P.GoToKey(1), 0, 2));
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96907 "MOA T 96907"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_gomarked_m3()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 agr2 val21 set2 agr3 val31 set3 r0=3/Yes agr3 act1 agr3 agr3 agr2 agr1 shown h2 r1=3/Yes 1 gomarked r3=3/Ye' +
            's agr3 qc:LookupOK close ok hend ans=LookupOK cur=3 curmark=1 mo=1 count=3 rows=1;2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try4(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try5(P) then Log.Add('gomarked') else Log.Add('gomarked!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try6(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.GoToKey(3);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P0")
    begin
        Log.Add(Format(P.GoToKey(3), 0, 2));
    end;

    [TryFunction]
    local procedure Try6(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96908 "MOA T 96908"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_gounmarked_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 shown h2 r1=/ 0 gounmarked r3=/ ok!TestActionNotFound:The built-in action = OK is not found on the p' +
            'age. hend qc:LookupCancel close ans=LookupCancel cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('gounmarked') else Log.Add('gounmarked!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        Log.Add(Format(P.GoToKey(4), 0, 2));
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96909 "MOA T 96909"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_gounmarked_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes 0 gounmarked r3=1/Yes qc:LookupOK close ok hend ans=LookupOK' +
            ' cur=1 curmark=1 mo=1 count=1 rows=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('gounmarked') else Log.Add('gounmarked!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        Log.Add(Format(P.GoToKey(4), 0, 2));
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96914 "MOA T 96914"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_gounmarked_m3()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 agr2 val21 set2 agr3 val31 set3 r0=3/Yes agr3 act1 agr3 agr3 agr2 agr1 shown h2 r1=3/Yes 0 gounmarked r3=3/' +
            'Yes agr3 qc:LookupOK close ok hend ans=LookupOK cur=3 curmark=1 mo=1 count=3 rows=1;2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try4(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try5(P) then Log.Add('gounmarked') else Log.Add('gounmarked!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try6(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.GoToKey(3);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P0")
    begin
        Log.Add(Format(P.GoToKey(4), 0, 2));
    end;

    [TryFunction]
    local procedure Try6(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96915 "MOA T 96915"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_new_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 shown h2 r1=/ new!DB:ClientInsertDenied:New method failed because Insert is not allowed. Page = PRB ' +
            'P0, Id = 50501. r3=/ ok!TestActionNotFound:The built-in action = OK is not found on the page. hend qc:LookupCancel close ans=LookupCancel cur=0 curmar' +
            'k=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('new') else Log.Add('new!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96919 "MOA T 96919"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_new_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes new!DB:ClientInsertDenied:New method failed because Insert i' +
            's not allowed. Page = PRB P0, Id = 50501. r3=1/Yes qc:LookupOK close ok hend ans=LookupOK cur=1 curmark=1 mo=1 count=1 rows=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('new') else Log.Add('new!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96938 "MOA T 96938"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_new_m3()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 agr2 val21 set2 agr3 val31 set3 r0=3/Yes agr3 act1 agr3 agr3 agr2 agr1 shown h2 r1=3/Yes new!DB:ClientInser' +
            'tDenied:New method failed because Insert is not allowed. Page = PRB P0, Id = 50501. r3=3/Yes agr3 qc:LookupOK close ok hend ans=LookupOK cur=3 curmark' +
            '=1 mo=1 count=3 rows=1;2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try4(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try5(P) then Log.Add('new') else Log.Add('new!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try6(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.GoToKey(3);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P0")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure Try6(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96939 "MOA T 96939"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_newset_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 shown h2 r1=/ newset!DB:ClientInsertDenied:New method failed because Insert is not allowed. Page = P' +
            'RB P0, Id = 50501. r2=/ val01 write!TestRowNotFound:The row does not exist on the TestPage. r3=/ ok!TestActionNotFound:The built-in action = OK is not' +
            ' found on the page. hend qc:LookupCancel close ans=LookupCancel cur=0 curmark=1 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('newset') else Log.Add('newset!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r2=' + Seen) else Log.Add('r2!' + GetLastErrorCode());
        if Try3(P) then Log.Add('write') else Log.Add('write!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96945 "MOA T 96945"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_newset_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes newset!DB:ClientInsertDenied:New method failed because Inser' +
            't is not allowed. Page = PRB P0, Id = 50501. r2=1/Yes val11 write r3=1/Yes qc:LookupOK close ok hend ans=LookupOK cur=1 curmark=1 mo=1 count=1 rows=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('newset') else Log.Add('newset!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r2=' + Seen) else Log.Add('r2!' + GetLastErrorCode());
        if Try4(P) then Log.Add('write') else Log.Add('write!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try5(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96946 "MOA T 96946"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_newset_m3()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 agr2 val21 set2 agr3 val31 set3 r0=3/Yes agr3 act1 agr3 agr3 agr2 agr1 shown h2 r1=3/Yes newset!DB:ClientIn' +
            'sertDenied:New method failed because Insert is not allowed. Page = PRB P0, Id = 50501. r2=3/Yes agr3 val31 write r3=3/Yes qc:LookupOK close ok hend an' +
            's=LookupOK cur=3 curmark=1 mo=1 count=3 rows=1;2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try4(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try5(P) then Log.Add('newset') else Log.Add('newset!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r2=' + Seen) else Log.Add('r2!' + GetLastErrorCode());
        if Try6(P) then Log.Add('write') else Log.Add('write!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try7(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.GoToKey(3);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P0")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure Try6(var P: TestPage "MOA P0")
    begin
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try7(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96947 "MOA T 96947"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_setmark_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 shown h2 r1=/ val00 setmark!TestRowNotFound:The row does not exist on the TestPage. r3=/ ok!TestActi' +
            'onNotFound:The built-in action = OK is not found on the page. hend qc:LookupCancel close ans=LookupCancel cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('setmark') else Log.Add('setmark!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Mark.SetValue(false);
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96948 "MOA T 96948"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_setmark_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes val10 setmark r3=1/No qc:LookupOK close ok hend ans=LookupOK' +
            ' cur=1 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('setmark') else Log.Add('setmark!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.Mark.SetValue(false);
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96949 "MOA T 96949"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_setmark_m3()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 agr2 val21 set2 agr3 val31 set3 r0=3/Yes agr3 act1 agr3 agr3 agr2 agr1 shown h2 r1=3/Yes agr3 val30 setmark' +
            ' r3=3/No qc:LookupOK close ok hend ans=LookupOK cur=3 curmark=0 mo=1 count=2 rows=1;2;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try4(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try5(P) then Log.Add('setmark') else Log.Add('setmark!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try6(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.GoToKey(3);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P0")
    begin
        P.Mark.SetValue(false);
    end;

    [TryFunction]
    local procedure Try6(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96950 "MOA T 96950"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_toggle_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 shown h2 r1=/ act0 agr1 agr2 agr3 agr4 agr1 toggle r3=1/No qc:LookupOK close ok hend ans=LookupOK cu' +
            'r=1 curmark=0 mo=0 count=4 rows=1;2;3;4;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('toggle') else Log.Add('toggle!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96951 "MOA T 96951"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_toggle_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes agr1 act0 agr1 agr1 agr2 agr3 agr4 agr1 toggle r3=1/Yes qc:L' +
            'ookupOK close ok hend ans=LookupOK cur=1 curmark=1 mo=0 count=4 rows=1;2;3;4;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('toggle') else Log.Add('toggle!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96952 "MOA T 96952"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_toggle_m3()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 agr2 val21 set2 agr3 val31 set3 r0=3/Yes agr3 act1 agr3 agr3 agr2 agr1 shown h2 r1=3/Yes agr3 agr3 act0 agr' +
            '3 agr3 agr4 agr3 agr2 agr1 toggle r3=3/Yes agr3 qc:LookupOK close ok hend ans=LookupOK cur=3 curmark=1 mo=0 count=4 rows=1;2;3;4;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try4(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try5(P) then Log.Add('toggle') else Log.Add('toggle!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try6(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.GoToKey(3);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try6(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96953 "MOA T 96953"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_cancel_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 shown h2 r1=/ qc:LookupCancel close cancel hend ans=LookupCancel cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('cancel') else Log.Add('cancel!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Cancel().Invoke();
    end;
}

codeunit 96954 "MOA T 96954"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_cancel_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes agr1 qc:LookupCancel close cancel hend ans=LookupCancel cur=' +
            '1 curmark=1 mo=1 count=1 rows=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('cancel') else Log.Add('cancel!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.Cancel().Invoke();
    end;
}

codeunit 96955 "MOA T 96955"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_cancel_m3()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 agr2 val21 set2 agr3 val31 set3 r0=3/Yes agr3 act1 agr3 agr3 agr2 agr1 shown h2 r1=3/Yes agr3 agr3 qc:Looku' +
            'pCancel close cancel hend ans=LookupCancel cur=3 curmark=1 mo=1 count=3 rows=1;2;3;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try4(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try5(P) then Log.Add('cancel') else Log.Add('cancel!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.GoToKey(3);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P0")
    begin
        P.Cancel().Invoke();
    end;
}

codeunit 96956 "MOA T 96956"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_new_ins_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P8";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 shown h2 r1=/ new r3=0/ qc:LookupOK close ok hend ans=LookupOK cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P8")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('new') else Log.Add('new!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P8")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P8")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P8")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P8")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96957 "MOA T 96957"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_new_ins_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P8";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes new r3=0/Yes qc:LookupOK close ok hend ans=LookupOK cur=0 cu' +
            'rmark=0 mo=1 count=1 rows=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P8")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('new') else Log.Add('new!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P8")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P8")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P8")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P8")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P8")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96958 "MOA T 96958"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_newset_ins_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P8";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 shown h2 r1=/ newset r2=0/ val01 write r3=0/Yes qc:LookupOK close ok hend ans=LookupOK cur=0 curmark' +
            '=1 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P8")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('newset') else Log.Add('newset!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r2=' + Seen) else Log.Add('r2!' + GetLastErrorCode());
        if Try3(P) then Log.Add('write') else Log.Add('write!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P8")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P8")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P8")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P8")
    begin
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P8")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96959 "MOA T 96959"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_op_newset_ins_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P8";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes newset r2=0/Yes val01 write r3=0/Yes qc:LookupOK close ok he' +
            'nd ans=LookupOK cur=0 curmark=1 mo=1 count=1 rows=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P8")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('newset') else Log.Add('newset!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r2=' + Seen) else Log.Add('r2!' + GetLastErrorCode());
        if Try4(P) then Log.Add('write') else Log.Add('write!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r3=' + Seen) else Log.Add('r3!' + GetLastErrorCode());
        if Try5(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P8")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P8")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P8")
    begin
        P.Show.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P8")
    begin
        P.New();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P8")
    begin
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try5(var P: TestPage "MOA P8")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96963 "MOA T 96963"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_act_updf_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 shown h2 r1=/ ok!TestActionNotFound:The built-in action = OK is not found on the page. hend qc:Looku' +
            'pCancel close ans=LookupCancel cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.ShowUpdF.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96964 "MOA T 96964"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_act_updf_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes qc:LookupOK close ok hend ans=LookupOK cur=1 curmark=1 mo=1 ' +
            'count=1 rows=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.ShowUpdF.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96965 "MOA T 96965"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_act_updt_m0()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 shown h2 r1=/ ok!TestActionNotFound:The built-in action = OK is not found on the page. hend qc:Looku' +
            'pCancel close ans=LookupCancel cur=0 curmark=0 mo=1 count=0 rows=');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try1(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.ShowUpdT.Invoke();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96966 "MOA T 96966"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_act_updt_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes agr1 act1 agr1 agr1 shown h2 r1=1/Yes qc:LookupOK close ok hend ans=LookupOK cur=1 curmark=1 mo=1 ' +
            'count=1 rows=1;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        if Try2(P) then Log.Add('shown') else Log.Add('shown!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try3(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.ShowUpdT.Invoke();
    end;

    [TryFunction]
    local procedure Try3(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96967 "MOA T 96967"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_ctl_agr_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes h2 r1=1/Yes qc:LookupOK close ok hend ans=LookupOK cur=1 curmark=1 mo=0 count=4 rows=1;2;3;4;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96968 "MOA T 96968"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_ctl_agr_m3()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 agr2 val21 set2 agr3 val31 set3 r0=3/Yes h2 r1=3/Yes qc:LookupOK close ok hend ans=LookupOK cur=3 curmark=1' +
            ' mo=0 count=4 rows=1;2;3;4;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P0")
    begin
        P.GoToKey(2);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.GoToKey(3);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96969 "MOA T 96969"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_ctl_agcr_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P17";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agcr1 h val11 set1 r0=1/Yes h2 r1=1/Yes qc:LookupOK close ok hend ans=LookupOK cur=1 curmark=1 mo=0 count=4 rows=1;2;3;4;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P17")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P17")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P17")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P17")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96970 "MOA T 96970"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_ctl_agcr_m3()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P17";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agcr1 h val11 set1 agcr2 val21 set2 agcr1 agcr2 agcr3 val31 set3 r0=3/Yes h2 r1=3/Yes qc:LookupOK close ok hend ans=LookupOK cur=3 curmark=1 mo=0' +
            ' count=4 rows=1;2;3;4;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P17")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P17")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P17")
    begin
        P.GoToKey(2);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P17")
    begin
        P.GoToKey(3);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P17")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P17")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96971 "MOA T 96971"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_ctl_both_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P18";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 agr1 agcr1 h val11 set1 r0=1/Yes h2 r1=1/Yes qc:LookupOK close ok hend ans=LookupOK cur=1 curmark=1 mo=0 count=4 rows=1;' +
            '2;3;4;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P18")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P18")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P18")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P18")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96972 "MOA T 96972"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_ctl_both_m3()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P18";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 agr1 agcr1 h val11 set1 agr2 agr2 agcr2 val21 set2 agr1 agr1 agcr1 agr2 agr2 agcr2 agr3 agr3 agcr3 val31 set3 r0=3/Yes h' +
            '2 r1=3/Yes qc:LookupOK close ok hend ans=LookupOK cur=3 curmark=1 mo=0 count=4 rows=1;2;3;4;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P18")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P18")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P18")
    begin
        P.GoToKey(2);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P18")
    begin
        P.GoToKey(3);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P18")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P18")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96973 "MOA T 96973"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_ctl_none_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P12";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open h val11 set1 r0=1/Yes h2 r1=1/Yes qc:LookupOK close ok hend ans=LookupOK cur=1 curmark=1 mo=0 count=4 rows=1;2;3;4;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P12")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P12")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P12")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P12")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96974 "MOA T 96974"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_ctl_none_m3()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P12";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open h val11 set1 val21 set2 val31 set3 r0=3/Yes h2 r1=3/Yes qc:LookupOK close ok hend ans=LookupOK cur=3 curmark=1 mo=0 count=4 rows=1;2;3;4;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P12")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try1(P) then Log.Add('set2') else Log.Add('set2!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if Try2(P) then Log.Add('set3') else Log.Add('set3!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try4(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P12")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try1(var P: TestPage "MOA P12")
    begin
        P.GoToKey(2);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P12")
    begin
        P.GoToKey(3);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P12")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try4(var P: TestPage "MOA P12")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96975 "MOA T 96975"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    procedure B_ctl_oe_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        P: TestPage "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        P.OpenEdit();
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
        Log.Add('end');
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes h2 r1=1/Yes qc:OK close ok hend end');
        Observer.Verify();
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96976 "MOA T 96976"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_ctl_vm_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P0";
    begin
        Log.Reset(4, '', 'read');
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open agr1 agr2 agr3 agr4 agr1 h val11 set1 r0=1/Yes h2 r1=1/Yes qc:OK close ok hend ans=OK cur=1 curmark=1 mo=0 count=4 rows=1;2;3;4;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P0")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P0")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P0")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P0")
    begin
        P.OK().Invoke();
    end;
}

codeunit 96977 "MOA T 96977"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "MOA Log";
        Answer: Action;
        Seen: Text;
        I: Integer;

    [Test]
    [HandlerFunctions('HH')]
    procedure B_ctl_ext_m1()
    var
        Row: Record "MOA Int";
        CodeRow: Record "MOA Code";
        Sel: Page "MOA P13";
    begin
        Log.Reset(4, '', 'read');
        Sel.LookupMode(true);
        Answer := Sel.RunModal();
        Log.Add('ans=' + Format(Answer));
        Log.Add(Sel.Caller());
        Observer.Observe('log', Log.Get());
        Observer.Expect('log',
            'open extagr1 extagr2 extagr3 extagr4 extagr1 h val11 set1 r0=1/Yes h2 r1=1/Yes qc:LookupOK close ok hend ans=LookupOK cur=1 curmark=1 mo=0 count=4 row' +
            's=1;2;3;4;');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HH(var P: TestPage "MOA P13")
    begin
        Log.Add('h');
        if Try0(P) then Log.Add('set1') else Log.Add('set1!' + GetLastErrorCode() + ':' + GetLastErrorText());
        if TryRead(P) then Log.Add('r0=' + Seen) else Log.Add('r0!' + GetLastErrorCode());
        Log.Add('h2');
        if TryRead(P) then Log.Add('r1=' + Seen) else Log.Add('r1!' + GetLastErrorCode());
        if Try2(P) then Log.Add('ok') else Log.Add('ok!' + GetLastErrorCode() + ':' + GetLastErrorText());
        Log.Add('hend');
    end;

    [TryFunction]
    local procedure Try0(var P: TestPage "MOA P13")
    begin
        P.GoToKey(1);
        P.Mark.SetValue(true);
    end;

    [TryFunction]
    local procedure TryRead(var P: TestPage "MOA P13")
    begin
        Seen := P.Number.Value() + '/' + P.Mark.Value();
    end;

    [TryFunction]
    local procedure Try2(var P: TestPage "MOA P13")
    begin
        P.OK().Invoke();
    end;
}
