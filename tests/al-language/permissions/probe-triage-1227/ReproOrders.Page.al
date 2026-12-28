page 99799 "Repro Orders 1228"
{
    PageType = List;
    SourceTable = "Repro Order Row 1228";
    SourceTableTemporary = true;
    Editable = false;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Order No."; Rec."Order No.") { }
                field("Item No."; Rec."Item No.") { }
                field(Flag; Flag) { }
            }
        }
    }

    trigger OnOpenPage()
    var
        No: Integer;
    begin
        Rec.Reset();
        Rec.DeleteAll(false);
        for No := 1 to 10 do begin
            Rec.Init();
            Rec."Order No." := 'O' + Format(100 + No);
            Rec."Line No." := 10000;
            if No in [9, 10] then
                Rec."Item No." := 'BIKE'
            else
                Rec."Item No." := 'CART';
            Rec.Insert(false);
        end;
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Rec.Find(Which));
    end;

    trigger OnAfterGetRecord()
    begin
        Flag := Rec."Order No." = 'O110';
    end;

    var
        Flag: Boolean;
}
