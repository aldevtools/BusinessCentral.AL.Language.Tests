// A CardPart linked to the current row of the list part. Its group is shown for a row that has a line number.
page 99954 "Repro Box Details"
{
    PageType = CardPart;
    SourceTable = "Repro Box Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            group(Details)
            {
                Visible = HasLine;
                field(Shown; Rec."Line No.")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        LineNo: Integer;
    begin
        Rec.FilterGroup(4);
        if Rec.GetFilter("Line No.") <> '' then
            LineNo := Rec.GetRangeMin("Line No.");
        Rec.FilterGroup(0);
        if not Rec.Get(LineNo) then begin
            Rec."Line No." := LineNo;
            Rec.Insert();
        end;
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        HasLine := Rec."Line No." <> 0;
    end;

    var
        HasLine: Boolean;
}
