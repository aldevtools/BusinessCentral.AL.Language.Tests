page 99952 "Repro Dates"
{
    PageType = Worksheet;
    SourceTable = "Repro Date Row";
    SourceTableTemporary = true;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                Editable = false;
                field(Day; Rec.Day) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(NextMonth)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    FillDays(3);
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
    end;

    trigger OnOpenPage()
    begin
        FillDays(2);
    end;

    local procedure FillDays(Month: Integer)
    begin
        Rec.Reset();
        Rec.DeleteAll();
        Rec.Day := DMY2Date(1, Month, 2027);
        Rec.Insert();
        Rec.Day := DMY2Date(2, Month, 2027);
        Rec.Insert();
        Rec.FindFirst();
    end;
}
