// Scope: in-scope
// Fixtures used: tests/al-language-xapp-a/PartRefreshSubscriberXaObjects.al (pages 78710 to 78712) and
//   PartRefreshWaitsXaObjects.al (table 77490, walker codeunit 77490, hidden part page 77497)
// local object: the subscriber to another app's integration event, and the same two extensions as
//   PartRefreshWaitsThenMoves.al on the pages that raise it, are what the cells measure.
// The subscriber and extensions for the subscriber cells of PartRefreshWaitsThenMoves.al (al-runner issue 10470); the tests are
//   in that file, because its test codeunit owns the walker's log. The subscriber logs E<day> and leaves the row as it is;
//   after SetAddToAllocated(true) it also adds 1 to the row's Allocated.
// BC versions: 27-29

codeunit 78715 "PAG RFS Line Subscriber"
{
    SingleInstance = true;

    var
        Walker: Codeunit "XA RFW Walker";
        AddToAllocated: Boolean;

    procedure SetAddToAllocated(NewAddToAllocated: Boolean)
    begin
        AddToAllocated := NewAddToAllocated;
    end;

    [EventSubscriber(ObjectType::Page, Page::"XA RFS Lines", 'OnAfterGetDayRow', '', false, false)]
    local procedure AfterGetDayRow(var Row: Record "XA RFW Day" temporary)
    begin
        Walker.Add('E' + Format(Row."Day No."));
        if AddToAllocated then
            Row.Allocated += 1;
    end;
}

pageextension 78713 "PAG RFS Lines Ext" extends "XA RFS Lines"
{
    layout
    {
        modify(Capacity)
        {
            Visible = not Flag;
        }
        addafter(Allocated)
        {
            field(ExtQty; ExtQty)
            {
                ApplicationArea = All;
                Visible = Flag;
            }
            field(ExtDay; Rec."Day No.")
            {
                ApplicationArea = All;
                Visible = Flag;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Walker.Add('XRO');
        Flag := false;
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('XR' + Format(Rec."Day No."));
        if not Flag then
            exit;
        ExtQty := Rec.Capacity;
    end;

    var
        Walker: Codeunit "XA RFW Walker";
        Flag: Boolean;
        ExtQty: Decimal;
}

pageextension 78714 "PAG RFS Host B Ext" extends "XA RFS Host B"
{
    layout
    {
        modify(PeriodLen)
        {
            trigger OnAfterValidate()
            begin
                Walker.Add('XA');
            end;
        }
        modify(Again)
        {
            Editable = not Flag;
        }
        addlast(Content)
        {
            part(Side; "XA RFW Side")
            {
                ApplicationArea = All;
                Visible = Flag;
            }
        }
    }

    actions
    {
        addlast(Processing)
        {
            action(PreviousSet)
            {
                ApplicationArea = All;
                Visible = Flag;
                Enabled = Flag;
            }
            action(NextSet)
            {
                ApplicationArea = All;
                Visible = Flag;
                Enabled = Flag;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Walker.Add('XO');
        Flag := false;
    end;

    trigger OnAfterGetRecord()
    begin
        Walker.Add('XG');
        if not Flag then
            exit;
    end;

    trigger OnClosePage()
    begin
        Walker.Add('XC');
        if not Flag then
            exit;
    end;

    var
        Walker: Codeunit "XA RFW Walker";
        Flag: Boolean;
}
