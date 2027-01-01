// Cards with a part for "GVR_Given Row Close" (GivenRowCloseTests.al) that have no event subscriber, and one over a
// temporary source. The same cards with a close event subscriber are "GVR_With Part" and "GVR_With Card Part".
page 97014 "GVR_Quiet Part"
{
    PageType = Card;
    SourceTable = "GVR_Row";
    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            part(Lines; "GVR_Lines") { ApplicationArea = All; SubPageLink = Id = field(Id); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DelA) { ApplicationArea = All; trigger OnAction() begin Rec.Delete(); end; }
            action(DelR) { ApplicationArea = All; RunObject = codeunit "GVR_Run"; }
        }
    }
}

page 97015 "GVR_Quiet Card Part"
{
    PageType = Card;
    SourceTable = "GVR_Row";
    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            part(Side; "GVR_Card Part") { ApplicationArea = All; SubPageLink = Id = field(Id); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DelA) { ApplicationArea = All; trigger OnAction() begin Rec.Delete(); end; }
            action(DelR) { ApplicationArea = All; RunObject = codeunit "GVR_Run"; }
        }
    }
}

page 97016 "GVR_Temp Part"
{
    PageType = Card;
    SourceTable = "GVR_Row";
    SourceTableTemporary = true;
    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            part(Lines; "GVR_Lines") { ApplicationArea = All; SubPageLink = Id = field(Id); }
        }
    }
    actions
    {
        area(Processing)
        {
            action(DelA) { ApplicationArea = All; trigger OnAction() begin Rec.Delete(); end; }
            action(DelR) { ApplicationArea = All; RunObject = codeunit "GVR_Run"; }
        }
    }

    trigger OnOpenPage()
    var
        T: Codeunit "GVR_Trace";
        Given: Integer;
    begin
        Given := Rec.Id;
        T.Fill(Rec, 5);
        if not Rec.Get(Given) then
            Rec.FindFirst();
    end;
}
