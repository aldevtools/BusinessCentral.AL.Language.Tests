// Page of tests/al-language/testpage/filters/ExtendedWorksheetEventSiteTests.al (al-runner issue 8230). The table, part and log are in HxsXaObjects.al.
namespace AlLanguage.XappA;

page 99159 "XA HXS ExtSnd"
{
    PageType = Worksheet;
    SourceTable = "XA HXS Line";
    SourceTableTemporary = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
                field(DocCtl; Rec.DocType) { ApplicationArea = All; }
                field(HistCtl; Rec.IsHist) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(InfoPart; "XA HXS Part")
            {
                ApplicationArea = All;
                SubPageLink = Id = field(Id);
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Fill)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    Info: Record "XA HXS Line";
                    I: Integer;
                begin
                    for I := 1 to 6 do begin
                        Rec.Init();
                        Rec.Id := I;
                        Rec.DocType := Enum::"XA HXS Doc".FromInteger((I - 1) mod 3);
                        Rec.IsHist := I mod 3 = 0;
                        Rec.Insert();
                        Info := Rec;
                        Info.Insert();
                    end;
                    Rec.FindFirst();
                    CurrPage.Update(false);
                end;
            }
        }
    }
}
