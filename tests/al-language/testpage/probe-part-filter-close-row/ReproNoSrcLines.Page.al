// A ListPart over a temporary table. Refill inserts the rows again and ends with CurrPage.Update(false).
namespace Repro.PartFilterNoSource;

page 69151 "Repro NoSrc Lines"
{
    PageType = ListPart;
    SourceTable = "Repro NoSrc Line";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Component No."; Rec."Component No.")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    procedure Refill()
    begin
        Rec.Reset();
        Rec.DeleteAll();
        AddLine(10000, 'WHEEL');
        AddLine(20000, 'SADDLE');
        CurrPage.Update(false);
    end;

    local procedure AddLine(LineNo: Integer; ComponentNo: Code[20])
    begin
        Rec.Init();
        Rec."Line No." := LineNo;
        Rec."Component No." := ComponentNo;
        Rec.Insert();
    end;
}
