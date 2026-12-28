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

codeunit 94171 "PTH Pub"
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

codeunit 94172 "PTH Sub"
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

codeunit 94173 "PTH Holder"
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

    actions
    {
        area(Processing)
        {
            action(Bind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Holder.Hold();
                end;
            }
        }
    }

    var
        Holder: Codeunit "PTH Holder";

    procedure Hold()
    begin
        Holder.Hold();
    end;
}

page 93113 "PTH Open Card"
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

    trigger OnOpenPage()
    begin
        Holder.Hold();
    end;
}

page 93114 "PTH Open List"
{
    PageType = List;
    UsageCategory = None;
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

page 93115 "PTH List"
{
    PageType = List;
    UsageCategory = None;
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

    actions
    {
        area(Processing)
        {
            action(Bind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Holder.Hold();
                end;
            }
        }
    }

    var
        Holder: Codeunit "PTH Holder";

    procedure Hold()
    begin
        Holder.Hold();
    end;
}

page 93116 "PTH Wizard"
{
    PageType = NavigatePage;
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

page 93117 "PTH Open Wizard"
{
    PageType = NavigatePage;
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

    trigger OnOpenPage()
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

codeunit 94174 "PTH Held Binding Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        HandlerMustFail: Boolean;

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

    local procedure Raise(Tag: Text)
    var
        Pub: Codeunit "PTH Pub";
    begin
        Pub.Raise(Tag);
    end;

    local procedure Check(Expected: Text; Cell: Text)
    var
        Log: Codeunit "PTH Log";
    begin
        Assert.AreEqual(Expected, Log.Get(), Cell);
    end;

    [Test]
    procedure CardOpenTriggerBinds_RunWithRecordTrapped_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTH Open Card";
    begin
        Start(3, Row);
        T.Trap();
        Page.Run(Page::"PTH Open Card", Row);
        Raise('open');
        T.Close();
        Raise('after');
        Clear(T);
        Raise('cleared');
        Check('open;SUB;after;cleared;', 'CardOpenTriggerBinds');
    end;

    [Test]
    procedure ListOpenTriggerBinds_RunWithRecordTrapped_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTH Open List";
    begin
        Start(4, Row);
        T.Trap();
        Page.Run(Page::"PTH Open List", Row);
        Raise('open');
        T.Close();
        Raise('after');
        Clear(T);
        Raise('cleared');
        Check('open;SUB;after;cleared;', 'ListOpenTriggerBinds');
    end;

    [Test]
    procedure CardActionBinds_RunWithRecordTrapped_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTH Card";
    begin
        Start(5, Row);
        T.Trap();
        Page.Run(Page::"PTH Card", Row);
        Raise('unbound');
        T.Bind.Invoke();
        Raise('open');
        T.Close();
        Raise('after');
        Clear(T);
        Raise('cleared');
        Check('unbound;open;SUB;after;cleared;', 'CardActionBinds');
    end;

    [Test]
    procedure ListActionBinds_RunWithRecordTrapped_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTH List";
    begin
        Start(6, Row);
        T.Trap();
        Page.Run(Page::"PTH List", Row);
        Raise('unbound');
        T.Bind.Invoke();
        Raise('open');
        T.Close();
        Raise('after');
        Clear(T);
        Raise('cleared');
        Check('unbound;open;SUB;after;cleared;', 'ListActionBinds');
    end;

    [Test]
    procedure ListVarBoundBeforeTrappedRun_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTH List";
        P: Page "PTH List";
    begin
        Start(7, Row);
        P.Hold();
        Raise('held');
        T.Trap();
        P.Run();
        Raise('open');
        T.Close();
        Raise('after');
        Clear(T);
        Raise('cleared');
        Check('held;SUB;open;SUB;after;cleared;', 'ListVarBoundBeforeTrappedRun');
    end;

    [Test]
    [HandlerFunctions('CardHandler')]
    procedure VarRunHandledBeforeTrappedRun_BindingEndedByTheRun()
    var
        Row: Record "PTH Row";
        T: TestPage "PTH Card";
        P: Page "PTH Card";
    begin
        Start(8, Row);
        P.Hold();
        Raise('held');
        P.Run();
        Raise('ran');
        T.Trap();
        P.Run();
        Raise('open');
        T.Close();
        Raise('after');
        Clear(T);
        Raise('cleared');
        Clear(P);
        Raise('gone');
        Check('held;SUB;ran;open;after;cleared;gone;', 'VarRunHandled');
    end;

    [Test]
    [HandlerFunctions('CardModalHandler')]
    procedure VarRunModalHandledBeforeTrappedRun_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTH Card";
        P: Page "PTH Card";
    begin
        Start(9, Row);
        P.Hold();
        Raise('held');
        P.RunModal();
        Raise('ran');
        T.Trap();
        P.Run();
        Raise('open');
        T.Close();
        Raise('after');
        Clear(T);
        Raise('cleared');
        Clear(P);
        Raise('gone');
        Check('held;SUB;ran;SUB;open;SUB;after;cleared;gone;', 'VarRunModalHandled');
    end;

    [Test]
    [HandlerFunctions('CardRaisingHandler')]
    procedure VarRunHandlerErrorBeforeTrappedRun_BindingEndedByTheRun()
    var
        Row: Record "PTH Row";
        T: TestPage "PTH Card";
        P: Page "PTH Card";
    begin
        Start(10, Row);
        P.Hold();
        Raise('held');
        Commit();
        HandlerMustFail := true;
        asserterror P.Run();
        Raise('ran');
        T.Trap();
        P.Run();
        Raise('open');
        T.Close();
        Raise('after');
        Clear(T);
        Raise('cleared');
        Check('held;SUB;ran;open;after;cleared;', 'VarRunHandlerError');
    end;

    [Test]
    [HandlerFunctions('WizardHandler')]
    procedure WizardVarRunHandledBeforeTrappedRun_BindingEndedByTheRun()
    var
        Row: Record "PTH Row";
        T: TestPage "PTH Wizard";
        P: Page "PTH Wizard";
    begin
        Start(11, Row);
        P.Hold();
        Raise('held');
        P.Run();
        T.Trap();
        P.Run();
        Raise('open');
        T.Close();
        Raise('after');
        Clear(T);
        Raise('cleared');
        Check('held;SUB;open;after;cleared;', 'WizardVarRunHandled');
    end;

    [Test]
    procedure WizardVarBoundBeforeTrappedRun_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTH Wizard";
        P: Page "PTH Wizard";
    begin
        Start(12, Row);
        P.Hold();
        Raise('held');
        T.Trap();
        P.Run();
        Raise('open');
        T.Close();
        Raise('after');
        Clear(T);
        Raise('cleared');
        Check('held;SUB;open;SUB;after;cleared;', 'WizardVarBoundBeforeTrappedRun');
    end;

    [Test]
    procedure WizardOpenTriggerBinds_RunWithRecordTrapped_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTH Open Wizard";
    begin
        Start(13, Row);
        T.Trap();
        Page.Run(Page::"PTH Open Wizard", Row);
        Raise('open');
        T.Close();
        Raise('after');
        Check('open;SUB;after;', 'WizardOpenTriggerBinds');
    end;

    [PageHandler]
    procedure CardHandler(var TP: TestPage "PTH Card")
    begin
    end;

    [ModalPageHandler]
    procedure CardModalHandler(var TP: TestPage "PTH Card")
    begin
    end;

    [PageHandler]
    procedure CardRaisingHandler(var TP: TestPage "PTH Card")
    begin
        if HandlerMustFail then begin
            HandlerMustFail := false;
            Error('handler failed');
        end;
    end;

    [PageHandler]
    procedure WizardHandler(var TP: TestPage "PTH Wizard")
    begin
    end;
}
