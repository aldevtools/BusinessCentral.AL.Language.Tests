// Objects for the Activate, SetTableView and SetSelectionFilter cells of "OPM Own Method Tests" that depend on whether
// the page is shown, how it was opened and where the error is read. "OPM Log" holds the trail; its cell number tells
// the OnOpenPage triggers what to call.

table 60020 "OPM Act Other"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; PK; Integer) { }
    }

    keys
    {
        key(PK; PK) { Clustered = true; }
    }
}

page 60001 "OPM Act Beside"
{
    PageType = Card;
    SourceTable = "OPM Row";

    actions
    {
        area(Processing)
        {
            action(ActivateFalse) { ApplicationArea = All; trigger OnAction() begin CurrPage.Activate(false); Log.Add('after;'); end; }
            action(ActivateVariable)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Refresh: Boolean;
                begin
                    CurrPage.Activate(Refresh);
                    Log.Add('after;');
                end;
            }
        }
    }

    var
        Log: Codeunit "OPM Log";

    local procedure Activate()
    begin
        Log.Add('own0;');
    end;

    local procedure Activate(Refresh: Boolean)
    begin
        Log.Add('own1' + Format(Refresh) + ';');
    end;
}

page 60002 "OPM Act OnOpen"
{
    PageType = Card;
    SourceTable = "OPM Row";

    trigger OnOpenPage()
    begin
        if Log.GetCell() = 1 then begin
            CurrPage.Activate();
            Log.Add('open;');
        end;
        if Log.GetCell() = 2 then begin
            CurrPage.Activate(true);
            Log.Add('open;');
        end;
    end;

    var
        Log: Codeunit "OPM Log";
}

page 60004 "OPM Act OnOpenList"
{
    PageType = List;
    SourceTable = "OPM Row";

    layout
    {
        area(Content)
        {
            repeater(Lines) { field(PK; Rec.PK) { ApplicationArea = All; } }
        }
    }

    trigger OnOpenPage()
    begin
        if Log.GetCell() = 1 then begin
            CurrPage.Activate();
            Log.Add('open;');
        end;
        if Log.GetCell() = 2 then begin
            CurrPage.Activate(true);
            Log.Add('open;');
        end;
    end;

    var
        Log: Codeunit "OPM Log";
}

page 60005 "OPM Act Part"
{
    PageType = ListPart;
    SourceTable = "OPM Row";

    layout
    {
        area(Content)
        {
            repeater(Lines) { field(PK; Rec.PK) { ApplicationArea = All; } }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ActivateTrue) { ApplicationArea = All; trigger OnAction() begin CurrPage.Activate(true); Log.Add('after;'); end; }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('agr;');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('agcr;');
    end;

    var
        Log: Codeunit "OPM Log";
}

page 60006 "OPM Act HostT"
{
    PageType = Card;
    SourceTable = "OPM Row";

    layout
    {
        area(Content)
        {
            part(Lines; "OPM Act Part") { ApplicationArea = All; }
        }
    }
}

page 60007 "OPM Act PartPlain"
{
    PageType = ListPart;
    SourceTable = "OPM Row";

    layout
    {
        area(Content)
        {
            repeater(Lines) { field(PK; Rec.PK) { ApplicationArea = All; } }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ActivateTrue) { ApplicationArea = All; trigger OnAction() begin CurrPage.Activate(true); Log.Add('after;'); end; }
            action(ActivateFalse) { ApplicationArea = All; trigger OnAction() begin CurrPage.Activate(false); Log.Add('after;'); end; }
        }
    }

    var
        Log: Codeunit "OPM Log";
}

page 60008 "OPM Act HostPlain"
{
    PageType = Card;
    SourceTable = "OPM Row";

    layout
    {
        area(Content)
        {
            part(Lines; "OPM Act PartPlain") { ApplicationArea = All; }
        }
    }
}

page 60009 "OPM Act Views"
{
    PageType = Card;
    SourceTable = "OPM Row";

    trigger OnOpenPage()
    var
        Other: Record "OPM Act Other";
    begin
        if Log.GetCell() = 1 then
            CurrPage.SetTableView(Other);
    end;

    var
        Log: Codeunit "OPM Log";
}

page 60010 "OPM Act Mismatch"
{
    PageType = Card;
    SourceTable = "OPM Row";

    actions
    {
        area(Processing)
        {
            action(SetTableOut)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    SetTableOfOtherTable();
                end;
            }
            action(ViewCaught)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Other: Record "OPM Act Other";
                begin
                    asserterror CurrPage.SetTableView(Other);
                    Seen();
                end;
            }
            action(SetTableCaught)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    asserterror SetTableOfOtherTable();
                    Seen();
                end;
            }
        }
    }

    var
        Log: Codeunit "OPM Log";

    local procedure SetTableOfOtherTable()
    var
        Other: Record "OPM Act Other";
        Source: RecordRef;
    begin
        Source.Open(Database::"OPM Row");
        Source.SetTable(Other);
    end;

    local procedure Seen()
    begin
        Log.Add(GetLastErrorText() + '|' + GetLastErrorCode() + ';');
    end;
}

page 60011 "OPM Act Sel"
{
    PageType = List;
    SourceTable = "OPM Row";

    layout
    {
        area(Content)
        {
            repeater(Lines) { field(PK; Rec.PK) { ApplicationArea = All; } }
        }
    }
}

page 60012 "OPM Act LocalSel"
{
    PageType = List;
    SourceTable = "OPM Row";

    var
        Log: Codeunit "OPM Log";

    local procedure SetSelectionFilter(var Row: Record "OPM Row")
    begin
        Log.Add('own;');
    end;
}

page 60015 "OPM Act PublicSel"
{
    PageType = List;
    SourceTable = "OPM Row";

    var
        Log: Codeunit "OPM Log";

    procedure SetSelectionFilter(var Row: Record "OPM Row")
    begin
        Log.Add('own;');
    end;
}

page 60019 "OPM Act NoSel"
{
    PageType = List;
    SourceTable = "OPM Row";
}

page 60021 "OPM Act ExtOwn"
{
    PageType = Card;
    SourceTable = "OPM Row";
}

pageextension 60003 "OPM Act ExtOwn Ext" extends "OPM Act ExtOwn"
{
    actions
    {
        addlast(Processing)
        {
            action(ActivateNoParentheses) { ApplicationArea = All; trigger OnAction() begin CurrPage.Activate; Log.Add('after;'); end; }
            action(ViewOther)
            {
                ApplicationArea = All;
                trigger OnAction()
                var
                    Other: Record "OPM Act Other";
                begin
                    CurrPage.SetTableView(Other);
                end;
            }
        }
    }

    var
        Log: Codeunit "OPM Log";

    local procedure Activate()
    begin
        Log.Add('ext0;');
    end;
}

page 60022 "OPM Act ExtBoth"
{
    PageType = Card;
    SourceTable = "OPM Row";
}

pageextension 60004 "OPM Act ExtBoth Ext" extends "OPM Act ExtBoth"
{
    actions
    {
        addlast(Processing)
        {
            action(ActivateTrue) { ApplicationArea = All; trigger OnAction() begin CurrPage.Activate(true); Log.Add('after;'); end; }
        }
    }

    var
        Log: Codeunit "OPM Log";

    local procedure Activate()
    begin
        Log.Add('ext0;');
    end;

    local procedure Activate(Refresh: Boolean)
    begin
        Log.Add('ext1' + Format(Refresh) + ';');
    end;
}
