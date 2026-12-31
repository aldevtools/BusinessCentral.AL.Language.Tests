// A ListPart over a temporary table that serves its rows from its own OnFindRecord and OnNextRecord.
// Fill inserts three rows and leaves Rec on the last one.
page 99948 "Repro Mid Lines"
{
    PageType = ListPart;
    InsertAllowed = false;
    SourceTable = "Repro Mid Row";
    SourceTableTemporary = true;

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
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Rec.Next(Steps));
    end;

    trigger OnAfterGetRecord()
    begin
    end;

    procedure TouchRows()
    begin
    end;

    procedure Fill()
    var
        LineNo: Integer;
    begin
        Rec.DeleteAll();
        for LineNo := 1 to 3 do begin
            Rec."Line No." := LineNo;
            Rec.Insert();
        end;
    end;
}
