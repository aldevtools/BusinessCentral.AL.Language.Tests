// The same end of a page-held manual binding at the TestPage's close for more page types, and for a subscriber held in a
// global of a page extension. Each cell records the raised events and whether its own subscriber received them.
// Uses "PTH Row" of PageRunTrappedHeldBinding.al.
// Fixtures used: Assert

codeunit 94180 "PTX Log"
{
    SingleInstance = true;

    var
        OpenBinds: Boolean;
        ExtOpenBinds: Boolean;
        Cell: Integer;
        Hits: Text;

    procedure Start(NewCell: Integer)
    begin
        Cell := NewCell;
        Hits := '';
        ExtOpenBinds := false;
    end;

    // For the pages whose base OnOpenPage binds too: only the page extension binds.
    procedure SetExtBindsOnOpen()
    begin
        ExtOpenBinds := true;
    end;

    procedure ExtBindsOnOpen(): Boolean
    begin
        exit(ExtOpenBinds);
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

page 93125 "PTX Navigate"
{
    PageType = NavigatePage;
    SourceTable = "PTH Row";

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
        }
    }
}

pageextension 93120 "PTX Document Ext" extends "PTX Document"
{
    var
        ExtSub: Codeunit "PTX Sub";

    trigger OnOpenPage()
    var
        Flag: Codeunit "PTX Log";
    begin
        if Flag.ExtBindsOnOpen() then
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

pageextension 93121 "PTX ListPlus Ext" extends "PTX ListPlus"
{
    var
        ExtSub: Codeunit "PTX Sub";

    trigger OnOpenPage()
    var
        Flag: Codeunit "PTX Log";
    begin
        if Flag.ExtBindsOnOpen() then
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

pageextension 93122 "PTX Worksheet Ext" extends "PTX Worksheet"
{
    var
        ExtSub: Codeunit "PTX Sub";

    trigger OnOpenPage()
    var
        Flag: Codeunit "PTX Log";
    begin
        if Flag.ExtBindsOnOpen() then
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

pageextension 93123 "PTX StandardDialog Ext" extends "PTX StandardDialog"
{
    var
        ExtSub: Codeunit "PTX Sub";

    trigger OnOpenPage()
    var
        Flag: Codeunit "PTX Log";
    begin
        if Flag.ExtBindsOnOpen() then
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

pageextension 93124 "PTX ConfirmationDialog Ext" extends "PTX ConfirmationDialog"
{
    var
        ExtSub: Codeunit "PTX Sub";

    trigger OnOpenPage()
    var
        Flag: Codeunit "PTX Log";
    begin
        if Flag.ExtBindsOnOpen() then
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

pageextension 93125 "PTX Navigate Ext" extends "PTX Navigate"
{
    var
        ExtSub: Codeunit "PTX Sub";

    trigger OnOpenPage()
    var
        Flag: Codeunit "PTX Log";
    begin
        if Flag.ExtBindsOnOpen() then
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

    [Test]
    procedure Document_ExtOnOpen_RunWithRecordTrapped_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        Log: Codeunit "PTX Log";
        T: TestPage "PTX Document";
        Pub: Codeunit "PTX Pub";
    begin
        Start(22, false, Row);
        Log.SetExtBindsOnOpen();
        T.Trap();
        Page.Run(Page::"PTX Document", Row);
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Check('open;SUB;after;');
    end;

    [Test]
    procedure Document_ExtProcedure_VarBoundBeforeTrappedRun_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTX Document";
        P: Page "PTX Document";
        Pub: Codeunit "PTX Pub";
    begin
        Start(23, false, Row);
        P.ExtHold();
        T.Trap();
        P.Run();
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Check('open;SUB;after;');
    end;

    [Test]
    procedure ListPlus_ExtOnOpen_RunWithRecordTrapped_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        Log: Codeunit "PTX Log";
        T: TestPage "PTX ListPlus";
        Pub: Codeunit "PTX Pub";
    begin
        Start(24, false, Row);
        Log.SetExtBindsOnOpen();
        T.Trap();
        Page.Run(Page::"PTX ListPlus", Row);
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Check('open;SUB;after;');
    end;

    [Test]
    procedure ListPlus_ExtProcedure_VarBoundBeforeTrappedRun_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTX ListPlus";
        P: Page "PTX ListPlus";
        Pub: Codeunit "PTX Pub";
    begin
        Start(25, false, Row);
        P.ExtHold();
        T.Trap();
        P.Run();
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Check('open;SUB;after;');
    end;

    [Test]
    procedure Worksheet_ExtOnOpen_RunWithRecordTrapped_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        Log: Codeunit "PTX Log";
        T: TestPage "PTX Worksheet";
        Pub: Codeunit "PTX Pub";
    begin
        Start(26, false, Row);
        Log.SetExtBindsOnOpen();
        T.Trap();
        Page.Run(Page::"PTX Worksheet", Row);
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Check('open;SUB;after;');
    end;

    [Test]
    procedure Worksheet_ExtProcedure_VarBoundBeforeTrappedRun_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTX Worksheet";
        P: Page "PTX Worksheet";
        Pub: Codeunit "PTX Pub";
    begin
        Start(27, false, Row);
        P.ExtHold();
        T.Trap();
        P.Run();
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Check('open;SUB;after;');
    end;

    [Test]
    procedure StandardDialog_ExtOnOpen_RunWithRecordTrapped_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        Log: Codeunit "PTX Log";
        T: TestPage "PTX StandardDialog";
        Pub: Codeunit "PTX Pub";
    begin
        Start(28, false, Row);
        Log.SetExtBindsOnOpen();
        T.Trap();
        Page.Run(Page::"PTX StandardDialog", Row);
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Check('open;SUB;after;');
    end;

    [Test]
    procedure StandardDialog_ExtProcedure_VarBoundBeforeTrappedRun_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTX StandardDialog";
        P: Page "PTX StandardDialog";
        Pub: Codeunit "PTX Pub";
    begin
        Start(29, false, Row);
        P.ExtHold();
        T.Trap();
        P.Run();
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Check('open;SUB;after;');
    end;

    [Test]
    procedure ConfirmationDialog_ExtOnOpen_RunWithRecordTrapped_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        Log: Codeunit "PTX Log";
        T: TestPage "PTX ConfirmationDialog";
        Pub: Codeunit "PTX Pub";
    begin
        Start(30, false, Row);
        Log.SetExtBindsOnOpen();
        T.Trap();
        Page.Run(Page::"PTX ConfirmationDialog", Row);
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Check('open;SUB;after;');
    end;

    [Test]
    procedure ConfirmationDialog_ExtProcedure_VarBoundBeforeTrappedRun_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTX ConfirmationDialog";
        P: Page "PTX ConfirmationDialog";
        Pub: Codeunit "PTX Pub";
    begin
        Start(31, false, Row);
        P.ExtHold();
        T.Trap();
        P.Run();
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Check('open;SUB;after;');
    end;

    [Test]
    procedure NavigatePage_ExtOnOpen_RunWithRecordTrapped_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        Log: Codeunit "PTX Log";
        T: TestPage "PTX Navigate";
        Pub: Codeunit "PTX Pub";
    begin
        Start(32, false, Row);
        Log.SetExtBindsOnOpen();
        T.Trap();
        Page.Run(Page::"PTX Navigate", Row);
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Check('open;SUB;after;');
    end;

    [Test]
    procedure NavigatePage_ExtProcedure_VarBoundBeforeTrappedRun_CloseEndsBinding()
    var
        Row: Record "PTH Row";
        T: TestPage "PTX Navigate";
        P: Page "PTX Navigate";
        Pub: Codeunit "PTX Pub";
    begin
        Start(33, false, Row);
        P.ExtHold();
        T.Trap();
        P.Run();
        Pub.Raise('open');
        T.Close();
        Pub.Raise('after');
        Check('open;SUB;after;');
    end;

    [Test]
    procedure Document_HelperReturnsWithTrappedPageOpen_EndsBinding()
    var
        Pub: Codeunit "PTX Pub";
    begin
        LeaveDocumentOpen(34);
        Pub.Raise('returned');
        Check('open;SUB;returned;');
    end;

    local procedure LeaveDocumentOpen(Cell: Integer)
    var
        Row: Record "PTH Row";
        T: TestPage "PTX Document";
        Pub: Codeunit "PTX Pub";
    begin
        Start(Cell, true, Row);
        T.Trap();
        Page.Run(Page::"PTX Document", Row);
        Pub.Raise('open');
    end;

    [Test]
    procedure Document_HelperReturnsWithTrappedVarPageOpen_EndsBinding()
    var
        Pub: Codeunit "PTX Pub";
    begin
        LeaveDocumentVarOpen(35);
        Pub.Raise('returned');
        Check('open;SUB;returned;');
    end;

    local procedure LeaveDocumentVarOpen(Cell: Integer)
    var
        Row: Record "PTH Row";
        T: TestPage "PTX Document";
        P: Page "PTX Document";
        Pub: Codeunit "PTX Pub";
    begin
        Start(Cell, false, Row);
        P.Hold();
        T.Trap();
        P.Run();
        Pub.Raise('open');
    end;

    // The next two tests run in this order: the first leaves its trapped page open when it ends.
    [Test]
    procedure Document_TestEndsWithTrappedPageOpen_A_BindsWhileOpen()
    var
        Row: Record "PTH Row";
        T: TestPage "PTX Document";
        Pub: Codeunit "PTX Pub";
    begin
        Start(36, true, Row);
        T.Trap();
        Page.Run(Page::"PTX Document", Row);
        Pub.Raise('open');
        Check('open;SUB;');
    end;

    [Test]
    procedure Document_TestEndsWithTrappedPageOpen_B_NextTestHasNoBinding()
    var
        Row: Record "PTH Row";
        Pub: Codeunit "PTX Pub";
    begin
        Start(36, false, Row);
        Pub.Raise('next');
        Check('next;');
    end;
}
