page 99954 "Repro Fig FactBox"
{
    PageType = CardPart;
    SourceTable = "Repro Fig Row";
    SourceTableTemporary = true;
    Editable = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Shown; Shown) { Caption = 'Shown'; }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    var
        LineNo: Integer;
    begin
        Rec.FilterGroup(4);
        if Rec.GetFilter(Line) <> '' then
            LineNo := Rec.GetRangeMin(Line);
        Rec.FilterGroup(0);
        if not Rec.Get(LineNo) then begin
            Rec.Init();
            Rec.Line := LineNo;
            Rec.Insert();
        end;
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Shown := 0;
        if Store.GetFigure(Rec.Line, Shown) then;
    end;

    var
        Store: Codeunit "Repro Fig Store";
        Shown: Integer;

    procedure SetStore(var NewStore: Codeunit "Repro Fig Store")
    begin
        Store := NewStore;
    end;
}
