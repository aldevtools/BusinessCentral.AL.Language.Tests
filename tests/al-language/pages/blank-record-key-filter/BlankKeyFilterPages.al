// local object: the pages of the blank-record key filter probe, and the subscriber of "BKF Err"
page 93870"BKF QC"
{
    PageType = List;
    SourceTable = "BKF Line";
    InsertAllowed = false;
    DeleteAllowed = false;
    layout { area(Content) { repeater(R) { field(Flag; Rec.Flag) { ApplicationArea = All; } } } }
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKF Log";
    begin
        Log.Note('qc', Rec);
        Log.Add('x=' + xRec."Doc No.");
        exit(true);
    end;
}

page 93871"BKF CL"
{
    PageType = List;
    SourceTable = "BKF Line";
    InsertAllowed = false;
    DeleteAllowed = false;
    layout { area(Content) { repeater(R) { field(Flag; Rec.Flag) { ApplicationArea = All; } } } }
    trigger OnClosePage()
    var
        Log: Codeunit "BKF Log";
    begin
        Log.Note('close', Rec);
    end;
}

page 93872"BKF OP"
{
    PageType = List;
    SourceTable = "BKF Line";
    InsertAllowed = false;
    DeleteAllowed = false;
    layout { area(Content) { repeater(R) { field(Flag; Rec.Flag) { ApplicationArea = All; } } } }
    actions
    {
        area(Processing)
        {
            action(Show)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Log: Codeunit "BKF Log";
                begin
                    Log.Note('act', Rec);
                end;
            }
        }
    }
    trigger OnOpenPage()
    var
        Log: Codeunit "BKF Log";
    begin
        Log.Note('open', Rec);
    end;
}

page 93883"BKF ACR"
{
    PageType = List;
    SourceTable = "BKF Line";
    InsertAllowed = false;
    DeleteAllowed = false;
    layout { area(Content) { repeater(R) { field(Flag; Rec.Flag) { ApplicationArea = All; } } } }
    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BKF Log";
    begin
        Log.Note('acr', Rec);
    end;
}

page 93884"BKF None"
{
    PageType = List;
    SourceTable = "BKF Line";
    InsertAllowed = false;
    DeleteAllowed = false;
    layout { area(Content) { repeater(R) { field(Flag; Rec.Flag) { ApplicationArea = All; } } } }
}

page 93885"BKF NR"
{
    PageType = List;
    SourceTable = "BKF Line";
    InsertAllowed = false;
    layout { area(Content) { repeater(R) { field(Flag; Rec.Flag) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKF Log";
    begin
        Log.Note('new', Rec);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKF Log";
    begin
        Log.Note('qc', Rec);
        exit(true);
    end;
}

page 93886"BKF Plus"
{
    PageType = ListPlus;
    SourceTable = "BKF Line";
    InsertAllowed = false;
    layout { area(Content) { repeater(R) { field(Flag; Rec.Flag) { ApplicationArea = All; } } } }
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKF Log";
    begin
        Log.Note('qc', Rec);
        exit(true);
    end;
}

page 93887"BKF Ro"
{
    PageType = List;
    SourceTable = "BKF Line";
    Editable = false;
    layout { area(Content) { repeater(R) { field(Flag; Rec.Flag) { ApplicationArea = All; } } } }
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKF Log";
    begin
        Log.Note('qc', Rec);
        exit(true);
    end;
}

page 93888"BKF Stv"
{
    PageType = List;
    SourceTable = "BKF Line";
    InsertAllowed = false;
    SourceTableView = where("Doc No." = const('D'), "Line No." = filter(7));
    layout { area(Content) { repeater(R) { field(Flag; Rec.Flag) { ApplicationArea = All; } } } }
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKF Log";
    begin
        Log.Note('qc', Rec);
        exit(true);
    end;
}

page 93889"BKF Oo"
{
    PageType = List;
    SourceTable = "BKF Line";
    InsertAllowed = false;
    layout { area(Content) { repeater(R) { field(Flag; Rec.Flag) { ApplicationArea = All; } } } }
    trigger OnOpenPage()
    begin
        Rec.SetRange("Doc No.", 'D');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKF Log";
    begin
        Log.Note('qc', Rec);
        exit(true);
    end;
}

page 93890"BKF Oo Group"
{
    PageType = List;
    SourceTable = "BKF Line";
    InsertAllowed = false;
    layout { area(Content) { repeater(R) { field(Flag; Rec.Flag) { ApplicationArea = All; } } } }
    trigger OnOpenPage()
    begin
        Rec.FilterGroup(2);
        Rec.SetFilter("Doc No.", 'D');
        Rec.FilterGroup(0);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKF Log";
    begin
        Log.Note('qc', Rec);
        exit(true);
    end;
}

page 93891"BKF Pop"
{
    PageType = List;
    SourceTable = "BKF Line";
    InsertAllowed = false;
    PopulateAllFields = true;
    layout { area(Content) { repeater(R) { field(Flag; Rec.Flag) { ApplicationArea = All; } } } }
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKF Log";
    begin
        Log.Note('qc', Rec);
        exit(true);
    end;
}

page 93892"BKF Temp"
{
    PageType = List;
    SourceTable = "BKF Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    layout { area(Content) { repeater(R) { field(Flag; Rec.Flag) { ApplicationArea = All; } } } }
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKF Log";
    begin
        Log.Note('qc', Rec);
        exit(true);
    end;
}

page 93893"BKF Ctl"
{
    PageType = List;
    SourceTable = "BKF Line";
    InsertAllowed = false;
    layout { area(Content) { repeater(R) { field(Doc; Rec."Doc No.") { ApplicationArea = All; } } } }
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKF Log";
    begin
        Log.Note('qc', Rec);
        exit(true);
    end;
}

page 93894"BKF One List"
{
    PageType = List;
    SourceTable = "BKF One";
    InsertAllowed = false;
    layout { area(Content) { repeater(R) { field(Other; Rec.Other) { ApplicationArea = All; } } } }
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKF Log";
    begin
        Log.Add('qc=' + Rec."Doc No." + '/' + Rec.Other);
        exit(true);
    end;
}

page 93895"BKF Val List"
{
    PageType = List;
    SourceTable = "BKF Val";
    InsertAllowed = false;
    layout { area(Content) { repeater(R) { field(Rel; Rec.Rel) { ApplicationArea = All; } } } }
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKF Log";
    begin
        Log.Add(StrSubstNo('qc=%1/%2/%3', Rec."Doc No.", Rec."Line No.", Rec.Rel));
        exit(true);
    end;
}

page 93896"BKF Rel List"
{
    PageType = List;
    SourceTable = "BKF Rel";
    InsertAllowed = false;
    layout { area(Content) { repeater(R) { field(LineNo; Rec."Line No.") { ApplicationArea = All; } } } }
    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKF Log";
    begin
        Log.Add(StrSubstNo('qc=%1/%2', Rec."Doc No.", Rec."Line No."));
        exit(true);
    end;
}

// The errors of the landing; the log's mode picks the one that is raised.
page 93897"BKF Err"
{
    PageType = List;
    SourceTable = "BKF Line";
    InsertAllowed = false;
    DeleteAllowed = false;
    layout { area(Content) { repeater(R) { field(Flag; Rec.Flag) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKF Log";
        Missing: Record "BKF Line";
    begin
        Log.Add('new=' + Rec."Doc No.");
        if Log.Is(1) then
            Error('BOOM new');
        if Log.Is(2) then
            Missing.Get('NOPE', 0);
        if Log.Is(3) then
            Rec.TestField(Other);
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BKF Log";
        Missing: Record "BKF Line";
        Zero: Integer;
    begin
        Log.Add('acr=' + Rec."Doc No.");
        if Log.Is(4) then
            Error('BOOM acr');
        if Log.Is(5) then
            Missing.Get('NOPE', 0);
        if Log.Is(6) then
            Rec.TestField(Other);
        if Log.Is(7) then
            Rec.FieldError(Other);
        if Log.Is(8) then
            Zero := 1 div Zero;
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKF Log";
    begin
        Log.Add('qc=' + Rec."Doc No.");
        exit(true);
    end;
}

page 93898"BKF Err Val"
{
    PageType = List;
    SourceTable = "BKF Err Val";
    InsertAllowed = false;
    DeleteAllowed = false;
    layout { area(Content) { repeater(R) { field(Flag; Rec.Flag) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKF Log";
    begin
        Log.Add('new=' + Rec."Doc No.");
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BKF Log";
    begin
        Log.Add('acr=' + Rec."Doc No.");
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKF Log";
    begin
        Log.Add('qc=' + Rec."Doc No.");
        exit(true);
    end;
}

page 93899"BKF Two"
{
    PageType = List;
    SourceTable = "BKF Two";
    InsertAllowed = false;
    DeleteAllowed = false;
    layout { area(Content) { repeater(R) { field(Flag; Rec.Flag) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "BKF Log";
    begin
        Log.Add('new=' + Rec.K1 + '/' + Format(Rec.K2));
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "BKF Log";
    begin
        Log.Add('acr=' + Rec.K1 + '/' + Format(Rec.K2));
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        Log: Codeunit "BKF Log";
    begin
        Log.Add('qc=' + Rec.K1 + '/' + Format(Rec.K2));
        exit(true);
    end;
}

codeunit 93878"BKF Sub"
{
    [EventSubscriber(ObjectType::Page, Page::"BKF Err", 'OnNewRecordEvent', '', false, false)]
    local procedure OnNew(var Rec: Record "BKF Line")
    var
        Log: Codeunit "BKF Log";
    begin
        if Log.Is(9) then
            Error('BOOM newsub');
    end;

    [EventSubscriber(ObjectType::Page, Page::"BKF Err", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure OnAfterCurr(var Rec: Record "BKF Line")
    var
        Log: Codeunit "BKF Log";
    begin
        if Log.Is(10) then
            Error('BOOM acrsub');
    end;
}
