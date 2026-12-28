// A manual binding held by a global of a page part (or of a page extension of that part) after a trapped Run, for every
// host page type that PageRunTrappedHeldBindingTypes.al covers, ended by TestPage.Close, by a helper's return and by the
// end of the test method. Cell = host * 1000 + combo * 10 + end (1 Close, 3 helper returns, 4 left open).
// Combo 1..3: the part's global holds the subscriber; 4..6: a global of the part's page extension. Mode: 1 a host
// procedure binds through CurrPage.<part>.Page before the Page variable's Run, 2 the part's OnOpenPage + static
// Page.Run with a record, 3 the part's OnOpenPage + Page variable Run.
// Uses "PTH Row" of PageRunTrappedHeldBinding.al.
// Fixtures used: Assert

codeunit 94185 "PTY Log"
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

codeunit 94186 "PTY Pub"
{
    procedure Raise(Tag: Text)
    var
        Log: Codeunit "PTY Log";
    begin
        Log.Add(Tag);
        OnRaise();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRaise()
    begin
    end;
}

codeunit 94187 "PTY Sub"
{
    EventSubscriberInstance = Manual;

    var
        MyCell: Integer;

    procedure SetCell(NewCell: Integer)
    begin
        MyCell := NewCell;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"PTY Pub", 'OnRaise', '', false, false)]
    local procedure OnRaise()
    var
        Log: Codeunit "PTY Log";
    begin
        if MyCell = Log.CurrCell() then
            Log.Add('SUB');
    end;
}

page 93126 "PTX Held Part"
{
    PageType = ListPart;
    SourceTable = "PTH Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
            }
        }
    }

    var
        Sub: Codeunit "PTY Sub";

    trigger OnOpenPage()
    var
        Flag: Codeunit "PTY Log";
    begin
        if Flag.BindsOnOpen() then
            Hold();
    end;

    procedure Hold()
    var
        Log: Codeunit "PTY Log";
    begin
        Sub.SetCell(Log.CurrCell());
        BindSubscription(Sub);
    end;
}

pageextension 93126 "PTX Held Part Ext" extends "PTX Held Part"
{
    var
        ExtSub: Codeunit "PTY Sub";

    trigger OnOpenPage()
    var
        Flag: Codeunit "PTY Log";
    begin
        if Flag.ExtBindsOnOpen() then
            ExtHold();
    end;

    procedure ExtHold()
    var
        Log: Codeunit "PTY Log";
    begin
        ExtSub.SetCell(Log.CurrCell());
        BindSubscription(ExtSub);
    end;
}

page 93127 "PTX Card Host"
{
    PageType = Card;
    SourceTable = "PTH Row";

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            part(Lines; "PTX Held Part") { ApplicationArea = All; }
        }
    }

    procedure HoldInPart(Ext: Boolean)
    begin
        if Ext then
            CurrPage.Lines.Page.ExtHold()
        else
            CurrPage.Lines.Page.Hold();
    end;
}

page 93128 "PTX List Host"
{
    PageType = List;
    SourceTable = "PTH Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
            }
            part(Lines; "PTX Held Part") { ApplicationArea = All; }
        }
    }

    procedure HoldInPart(Ext: Boolean)
    begin
        if Ext then
            CurrPage.Lines.Page.ExtHold()
        else
            CurrPage.Lines.Page.Hold();
    end;
}

page 93129 "PTX Document Host"
{
    PageType = Document;
    SourceTable = "PTH Row";

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            part(Lines; "PTX Held Part") { ApplicationArea = All; }
        }
    }

    procedure HoldInPart(Ext: Boolean)
    begin
        if Ext then
            CurrPage.Lines.Page.ExtHold()
        else
            CurrPage.Lines.Page.Hold();
    end;
}

page 93130 "PTX ListPlus Host"
{
    PageType = ListPlus;
    SourceTable = "PTH Row";

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            part(Lines; "PTX Held Part") { ApplicationArea = All; }
        }
    }

    procedure HoldInPart(Ext: Boolean)
    begin
        if Ext then
            CurrPage.Lines.Page.ExtHold()
        else
            CurrPage.Lines.Page.Hold();
    end;
}

page 93131 "PTX Worksheet Host"
{
    PageType = Worksheet;
    SourceTable = "PTH Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(IdCtl; Rec.Id) { ApplicationArea = All; }
            }
            part(Lines; "PTX Held Part") { ApplicationArea = All; }
        }
    }

    procedure HoldInPart(Ext: Boolean)
    begin
        if Ext then
            CurrPage.Lines.Page.ExtHold()
        else
            CurrPage.Lines.Page.Hold();
    end;
}

page 93132 "PTX Navigate Host"
{
    PageType = NavigatePage;
    SourceTable = "PTH Row";

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            part(Lines; "PTX Held Part") { ApplicationArea = All; }
        }
    }

    procedure HoldInPart(Ext: Boolean)
    begin
        if Ext then
            CurrPage.Lines.Page.ExtHold()
        else
            CurrPage.Lines.Page.Hold();
    end;
}

page 93133 "PTX StdDialog Host"
{
    PageType = StandardDialog;
    SourceTable = "PTH Row";

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            part(Lines; "PTX Held Part") { ApplicationArea = All; }
        }
    }

    procedure HoldInPart(Ext: Boolean)
    begin
        if Ext then
            CurrPage.Lines.Page.ExtHold()
        else
            CurrPage.Lines.Page.Hold();
    end;
}

page 93134 "PTX Confirm Host"
{
    PageType = ConfirmationDialog;
    SourceTable = "PTH Row";

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            part(Lines; "PTX Held Part") { ApplicationArea = All; }
        }
    }

    procedure HoldInPart(Ext: Boolean)
    begin
        if Ext then
            CurrPage.Lines.Page.ExtHold()
        else
            CurrPage.Lines.Page.Hold();
    end;
}

page 93135 "PTX Held CardPart"
{
    PageType = CardPart;
    SourceTable = "PTH Row";

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
        }
    }

    var
        Sub: Codeunit "PTY Sub";

    trigger OnOpenPage()
    var
        Flag: Codeunit "PTY Log";
    begin
        if Flag.BindsOnOpen() then
            Hold();
    end;

    procedure Hold()
    var
        Log: Codeunit "PTY Log";
    begin
        Sub.SetCell(Log.CurrCell());
        BindSubscription(Sub);
    end;
}

pageextension 93127 "PTX Held CardPart Ext" extends "PTX Held CardPart"
{
    var
        ExtSub: Codeunit "PTY Sub";

    trigger OnOpenPage()
    var
        Flag: Codeunit "PTY Log";
    begin
        if Flag.ExtBindsOnOpen() then
            ExtHold();
    end;

    procedure ExtHold()
    var
        Log: Codeunit "PTY Log";
    begin
        ExtSub.SetCell(Log.CurrCell());
        BindSubscription(ExtSub);
    end;
}

page 93136 "PTX CardPart Host"
{
    PageType = Card;
    SourceTable = "PTH Row";

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            part(Lines; "PTX Held CardPart") { ApplicationArea = All; }
        }
    }

    procedure HoldInPart(Ext: Boolean)
    begin
        if Ext then
            CurrPage.Lines.Page.ExtHold()
        else
            CurrPage.Lines.Page.Hold();
    end;
}

codeunit 94184 "PTX Held Part Binding Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    // Sets up one cell: the log, what binds on open, and the row the pages show.
    local procedure Start(Cell: Integer; var Row: Record "PTH Row")
    var
        Log: Codeunit "PTY Log";
    begin
        Log.Start(Cell);
        Log.SetBindsOnOpen((Mode(Cell) > 1) and not Ext(Cell));
        if (Mode(Cell) > 1) and Ext(Cell) then
            Log.SetExtBindsOnOpen();
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
    end;

    local procedure Mode(Cell: Integer): Integer
    begin
        exit((((Cell mod 1000) div 10) - 1) mod 3 + 1);
    end;

    local procedure Ext(Cell: Integer): Boolean
    begin
        exit((Cell mod 1000) div 10 > 3);
    end;

    local procedure Check(Cell: Integer; Expected: Text)
    var
        Log: Codeunit "PTY Log";
    begin
        Assert.AreEqual(Expected, Log.Get(), 'events and subscriber hits of cell ' + Format(Cell, 0, 9));
    end;

    // A later test raises the event again for every cell of one host type: no subscriber of them is still bound.
    local procedure CheckNoneBound(Host: Integer)
    var
        Log: Codeunit "PTY Log";
        Pub: Codeunit "PTY Pub";
        Combo: Integer;
        EndNo: Integer;
    begin
        for Combo := 1 to 6 do
            for EndNo := 1 to 4 do
                if EndNo <> 2 then begin
                    Log.Start(Host * 1000 + Combo * 10 + EndNo);
                    Pub.Raise('next');
                    Check(Host * 1000 + Combo * 10 + EndNo, 'next;');
                end;
    end;

    local procedure OpenCard(Cell: Integer; var P: Page "PTX Card Host"; var T: TestPage "PTX Card Host")
    var
        Row: Record "PTH Row";
    begin
        Start(Cell, Row);
        if Mode(Cell) = 1 then
            P.HoldInPart(Ext(Cell));
        T.Trap();
        if Mode(Cell) = 2 then
            Page.Run(Page::"PTX Card Host", Row)
        else
            P.Run();
    end;

    local procedure CloseCard(Cell: Integer)
    var
        P: Page "PTX Card Host";
        T: TestPage "PTX Card Host";
        Pub: Codeunit "PTY Pub";
    begin
        OpenCard(Cell, P, T);
        Pub.Raise('open');
        T.Close();
        Pub.Raise('ended');
        Check(Cell, 'open;SUB;ended;');
    end;

    local procedure LeaveCard(Cell: Integer)
    var
        P: Page "PTX Card Host";
        T: TestPage "PTX Card Host";
        Pub: Codeunit "PTY Pub";
    begin
        OpenCard(Cell, P, T);
        Pub.Raise('open');
    end;

    local procedure StayCard(Cell: Integer; var P: Page "PTX Card Host"; var T: TestPage "PTX Card Host")
    var
        Pub: Codeunit "PTY Pub";
    begin
        OpenCard(Cell, P, T);
        Pub.Raise('open');
        Check(Cell, 'open;SUB;');
    end;

    [Test]
    procedure Card_PartBinding_CloseAndHelperReturnEndIt()
    var
        Pub: Codeunit "PTY Pub";
        Combo: Integer;
    begin
        for Combo := 1 to 6 do begin
            CloseCard(1001 + Combo * 10);
            LeaveCard(1003 + Combo * 10);
            Pub.Raise('ended');
            Check(1003 + Combo * 10, 'open;SUB;ended;');
        end;
    end;

    [Test]
    procedure Card_PartBinding_LeftOpenAtTestEnd()
    var
        P1, P2, P3, P4, P5, P6 : Page "PTX Card Host";
        T1, T2, T3, T4, T5, T6 : TestPage "PTX Card Host";
    begin
        StayCard(1014, P1, T1);
        StayCard(1024, P2, T2);
        StayCard(1034, P3, T3);
        StayCard(1044, P4, T4);
        StayCard(1054, P5, T5);
        StayCard(1064, P6, T6);
    end;

    [Test]
    procedure Card_PartBinding_NotSeenByTheNextTest()
    begin
        CheckNoneBound(1);
    end;

    local procedure OpenList(Cell: Integer; var P: Page "PTX List Host"; var T: TestPage "PTX List Host")
    var
        Row: Record "PTH Row";
    begin
        Start(Cell, Row);
        if Mode(Cell) = 1 then
            P.HoldInPart(Ext(Cell));
        T.Trap();
        if Mode(Cell) = 2 then
            Page.Run(Page::"PTX List Host", Row)
        else
            P.Run();
    end;

    local procedure CloseList(Cell: Integer)
    var
        P: Page "PTX List Host";
        T: TestPage "PTX List Host";
        Pub: Codeunit "PTY Pub";
    begin
        OpenList(Cell, P, T);
        Pub.Raise('open');
        T.Close();
        Pub.Raise('ended');
        Check(Cell, 'open;SUB;ended;');
    end;

    local procedure LeaveList(Cell: Integer)
    var
        P: Page "PTX List Host";
        T: TestPage "PTX List Host";
        Pub: Codeunit "PTY Pub";
    begin
        OpenList(Cell, P, T);
        Pub.Raise('open');
    end;

    local procedure StayList(Cell: Integer; var P: Page "PTX List Host"; var T: TestPage "PTX List Host")
    var
        Pub: Codeunit "PTY Pub";
    begin
        OpenList(Cell, P, T);
        Pub.Raise('open');
        Check(Cell, 'open;SUB;');
    end;

    [Test]
    procedure List_PartBinding_CloseAndHelperReturnEndIt()
    var
        Pub: Codeunit "PTY Pub";
        Combo: Integer;
    begin
        for Combo := 1 to 6 do begin
            CloseList(2001 + Combo * 10);
            LeaveList(2003 + Combo * 10);
            Pub.Raise('ended');
            Check(2003 + Combo * 10, 'open;SUB;ended;');
        end;
    end;

    [Test]
    procedure List_PartBinding_LeftOpenAtTestEnd()
    var
        P1, P2, P3, P4, P5, P6 : Page "PTX List Host";
        T1, T2, T3, T4, T5, T6 : TestPage "PTX List Host";
    begin
        StayList(2014, P1, T1);
        StayList(2024, P2, T2);
        StayList(2034, P3, T3);
        StayList(2044, P4, T4);
        StayList(2054, P5, T5);
        StayList(2064, P6, T6);
    end;

    [Test]
    procedure List_PartBinding_NotSeenByTheNextTest()
    begin
        CheckNoneBound(2);
    end;

    local procedure OpenDocument(Cell: Integer; var P: Page "PTX Document Host"; var T: TestPage "PTX Document Host")
    var
        Row: Record "PTH Row";
    begin
        Start(Cell, Row);
        if Mode(Cell) = 1 then
            P.HoldInPart(Ext(Cell));
        T.Trap();
        if Mode(Cell) = 2 then
            Page.Run(Page::"PTX Document Host", Row)
        else
            P.Run();
    end;

    local procedure CloseDocument(Cell: Integer)
    var
        P: Page "PTX Document Host";
        T: TestPage "PTX Document Host";
        Pub: Codeunit "PTY Pub";
    begin
        OpenDocument(Cell, P, T);
        Pub.Raise('open');
        T.Close();
        Pub.Raise('ended');
        Check(Cell, 'open;SUB;ended;');
    end;

    local procedure LeaveDocument(Cell: Integer)
    var
        P: Page "PTX Document Host";
        T: TestPage "PTX Document Host";
        Pub: Codeunit "PTY Pub";
    begin
        OpenDocument(Cell, P, T);
        Pub.Raise('open');
    end;

    local procedure StayDocument(Cell: Integer; var P: Page "PTX Document Host"; var T: TestPage "PTX Document Host")
    var
        Pub: Codeunit "PTY Pub";
    begin
        OpenDocument(Cell, P, T);
        Pub.Raise('open');
        Check(Cell, 'open;SUB;');
    end;

    [Test]
    procedure Document_PartBinding_CloseAndHelperReturnEndIt()
    var
        Pub: Codeunit "PTY Pub";
        Combo: Integer;
    begin
        for Combo := 1 to 6 do begin
            CloseDocument(3001 + Combo * 10);
            LeaveDocument(3003 + Combo * 10);
            Pub.Raise('ended');
            Check(3003 + Combo * 10, 'open;SUB;ended;');
        end;
    end;

    [Test]
    procedure Document_PartBinding_LeftOpenAtTestEnd()
    var
        P1, P2, P3, P4, P5, P6 : Page "PTX Document Host";
        T1, T2, T3, T4, T5, T6 : TestPage "PTX Document Host";
    begin
        StayDocument(3014, P1, T1);
        StayDocument(3024, P2, T2);
        StayDocument(3034, P3, T3);
        StayDocument(3044, P4, T4);
        StayDocument(3054, P5, T5);
        StayDocument(3064, P6, T6);
    end;

    [Test]
    procedure Document_PartBinding_NotSeenByTheNextTest()
    begin
        CheckNoneBound(3);
    end;

    local procedure OpenListPlus(Cell: Integer; var P: Page "PTX ListPlus Host"; var T: TestPage "PTX ListPlus Host")
    var
        Row: Record "PTH Row";
    begin
        Start(Cell, Row);
        if Mode(Cell) = 1 then
            P.HoldInPart(Ext(Cell));
        T.Trap();
        if Mode(Cell) = 2 then
            Page.Run(Page::"PTX ListPlus Host", Row)
        else
            P.Run();
    end;

    local procedure CloseListPlus(Cell: Integer)
    var
        P: Page "PTX ListPlus Host";
        T: TestPage "PTX ListPlus Host";
        Pub: Codeunit "PTY Pub";
    begin
        OpenListPlus(Cell, P, T);
        Pub.Raise('open');
        T.Close();
        Pub.Raise('ended');
        Check(Cell, 'open;SUB;ended;');
    end;

    local procedure LeaveListPlus(Cell: Integer)
    var
        P: Page "PTX ListPlus Host";
        T: TestPage "PTX ListPlus Host";
        Pub: Codeunit "PTY Pub";
    begin
        OpenListPlus(Cell, P, T);
        Pub.Raise('open');
    end;

    local procedure StayListPlus(Cell: Integer; var P: Page "PTX ListPlus Host"; var T: TestPage "PTX ListPlus Host")
    var
        Pub: Codeunit "PTY Pub";
    begin
        OpenListPlus(Cell, P, T);
        Pub.Raise('open');
        Check(Cell, 'open;SUB;');
    end;

    [Test]
    procedure ListPlus_PartBinding_CloseAndHelperReturnEndIt()
    var
        Pub: Codeunit "PTY Pub";
        Combo: Integer;
    begin
        for Combo := 1 to 6 do begin
            CloseListPlus(4001 + Combo * 10);
            LeaveListPlus(4003 + Combo * 10);
            Pub.Raise('ended');
            Check(4003 + Combo * 10, 'open;SUB;ended;');
        end;
    end;

    [Test]
    procedure ListPlus_PartBinding_LeftOpenAtTestEnd()
    var
        P1, P2, P3, P4, P5, P6 : Page "PTX ListPlus Host";
        T1, T2, T3, T4, T5, T6 : TestPage "PTX ListPlus Host";
    begin
        StayListPlus(4014, P1, T1);
        StayListPlus(4024, P2, T2);
        StayListPlus(4034, P3, T3);
        StayListPlus(4044, P4, T4);
        StayListPlus(4054, P5, T5);
        StayListPlus(4064, P6, T6);
    end;

    [Test]
    procedure ListPlus_PartBinding_NotSeenByTheNextTest()
    begin
        CheckNoneBound(4);
    end;

    local procedure OpenWorksheet(Cell: Integer; var P: Page "PTX Worksheet Host"; var T: TestPage "PTX Worksheet Host")
    var
        Row: Record "PTH Row";
    begin
        Start(Cell, Row);
        if Mode(Cell) = 1 then
            P.HoldInPart(Ext(Cell));
        T.Trap();
        if Mode(Cell) = 2 then
            Page.Run(Page::"PTX Worksheet Host", Row)
        else
            P.Run();
    end;

    local procedure CloseWorksheet(Cell: Integer)
    var
        P: Page "PTX Worksheet Host";
        T: TestPage "PTX Worksheet Host";
        Pub: Codeunit "PTY Pub";
    begin
        OpenWorksheet(Cell, P, T);
        Pub.Raise('open');
        T.Close();
        Pub.Raise('ended');
        Check(Cell, 'open;SUB;ended;');
    end;

    local procedure LeaveWorksheet(Cell: Integer)
    var
        P: Page "PTX Worksheet Host";
        T: TestPage "PTX Worksheet Host";
        Pub: Codeunit "PTY Pub";
    begin
        OpenWorksheet(Cell, P, T);
        Pub.Raise('open');
    end;

    local procedure StayWorksheet(Cell: Integer; var P: Page "PTX Worksheet Host"; var T: TestPage "PTX Worksheet Host")
    var
        Pub: Codeunit "PTY Pub";
    begin
        OpenWorksheet(Cell, P, T);
        Pub.Raise('open');
        Check(Cell, 'open;SUB;');
    end;

    [Test]
    procedure Worksheet_PartBinding_CloseAndHelperReturnEndIt()
    var
        Pub: Codeunit "PTY Pub";
        Combo: Integer;
    begin
        for Combo := 1 to 6 do begin
            CloseWorksheet(5001 + Combo * 10);
            LeaveWorksheet(5003 + Combo * 10);
            Pub.Raise('ended');
            Check(5003 + Combo * 10, 'open;SUB;ended;');
        end;
    end;

    [Test]
    procedure Worksheet_PartBinding_LeftOpenAtTestEnd()
    var
        P1, P2, P3, P4, P5, P6 : Page "PTX Worksheet Host";
        T1, T2, T3, T4, T5, T6 : TestPage "PTX Worksheet Host";
    begin
        StayWorksheet(5014, P1, T1);
        StayWorksheet(5024, P2, T2);
        StayWorksheet(5034, P3, T3);
        StayWorksheet(5044, P4, T4);
        StayWorksheet(5054, P5, T5);
        StayWorksheet(5064, P6, T6);
    end;

    [Test]
    procedure Worksheet_PartBinding_NotSeenByTheNextTest()
    begin
        CheckNoneBound(5);
    end;

    local procedure OpenNavigate(Cell: Integer; var P: Page "PTX Navigate Host"; var T: TestPage "PTX Navigate Host")
    var
        Row: Record "PTH Row";
    begin
        Start(Cell, Row);
        if Mode(Cell) = 1 then
            P.HoldInPart(Ext(Cell));
        T.Trap();
        if Mode(Cell) = 2 then
            Page.Run(Page::"PTX Navigate Host", Row)
        else
            P.Run();
    end;

    local procedure CloseNavigate(Cell: Integer)
    var
        P: Page "PTX Navigate Host";
        T: TestPage "PTX Navigate Host";
        Pub: Codeunit "PTY Pub";
    begin
        OpenNavigate(Cell, P, T);
        Pub.Raise('open');
        T.Close();
        Pub.Raise('ended');
        Check(Cell, 'open;SUB;ended;');
    end;

    local procedure LeaveNavigate(Cell: Integer)
    var
        P: Page "PTX Navigate Host";
        T: TestPage "PTX Navigate Host";
        Pub: Codeunit "PTY Pub";
    begin
        OpenNavigate(Cell, P, T);
        Pub.Raise('open');
    end;

    local procedure StayNavigate(Cell: Integer; var P: Page "PTX Navigate Host"; var T: TestPage "PTX Navigate Host")
    var
        Pub: Codeunit "PTY Pub";
    begin
        OpenNavigate(Cell, P, T);
        Pub.Raise('open');
        Check(Cell, 'open;SUB;');
    end;

    [Test]
    procedure NavigatePage_PartBinding_CloseAndHelperReturnEndIt()
    var
        Pub: Codeunit "PTY Pub";
        Combo: Integer;
    begin
        for Combo := 1 to 6 do begin
            CloseNavigate(6001 + Combo * 10);
            LeaveNavigate(6003 + Combo * 10);
            Pub.Raise('ended');
            Check(6003 + Combo * 10, 'open;SUB;ended;');
        end;
    end;

    [Test]
    procedure NavigatePage_PartBinding_LeftOpenAtTestEnd()
    var
        P1, P2, P3, P4, P5, P6 : Page "PTX Navigate Host";
        T1, T2, T3, T4, T5, T6 : TestPage "PTX Navigate Host";
    begin
        StayNavigate(6014, P1, T1);
        StayNavigate(6024, P2, T2);
        StayNavigate(6034, P3, T3);
        StayNavigate(6044, P4, T4);
        StayNavigate(6054, P5, T5);
        StayNavigate(6064, P6, T6);
    end;

    [Test]
    procedure NavigatePage_PartBinding_NotSeenByTheNextTest()
    begin
        CheckNoneBound(6);
    end;

    local procedure OpenStdDialog(Cell: Integer; var P: Page "PTX StdDialog Host"; var T: TestPage "PTX StdDialog Host")
    var
        Row: Record "PTH Row";
    begin
        Start(Cell, Row);
        if Mode(Cell) = 1 then
            P.HoldInPart(Ext(Cell));
        T.Trap();
        if Mode(Cell) = 2 then
            Page.Run(Page::"PTX StdDialog Host", Row)
        else
            P.Run();
    end;

    local procedure CloseStdDialog(Cell: Integer)
    var
        P: Page "PTX StdDialog Host";
        T: TestPage "PTX StdDialog Host";
        Pub: Codeunit "PTY Pub";
    begin
        OpenStdDialog(Cell, P, T);
        Pub.Raise('open');
        T.Close();
        Pub.Raise('ended');
        Check(Cell, 'open;SUB;ended;');
    end;

    local procedure LeaveStdDialog(Cell: Integer)
    var
        P: Page "PTX StdDialog Host";
        T: TestPage "PTX StdDialog Host";
        Pub: Codeunit "PTY Pub";
    begin
        OpenStdDialog(Cell, P, T);
        Pub.Raise('open');
    end;

    local procedure StayStdDialog(Cell: Integer; var P: Page "PTX StdDialog Host"; var T: TestPage "PTX StdDialog Host")
    var
        Pub: Codeunit "PTY Pub";
    begin
        OpenStdDialog(Cell, P, T);
        Pub.Raise('open');
        Check(Cell, 'open;SUB;');
    end;

    [Test]
    procedure StandardDialog_PartBinding_CloseAndHelperReturnEndIt()
    var
        Pub: Codeunit "PTY Pub";
        Combo: Integer;
    begin
        for Combo := 1 to 6 do begin
            CloseStdDialog(7001 + Combo * 10);
            LeaveStdDialog(7003 + Combo * 10);
            Pub.Raise('ended');
            Check(7003 + Combo * 10, 'open;SUB;ended;');
        end;
    end;

    [Test]
    procedure StandardDialog_PartBinding_LeftOpenAtTestEnd()
    var
        P1, P2, P3, P4, P5, P6 : Page "PTX StdDialog Host";
        T1, T2, T3, T4, T5, T6 : TestPage "PTX StdDialog Host";
    begin
        StayStdDialog(7014, P1, T1);
        StayStdDialog(7024, P2, T2);
        StayStdDialog(7034, P3, T3);
        StayStdDialog(7044, P4, T4);
        StayStdDialog(7054, P5, T5);
        StayStdDialog(7064, P6, T6);
    end;

    [Test]
    procedure StandardDialog_PartBinding_NotSeenByTheNextTest()
    begin
        CheckNoneBound(7);
    end;

    local procedure OpenConfirm(Cell: Integer; var P: Page "PTX Confirm Host"; var T: TestPage "PTX Confirm Host")
    var
        Row: Record "PTH Row";
    begin
        Start(Cell, Row);
        if Mode(Cell) = 1 then
            P.HoldInPart(Ext(Cell));
        T.Trap();
        if Mode(Cell) = 2 then
            Page.Run(Page::"PTX Confirm Host", Row)
        else
            P.Run();
    end;

    local procedure CloseConfirm(Cell: Integer)
    var
        P: Page "PTX Confirm Host";
        T: TestPage "PTX Confirm Host";
        Pub: Codeunit "PTY Pub";
    begin
        OpenConfirm(Cell, P, T);
        Pub.Raise('open');
        T.Close();
        Pub.Raise('ended');
        Check(Cell, 'open;SUB;ended;');
    end;

    local procedure LeaveConfirm(Cell: Integer)
    var
        P: Page "PTX Confirm Host";
        T: TestPage "PTX Confirm Host";
        Pub: Codeunit "PTY Pub";
    begin
        OpenConfirm(Cell, P, T);
        Pub.Raise('open');
    end;

    local procedure StayConfirm(Cell: Integer; var P: Page "PTX Confirm Host"; var T: TestPage "PTX Confirm Host")
    var
        Pub: Codeunit "PTY Pub";
    begin
        OpenConfirm(Cell, P, T);
        Pub.Raise('open');
        Check(Cell, 'open;SUB;');
    end;

    [Test]
    procedure ConfirmationDialog_PartBinding_CloseAndHelperReturnEndIt()
    var
        Pub: Codeunit "PTY Pub";
        Combo: Integer;
    begin
        for Combo := 1 to 6 do begin
            CloseConfirm(8001 + Combo * 10);
            LeaveConfirm(8003 + Combo * 10);
            Pub.Raise('ended');
            Check(8003 + Combo * 10, 'open;SUB;ended;');
        end;
    end;

    [Test]
    procedure ConfirmationDialog_PartBinding_LeftOpenAtTestEnd()
    var
        P1, P2, P3, P4, P5, P6 : Page "PTX Confirm Host";
        T1, T2, T3, T4, T5, T6 : TestPage "PTX Confirm Host";
    begin
        StayConfirm(8014, P1, T1);
        StayConfirm(8024, P2, T2);
        StayConfirm(8034, P3, T3);
        StayConfirm(8044, P4, T4);
        StayConfirm(8054, P5, T5);
        StayConfirm(8064, P6, T6);
    end;

    [Test]
    procedure ConfirmationDialog_PartBinding_NotSeenByTheNextTest()
    begin
        CheckNoneBound(8);
    end;

    local procedure OpenCardPart(Cell: Integer; var P: Page "PTX CardPart Host"; var T: TestPage "PTX CardPart Host")
    var
        Row: Record "PTH Row";
    begin
        Start(Cell, Row);
        if Mode(Cell) = 1 then
            P.HoldInPart(Ext(Cell));
        T.Trap();
        if Mode(Cell) = 2 then
            Page.Run(Page::"PTX CardPart Host", Row)
        else
            P.Run();
    end;

    local procedure CloseCardPart(Cell: Integer)
    var
        P: Page "PTX CardPart Host";
        T: TestPage "PTX CardPart Host";
        Pub: Codeunit "PTY Pub";
    begin
        OpenCardPart(Cell, P, T);
        Pub.Raise('open');
        T.Close();
        Pub.Raise('ended');
        Check(Cell, 'open;SUB;ended;');
    end;

    local procedure LeaveCardPart(Cell: Integer)
    var
        P: Page "PTX CardPart Host";
        T: TestPage "PTX CardPart Host";
        Pub: Codeunit "PTY Pub";
    begin
        OpenCardPart(Cell, P, T);
        Pub.Raise('open');
    end;

    local procedure StayCardPart(Cell: Integer; var P: Page "PTX CardPart Host"; var T: TestPage "PTX CardPart Host")
    var
        Pub: Codeunit "PTY Pub";
    begin
        OpenCardPart(Cell, P, T);
        Pub.Raise('open');
        Check(Cell, 'open;SUB;');
    end;

    [Test]
    procedure CardPart_PartBinding_CloseAndHelperReturnEndIt()
    var
        Pub: Codeunit "PTY Pub";
        Combo: Integer;
    begin
        for Combo := 1 to 6 do begin
            CloseCardPart(9001 + Combo * 10);
            LeaveCardPart(9003 + Combo * 10);
            Pub.Raise('ended');
            Check(9003 + Combo * 10, 'open;SUB;ended;');
        end;
    end;

    [Test]
    procedure CardPart_PartBinding_LeftOpenAtTestEnd()
    var
        P1, P2, P3, P4, P5, P6 : Page "PTX CardPart Host";
        T1, T2, T3, T4, T5, T6 : TestPage "PTX CardPart Host";
    begin
        StayCardPart(9014, P1, T1);
        StayCardPart(9024, P2, T2);
        StayCardPart(9034, P3, T3);
        StayCardPart(9044, P4, T4);
        StayCardPart(9054, P5, T5);
        StayCardPart(9064, P6, T6);
    end;

    [Test]
    procedure CardPart_PartBinding_NotSeenByTheNextTest()
    begin
        CheckNoneBound(9);
    end;
}
