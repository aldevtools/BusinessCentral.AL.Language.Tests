// local object: the page's own properties and control triggers are under test
page 79300 "LT CR P01"
{
    PageType = List;
    SourceTable = "LT CR Row";
    SourceTableTemporary = true;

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
                field(InlineM; 'modify')
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    begin
                        Rec.Status := 'changed';
                        Rec.Modify();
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
                    W.Go(Rec, 'X');
                end;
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
page 79301 "LT CR P02"
{
    PageType = List;
    SourceTable = "LT CR Row";
    SourceTableTemporary = true;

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

// local object: the page's own properties and control triggers are under test
page 79302 "LT CR P03"
{
    PageType = List;
    SourceTable = "LT CR Row";
    SourceTableTemporary = true;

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
        L.Add('G' + Format(Rec."No.") + Seen);
    end;
}

// local object: the page's own properties and control triggers are under test
page 79303 "LT CR P04"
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

    actions
    {
        area(Processing)
        {
            action(X)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    W.Go(Rec, 'X');
                end;
            }
        }
    }

    var
        W: Codeunit "LT CR Work";

    trigger OnClosePage()
    var
        T: Record "LT CR Row";
    begin
        W.Dump(T);
    end;

    trigger OnAfterGetRecord()
    begin
    end;
}

// local object: the page's own properties and control triggers are under test
page 79304 "LT CR P05"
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

    trigger OnClosePage()
    var
        T: Record "LT CR Row";
    begin
        W.Dump(T);
    end;
}

// local object: the page's own properties and control triggers are under test
page 79305 "LT CR P06"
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

    trigger OnAfterGetRecord()
    begin
    end;
}
