// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/
//   dev-itpro/developer/methods-auto/record/record-markedonly-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: Assert (60021)
// BC versions: 27.5+
// local object: the page triggers, parts, actions and the table trigger are what the tests check.
//
// A list page whose action turns MarkedOnly on (AL Runner issue 10550). Measured on BC 28.5.
// Every test asserts one trace: the triggers in order, the result of each TestPage call, the values
// read ("tag=No/Val/Mark"), and the rows whose stored Val changed ("storedN:value").
//   R1  The row after the action is the first view row at or after Rec as the action left it
//       (key, order, filters), else the last view row. The row shown before does not count.
//   R2  ClearMarks with MarkedOnly on: empty view, no OK action, the modal page ends as LookupCancel.
//   R3  Next on the last row, insert allowed: true, a new blank row; page variables keep their values.
//   R4  Page variables and expressions show the values of each row; OnAfterGetCurrRecord adds reads.
//   R5  A SetValue on a Rec field is saved when the page leaves the row or closes.
//   R6  A call that stays on the row does not save.
//   R7  Two SetValue calls on one row give one save with the last value.
//   R8  Turning MarkedOnly off after an edit saves first and stays on the row.
//   R9  SetValue on the empty view of a database table writes a new record.
//   R12 MarkedOnly off again: all rows, the same current row, moves past the first load work.
//   R13 A shown or linked part is read again by the action.
//   R14 A second action that leaves MarkedOnly on reads the view again.

codeunit 76410 "REC MarkedMoves Log"
{
    SingleInstance = true;

    var
        Trace: Text;
        Total: Integer;
        Preset: Text;
        ActionScript: Text;

    procedure Reset(NewTotal: Integer; NewPreset: Text)
    begin
        Trace := '';
        Total := NewTotal;
        Preset := NewPreset;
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

    procedure SetScript(NewScript: Text)
    begin
        ActionScript := NewScript;
    end;

    procedure Script(): Text
    begin
        exit(ActionScript);
    end;
}

table 76400 "REC MarkedMoves Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; No; Integer) { }
        field(2; Alt; Integer) { }
        field(3; Val; Integer)
        {
            trigger OnValidate()
            var
                Log: Codeunit "REC MarkedMoves Log";
            begin
                Log.Add('tv' + Format(No) + ':' + Format(Val));
            end;
        }
    }
    keys
    {
        key(PK; No) { Clustered = true; }
        key(K2; Alt) { }
    }

    trigger OnModify()
    var
        Log: Codeunit "REC MarkedMoves Log";
    begin
        Log.Add('om' + Format(No) + ':' + Format(xRec.Val) + '>' + Format(Val));
    end;
}

page 76400 "REC MarkedMoves Part"
{
    PageType = ListPart;
    SourceTable = "REC MarkedMoves Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(No; Rec.No) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "REC MarkedMoves Log";
    begin
        Log.Add('part' + Format(Rec.No));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "REC MarkedMoves Log";
    begin
        Log.Add('pcur' + Format(Rec.No));
    end;
}

page 76401 "REC MarkedMoves Plain"
{
    PageType = List;
    SourceTable = "REC MarkedMoves Row";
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
                field(No; Rec.No)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field(Val; Rec.Val)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('pv' + Format(Rec.No) + ':' + Format(Rec.Val));
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(LoopUpdT)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    LoopMark();
                    Rec.MarkedOnly(true);
                    Log.Add('act:' + Format(Rec.No) + '/' + Format(Rec.MarkedOnly(), 0, 2));
                    CurrPage.Update(true);
                end;
            }
            action(StayChangeSave)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Val := 999;
                    Rec.MarkedOnly(true);
                    CurrPage.SaveRecord();
                    Log.Add('act:' + Format(Rec.No) + '/' + Format(Rec.Val) + '/' + Format(Rec.MarkedOnly(), 0, 2));
                end;
            }
            action(StayChangeUpdate)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Val := 999;
                    Rec.MarkedOnly(true);
                    CurrPage.Update(true);
                    Log.Add('act:' + Format(Rec.No) + '/' + Format(Rec.Val) + '/' + Format(Rec.MarkedOnly(), 0, 2));
                end;
            }
            action(MoveChangeSave)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FindLast();
                    Rec.Val := 999;
                    Rec.MarkedOnly(true);
                    CurrPage.SaveRecord();
                    Log.Add('act:' + Format(Rec.No) + '/' + Format(Rec.Val) + '/' + Format(Rec.MarkedOnly(), 0, 2));
                end;
            }
            action(MoveChangeUpdate)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FindLast();
                    Rec.Val := 999;
                    Rec.MarkedOnly(true);
                    CurrPage.Update(true);
                    Log.Add('act:' + Format(Rec.No) + '/' + Format(Rec.Val) + '/' + Format(Rec.MarkedOnly(), 0, 2));
                end;
            }
            action(GetUnchangedSave)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Get(6);
                    Rec.MarkedOnly(true);
                    CurrPage.SaveRecord();
                    Log.Add('act:' + Format(Rec.No) + '/' + Format(Rec.Val) + '/' + Format(Rec.MarkedOnly(), 0, 2));
                end;
            }
            action(MoveChangeUpdateOff)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.FindLast();
                    Rec.Val := 999;
                    Rec.MarkedOnly(false);
                    CurrPage.Update(true);
                    Log.Add('act:' + Format(Rec.No) + '/' + Format(Rec.Val) + '/' + Format(Rec.MarkedOnly(), 0, 2));
                end;
            }
            action(SaveThenTurnOn)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Val := 999;
                    CurrPage.SaveRecord();
                    Rec.MarkedOnly(true);
                    Log.Add('act:' + Format(Rec.No) + '/' + Format(Rec.Val) + '/' + Format(Rec.MarkedOnly(), 0, 2));
                end;
            }
            action(Loop)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    LoopMark();
                    Rec.MarkedOnly(true);
                    Log.Add('act:' + Format(Rec.No) + '/' + Format(Rec.MarkedOnly(), 0, 2));
                end;
            }
            action(DescBefore)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.Ascending(false);
                    Rec.MarkedOnly(true);
                    Log.Add('act:' + Format(Rec.No) + '/' + Format(Rec.MarkedOnly(), 0, 2));
                end;
            }
            action(RangeBefore)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.SetRange(No, 3, 7);
                    Rec.MarkedOnly(true);
                    Log.Add('act:' + Format(Rec.No) + '/' + Format(Rec.MarkedOnly(), 0, 2));
                end;
            }
            action(ClearAfter)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.MarkedOnly(true);
                    Rec.ClearMarks();
                    Log.Add('act:' + Format(Rec.No) + '/' + Format(Rec.MarkedOnly(), 0, 2));
                end;
            }
            action(Plain)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.MarkedOnly(true);
                    Log.Add('act:' + Format(Rec.No) + '/' + Format(Rec.MarkedOnly(), 0, 2));
                end;
            }
            action(Show)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    ShowMarkedOnly := not ShowMarkedOnly;
                    Rec.MarkedOnly(ShowMarkedOnly);
                    Log.Add('act:' + Format(Rec.No) + '/' + Format(Rec.MarkedOnly(), 0, 2));
                end;
            }
            action(Keep)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.MarkedOnly(true);
                    Log.Add('act:' + Format(Rec.No) + '/' + Format(Rec.MarkedOnly(), 0, 2));
                end;
            }
            action(NoopUpdF)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Update(false);
                    Log.Add('act:' + Format(Rec.No) + '/' + Format(Rec.MarkedOnly(), 0, 2));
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

    local procedure LoopMark()
    begin
        if Rec.FindSet() then
            repeat
                if Rec.No in [2, 4, 6] then
                    Rec.Mark(true);
            until Rec.Next() = 0;
    end;

    procedure Caller(): Text
    var
        T: Text;
        N: Integer;
    begin
        T := 'cur=' + Format(Rec.No) + ' val=' + Format(Rec.Val) + ' mo=' + Format(Rec.MarkedOnly(), 0, 2) + ' count=' + Format(Rec.Count()) + ' rows=';
        if Rec.FindSet() then
            repeat
                N += 1;
                if N <= 8 then
                    T += Format(Rec.No) + ';';
            until Rec.Next() = 0;
        exit(T);
    end;

    var
        Log: Codeunit "REC MarkedMoves Log";
        Marked: Boolean;
        ShowMarkedOnly: Boolean;
        RowText: Text;
        CurrText: Text;
        RowNo: Integer;
}

page 76402 "REC MarkedMoves Vars"
{
    PageType = List;
    SourceTable = "REC MarkedMoves Row";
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
                field(No; Rec.No)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field(Val; Rec.Val)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('pv' + Format(Rec.No) + ':' + Format(Rec.Val));
                    end;
                }
                field(V; RowText) { ApplicationArea = All; Editable = false; }
                field(E; RowNo * 10) { ApplicationArea = All; }
                field(R; Rec.No * 100) { ApplicationArea = All; }
                field(C; CurrText) { ApplicationArea = All; Editable = false; }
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
                    ShowMarkedOnly := not ShowMarkedOnly;
                    Rec.MarkedOnly(ShowMarkedOnly);
                    Log.Add('act:' + Format(Rec.No) + '/' + Format(Rec.MarkedOnly(), 0, 2));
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
        RowText := 'v' + Format(Rec.No);
        RowNo := Rec.No;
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

    local procedure LoopMark()
    begin
        if Rec.FindSet() then
            repeat
                if Rec.No in [2, 4, 6] then
                    Rec.Mark(true);
            until Rec.Next() = 0;
    end;

    procedure Caller(): Text
    var
        T: Text;
        N: Integer;
    begin
        T := 'cur=' + Format(Rec.No) + ' val=' + Format(Rec.Val) + ' mo=' + Format(Rec.MarkedOnly(), 0, 2) + ' count=' + Format(Rec.Count()) + ' rows=';
        if Rec.FindSet() then
            repeat
                N += 1;
                if N <= 8 then
                    T += Format(Rec.No) + ';';
            until Rec.Next() = 0;
        exit(T);
    end;

    var
        Log: Codeunit "REC MarkedMoves Log";
        Marked: Boolean;
        ShowMarkedOnly: Boolean;
        RowText: Text;
        CurrText: Text;
        RowNo: Integer;
}

page 76403 "REC MarkedMoves CurrRec"
{
    PageType = List;
    SourceTable = "REC MarkedMoves Row";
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
                field(No; Rec.No)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field(Val; Rec.Val)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('pv' + Format(Rec.No) + ':' + Format(Rec.Val));
                    end;
                }
                field(V; RowText) { ApplicationArea = All; Editable = false; }
                field(E; RowNo * 10) { ApplicationArea = All; }
                field(R; Rec.No * 100) { ApplicationArea = All; }
                field(C; CurrText) { ApplicationArea = All; Editable = false; }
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
                    ShowMarkedOnly := not ShowMarkedOnly;
                    Rec.MarkedOnly(ShowMarkedOnly);
                    Log.Add('act:' + Format(Rec.No) + '/' + Format(Rec.MarkedOnly(), 0, 2));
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
        RowText := 'v' + Format(Rec.No);
        RowNo := Rec.No;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('agcr' + Format(Rec.No));
        CurrText := 'c' + Format(Rec.No);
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

    local procedure LoopMark()
    begin
        if Rec.FindSet() then
            repeat
                if Rec.No in [2, 4, 6] then
                    Rec.Mark(true);
            until Rec.Next() = 0;
    end;

    procedure Caller(): Text
    var
        T: Text;
        N: Integer;
    begin
        T := 'cur=' + Format(Rec.No) + ' val=' + Format(Rec.Val) + ' mo=' + Format(Rec.MarkedOnly(), 0, 2) + ' count=' + Format(Rec.Count()) + ' rows=';
        if Rec.FindSet() then
            repeat
                N += 1;
                if N <= 8 then
                    T += Format(Rec.No) + ';';
            until Rec.Next() = 0;
        exit(T);
    end;

    var
        Log: Codeunit "REC MarkedMoves Log";
        Marked: Boolean;
        ShowMarkedOnly: Boolean;
        RowText: Text;
        CurrText: Text;
        RowNo: Integer;
}

page 76404 "REC MarkedMoves PageModify"
{
    PageType = List;
    SourceTable = "REC MarkedMoves Row";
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
                field(No; Rec.No)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field(Val; Rec.Val)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('pv' + Format(Rec.No) + ':' + Format(Rec.Val));
                    end;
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
                    ShowMarkedOnly := not ShowMarkedOnly;
                    Rec.MarkedOnly(ShowMarkedOnly);
                    Log.Add('act:' + Format(Rec.No) + '/' + Format(Rec.MarkedOnly(), 0, 2));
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

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('pm' + Format(Rec.No) + ':' + Format(xRec.Val) + '>' + Format(Rec.Val));
        exit(true);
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

    local procedure LoopMark()
    begin
        if Rec.FindSet() then
            repeat
                if Rec.No in [2, 4, 6] then
                    Rec.Mark(true);
            until Rec.Next() = 0;
    end;

    procedure Caller(): Text
    var
        T: Text;
        N: Integer;
    begin
        T := 'cur=' + Format(Rec.No) + ' val=' + Format(Rec.Val) + ' mo=' + Format(Rec.MarkedOnly(), 0, 2) + ' count=' + Format(Rec.Count()) + ' rows=';
        if Rec.FindSet() then
            repeat
                N += 1;
                if N <= 8 then
                    T += Format(Rec.No) + ';';
            until Rec.Next() = 0;
        exit(T);
    end;

    var
        Log: Codeunit "REC MarkedMoves Log";
        Marked: Boolean;
        ShowMarkedOnly: Boolean;
        RowText: Text;
        CurrText: Text;
        RowNo: Integer;
}

page 76405 "REC MarkedMoves ShownPart"
{
    PageType = List;
    SourceTable = "REC MarkedMoves Row";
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
                field(No; Rec.No)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field(Val; Rec.Val)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('pv' + Format(Rec.No) + ':' + Format(Rec.Val));
                    end;
                }
            }
            part(Sub; "REC MarkedMoves Part")
            {
                ApplicationArea = All;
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
                    ShowMarkedOnly := not ShowMarkedOnly;
                    Rec.MarkedOnly(ShowMarkedOnly);
                    Log.Add('act:' + Format(Rec.No) + '/' + Format(Rec.MarkedOnly(), 0, 2));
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

    local procedure LoopMark()
    begin
        if Rec.FindSet() then
            repeat
                if Rec.No in [2, 4, 6] then
                    Rec.Mark(true);
            until Rec.Next() = 0;
    end;

    procedure Caller(): Text
    var
        T: Text;
        N: Integer;
    begin
        T := 'cur=' + Format(Rec.No) + ' val=' + Format(Rec.Val) + ' mo=' + Format(Rec.MarkedOnly(), 0, 2) + ' count=' + Format(Rec.Count()) + ' rows=';
        if Rec.FindSet() then
            repeat
                N += 1;
                if N <= 8 then
                    T += Format(Rec.No) + ';';
            until Rec.Next() = 0;
        exit(T);
    end;

    var
        Log: Codeunit "REC MarkedMoves Log";
        Marked: Boolean;
        ShowMarkedOnly: Boolean;
        RowText: Text;
        CurrText: Text;
        RowNo: Integer;
}

page 76406 "REC MarkedMoves LinkedPart"
{
    PageType = List;
    SourceTable = "REC MarkedMoves Row";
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
                field(No; Rec.No)
                {
                    ApplicationArea = All;
                    Editable = false;
                }
                field(Val; Rec.Val)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('pv' + Format(Rec.No) + ':' + Format(Rec.Val));
                    end;
                }
            }
            part(Sub; "REC MarkedMoves Part")
            {
                ApplicationArea = All;
                SubPageLink = No = field(No);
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
                    ShowMarkedOnly := not ShowMarkedOnly;
                    Rec.MarkedOnly(ShowMarkedOnly);
                    Log.Add('act:' + Format(Rec.No) + '/' + Format(Rec.MarkedOnly(), 0, 2));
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

    local procedure LoopMark()
    begin
        if Rec.FindSet() then
            repeat
                if Rec.No in [2, 4, 6] then
                    Rec.Mark(true);
            until Rec.Next() = 0;
    end;

    procedure Caller(): Text
    var
        T: Text;
        N: Integer;
    begin
        T := 'cur=' + Format(Rec.No) + ' val=' + Format(Rec.Val) + ' mo=' + Format(Rec.MarkedOnly(), 0, 2) + ' count=' + Format(Rec.Count()) + ' rows=';
        if Rec.FindSet() then
            repeat
                N += 1;
                if N <= 8 then
                    T += Format(Rec.No) + ';';
            until Rec.Next() = 0;
        exit(T);
    end;

    var
        Log: Codeunit "REC MarkedMoves Log";
        Marked: Boolean;
        ShowMarkedOnly: Boolean;
        RowText: Text;
        CurrText: Text;
        RowNo: Integer;
}

codeunit 76411 "REC MarkedMoves Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "REC MarkedMoves Log";
        Assert: Codeunit Assert;
        Scenario: Text;
        Seen: Text;
        Res: Text;

    [Test]
    procedure MarkedOnly_ActionMarksInLoop_LandsOnFirstMarkedRowAtOrAfterRec()
    // CLAIM (R1): the action marks rows in a loop, so Rec ends on the last row read: the view row at or after it, else the last view row.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(7, '');

        P.OpenEdit();
        DoPlain(P, 'goto', 4);
        ReadPlain(P, 'r0');
        DoPlain(P, 'Loop', 0);
        ReadPlain(P, 'a');
        DoPlain(P, 'next', 0);
        ReadPlain(P, 'n');
        DoPlain(P, 'first', 0);
        ReadPlain(P, 'f');
        DoPlain(P, 'last', 0);
        ReadPlain(P, 'l');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >goto4:1 r0=4/40/No agr4 agr4 act:7/1 agr6 '
            + 'agr6 agr4 agr2 >Loop a=6/60/Yes >next:1 n=0/0/Yes >first:1 f=2/20/Yes >last:1 l=6/60/Yes '
            + 'agr6 qc:OK close >ok',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure MarkedOnly_ActionSetsDescendingFirst_LandsInTheNewOrder()
    // CLAIM (R1): the order the action left on Rec decides the row.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoPlain(P, 'goto', 4);
        ReadPlain(P, 'r0');
        DoPlain(P, 'DescBefore', 0);
        ReadPlain(P, 'a');
        DoPlain(P, 'next', 0);
        ReadPlain(P, 'n');
        DoPlain(P, 'first', 0);
        ReadPlain(P, 'f');
        DoPlain(P, 'last', 0);
        ReadPlain(P, 'l');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >goto4:1 r0=4/40/Yes agr4 agr4 act:4/1 agr4 '
            + 'agr4 agr2 agr4 agr6 >DescBefore a=4/40/Yes >next:1 n=2/20/Yes >first:1 f=6/60/Yes >last:1 '
            + 'l=2/20/Yes agr2 qc:OK close >ok',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure MarkedOnly_ActionSetsRangeFirst_LandsOnFirstRowOfTheFilteredView()
    // CLAIM (R1): the filters the action left on Rec decide the row.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoPlain(P, 'goto', 1);
        ReadPlain(P, 'r0');
        DoPlain(P, 'RangeBefore', 0);
        ReadPlain(P, 'a');
        DoPlain(P, 'next', 0);
        ReadPlain(P, 'n');
        DoPlain(P, 'first', 0);
        ReadPlain(P, 'f');
        DoPlain(P, 'last', 0);
        ReadPlain(P, 'l');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >goto1:1 r0=1/10/No agr1 act:1/1 agr4 agr4 '
            + 'agr6 agr4 >RangeBefore a=4/40/Yes >next:1 n=6/60/Yes >first:1 f=4/40/Yes >last:1 '
            + 'l=6/60/Yes agr6 qc:OK close >ok',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    [HandlerFunctions('LookupHandler')]
    procedure MarkedOnly_ActionClearsMarks_EmptyViewHasNoOKAction()
    // CLAIM (R2): with an empty view the modal page has no OK action and ends as LookupCancel.
    var
        Lines: Page "REC MarkedMoves Plain";
    begin
        Initialize(7, '2,4,6');
        Scenario := 'MarkedOnly_ActionClearsMarks_EmptyViewHasNoOKAction';

        Lines.LookupMode(true);
        Log.Add('result:' + Format(Lines.RunModal()));
        Log.Add(Lines.Caller());
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >goto5:1 agr5 agr5 act:5/1 >ClearAfter '
            + '>ok!The built-in action = OK is not found on the page. qc:LookupCancel close '
            + 'result:LookupCancel cur=0 val=0 mo=1 count=0 rows=',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure MarkedOnly_NextOnLastRow_InsertAllowed_GoesToNewBlankRow()
    // CLAIM (R3): Next on the last marked row returns true and shows a new blank row.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoPlain(P, 'goto', 5);
        ReadPlain(P, 'r0');
        DoPlain(P, 'Plain', 0);
        ReadPlain(P, 'a');
        DoPlain(P, 'next', 0);
        ReadPlain(P, 'n');
        DoPlain(P, 'first', 0);
        ReadPlain(P, 'f');
        DoPlain(P, 'last', 0);
        ReadPlain(P, 'l');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >goto5:1 r0=5/50/No agr5 agr5 act:5/1 agr6 '
            + 'agr6 agr4 agr2 >Plain a=6/60/Yes >next:1 n=0/0/Yes >first:1 f=2/20/Yes >last:1 l=6/60/Yes '
            + 'agr6 qc:OK close >ok',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure MarkedOnly_PageVariables_EachRowShowsItsOwnValues()
    // CLAIM (R4): page variables and control expressions show the values of the row moved to.
    var
        P: TestPage "REC MarkedMoves Vars";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoVars(P, 'goto', 5);
        ReadVars(P, 'r0');
        DoVars(P, 'Show', 0);
        ReadVars(P, 'a');
        DoVars(P, 'first', 0);
        ReadVars(P, '0');
        DoVars(P, 'next', 0);
        ReadVars(P, '1');
        DoVars(P, 'next', 0);
        ReadVars(P, '2');
        DoVars(P, 'prev', 0);
        ReadVars(P, '3');
        DoVars(P, 'last', 0);
        ReadVars(P, '4');
        DoVars(P, 'prev', 0);
        ReadVars(P, '5');
        DoVars(P, 'first', 0);
        ReadVars(P, '6');
        DoVars(P, 'goto', 4);
        ReadVars(P, 'g');
        DoVars(P, 'goto', 2);
        ReadVars(P, 'g2');
        DoVars(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >goto5:1 r0=5/50/No/v5/50/500/ agr5 agr5 '
            + 'act:5/1 agr6 agr6 agr4 agr2 >Show a=6/60/Yes/v6/60/600/ >first:1 0=2/20/Yes/v2/20/200/ '
            + '>next:1 1=4/40/Yes/v4/40/400/ >next:1 2=6/60/Yes/v6/60/600/ >prev:1 3=4/40/Yes/v4/40/400/ '
            + '>last:1 4=6/60/Yes/v6/60/600/ >prev:1 5=4/40/Yes/v4/40/400/ >first:1 '
            + '6=2/20/Yes/v2/20/200/ >goto4:1 g=4/40/Yes/v4/40/400/ >goto2:1 g2=2/20/Yes/v2/20/200/ agr2 '
            + 'qc:OK close >ok',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure MarkedOnly_PageVariablesWithAfterGetCurrRecord_EveryMoveReadsAgain()
    // CLAIM (R4): with OnAfterGetCurrRecord every move reads the row again.
    var
        P: TestPage "REC MarkedMoves CurrRec";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoCurrRec(P, 'goto', 5);
        ReadCurrRec(P, 'r0');
        DoCurrRec(P, 'Show', 0);
        ReadCurrRec(P, 'a');
        DoCurrRec(P, 'first', 0);
        ReadCurrRec(P, '0');
        DoCurrRec(P, 'next', 0);
        ReadCurrRec(P, '1');
        DoCurrRec(P, 'next', 0);
        ReadCurrRec(P, '2');
        DoCurrRec(P, 'prev', 0);
        ReadCurrRec(P, '3');
        DoCurrRec(P, 'last', 0);
        ReadCurrRec(P, '4');
        DoCurrRec(P, 'prev', 0);
        ReadCurrRec(P, '5');
        DoCurrRec(P, 'first', 0);
        ReadCurrRec(P, '6');
        DoCurrRec(P, 'goto', 4);
        ReadCurrRec(P, 'g');
        DoCurrRec(P, 'goto', 2);
        ReadCurrRec(P, 'g2');
        DoCurrRec(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 agr3 agr3 agcr3 '
            + 'agr4 agr4 agcr4 agr5 agr5 agcr5 >goto5:1 r0=5/50/No/v5/50/500/c5 agr5 act:5/1 agr6 agr6 '
            + 'agr4 agr2 agr6 agr6 agcr6 >Show a=6/60/Yes/v6/60/600/c6 agr2 agr2 agcr2 >first:1 '
            + '0=2/20/Yes/v2/20/200/c2 agr4 agr4 agcr4 >next:1 1=4/40/Yes/v4/40/400/c4 agr6 agr6 agcr6 '
            + '>next:1 2=6/60/Yes/v6/60/600/c6 agr4 agr4 agcr4 >prev:1 3=4/40/Yes/v4/40/400/c4 agcr0 '
            + 'agr6 agr6 agcr6 >last:1 4=6/60/Yes/v6/60/600/c6 agr4 agr4 agcr4 >prev:1 '
            + '5=4/40/Yes/v4/40/400/c4 agr2 agr2 agcr2 >first:1 6=2/20/Yes/v2/20/200/c2 agr4 agr4 agcr4 '
            + '>goto4:1 g=4/40/Yes/v4/40/400/c4 agr2 agr2 agcr2 >goto2:1 g2=2/20/Yes/v2/20/200/c2 qc:OK '
            + 'close >ok',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure MarkedOnly_SetValueThenNext_SavesBeforeTheMove()
    // CLAIM (R5): a SetValue on a Rec field is saved before Next leaves the row.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(5, '2,3,4');

        P.OpenEdit();
        DoPlain(P, 'Show', 0);
        ReadPlain(P, 'a');
        DoPlain(P, 'setVal', 500);
        ReadPlain(P, 's');
        DoPlain(P, 'next', 0);
        ReadPlain(P, 'o');
        DoPlain(P, 'goto', 2);
        ReadPlain(P, 'b');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr1 agr1 act:1/1 agr2 agr2 agr3 agr4 agr2 >Show a=2/20/Yes '
            + 'tv2:500 pv2:500 >setVal s=2/500/Yes om2:20>500 >next:1 o=3/30/Yes >goto2:1 b=2/500/Yes '
            + 'qc:OK close >ok stored2:500',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    [HandlerFunctions('LookupHandler')]
    procedure MarkedOnly_SetValueThenCancelOnModalPage_Saves()
    // CLAIM (R5): cancelling a modal lookup page saves the edited row.
    var
        Lines: Page "REC MarkedMoves Plain";
    begin
        Initialize(5, '2,3,4');
        Scenario := 'MarkedOnly_SetValueThenCancelOnModalPage_Saves';

        Lines.LookupMode(true);
        Log.Add('result:' + Format(Lines.RunModal()));
        Log.Add(Lines.Caller());
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr1 agr1 act:1/1 agr2 agr2 agr3 agr4 agr2 >Show tv2:500 '
            + 'pv2:500 >setVal om2:20>500 agr2 qc:LookupCancel close >cancel result:LookupCancel cur=2 '
            + 'val=500 mo=1 count=3 rows=2;3;4; stored2:500',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure MarkedOnly_SetValueThenOK_RunsPageThenTableModify()
    // CLAIM (R5): the page OnModifyRecord runs before the table OnModify.
    var
        P: TestPage "REC MarkedMoves PageModify";
    begin
        Initialize(5, '2,3,4');

        P.OpenEdit();
        DoPageModify(P, 'Show', 0);
        DoPageModify(P, 'setVal', 500);
        DoPageModify(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr1 agr1 act:1/1 agr2 agr2 agr3 agr4 agr2 >Show tv2:500 '
            + 'pv2:500 >setVal pm2:20>500 om2:20>500 qc:OK close >ok stored2:500',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure MarkedOnly_SetValueThenFirstOnFirstRow_SavesLater()
    // CLAIM (R6): a call that stays on the row does not save yet.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(5, '2,3,4');

        P.OpenEdit();
        DoPlain(P, 'Show', 0);
        ReadPlain(P, 'a');
        DoPlain(P, 'setVal', 500);
        ReadPlain(P, 's');
        DoPlain(P, 'first', 0);
        ReadPlain(P, 'o');
        DoPlain(P, 'goto', 2);
        ReadPlain(P, 'b');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr1 agr1 act:1/1 agr2 agr2 agr3 agr4 agr2 >Show a=2/20/Yes '
            + 'tv2:500 pv2:500 >setVal s=2/500/Yes >first:1 o=2/500/Yes >goto2:1 b=2/500/Yes om2:20>500 '
            + 'qc:OK close >ok stored2:500',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure MarkedOnly_TwoSetValuesOnOneRow_SaveOnceWithTheLastValue()
    // CLAIM (R7): two SetValue calls on one row give one save.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(5, '2,3,4');

        P.OpenEdit();
        DoPlain(P, 'Show', 0);
        DoPlain(P, 'setVal', 500);
        DoPlain(P, 'setVal', 600);
        DoPlain(P, 'next', 0);
        ReadPlain(P, 'o');
        DoPlain(P, 'setVal', 700);
        DoPlain(P, 'first', 0);
        ReadPlain(P, 'b');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr1 agr1 act:1/1 agr2 agr2 agr3 agr4 agr2 >Show tv2:500 '
            + 'pv2:500 >setVal tv2:600 pv2:600 >setVal om2:20>600 >next:1 o=3/30/Yes agr3 tv3:700 '
            + 'pv3:700 >setVal om3:30>700 >first:1 b=2/600/Yes agr2 qc:OK close >ok stored2:600 '
            + 'stored3:700',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure MarkedOnly_ToggleMarkedOnlyOffAfterEdit_SavesFirst()
    // CLAIM (R8): the edited row is saved before the unfiltered view opens on the same row.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(5, '2,3,4');

        P.OpenEdit();
        DoPlain(P, 'Show', 0);
        ReadPlain(P, 'a');
        DoPlain(P, 'setVal', 500);
        ReadPlain(P, 's');
        DoPlain(P, 'Show', 0);
        ReadPlain(P, 'o');
        DoPlain(P, 'goto', 2);
        ReadPlain(P, 'b');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr1 agr1 act:1/1 agr2 agr2 agr3 agr4 agr2 >Show a=2/20/Yes '
            + 'tv2:500 pv2:500 >setVal s=2/500/Yes om2:20>500 agr2 act:2/0 agr2 agr2 agr3 agr4 agr5 agr2 '
            + 'agr1 >Show o=2/500/Yes >goto2:1 b=2/500/Yes agr2 qc:OK close >ok stored2:500',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure MarkedOnly_SetValueOnEmptyView_InsertsANewRecordAtClose()
    // CLAIM (R9): SetValue on the empty view of a database table writes a new record.
    // The trace shows the stored record after OK; it does not show at which call BC writes it.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(5, '');

        P.OpenEdit();
        DoPlain(P, 'Show', 0);
        ReadPlain(P, 'a');
        DoPlain(P, 'setVal', 500);
        ReadPlain(P, 's');
        DoPlain(P, 'next', 0);
        ReadPlain(P, 'o');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr1 agr1 act:1/1 >Show a=0/0/No tv0:500 pv0:500 >setVal '
            + 's=0/500/No >next:1 o=0/0/No qc:OK close >ok stored0:500',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure MarkedOnly_ToggleOffWith21Rows_MovesPastTheFirstLoadWork()
    // CLAIM (R12): after MarkedOnly is off again all rows are there and moves past the first load work.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(21, '1,10,21');

        P.OpenEdit();
        DoPlain(P, 'Show', 0);
        ReadPlain(P, 'a');
        DoPlain(P, 'goto', 10);
        ReadPlain(P, 'g');
        DoPlain(P, 'Show', 0);
        ReadPlain(P, 'off');
        DoPlain(P, 'nextn', 25);
        ReadPlain(P, 'o');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 '
            + 'agr16 agr17 agr18 agr19 agr20 agr1 agr1 act:1/1 agr1 agr1 agr10 agr21 agr1 >Show '
            + 'a=1/10/Yes >goto10:1 g=10/100/Yes agr10 agr10 act:10/0 agr10 agr10 agr11 agr12 agr13 '
            + 'agr14 agr15 agr16 agr17 agr18 agr19 agr20 agr21 agr10 agr9 agr8 agr7 agr6 agr5 agr4 agr3 '
            + 'agr2 agr1 >Show off=10/100/Yes >nextn:end13 o=0/0/Yes qc:OK close >ok',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure MarkedOnly_ActionWithShownPart_ReadsThePartAgain()
    // CLAIM (R13): the action reads a shown part again.
    var
        P: TestPage "REC MarkedMoves ShownPart";
    begin
        Initialize(5, '2');

        P.OpenEdit();
        DoShownPart(P, 'goto', 3);
        ReadShownPart(P, 'g');
        DoShownPart(P, 'setVal', 500);
        ReadShownPart(P, 's');
        DoShownPart(P, 'Show', 0);
        ReadShownPart(P, 'a');
        DoShownPart(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr1 part1 part2 part3 part4 part5 part1 part1 pcur1 '
            + '>goto3:1 g=3/30/No agr3 tv3:500 pv3:500 >setVal s=3/500/No om3:30>500 agr3 act:3/1 agr2 '
            + 'agr2 part1 part2 part3 part4 part5 part1 part1 pcur1 >Show a=2/20/Yes qc:OK close >ok '
            + 'stored3:500',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure MarkedOnly_ActionWithLinkedPart_ReadsThePartForTheNewRow()
    // CLAIM (R13): a linked part is read for the new current row.
    var
        P: TestPage "REC MarkedMoves LinkedPart";
    begin
        Initialize(5, '2,3,4');

        P.OpenEdit();
        DoLinkedPart(P, 'goto', 3);
        ReadLinkedPart(P, 'g');
        DoLinkedPart(P, 'Show', 0);
        ReadLinkedPart(P, 'a');
        DoLinkedPart(P, 'next', 0);
        ReadLinkedPart(P, 'n');
        DoLinkedPart(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr1 part1 part1 pcur1 part2 part2 pcur2 part3 part3 pcur3 '
            + '>goto3:1 g=3/30/Yes agr3 agr3 act:3/1 agr3 agr3 agr4 agr3 agr2 part3 part3 pcur3 >Show '
            + 'a=3/30/Yes part4 part4 pcur4 >next:1 n=4/40/Yes agr4 qc:OK close >ok',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure MarkedOnly_SecondActionKeepsMarkedOnly_ReadsTheViewAgain()
    // CLAIM (R14): a second action that leaves MarkedOnly on reads the view again.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(5, '2,3,4');

        P.OpenEdit();
        DoPlain(P, 'Show', 0);
        ReadPlain(P, 'a');
        DoPlain(P, 'Keep', 0);
        ReadPlain(P, 'b');
        DoPlain(P, 'next', 0);
        ReadPlain(P, 'o');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr1 agr1 act:1/1 agr2 agr2 agr3 agr4 agr2 >Show a=2/20/Yes '
            + 'agr2 act:2/1 agr2 agr2 agr3 agr4 agr2 >Keep b=2/20/Yes >next:1 o=3/30/Yes agr3 qc:OK '
            + 'close >ok',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure MarkedOnly_SecondActionUpdatesPage_LaterMovesWork()
    // CLAIM (R14): a second action with CurrPage.Update(false) reads the view again and Last works.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(5, '2,3,4');

        P.OpenEdit();
        DoPlain(P, 'Show', 0);
        ReadPlain(P, 'a');
        DoPlain(P, 'NoopUpdF', 0);
        ReadPlain(P, 'b');
        DoPlain(P, 'last', 0);
        ReadPlain(P, 'o');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr1 agr1 act:1/1 agr2 agr2 agr3 agr4 agr2 >Show a=2/20/Yes '
            + 'agr2 act:2/1 agr2 agr2 agr3 agr4 agr2 >NoopUpdF b=2/20/Yes >last:1 o=4/40/Yes agr4 qc:OK '
            + 'close >ok',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Cell_h1_db_m0_first_next()
    // CLAIM: on page "REC MarkedMoves Plain" with 5 rows, no row marked, the calls Show, setVal(500), next, ok give this trigger order, these rows and these stored values.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(5, '');

        P.OpenEdit();
        DoPlain(P, 'Show', 0);
        ReadPlain(P, 'a');
        DoPlain(P, 'setVal', 500);
        ReadPlain(P, 's');
        DoPlain(P, 'next', 0);
        ReadPlain(P, 'o');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr1 agr1 act:1/1 >Show a=0/0/No tv0:500 pv0:500 >setVal s=0/500/No >n'
            + 'ext:1 o=0/0/No qc:OK close >ok stored0:500',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Cell_h1_db_m3_first_first()
    // CLAIM: on page "REC MarkedMoves Plain" with 5 rows, rows 2,3,4 marked, the calls Show, setVal(500), first, goto(2), ok give this trigger order, these rows and these stored values.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(5, '2,3,4');

        P.OpenEdit();
        DoPlain(P, 'Show', 0);
        ReadPlain(P, 'a');
        DoPlain(P, 'setVal', 500);
        ReadPlain(P, 's');
        DoPlain(P, 'first', 0);
        ReadPlain(P, 'o');
        DoPlain(P, 'goto', 2);
        ReadPlain(P, 'b');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr1 agr1 act:1/1 agr2 agr2 agr3 agr4 agr2 >Show a=2/20/Yes tv2:500 pv'
            + '2:500 >setVal s=2/500/Yes >first:1 o=2/500/Yes >goto2:1 b=2/500/Yes om2:20>500 qc:OK close >ok store'
            + 'd2:500',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Cell_h1_db_m3_first_prev()
    // CLAIM: on page "REC MarkedMoves Plain" with 5 rows, rows 2,3,4 marked, the calls Show, setVal(500), prev, goto(2), ok give this trigger order, these rows and these stored values.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(5, '2,3,4');

        P.OpenEdit();
        DoPlain(P, 'Show', 0);
        ReadPlain(P, 'a');
        DoPlain(P, 'setVal', 500);
        ReadPlain(P, 's');
        DoPlain(P, 'prev', 0);
        ReadPlain(P, 'o');
        DoPlain(P, 'goto', 2);
        ReadPlain(P, 'b');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr1 agr1 act:1/1 agr2 agr2 agr3 agr4 agr2 >Show a=2/20/Yes tv2:500 pv'
            + '2:500 >setVal s=2/500/Yes >prev:0 o=2/500/Yes >goto2:1 b=2/500/Yes om2:20>500 qc:OK close >ok stored'
            + '2:500',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Cell_h1_db_m3_first_next_prev()
    // CLAIM: on page "REC MarkedMoves Plain" with 5 rows, rows 2,3,4 marked, the calls Show, setVal(500), next, prev, ok give this trigger order, these rows and these stored values.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(5, '2,3,4');

        P.OpenEdit();
        DoPlain(P, 'Show', 0);
        DoPlain(P, 'setVal', 500);
        DoPlain(P, 'next', 0);
        ReadPlain(P, 'o');
        DoPlain(P, 'prev', 0);
        ReadPlain(P, 'b');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr1 agr1 act:1/1 agr2 agr2 agr3 agr4 agr2 >Show tv2:500 pv2:500 >setV'
            + 'al om2:20>500 >next:1 o=3/30/Yes >prev:1 b=2/500/Yes qc:OK close >ok stored2:500',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Cell_h2_agcr_last_n7_246_s5()
    // CLAIM: on page "REC MarkedMoves CurrRec" with 7 rows, rows 2,4,6 marked, the calls goto(5), Show, last, ok give this trigger order, these rows and these stored values.
    var
        P: TestPage "REC MarkedMoves CurrRec";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoCurrRec(P, 'goto', 5);
        ReadCurrRec(P, 'r0');
        DoCurrRec(P, 'Show', 0);
        ReadCurrRec(P, 'a');
        DoCurrRec(P, 'last', 0);
        ReadCurrRec(P, 'o');
        DoCurrRec(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 agr3 agr3 agcr3 agr4 agr4 ag'
            + 'cr4 agr5 agr5 agcr5 >goto5:1 r0=5/50/No/v5/50/500/c5 agr5 act:5/1 agr6 agr6 agr4 agr2 agr6 agr6 agcr'
            + '6 >Show a=6/60/Yes/v6/60/600/c6 agcr0 agr6 agr6 agcr6 >last:1 o=6/60/Yes/v6/60/600/c6 qc:OK close >o'
            + 'k',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Cell_h3_ClearAfter_s5()
    // CLAIM: on page "REC MarkedMoves Plain" with 7 rows, rows 2,4,6 marked, the calls goto(5), ClearAfter, next, first, last, ok give this trigger order, these rows and these stored values.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoPlain(P, 'goto', 5);
        ReadPlain(P, 'r0');
        DoPlain(P, 'ClearAfter', 0);
        ReadPlain(P, 'a');
        DoPlain(P, 'next', 0);
        ReadPlain(P, 'n');
        DoPlain(P, 'first', 0);
        ReadPlain(P, 'f');
        DoPlain(P, 'last', 0);
        ReadPlain(P, 'l');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >goto5:1 r0=5/50/No agr5 agr5 act:5/1 >ClearAfter a=0/0'
            + '/No >next:0 n=0/0/No >first:0 f=0/0/No >last:0 l=0/0/No qc:OK close >ok',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Cell_h3_LoopUpdT_s5()
    // CLAIM: on page "REC MarkedMoves Plain" with 7 rows, no row marked, the calls goto(5), LoopUpdT, next, first, last, ok give this trigger order, these rows and these stored values.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(7, '');

        P.OpenEdit();
        DoPlain(P, 'goto', 5);
        ReadPlain(P, 'r0');
        DoPlain(P, 'LoopUpdT', 0);
        ReadPlain(P, 'a');
        DoPlain(P, 'next', 0);
        ReadPlain(P, 'n');
        DoPlain(P, 'first', 0);
        ReadPlain(P, 'f');
        DoPlain(P, 'last', 0);
        ReadPlain(P, 'l');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >goto5:1 r0=5/50/No agr5 agr5 act:7/1 agr6 agr6 agr4 ag'
            + 'r2 >LoopUpdT a=6/60/Yes >next:1 n=0/0/Yes >first:1 f=2/20/Yes >last:1 l=6/60/Yes agr6 qc:OK close >o'
            + 'k',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Cell_h3_Plain_s1()
    // CLAIM: on page "REC MarkedMoves Plain" with 7 rows, rows 2,4,6 marked, the calls goto(1), Plain, next, first, last, ok give this trigger order, these rows and these stored values.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoPlain(P, 'goto', 1);
        ReadPlain(P, 'r0');
        DoPlain(P, 'Plain', 0);
        ReadPlain(P, 'a');
        DoPlain(P, 'next', 0);
        ReadPlain(P, 'n');
        DoPlain(P, 'first', 0);
        ReadPlain(P, 'f');
        DoPlain(P, 'last', 0);
        ReadPlain(P, 'l');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >goto1:1 r0=1/10/No agr1 act:1/1 agr2 agr2 agr4 agr6 ag'
            + 'r2 >Plain a=2/20/Yes >next:1 n=4/40/Yes >first:1 f=2/20/Yes >last:1 l=6/60/Yes agr6 qc:OK close >ok',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Cell_h4_n60_first_gotofar()
    // CLAIM: on page "REC MarkedMoves Plain" with 60 rows, rows 1,30,60 marked, the calls Show, goto(1), Show, goto(59), ok give this trigger order, these rows and these stored values.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(60, '1,30,60');

        P.OpenEdit();
        DoPlain(P, 'Show', 0);
        ReadPlain(P, 'a');
        DoPlain(P, 'goto', 1);
        ReadPlain(P, 'g');
        DoPlain(P, 'Show', 0);
        ReadPlain(P, 'off');
        DoPlain(P, 'goto', 59);
        ReadPlain(P, 'o');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 ag'
            + 'r18 agr19 agr20 agr1 agr1 act:1/1 agr1 agr1 agr30 agr60 agr1 >Show a=1/10/Yes >goto1:1 g=1/10/Yes ag'
            + 'r1 act:1/0 agr1 agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr'
            + '16 agr17 agr18 agr19 agr20 agr1 agr20 agr21 agr22 agr23 agr24 agr25 agr26 agr27 agr28 agr29 agr30 ag'
            + 'r31 agr32 agr33 agr34 agr35 agr36 agr37 agr38 agr39 agr40 >Show off=1/10/Yes agr39 agr40 agr41 agr42'
            + ' agr43 agr44 agr45 agr46 agr47 agr48 agr49 agr50 agr51 agr52 agr53 agr54 agr55 agr56 agr57 agr58 agr'
            + '59 agr60 >goto59:1 o=59/590/No agr59 qc:OK close >ok',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Cell_h4_n60_last_gotofar()
    // CLAIM: on page "REC MarkedMoves Plain" with 60 rows, rows 1,30,60 marked, the calls Show, goto(60), Show, goto(2), ok give this trigger order, these rows and these stored values.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(60, '1,30,60');

        P.OpenEdit();
        DoPlain(P, 'Show', 0);
        ReadPlain(P, 'a');
        DoPlain(P, 'goto', 60);
        ReadPlain(P, 'g');
        DoPlain(P, 'Show', 0);
        ReadPlain(P, 'off');
        DoPlain(P, 'goto', 2);
        ReadPlain(P, 'o');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 ag'
            + 'r18 agr19 agr20 agr1 agr1 act:1/1 agr1 agr1 agr30 agr60 agr1 >Show a=1/10/Yes >goto60:1 g=60/600/Yes'
            + ' agr60 agr60 act:60/0 agr60 agr60 agr59 agr58 agr57 agr56 agr55 agr54 agr53 agr52 agr51 agr50 agr49 '
            + 'agr48 agr47 agr46 agr45 agr44 agr43 agr42 agr41 agr40 agr60 agr40 agr39 agr38 agr37 agr36 agr35 agr3'
            + '4 agr33 agr32 agr31 agr30 agr29 agr28 agr27 agr26 agr25 agr24 agr23 agr22 agr21 agr20 >Show off=60/6'
            + '00/Yes agr60 agr20 agr19 agr18 agr17 agr16 agr15 agr14 agr13 agr12 agr11 agr10 agr9 agr8 agr7 agr6 a'
            + 'gr5 agr4 agr3 agr2 agr1 >goto2:1 o=2/20/No agr2 qc:OK close >ok',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Cell_h4_n60_last_last()
    // CLAIM: on page "REC MarkedMoves Plain" with 60 rows, rows 1,30,60 marked, the calls Show, goto(60), Show, last, ok give this trigger order, these rows and these stored values.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(60, '1,30,60');

        P.OpenEdit();
        DoPlain(P, 'Show', 0);
        ReadPlain(P, 'a');
        DoPlain(P, 'goto', 60);
        ReadPlain(P, 'g');
        DoPlain(P, 'Show', 0);
        ReadPlain(P, 'off');
        DoPlain(P, 'last', 0);
        ReadPlain(P, 'o');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 ag'
            + 'r18 agr19 agr20 agr1 agr1 act:1/1 agr1 agr1 agr30 agr60 agr1 >Show a=1/10/Yes >goto60:1 g=60/600/Yes'
            + ' agr60 agr60 act:60/0 agr60 agr60 agr59 agr58 agr57 agr56 agr55 agr54 agr53 agr52 agr51 agr50 agr49 '
            + 'agr48 agr47 agr46 agr45 agr44 agr43 agr42 agr41 agr40 agr60 agr40 agr39 agr38 agr37 agr36 agr35 agr3'
            + '4 agr33 agr32 agr31 agr30 agr29 agr28 agr27 agr26 agr25 agr24 agr23 agr22 agr21 agr20 >Show off=60/6'
            + '00/Yes agr20 agr19 agr18 agr17 agr16 agr15 agr14 agr13 agr12 agr11 agr10 agr9 agr8 agr7 agr6 agr5 ag'
            + 'r4 agr3 agr2 agr1 >last:1 o=60/600/Yes agr60 qc:OK close >ok',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Cell_h4_n60_last_next()
    // CLAIM: on page "REC MarkedMoves Plain" with 60 rows, rows 1,30,60 marked, the calls Show, goto(60), Show, nextn(25), ok give this trigger order, these rows and these stored values.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(60, '1,30,60');

        P.OpenEdit();
        DoPlain(P, 'Show', 0);
        ReadPlain(P, 'a');
        DoPlain(P, 'goto', 60);
        ReadPlain(P, 'g');
        DoPlain(P, 'Show', 0);
        ReadPlain(P, 'off');
        DoPlain(P, 'nextn', 25);
        ReadPlain(P, 'o');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 ag'
            + 'r18 agr19 agr20 agr1 agr1 act:1/1 agr1 agr1 agr30 agr60 agr1 >Show a=1/10/Yes >goto60:1 g=60/600/Yes'
            + ' agr60 agr60 act:60/0 agr60 agr60 agr59 agr58 agr57 agr56 agr55 agr54 agr53 agr52 agr51 agr50 agr49 '
            + 'agr48 agr47 agr46 agr45 agr44 agr43 agr42 agr41 agr40 agr60 agr40 agr39 agr38 agr37 agr36 agr35 agr3'
            + '4 agr33 agr32 agr31 agr30 agr29 agr28 agr27 agr26 agr25 agr24 agr23 agr22 agr21 agr20 >Show off=60/6'
            + '00/Yes agr20 agr19 agr18 agr17 agr16 agr15 agr14 agr13 agr12 agr11 agr10 agr9 agr8 agr7 agr6 agr5 ag'
            + 'r4 agr3 agr2 agr1 >nextn:end2 o=0/0/No qc:OK close >ok',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Cell_h4_n60_mid_first()
    // CLAIM: on page "REC MarkedMoves Plain" with 60 rows, rows 1,30,60 marked, the calls Show, goto(30), Show, first, ok give this trigger order, these rows and these stored values.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(60, '1,30,60');

        P.OpenEdit();
        DoPlain(P, 'Show', 0);
        ReadPlain(P, 'a');
        DoPlain(P, 'goto', 30);
        ReadPlain(P, 'g');
        DoPlain(P, 'Show', 0);
        ReadPlain(P, 'off');
        DoPlain(P, 'first', 0);
        ReadPlain(P, 'o');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr8 agr9 agr10 agr11 agr12 agr13 agr14 agr15 agr16 agr17 ag'
            + 'r18 agr19 agr20 agr1 agr1 act:1/1 agr1 agr1 agr30 agr60 agr1 >Show a=1/10/Yes >goto30:1 g=30/300/Yes'
            + ' agr30 agr30 act:30/0 agr30 agr30 agr31 agr32 agr33 agr34 agr35 agr36 agr37 agr38 agr39 agr40 agr41 '
            + 'agr42 agr43 agr44 agr45 agr46 agr47 agr48 agr49 agr30 agr29 agr28 agr27 agr26 agr25 agr24 agr23 agr2'
            + '2 agr21 agr20 agr19 agr18 agr17 agr16 agr15 agr14 agr13 agr12 agr11 agr10 agr30 agr10 agr9 agr8 agr7'
            + ' agr6 agr5 agr4 agr3 agr2 agr1 agr30 agr49 agr50 agr51 agr52 agr53 agr54 agr55 agr56 agr57 agr58 agr'
            + '59 agr60 >Show off=30/300/Yes >first:1 o=1/10/Yes agr1 qc:OK close >ok',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Cell_h5_none_Show_Val()
    // CLAIM: on page "REC MarkedMoves Plain" with 5 rows, rows 2 marked, the calls goto(3), setVal(500), Show, ok give this trigger order, these rows and these stored values.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(5, '2');

        P.OpenEdit();
        DoPlain(P, 'goto', 3);
        ReadPlain(P, 'g');
        DoPlain(P, 'setVal', 500);
        ReadPlain(P, 's');
        DoPlain(P, 'Show', 0);
        ReadPlain(P, 'a');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr1 >goto3:1 g=3/30/No agr3 tv3:500 pv3:500 >setVal s=3/500/No om3:30'
            + '>500 agr3 act:3/1 agr2 agr2 >Show a=2/20/Yes qc:OK close >ok stored3:500',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Cell_l1_Keep_m0_next()
    // CLAIM: on page "REC MarkedMoves Plain" with 5 rows, no row marked, the calls Show, Keep, next, ok give this trigger order, these rows and these stored values.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(5, '');

        P.OpenEdit();
        DoPlain(P, 'Show', 0);
        ReadPlain(P, 'a');
        DoPlain(P, 'Keep', 0);
        ReadPlain(P, 'b');
        DoPlain(P, 'next', 0);
        ReadPlain(P, 'o');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr1 agr1 act:1/1 >Show a=0/0/No act:0/1 >Keep b=0/0/No >next:0 o=0/0/'
            + 'No qc:OK close >ok',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Cell_l1_Keep_m1_last()
    // CLAIM: on page "REC MarkedMoves Plain" with 5 rows, rows 2 marked, the calls Show, Keep, last, ok give this trigger order, these rows and these stored values.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(5, '2');

        P.OpenEdit();
        DoPlain(P, 'Show', 0);
        ReadPlain(P, 'a');
        DoPlain(P, 'Keep', 0);
        ReadPlain(P, 'b');
        DoPlain(P, 'last', 0);
        ReadPlain(P, 'o');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr1 agr1 act:1/1 agr2 agr2 >Show a=2/20/Yes agr2 act:2/1 agr2 agr2 >K'
            + 'eep b=2/20/Yes >last:1 o=2/20/Yes agr2 qc:OK close >ok',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Cell_save_StayChangeSave()
    // CLAIM: a save by the action: the list keeps every row.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoPlain(P, 'next', 0);
        DoPlain(P, 'StayChangeSave', 0);
        ReadPlain(P, 'a');
        DoPlain(P, 'next', 0);
        ReadPlain(P, 'n');
        DoPlain(P, 'first', 0);
        ReadPlain(P, 'f');
        DoPlain(P, 'next', 0);
        ReadPlain(P, 'n2');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 om2:20>999 act:2/999/1 agr2 >StayChan'
            + 'geSave a=2/999/Yes >next:1 n=3/30/No >first:1 f=1/10/No >next:1 n2=2/999/Yes qc:OK close >ok stored2'
            + ':999',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Cell_save_StayChangeUpdate()
    // CLAIM: a save by the action: the row is saved and the marked rows are shown.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoPlain(P, 'next', 0);
        DoPlain(P, 'StayChangeUpdate', 0);
        ReadPlain(P, 'a');
        DoPlain(P, 'next', 0);
        ReadPlain(P, 'n');
        DoPlain(P, 'first', 0);
        ReadPlain(P, 'f');
        DoPlain(P, 'next', 0);
        ReadPlain(P, 'n2');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 om2:20>999 act:2/999/1 agr2 agr2 agr4'
            + ' agr6 agr2 >StayChangeUpdate a=2/999/Yes >next:1 n=4/40/Yes >first:1 f=2/999/Yes >next:1 n2=4/40/Yes'
            + ' agr4 qc:OK close >ok stored2:999',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Cell_save_MoveChangeSave()
    // CLAIM: a save by the action: the other row is not written.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoPlain(P, 'next', 0);
        DoPlain(P, 'MoveChangeSave', 0);
        ReadPlain(P, 'a');
        DoPlain(P, 'next', 0);
        ReadPlain(P, 'n');
        DoPlain(P, 'first', 0);
        ReadPlain(P, 'f');
        DoPlain(P, 'next', 0);
        ReadPlain(P, 'n2');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 act:2/999/1 agr2 agr2 agr4 agr6 agr2 '
            + '>MoveChangeSave a=2/20/Yes >next:1 n=4/40/Yes >first:1 f=2/20/Yes >next:1 n2=4/40/Yes agr4 qc:OK clo'
            + 'se >ok',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Cell_save_MoveChangeUpdate()
    // CLAIM: a save by the action: the other row is not written.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoPlain(P, 'next', 0);
        DoPlain(P, 'MoveChangeUpdate', 0);
        ReadPlain(P, 'a');
        DoPlain(P, 'next', 0);
        ReadPlain(P, 'n');
        DoPlain(P, 'first', 0);
        ReadPlain(P, 'f');
        DoPlain(P, 'next', 0);
        ReadPlain(P, 'n2');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 act:2/999/1 agr2 agr2 agr4 agr6 agr2 '
            + '>MoveChangeUpdate a=2/20/Yes >next:1 n=4/40/Yes >first:1 f=2/20/Yes >next:1 n2=4/40/Yes agr4 qc:OK c'
            + 'lose >ok',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Cell_save_GetUnchangedSave()
    // CLAIM: a save by the action: Rec gets the key of the row shown back.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoPlain(P, 'next', 0);
        DoPlain(P, 'GetUnchangedSave', 0);
        ReadPlain(P, 'a');
        DoPlain(P, 'next', 0);
        ReadPlain(P, 'n');
        DoPlain(P, 'first', 0);
        ReadPlain(P, 'f');
        DoPlain(P, 'next', 0);
        ReadPlain(P, 'n2');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 act:2/60/1 agr2 agr2 agr4 agr6 agr2 >'
            + 'GetUnchangedSave a=2/20/Yes >next:1 n=4/40/Yes >first:1 f=2/20/Yes >next:1 n2=4/40/Yes agr4 qc:OK cl'
            + 'ose >ok',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Cell_save_MoveChangeUpdateOff()
    // CLAIM: a save by the action: turning the view off writes no other row.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoPlain(P, 'next', 0);
        DoPlain(P, 'Keep', 0);
        DoPlain(P, 'MoveChangeUpdateOff', 0);
        ReadPlain(P, 'a');
        DoPlain(P, 'next', 0);
        ReadPlain(P, 'n');
        DoPlain(P, 'first', 0);
        ReadPlain(P, 'f');
        DoPlain(P, 'next', 0);
        ReadPlain(P, 'n2');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 act:2/1 agr2 agr2 agr4 agr6 agr2 >Kee'
            + 'p agr2 act:2/999/0 agr2 agr2 agr3 agr4 agr5 agr6 agr7 agr2 agr1 >MoveChangeUpdateOff a=2/20/Yes >nex'
            + 't:1 n=3/30/No >first:1 f=1/10/No >next:1 n2=2/20/Yes agr2 qc:OK close >ok',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Cell_save_SaveThenTurnOn()
    // CLAIM: a save by the action: the order of the two calls.
    var
        P: TestPage "REC MarkedMoves Plain";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoPlain(P, 'next', 0);
        DoPlain(P, 'SaveThenTurnOn', 0);
        ReadPlain(P, 'a');
        DoPlain(P, 'next', 0);
        ReadPlain(P, 'n');
        DoPlain(P, 'first', 0);
        ReadPlain(P, 'f');
        DoPlain(P, 'next', 0);
        ReadPlain(P, 'n2');
        DoPlain(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 om2:20>999 act:2/999/1 agr2 >SaveThen'
            + 'TurnOn a=2/999/Yes >next:1 n=3/30/No >first:1 f=1/10/No >next:1 n2=2/999/Yes qc:OK close >ok stored2'
            + ':999',
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [ModalPageHandler]
    procedure LookupHandler(var P: TestPage "REC MarkedMoves Plain")
    begin
        case Scenario of
            'MarkedOnly_ActionClearsMarks_EmptyViewHasNoOKAction':
                begin
                    DoPlain(P, 'goto', 5);
                    DoPlain(P, 'ClearAfter', 0);
                    DoPlain(P, 'ok', 0);
                end;
            'MarkedOnly_SetValueThenCancelOnModalPage_Saves':
                begin
                    DoPlain(P, 'Show', 0);
                    DoPlain(P, 'setVal', 500);
                    DoPlain(P, 'cancel', 0);
                end;
        end;
    end;

    local procedure Initialize(Total: Integer; PresetMarks: Text)
    var
        Row: Record "REC MarkedMoves Row";
        No: Integer;
    begin
        Row.DeleteAll();
        for No := 1 to Total do begin
            Row.No := No;
            Row.Alt := 1000 - No;
            Row.Val := No * 10;
            Row.Insert(false);
        end;
        Commit();
        Log.Reset(Total, PresetMarks);
    end;

    local procedure AddStoredChanges()
    var
        Row: Record "REC MarkedMoves Row";
    begin
        if Row.FindSet() then
            repeat
                if Row.Val <> Row.No * 10 then
                    Log.Add('stored' + Format(Row.No) + ':' + Format(Row.Val));
            until Row.Next() = 0;
    end;

    local procedure StepLabel(Op: Text; Arg: Integer): Text
    begin
        case Op of
            'goto':
                exit('>goto' + Format(Arg) + ':');
            'setVal':
                exit('>setVal');
            'first', 'next', 'prev', 'last', 'nextn':
                exit('>' + Op + ':');
            else
                exit('>' + Op);
        end;
    end;

    local procedure ReadPlain(var P: TestPage "REC MarkedMoves Plain"; Tag: Text)
    begin
        if TryReadPlain(P) then
            Log.Add(Tag + '=' + Seen)
        else
            Log.Add(Tag + '!' + CopyStr(GetLastErrorText(), 1, 60));
    end;

    [TryFunction]
    local procedure TryReadPlain(var P: TestPage "REC MarkedMoves Plain")
    begin
        Seen := P.No.Value() + '/' + P.Val.Value() + '/' + P.Mark.Value();
    end;

    local procedure DoPlain(var P: TestPage "REC MarkedMoves Plain"; Op: Text; Arg: Integer)
    var
        Label: Text;
    begin
        Label := StepLabel(Op, Arg);
        Res := '';
        if TryDoPlain(P, Op, Arg) then
            Log.Add(Label + Res)
        else
            Log.Add(Label + '!' + CopyStr(GetLastErrorText(), 1, 90));
    end;

    [TryFunction]
    local procedure TryDoPlain(var P: TestPage "REC MarkedMoves Plain"; Op: Text; Arg: Integer)
    var
        Steps: Integer;
    begin
        case Op of
            'goto':
                Res := Format(P.GoToKey(Arg), 0, 2);
            'Loop':
                P.Loop.Invoke();
            'next':
                Res := Format(P.Next(), 0, 2);
            'first':
                Res := Format(P.First(), 0, 2);
            'last':
                Res := Format(P.Last(), 0, 2);
            'ok':
                P.OK().Invoke();
            'DescBefore':
                P.DescBefore.Invoke();
            'RangeBefore':
                P.RangeBefore.Invoke();
            'ClearAfter':
                P.ClearAfter.Invoke();
            'Plain':
                P.Plain.Invoke();
            'Show':
                P.Show.Invoke();
            'setVal':
                P.Val.SetValue(Arg);
            'cancel':
                P.Cancel().Invoke();
            'nextn':
                begin
                    for Steps := 1 to Arg do begin
                        if not P.Next() then begin
                            Res := 'end' + Format(Steps);
                            exit;
                        end;
                    end;
                    Res := 'more';
                end;
            'LoopUpdT':
                P.LoopUpdT.Invoke();
            'StayChangeSave':
                P.StayChangeSave.Invoke();
            'StayChangeUpdate':
                P.StayChangeUpdate.Invoke();
            'MoveChangeSave':
                P.MoveChangeSave.Invoke();
            'MoveChangeUpdate':
                P.MoveChangeUpdate.Invoke();
            'GetUnchangedSave':
                P.GetUnchangedSave.Invoke();
            'MoveChangeUpdateOff':
                P.MoveChangeUpdateOff.Invoke();
            'SaveThenTurnOn':
                P.SaveThenTurnOn.Invoke();
            'prev':
                Res := Format(P.Previous(), 0, 2);
            'Keep':
                P.Keep.Invoke();
            'NoopUpdF':
                P.NoopUpdF.Invoke();
            else
                Error('unknown step %1', Op);
        end;
    end;

    local procedure ReadVars(var P: TestPage "REC MarkedMoves Vars"; Tag: Text)
    begin
        if TryReadVars(P) then
            Log.Add(Tag + '=' + Seen)
        else
            Log.Add(Tag + '!' + CopyStr(GetLastErrorText(), 1, 60));
    end;

    [TryFunction]
    local procedure TryReadVars(var P: TestPage "REC MarkedMoves Vars")
    begin
        Seen := P.No.Value() + '/' + P.Val.Value() + '/' + P.Mark.Value() + '/' + P.V.Value() + '/' + P.E.Value() + '/' + P.R.Value() + '/' + P.C.Value();
    end;

    local procedure DoVars(var P: TestPage "REC MarkedMoves Vars"; Op: Text; Arg: Integer)
    var
        Label: Text;
    begin
        Label := StepLabel(Op, Arg);
        Res := '';
        if TryDoVars(P, Op, Arg) then
            Log.Add(Label + Res)
        else
            Log.Add(Label + '!' + CopyStr(GetLastErrorText(), 1, 90));
    end;

    [TryFunction]
    local procedure TryDoVars(var P: TestPage "REC MarkedMoves Vars"; Op: Text; Arg: Integer)
    var
        Steps: Integer;
    begin
        case Op of
            'goto':
                Res := Format(P.GoToKey(Arg), 0, 2);
            'Show':
                P.Show.Invoke();
            'first':
                Res := Format(P.First(), 0, 2);
            'next':
                Res := Format(P.Next(), 0, 2);
            'prev':
                Res := Format(P.Previous(), 0, 2);
            'last':
                Res := Format(P.Last(), 0, 2);
            'ok':
                P.OK().Invoke();
            else
                Error('unknown step %1', Op);
        end;
    end;

    local procedure ReadCurrRec(var P: TestPage "REC MarkedMoves CurrRec"; Tag: Text)
    begin
        if TryReadCurrRec(P) then
            Log.Add(Tag + '=' + Seen)
        else
            Log.Add(Tag + '!' + CopyStr(GetLastErrorText(), 1, 60));
    end;

    [TryFunction]
    local procedure TryReadCurrRec(var P: TestPage "REC MarkedMoves CurrRec")
    begin
        Seen := P.No.Value() + '/' + P.Val.Value() + '/' + P.Mark.Value() + '/' + P.V.Value() + '/' + P.E.Value() + '/' + P.R.Value() + '/' + P.C.Value();
    end;

    local procedure DoCurrRec(var P: TestPage "REC MarkedMoves CurrRec"; Op: Text; Arg: Integer)
    var
        Label: Text;
    begin
        Label := StepLabel(Op, Arg);
        Res := '';
        if TryDoCurrRec(P, Op, Arg) then
            Log.Add(Label + Res)
        else
            Log.Add(Label + '!' + CopyStr(GetLastErrorText(), 1, 90));
    end;

    [TryFunction]
    local procedure TryDoCurrRec(var P: TestPage "REC MarkedMoves CurrRec"; Op: Text; Arg: Integer)
    var
        Steps: Integer;
    begin
        case Op of
            'goto':
                Res := Format(P.GoToKey(Arg), 0, 2);
            'Show':
                P.Show.Invoke();
            'first':
                Res := Format(P.First(), 0, 2);
            'next':
                Res := Format(P.Next(), 0, 2);
            'prev':
                Res := Format(P.Previous(), 0, 2);
            'last':
                Res := Format(P.Last(), 0, 2);
            'ok':
                P.OK().Invoke();
            else
                Error('unknown step %1', Op);
        end;
    end;

    local procedure DoPageModify(var P: TestPage "REC MarkedMoves PageModify"; Op: Text; Arg: Integer)
    var
        Label: Text;
    begin
        Label := StepLabel(Op, Arg);
        Res := '';
        if TryDoPageModify(P, Op, Arg) then
            Log.Add(Label + Res)
        else
            Log.Add(Label + '!' + CopyStr(GetLastErrorText(), 1, 90));
    end;

    [TryFunction]
    local procedure TryDoPageModify(var P: TestPage "REC MarkedMoves PageModify"; Op: Text; Arg: Integer)
    var
        Steps: Integer;
    begin
        case Op of
            'Show':
                P.Show.Invoke();
            'setVal':
                P.Val.SetValue(Arg);
            'ok':
                P.OK().Invoke();
            else
                Error('unknown step %1', Op);
        end;
    end;

    local procedure ReadShownPart(var P: TestPage "REC MarkedMoves ShownPart"; Tag: Text)
    begin
        if TryReadShownPart(P) then
            Log.Add(Tag + '=' + Seen)
        else
            Log.Add(Tag + '!' + CopyStr(GetLastErrorText(), 1, 60));
    end;

    [TryFunction]
    local procedure TryReadShownPart(var P: TestPage "REC MarkedMoves ShownPart")
    begin
        Seen := P.No.Value() + '/' + P.Val.Value() + '/' + P.Mark.Value();
    end;

    local procedure DoShownPart(var P: TestPage "REC MarkedMoves ShownPart"; Op: Text; Arg: Integer)
    var
        Label: Text;
    begin
        Label := StepLabel(Op, Arg);
        Res := '';
        if TryDoShownPart(P, Op, Arg) then
            Log.Add(Label + Res)
        else
            Log.Add(Label + '!' + CopyStr(GetLastErrorText(), 1, 90));
    end;

    [TryFunction]
    local procedure TryDoShownPart(var P: TestPage "REC MarkedMoves ShownPart"; Op: Text; Arg: Integer)
    var
        Steps: Integer;
    begin
        case Op of
            'goto':
                Res := Format(P.GoToKey(Arg), 0, 2);
            'setVal':
                P.Val.SetValue(Arg);
            'Show':
                P.Show.Invoke();
            'ok':
                P.OK().Invoke();
            else
                Error('unknown step %1', Op);
        end;
    end;

    local procedure ReadLinkedPart(var P: TestPage "REC MarkedMoves LinkedPart"; Tag: Text)
    begin
        if TryReadLinkedPart(P) then
            Log.Add(Tag + '=' + Seen)
        else
            Log.Add(Tag + '!' + CopyStr(GetLastErrorText(), 1, 60));
    end;

    [TryFunction]
    local procedure TryReadLinkedPart(var P: TestPage "REC MarkedMoves LinkedPart")
    begin
        Seen := P.No.Value() + '/' + P.Val.Value() + '/' + P.Mark.Value();
    end;

    local procedure DoLinkedPart(var P: TestPage "REC MarkedMoves LinkedPart"; Op: Text; Arg: Integer)
    var
        Label: Text;
    begin
        Label := StepLabel(Op, Arg);
        Res := '';
        if TryDoLinkedPart(P, Op, Arg) then
            Log.Add(Label + Res)
        else
            Log.Add(Label + '!' + CopyStr(GetLastErrorText(), 1, 90));
    end;

    [TryFunction]
    local procedure TryDoLinkedPart(var P: TestPage "REC MarkedMoves LinkedPart"; Op: Text; Arg: Integer)
    var
        Steps: Integer;
    begin
        case Op of
            'goto':
                Res := Format(P.GoToKey(Arg), 0, 2);
            'Show':
                P.Show.Invoke();
            'next':
                Res := Format(P.Next(), 0, 2);
            'ok':
                P.OK().Invoke();
            else
                Error('unknown step %1', Op);
        end;
    end;

    [Test]
    procedure Run_SaveRecord_StayOnSaveOff()
    // CLAIM: a save, then MarkedOnly(false) in the same action: the stored row, the rows shown and the triggers.
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'next', 0);
        Log.SetScript('chg,on,save,off');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 om2:20>999 act:2/999/0 '
            + 'agr2 >Run a=2/999/Yes >next:1 n=3/30/No >first:1 f=1/10/No >next:1 n2=2/999/Yes >ok '
            + 'stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_SaveRecord_MoveOnSaveOff()
    // CLAIM: a save, then MarkedOnly(false) in the same action: the stored row, the rows shown and the triggers.
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'next', 0);
        Log.SetScript('move,chg,on,save,off');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 act:2/999/0 agr2 agr2 '
            + 'agr3 agr4 agr5 agr6 agr7 agr2 agr1 >Run a=2/20/Yes >next:1 n=3/30/No >first:1 f=1/10/No '
            + '>next:1 n2=2/20/Yes agr2 >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_SaveRecord_ViewStaySaveOff()
    // CLAIM: a save, then MarkedOnly(false) in the same action: the stored row, the rows shown and the triggers.
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'next', 0);
        Log.SetScript('keep');
        DoRun(P, 'Run', 0);
        Log.SetScript('chg,save,off');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 act:2/20/1 agr2 agr2 '
            + 'agr4 agr6 agr2 >Run agr2 om2:20>999 act:2/999/0 agr2 >Run a=2/999/Yes >next:1 '
            + 'n=4/40/Yes >first:1 f=2/999/Yes >next:1 n2=4/40/Yes agr4 >ok stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_SaveRecord_ViewMoveSaveOff()
    // CLAIM: a save, then MarkedOnly(false) in the same action: the stored row, the rows shown and the triggers.
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'next', 0);
        Log.SetScript('keep');
        DoRun(P, 'Run', 0);
        Log.SetScript('move,chg,save,off');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 act:2/20/1 agr2 agr2 '
            + 'agr4 agr6 agr2 >Run agr2 act:2/999/0 agr2 agr2 agr3 agr4 agr5 agr6 agr7 agr2 agr1 >Run '
            + 'a=2/20/Yes >next:1 n=3/30/No >first:1 f=1/10/No >next:1 n2=2/20/Yes agr2 >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_SaveRecord_StayOnSave_ThenOff()
    // CLAIM: a save, then MarkedOnly(false) in a second action: the stored row, the rows shown and the triggers.
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'next', 0);
        Log.SetScript('chg,on,save');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        Log.SetScript('off');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'b');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 om2:20>999 act:2/999/1 '
            + 'agr2 >Run a=2/999/Yes agr2 act:2/999/0 agr2 agr2 agr3 agr4 agr5 agr6 agr7 agr2 agr1 '
            + '>Run b=2/999/Yes >next:1 n=3/30/No >first:1 f=1/10/No >next:1 n2=2/999/Yes agr2 >ok '
            + 'stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_SaveRecord_MoveOnSave_ThenOff()
    // CLAIM: a save, then MarkedOnly(false) in a second action: the stored row, the rows shown and the triggers.
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'next', 0);
        Log.SetScript('move,chg,on,save');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        Log.SetScript('off');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'b');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 act:2/999/1 agr2 agr2 '
            + 'agr4 agr6 agr2 >Run a=2/20/Yes agr2 act:2/20/0 agr2 agr2 agr3 agr4 agr5 agr6 agr7 agr2 '
            + 'agr1 >Run b=2/20/Yes >next:1 n=3/30/No >first:1 f=1/10/No >next:1 n2=2/20/Yes agr2 >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_SaveRecord_ViewMoveSave_ThenOff()
    // CLAIM: a save, then MarkedOnly(false) in a second action: the stored row, the rows shown and the triggers.
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'next', 0);
        Log.SetScript('keep');
        DoRun(P, 'Run', 0);
        Log.SetScript('move,chg,save');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        Log.SetScript('off');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'b');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 act:2/20/1 agr2 agr2 '
            + 'agr4 agr6 agr2 >Run agr2 act:2/999/1 agr2 agr2 agr4 agr6 agr2 >Run a=2/20/Yes agr2 '
            + 'act:2/20/0 agr2 agr2 agr3 agr4 agr5 agr6 agr7 agr2 agr1 >Run b=2/20/Yes >next:1 '
            + 'n=3/30/No >first:1 f=1/10/No >next:1 n2=2/20/Yes agr2 >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_SaveRecord_MoveOnSaveAssign()
    // CLAIM: a field assignment after a save in the same action: what the table and the page hold.
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'next', 0);
        Log.SetScript('move,chg,on,save,chg2');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 act:2/555/1 agr2 agr2 '
            + 'agr4 agr6 agr2 >Run a=2/20/Yes >next:1 n=4/40/Yes >first:1 f=2/20/Yes >next:1 n2=4/40/Yes '
            + 'agr4 >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_SaveRecord_StayOnSaveAssign()
    // CLAIM: a field assignment after a save in the same action: what the table and the page hold.
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'next', 0);
        Log.SetScript('chg,on,save,chg2');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 om2:20>999 act:2/555/1 '
            + 'agr2 >Run a=2/555/Yes >next:1 n=3/30/No >first:1 f=1/10/No >next:1 n2=2/555/Yes >ok '
            + 'stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_SaveRecord_StayOnUnchSaveAssign()
    // CLAIM: a field assignment after a save in the same action: what the table and the page hold.
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'next', 0);
        Log.SetScript('on,save,chg2');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 act:2/555/1 agr2 >Run '
            + 'a=2/555/Yes >next:1 n=3/30/No >first:1 f=1/10/No >next:1 n2=2/555/Yes >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_SaveRecord_ViewStaySaveAssign()
    // CLAIM: a field assignment after a save in the same action: what the table and the page hold.
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'next', 0);
        Log.SetScript('keep');
        DoRun(P, 'Run', 0);
        Log.SetScript('chg,save,chg2');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 act:2/20/1 agr2 agr2 '
            + 'agr4 agr6 agr2 >Run agr2 om2:20>999 act:2/555/1 agr2 >Run a=2/555/Yes >next:1 '
            + 'n=4/40/Yes >first:1 f=2/555/Yes >next:1 n2=4/40/Yes agr4 >ok stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_SaveRecord_NoViewSaveAssign()
    // CLAIM: a field assignment after a save in the same action: what the table and the page hold.
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'next', 0);
        Log.SetScript('chg,save,chg2');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 om2:20>999 act:2/555/0 '
            + 'agr2 >Run a=2/555/Yes >next:1 n=3/30/No >first:1 f=1/10/No >next:1 n2=2/555/Yes >ok '
            + 'stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_SaveRecord_StaySaveThenOn()
    // CLAIM: a changed row saved on the shown row, before or after MarkedOnly(true).
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'next', 0);
        Log.SetScript('chg,save,on');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 om2:20>999 act:2/999/1 '
            + 'agr2 >Run a=2/999/Yes >next:1 n=3/30/No >first:1 f=1/10/No >next:1 n2=2/999/Yes >ok '
            + 'stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_SaveRecord_StayOnThenSave()
    // CLAIM: a changed row saved on the shown row, before or after MarkedOnly(true).
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'next', 0);
        Log.SetScript('chg,on,save');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 om2:20>999 act:2/999/1 '
            + 'agr2 >Run a=2/999/Yes >next:1 n=3/30/No >first:1 f=1/10/No >next:1 n2=2/999/Yes >ok '
            + 'stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_SaveRecord_UnmarkedSaveThenOn()
    // CLAIM: a changed row saved on the shown row, before or after MarkedOnly(true).
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'goto', 3);
        Log.SetScript('chg,save,on');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >goto3:1 agr3 agr3 om3:30>999 act:3/999/1 '
            + 'agr4 >Run a=3/30/Yes >next:1 n=4/40/Yes >first:1 f=1/10/No >next:1 n2=2/20/Yes agr2 >ok '
            + 'stored3:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_SaveRecord_UnmarkedOnThenSave()
    // CLAIM: a changed row saved on the shown row, before or after MarkedOnly(true).
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'goto', 3);
        Log.SetScript('chg,on,save');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >goto3:1 agr3 agr3 om3:30>999 act:3/999/1 '
            + 'agr4 >Run a=3/30/Yes >next:1 n=4/40/Yes >first:1 f=1/10/No >next:1 n2=2/20/Yes agr2 >ok '
            + 'stored3:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_SaveRecord_ViewStaySave()
    // CLAIM: a changed row saved on the shown row, before or after MarkedOnly(true).
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'next', 0);
        Log.SetScript('keep');
        DoRun(P, 'Run', 0);
        Log.SetScript('chg,save');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 act:2/20/1 agr2 agr2 '
            + 'agr4 agr6 agr2 >Run agr2 om2:20>999 act:2/999/1 agr2 >Run a=2/999/Yes >next:1 '
            + 'n=4/40/Yes >first:1 f=2/999/Yes >next:1 n2=4/40/Yes agr4 >ok stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_UpdateTrue_StayOnSaveOff()
    // CLAIM: a save, then MarkedOnly(false) in the same action: the stored row, the rows shown and the triggers.
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'next', 0);
        Log.SetScript('chg,on,upd,off');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 om2:20>999 act:2/999/0 '
            + 'agr2 agr2 agr3 agr4 agr5 agr6 agr7 agr2 agr1 >Run a=2/999/Yes >next:1 n=3/30/No >first:1 '
            + 'f=1/10/No >next:1 n2=2/999/Yes agr2 >ok stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_UpdateTrue_MoveOnSaveOff()
    // CLAIM: a save, then MarkedOnly(false) in the same action: the stored row, the rows shown and the triggers.
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'next', 0);
        Log.SetScript('move,chg,on,upd,off');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 act:2/999/0 agr2 agr2 '
            + 'agr3 agr4 agr5 agr6 agr7 agr2 agr1 >Run a=2/20/Yes >next:1 n=3/30/No >first:1 f=1/10/No '
            + '>next:1 n2=2/20/Yes agr2 >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_UpdateTrue_ViewStaySaveOff()
    // CLAIM: a save, then MarkedOnly(false) in the same action: the stored row, the rows shown and the triggers.
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'next', 0);
        Log.SetScript('keep');
        DoRun(P, 'Run', 0);
        Log.SetScript('chg,upd,off');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 act:2/20/1 agr2 agr2 '
            + 'agr4 agr6 agr2 >Run agr2 om2:20>999 act:2/999/0 agr2 agr2 agr3 agr4 agr5 agr6 agr7 '
            + 'agr2 agr1 >Run a=2/999/Yes >next:1 n=3/30/No >first:1 f=1/10/No >next:1 n2=2/999/Yes agr2 '
            + '>ok stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_UpdateTrue_ViewMoveSaveOff()
    // CLAIM: a save, then MarkedOnly(false) in the same action: the stored row, the rows shown and the triggers.
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'next', 0);
        Log.SetScript('keep');
        DoRun(P, 'Run', 0);
        Log.SetScript('move,chg,upd,off');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 act:2/20/1 agr2 agr2 '
            + 'agr4 agr6 agr2 >Run agr2 act:2/999/0 agr2 agr2 agr3 agr4 agr5 agr6 agr7 agr2 agr1 >Run '
            + 'a=2/20/Yes >next:1 n=3/30/No >first:1 f=1/10/No >next:1 n2=2/20/Yes agr2 >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_UpdateTrue_StayOnSave_ThenOff()
    // CLAIM: a save, then MarkedOnly(false) in a second action: the stored row, the rows shown and the triggers.
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'next', 0);
        Log.SetScript('chg,on,upd');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        Log.SetScript('off');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'b');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 om2:20>999 act:2/999/1 '
            + 'agr2 agr2 agr4 agr6 agr2 >Run a=2/999/Yes agr2 act:2/999/0 agr2 agr2 agr3 agr4 agr5 '
            + 'agr6 agr7 agr2 agr1 >Run b=2/999/Yes >next:1 n=3/30/No >first:1 f=1/10/No >next:1 '
            + 'n2=2/999/Yes agr2 >ok stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_UpdateTrue_MoveOnSave_ThenOff()
    // CLAIM: a save, then MarkedOnly(false) in a second action: the stored row, the rows shown and the triggers.
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'next', 0);
        Log.SetScript('move,chg,on,upd');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        Log.SetScript('off');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'b');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 act:2/999/1 agr2 agr2 '
            + 'agr4 agr6 agr2 >Run a=2/20/Yes agr2 act:2/20/0 agr2 agr2 agr3 agr4 agr5 agr6 agr7 agr2 '
            + 'agr1 >Run b=2/20/Yes >next:1 n=3/30/No >first:1 f=1/10/No >next:1 n2=2/20/Yes agr2 >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_UpdateTrue_ViewMoveSave_ThenOff()
    // CLAIM: a save, then MarkedOnly(false) in a second action: the stored row, the rows shown and the triggers.
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'next', 0);
        Log.SetScript('keep');
        DoRun(P, 'Run', 0);
        Log.SetScript('move,chg,upd');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        Log.SetScript('off');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'b');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 act:2/20/1 agr2 agr2 '
            + 'agr4 agr6 agr2 >Run agr2 act:2/999/1 agr2 agr2 agr4 agr6 agr2 >Run a=2/20/Yes agr2 '
            + 'act:2/20/0 agr2 agr2 agr3 agr4 agr5 agr6 agr7 agr2 agr1 >Run b=2/20/Yes >next:1 '
            + 'n=3/30/No >first:1 f=1/10/No >next:1 n2=2/20/Yes agr2 >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_UpdateTrue_MoveOnSaveAssign()
    // CLAIM: a field assignment after a save in the same action: what the table and the page hold.
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'next', 0);
        Log.SetScript('move,chg,on,upd,chg2');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 act:2/555/1 agr2 agr2 '
            + 'agr4 agr6 agr2 >Run a=2/20/Yes >next:1 n=4/40/Yes >first:1 f=2/20/Yes >next:1 n2=4/40/Yes '
            + 'agr4 >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_UpdateTrue_StayOnSaveAssign()
    // CLAIM: a field assignment after a save in the same action: what the table and the page hold.
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'next', 0);
        Log.SetScript('chg,on,upd,chg2');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 om2:20>999 act:2/555/1 '
            + 'agr2 agr2 agr4 agr6 agr2 >Run a=2/999/Yes >next:1 n=4/40/Yes >first:1 f=2/999/Yes >next:1 '
            + 'n2=4/40/Yes agr4 >ok stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_UpdateTrue_StayOnUnchSaveAssign()
    // CLAIM: a field assignment after a save in the same action: what the table and the page hold.
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'next', 0);
        Log.SetScript('on,upd,chg2');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 act:2/555/1 agr2 agr2 '
            + 'agr4 agr6 agr2 >Run a=2/20/Yes >next:1 n=4/40/Yes >first:1 f=2/20/Yes >next:1 n2=4/40/Yes '
            + 'agr4 >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_UpdateTrue_ViewStaySaveAssign()
    // CLAIM: a field assignment after a save in the same action: what the table and the page hold.
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'next', 0);
        Log.SetScript('keep');
        DoRun(P, 'Run', 0);
        Log.SetScript('chg,upd,chg2');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 act:2/20/1 agr2 agr2 '
            + 'agr4 agr6 agr2 >Run agr2 om2:20>999 act:2/555/1 agr2 agr2 agr4 agr6 agr2 >Run '
            + 'a=2/999/Yes >next:1 n=4/40/Yes >first:1 f=2/999/Yes >next:1 n2=4/40/Yes agr4 >ok '
            + 'stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_UpdateTrue_NoViewSaveAssign()
    // CLAIM: a field assignment after a save in the same action: what the table and the page hold.
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'next', 0);
        Log.SetScript('chg,upd,chg2');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 om2:20>999 act:2/555/0 '
            + 'agr2 agr2 agr3 agr4 agr5 agr6 agr7 agr2 agr1 >Run a=2/999/Yes >next:1 n=3/30/No >first:1 '
            + 'f=1/10/No >next:1 n2=2/999/Yes agr2 >ok stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_UpdateTrue_StaySaveThenOn()
    // CLAIM: a changed row saved on the shown row, before or after MarkedOnly(true).
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'next', 0);
        Log.SetScript('chg,upd,on');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 om2:20>999 act:2/999/1 '
            + 'agr2 agr2 agr4 agr6 agr2 >Run a=2/999/Yes >next:1 n=4/40/Yes >first:1 f=2/999/Yes >next:1 '
            + 'n2=4/40/Yes agr4 >ok stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_UpdateTrue_StayOnThenSave()
    // CLAIM: a changed row saved on the shown row, before or after MarkedOnly(true).
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'next', 0);
        Log.SetScript('chg,on,upd');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 om2:20>999 act:2/999/1 '
            + 'agr2 agr2 agr4 agr6 agr2 >Run a=2/999/Yes >next:1 n=4/40/Yes >first:1 f=2/999/Yes >next:1 '
            + 'n2=4/40/Yes agr4 >ok stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_UpdateTrue_UnmarkedSaveThenOn()
    // CLAIM: a changed row saved on the shown row, before or after MarkedOnly(true).
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'goto', 3);
        Log.SetScript('chg,upd,on');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >goto3:1 agr3 agr3 om3:30>999 act:3/999/1 '
            + 'agr4 agr4 agr6 agr4 agr2 >Run a=4/40/Yes >next:1 n=6/60/Yes >first:1 f=2/20/Yes >next:1 '
            + 'n2=4/40/Yes agr4 >ok stored3:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_UpdateTrue_UnmarkedOnThenSave()
    // CLAIM: a changed row saved on the shown row, before or after MarkedOnly(true).
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'goto', 3);
        Log.SetScript('chg,on,upd');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >goto3:1 agr3 agr3 om3:30>999 act:3/999/1 '
            + 'agr4 agr4 agr6 agr4 agr2 >Run a=4/40/Yes >next:1 n=6/60/Yes >first:1 f=2/20/Yes >next:1 '
            + 'n2=4/40/Yes agr4 >ok stored3:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Run_UpdateTrue_ViewStaySave()
    // CLAIM: a changed row saved on the shown row, before or after MarkedOnly(true).
    var
        P: TestPage "REC MarkedSave Run";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoRun(P, 'next', 0);
        Log.SetScript('keep');
        DoRun(P, 'Run', 0);
        Log.SetScript('chg,upd');
        DoRun(P, 'Run', 0);
        ReadRun(P, 'a');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n');
        DoRun(P, 'first', 0);
        ReadRun(P, 'f');
        DoRun(P, 'next', 0);
        ReadRun(P, 'n2');
        DoRun(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 act:2/20/1 agr2 agr2 '
            + 'agr4 agr6 agr2 >Run agr2 om2:20>999 act:2/999/1 agr2 agr2 agr4 agr6 agr2 >Run '
            + 'a=2/999/Yes >next:1 n=4/40/Yes >first:1 f=2/999/Yes >next:1 n2=4/40/Yes agr4 >ok '
            + 'stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_SaveRecord_StayOnSaveOff()
    // CLAIM: a save, then MarkedOnly(false) in the same action: the stored row, the rows shown and the triggers.
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'next', 0);
        Log.SetScript('chg,on,save,off');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'pom2:20>999 om2:20>999 act:2/999/0 agr2 >Run a=2/999/Yes agr3 agr3 agcr3 >next:1 '
            + 'n=3/30/No agr1 agr1 agcr1 >first:1 f=1/10/No agr2 agr2 agcr2 >next:1 n2=2/999/Yes >ok '
            + 'stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_SaveRecord_MoveOnSaveOff()
    // CLAIM: a save, then MarkedOnly(false) in the same action: the stored row, the rows shown and the triggers.
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'next', 0);
        Log.SetScript('move,chg,on,save,off');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'act:2/999/0 agr2 agr2 agr3 agr4 agr5 agr6 agr7 agr2 agr1 agr2 agr2 agcr2 >Run '
            + 'a=2/20/Yes agr3 agr3 agcr3 >next:1 n=3/30/No agr1 agr1 agcr1 >first:1 f=1/10/No agr2 '
            + 'agr2 agcr2 >next:1 n2=2/20/Yes >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_SaveRecord_ViewStaySaveOff()
    // CLAIM: a save, then MarkedOnly(false) in the same action: the stored row, the rows shown and the triggers.
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'next', 0);
        Log.SetScript('keep');
        DoFull(P, 'Run', 0);
        Log.SetScript('chg,save,off');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'act:2/20/1 agr2 agr2 agr4 agr6 agr2 agr2 agcr2 >Run agr2 pom2:20>999 om2:20>999 '
            + 'act:2/999/0 agr2 >Run a=2/999/Yes agr4 agr4 agcr4 >next:1 n=4/40/Yes agr2 agr2 agcr2 '
            + '>first:1 f=2/999/Yes agr4 agr4 agcr4 >next:1 n2=4/40/Yes >ok stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_SaveRecord_ViewMoveSaveOff()
    // CLAIM: a save, then MarkedOnly(false) in the same action: the stored row, the rows shown and the triggers.
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'next', 0);
        Log.SetScript('keep');
        DoFull(P, 'Run', 0);
        Log.SetScript('move,chg,save,off');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'act:2/20/1 agr2 agr2 agr4 agr6 agr2 agr2 agcr2 >Run agr2 act:2/999/0 agr2 agr2 agr3 '
            + 'agr4 agr5 agr6 agr7 agr2 agr1 agr2 agr2 agcr2 >Run a=2/20/Yes agr3 agr3 agcr3 >next:1 '
            + 'n=3/30/No agr1 agr1 agcr1 >first:1 f=1/10/No agr2 agr2 agcr2 >next:1 n2=2/20/Yes >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_SaveRecord_StayOnSave_ThenOff()
    // CLAIM: a save, then MarkedOnly(false) in a second action: the stored row, the rows shown and the triggers.
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'next', 0);
        Log.SetScript('chg,on,save');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        Log.SetScript('off');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'b');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'pom2:20>999 om2:20>999 act:2/999/1 agr2 >Run a=2/999/Yes agr2 act:2/999/0 agr2 agr2 '
            + 'agr3 agr4 agr5 agr6 agr7 agr2 agr1 agr2 agr2 agcr2 >Run b=2/999/Yes agr3 agr3 agcr3 '
            + '>next:1 n=3/30/No agr1 agr1 agcr1 >first:1 f=1/10/No agr2 agr2 agcr2 >next:1 n2=2/999/Yes '
            + '>ok stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_SaveRecord_MoveOnSave_ThenOff()
    // CLAIM: a save, then MarkedOnly(false) in a second action: the stored row, the rows shown and the triggers.
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'next', 0);
        Log.SetScript('move,chg,on,save');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        Log.SetScript('off');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'b');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'act:2/999/1 agr2 agr2 agr4 agr6 agr2 agr2 agcr2 >Run a=2/20/Yes agr2 act:2/20/0 agr2 '
            + 'agr2 agr3 agr4 agr5 agr6 agr7 agr2 agr1 agr2 agr2 agcr2 >Run b=2/20/Yes agr3 agr3 '
            + 'agcr3 >next:1 n=3/30/No agr1 agr1 agcr1 >first:1 f=1/10/No agr2 agr2 agcr2 >next:1 '
            + 'n2=2/20/Yes >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_SaveRecord_ViewMoveSave_ThenOff()
    // CLAIM: a save, then MarkedOnly(false) in a second action: the stored row, the rows shown and the triggers.
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'next', 0);
        Log.SetScript('keep');
        DoFull(P, 'Run', 0);
        Log.SetScript('move,chg,save');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        Log.SetScript('off');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'b');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'act:2/20/1 agr2 agr2 agr4 agr6 agr2 agr2 agcr2 >Run agr2 act:2/999/1 agr2 agr2 agr4 '
            + 'agr6 agr2 agr2 agcr2 >Run a=2/20/Yes agr2 act:2/20/0 agr2 agr2 agr3 agr4 agr5 agr6 '
            + 'agr7 agr2 agr1 agr2 agr2 agcr2 >Run b=2/20/Yes agr3 agr3 agcr3 >next:1 n=3/30/No agr1 '
            + 'agr1 agcr1 >first:1 f=1/10/No agr2 agr2 agcr2 >next:1 n2=2/20/Yes >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_SaveRecord_MoveOnSaveAssign()
    // CLAIM: a field assignment after a save in the same action: what the table and the page hold.
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'next', 0);
        Log.SetScript('move,chg,on,save,chg2');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'act:2/555/1 agr2 agr2 agr4 agr6 agr2 agr2 agcr2 >Run a=2/20/Yes agr4 agr4 agcr4 >next:1 '
            + 'n=4/40/Yes agr2 agr2 agcr2 >first:1 f=2/20/Yes agr4 agr4 agcr4 >next:1 n2=4/40/Yes >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_SaveRecord_StayOnSaveAssign()
    // CLAIM: a field assignment after a save in the same action: what the table and the page hold.
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'next', 0);
        Log.SetScript('chg,on,save,chg2');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
#if BC28PLUS and not BC29PLUS
            // Version difference (corpus CI): 28.5 keeps the rows it held after the save; 27.5 and 29.0 load the marked rows again.
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'pom2:20>999 om2:20>999 act:2/555/1 agr2 >Run a=2/555/Yes agr3 agr2 agr2 agcr2 >next:1 '
            + 'n=2/999/Yes agr1 agr2 agr2 agcr2 >first:1 f=2/999/Yes agr4 agr4 agcr4 >next:1 '
            + 'n2=4/40/Yes >ok stored2:999',
#else
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'pom2:20>999 om2:20>999 act:2/555/1 agr2 >Run a=2/555/Yes agr3 agr4 agr6 agr4 agr2 agr4 agr4 '
            + 'agcr4 >next:1 n=4/40/Yes agr2 agr2 agcr2 >first:1 f=2/999/Yes agr4 agr4 agcr4 >next:1 '
            + 'n2=4/40/Yes >ok stored2:999',
#endif
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_SaveRecord_StayOnUnchSaveAssign()
    // CLAIM: a field assignment after a save in the same action: what the table and the page hold.
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'next', 0);
        Log.SetScript('on,save,chg2');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
#if BC28PLUS and not BC29PLUS
            // Version difference (corpus CI): 28.5 keeps the rows it held after the save; 27.5 and 29.0 load the marked rows again.
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'act:2/555/1 agr2 >Run a=2/555/Yes agr3 agr2 agr2 agcr2 >next:1 n=2/20/Yes agr1 agr2 '
            + 'agr2 agcr2 >first:1 f=2/20/Yes agr4 agr4 agcr4 >next:1 n2=4/40/Yes >ok',
#else
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'act:2/555/1 agr2 >Run a=2/555/Yes agr3 agr4 agr6 agr4 agr2 agr4 agr4 agcr4 >next:1 n=4/40/Yes '
            + 'agr2 agr2 agcr2 >first:1 f=2/20/Yes agr4 agr4 agcr4 >next:1 n2=4/40/Yes >ok',
#endif
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_SaveRecord_ViewStaySaveAssign()
    // CLAIM: a field assignment after a save in the same action: what the table and the page hold.
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'next', 0);
        Log.SetScript('keep');
        DoFull(P, 'Run', 0);
        Log.SetScript('chg,save,chg2');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'act:2/20/1 agr2 agr2 agr4 agr6 agr2 agr2 agcr2 >Run agr2 pom2:20>999 om2:20>999 '
            + 'act:2/555/1 agr2 >Run a=2/555/Yes agr4 agr4 agcr4 >next:1 n=4/40/Yes agr2 agr2 agcr2 '
            + '>first:1 f=2/999/Yes agr4 agr4 agcr4 >next:1 n2=4/40/Yes >ok stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_SaveRecord_NoViewSaveAssign()
    // CLAIM: a field assignment after a save in the same action: what the table and the page hold.
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'next', 0);
        Log.SetScript('chg,save,chg2');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'pom2:20>999 om2:20>999 act:2/555/0 agr2 >Run a=2/555/Yes agr3 agr3 agcr3 >next:1 '
            + 'n=3/30/No agr1 agr1 agcr1 >first:1 f=1/10/No agr2 agr2 agcr2 >next:1 n2=2/999/Yes >ok '
            + 'stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_SaveRecord_StaySaveThenOn()
    // CLAIM: a changed row saved on the shown row, before or after MarkedOnly(true).
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'next', 0);
        Log.SetScript('chg,save,on');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
#if BC28PLUS and not BC29PLUS
            // Version difference (corpus CI): 28.5 keeps the rows it held after the save; 27.5 and 29.0 load the marked rows again.
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'pom2:20>999 om2:20>999 act:2/999/1 agr2 >Run a=2/999/Yes agr3 agr2 agr2 agcr2 >next:1 '
            + 'n=2/999/Yes agr1 agr2 agr2 agcr2 >first:1 f=2/999/Yes agr4 agr4 agcr4 >next:1 '
            + 'n2=4/40/Yes >ok stored2:999',
#else
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'pom2:20>999 om2:20>999 act:2/999/1 agr2 >Run a=2/999/Yes agr3 agr4 agr6 agr4 agr2 agr4 agr4 '
            + 'agcr4 >next:1 n=4/40/Yes agr2 agr2 agcr2 >first:1 f=2/999/Yes agr4 agr4 agcr4 >next:1 '
            + 'n2=4/40/Yes >ok stored2:999',
#endif
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_SaveRecord_StayOnThenSave()
    // CLAIM: a changed row saved on the shown row, before or after MarkedOnly(true).
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'next', 0);
        Log.SetScript('chg,on,save');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
#if BC28PLUS and not BC29PLUS
            // Version difference (corpus CI): 28.5 keeps the rows it held after the save; 27.5 and 29.0 load the marked rows again.
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'pom2:20>999 om2:20>999 act:2/999/1 agr2 >Run a=2/999/Yes agr3 agr2 agr2 agcr2 >next:1 '
            + 'n=2/999/Yes agr1 agr2 agr2 agcr2 >first:1 f=2/999/Yes agr4 agr4 agcr4 >next:1 '
            + 'n2=4/40/Yes >ok stored2:999',
#else
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'pom2:20>999 om2:20>999 act:2/999/1 agr2 >Run a=2/999/Yes agr3 agr4 agr6 agr4 agr2 agr4 agr4 '
            + 'agcr4 >next:1 n=4/40/Yes agr2 agr2 agcr2 >first:1 f=2/999/Yes agr4 agr4 agcr4 >next:1 '
            + 'n2=4/40/Yes >ok stored2:999',
#endif
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_SaveRecord_UnmarkedSaveThenOn()
    // CLAIM: a changed row saved on the shown row, before or after MarkedOnly(true).
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'goto', 3);
        Log.SetScript('chg,save,on');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
#if BC28PLUS and not BC29PLUS
            // Version difference (corpus CI): 28.5 keeps the rows it held after the save; 27.5 and 29.0 load the marked rows again.
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 agr3 agr3 '
            + 'agcr3 >goto3:1 agr3 pom3:30>999 om3:30>999 act:3/999/1 agr4 >Run a=3/30/Yes agr4 agcr4 '
            + '>next:1 n=4/40/Yes agr1 agr2 agr2 agcr2 >first:1 f=2/20/Yes agr3 agr2 agr2 agcr2 >next:1 '
            + 'n2=2/20/Yes >ok stored3:999',
#else
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 agr3 agr3 agcr3 '
            + '>goto3:1 agr3 pom3:30>999 om3:30>999 act:3/999/1 agr4 >Run a=3/30/Yes agr4 agcr4 >next:1 '
            + 'n=4/40/Yes agr1 agr2 agr4 agr6 agr2 agr2 agcr2 >first:1 f=2/20/Yes agr4 agr4 agcr4 >next:1 '
            + 'n2=4/40/Yes >ok stored3:999',
#endif
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_SaveRecord_UnmarkedOnThenSave()
    // CLAIM: a changed row saved on the shown row, before or after MarkedOnly(true).
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'goto', 3);
        Log.SetScript('chg,on,save');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
#if BC28PLUS and not BC29PLUS
            // Version difference (corpus CI): 28.5 keeps the rows it held after the save; 27.5 and 29.0 load the marked rows again.
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 agr3 agr3 '
            + 'agcr3 >goto3:1 agr3 pom3:30>999 om3:30>999 act:3/999/1 agr4 >Run a=3/30/Yes agr4 agcr4 '
            + '>next:1 n=4/40/Yes agr1 agr2 agr2 agcr2 >first:1 f=2/20/Yes agr3 agr2 agr2 agcr2 >next:1 '
            + 'n2=2/20/Yes >ok stored3:999',
#else
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 agr3 agr3 agcr3 '
            + '>goto3:1 agr3 pom3:30>999 om3:30>999 act:3/999/1 agr4 >Run a=3/30/Yes agr4 agcr4 >next:1 '
            + 'n=4/40/Yes agr1 agr2 agr4 agr6 agr2 agr2 agcr2 >first:1 f=2/20/Yes agr4 agr4 agcr4 >next:1 '
            + 'n2=4/40/Yes >ok stored3:999',
#endif
            Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_SaveRecord_ViewStaySave()
    // CLAIM: a changed row saved on the shown row, before or after MarkedOnly(true).
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'next', 0);
        Log.SetScript('keep');
        DoFull(P, 'Run', 0);
        Log.SetScript('chg,save');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'act:2/20/1 agr2 agr2 agr4 agr6 agr2 agr2 agcr2 >Run agr2 pom2:20>999 om2:20>999 '
            + 'act:2/999/1 agr2 >Run a=2/999/Yes agr4 agr4 agcr4 >next:1 n=4/40/Yes agr2 agr2 agcr2 '
            + '>first:1 f=2/999/Yes agr4 agr4 agcr4 >next:1 n2=4/40/Yes >ok stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_UpdateTrue_StayOnSaveOff()
    // CLAIM: a save, then MarkedOnly(false) in the same action: the stored row, the rows shown and the triggers.
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'next', 0);
        Log.SetScript('chg,on,upd,off');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'pom2:20>999 om2:20>999 act:2/999/0 agr2 agr2 agr3 agr4 agr5 agr6 agr7 agr2 agr1 agr2 '
            + 'agr2 agcr2 >Run a=2/999/Yes agr3 agr3 agcr3 >next:1 n=3/30/No agr1 agr1 agcr1 >first:1 '
            + 'f=1/10/No agr2 agr2 agcr2 >next:1 n2=2/999/Yes >ok stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_UpdateTrue_MoveOnSaveOff()
    // CLAIM: a save, then MarkedOnly(false) in the same action: the stored row, the rows shown and the triggers.
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'next', 0);
        Log.SetScript('move,chg,on,upd,off');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'act:2/999/0 agr2 agr2 agr3 agr4 agr5 agr6 agr7 agr2 agr1 agr2 agr2 agcr2 >Run '
            + 'a=2/20/Yes agr3 agr3 agcr3 >next:1 n=3/30/No agr1 agr1 agcr1 >first:1 f=1/10/No agr2 '
            + 'agr2 agcr2 >next:1 n2=2/20/Yes >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_UpdateTrue_ViewStaySaveOff()
    // CLAIM: a save, then MarkedOnly(false) in the same action: the stored row, the rows shown and the triggers.
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'next', 0);
        Log.SetScript('keep');
        DoFull(P, 'Run', 0);
        Log.SetScript('chg,upd,off');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'act:2/20/1 agr2 agr2 agr4 agr6 agr2 agr2 agcr2 >Run agr2 pom2:20>999 om2:20>999 '
            + 'act:2/999/0 agr2 agr2 agr3 agr4 agr5 agr6 agr7 agr2 agr1 agr2 agr2 agcr2 >Run '
            + 'a=2/999/Yes agr3 agr3 agcr3 >next:1 n=3/30/No agr1 agr1 agcr1 >first:1 f=1/10/No agr2 '
            + 'agr2 agcr2 >next:1 n2=2/999/Yes >ok stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_UpdateTrue_ViewMoveSaveOff()
    // CLAIM: a save, then MarkedOnly(false) in the same action: the stored row, the rows shown and the triggers.
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'next', 0);
        Log.SetScript('keep');
        DoFull(P, 'Run', 0);
        Log.SetScript('move,chg,upd,off');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'act:2/20/1 agr2 agr2 agr4 agr6 agr2 agr2 agcr2 >Run agr2 act:2/999/0 agr2 agr2 agr3 '
            + 'agr4 agr5 agr6 agr7 agr2 agr1 agr2 agr2 agcr2 >Run a=2/20/Yes agr3 agr3 agcr3 >next:1 '
            + 'n=3/30/No agr1 agr1 agcr1 >first:1 f=1/10/No agr2 agr2 agcr2 >next:1 n2=2/20/Yes >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_UpdateTrue_StayOnSave_ThenOff()
    // CLAIM: a save, then MarkedOnly(false) in a second action: the stored row, the rows shown and the triggers.
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'next', 0);
        Log.SetScript('chg,on,upd');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        Log.SetScript('off');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'b');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'pom2:20>999 om2:20>999 act:2/999/1 agr2 agr2 agr4 agr6 agr2 agr2 agcr2 >Run '
            + 'a=2/999/Yes agr2 act:2/999/0 agr2 agr2 agr3 agr4 agr5 agr6 agr7 agr2 agr1 agr2 agr2 '
            + 'agcr2 >Run b=2/999/Yes agr3 agr3 agcr3 >next:1 n=3/30/No agr1 agr1 agcr1 >first:1 '
            + 'f=1/10/No agr2 agr2 agcr2 >next:1 n2=2/999/Yes >ok stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_UpdateTrue_MoveOnSave_ThenOff()
    // CLAIM: a save, then MarkedOnly(false) in a second action: the stored row, the rows shown and the triggers.
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'next', 0);
        Log.SetScript('move,chg,on,upd');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        Log.SetScript('off');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'b');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'act:2/999/1 agr2 agr2 agr4 agr6 agr2 agr2 agcr2 >Run a=2/20/Yes agr2 act:2/20/0 agr2 '
            + 'agr2 agr3 agr4 agr5 agr6 agr7 agr2 agr1 agr2 agr2 agcr2 >Run b=2/20/Yes agr3 agr3 '
            + 'agcr3 >next:1 n=3/30/No agr1 agr1 agcr1 >first:1 f=1/10/No agr2 agr2 agcr2 >next:1 '
            + 'n2=2/20/Yes >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_UpdateTrue_ViewMoveSave_ThenOff()
    // CLAIM: a save, then MarkedOnly(false) in a second action: the stored row, the rows shown and the triggers.
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'next', 0);
        Log.SetScript('keep');
        DoFull(P, 'Run', 0);
        Log.SetScript('move,chg,upd');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        Log.SetScript('off');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'b');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'act:2/20/1 agr2 agr2 agr4 agr6 agr2 agr2 agcr2 >Run agr2 act:2/999/1 agr2 agr2 agr4 '
            + 'agr6 agr2 agr2 agcr2 >Run a=2/20/Yes agr2 act:2/20/0 agr2 agr2 agr3 agr4 agr5 agr6 '
            + 'agr7 agr2 agr1 agr2 agr2 agcr2 >Run b=2/20/Yes agr3 agr3 agcr3 >next:1 n=3/30/No agr1 '
            + 'agr1 agcr1 >first:1 f=1/10/No agr2 agr2 agcr2 >next:1 n2=2/20/Yes >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_UpdateTrue_MoveOnSaveAssign()
    // CLAIM: a field assignment after a save in the same action: what the table and the page hold.
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'next', 0);
        Log.SetScript('move,chg,on,upd,chg2');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'act:2/555/1 agr2 agr2 agr4 agr6 agr2 agr2 agcr2 >Run a=2/20/Yes agr4 agr4 agcr4 >next:1 '
            + 'n=4/40/Yes agr2 agr2 agcr2 >first:1 f=2/20/Yes agr4 agr4 agcr4 >next:1 n2=4/40/Yes >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_UpdateTrue_StayOnSaveAssign()
    // CLAIM: a field assignment after a save in the same action: what the table and the page hold.
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'next', 0);
        Log.SetScript('chg,on,upd,chg2');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'pom2:20>999 om2:20>999 act:2/555/1 agr2 agr2 agr4 agr6 agr2 agr2 agcr2 >Run '
            + 'a=2/999/Yes agr4 agr4 agcr4 >next:1 n=4/40/Yes agr2 agr2 agcr2 >first:1 f=2/999/Yes agr4 '
            + 'agr4 agcr4 >next:1 n2=4/40/Yes >ok stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_UpdateTrue_StayOnUnchSaveAssign()
    // CLAIM: a field assignment after a save in the same action: what the table and the page hold.
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'next', 0);
        Log.SetScript('on,upd,chg2');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'act:2/555/1 agr2 agr2 agr4 agr6 agr2 agr2 agcr2 >Run a=2/20/Yes agr4 agr4 agcr4 >next:1 '
            + 'n=4/40/Yes agr2 agr2 agcr2 >first:1 f=2/20/Yes agr4 agr4 agcr4 >next:1 n2=4/40/Yes >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_UpdateTrue_ViewStaySaveAssign()
    // CLAIM: a field assignment after a save in the same action: what the table and the page hold.
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'next', 0);
        Log.SetScript('keep');
        DoFull(P, 'Run', 0);
        Log.SetScript('chg,upd,chg2');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'act:2/20/1 agr2 agr2 agr4 agr6 agr2 agr2 agcr2 >Run agr2 pom2:20>999 om2:20>999 '
            + 'act:2/555/1 agr2 agr2 agr4 agr6 agr2 agr2 agcr2 >Run a=2/999/Yes agr4 agr4 agcr4 '
            + '>next:1 n=4/40/Yes agr2 agr2 agcr2 >first:1 f=2/999/Yes agr4 agr4 agcr4 >next:1 '
            + 'n2=4/40/Yes >ok stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_UpdateTrue_NoViewSaveAssign()
    // CLAIM: a field assignment after a save in the same action: what the table and the page hold.
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'next', 0);
        Log.SetScript('chg,upd,chg2');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'pom2:20>999 om2:20>999 act:2/555/0 agr2 agr2 agr3 agr4 agr5 agr6 agr7 agr2 agr1 agr2 '
            + 'agr2 agcr2 >Run a=2/999/Yes agr3 agr3 agcr3 >next:1 n=3/30/No agr1 agr1 agcr1 >first:1 '
            + 'f=1/10/No agr2 agr2 agcr2 >next:1 n2=2/999/Yes >ok stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_UpdateTrue_StaySaveThenOn()
    // CLAIM: a changed row saved on the shown row, before or after MarkedOnly(true).
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'next', 0);
        Log.SetScript('chg,upd,on');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'pom2:20>999 om2:20>999 act:2/999/1 agr2 agr2 agr4 agr6 agr2 agr2 agcr2 >Run '
            + 'a=2/999/Yes agr4 agr4 agcr4 >next:1 n=4/40/Yes agr2 agr2 agcr2 >first:1 f=2/999/Yes agr4 '
            + 'agr4 agcr4 >next:1 n2=4/40/Yes >ok stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_UpdateTrue_StayOnThenSave()
    // CLAIM: a changed row saved on the shown row, before or after MarkedOnly(true).
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'next', 0);
        Log.SetScript('chg,on,upd');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'pom2:20>999 om2:20>999 act:2/999/1 agr2 agr2 agr4 agr6 agr2 agr2 agcr2 >Run '
            + 'a=2/999/Yes agr4 agr4 agcr4 >next:1 n=4/40/Yes agr2 agr2 agcr2 >first:1 f=2/999/Yes agr4 '
            + 'agr4 agcr4 >next:1 n2=4/40/Yes >ok stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_UpdateTrue_UnmarkedSaveThenOn()
    // CLAIM: a changed row saved on the shown row, before or after MarkedOnly(true).
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'goto', 3);
        Log.SetScript('chg,upd,on');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 agr3 agr3 '
            + 'agcr3 >goto3:1 agr3 pom3:30>999 om3:30>999 act:3/999/1 agr4 agr4 agr6 agr4 agr2 agr4 '
            + 'agr4 agcr4 >Run a=4/40/Yes agr6 agr6 agcr6 >next:1 n=6/60/Yes agr2 agr2 agcr2 >first:1 '
            + 'f=2/20/Yes agr4 agr4 agcr4 >next:1 n2=4/40/Yes >ok stored3:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_UpdateTrue_UnmarkedOnThenSave()
    // CLAIM: a changed row saved on the shown row, before or after MarkedOnly(true).
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'goto', 3);
        Log.SetScript('chg,on,upd');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 agr3 agr3 '
            + 'agcr3 >goto3:1 agr3 pom3:30>999 om3:30>999 act:3/999/1 agr4 agr4 agr6 agr4 agr2 agr4 '
            + 'agr4 agcr4 >Run a=4/40/Yes agr6 agr6 agcr6 >next:1 n=6/60/Yes agr2 agr2 agcr2 >first:1 '
            + 'f=2/20/Yes agr4 agr4 agcr4 >next:1 n2=4/40/Yes >ok stored3:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure Full_UpdateTrue_ViewStaySave()
    // CLAIM: a changed row saved on the shown row, before or after MarkedOnly(true).
    var
        P: TestPage "REC MarkedSave Full";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoFull(P, 'next', 0);
        Log.SetScript('keep');
        DoFull(P, 'Run', 0);
        Log.SetScript('chg,upd');
        DoFull(P, 'Run', 0);
        ReadFull(P, 'a');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n');
        DoFull(P, 'first', 0);
        ReadFull(P, 'f');
        DoFull(P, 'next', 0);
        ReadFull(P, 'n2');
        DoFull(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 agr1 agcr1 agr2 agr2 agcr2 >next:1 agr2 '
            + 'act:2/20/1 agr2 agr2 agr4 agr6 agr2 agr2 agcr2 >Run agr2 pom2:20>999 om2:20>999 '
            + 'act:2/999/1 agr2 agr2 agr4 agr6 agr2 agr2 agcr2 >Run a=2/999/Yes agr4 agr4 agcr4 '
            + '>next:1 n=4/40/Yes agr2 agr2 agcr2 >first:1 f=2/999/Yes agr4 agr4 agcr4 >next:1 '
            + 'n2=4/40/Yes >ok stored2:999', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    local procedure ReadRun(var P: TestPage "REC MarkedSave Run"; Tag: Text)
    begin
        if TryReadRun(P) then
            Log.Add(Tag + '=' + Seen)
        else
            Log.Add(Tag + '!' + CopyStr(GetLastErrorText(), 1, 60));
    end;

    [TryFunction]
    local procedure TryReadRun(var P: TestPage "REC MarkedSave Run")
    begin
        Seen := P.No.Value() + '/' + P.Val.Value() + '/' + P.Mark.Value();
    end;

    local procedure DoRun(var P: TestPage "REC MarkedSave Run"; Op: Text; Arg: Integer)
    var
        Label: Text;
    begin
        Label := StepLabel(Op, Arg);
        Res := '';
        if TryDoRun(P, Op, Arg) then
            Log.Add(Label + Res)
        else
            Log.Add(Label + '!' + CopyStr(GetLastErrorText(), 1, 90));
    end;

    [TryFunction]
    local procedure TryDoRun(var P: TestPage "REC MarkedSave Run"; Op: Text; Arg: Integer)
    begin
        case Op of
            'goto':
                Res := Format(P.GoToKey(Arg), 0, 2);
            'first':
                Res := Format(P.First(), 0, 2);
            'next':
                Res := Format(P.Next(), 0, 2);
            'ok':
                P.OK().Invoke();
            'Run':
                P.Run.Invoke();
            else
                Error('unknown step %1', Op);
        end;
    end;

    local procedure ReadFull(var P: TestPage "REC MarkedSave Full"; Tag: Text)
    begin
        if TryReadFull(P) then
            Log.Add(Tag + '=' + Seen)
        else
            Log.Add(Tag + '!' + CopyStr(GetLastErrorText(), 1, 60));
    end;

    [TryFunction]
    local procedure TryReadFull(var P: TestPage "REC MarkedSave Full")
    begin
        Seen := P.No.Value() + '/' + P.Val.Value() + '/' + P.Mark.Value();
    end;

    local procedure DoFull(var P: TestPage "REC MarkedSave Full"; Op: Text; Arg: Integer)
    var
        Label: Text;
    begin
        Label := StepLabel(Op, Arg);
        Res := '';
        if TryDoFull(P, Op, Arg) then
            Log.Add(Label + Res)
        else
            Log.Add(Label + '!' + CopyStr(GetLastErrorText(), 1, 90));
    end;

    [TryFunction]
    local procedure TryDoFull(var P: TestPage "REC MarkedSave Full"; Op: Text; Arg: Integer)
    begin
        case Op of
            'goto':
                Res := Format(P.GoToKey(Arg), 0, 2);
            'first':
                Res := Format(P.First(), 0, 2);
            'next':
                Res := Format(P.Next(), 0, 2);
            'ok':
                P.OK().Invoke();
            'Run':
                P.Run.Invoke();
            else
                Error('unknown step %1', Op);
        end;
    end;

    [Test]
    procedure VarSetValue_NoPart_Plain_OtherRow()
    // CLAIM: SetValue of a page variable field after GoToKey: the row read before OnValidate and what the parts read.
    var
        P: TestPage "REC MarkedSave VarNone";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoPVNone(P, 'next', 0);
        DoPVNone(P, 'goto', 6);
        DoPVNone(P, 'setPV', 0);
        ReadPVNone(P, 's');
        DoPVNone(P, 'Noop', 0);
        ReadPVNone(P, 'a');
        DoPVNone(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 >goto6:1 agr6 pgv6:60:x >setPV '
            + 's=6/60/Yes/x agr6 act:6/60/x agr6 agr6 agr7 agr6 agr5 agr4 agr3 agr2 agr1 >Noop '
            + 'a=6/60/Yes/x agr6 >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure VarSetValue_NoPart_Plain_SameRow()
    // CLAIM: SetValue of a page variable field after GoToKey: the row read before OnValidate and what the parts read.
    var
        P: TestPage "REC MarkedSave VarNone";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoPVNone(P, 'next', 0);
        DoPVNone(P, 'goto', 2);
        DoPVNone(P, 'setPV', 0);
        ReadPVNone(P, 's');
        DoPVNone(P, 'Noop', 0);
        ReadPVNone(P, 'a');
        DoPVNone(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 >goto2:1 agr2 pgv2:20:x >setPV '
            + 's=2/20/Yes/x agr2 act:2/20/x agr2 agr2 agr3 agr4 agr5 agr6 agr7 agr2 agr1 >Noop '
            + 'a=2/20/Yes/x agr2 >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure VarSetValue_NoPart_Marked_OtherRow()
    // CLAIM: SetValue of a page variable field after GoToKey: the row read before OnValidate and what the parts read.
    var
        P: TestPage "REC MarkedSave VarNone";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoPVNone(P, 'next', 0);
        DoPVNone(P, 'Show', 0);
        DoPVNone(P, 'goto', 6);
        DoPVNone(P, 'setPV', 0);
        ReadPVNone(P, 's');
        DoPVNone(P, 'Noop', 0);
        ReadPVNone(P, 'a');
        DoPVNone(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 act:2/1 agr2 agr2 agr4 '
            + 'agr6 agr2 >Show >goto6:1 agr6 pgv6:60:x >setPV s=6/60/Yes/x agr6 act:6/60/x agr6 agr6 '
            + 'agr4 agr2 >Noop a=6/60/Yes/x agr6 >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure VarSetValue_NoPart_Marked_SameRow()
    // CLAIM: SetValue of a page variable field after GoToKey: the row read before OnValidate and what the parts read.
    var
        P: TestPage "REC MarkedSave VarNone";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoPVNone(P, 'next', 0);
        DoPVNone(P, 'Show', 0);
        DoPVNone(P, 'goto', 2);
        DoPVNone(P, 'setPV', 0);
        ReadPVNone(P, 's');
        DoPVNone(P, 'Noop', 0);
        ReadPVNone(P, 'a');
        DoPVNone(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 >next:1 agr2 agr2 act:2/1 agr2 agr2 agr4 '
            + 'agr6 agr2 >Show >goto2:1 pgv2:20:x >setPV s=2/20/Yes/x agr2 act:2/20/x agr2 agr2 agr4 '
            + 'agr6 agr2 >Noop a=2/20/Yes/x >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure VarSetValue_ShownPart_Plain_OtherRow()
    // CLAIM: SetValue of a page variable field after GoToKey: the row read before OnValidate and what the parts read.
    var
        P: TestPage "REC MarkedSave VarShown";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoPVShown(P, 'next', 0);
        DoPVShown(P, 'goto', 6);
        DoPVShown(P, 'setPV', 0);
        ReadPVShown(P, 's');
        DoPVShown(P, 'Noop', 0);
        ReadPVShown(P, 'a');
        DoPVShown(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 part1 part2 part3 part4 part5 part6 part7 '
            + 'part1 part1 pcur1 >next:1 >goto6:1 agr6 pgv6:60:x >setPV s=6/60/Yes/x agr6 act:6/60/x '
            + 'agr6 agr6 agr7 agr6 agr5 agr4 agr3 agr2 agr1 part1 part2 part3 part4 part5 part6 part7 '
            + 'part1 part1 pcur1 >Noop a=6/60/Yes/x agr6 >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure VarSetValue_ShownPart_Plain_SameRow()
    // CLAIM: SetValue of a page variable field after GoToKey: the row read before OnValidate and what the parts read.
    var
        P: TestPage "REC MarkedSave VarShown";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoPVShown(P, 'next', 0);
        DoPVShown(P, 'goto', 2);
        DoPVShown(P, 'setPV', 0);
        ReadPVShown(P, 's');
        DoPVShown(P, 'Noop', 0);
        ReadPVShown(P, 'a');
        DoPVShown(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 part1 part2 part3 part4 part5 part6 part7 '
            + 'part1 part1 pcur1 >next:1 >goto2:1 agr2 pgv2:20:x >setPV s=2/20/Yes/x agr2 act:2/20/x '
            + 'agr2 agr2 agr3 agr4 agr5 agr6 agr7 agr2 agr1 part1 part2 part3 part4 part5 part6 part7 '
            + 'part1 part1 pcur1 >Noop a=2/20/Yes/x agr2 >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure VarSetValue_ShownPart_Marked_OtherRow()
    // CLAIM: SetValue of a page variable field after GoToKey: the row read before OnValidate and what the parts read.
    var
        P: TestPage "REC MarkedSave VarShown";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoPVShown(P, 'next', 0);
        DoPVShown(P, 'Show', 0);
        DoPVShown(P, 'goto', 6);
        DoPVShown(P, 'setPV', 0);
        ReadPVShown(P, 's');
        DoPVShown(P, 'Noop', 0);
        ReadPVShown(P, 'a');
        DoPVShown(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 part1 part2 part3 part4 part5 part6 part7 '
            + 'part1 part1 pcur1 >next:1 agr2 agr2 act:2/1 agr2 agr2 agr4 agr6 agr2 part1 part2 part3 '
            + 'part4 part5 part6 part7 part1 part1 pcur1 >Show >goto6:1 agr6 pgv6:60:x >setPV '
            + 's=6/60/Yes/x agr6 act:6/60/x agr6 agr6 agr4 agr2 part1 part2 part3 part4 part5 part6 '
            + 'part7 part1 part1 pcur1 >Noop a=6/60/Yes/x agr6 >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure VarSetValue_ShownPart_Marked_SameRow()
    // CLAIM: SetValue of a page variable field after GoToKey: the row read before OnValidate and what the parts read.
    var
        P: TestPage "REC MarkedSave VarShown";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoPVShown(P, 'next', 0);
        DoPVShown(P, 'Show', 0);
        DoPVShown(P, 'goto', 2);
        DoPVShown(P, 'setPV', 0);
        ReadPVShown(P, 's');
        DoPVShown(P, 'Noop', 0);
        ReadPVShown(P, 'a');
        DoPVShown(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 part1 part2 part3 part4 part5 part6 part7 '
            + 'part1 part1 pcur1 >next:1 agr2 agr2 act:2/1 agr2 agr2 agr4 agr6 agr2 part1 part2 part3 '
            + 'part4 part5 part6 part7 part1 part1 pcur1 >Show >goto2:1 pgv2:20:x >setPV s=2/20/Yes/x '
            + 'agr2 act:2/20/x agr2 agr2 agr4 agr6 agr2 part1 part2 part3 part4 part5 part6 part7 '
            + 'part1 part1 pcur1 >Noop a=2/20/Yes/x >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure VarSetValue_LinkedPart_Plain_OtherRow()
    // CLAIM: SetValue of a page variable field after GoToKey: the row read before OnValidate and what the parts read.
    var
        P: TestPage "REC MarkedSave VarLinked";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoPVLinked(P, 'next', 0);
        DoPVLinked(P, 'goto', 6);
        DoPVLinked(P, 'setPV', 0);
        ReadPVLinked(P, 's');
        DoPVLinked(P, 'Noop', 0);
        ReadPVLinked(P, 'a');
        DoPVLinked(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 part1 part1 pcur1 part2 part2 pcur2 '
            + '>next:1 part1 part1 pcur1 part2 part2 pcur2 part3 part3 pcur3 part4 part4 pcur4 part5 '
            + 'part5 pcur5 part6 part6 pcur6 >goto6:1 agr6 pgv6:60:x >setPV s=6/60/Yes/x agr6 '
            + 'act:6/60/x agr6 agr6 agr7 agr6 agr5 agr4 agr3 agr2 agr1 part6 part6 pcur6 >Noop '
            + 'a=6/60/Yes/x agr6 >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure VarSetValue_LinkedPart_Plain_SameRow()
    // CLAIM: SetValue of a page variable field after GoToKey: the row read before OnValidate and what the parts read.
    var
        P: TestPage "REC MarkedSave VarLinked";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoPVLinked(P, 'next', 0);
        DoPVLinked(P, 'goto', 2);
        DoPVLinked(P, 'setPV', 0);
        ReadPVLinked(P, 's');
        DoPVLinked(P, 'Noop', 0);
        ReadPVLinked(P, 'a');
        DoPVLinked(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 part1 part1 pcur1 part2 part2 pcur2 '
            + '>next:1 part1 part1 pcur1 part2 part2 pcur2 >goto2:1 agr2 pgv2:20:x >setPV s=2/20/Yes/x '
            + 'agr2 act:2/20/x agr2 agr2 agr3 agr4 agr5 agr6 agr7 agr2 agr1 part2 part2 pcur2 >Noop '
            + 'a=2/20/Yes/x agr2 >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure VarSetValue_LinkedPart_Marked_OtherRow()
    // CLAIM: SetValue of a page variable field after GoToKey: the row read before OnValidate and what the parts read.
    var
        P: TestPage "REC MarkedSave VarLinked";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoPVLinked(P, 'next', 0);
        DoPVLinked(P, 'Show', 0);
        DoPVLinked(P, 'goto', 6);
        DoPVLinked(P, 'setPV', 0);
        ReadPVLinked(P, 's');
        DoPVLinked(P, 'Noop', 0);
        ReadPVLinked(P, 'a');
        DoPVLinked(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 part1 part1 pcur1 part2 part2 pcur2 '
            + '>next:1 agr2 agr2 act:2/1 agr2 agr2 agr4 agr6 agr2 part2 part2 pcur2 >Show part4 part4 '
            + 'pcur4 part6 part6 pcur6 >goto6:1 agr6 pgv6:60:x >setPV s=6/60/Yes/x agr6 act:6/60/x '
            + 'agr6 agr6 agr4 agr2 part6 part6 pcur6 >Noop a=6/60/Yes/x agr6 >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    [Test]
    procedure VarSetValue_LinkedPart_Marked_SameRow()
    // CLAIM: SetValue of a page variable field after GoToKey: the row read before OnValidate and what the parts read.
    var
        P: TestPage "REC MarkedSave VarLinked";
    begin
        Initialize(7, '2,4,6');

        P.OpenEdit();
        DoPVLinked(P, 'next', 0);
        DoPVLinked(P, 'Show', 0);
        DoPVLinked(P, 'goto', 2);
        DoPVLinked(P, 'setPV', 0);
        ReadPVLinked(P, 's');
        DoPVLinked(P, 'Noop', 0);
        ReadPVLinked(P, 'a');
        DoPVLinked(P, 'ok', 0);
        AddStoredChanges();

        Assert.AreEqual(
            'open agr1 agr2 agr3 agr4 agr5 agr6 agr7 agr1 part1 part1 pcur1 part2 part2 pcur2 '
            + '>next:1 agr2 agr2 act:2/1 agr2 agr2 agr4 agr6 agr2 part2 part2 pcur2 >Show >goto2:1 '
            + 'pgv2:20:x >setPV s=2/20/Yes/x agr2 act:2/20/x agr2 agr2 agr4 agr6 agr2 part2 part2 '
            + 'pcur2 >Noop a=2/20/Yes/x >ok', Log.Get(), 'Trigger order, rows shown and stored values');
    end;

    local procedure ReadPVNone(var P: TestPage "REC MarkedSave VarNone"; Tag: Text)
    begin
        if TryReadPVNone(P) then
            Log.Add(Tag + '=' + Seen)
        else
            Log.Add(Tag + '!' + CopyStr(GetLastErrorText(), 1, 60));
    end;

    [TryFunction]
    local procedure TryReadPVNone(var P: TestPage "REC MarkedSave VarNone")
    begin
        Seen := P.No.Value() + '/' + P.Val.Value() + '/' + P.Mark.Value() + '/' + P.PV.Value();
    end;

    local procedure DoPVNone(var P: TestPage "REC MarkedSave VarNone"; Op: Text; Arg: Integer)
    var
        Label: Text;
    begin
        Label := StepLabel(Op, Arg);
        Res := '';
        if TryDoPVNone(P, Op, Arg) then
            Log.Add(Label + Res)
        else
            Log.Add(Label + '!' + CopyStr(GetLastErrorText(), 1, 90));
    end;

    [TryFunction]
    local procedure TryDoPVNone(var P: TestPage "REC MarkedSave VarNone"; Op: Text; Arg: Integer)
    begin
        case Op of
            'goto':
                Res := Format(P.GoToKey(Arg), 0, 2);
            'first':
                Res := Format(P.First(), 0, 2);
            'next':
                Res := Format(P.Next(), 0, 2);
            'ok':
                P.OK().Invoke();
            'Show':
                P.Show.Invoke();
            'Noop':
                P.Noop.Invoke();
            'setPV':
                P.PV.SetValue('x');
            else
                Error('unknown step %1', Op);
        end;
    end;

    local procedure ReadPVShown(var P: TestPage "REC MarkedSave VarShown"; Tag: Text)
    begin
        if TryReadPVShown(P) then
            Log.Add(Tag + '=' + Seen)
        else
            Log.Add(Tag + '!' + CopyStr(GetLastErrorText(), 1, 60));
    end;

    [TryFunction]
    local procedure TryReadPVShown(var P: TestPage "REC MarkedSave VarShown")
    begin
        Seen := P.No.Value() + '/' + P.Val.Value() + '/' + P.Mark.Value() + '/' + P.PV.Value();
    end;

    local procedure DoPVShown(var P: TestPage "REC MarkedSave VarShown"; Op: Text; Arg: Integer)
    var
        Label: Text;
    begin
        Label := StepLabel(Op, Arg);
        Res := '';
        if TryDoPVShown(P, Op, Arg) then
            Log.Add(Label + Res)
        else
            Log.Add(Label + '!' + CopyStr(GetLastErrorText(), 1, 90));
    end;

    [TryFunction]
    local procedure TryDoPVShown(var P: TestPage "REC MarkedSave VarShown"; Op: Text; Arg: Integer)
    begin
        case Op of
            'goto':
                Res := Format(P.GoToKey(Arg), 0, 2);
            'first':
                Res := Format(P.First(), 0, 2);
            'next':
                Res := Format(P.Next(), 0, 2);
            'ok':
                P.OK().Invoke();
            'Show':
                P.Show.Invoke();
            'Noop':
                P.Noop.Invoke();
            'setPV':
                P.PV.SetValue('x');
            else
                Error('unknown step %1', Op);
        end;
    end;

    local procedure ReadPVLinked(var P: TestPage "REC MarkedSave VarLinked"; Tag: Text)
    begin
        if TryReadPVLinked(P) then
            Log.Add(Tag + '=' + Seen)
        else
            Log.Add(Tag + '!' + CopyStr(GetLastErrorText(), 1, 60));
    end;

    [TryFunction]
    local procedure TryReadPVLinked(var P: TestPage "REC MarkedSave VarLinked")
    begin
        Seen := P.No.Value() + '/' + P.Val.Value() + '/' + P.Mark.Value() + '/' + P.PV.Value();
    end;

    local procedure DoPVLinked(var P: TestPage "REC MarkedSave VarLinked"; Op: Text; Arg: Integer)
    var
        Label: Text;
    begin
        Label := StepLabel(Op, Arg);
        Res := '';
        if TryDoPVLinked(P, Op, Arg) then
            Log.Add(Label + Res)
        else
            Log.Add(Label + '!' + CopyStr(GetLastErrorText(), 1, 90));
    end;

    [TryFunction]
    local procedure TryDoPVLinked(var P: TestPage "REC MarkedSave VarLinked"; Op: Text; Arg: Integer)
    begin
        case Op of
            'goto':
                Res := Format(P.GoToKey(Arg), 0, 2);
            'first':
                Res := Format(P.First(), 0, 2);
            'next':
                Res := Format(P.Next(), 0, 2);
            'ok':
                P.OK().Invoke();
            'Show':
                P.Show.Invoke();
            'Noop':
                P.Noop.Invoke();
            'setPV':
                P.PV.SetValue('x');
            else
                Error('unknown step %1', Op);
        end;
    end;
}
