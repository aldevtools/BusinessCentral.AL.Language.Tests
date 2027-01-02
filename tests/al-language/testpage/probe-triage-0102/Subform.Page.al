page 99950 "Repro Explode Subform"
{
    PageType = ListPart;
    SourceTable = "Repro Explode Row";
    SourceTableTemporary = true;
    SourceTableView = where("Show Line" = const(true));

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Component No."; Rec."Component No.") { ApplicationArea = All; Editable = false; }
                field(Selected; Rec.Selected) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        AddRow(10, 'BIKE', 0, true);
        AddRow(20, 'WHEEL', 1, false);
        if Rec.FindFirst() then;
    end;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Rec.Find(Which));
    end;

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        exit(Rec.Next(Steps));
    end;

    procedure ShowRows(Explode: Boolean)
    begin
        Rec.Reset();
        if Rec.Get(20) then begin
            Rec."Show Line" := Explode;
            Rec.Modify();
        end;
        Rec.FilterGroup(2);
        Rec.SetRange("Show Line", true);
        Rec.FilterGroup(0);
        CurrPage.Update(false);
        if Rec.FindSet() then;
    end;

    local procedure AddRow(LineNo: Integer; ComponentNo: Code[20]; Level: Integer; Show: Boolean)
    begin
        Rec.Init();
        Rec."Line No." := LineNo;
        Rec."Component No." := ComponentNo;
        Rec.Level := Level;
        Rec."Show Line" := Show;
        Rec.Insert();
    end;
}
