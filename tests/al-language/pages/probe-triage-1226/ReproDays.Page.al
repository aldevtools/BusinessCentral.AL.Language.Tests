page 99950 "Repro Days"
{
    PageType = Worksheet;
    SourceTable = "Repro Day Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            field(Zone; Zone)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    FillDays();
                    CurrPage.Update(false);
                end;
            }
            repeater(Rows)
            {
                Editable = false;
                field(Day; Rec.Day) { ApplicationArea = All; }
            }
        }
    }

    var
        Zone: Code[10];

    local procedure FillDays()
    begin
        Rec.Reset();
        Rec.DeleteAll();
        Rec.Day := DMY2Date(1, 2, 2027);
        Rec.Insert();
        Rec.Day := DMY2Date(2, 2, 2027);
        Rec.Insert();
        Rec.FindFirst();
    end;
}
