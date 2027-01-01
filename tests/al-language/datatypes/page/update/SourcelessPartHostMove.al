// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Assert (60021); table 94860; codeunits 94864 and 94865, pages 89573-89578 and page extension 89579 below.
// local object: the hosts and source-less parts are under test.
// Facts: CurrPage.Update in a source-less page part still adds nothing when the part was shown before it was hidden, when the
// host moves after the ask, when the host's action changes the sort direction, and when the ask comes from a page event
// subscriber, a page extension action, an OpenEdit page or a trapped Page.Run. Every test runs the same steps twice, with the
// Update and without it, and both traces are the same. The trace of the step that asks is also asserted as BC gave it.
// Probe: measured with a standalone app on a local BC 28.5; other BC versions are checked by the corpus CI matrix.
// Not measured: a provider link; RunModal; OpenNew.
// Not asserted here: a part that the action shows after the ask.
// BC versions: 27, 28, 29

// Kind: 0 no Update, 1 Update(false), 2 Update(true).
codeunit 94864 "USPM State"
{
    SingleInstance = true;

    var
        Trace: Text;
        TargetNo: Integer;
        Kind: Integer;

    procedure Init(NewTarget: Integer; NewKind: Integer)
    begin
        Trace := '';
        TargetNo := NewTarget;
        Kind := NewKind;
    end;

    procedure Add(Tag: Text)
    begin
        Trace += Tag + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Trace;
        Trace := '';
    end;

    procedure Target(): Integer
    begin
        exit(TargetNo);
    end;

    procedure UpdateKind(): Integer
    begin
        exit(Kind);
    end;
}

page 89573 "USPM Card Part"
{
    PageType = CardPart;
    layout
    {
        area(Content)
        {
            field(Stored; Stored) { ApplicationArea = All; }
        }
    }

    trigger OnInit()
    begin
        State.Add('P1Init');
    end;

    trigger OnOpenPage()
    begin
        State.Add('P1Open');
    end;

    trigger OnAfterGetRecord()
    begin
        State.Add('P1AGR');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        State.Add('P1AGCR');
    end;

    trigger OnClosePage()
    begin
        State.Add('P1Close');
    end;

    var
        State: Codeunit "USPM State";
        Stored: Text;

    procedure Hand(Value: Text)
    begin
        Stored := Value;
        State.Add('P1Hand');
        case State.UpdateKind() of
            1:
                CurrPage.Update(false);
            2:
                CurrPage.Update(true);
        end;
        State.Add('P1Done');
    end;

    procedure Get(): Text
    begin
        exit(Stored);
    end;
}

page 89574 "USPM List Part"
{
    PageType = ListPart;
    layout
    {
        area(Content)
        {
            field(Stored; Stored) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        State.Add('LPOpen');
    end;

    trigger OnAfterGetRecord()
    begin
        State.Add('LPAGR');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        State.Add('LPAGCR');
    end;

    var
        State: Codeunit "USPM State";
        Stored: Text;

    procedure Hand(Value: Text)
    begin
        Stored := Value;
        State.Add('LPHand');
        case State.UpdateKind() of
            1:
                CurrPage.Update(false);
            2:
                CurrPage.Update(true);
        end;
        State.Add('LPDone');
    end;

    procedure Get(): Text
    begin
        exit(Stored);
    end;
}

page 89575 "USPM Sort Asc"
{
    PageType = Card;
    SourceTable = "USP Row";
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
            part(P1; "USPM Card Part") { ApplicationArea = All; Visible = ShowPart; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(AskDesc)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Rec.SetAscending("No.", false);
                    State.Add('before=' + Format(Rec.GetAscending("No.")));
                    CurrPage.P1.Page.Hand('v');
                    State.Add('after=' + Format(Rec.GetAscending("No.")));
                    State.Add('next=' + Format(Rec.Next()) + '/' + Format(Rec."No."));
                end;
            }
            action(Read)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    State.Add('asc=' + Format(Rec.GetAscending("No.")) + ' no=' + Format(Rec."No."));
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        State.Add('HAGR' + Format(Rec."No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        State.Add('HAGCR' + Format(Rec."No."));
    end;

    var
        State: Codeunit "USPM State";
        ShowPart: Boolean;
}

page 89576 "USPM Sort Desc"
{
    PageType = Card;
    SourceTable = "USP Row";
    SourceTableView = sorting("No.") order(descending);
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
            part(P1; "USPM Card Part") { ApplicationArea = All; Visible = ShowPart; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(AskDesc)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Rec.SetAscending("No.", false);
                    State.Add('before=' + Format(Rec.GetAscending("No.")));
                    CurrPage.P1.Page.Hand('v');
                    State.Add('after=' + Format(Rec.GetAscending("No.")));
                    State.Add('next=' + Format(Rec.Next()) + '/' + Format(Rec."No."));
                end;
            }
            action(AskAsc)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Rec.SetAscending("No.", true);
                    State.Add('before=' + Format(Rec.GetAscending("No.")));
                    CurrPage.P1.Page.Hand('v');
                    State.Add('after=' + Format(Rec.GetAscending("No.")));
                    State.Add('next=' + Format(Rec.Next()) + '/' + Format(Rec."No."));
                end;
            }
            action(Read)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    State.Add('asc=' + Format(Rec.GetAscending("No.")) + ' no=' + Format(Rec."No."));
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        State.Add('HAGR' + Format(Rec."No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        State.Add('HAGCR' + Format(Rec."No."));
    end;

    var
        State: Codeunit "USPM State";
        ShowPart: Boolean;
}

// Target: 1 the parts are shown when the page opens.
page 89577 "USPM Show"
{
    PageType = Card;
    SourceTable = "USP Row";
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
            field(ShowCtl; ShowPart) { ApplicationArea = All; }
            part(P1; "USPM Card Part") { ApplicationArea = All; Visible = ShowPart; }
            part(PList; "USPM List Part") { ApplicationArea = All; Visible = ShowPart; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(AskCard)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    State.Add('Act');
                    CurrPage.P1.Page.Hand('v');
                    State.Add('ActEnd');
                end;
            }
            action(AskList)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    State.Add('Act');
                    CurrPage.PList.Page.Hand('v');
                    State.Add('ActEnd');
                end;
            }
            action(HideAskCard)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    State.Add('Act');
                    ShowPart := false;
                    CurrPage.P1.Page.Hand('v');
                    State.Add('ActEnd');
                end;
            }
            action(ReadParts)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    State.Add('got=' + CurrPage.P1.Page.Get() + '/' + CurrPage.PList.Page.Get());
                end;
            }
        }
    }

    trigger OnInit()
    begin
        ShowPart := State.Target() = 1;
    end;

    trigger OnOpenPage()
    begin
        State.Add('HOpen');
    end;

    trigger OnAfterGetRecord()
    begin
        State.Add('HAGR' + Format(Rec."No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        State.Add('HAGCR' + Format(Rec."No."));
    end;

    var
        State: Codeunit "USPM State";
        ShowPart: Boolean;
}

page 89578 "USPM Card"
{
    PageType = Card;
    SourceTable = "USP Row";
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
            part(PP; "USPM Card Part") { ApplicationArea = All; Visible = ShowPart; }
            part(P1; "USPM Card Part") { ApplicationArea = All; Visible = ShowPart; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(AskParent)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    State.Add('Act');
                    CurrPage.PP.Page.Hand('v');
                    State.Add('ActEnd');
                end;
            }
            action(RaiseParent)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    State.Add('Act');
                    OnAskParent();
                    State.Add('ActEnd');
                end;
            }
            action(ReadParts)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    State.Add('got=' + CurrPage.PP.Page.Get() + '/' + CurrPage.P1.Page.Get());
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        State.Add('HOpen');
    end;

    trigger OnAfterGetRecord()
    begin
        State.Add('HAGR' + Format(Rec."No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        State.Add('HAGCR' + Format(Rec."No."));
    end;

    var
        State: Codeunit "USPM State";
        ShowPart: Boolean;

    procedure HandParent()
    begin
        CurrPage.PP.Page.Hand('v');
    end;

    [IntegrationEvent(true, false)]
    local procedure OnAskParent()
    begin
    end;
}

codeunit 94865 "USPM Subscriber"
{
    [EventSubscriber(ObjectType::Page, Page::"USPM Card", 'OnAskParent', '', false, false)]
    local procedure HandleParent(sender: Page "USPM Card")
    begin
        sender.HandParent();
    end;
}

pageextension 89579 "USPM Card Ext" extends "USPM Card"
{
    actions
    {
        addlast(Processing)
        {
            action(ExtAskParent)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    ExtState.Add('ExtAct');
                    CurrPage.PP.Page.Hand('v');
                    ExtState.Add('ExtEnd');
                end;
            }
        }
    }

    var
        ExtState: Codeunit "USPM State";
}

codeunit 94866 "USPM Host Move Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        State: Codeunit "USPM State";
        Tr: Text;

    [Test]
    procedure ActionSortsAscendingHostDescending_ThenAsks_AddsNothing()
    begin
        SortCase(1, 'HAGR2;before=No;P1Hand;P1Done;after=No;next=1/1;HAGR1;HAGR1;HAGCR1;P1AGCR;');
    end;

    [Test]
    procedure ActionSortsDescendingHostDescending_ThenAsks_AddsNothing()
    begin
        SortCase(2, 'HAGR2;before=No;P1Hand;P1Done;after=No;next=1/1;HAGR1;HAGR1;HAGCR1;P1AGCR;');
    end;

    [Test]
    procedure ActionSortsDescendingHostAscending_ThenAsks_AddsNothing()
    begin
        SortCase(3, 'HAGR2;before=Yes;P1Hand;P1Done;after=Yes;next=1/3;HAGR3;HAGR3;HAGCR3;P1AGCR;');
    end;

    [Test]
    procedure CardPartShownAtOpenThenHidden_AddsNothing()
    begin
        ShowCase(1, 1, 1, 'card', 0, 'HAGR1;Act;P1Hand;P1Done;ActEnd;HAGR1;HAGR1;HAGCR1;P1AGCR;LPAGCR;');
    end;

    [Test]
    procedure ListPartShownAtOpenThenHidden_AddsNothing()
    begin
        ShowCase(1, 1, 1, 'list', 0, 'HAGR1;Act;LPHand;LPDone;ActEnd;HAGR1;HAGR1;HAGCR1;P1AGCR;LPAGCR;');
    end;

    [Test]
    procedure ListPartHiddenShownHidden_AddsNothing()
    begin
        ShowCase(1, 0, 2, 'list', 0, 'HAGR1;Act;LPHand;LPDone;ActEnd;HAGR1;HAGR1;HAGCR1;P1AGCR;LPAGCR;');
    end;

    [Test]
    procedure ActionHidesPartShownAtOpen_ThenAsks_AddsNothing()
    begin
        ShowCase(1, 1, 0, 'hidecard', 0, 'HAGR1;Act;P1Hand;P1Done;ActEnd;HAGR1;HAGR1;HAGCR1;P1AGCR;LPAGCR;');
    end;

    [Test]
    procedure AskThenHostNextAndPrevious_UpdateFalse_AddsNothing()
    begin
        ShowCase(1, 0, 0, 'card', 1, 'HAGR1;Act;P1Hand;P1Done;ActEnd;HAGR1;HAGR1;HAGCR1;P1AGCR;LPAGCR;');
    end;

    [Test]
    procedure AskThenHostNextAndPrevious_UpdateTrue_AddsNothing()
    begin
        ShowCase(2, 0, 0, 'card', 1, 'HAGR1;Act;P1Hand;P1Done;ActEnd;HAGR1;HAGR1;HAGCR1;P1AGCR;LPAGCR;');
    end;

    [Test]
    procedure AskThenHostGoToKey_AddsNothing()
    begin
        ShowCase(1, 0, 0, 'card', 2, 'HAGR1;Act;P1Hand;P1Done;ActEnd;HAGR1;HAGR1;HAGCR1;P1AGCR;LPAGCR;');
    end;

    [Test]
    procedure AskFromHostAction_UpdateFalse_AddsNothing()
    begin
        NestCase(1, 1, 'parent', 'HAGR1;Act;P1Hand;P1Done;ActEnd;HAGR1;HAGR1;HAGCR1;P1AGCR;P1AGCR;');
    end;

    [Test]
    procedure AskFromHostAction_UpdateTrue_AddsNothing()
    begin
        NestCase(2, 1, 'parent', 'HAGR1;Act;P1Hand;P1Done;ActEnd;HAGR1;HAGR1;HAGCR1;P1AGCR;P1AGCR;');
    end;

    [Test]
    procedure AskFromPageEventSubscriber_AddsNothing()
    begin
        NestCase(1, 1, 'subscriber', 'HAGR1;Act;P1Hand;P1Done;ActEnd;HAGR1;HAGR1;HAGCR1;P1AGCR;P1AGCR;');
    end;

    [Test]
    procedure AskFromPageExtensionAction_AddsNothing()
    begin
        NestCase(1, 1, 'extension', 'HAGR1;ExtAct;P1Hand;P1Done;ExtEnd;HAGR1;HAGR1;HAGCR1;P1AGCR;P1AGCR;');
    end;

    [Test]
    procedure AskOnOpenEditHost_AddsNothing()
    begin
        NestCase(1, 2, 'parent', 'HAGR1;Act;P1Hand;P1Done;ActEnd;HAGR1;HAGR1;HAGCR1;P1AGCR;P1AGCR;');
    end;

    [Test]
    procedure AskOnTrappedPageRunHost_AddsNothing()
    begin
        NestCase(1, 3, 'parent', 'HAGR1;Act;P1Hand;P1Done;ActEnd;HAGR1;HAGR1;HAGCR1;P1AGCR;P1AGCR;');
    end;

    local procedure SortCase(What: Integer; ExpectedAsk: Text)
    var
        Upd: Text;
    begin
        Seed();
        Upd := Sort(1, What);
        CheckTraces(Upd, Sort(0, What), ExpectedAsk);
    end;

    local procedure ShowCase(Kind: Integer; StartShown: Integer; Toggle: Integer; What: Text; Move: Integer; ExpectedAsk: Text)
    var
        Upd: Text;
    begin
        Seed();
        Upd := Show(Kind, StartShown, Toggle, What, Move);
        CheckTraces(Upd, Show(0, StartShown, Toggle, What, Move), ExpectedAsk);
    end;

    local procedure NestCase(Kind: Integer; Open: Integer; What: Text; ExpectedAsk: Text)
    var
        Upd: Text;
    begin
        Seed();
        Upd := Nest(Kind, Open, What);
        CheckTraces(Upd, Nest(0, Open, What), ExpectedAsk);
    end;

    local procedure CheckTraces(Upd: Text; NoUpd: Text; ExpectedAsk: Text)
    var
        Ask: Text;
    begin
        Assert.AreEqual(NoUpd, Upd, 'the trace with the Update must equal the trace without it');
        Ask := CopyStr(Upd, StrPos(Upd, '|a:') + 3);
        Ask := CopyStr(Ask, 1, StrPos(Ask, '|') - 1);
        Assert.AreEqual(ExpectedAsk, Ask, 'trace of the step that asks');
    end;

    local procedure Seed()
    var
        Row: Record "USP Row";
        i: Integer;
    begin
        Row.DeleteAll();
        for i := 1 to 3 do begin
            Row."No." := i;
            Row.Insert();
        end;
        Commit();
    end;

    local procedure Mark(Step: Text)
    begin
        Tr += Step + ':' + State.Take() + '|';
    end;

    // What: 1 ascending host, 2 descending host, 3 descending host that sorts ascending.
    local procedure Sort(Kind: Integer; What: Integer): Text
    var
        Row: Record "USP Row";
        Asc: TestPage "USPM Sort Asc";
        Desc: TestPage "USPM Sort Desc";
    begin
        State.Init(0, Kind);
        Tr := '';
        Row.Get(2);
        if What = 1 then begin
            Asc.OpenView();
            Asc.GoToRecord(Row);
            Mark('o');
            Asc.AskDesc.Invoke();
            Mark('a');
            Mark('no=' + Asc.No.Value());
            Asc.Read.Invoke();
            Mark('r');
            Mark('next=' + Format(Asc.Next()) + '/' + Asc.No.Value());
            Asc.Close();
        end else begin
            Desc.OpenView();
            Desc.GoToRecord(Row);
            Mark('o');
            if What = 2 then
                Desc.AskDesc.Invoke()
            else
                Desc.AskAsc.Invoke();
            Mark('a');
            Mark('no=' + Desc.No.Value());
            Desc.Read.Invoke();
            Mark('r');
            Mark('next=' + Format(Desc.Next()) + '/' + Desc.No.Value());
            Desc.Close();
        end;
        exit(Tr);
    end;

    // StartShown: 1 shown when the page opens. Toggle: 0 none, 1 SetValue false, 2 SetValue true then false.
    // Move: 0 none, 1 Next then Previous, 2 GoToKey twice.
    local procedure Show(Kind: Integer; StartShown: Integer; Toggle: Integer; What: Text; Move: Integer): Text
    var
        Host: TestPage "USPM Show";
    begin
        State.Init(StartShown, Kind);
        Tr := '';
        Host.OpenView();
        Mark('o');
        if Toggle = 2 then begin
            Host.ShowCtl.SetValue(true);
            Mark('show');
        end;
        if Toggle > 0 then begin
            Host.ShowCtl.SetValue(false);
            Mark('hide');
        end;
        case What of
            'card':
                Host.AskCard.Invoke();
            'list':
                Host.AskList.Invoke();
            'hidecard':
                Host.HideAskCard.Invoke();
        end;
        Mark('a');
        if Move = 1 then begin
            Mark('next=' + Format(Host.Next()));
            Mark('next=' + Format(Host.Previous()));
        end;
        if Move = 2 then begin
            Mark('key=' + Format(Host.GoToKey(3)));
            Mark('key=' + Format(Host.GoToKey(1)));
        end;
        Host.ReadParts.Invoke();
        Mark('r');
        Host.Close();
        Mark('c');
        exit(Tr);
    end;

    // Open: 1 OpenView, 2 OpenEdit, 3 a trapped Page.Run.
    local procedure Nest(Kind: Integer; Open: Integer; What: Text): Text
    var
        Row: Record "USP Row";
        Host: TestPage "USPM Card";
    begin
        State.Init(0, Kind);
        Tr := '';
        case Open of
            1:
                Host.OpenView();
            2:
                Host.OpenEdit();
            3:
                begin
                    Row.Get(1);
                    Host.Trap();
                    Page.Run(Page::"USPM Card", Row);
                end;
        end;
        Mark('o');
        Ask(Host, What);
        Mark('a');
        Row.Get(2);
        Host.GoToRecord(Row);
        Mark('g');
        Ask(Host, What);
        Mark('a2');
        Host.ReadParts.Invoke();
        Mark('r');
        Host.Close();
        Mark('c');
        exit(Tr);
    end;

    local procedure Ask(var Host: TestPage "USPM Card"; What: Text)
    begin
        case What of
            'parent':
                Host.AskParent.Invoke();
            'subscriber':
                Host.RaiseParent.Invoke();
            'extension':
                Host.ExtAskParent.Invoke();
        end;
    end;
}
