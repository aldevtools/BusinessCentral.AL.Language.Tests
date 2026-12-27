// Pages of the ListHeaderFilterListMoves*Tests.al files. Tables and the log are in ListHeaderFilterListMovesFixtures.al.
// Every page: the header field BatchCtl filters the rows on filter group 2; each action writes a key into Rec and saves it.
// The page name says which row triggers it has: T0 = none, R = OnAfterGetRecord, C = OnAfterGetCurrRecord, RC = both,
// N = OnNewRecord (it sets Batch, so the actions of those pages do not). The A-actions of the P pages write a key that
// sorts before the rows (ABef), between two of them (ABet, AM30, AMid) or after them (AAft). The actions of the Q and T
// pages also set SetRange(Rank) after the save. Q pages are over "NLM Row", T pages over "NLM Trg Row".

page 53070 "NLM PRC"
{
    PageType = List;
    SourceTable = "NLM Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.Update(false); Log.Add('v'); end; }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ABef) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'A1'; Rec.Batch := 1; Rec.Note := 'x'; CurrPage.SaveRecord(); Log.Row('a', Rec."No.", Rec.Note); end; }
            action(ABet) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'K001A'; Rec.Batch := 1; Rec.Note := 'x'; CurrPage.SaveRecord(); Log.Row('a', Rec."No.", Rec.Note); end; }
            action(AM30) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'K015A'; Rec.Batch := 1; Rec.Note := 'x'; CurrPage.SaveRecord(); Log.Row('a', Rec."No.", Rec.Note); end; }
            action(AMid) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'K023A'; Rec.Batch := 1; Rec.Note := 'x'; CurrPage.SaveRecord(); Log.Row('a', Rec."No.", Rec.Note); end; }
            action(AAft) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'Z9'; Rec.Batch := 1; Rec.Note := 'x'; CurrPage.SaveRecord(); Log.Row('a', Rec."No.", Rec.Note); end; }
        }
    }

    trigger OnOpenPage() begin Log.Add('O'); FilterRows(); end;
    trigger OnAfterGetRecord() begin Log.Row('R', Rec."No.", Rec.Note); end;
    trigger OnAfterGetCurrRecord() begin Log.Row('C', Rec."No.", Rec.Note); end;

    var
        Log: Codeunit "NLM Log";
        BatchFilter: Integer;

    local procedure FilterRows() begin Rec.FilterGroup(2); Rec.SetRange(Batch, BatchFilter); Rec.FilterGroup(0); end;
}

page 53071 "NLM PNRC"
{
    PageType = List;
    SourceTable = "NLM Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.Update(false); Log.Add('v'); end; }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ABef) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'A1'; Rec.Note := 'x'; CurrPage.SaveRecord(); Log.Row('a', Rec."No.", Rec.Note); end; }
            action(ABet) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'K001A'; Rec.Note := 'x'; CurrPage.SaveRecord(); Log.Row('a', Rec."No.", Rec.Note); end; }
            action(AM30) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'K015A'; Rec.Note := 'x'; CurrPage.SaveRecord(); Log.Row('a', Rec."No.", Rec.Note); end; }
            action(AMid) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'K023A'; Rec.Note := 'x'; CurrPage.SaveRecord(); Log.Row('a', Rec."No.", Rec.Note); end; }
            action(AAft) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'Z9'; Rec.Note := 'x'; CurrPage.SaveRecord(); Log.Row('a', Rec."No.", Rec.Note); end; }
        }
    }

    trigger OnOpenPage() begin Log.Add('O'); FilterRows(); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Rec.Batch := BatchFilter; Rec.Note := 'new'; Rec.Kind := 4; Log.Add('W' + Format(BelowxRec, 0, 2) + '_' + Format(xRec."No.")); end;
    trigger OnAfterGetRecord() begin Log.Row('R', Rec."No.", Rec.Note); end;
    trigger OnAfterGetCurrRecord() begin Log.Row('C', Rec."No.", Rec.Note); end;

    var
        Log: Codeunit "NLM Log";
        BatchFilter: Integer;

    local procedure FilterRows() begin Rec.FilterGroup(2); Rec.SetRange(Batch, BatchFilter); Rec.FilterGroup(0); end;
}

page 53072 "NLM PT0"
{
    PageType = List;
    SourceTable = "NLM Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.Update(false); Log.Add('v'); end; }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ABef) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'A1'; Rec.Batch := 1; Rec.Note := 'x'; CurrPage.SaveRecord(); Log.Row('a', Rec."No.", Rec.Note); end; }
            action(ABet) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'K001A'; Rec.Batch := 1; Rec.Note := 'x'; CurrPage.SaveRecord(); Log.Row('a', Rec."No.", Rec.Note); end; }
            action(AAft) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'Z9'; Rec.Batch := 1; Rec.Note := 'x'; CurrPage.SaveRecord(); Log.Row('a', Rec."No.", Rec.Note); end; }
        }
    }

    trigger OnOpenPage() begin Log.Add('O'); FilterRows(); end;

    var
        Log: Codeunit "NLM Log";
        BatchFilter: Integer;

    local procedure FilterRows() begin Rec.FilterGroup(2); Rec.SetRange(Batch, BatchFilter); Rec.FilterGroup(0); end;
}

page 53073 "NLM PR"
{
    PageType = List;
    SourceTable = "NLM Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.Update(false); Log.Add('v'); end; }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ABef) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'A1'; Rec.Batch := 1; Rec.Note := 'x'; CurrPage.SaveRecord(); Log.Row('a', Rec."No.", Rec.Note); end; }
            action(ABet) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'K001A'; Rec.Batch := 1; Rec.Note := 'x'; CurrPage.SaveRecord(); Log.Row('a', Rec."No.", Rec.Note); end; }
            action(AAft) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'Z9'; Rec.Batch := 1; Rec.Note := 'x'; CurrPage.SaveRecord(); Log.Row('a', Rec."No.", Rec.Note); end; }
        }
    }

    trigger OnOpenPage() begin Log.Add('O'); FilterRows(); end;
    trigger OnAfterGetRecord() begin Log.Row('R', Rec."No.", Rec.Note); end;

    var
        Log: Codeunit "NLM Log";
        BatchFilter: Integer;

    local procedure FilterRows() begin Rec.FilterGroup(2); Rec.SetRange(Batch, BatchFilter); Rec.FilterGroup(0); end;
}

page 53074 "NLM PC"
{
    PageType = List;
    SourceTable = "NLM Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.Update(false); Log.Add('v'); end; }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ABef) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'A1'; Rec.Batch := 1; Rec.Note := 'x'; CurrPage.SaveRecord(); Log.Row('a', Rec."No.", Rec.Note); end; }
            action(ABet) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'K001A'; Rec.Batch := 1; Rec.Note := 'x'; CurrPage.SaveRecord(); Log.Row('a', Rec."No.", Rec.Note); end; }
            action(AAft) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'Z9'; Rec.Batch := 1; Rec.Note := 'x'; CurrPage.SaveRecord(); Log.Row('a', Rec."No.", Rec.Note); end; }
        }
    }

    trigger OnOpenPage() begin Log.Add('O'); FilterRows(); end;
    trigger OnAfterGetCurrRecord() begin Log.Row('C', Rec."No.", Rec.Note); end;

    var
        Log: Codeunit "NLM Log";
        BatchFilter: Integer;

    local procedure FilterRows() begin Rec.FilterGroup(2); Rec.SetRange(Batch, BatchFilter); Rec.FilterGroup(0); end;
}

page 53075 "NLM PN"
{
    PageType = List;
    SourceTable = "NLM Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.Update(false); Log.Add('v'); end; }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ABef) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'A1'; Rec.Note := 'x'; CurrPage.SaveRecord(); Log.Row('a', Rec."No.", Rec.Note); end; }
            action(ABet) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'K001A'; Rec.Note := 'x'; CurrPage.SaveRecord(); Log.Row('a', Rec."No.", Rec.Note); end; }
            action(AAft) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'Z9'; Rec.Note := 'x'; CurrPage.SaveRecord(); Log.Row('a', Rec."No.", Rec.Note); end; }
        }
    }

    trigger OnOpenPage() begin Log.Add('O'); FilterRows(); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Rec.Batch := BatchFilter; Rec.Note := 'new'; Rec.Kind := 4; Log.Add('W' + Format(BelowxRec, 0, 2) + '_' + Format(xRec."No.")); end;

    var
        Log: Codeunit "NLM Log";
        BatchFilter: Integer;

    local procedure FilterRows() begin Rec.FilterGroup(2); Rec.SetRange(Batch, BatchFilter); Rec.FilterGroup(0); end;
}

page 53076 "NLM PNR"
{
    PageType = List;
    SourceTable = "NLM Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.Update(false); Log.Add('v'); end; }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ABef) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'A1'; Rec.Note := 'x'; CurrPage.SaveRecord(); Log.Row('a', Rec."No.", Rec.Note); end; }
            action(ABet) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'K001A'; Rec.Note := 'x'; CurrPage.SaveRecord(); Log.Row('a', Rec."No.", Rec.Note); end; }
            action(AAft) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'Z9'; Rec.Note := 'x'; CurrPage.SaveRecord(); Log.Row('a', Rec."No.", Rec.Note); end; }
        }
    }

    trigger OnOpenPage() begin Log.Add('O'); FilterRows(); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Rec.Batch := BatchFilter; Rec.Note := 'new'; Rec.Kind := 4; Log.Add('W' + Format(BelowxRec, 0, 2) + '_' + Format(xRec."No.")); end;
    trigger OnAfterGetRecord() begin Log.Row('R', Rec."No.", Rec.Note); end;

    var
        Log: Codeunit "NLM Log";
        BatchFilter: Integer;

    local procedure FilterRows() begin Rec.FilterGroup(2); Rec.SetRange(Batch, BatchFilter); Rec.FilterGroup(0); end;
}

page 53077 "NLM QRC"
{
    PageType = List;
    SourceTable = "NLM Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.Update(false); Log.Add('v'); end; }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(AR2) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'K001A'; Rec.Note := 'x'; CurrPage.SaveRecord(); Rec.SetRange(Rank, 2); Log.Row('a', Rec."No.", Rec.Note); end; }
            action(AR12) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'K001A'; Rec.Note := 'x'; CurrPage.SaveRecord(); Rec.SetRange(Rank, 1, 2); Log.Row('a', Rec."No.", Rec.Note); end; }
            action(AR23) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'K001A'; Rec.Note := 'x'; CurrPage.SaveRecord(); Rec.SetRange(Rank, 2, 3); Log.Row('a', Rec."No.", Rec.Note); end; }
            action(AR0) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'K001A'; Rec.Note := 'x'; CurrPage.SaveRecord(); Rec.SetRange(Rank, 0); Log.Row('a', Rec."No.", Rec.Note); end; }
            action(AR02) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'K001A'; Rec.Note := 'x'; CurrPage.SaveRecord(); Rec.SetRange(Rank, 0, 2); Log.Row('a', Rec."No.", Rec.Note); end; }
            action(AR9) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'K001A'; Rec.Note := 'x'; CurrPage.SaveRecord(); Rec.SetRange(Rank, 2, 29); Log.Row('a', Rec."No.", Rec.Note); end; }
        }
    }

    trigger OnOpenPage() begin Log.Add('O'); FilterRows(); end;
    trigger OnAfterGetRecord() begin Log.Row('R', Rec."No.", Rec.Note); end;
    trigger OnAfterGetCurrRecord() begin Log.Row('C', Rec."No.", Rec.Note); end;

    var
        Log: Codeunit "NLM Log";
        BatchFilter: Integer;

    local procedure FilterRows() begin Rec.FilterGroup(2); Rec.SetRange(Batch, BatchFilter); Rec.FilterGroup(0); end;
}

page 53078 "NLM QNRC"
{
    PageType = List;
    SourceTable = "NLM Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.Update(false); Log.Add('v'); end; }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(AR2) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'K001A'; Rec.Note := 'x'; CurrPage.SaveRecord(); Rec.SetRange(Rank, 2); Log.Row('a', Rec."No.", Rec.Note); end; }
            action(AR12) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'K001A'; Rec.Note := 'x'; CurrPage.SaveRecord(); Rec.SetRange(Rank, 1, 2); Log.Row('a', Rec."No.", Rec.Note); end; }
            action(AR23) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'K001A'; Rec.Note := 'x'; CurrPage.SaveRecord(); Rec.SetRange(Rank, 2, 3); Log.Row('a', Rec."No.", Rec.Note); end; }
            action(AR0) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'K001A'; Rec.Note := 'x'; CurrPage.SaveRecord(); Rec.SetRange(Rank, 0); Log.Row('a', Rec."No.", Rec.Note); end; }
            action(AR02) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'K001A'; Rec.Note := 'x'; CurrPage.SaveRecord(); Rec.SetRange(Rank, 0, 2); Log.Row('a', Rec."No.", Rec.Note); end; }
            action(AR9) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'K001A'; Rec.Note := 'x'; CurrPage.SaveRecord(); Rec.SetRange(Rank, 2, 29); Log.Row('a', Rec."No.", Rec.Note); end; }
        }
    }

    trigger OnOpenPage() begin Log.Add('O'); FilterRows(); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Rec.Batch := BatchFilter; Rec.Note := 'new'; Rec.Kind := 4; Log.Add('W' + Format(BelowxRec, 0, 2) + '_' + Format(xRec."No.")); end;
    trigger OnAfterGetRecord() begin Log.Row('R', Rec."No.", Rec.Note); end;
    trigger OnAfterGetCurrRecord() begin Log.Row('C', Rec."No.", Rec.Note); end;

    var
        Log: Codeunit "NLM Log";
        BatchFilter: Integer;

    local procedure FilterRows() begin Rec.FilterGroup(2); Rec.SetRange(Batch, BatchFilter); Rec.FilterGroup(0); end;
}

page 53079 "NLM TRC"
{
    PageType = List;
    SourceTable = "NLM Trg Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.Update(false); Log.Add('v'); end; }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(AR2) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'K001A'; Rec.Note := 'x'; CurrPage.SaveRecord(); Rec.SetRange(Rank, 2); Log.Row('a', Rec."No.", Rec.Note); end; }
            action(AR12) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'K001A'; Rec.Note := 'x'; CurrPage.SaveRecord(); Rec.SetRange(Rank, 1, 2); Log.Row('a', Rec."No.", Rec.Note); end; }
        }
    }

    trigger OnOpenPage() begin Log.Add('O'); FilterRows(); end;
    trigger OnAfterGetRecord() begin Log.Row('R', Rec."No.", Rec.Note); end;
    trigger OnAfterGetCurrRecord() begin Log.Row('C', Rec."No.", Rec.Note); end;

    var
        Log: Codeunit "NLM Log";
        BatchFilter: Integer;

    local procedure FilterRows() begin Rec.FilterGroup(2); Rec.SetRange(Batch, BatchFilter); Rec.FilterGroup(0); end;
}

page 53080 "NLM TNRC"
{
    PageType = List;
    SourceTable = "NLM Trg Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.Update(false); Log.Add('v'); end; }
            }
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NoteCtl; Rec.Note) { ApplicationArea = All; }
                field(KindCtl; Rec.Kind) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(AR2) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'K001A'; Rec.Note := 'x'; CurrPage.SaveRecord(); Rec.SetRange(Rank, 2); Log.Row('a', Rec."No.", Rec.Note); end; }
            action(AR12) { ApplicationArea = All; trigger OnAction() begin Log.Row('A', Rec."No.", Rec.Note); Rec."No." := 'K001A'; Rec.Note := 'x'; CurrPage.SaveRecord(); Rec.SetRange(Rank, 1, 2); Log.Row('a', Rec."No.", Rec.Note); end; }
        }
    }

    trigger OnOpenPage() begin Log.Add('O'); FilterRows(); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Rec.Batch := BatchFilter; Rec.Note := 'new'; Rec.Kind := 4; Log.Add('W' + Format(BelowxRec, 0, 2) + '_' + Format(xRec."No.")); end;
    trigger OnAfterGetRecord() begin Log.Row('R', Rec."No.", Rec.Note); end;
    trigger OnAfterGetCurrRecord() begin Log.Row('C', Rec."No.", Rec.Note); end;

    var
        Log: Codeunit "NLM Log";
        BatchFilter: Integer;

    local procedure FilterRows() begin Rec.FilterGroup(2); Rec.SetRange(Batch, BatchFilter); Rec.FilterGroup(0); end;
}
