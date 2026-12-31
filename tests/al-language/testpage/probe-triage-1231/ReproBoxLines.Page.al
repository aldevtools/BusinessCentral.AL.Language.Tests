// A ListPart over a temporary table that its host fills and hides. Hide makes OnFindRecord answer false, so no row is shown.
page 99953 "Repro Box Lines"
{
    PageType = ListPart;
    SourceTable = "Repro Box Row";
    SourceTableTemporary = true;
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Line No."; Rec."Line No.")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        if Hidden then
            exit(false);
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Rec.Next(Steps));
    end;

    procedure Fill()
    begin
        if not Rec.IsEmpty() then
            exit;
        Rec."Line No." := 10000;
        Rec.Insert();
    end;

    procedure Hide()
    begin
        Hidden := true;
    end;

    var
        Hidden: Boolean;
}
