// More objects of "GVR_Given Row Close" (GivenRowCloseTests.al): a card with a CardPart, and a card that asks in its own
// OnQueryClosePage and has no event subscriber.
page 97011 "GVR_Card Part"
{
    PageType = CardPart;
    SourceTable = "GVR_Row";
    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }
}

page 97012 "GVR_With Card Part"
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

page 97013 "GVR_Asks"
{
    PageType = Card;
    SourceTable = "GVR_Row";
    layout { area(Content) { field(IdCtl; Rec.Id) { ApplicationArea = All; } } }
    actions
    {
        area(Processing)
        {
            action(DelA) { ApplicationArea = All; trigger OnAction() begin Rec.Delete(); end; }
            action(DelR) { ApplicationArea = All; RunObject = codeunit "GVR_Run"; }
        }
    }

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        T.Add('q ' + Format(CloseAction) + ' ' + T.State(Rec));
        exit(true);
    end;

    trigger OnClosePage()
    begin
        T.Add('x ' + T.State(Rec));
    end;

    var
        T: Codeunit "GVR_Trace";
}

codeunit 97008 "GVR_More Subs"
{
    var
        T: Codeunit "GVR_Trace";

    [EventSubscriber(ObjectType::Page, Page::"GVR_With Card Part", 'OnClosePageEvent', '', false, false)]
    local procedure CloseCardPart(var Rec: Record "GVR_Row")
    begin
        T.Add('Ec ' + T.State(Rec));
    end;
}
