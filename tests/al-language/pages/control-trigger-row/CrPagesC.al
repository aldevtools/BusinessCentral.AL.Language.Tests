// local object: the page's own properties and control triggers are under test
page 79314 "LT CR P15"
{
    PageType = List;
    SourceTable = "LT CR Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(DD; 'dd')
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    begin
                        W.Go(Rec, 'DD');
                    end;
                }
            }
        }
    }

    var
        W: Codeunit "LT CR Work";
        L: Codeunit "LT CR Log";

    trigger OnOpenPage()
    begin
        W.Fill(Rec);
    end;

    trigger OnClosePage()
    var
        T: Record "LT CR Row" temporary;
    begin
        T.Copy(Rec, true);
        T.Reset();
        W.Dump(T);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        L.Add('PM' + Format(Rec."No.") + Rec.Status);
        exit(true);
    end;
}

// local object: the page's own properties and control triggers are under test
page 79315 "LT CR P16"
{
    PageType = List;
    SourceTable = "LT CR Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(DD; 'dd')
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    begin
                        W.Go(Rec, 'DD');
                    end;
                }
            }
        }
    }

    var
        W: Codeunit "LT CR Work";
        Seen: Text;

    trigger OnOpenPage()
    begin
        W.Fill(Rec);
    end;

    trigger OnClosePage()
    var
        T: Record "LT CR Row" temporary;
    begin
        T.Copy(Rec, true);
        T.Reset();
        W.Dump(T);
    end;

    trigger OnAfterGetRecord()
    begin
        Seen := Rec.Status;
    end;
}
