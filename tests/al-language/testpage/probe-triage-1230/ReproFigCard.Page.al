page 99955 "Repro Fig Card"
{
    PageType = Document;
    SourceTable = "Repro Fig Order";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            part(Lines; "Repro Fig Lines") { }
        }
        area(FactBoxes)
        {
            part(Figures; "Repro Fig FactBox")
            {
                Provider = Lines;
                SubPageLink = Line = field(Line);
            }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Figures.Page.SetStore(Store);
        CurrPage.Lines.Page.SetStore(Store);
    end;

    trigger OnAfterGetRecord()
    begin
        CurrPage.Lines.Page.Fill(Rec.Figure);
    end;

    var
        Store: Codeunit "Repro Fig Store";
}
