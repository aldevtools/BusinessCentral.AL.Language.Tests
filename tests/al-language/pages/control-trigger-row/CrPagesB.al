// local object: the page's own properties and control triggers are under test
page 79306 "LT CR P07"
{
    PageType = List;
    SourceTable = "LT CR Blob Row";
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
                        W.GoBlob(Rec, 'DD');
                    end;
                }
                field(AE; 'ae')
                {
                    ApplicationArea = All;

                    trigger OnAssistEdit()
                    begin
                        W.GoBlob(Rec, 'AE');
                    end;
                }
                field(LU; 'lu')
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        W.GoBlob(Rec, 'LU');
                    end;
                }
                field(InlineM; 'modify')
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    begin
                        Rec.Status := 'changed';
                        Rec.Modify();
                    end;
                }
                field(InlineN; 'nothing')
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    begin
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(X)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    W.GoBlob(Rec, 'X');
                end;
            }
        }
    }

    var
        W: Codeunit "LT CR Work";

    trigger OnOpenPage()
    begin
        W.FillBlob(Rec);
    end;

    trigger OnClosePage()
    var
        T: Record "LT CR Blob Row" temporary;
    begin
        T.Copy(Rec, true);
        T.Reset();
        W.DumpBlob(T);
    end;
}

// local object: the page's own properties and control triggers are under test
page 79307 "LT CR P08"
{
    PageType = List;
    SourceTable = "LT CR Blob Row";
    SourceTableTemporary = true;
    Editable = false;
    InsertAllowed = false;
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
                        W.GoBlob(Rec, 'DD');
                    end;
                }
            }
        }
    }

    var
        W: Codeunit "LT CR Work";

    trigger OnOpenPage()
    begin
        W.FillBlob(Rec);
    end;

    trigger OnClosePage()
    var
        T: Record "LT CR Blob Row" temporary;
    begin
        T.Copy(Rec, true);
        T.Reset();
        W.DumpBlob(T);
    end;
}

// local object: the page's own properties and control triggers are under test
page 79308 "LT CR P09"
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
                field(AE; 'ae')
                {
                    ApplicationArea = All;

                    trigger OnAssistEdit()
                    begin
                        W.Go(Rec, 'AE');
                    end;
                }
                field(LU; 'lu')
                {
                    ApplicationArea = All;

                    trigger OnLookup(var Text: Text): Boolean
                    begin
                        W.Go(Rec, 'LU');
                    end;
                }
            }
        }
    }

    var
        W: Codeunit "LT CR Work";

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
}

// local object: the page's own properties and control triggers are under test
page 79309 "LT CR P10"
{
    PageType = List;
    SourceTable = "LT CR Blob Row";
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
                        W.GoBlob(Rec, 'DD');
                    end;
                }
            }
        }
    }

    var
        W: Codeunit "LT CR Work";

    trigger OnClosePage()
    var
        T: Record "LT CR Blob Row";
    begin
        W.DumpBlob(T);
    end;
}

// local object: the page's own properties and control triggers are under test
page 79310 "LT CR P11"
{
    PageType = List;
    SourceTable = "LT CR Blob Row";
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
                        W.GoBlob(Rec, 'DD');
                    end;
                }
            }
        }
    }

    var
        W: Codeunit "LT CR Work";

    trigger OnOpenPage()
    begin
        W.FillBlob(Rec);
    end;

    trigger OnClosePage()
    var
        T: Record "LT CR Blob Row" temporary;
    begin
        T.Copy(Rec, true);
        T.Reset();
        W.DumpBlob(T);
    end;

    trigger OnAfterGetRecord()
    begin
    end;
}

// local object: the page's own properties and control triggers are under test
page 79311 "LT CR P12"
{
    PageType = Card;
    SourceTable = "LT CR Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            group(General)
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
    end;
}

// local object: the page's own properties and control triggers are under test
page 79312 "LT CR P13"
{
    PageType = List;
    SourceTable = "LT CR Row";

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
        Seen: Text;

    trigger OnClosePage()
    var
        T: Record "LT CR Row";
    begin
        W.Dump(T);
    end;

    trigger OnAfterGetRecord()
    begin
        Seen := Rec.Status;
        L.Add('G' + Format(Rec."No.") + Seen);
    end;
}

// local object: the page's own properties and control triggers are under test
page 79313 "LT CR P14"
{
    PageType = List;
    SourceTable = "LT CR Row";
    SourceTableTemporary = true;
    ModifyAllowed = false;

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
}
