// Fixtures of ListRowGone.al: copies of the List and ListPart of ListRowMoves.al that write the trigger log of their own test
// codeunit (ListRowMovesLogs.al).
#if BC28PLUS and not BC29PLUS
page 87004 "LT MV List Gone"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT MV Line";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { }
                field(Val; Rec.Val) { }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT MV Trace GL";
    begin
        Log.Add('r', Rec."No.", xRec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT MV Trace GL";
    begin
        Log.Add('c', Rec."No.", xRec."No.");
    end;
}

page 87005 "LT MV Part Gone"
{
    PageType = ListPart;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "LT MV Line";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { }
                field(Val; Rec.Val) { }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "LT MV Trace GP";
    begin
        Log.Add('r', Rec."No.", xRec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "LT MV Trace GP";
    begin
        Log.Add('c', Rec."No.", xRec."No.");
    end;
}
#endif
