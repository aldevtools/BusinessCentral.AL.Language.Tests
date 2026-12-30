page 99953 "Repro Fig Lines"
{
    PageType = ListPart;
    SourceTable = "Repro Fig Row";
    SourceTableTemporary = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Line; Rec.Line) { }
            }
        }
    }

    var
        Store: Codeunit "Repro Fig Store";

    procedure SetStore(var NewStore: Codeunit "Repro Fig Store")
    begin
        Store := NewStore;
    end;

    procedure Fill(Figure: Integer)
    begin
        Rec.Reset();
        Rec.DeleteAll();
        Rec.Line := 10000;
        Rec.Insert();
        Store.SetFigure(Rec.Line, Figure);
        CurrPage.Update(false);
    end;
}
