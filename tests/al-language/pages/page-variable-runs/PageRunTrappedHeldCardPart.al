// A manual binding held by a global of a CardPart (or of its page extension) after a trapped Run, for every host page type
// that PageRunTrappedHeldPartBinding.al covers with a ListPart. Each host shows two CardParts: "PTZ Held CardPart" in the
// content area and "PTZ Fact CardPart" in the FactBoxes area.
// Cell = host * 1000 + combo * 10 + end (1 TestPage.Close, 3 a helper returns with the page open, 4 left open at the end of
// the test method). Combo 1..6: the content part, 7..12: the FactBoxes part; of each six the first three bind in the part's
// global, the last three in a global of its page extension. Of each three: a host procedure binds through
// CurrPage.<part>.Page before the Page variable's Run; the part's OnOpenPage + static Page.Run with a record; the part's
// OnOpenPage + Page variable Run.
// Uses "PTH Row" of PageRunTrappedHeldBinding.al. The log, publisher, subscriber and content CardPart are its own.
// Fixtures used: Assert

codeunit 94189 "PTZ Log"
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

codeunit 94190 "PTZ Pub"
{
    procedure Raise(Tag: Text)
    var
        Log: Codeunit "PTZ Log";
    begin
        Log.Add(Tag);
        OnRaise();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnRaise()
    begin
    end;
}

codeunit 94191 "PTZ Sub"
{
    EventSubscriberInstance = Manual;

    var
        MyCell: Integer;

    procedure SetCell(NewCell: Integer)
    begin
        MyCell := NewCell;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"PTZ Pub", 'OnRaise', '', false, false)]
    local procedure OnRaise()
    var
        Log: Codeunit "PTZ Log";
    begin
        if MyCell = Log.CurrCell() then
            Log.Add('SUB');
    end;
}

page 93146 "PTZ Held CardPart"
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
        Sub: Codeunit "PTZ Sub";

    trigger OnOpenPage()
    var
        Flag: Codeunit "PTZ Log";
    begin
        if Flag.BindsOnOpen() then
            Hold();
    end;

    procedure Hold()
    var
        Log: Codeunit "PTZ Log";
    begin
        Sub.SetCell(Log.CurrCell());
        BindSubscription(Sub);
    end;
}

pageextension 93129 "PTZ Held CardPart Ext" extends "PTZ Held CardPart"
{
    var
        ExtSub: Codeunit "PTZ Sub";

    trigger OnOpenPage()
    var
        Flag: Codeunit "PTZ Log";
    begin
        if Flag.ExtBindsOnOpen() then
            ExtHold();
    end;

    procedure ExtHold()
    var
        Log: Codeunit "PTZ Log";
    begin
        ExtSub.SetCell(Log.CurrCell());
        BindSubscription(ExtSub);
    end;
}

page 93137 "PTZ Fact CardPart"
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
        Sub: Codeunit "PTZ Sub";

    trigger OnOpenPage()
    var
        Log: Codeunit "PTZ Log";
    begin
        if (Log.CurrCell() mod 1000) div 10 in [8, 9] then
            Hold();
    end;

    procedure Hold()
    var
        Log: Codeunit "PTZ Log";
    begin
        Sub.SetCell(Log.CurrCell());
        BindSubscription(Sub);
    end;
}

pageextension 93128 "PTZ Fact CardPart Ext" extends "PTZ Fact CardPart"
{
    var
        ExtSub: Codeunit "PTZ Sub";

    trigger OnOpenPage()
    var
        Log: Codeunit "PTZ Log";
    begin
        if (Log.CurrCell() mod 1000) div 10 in [11, 12] then
            ExtHold();
    end;

    procedure ExtHold()
    var
        Log: Codeunit "PTZ Log";
    begin
        ExtSub.SetCell(Log.CurrCell());
        BindSubscription(ExtSub);
    end;
}

page 93138 "PTZ Card"
{
    PageType = Card;
    SourceTable = "PTH Row";

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            part(Lines; "PTZ Held CardPart") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Facts; "PTZ Fact CardPart") { ApplicationArea = All; }
        }
    }

    procedure HoldInPart(Combo: Integer)
    begin
        case Combo of
            1:
                CurrPage.Lines.Page.Hold();
            4:
                CurrPage.Lines.Page.ExtHold();
            7:
                CurrPage.Facts.Page.Hold();
            10:
                CurrPage.Facts.Page.ExtHold();
        end;
    end;
}

page 93139 "PTZ List"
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
            part(Lines; "PTZ Held CardPart") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Facts; "PTZ Fact CardPart") { ApplicationArea = All; }
        }
    }

    procedure HoldInPart(Combo: Integer)
    begin
        case Combo of
            1:
                CurrPage.Lines.Page.Hold();
            4:
                CurrPage.Lines.Page.ExtHold();
            7:
                CurrPage.Facts.Page.Hold();
            10:
                CurrPage.Facts.Page.ExtHold();
        end;
    end;
}

page 93140 "PTZ Document"
{
    PageType = Document;
    SourceTable = "PTH Row";

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            part(Lines; "PTZ Held CardPart") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Facts; "PTZ Fact CardPart") { ApplicationArea = All; }
        }
    }

    procedure HoldInPart(Combo: Integer)
    begin
        case Combo of
            1:
                CurrPage.Lines.Page.Hold();
            4:
                CurrPage.Lines.Page.ExtHold();
            7:
                CurrPage.Facts.Page.Hold();
            10:
                CurrPage.Facts.Page.ExtHold();
        end;
    end;
}

page 93141 "PTZ ListPlus"
{
    PageType = ListPlus;
    SourceTable = "PTH Row";

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            part(Lines; "PTZ Held CardPart") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Facts; "PTZ Fact CardPart") { ApplicationArea = All; }
        }
    }

    procedure HoldInPart(Combo: Integer)
    begin
        case Combo of
            1:
                CurrPage.Lines.Page.Hold();
            4:
                CurrPage.Lines.Page.ExtHold();
            7:
                CurrPage.Facts.Page.Hold();
            10:
                CurrPage.Facts.Page.ExtHold();
        end;
    end;
}

page 93142 "PTZ Worksheet"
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
            part(Lines; "PTZ Held CardPart") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Facts; "PTZ Fact CardPart") { ApplicationArea = All; }
        }
    }

    procedure HoldInPart(Combo: Integer)
    begin
        case Combo of
            1:
                CurrPage.Lines.Page.Hold();
            4:
                CurrPage.Lines.Page.ExtHold();
            7:
                CurrPage.Facts.Page.Hold();
            10:
                CurrPage.Facts.Page.ExtHold();
        end;
    end;
}

page 93143 "PTZ NavigatePage"
{
    PageType = NavigatePage;
    SourceTable = "PTH Row";

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            part(Lines; "PTZ Held CardPart") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Facts; "PTZ Fact CardPart") { ApplicationArea = All; }
        }
    }

    procedure HoldInPart(Combo: Integer)
    begin
        case Combo of
            1:
                CurrPage.Lines.Page.Hold();
            4:
                CurrPage.Lines.Page.ExtHold();
            7:
                CurrPage.Facts.Page.Hold();
            10:
                CurrPage.Facts.Page.ExtHold();
        end;
    end;
}

page 93144 "PTZ StandardDialog"
{
    PageType = StandardDialog;
    SourceTable = "PTH Row";

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            part(Lines; "PTZ Held CardPart") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Facts; "PTZ Fact CardPart") { ApplicationArea = All; }
        }
    }

    procedure HoldInPart(Combo: Integer)
    begin
        case Combo of
            1:
                CurrPage.Lines.Page.Hold();
            4:
                CurrPage.Lines.Page.ExtHold();
            7:
                CurrPage.Facts.Page.Hold();
            10:
                CurrPage.Facts.Page.ExtHold();
        end;
    end;
}

page 93145 "PTZ ConfirmationDialog"
{
    PageType = ConfirmationDialog;
    SourceTable = "PTH Row";

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            part(Lines; "PTZ Held CardPart") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Facts; "PTZ Fact CardPart") { ApplicationArea = All; }
        }
    }

    procedure HoldInPart(Combo: Integer)
    begin
        case Combo of
            1:
                CurrPage.Lines.Page.Hold();
            4:
                CurrPage.Lines.Page.ExtHold();
            7:
                CurrPage.Facts.Page.Hold();
            10:
                CurrPage.Facts.Page.ExtHold();
        end;
    end;
}

codeunit 94188 "PTZ Held CardPart Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "PTZ Log";
        Pub: Codeunit "PTZ Pub";

    // Sets up one cell: the log, what the content part binds on open, and the row the pages show.
    local procedure Start(Cell: Integer; var Row: Record "PTH Row")
    begin
        Log.Start(Cell);
        Log.SetBindsOnOpen(Combo(Cell) in [2, 3]);
        if Combo(Cell) in [5, 6] then
            Log.SetExtBindsOnOpen();
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
    end;

    local procedure Combo(Cell: Integer): Integer
    begin
        exit((Cell mod 1000) div 10);
    end;

    local procedure StaticRun(Cell: Integer): Boolean
    begin
        exit(Combo(Cell) mod 3 = 2);
    end;

    // The FactBoxes part's OnOpenPage is what binds. It does not run on the last three host types.
    local procedure BindsInFactBoxOnOpen(C: Integer): Boolean
    begin
        exit(C in [8, 9, 11, 12]);
    end;

    local procedure Check(Cell: Integer; Expected: Text)
    begin
        Assert.AreEqual(Expected, Log.Get(), 'events and subscriber hits of cell ' + Format(Cell, 0, 9));
    end;

    // A later test raises the event again for every cell of one host type: no subscriber of them is still bound.
    local procedure CheckNoneBound(Host: Integer)
    var
        C: Integer;
        EndNo: Integer;
    begin
        for C := 1 to 12 do
            for EndNo := 1 to 4 do
                if EndNo <> 2 then begin
                    Log.Start(Host * 1000 + C * 10 + EndNo);
                    Pub.Raise('next');
                    Check(Host * 1000 + C * 10 + EndNo, 'next;');
                end;
    end;

    local procedure OpenCard(Cell: Integer; var P: Page "PTZ Card"; var T: TestPage "PTZ Card")
    var
        Row: Record "PTH Row";
    begin
        Start(Cell, Row);
        P.HoldInPart(Combo(Cell));
        T.Trap();
        if StaticRun(Cell) then
            Page.Run(Page::"PTZ Card", Row)
        else
            P.Run();
        Pub.Raise('open');
        Check(Cell, 'open;SUB;');
    end;

    local procedure EndCard(Cell: Integer)
    var
        P: Page "PTZ Card";
        T: TestPage "PTZ Card";
    begin
        OpenCard(Cell, P, T);
        if Cell mod 10 = 1 then
            T.Close();
    end;

    [Test]
    procedure Card_CardPartBinding_CloseAndHelperReturnEndIt()
    var
        C: Integer;
        EndNo: Integer;
    begin
        for C := 1 to 12 do
            for EndNo := 1 to 3 do
                if EndNo <> 2 then begin
                    EndCard(11000 + C * 10 + EndNo);
                    Pub.Raise('ended');
                    Check(11000 + C * 10 + EndNo, 'open;SUB;ended;');
                end;
    end;

    [Test]
    procedure Card_CardPartBinding_LeftOpenAtTestEnd()
    var
        P1, P2, P3, P4, P5, P6, P7, P8, P9, P10, P11, P12 : Page "PTZ Card";
        T1, T2, T3, T4, T5, T6, T7, T8, T9, T10, T11, T12 : TestPage "PTZ Card";
    begin
        OpenCard(11014, P1, T1);
        OpenCard(11024, P2, T2);
        OpenCard(11034, P3, T3);
        OpenCard(11044, P4, T4);
        OpenCard(11054, P5, T5);
        OpenCard(11064, P6, T6);
        OpenCard(11074, P7, T7);
        OpenCard(11084, P8, T8);
        OpenCard(11094, P9, T9);
        OpenCard(11104, P10, T10);
        OpenCard(11114, P11, T11);
        OpenCard(11124, P12, T12);
    end;

    [Test]
    procedure Card_CardPartBinding_NotSeenByTheNextTest()
    begin
        CheckNoneBound(11);
    end;

    local procedure OpenList(Cell: Integer; var P: Page "PTZ List"; var T: TestPage "PTZ List")
    var
        Row: Record "PTH Row";
    begin
        Start(Cell, Row);
        P.HoldInPart(Combo(Cell));
        T.Trap();
        if StaticRun(Cell) then
            Page.Run(Page::"PTZ List", Row)
        else
            P.Run();
        Pub.Raise('open');
        Check(Cell, 'open;SUB;');
    end;

    local procedure EndList(Cell: Integer)
    var
        P: Page "PTZ List";
        T: TestPage "PTZ List";
    begin
        OpenList(Cell, P, T);
        if Cell mod 10 = 1 then
            T.Close();
    end;

    [Test]
    procedure List_CardPartBinding_CloseAndHelperReturnEndIt()
    var
        C: Integer;
        EndNo: Integer;
    begin
        for C := 1 to 12 do
            for EndNo := 1 to 3 do
                if EndNo <> 2 then begin
                    EndList(12000 + C * 10 + EndNo);
                    Pub.Raise('ended');
                    Check(12000 + C * 10 + EndNo, 'open;SUB;ended;');
                end;
    end;

    [Test]
    procedure List_CardPartBinding_LeftOpenAtTestEnd()
    var
        P1, P2, P3, P4, P5, P6, P7, P8, P9, P10, P11, P12 : Page "PTZ List";
        T1, T2, T3, T4, T5, T6, T7, T8, T9, T10, T11, T12 : TestPage "PTZ List";
    begin
        OpenList(12014, P1, T1);
        OpenList(12024, P2, T2);
        OpenList(12034, P3, T3);
        OpenList(12044, P4, T4);
        OpenList(12054, P5, T5);
        OpenList(12064, P6, T6);
        OpenList(12074, P7, T7);
        OpenList(12084, P8, T8);
        OpenList(12094, P9, T9);
        OpenList(12104, P10, T10);
        OpenList(12114, P11, T11);
        OpenList(12124, P12, T12);
    end;

    [Test]
    procedure List_CardPartBinding_NotSeenByTheNextTest()
    begin
        CheckNoneBound(12);
    end;

    local procedure OpenDocument(Cell: Integer; var P: Page "PTZ Document"; var T: TestPage "PTZ Document")
    var
        Row: Record "PTH Row";
    begin
        Start(Cell, Row);
        P.HoldInPart(Combo(Cell));
        T.Trap();
        if StaticRun(Cell) then
            Page.Run(Page::"PTZ Document", Row)
        else
            P.Run();
        Pub.Raise('open');
        Check(Cell, 'open;SUB;');
    end;

    local procedure EndDocument(Cell: Integer)
    var
        P: Page "PTZ Document";
        T: TestPage "PTZ Document";
    begin
        OpenDocument(Cell, P, T);
        if Cell mod 10 = 1 then
            T.Close();
    end;

    [Test]
    procedure Document_CardPartBinding_CloseAndHelperReturnEndIt()
    var
        C: Integer;
        EndNo: Integer;
    begin
        for C := 1 to 12 do
            for EndNo := 1 to 3 do
                if EndNo <> 2 then begin
                    EndDocument(13000 + C * 10 + EndNo);
                    Pub.Raise('ended');
                    Check(13000 + C * 10 + EndNo, 'open;SUB;ended;');
                end;
    end;

    [Test]
    procedure Document_CardPartBinding_LeftOpenAtTestEnd()
    var
        P1, P2, P3, P4, P5, P6, P7, P8, P9, P10, P11, P12 : Page "PTZ Document";
        T1, T2, T3, T4, T5, T6, T7, T8, T9, T10, T11, T12 : TestPage "PTZ Document";
    begin
        OpenDocument(13014, P1, T1);
        OpenDocument(13024, P2, T2);
        OpenDocument(13034, P3, T3);
        OpenDocument(13044, P4, T4);
        OpenDocument(13054, P5, T5);
        OpenDocument(13064, P6, T6);
        OpenDocument(13074, P7, T7);
        OpenDocument(13084, P8, T8);
        OpenDocument(13094, P9, T9);
        OpenDocument(13104, P10, T10);
        OpenDocument(13114, P11, T11);
        OpenDocument(13124, P12, T12);
    end;

    [Test]
    procedure Document_CardPartBinding_NotSeenByTheNextTest()
    begin
        CheckNoneBound(13);
    end;

    local procedure OpenListPlus(Cell: Integer; var P: Page "PTZ ListPlus"; var T: TestPage "PTZ ListPlus")
    var
        Row: Record "PTH Row";
    begin
        Start(Cell, Row);
        P.HoldInPart(Combo(Cell));
        T.Trap();
        if StaticRun(Cell) then
            Page.Run(Page::"PTZ ListPlus", Row)
        else
            P.Run();
        Pub.Raise('open');
        Check(Cell, 'open;SUB;');
    end;

    local procedure EndListPlus(Cell: Integer)
    var
        P: Page "PTZ ListPlus";
        T: TestPage "PTZ ListPlus";
    begin
        OpenListPlus(Cell, P, T);
        if Cell mod 10 = 1 then
            T.Close();
    end;

    [Test]
    procedure ListPlus_CardPartBinding_CloseAndHelperReturnEndIt()
    var
        C: Integer;
        EndNo: Integer;
    begin
        for C := 1 to 12 do
            for EndNo := 1 to 3 do
                if EndNo <> 2 then begin
                    EndListPlus(14000 + C * 10 + EndNo);
                    Pub.Raise('ended');
                    Check(14000 + C * 10 + EndNo, 'open;SUB;ended;');
                end;
    end;

    [Test]
    procedure ListPlus_CardPartBinding_LeftOpenAtTestEnd()
    var
        P1, P2, P3, P4, P5, P6, P7, P8, P9, P10, P11, P12 : Page "PTZ ListPlus";
        T1, T2, T3, T4, T5, T6, T7, T8, T9, T10, T11, T12 : TestPage "PTZ ListPlus";
    begin
        OpenListPlus(14014, P1, T1);
        OpenListPlus(14024, P2, T2);
        OpenListPlus(14034, P3, T3);
        OpenListPlus(14044, P4, T4);
        OpenListPlus(14054, P5, T5);
        OpenListPlus(14064, P6, T6);
        OpenListPlus(14074, P7, T7);
        OpenListPlus(14084, P8, T8);
        OpenListPlus(14094, P9, T9);
        OpenListPlus(14104, P10, T10);
        OpenListPlus(14114, P11, T11);
        OpenListPlus(14124, P12, T12);
    end;

    [Test]
    procedure ListPlus_CardPartBinding_NotSeenByTheNextTest()
    begin
        CheckNoneBound(14);
    end;

    local procedure OpenWorksheet(Cell: Integer; var P: Page "PTZ Worksheet"; var T: TestPage "PTZ Worksheet")
    var
        Row: Record "PTH Row";
    begin
        Start(Cell, Row);
        P.HoldInPart(Combo(Cell));
        T.Trap();
        if StaticRun(Cell) then
            Page.Run(Page::"PTZ Worksheet", Row)
        else
            P.Run();
        Pub.Raise('open');
        Check(Cell, 'open;SUB;');
    end;

    local procedure EndWorksheet(Cell: Integer)
    var
        P: Page "PTZ Worksheet";
        T: TestPage "PTZ Worksheet";
    begin
        OpenWorksheet(Cell, P, T);
        if Cell mod 10 = 1 then
            T.Close();
    end;

    [Test]
    procedure Worksheet_CardPartBinding_CloseAndHelperReturnEndIt()
    var
        C: Integer;
        EndNo: Integer;
    begin
        for C := 1 to 12 do
            for EndNo := 1 to 3 do
                if EndNo <> 2 then begin
                    EndWorksheet(15000 + C * 10 + EndNo);
                    Pub.Raise('ended');
                    Check(15000 + C * 10 + EndNo, 'open;SUB;ended;');
                end;
    end;

    [Test]
    procedure Worksheet_CardPartBinding_LeftOpenAtTestEnd()
    var
        P1, P2, P3, P4, P5, P6, P7, P8, P9, P10, P11, P12 : Page "PTZ Worksheet";
        T1, T2, T3, T4, T5, T6, T7, T8, T9, T10, T11, T12 : TestPage "PTZ Worksheet";
    begin
        OpenWorksheet(15014, P1, T1);
        OpenWorksheet(15024, P2, T2);
        OpenWorksheet(15034, P3, T3);
        OpenWorksheet(15044, P4, T4);
        OpenWorksheet(15054, P5, T5);
        OpenWorksheet(15064, P6, T6);
        OpenWorksheet(15074, P7, T7);
        OpenWorksheet(15084, P8, T8);
        OpenWorksheet(15094, P9, T9);
        OpenWorksheet(15104, P10, T10);
        OpenWorksheet(15114, P11, T11);
        OpenWorksheet(15124, P12, T12);
    end;

    [Test]
    procedure Worksheet_CardPartBinding_NotSeenByTheNextTest()
    begin
        CheckNoneBound(15);
    end;

    local procedure OpenNavigate(Cell: Integer; var P: Page "PTZ NavigatePage"; var T: TestPage "PTZ NavigatePage")
    var
        Row: Record "PTH Row";
    begin
        Start(Cell, Row);
        P.HoldInPart(Combo(Cell));
        T.Trap();
        if StaticRun(Cell) then
            Page.Run(Page::"PTZ NavigatePage", Row)
        else
            P.Run();
        Pub.Raise('open');
        if BindsInFactBoxOnOpen(Combo(Cell)) then
            Check(Cell, 'open;')
        else
            Check(Cell, 'open;SUB;');
    end;

    local procedure EndNavigate(Cell: Integer)
    var
        P: Page "PTZ NavigatePage";
        T: TestPage "PTZ NavigatePage";
    begin
        OpenNavigate(Cell, P, T);
        if Cell mod 10 = 1 then
            T.Close();
    end;

    [Test]
    procedure NavigatePage_CardPartBinding_CloseAndHelperReturnEndIt()
    var
        C: Integer;
        EndNo: Integer;
    begin
        for C := 1 to 12 do
            for EndNo := 1 to 3 do
                if (EndNo <> 2) and not BindsInFactBoxOnOpen(C) then begin
                    EndNavigate(16000 + C * 10 + EndNo);
                    Pub.Raise('ended');
                    Check(16000 + C * 10 + EndNo, 'open;SUB;ended;');
                end;
    end;

    [Test]
    procedure NavigatePage_CardPartBinding_LeftOpenAtTestEnd()
    var
        P1, P2, P3, P4, P5, P6, P7, P10 : Page "PTZ NavigatePage";
        T1, T2, T3, T4, T5, T6, T7, T10 : TestPage "PTZ NavigatePage";
    begin
        OpenNavigate(16014, P1, T1);
        OpenNavigate(16024, P2, T2);
        OpenNavigate(16034, P3, T3);
        OpenNavigate(16044, P4, T4);
        OpenNavigate(16054, P5, T5);
        OpenNavigate(16064, P6, T6);
        OpenNavigate(16074, P7, T7);
        OpenNavigate(16104, P10, T10);
    end;

    [Test]
    procedure NavigatePage_CardPartBinding_NotSeenByTheNextTest()
    begin
        CheckNoneBound(16);
    end;

    // The page shows no FactBoxes area: the OnOpenPage of the part there does not run.
    [Test]
    procedure NavigatePage_FactBoxesPart_OnOpenPageDoesNotRun()
    var
        C: Integer;
    begin
        for C := 8 to 12 do
            if BindsInFactBoxOnOpen(C) then
                EndNavigate(16001 + C * 10);
    end;

    local procedure OpenStdDialog(Cell: Integer; var P: Page "PTZ StandardDialog"; var T: TestPage "PTZ StandardDialog")
    var
        Row: Record "PTH Row";
    begin
        Start(Cell, Row);
        P.HoldInPart(Combo(Cell));
        T.Trap();
        if StaticRun(Cell) then
            Page.Run(Page::"PTZ StandardDialog", Row)
        else
            P.Run();
        Pub.Raise('open');
        if BindsInFactBoxOnOpen(Combo(Cell)) then
            Check(Cell, 'open;')
        else
            Check(Cell, 'open;SUB;');
    end;

    local procedure EndStdDialog(Cell: Integer)
    var
        P: Page "PTZ StandardDialog";
        T: TestPage "PTZ StandardDialog";
    begin
        OpenStdDialog(Cell, P, T);
        if Cell mod 10 = 1 then
            T.Close();
    end;

    [Test]
    procedure StandardDialog_CardPartBinding_CloseAndHelperReturnEndIt()
    var
        C: Integer;
        EndNo: Integer;
    begin
        for C := 1 to 12 do
            for EndNo := 1 to 3 do
                if (EndNo <> 2) and not BindsInFactBoxOnOpen(C) then begin
                    EndStdDialog(17000 + C * 10 + EndNo);
                    Pub.Raise('ended');
                    Check(17000 + C * 10 + EndNo, 'open;SUB;ended;');
                end;
    end;

    [Test]
    procedure StandardDialog_CardPartBinding_LeftOpenAtTestEnd()
    var
        P1, P2, P3, P4, P5, P6, P7, P10 : Page "PTZ StandardDialog";
        T1, T2, T3, T4, T5, T6, T7, T10 : TestPage "PTZ StandardDialog";
    begin
        OpenStdDialog(17014, P1, T1);
        OpenStdDialog(17024, P2, T2);
        OpenStdDialog(17034, P3, T3);
        OpenStdDialog(17044, P4, T4);
        OpenStdDialog(17054, P5, T5);
        OpenStdDialog(17064, P6, T6);
        OpenStdDialog(17074, P7, T7);
        OpenStdDialog(17104, P10, T10);
    end;

    [Test]
    procedure StandardDialog_CardPartBinding_NotSeenByTheNextTest()
    begin
        CheckNoneBound(17);
    end;

    // The page shows no FactBoxes area: the OnOpenPage of the part there does not run.
    [Test]
    procedure StandardDialog_FactBoxesPart_OnOpenPageDoesNotRun()
    var
        C: Integer;
    begin
        for C := 8 to 12 do
            if BindsInFactBoxOnOpen(C) then
                EndStdDialog(17001 + C * 10);
    end;

    local procedure OpenConfirm(Cell: Integer; var P: Page "PTZ ConfirmationDialog"; var T: TestPage "PTZ ConfirmationDialog")
    var
        Row: Record "PTH Row";
    begin
        Start(Cell, Row);
        P.HoldInPart(Combo(Cell));
        T.Trap();
        if StaticRun(Cell) then
            Page.Run(Page::"PTZ ConfirmationDialog", Row)
        else
            P.Run();
        Pub.Raise('open');
        if BindsInFactBoxOnOpen(Combo(Cell)) then
            Check(Cell, 'open;')
        else
            Check(Cell, 'open;SUB;');
    end;

    local procedure EndConfirm(Cell: Integer)
    var
        P: Page "PTZ ConfirmationDialog";
        T: TestPage "PTZ ConfirmationDialog";
    begin
        OpenConfirm(Cell, P, T);
        if Cell mod 10 = 1 then
            T.Close();
    end;

    [Test]
    procedure ConfirmationDialog_CardPartBinding_CloseAndHelperReturnEndIt()
    var
        C: Integer;
        EndNo: Integer;
    begin
        for C := 1 to 12 do
            for EndNo := 1 to 3 do
                if (EndNo <> 2) and not BindsInFactBoxOnOpen(C) then begin
                    EndConfirm(18000 + C * 10 + EndNo);
                    Pub.Raise('ended');
                    Check(18000 + C * 10 + EndNo, 'open;SUB;ended;');
                end;
    end;

    [Test]
    procedure ConfirmationDialog_CardPartBinding_LeftOpenAtTestEnd()
    var
        P1, P2, P3, P4, P5, P6, P7, P10 : Page "PTZ ConfirmationDialog";
        T1, T2, T3, T4, T5, T6, T7, T10 : TestPage "PTZ ConfirmationDialog";
    begin
        OpenConfirm(18014, P1, T1);
        OpenConfirm(18024, P2, T2);
        OpenConfirm(18034, P3, T3);
        OpenConfirm(18044, P4, T4);
        OpenConfirm(18054, P5, T5);
        OpenConfirm(18064, P6, T6);
        OpenConfirm(18074, P7, T7);
        OpenConfirm(18104, P10, T10);
    end;

    [Test]
    procedure ConfirmationDialog_CardPartBinding_NotSeenByTheNextTest()
    begin
        CheckNoneBound(18);
    end;

    // The page shows no FactBoxes area: the OnOpenPage of the part there does not run.
    [Test]
    procedure ConfirmationDialog_FactBoxesPart_OnOpenPageDoesNotRun()
    var
        C: Integer;
    begin
        for C := 8 to 12 do
            if BindsInFactBoxOnOpen(C) then
                EndConfirm(18001 + C * 10);
    end;

    // Part properties. The end does not depend on the part's area or Visible, or on List used as the part.
    local procedure PropCell(Which: Integer; EndNo: Integer)
    var
        Row: Record "PTH Row";
        P: Page "PTZ Props Card";
        T: TestPage "PTZ Props Card";
    begin
        Log.Start(19000 + Which * 10 + EndNo);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
        // Which 0: the host control's OnValidate binds in the hidden part while the page is open.
        if Which > 0 then
            P.HoldIn(Which);
        T.Trap();
        P.Run();
        if Which = 0 then
            T.GoCtl.SetValue('go');
        Pub.Raise('open');
        if EndNo = 1 then
            T.Close();
    end;

    local procedure PropEnds(Which: Integer)
    var
        EndNo: Integer;
    begin
        for EndNo := 1 to 2 do begin
            PropCell(Which, EndNo);
            Pub.Raise('after');
            Check(19000 + Which * 10 + EndNo, 'open;SUB;after;');
        end;
    end;

    [Test]
    procedure HiddenPartBoundWhileOpen_CloseAndHelperReturnEndIt()
    begin
        PropEnds(0);
    end;

    [Test]
    procedure FactBoxListPart_CloseAndHelperReturnEndIt()
    begin
        PropEnds(1);
    end;

    [Test]
    procedure HiddenByExpressionPart_CloseAndHelperReturnEndIt()
    begin
        PropEnds(3);
    end;

    [Test]
    procedure ListUsedAsPart_CloseAndHelperReturnEndIt()
    begin
        PropEnds(4);
    end;
}

page 93147 "PTZ Props ListPart"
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
        Sub: Codeunit "PTZ Sub";

    procedure Hold()
    var
        Log: Codeunit "PTZ Log";
    begin
        Sub.SetCell(Log.CurrCell());
        BindSubscription(Sub);
    end;
}

page 93148 "PTZ Props List"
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
        }
    }

    var
        Sub: Codeunit "PTZ Sub";

    procedure Hold()
    var
        Log: Codeunit "PTZ Log";
    begin
        Sub.SetCell(Log.CurrCell());
        BindSubscription(Sub);
    end;
}

page 93149 "PTZ Props Card"
{
    PageType = Card;
    SourceTable = "PTH Row";

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
            field(GoCtl; GoText)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    CurrPage.Hidden.Page.Hold();
                end;
            }
            part(Hidden; "PTZ Props ListPart") { ApplicationArea = All; Visible = false; }
            part(ByExpr; "PTZ Props ListPart") { ApplicationArea = All; Visible = Show; }
            part(AsList; "PTZ Props List") { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(Facts; "PTZ Props ListPart") { ApplicationArea = All; }
        }
    }

    procedure HoldIn(Which: Integer)
    begin
        case Which of
            1:
                CurrPage.Facts.Page.Hold();
            3:
                CurrPage.ByExpr.Page.Hold();
            4:
                CurrPage.AsList.Page.Hold();
        end;
    end;

    var
        GoText: Text;
        Show: Boolean;
}
