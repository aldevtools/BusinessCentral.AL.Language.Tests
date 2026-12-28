// The same end of a page-held manual binding at the TestPage's close for more page types, and for a subscriber held in a
// global of a page extension. Each cell records the raised events and whether its own subscriber received them.
// Uses "PTH Row" of PageRunTrappedHeldBinding.al.
// Fixtures used: Assert

codeunit 94180 "PTX Log"
{
    SingleInstance = true;

    var
        OpenBinds: Boolean;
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

    procedure SetBindsOnOpen(NewOpenBinds: Boolean)
    begin
        OpenBinds := NewOpenBinds;
    end;

    procedure BindsOnOpen(): Boolean
    begin
        exit(OpenBinds);
    end;
}

codeunit 94182 "PTX Pub"
{
    procedure Raise(Tag: Text)
    var
        Log: Codeunit "PTX Log";
    begin
        Log.Add(Tag);
        OnRaise();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRaise()
    begin
    end;
}

codeunit 94183 "PTX Sub"
{
    EventSubscriberInstance = Manual;

    var
        MyCell: Integer;

    procedure SetCell(NewCell: Integer)
    begin
        MyCell := NewCell;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"PTX Pub", 'OnRaise', '', false, false)]
    local procedure OnRaise()
    var
        Log: Codeunit "PTX Log";
    begin
        if MyCell = Log.CurrCell() then
            Log.Add('SUB');
    end;
}

page 93118 "PTX Document"
{
    PageType = Document;
    SourceTable = "PTH Row";

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
        }
    }

    var
        Sub: Codeunit "PTX Sub";

    trigger OnOpenPage()
    var
        Flag: Codeunit "PTX Log";
    begin
        if Flag.BindsOnOpen() then
            Hold();
    end;

    procedure Hold()
    var
        Log: Codeunit "PTX Log";
    begin
        Sub.SetCell(Log.CurrCell());
        BindSubscription(Sub);
    end;
}

page 93119 "PTX ListPlus"
{
    PageType = ListPlus;
    SourceTable = "PTH Row";

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
            }
        }
    }

    var
        Sub: Codeunit "PTX Sub";

    trigger OnOpenPage()
    var
        Flag: Codeunit "PTX Log";
    begin
        if Flag.BindsOnOpen() then
            Hold();
    end;

    procedure Hold()
    var
        Log: Codeunit "PTX Log";
    begin
        Sub.SetCell(Log.CurrCell());
        BindSubscription(Sub);
    end;
}

page 93120 "PTX Worksheet"
{
    PageType = Worksheet;
    SourceTable = "PTH Row";

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
            }
        }
    }

    var
        Sub: Codeunit "PTX Sub";

    trigger OnOpenPage()
    var
        Flag: Codeunit "PTX Log";
    begin
        if Flag.BindsOnOpen() then
            Hold();
    end;

    procedure Hold()
    var
        Log: Codeunit "PTX Log";
    begin
        Sub.SetCell(Log.CurrCell());
        BindSubscription(Sub);
    end;
}

page 93121 "PTX StandardDialog"
{
    PageType = StandardDialog;
    SourceTable = "PTH Row";

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
        }
    }

    var
        Sub: Codeunit "PTX Sub";

    trigger OnOpenPage()
    var
        Flag: Codeunit "PTX Log";
    begin
        if Flag.BindsOnOpen() then
            Hold();
    end;

    procedure Hold()
    var
        Log: Codeunit "PTX Log";
    begin
        Sub.SetCell(Log.CurrCell());
        BindSubscription(Sub);
    end;
}

page 93122 "PTX ConfirmationDialog"
{
    PageType = ConfirmationDialog;
    SourceTable = "PTH Row";

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
        }
    }

    var
        Sub: Codeunit "PTX Sub";

    trigger OnOpenPage()
    var
        Flag: Codeunit "PTX Log";
    begin
        if Flag.BindsOnOpen() then
            Hold();
    end;

    procedure Hold()
    var
        Log: Codeunit "PTX Log";
    begin
        Sub.SetCell(Log.CurrCell());
        BindSubscription(Sub);
    end;
}

page 93123 "PTX XCard"
{
    PageType = Card;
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
            action(Other) { ApplicationArea = All; }
        }
    }
}

page 93124 "PTX XList"
{
    PageType = List;
    SourceTable = "PTH Row";

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Other) { ApplicationArea = All; }
        }
    }
}

pageextension 93118 "PTX XCard Ext" extends "PTX XCard"
{
    actions
    {
        addlast(Processing)
        {
            action(ExtBind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    ExtHold();
                end;
            }
        }
    }

    var
        ExtSub: Codeunit "PTX Sub";

    trigger OnOpenPage()
    var
        Flag: Codeunit "PTX Log";
    begin
        if Flag.BindsOnOpen() then
            ExtHold();
    end;

    procedure ExtHold()
    var
        Log: Codeunit "PTX Log";
    begin
        ExtSub.SetCell(Log.CurrCell());
        BindSubscription(ExtSub);
    end;
}

pageextension 93119 "PTX XList Ext" extends "PTX XList"
{
    actions
    {
        addlast(Processing)
        {
            action(ExtBind)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    ExtHold();
                end;
            }
        }
    }

    var
        ExtSub: Codeunit "PTX Sub";

    trigger OnOpenPage()
    var
        Flag: Codeunit "PTX Log";
    begin
        if Flag.BindsOnOpen() then
            ExtHold();
    end;

    procedure ExtHold()
    var
        Log: Codeunit "PTX Log";
    begin
        ExtSub.SetCell(Log.CurrCell());
        BindSubscription(ExtSub);
    end;
}

codeunit 94181 "PTX Held Binding Type Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    local procedure Start(Cell: Integer; OpenBinds: Boolean; var Row: Record "PTH Row")
    var
        Log: Codeunit "PTX Log";
        Flag: Codeunit "PTX Log";
    begin
        Log.Start(Cell);
        Flag.SetBindsOnOpen(OpenBinds);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
    end;

    local procedure Check(Expected: Text)
    var
        Log: Codeunit "PTX Log";
    begin
        Assert.AreEqual(Expected, Log.Get(), 'events and subscriber hits');
    end;

    [Test]
    procedure Document_RunWithRecordTrapped_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTX Document";
        Pub: Codeunit "PTX Pub";
    begin
        Start(1, true, Row);
        T.Trap();
        Page.Run(Page::"PTX Document", Row);
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Check('open;SUB;after;');
    end;

    [Test]
    procedure Document_VarBoundBeforeTrappedRun_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTX Document";
        P: Page "PTX Document";
        Pub: Codeunit "PTX Pub";
    begin
        Start(2, false, Row);
        P.Hold();
        Pub.Raise('held');
        T.Trap();
        P.Run();
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Check('held;SUB;open;SUB;after;');
    end;

    [Test]
    procedure ListPlus_RunWithRecordTrapped_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTX ListPlus";
        Pub: Codeunit "PTX Pub";
    begin
        Start(3, true, Row);
        T.Trap();
        Page.Run(Page::"PTX ListPlus", Row);
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Check('open;SUB;after;');
    end;

    [Test]
    procedure ListPlus_VarBoundBeforeTrappedRun_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTX ListPlus";
        P: Page "PTX ListPlus";
        Pub: Codeunit "PTX Pub";
    begin
        Start(4, false, Row);
        P.Hold();
        Pub.Raise('held');
        T.Trap();
        P.Run();
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Check('held;SUB;open;SUB;after;');
    end;

    [Test]
    procedure Worksheet_RunWithRecordTrapped_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTX Worksheet";
        Pub: Codeunit "PTX Pub";
    begin
        Start(5, true, Row);
        T.Trap();
        Page.Run(Page::"PTX Worksheet", Row);
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Check('open;SUB;after;');
    end;

    [Test]
    procedure Worksheet_VarBoundBeforeTrappedRun_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTX Worksheet";
        P: Page "PTX Worksheet";
        Pub: Codeunit "PTX Pub";
    begin
        Start(6, false, Row);
        P.Hold();
        Pub.Raise('held');
        T.Trap();
        P.Run();
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Check('held;SUB;open;SUB;after;');
    end;

    [Test]
    procedure StandardDialog_RunWithRecordTrapped_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTX StandardDialog";
        Pub: Codeunit "PTX Pub";
    begin
        Start(7, true, Row);
        T.Trap();
        Page.Run(Page::"PTX StandardDialog", Row);
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Check('open;SUB;after;');
    end;

    [Test]
    procedure StandardDialog_VarBoundBeforeTrappedRun_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTX StandardDialog";
        P: Page "PTX StandardDialog";
        Pub: Codeunit "PTX Pub";
    begin
        Start(8, false, Row);
        P.Hold();
        Pub.Raise('held');
        T.Trap();
        P.Run();
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Check('held;SUB;open;SUB;after;');
    end;

    [Test]
    procedure ConfirmationDialog_RunWithRecordTrapped_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTX ConfirmationDialog";
        Pub: Codeunit "PTX Pub";
    begin
        Start(9, true, Row);
        T.Trap();
        Page.Run(Page::"PTX ConfirmationDialog", Row);
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Check('open;SUB;after;');
    end;

    [Test]
    procedure ConfirmationDialog_VarBoundBeforeTrappedRun_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTX ConfirmationDialog";
        P: Page "PTX ConfirmationDialog";
        Pub: Codeunit "PTX Pub";
    begin
        Start(10, false, Row);
        P.Hold();
        Pub.Raise('held');
        T.Trap();
        P.Run();
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Check('held;SUB;open;SUB;after;');
    end;

    [Test]
    procedure CardExtOnOpen_RunWithRecordTrapped_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTX XCard";
        Pub: Codeunit "PTX Pub";
    begin
        Start(11, true, Row);
        T.Trap();
        Page.Run(Page::"PTX XCard", Row);
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Check('open;SUB;after;');
    end;

    [Test]
    procedure CardExtAction_RunWithRecordTrapped_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTX XCard";
        Pub: Codeunit "PTX Pub";
    begin
        Start(12, false, Row);
        T.Trap();
        Page.Run(Page::"PTX XCard", Row);
        T.ExtBind.Invoke();
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Check('open;SUB;after;');
    end;

    [Test]
    procedure CardExtOnOpen_VarTrappedRun_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTX XCard";
        P: Page "PTX XCard";
        Pub: Codeunit "PTX Pub";
    begin
        Start(13, true, Row);
        T.Trap();
        P.Run();
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Check('open;SUB;after;');
    end;

    [Test]
    procedure CardExtAction_VarTrappedRun_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTX XCard";
        P: Page "PTX XCard";
        Pub: Codeunit "PTX Pub";
    begin
        Start(14, false, Row);
        T.Trap();
        P.Run();
        T.ExtBind.Invoke();
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Check('open;SUB;after;');
    end;

    [Test]
    procedure CardExtProcedure_VarBoundBeforeTrappedRun_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTX XCard";
        P: Page "PTX XCard";
        Pub: Codeunit "PTX Pub";
    begin
        Start(15, false, Row);
        P.ExtHold();
        Pub.Raise('held');
        T.Trap();
        P.Run();
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Check('held;SUB;open;SUB;after;');
    end;

    [Test]
    procedure ListExtOnOpen_RunWithRecordTrapped_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTX XList";
        Pub: Codeunit "PTX Pub";
    begin
        Start(16, true, Row);
        T.Trap();
        Page.Run(Page::"PTX XList", Row);
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Check('open;SUB;after;');
    end;

    [Test]
    procedure ListExtAction_RunWithRecordTrapped_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTX XList";
        Pub: Codeunit "PTX Pub";
    begin
        Start(17, false, Row);
        T.Trap();
        Page.Run(Page::"PTX XList", Row);
        T.ExtBind.Invoke();
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Check('open;SUB;after;');
    end;

    [Test]
    procedure ListExtOnOpen_VarTrappedRun_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTX XList";
        P: Page "PTX XList";
        Pub: Codeunit "PTX Pub";
    begin
        Start(18, true, Row);
        T.Trap();
        P.Run();
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Check('open;SUB;after;');
    end;

    [Test]
    procedure ListExtAction_VarTrappedRun_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTX XList";
        P: Page "PTX XList";
        Pub: Codeunit "PTX Pub";
    begin
        Start(19, false, Row);
        T.Trap();
        P.Run();
        T.ExtBind.Invoke();
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Check('open;SUB;after;');
    end;

    [Test]
    procedure ListExtProcedure_VarBoundBeforeTrappedRun_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTX XList";
        P: Page "PTX XList";
        Pub: Codeunit "PTX Pub";
    begin
        Start(20, false, Row);
        P.ExtHold();
        Pub.Raise('held');
        T.Trap();
        P.Run();
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Check('held;SUB;open;SUB;after;');
    end;

    [Test]
    procedure CardExtOnOpen_ClosedInHelper_EventAfterReturnSkipsSubscriber()
    var
        Pub: Codeunit "PTX Pub";
    begin
        OpenAndCloseCard(21);
        Pub.Raise('returned');
        Check('open;SUB;returned;');
    end;

    local procedure OpenAndCloseCard(Cell: Integer)
    var
        Row: Record "PTH Row";
        T: TestPage "PTX XCard";
        Pub: Codeunit "PTX Pub";
    begin
        Start(Cell, true, Row);
        T.Trap();
        Page.Run(Page::"PTX XCard", Row);
        Pub.Raise('open');
        T.Close();
    end;
}
