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
// singleinstance-shared-on-purpose: every test codeunit resets all fields of the log before it uses it.

codeunit 75879 "MOA Log"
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

table 75904 "MOA Int"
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

table 75905 "MOA Code"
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

page 75906 "MOA Part"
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
page 75907 "MOA P0"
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

page 75908 "MOA P1"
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

page 75909 "MOA P2"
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

page 75910 "MOA P3"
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

page 75911 "MOA P4"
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

page 75912 "MOA P5"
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

page 75913 "MOA P6"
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

page 75914 "MOA P7"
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

page 75916 "MOA P8"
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

page 75917 "MOA P9"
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

page 75918 "MOA P10"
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

page 75919 "MOA P11"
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

page 75923 "MOA P12"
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

page 75944 "MOA P13"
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

pageextension 75946 "MOA P13 Ext" extends "MOA P13"
{
    trigger OnAfterGetRecord()
    var
        Log: Codeunit "MOA Log";
    begin
        Log.Add('extagr' + Format(Rec.Number));
        Log.Callback(Rec);
    end;
}

page 75947 "MOA P14"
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

pageextension 75948 "MOA P14 Ext" extends "MOA P14"
{
    trigger OnAfterGetRecord()
    var
        Log: Codeunit "MOA Log";
    begin
        Log.Add('extagr' + Format(Rec.Number));
        Log.Callback(Rec);
    end;
}

page 75949 "MOA P15"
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

codeunit 75950 "MOA P15 Sub"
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

page 75955 "MOA P16"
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

codeunit 75956 "MOA P16 Sub"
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

page 75958 "MOA P17"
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

page 75959 "MOA P18"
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

page 75964 "MOA P19"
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

codeunit 75965 "MOA T 75965"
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

codeunit 75966 "MOA T 75966"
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

codeunit 75967 "MOA T 75967"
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

codeunit 75968 "MOA T 75968"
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

codeunit 75969 "MOA T 75969"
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

codeunit 75974 "MOA T 75974"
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

codeunit 75975 "MOA T 75975"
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

codeunit 75976 "MOA T 75976"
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

codeunit 75977 "MOA T 75977"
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

codeunit 75978 "MOA T 75978"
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

codeunit 75979 "MOA T 75979"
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

codeunit 75988 "MOA T 75988"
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

codeunit 75989 "MOA T 75989"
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

codeunit 75994 "MOA T 75994"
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

codeunit 75995 "MOA T 75995"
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

codeunit 75996 "MOA T 75996"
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

codeunit 75997 "MOA T 75997"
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

codeunit 75998 "MOA T 75998"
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

codeunit 75999 "MOA T 75999"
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

codeunit 76006 "MOA T 76006"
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

codeunit 76007 "MOA T 76007"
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

codeunit 76008 "MOA T 76008"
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

codeunit 76009 "MOA T 76009"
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

codeunit 76125 "MOA T 76125"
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

codeunit 76126 "MOA T 76126"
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

codeunit 76127 "MOA T 76127"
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

codeunit 76128 "MOA T 76128"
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

codeunit 76129 "MOA T 76129"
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

codeunit 76135 "MOA T 76135"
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

codeunit 76139 "MOA T 76139"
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

codeunit 76144 "MOA T 76144"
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

codeunit 76148 "MOA T 76148"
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

codeunit 76149 "MOA T 76149"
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

codeunit 76150 "MOA T 76150"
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

codeunit 76151 "MOA T 76151"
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

codeunit 76152 "MOA T 76152"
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

codeunit 76153 "MOA T 76153"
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

codeunit 76154 "MOA T 76154"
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

codeunit 76155 "MOA T 76155"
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

codeunit 76156 "MOA T 76156"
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

codeunit 76157 "MOA T 76157"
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

codeunit 76158 "MOA T 76158"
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

codeunit 76159 "MOA T 76159"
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

codeunit 76161 "MOA T 76161"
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

codeunit 76162 "MOA T 76162"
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

codeunit 76163 "MOA T 76163"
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

codeunit 76164 "MOA T 76164"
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

codeunit 76165 "MOA T 76165"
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

codeunit 76166 "MOA T 76166"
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

codeunit 76167 "MOA T 76167"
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

codeunit 76168 "MOA T 76168"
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

codeunit 76169 "MOA T 76169"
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

codeunit 76213 "MOA T 76213"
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

codeunit 76214 "MOA T 76214"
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

codeunit 76215 "MOA T 76215"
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

codeunit 76216 "MOA T 76216"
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

codeunit 76217 "MOA T 76217"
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

codeunit 76218 "MOA T 76218"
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

codeunit 76219 "MOA T 76219"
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

codeunit 76221 "MOA T 76221"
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

codeunit 76222 "MOA T 76222"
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

codeunit 76223 "MOA T 76223"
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

codeunit 76224 "MOA T 76224"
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

codeunit 76225 "MOA T 76225"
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

codeunit 76226 "MOA T 76226"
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

codeunit 76227 "MOA T 76227"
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

codeunit 76228 "MOA T 76228"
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

codeunit 76229 "MOA T 76229"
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

codeunit 76230 "MOA T 76230"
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

codeunit 76231 "MOA T 76231"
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

codeunit 76232 "MOA T 76232"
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

codeunit 76233 "MOA T 76233"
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

codeunit 76234 "MOA T 76234"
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

codeunit 76235 "MOA T 76235"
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

codeunit 76236 "MOA T 76236"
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

codeunit 76237 "MOA T 76237"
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

codeunit 76238 "MOA T 76238"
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

codeunit 76270 "MOA T 76270"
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

codeunit 76272 "MOA T 76272"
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

codeunit 76288 "MOA T 76288"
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

codeunit 76289 "MOA T 76289"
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

codeunit 76295 "MOA T 76295"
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

codeunit 76308 "MOA T 76308"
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

codeunit 76309 "MOA T 76309"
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

codeunit 76310 "MOA T 76310"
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

codeunit 76311 "MOA T 76311"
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

codeunit 76312 "MOA T 76312"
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

codeunit 76313 "MOA T 76313"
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

codeunit 76314 "MOA T 76314"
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

codeunit 76315 "MOA T 76315"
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

codeunit 76316 "MOA T 76316"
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

codeunit 76317 "MOA T 76317"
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

codeunit 76318 "MOA T 76318"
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

codeunit 76319 "MOA T 76319"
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

codeunit 76320 "MOA T 76320"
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

codeunit 76321 "MOA T 76321"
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

codeunit 76322 "MOA T 76322"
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

codeunit 76323 "MOA T 76323"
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

codeunit 76324 "MOA T 76324"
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

codeunit 76325 "MOA T 76325"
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

codeunit 76326 "MOA T 76326"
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

codeunit 76327 "MOA T 76327"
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

codeunit 76328 "MOA T 76328"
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

codeunit 76329 "MOA T 76329"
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

codeunit 76337 "MOA T 76337"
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

codeunit 76338 "MOA T 76338"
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

codeunit 76339 "MOA T 76339"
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

codeunit 76346 "MOA T 76346"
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

codeunit 76347 "MOA T 76347"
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

codeunit 76348 "MOA T 76348"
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

codeunit 76349 "MOA T 76349"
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

codeunit 76350 "MOA T 76350"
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

codeunit 76351 "MOA T 76351"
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

codeunit 76352 "MOA T 76352"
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

codeunit 76353 "MOA T 76353"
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

codeunit 76354 "MOA T 76354"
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

codeunit 76355 "MOA T 76355"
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

codeunit 76356 "MOA T 76356"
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

codeunit 76357 "MOA T 76357"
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

codeunit 76358 "MOA T 76358"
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

codeunit 76359 "MOA T 76359"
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

codeunit 76363 "MOA T 76363"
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

codeunit 76364 "MOA T 76364"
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

codeunit 76365 "MOA T 76365"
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

codeunit 76366 "MOA T 76366"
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

codeunit 76367 "MOA T 76367"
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

codeunit 76368 "MOA T 76368"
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

codeunit 76369 "MOA T 76369"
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

codeunit 76370 "MOA T 76370"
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

codeunit 76371 "MOA T 76371"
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

codeunit 76372 "MOA T 76372"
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

codeunit 76373 "MOA T 76373"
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

codeunit 76374 "MOA T 76374"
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

codeunit 76375 "MOA T 76375"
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

codeunit 76376 "MOA T 76376"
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

codeunit 76377 "MOA T 76377"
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

codeunit 76378 "MOA T 76378"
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

codeunit 76379 "MOA T 76379"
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

codeunit 76391 "MOA T 76391"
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

codeunit 76396 "MOA T 76396"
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

codeunit 76397 "MOA T 76397"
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

codeunit 76398 "MOA T 76398"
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

codeunit 76400 "MOA T 76400"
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

codeunit 76401 "MOA T 76401"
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

codeunit 76402 "MOA T 76402"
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

codeunit 76408 "MOA T 76408"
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

codeunit 76415 "MOA T 76415"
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

codeunit 76416 "MOA T 76416"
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

codeunit 76417 "MOA T 76417"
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

codeunit 76418 "MOA T 76418"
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

codeunit 76419 "MOA T 76419"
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

codeunit 76429 "MOA T 76429"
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

codeunit 76434 "MOA T 76434"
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

codeunit 76435 "MOA T 76435"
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

codeunit 76436 "MOA T 76436"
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

codeunit 76437 "MOA T 76437"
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

codeunit 76438 "MOA T 76438"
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

codeunit 76439 "MOA T 76439"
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

codeunit 76515 "MOA T 76515"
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

codeunit 76516 "MOA T 76516"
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

codeunit 76517 "MOA T 76517"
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

codeunit 76518 "MOA T 76518"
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

codeunit 76519 "MOA T 76519"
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

codeunit 76521 "MOA T 76521"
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

codeunit 76522 "MOA T 76522"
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

codeunit 76523 "MOA T 76523"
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

codeunit 76524 "MOA T 76524"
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

codeunit 76529 "MOA T 76529"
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

codeunit 76544 "MOA T 76544"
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

codeunit 76545 "MOA T 76545"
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

codeunit 76547 "MOA T 76547"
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

codeunit 76548 "MOA T 76548"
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

codeunit 76549 "MOA T 76549"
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

codeunit 76551 "MOA T 76551"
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

codeunit 76552 "MOA T 76552"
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

codeunit 76553 "MOA T 76553"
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

codeunit 76554 "MOA T 76554"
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

codeunit 76555 "MOA T 76555"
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

codeunit 76556 "MOA T 76556"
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

codeunit 76557 "MOA T 76557"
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

codeunit 76558 "MOA T 76558"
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

codeunit 76560 "MOA T 76560"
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

codeunit 76562 "MOA T 76562"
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
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 shown h2 r1=/ new!DB:ClientInsertDenied:New method failed because Insert is not allowed. Page = MOA ' +
            'P0, Id = 75907. r3=/ ok!TestActionNotFound:The built-in action = OK is not found on the page. hend qc:LookupCancel close ans=LookupCancel cur=0 curmar' +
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

codeunit 76563 "MOA T 76563"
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
            's not allowed. Page = MOA P0, Id = 75907. r3=1/Yes qc:LookupOK close ok hend ans=LookupOK cur=1 curmark=1 mo=1 count=1 rows=1;');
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

codeunit 76564 "MOA T 76564"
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
            'tDenied:New method failed because Insert is not allowed. Page = MOA P0, Id = 75907. r3=3/Yes agr3 qc:LookupOK close ok hend ans=LookupOK cur=3 curmark' +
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

codeunit 76565 "MOA T 76565"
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
            'open agr1 agr2 agr3 agr4 agr1 h r0=1/No agr1 act1 shown h2 r1=/ newset!DB:ClientInsertDenied:New method failed because Insert is not allowed. Page = M' +
            'OA P0, Id = 75907. r2=/ val01 write!TestRowNotFound:The row does not exist on the TestPage. r3=/ ok!TestActionNotFound:The built-in action = OK is not' +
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

codeunit 76566 "MOA T 76566"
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
            't is not allowed. Page = MOA P0, Id = 75907. r2=1/Yes val11 write r3=1/Yes qc:LookupOK close ok hend ans=LookupOK cur=1 curmark=1 mo=1 count=1 rows=1;');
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

codeunit 76567 "MOA T 76567"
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
            'sertDenied:New method failed because Insert is not allowed. Page = MOA P0, Id = 75907. r2=3/Yes agr3 val31 write r3=3/Yes qc:LookupOK close ok hend an' +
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

codeunit 76568 "MOA T 76568"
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

codeunit 76569 "MOA T 76569"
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

codeunit 76570 "MOA T 76570"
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

codeunit 76571 "MOA T 76571"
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

codeunit 76572 "MOA T 76572"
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

codeunit 76573 "MOA T 76573"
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

codeunit 76574 "MOA T 76574"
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

codeunit 76575 "MOA T 76575"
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

codeunit 76576 "MOA T 76576"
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

codeunit 76577 "MOA T 76577"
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

codeunit 76578 "MOA T 76578"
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

codeunit 76579 "MOA T 76579"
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

codeunit 76588 "MOA T 76588"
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

codeunit 76589 "MOA T 76589"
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

codeunit 76610 "MOA T 76610"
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

codeunit 76611 "MOA T 76611"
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

codeunit 76612 "MOA T 76612"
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

codeunit 76613 "MOA T 76613"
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

codeunit 76614 "MOA T 76614"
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

codeunit 76615 "MOA T 76615"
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

codeunit 76616 "MOA T 76616"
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

codeunit 76627 "MOA T 76627"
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

codeunit 76628 "MOA T 76628"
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

codeunit 76629 "MOA T 76629"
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

codeunit 76630 "MOA T 76630"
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

codeunit 76636 "MOA T 76636"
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

codeunit 76637 "MOA T 76637"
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

codeunit 76638 "MOA T 76638"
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
