// Fixtures of ListHeaderFilterNewLineMovesTests.al. "NLA Row" and "NLA Log" are in ...ActionObjects.al.
// The header field BatchCtl filters the rows on filter group 2. Each action writes a key into Rec and saves it: A1 sorts before
// the rows of the view, K001A / K015A / K023A between two of them, Z9 after the last one.
// "NLA Mv NRC" differs from "NLA Mv RC": it has an OnNewRecord trigger that sets Batch, and its actions do not set Batch.

page 92340 "NLA Mv RC"
{
    PageType = List;
    SourceTable = "NLA Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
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
            action(ABef)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'A1';
                    Rec.Batch := 1;
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ABet)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Batch := 1;
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AM30)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K015A';
                    Rec.Batch := 1;
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AMid)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K023A';
                    Rec.Batch := 1;
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AAft)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'Z9';
                    Rec.Batch := 1;
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

page 92341 "NLA Mv NRC"
{
    PageType = List;
    SourceTable = "NLA Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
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
            action(ABef)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'A1';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(ABet)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AM30)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K015A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AMid)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K023A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AAft)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'Z9';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Batch := BatchFilter;
        Rec.Note := 'new';
        Rec.Kind := 4;
        Log.Add('W' + Format(BelowxRec, 0, 2) + '_' + Format(xRec."No."));
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}

// Each action of this page saves the row K001A and then narrows the view by Rank.
page 92342 "NLA Mv QRC"
{
    PageType = List;
    SourceTable = "NLA Row";
    DelayedInsert = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(BatchCtl; BatchFilter)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('V');
                        FilterRows();
                        CurrPage.Update(false);
                        Log.Add('v');
                    end;
                }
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
            action(AR2)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.SetRange(Rank, 2);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AR12)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.SetRange(Rank, 1, 2);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
            action(AR23)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Log.Row('A', Rec."No.", Rec.Note);
                    Rec."No." := 'K001A';
                    Rec.Note := 'x';
                    CurrPage.SaveRecord();
                    Rec.SetRange(Rank, 2, 3);
                    Log.Row('a', Rec."No.", Rec.Note);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
        FilterRows();
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Row('R', Rec."No.", Rec.Note);
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Row('C', Rec."No.", Rec.Note);
    end;

    var
        Log: Codeunit "NLA Log";
        BatchFilter: Integer;

    local procedure FilterRows()
    begin
        Rec.FilterGroup(2);
        Rec.SetRange(Batch, BatchFilter);
        Rec.FilterGroup(0);
    end;
}
