// A manual subscriber that a page's global codeunit bound, when a TestPage.Trap() took the page from another state:
// a Page variable that bound before its Run(), and a part of a page that Page.Run(Id, Rec) showed.
// Each cell counts the events its own subscriber received.
// Fixtures used: Assert

table 93110 "PTH Row"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

codeunit 93111 "PTH Log"
{
    SingleInstance = true;

    var
        Cell: Integer;
        Hits: Text;

    procedure Start(NewCell: Integer)
    begin
        Cell := NewCell;
        Hits := '';
    end;

    procedure CurrCell(): Integer
    begin
        exit(Cell);
    end;

    procedure Add(T: Text)
    begin
        Hits += T + ';';
    end;

    procedure Get(): Text
    begin
        exit(Hits);
    end;
}

codeunit 93112 "PTH Pub"
{
    procedure Raise(Tag: Text)
    var
        Log: Codeunit "PTH Log";
    begin
        Log.Add(Tag);
        OnRaise();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRaise()
    begin
    end;
}

codeunit 93113 "PTH Sub"
{
    EventSubscriberInstance = Manual;

    var
        MyCell: Integer;

    procedure SetCell(NewCell: Integer)
    begin
        MyCell := NewCell;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"PTH Pub", 'OnRaise', '', false, false)]
    local procedure OnRaise()
    var
        Log: Codeunit "PTH Log";
    begin
        if MyCell = Log.CurrCell() then
            Log.Add('SUB');
    end;
}

codeunit 93116 "PTH Holder"
{
    var
        Sub: Codeunit "PTH Sub";

    procedure Hold()
    var
        Log: Codeunit "PTH Log";
    begin
        Sub.SetCell(Log.CurrCell());
        BindSubscription(Sub);
    end;
}

page 93110 "PTH Card"
{
    PageType = Card;
    UsageCategory = None;
    ApplicationArea = All;
    SourceTable = "PTH Row";

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
        }
    }

    var
        Holder: Codeunit "PTH Holder";

    procedure Hold()
    begin
        Holder.Hold();
    end;
}

page 93111 "PTH Part"
{
    PageType = ListPart;
    ApplicationArea = All;
    SourceTable = "PTH Row";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
            }
        }
    }

    var
        Holder: Codeunit "PTH Holder";

    trigger OnOpenPage()
    begin
        Holder.Hold();
    end;
}

page 93112 "PTH Host"
{
    PageType = Card;
    UsageCategory = None;
    ApplicationArea = All;
    SourceTable = "PTH Row";

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            part(Lines; "PTH Part") { ApplicationArea = All; }
        }
    }
}

codeunit 93117 "PTH Held Binding Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    local procedure Start(Cell: Integer; var Row: Record "PTH Row")
    var
        Log: Codeunit "PTH Log";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Log.Start(Cell);
    end;

    [Test]
    procedure VarBoundBeforeTrappedRun_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTH Card";
        P: Page "PTH Card";
        Pub: Codeunit "PTH Pub";
        Log: Codeunit "PTH Log";
    begin
        Start(1, Row);
        P.Hold();
        Pub.Raise('held');
        T.Trap();
        P.Run();
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Clear(T);
        Pub.Raise('cleared');
        Assert.AreEqual('held;SUB;open;SUB;after;cleared;', Log.Get(), 'VarBoundBeforeTrappedRun');
    end;

    [Test]
    procedure RunWithRecordTrapped_PartBinding_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTH Host";
        Pub: Codeunit "PTH Pub";
        Log: Codeunit "PTH Log";
    begin
        Start(2, Row);
        T.Trap();
        Page.Run(Page::"PTH Host", Row);
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Assert.AreEqual('open;SUB;after;', Log.Get(), 'RunWithRecordTrapped_PartBinding');
    end;
}
