// More pages of the codeunit in OnhFocusCells.al (open modes and control positions). Table, store and trace are there.

page 78496 "ONH Log Doc TwoVars"
{
    PageType = Document;
    SourceTable = "ONH Log Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Other; OtherInput) { ApplicationArea = All; }
                field(Scan; ScanInput) { ApplicationArea = All; trigger OnValidate() var Store: Codeunit "ONH Log Store"; begin Store.Apply(Rec, ScanInput); end; }
                field(DocumentNo; Rec."No.") { ApplicationArea = All; }
                field(Marker; Rec.Marker) { ApplicationArea = All; }
            }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('NEW'); end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('INS'); exit(true); end;

    var
        Log: Codeunit "ONH Log";
        ScanInput: Text[20];
        OtherInput: Text[20];
}

page 78497 "ONH Log Card NoTrigger"
{
    PageType = Card;
    SourceTable = "ONH Log Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(DocumentNo; Rec."No.") { ApplicationArea = All; }
                field(Scan; ScanInput) { ApplicationArea = All; }
            }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('NEW'); end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('INS'); exit(true); end;

    var
        Log: Codeunit "ONH Log";
        ScanInput: Text[20];
}

page 78498 "ONH Log List NoTrigger"
{
    PageType = List;
    SourceTable = "ONH Log Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(DocumentNo; Rec."No.") { ApplicationArea = All; }
                field(Scan; ScanInput) { ApplicationArea = All; }
            }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('NEW'); end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('INS'); exit(true); end;

    var
        Log: Codeunit "ONH Log";
        ScanInput: Text[20];
}
