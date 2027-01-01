// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Assert (60021); table 94860, state codeunit 94861 and pages 89563-89568, 89570-89572, 89580, 89581 and 94863 below.
// local object: the hosts and source-less parts are under test.
// Facts: CurrPage.Update in a page part without a source table adds no trigger and changes no value. The host asks the part to run
// it. Every test runs the same steps twice, with the Update and without it, and both traces are the same. That holds for a hidden
// part and for Update(false), Update(true) and Update().
// The trace of the step that asks is also asserted as BC gave it. For a host without a source table, BC runs the host's
// OnAfterGetCurrRecord and then the part's after the action, also while the part is hidden.
// Probe: measured with a standalone app on a local BC 28.5; other BC versions are checked by the corpus CI matrix.
// Not measured: OpenEdit, OpenNew and Page.Run; a provider link; subscribers and page extensions; a Visible expression that calls
// a procedure; parts below the part; a modified host record when the host asks.
// BC versions: 27, 28, 29

table 94860 "USP Row"
{
    fields
    {
        field(1; "No."; Integer) { }
    }
    keys
    {
        key(PK; "No.") { }
    }
}

// Target: 1 card part (Visible = variable), 2 literal false, 3 in a hidden group, 4 list part, 5 two parts, 6 part without triggers.
// UpdateKind: 0 no Update, 1 Update(false), 2 Update(true), 3 Update().
// Site: 0 none, 1 the host's OnAfterGetRecord asks, 2 the host's OnAfterGetCurrRecord asks.
codeunit 94861 "USP State"
{
    SingleInstance = true;

    var
        Trace: Text;
        TargetNo: Integer;
        Kind: Integer;
        SiteNo: Integer;
        Armed: Boolean;

    procedure Init(NewTarget: Integer; NewKind: Integer; NewSite: Integer)
    begin
        Trace := '';
        TargetNo := NewTarget;
        Kind := NewKind;
        SiteNo := NewSite;
        Armed := false;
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

    procedure Arm()
    begin
        Armed := true;
    end;

    procedure Fires(Site: Integer): Boolean
    begin
        if Armed and (Site = SiteNo) then begin
            Armed := false;
            exit(true);
        end;
        exit(false);
    end;
}

page 89563 "USP Card Part"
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
        State: Codeunit "USP State";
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
            3:
                CurrPage.Update();
        end;
        State.Add('P1Done');
    end;

    procedure Get(): Text
    begin
        exit(Stored);
    end;
}

page 89564 "USP List Part"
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
        State: Codeunit "USP State";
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
            3:
                CurrPage.Update();
        end;
        State.Add('LPDone');
    end;

    procedure Get(): Text
    begin
        exit(Stored);
    end;
}

page 89565 "USP Bare Part"
{
    PageType = CardPart;
    layout
    {
        area(Content)
        {
            field(Stored; Stored) { ApplicationArea = All; }
        }
    }

    var
        State: Codeunit "USP State";
        Stored: Text;

    procedure Hand(Value: Text)
    begin
        Stored := Value;
        State.Add('BPHand');
        case State.UpdateKind() of
            1:
                CurrPage.Update(false);
            2:
                CurrPage.Update(true);
            3:
                CurrPage.Update();
        end;
        State.Add('BPDone');
    end;

    procedure Get(): Text
    begin
        exit(Stored);
    end;
}

page 89566 "USP Card"
{
    PageType = Card;
    SourceTable = "USP Row";
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
            field(ShowCtl; ShowPart) { ApplicationArea = All; }
            part(P1; "USP Card Part") { ApplicationArea = All; Visible = ShowPart; }
            part(P2; "USP Card Part") { ApplicationArea = All; Visible = ShowPart; }
            part(PLit; "USP Card Part") { ApplicationArea = All; Visible = false; }
            group(G)
            {
                Visible = ShowPart;
                part(PGrp; "USP Card Part") { ApplicationArea = All; }
            }
            part(PList; "USP List Part") { ApplicationArea = All; Visible = ShowPart; }
            part(PBare; "USP Bare Part") { ApplicationArea = All; Visible = ShowPart; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Ask)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    State.Add('Act');
                    HandTarget();
                    State.Add('ActEnd');
                end;
            }
            action(ShowHideAsk)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    State.Add('Act');
                    ShowPart := true;
                    ShowPart := false;
                    HandTarget();
                    State.Add('ActEnd');
                end;
            }
            action(AskShowHide)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    State.Add('Act');
                    HandTarget();
                    ShowPart := true;
                    ShowPart := false;
                    State.Add('ActEnd');
                end;
            }
            action(Arm)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    State.Add('Act');
                    State.Arm();
                    State.Add('ActEnd');
                end;
            }
            action(ReadPart)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    case State.Target() of
                        1:
                            State.Add('got=' + CurrPage.P1.Page.Get());
                        2:
                            State.Add('got=' + CurrPage.PLit.Page.Get());
                        3:
                            State.Add('got=' + CurrPage.PGrp.Page.Get());
                        4:
                            State.Add('got=' + CurrPage.PList.Page.Get());
                        5:
                            State.Add('got=' + CurrPage.P1.Page.Get() + '/' + CurrPage.P2.Page.Get());
                        6:
                            State.Add('got=' + CurrPage.PBare.Page.Get());
                    end;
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
        State.Add('HAGR');
        if State.Fires(1) then
            HandTarget();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        State.Add('HAGCR');
        if State.Fires(2) then
            HandTarget();
    end;

    var
        State: Codeunit "USP State";
        ShowPart: Boolean;

    local procedure HandTarget()
    begin
        case State.Target() of
            1:
                CurrPage.P1.Page.Hand('v');
            2:
                CurrPage.PLit.Page.Hand('v');
            3:
                CurrPage.PGrp.Page.Hand('v');
            4:
                CurrPage.PList.Page.Hand('v');
            5:
                begin
                    CurrPage.P1.Page.Hand('v');
                    CurrPage.P2.Page.Hand('w');
                end;
            6:
                CurrPage.PBare.Page.Hand('v');
        end;
    end;
}

page 89567 "USP Card NoSrc"
{
    PageType = Card;
    layout
    {
        area(Content)
        {
            field(ShowCtl; ShowPart) { ApplicationArea = All; }
            part(P1; "USP Card Part") { ApplicationArea = All; Visible = ShowPart; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Ask)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    State.Add('Act');
                    CurrPage.P1.Page.Hand('v');
                    State.Add('ActEnd');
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
        State.Add('HAGR');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        State.Add('HAGCR');
    end;

    var
        State: Codeunit "USP State";
        ShowPart: Boolean;
}

page 89568 "USP Doc"
{
    PageType = Document;
    SourceTable = "USP Row";
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
            part(P1; "USP Card Part") { ApplicationArea = All; Visible = ShowPart; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Ask)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    State.Add('Act');
                    CurrPage.P1.Page.Hand('v');
                    State.Add('ActEnd');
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
        State.Add('HAGR');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        State.Add('HAGCR');
    end;

    var
        State: Codeunit "USP State";
        ShowPart: Boolean;
}

page 94863 "USP List"
{
    PageType = List;
    SourceTable = "USP Row";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(P1; "USP Card Part") { ApplicationArea = All; Visible = ShowPart; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Ask)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    State.Add('Act');
                    CurrPage.P1.Page.Hand('v');
                    State.Add('ActEnd');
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
        State.Add('HAGR');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        State.Add('HAGCR');
    end;

    var
        State: Codeunit "USP State";
        ShowPart: Boolean;
}

page 89570 "USP List NoSrc"
{
    PageType = List;
    layout
    {
        area(Content)
        {
            field(ShowCtl; ShowPart) { ApplicationArea = All; }
        }
        area(FactBoxes)
        {
            part(P1; "USP Card Part") { ApplicationArea = All; Visible = ShowPart; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Ask)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    State.Add('Act');
                    CurrPage.P1.Page.Hand('v');
                    State.Add('ActEnd');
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
        State.Add('HAGR');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        State.Add('HAGCR');
    end;

    var
        State: Codeunit "USP State";
        ShowPart: Boolean;
}

page 89571 "USP Wksh"
{
    PageType = Worksheet;
    SourceTable = "USP Row";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
            }
            part(P1; "USP Card Part") { ApplicationArea = All; Visible = ShowPart; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Ask)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    State.Add('Act');
                    CurrPage.P1.Page.Hand('v');
                    State.Add('ActEnd');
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
        State.Add('HAGR');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        State.Add('HAGCR');
    end;

    var
        State: Codeunit "USP State";
        ShowPart: Boolean;
}

page 89572 "USP Wksh NoSrc"
{
    PageType = Worksheet;
    layout
    {
        area(Content)
        {
            field(ShowCtl; ShowPart) { ApplicationArea = All; }
            part(P1; "USP Card Part") { ApplicationArea = All; Visible = ShowPart; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Ask)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    State.Add('Act');
                    CurrPage.P1.Page.Hand('v');
                    State.Add('ActEnd');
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
        State.Add('HAGR');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        State.Add('HAGCR');
    end;

    var
        State: Codeunit "USP State";
        ShowPart: Boolean;
}

page 89580 "USP Doc NoSrc"
{
    PageType = Document;
    layout
    {
        area(Content)
        {
            field(ShowCtl; ShowPart) { ApplicationArea = All; }
            part(P1; "USP Card Part") { ApplicationArea = All; Visible = ShowPart; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Ask)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    State.Add('Act');
                    CurrPage.P1.Page.Hand('v');
                    State.Add('ActEnd');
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
        State.Add('HAGR');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        State.Add('HAGCR');
    end;

    var
        State: Codeunit "USP State";
        ShowPart: Boolean;
}

page 89581 "USP Card Bare"
{
    PageType = Card;
    SourceTable = "USP Row";
    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
            part(P1; "USP Card Part") { ApplicationArea = All; Visible = ShowPart; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Ask)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    State.Add('Act');
                    CurrPage.P1.Page.Hand('v');
                    State.Add('ActEnd');
                end;
            }
        }
    }

    var
        State: Codeunit "USP State";
        ShowPart: Boolean;
}

codeunit 94862 "USP Source-less Part Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        State: Codeunit "USP State";
        Tr: Text;

    [Test]
    procedure SetValueShowHideBeforeAsk_UpdateFalse_AddsNothing()
    begin
        CardCase(1, 1, 0, true, 'ask',
          'HAGR;Act;P1Hand;P1Done;ActEnd;HAGR;HAGR;HAGCR;P1AGCR;P1AGCR;P1AGCR;LPAGCR;');
    end;

    [Test]
    procedure SetValueShowHideBeforeAsk_UpdateTrue_AddsNothing()
    begin
        CardCase(1, 2, 0, true, 'ask',
          'HAGR;Act;P1Hand;P1Done;ActEnd;HAGR;HAGR;HAGCR;P1AGCR;P1AGCR;P1AGCR;LPAGCR;');
    end;

    [Test]
    procedure UpdateWithoutArgument_AddsNothing()
    begin
        CardCase(1, 3, 0, false, 'ask',
          'HAGR;Act;P1Hand;P1Done;ActEnd;HAGR;HAGR;HAGCR;P1AGCR;P1AGCR;P1AGCR;LPAGCR;');
    end;

    [Test]
    procedure ActionShowsAndHidesBeforeAsk_AddsNothing()
    begin
        CardCase(1, 1, 0, false, 'showhideask',
          'HAGR;Act;P1Hand;P1Done;ActEnd;HAGR;HAGR;HAGCR;P1AGCR;P1AGCR;P1AGCR;LPAGCR;');
    end;

    [Test]
    procedure ActionShowsAndHidesAfterAsk_AddsNothing()
    begin
        CardCase(1, 1, 0, false, 'askshowhide',
          'HAGR;Act;P1Hand;P1Done;ActEnd;HAGR;HAGR;HAGCR;P1AGCR;P1AGCR;P1AGCR;LPAGCR;');
    end;

    [Test]
    procedure PartVisibleLiteralFalse_AddsNothing()
    begin
        CardCase(2, 1, 0, false, 'ask',
          'HAGR;Act;P1Init;P1Hand;P1Done;ActEnd;HAGR;HAGR;HAGCR;P1AGCR;P1AGCR;P1AGCR;LPAGCR;');
    end;

    [Test]
    procedure PartInHiddenGroup_AddsNothing()
    begin
        CardCase(3, 1, 0, false, 'ask',
          'HAGR;Act;P1Hand;P1Done;ActEnd;HAGR;HAGR;HAGCR;P1AGCR;P1AGCR;P1AGCR;LPAGCR;');
    end;

    [Test]
    procedure HiddenListPart_AddsNothing()
    begin
        CardCase(4, 1, 0, false, 'ask',
          'HAGR;Act;LPHand;LPDone;ActEnd;HAGR;HAGR;HAGCR;P1AGCR;P1AGCR;P1AGCR;LPAGCR;');
    end;

    [Test]
    procedure TwoHiddenPartsInOneAction_UpdateFalse_AddsNothing()
    begin
        CardCase(5, 1, 0, false, 'ask',
          'HAGR;Act;P1Hand;P1Done;P1Hand;P1Done;ActEnd;HAGR;HAGR;HAGCR;P1AGCR;P1AGCR;P1AGCR;LPAGCR;');
    end;

    [Test]
    procedure TwoHiddenPartsInOneAction_UpdateTrue_AddsNothing()
    begin
        CardCase(5, 2, 0, false, 'ask',
          'HAGR;Act;P1Hand;P1Done;P1Hand;P1Done;ActEnd;HAGR;HAGR;HAGCR;P1AGCR;P1AGCR;P1AGCR;LPAGCR;');
    end;

    [Test]
    procedure PartWithoutTriggers_AddsNothing()
    begin
        CardCase(6, 1, 0, false, 'ask',
          'HAGR;Act;BPHand;BPDone;ActEnd;HAGR;HAGR;HAGCR;P1AGCR;P1AGCR;P1AGCR;LPAGCR;');
    end;

    [Test]
    procedure AskFromHostOnAfterGetRecord_AddsNothing()
    begin
        CardCase(1, 1, 1, false, 'arm',
          'HAGR;Act;ActEnd;HAGR;P1Hand;P1Done;HAGR;HAGCR;P1AGCR;P1AGCR;P1AGCR;LPAGCR;');
    end;

    [Test]
    procedure AskFromHostOnAfterGetCurrRecord_UpdateFalse_AddsNothing()
    begin
        CardCase(1, 1, 2, false, 'arm',
          'HAGR;Act;ActEnd;HAGR;HAGR;HAGCR;P1Hand;P1Done;P1AGCR;P1AGCR;P1AGCR;LPAGCR;');
    end;

    [Test]
    procedure AskFromHostOnAfterGetCurrRecord_UpdateTrue_AddsNothing()
    begin
        CardCase(1, 2, 2, false, 'arm',
          'HAGR;Act;ActEnd;HAGR;HAGR;HAGCR;P1Hand;P1Done;P1AGCR;P1AGCR;P1AGCR;LPAGCR;');
    end;

    [Test]
    procedure DocumentHostWithSourceTable_AddsNothing()
    var
        Upd: Text;
    begin
        Seed();
        Upd :=Doc(1);
        CheckTraces(Upd,Doc(0), 'HAGR;Act;P1Hand;P1Done;ActEnd;HAGR;HAGR;HAGCR;P1AGCR;');
    end;

    [Test]
    procedure ListHostWithSourceTable_AddsNothing()
    var
        Upd: Text;
    begin
        Seed();
        Upd :=ListHost(1);
        CheckTraces(Upd,ListHost(0), 'HAGR;Act;P1Hand;P1Done;ActEnd;HAGR;HAGR;HAGR;HAGR;HAGR;HAGCR;P1AGCR;');
    end;

    [Test]
    procedure WorksheetHostWithSourceTable_AddsNothing()
    var
        Upd: Text;
    begin
        Seed();
        Upd :=Wksh(1);
        CheckTraces(Upd,Wksh(0), 'HAGR;Act;P1Hand;P1Done;ActEnd;HAGR;HAGR;HAGR;HAGR;HAGR;HAGCR;P1AGCR;');
    end;

    [Test]
    procedure CardHostWithoutSourceTable_AddsNothing()
    var
        Upd: Text;
    begin
        Upd :=CardNoSrc(1);
        CheckTraces(Upd,CardNoSrc(0), 'Act;P1Hand;P1Done;ActEnd;HAGCR;P1AGCR;');
    end;

    [Test]
    procedure ListHostWithoutSourceTable_AddsNothing()
    var
        Upd: Text;
    begin
        Upd :=ListNoSrc(1);
        CheckTraces(Upd,ListNoSrc(0), 'Act;P1Hand;P1Done;ActEnd;HAGCR;P1AGCR;');
    end;

    [Test]
    procedure WorksheetHostWithoutSourceTable_AddsNothing()
    var
        Upd: Text;
    begin
        Upd :=WkshNoSrc(1);
        CheckTraces(Upd,WkshNoSrc(0), 'Act;P1Hand;P1Done;ActEnd;HAGCR;P1AGCR;');
    end;

    [Test]
    procedure CardHostWithoutSourceTable_SetValueShowHide_AddsNothing()
    var
        Upd: Text;
    begin
        Upd := CardNoSrcShowHide(1);
        CheckTraces(Upd, CardNoSrcShowHide(0), 'Act;P1Hand;P1Done;ActEnd;HAGCR;P1AGCR;');
    end;

    [Test]
    procedure DocumentHostWithoutSourceTable_AddsNothing()
    var
        Upd: Text;
    begin
        Upd := DocNoSrc(1);
        CheckTraces(Upd, DocNoSrc(0), 'Act;P1Hand;P1Done;ActEnd;HAGCR;P1AGCR;');
    end;

    [Test]
    procedure CardHostWithoutRowTriggers_AddsNothing()
    var
        Upd: Text;
    begin
        Seed();
        Upd := CardBare(1);
        CheckTraces(Upd, CardBare(0), 'Act;P1Hand;P1Done;ActEnd;P1AGCR;');
    end;

    local procedure CardNoSrcShowHide(Kind: Integer): Text
    var
        Host: TestPage "USP Card NoSrc";
    begin
        State.Init(1, Kind, 0);
        Tr := '';
        Host.OpenView();
        Mark('o');
        Host.ShowCtl.SetValue(true);
        Mark('show');
        Host.ShowCtl.SetValue(false);
        Mark('hide');
        Host.Ask.Invoke();
        Mark('a');
        Host.Ask.Invoke();
        Mark('a2');
        Host.Close();
        Mark('c');
        exit(Tr);
    end;

    local procedure DocNoSrc(Kind: Integer): Text
    var
        Host: TestPage "USP Doc NoSrc";
    begin
        State.Init(1, Kind, 0);
        Tr := '';
        Host.OpenView();
        Mark('o');
        Host.Ask.Invoke();
        Mark('a');
        Host.Ask.Invoke();
        Mark('a2');
        Host.Close();
        Mark('c');
        exit(Tr);
    end;

    local procedure CardBare(Kind: Integer): Text
    var
        Row: Record "USP Row";
        Host: TestPage "USP Card Bare";
    begin
        State.Init(1, Kind, 0);
        Tr := '';
        Host.OpenView();
        Mark('o');
        Host.Ask.Invoke();
        Mark('a');
        Row.Get(2);
        Host.GoToRecord(Row);
        Mark('g');
        Host.Ask.Invoke();
        Mark('a2');
        Host.Close();
        Mark('c');
        exit(Tr);
    end;

    local procedure CardCase(Target: Integer; Kind: Integer; Site: Integer; Toggle: Boolean; What: Text; ExpectedAsk: Text)
    var
        Upd: Text;
    begin
        Seed();
        Upd :=Card(Target, Kind, Site, Toggle, What);
        CheckTraces(Upd,Card(Target, 0, Site, Toggle, What), ExpectedAsk);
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
    begin
        Row.DeleteAll();
        Row."No." := 1;
        Row.Insert();
        Row."No." := 2;
        Row.Insert();
        Commit();
    end;

    local procedure Mark(Step: Text)
    begin
        Tr += Step + ':' + State.Take() + '|';
    end;

    local procedure Invoke(var Host: TestPage "USP Card"; What: Text)
    begin
        case What of
            'ask':
                Host.Ask.Invoke();
            'showhideask':
                Host.ShowHideAsk.Invoke();
            'askshowhide':
                Host.AskShowHide.Invoke();
            'arm':
                Host.Arm.Invoke();
        end;
    end;

    local procedure Card(Target: Integer; Kind: Integer; Site: Integer; Toggle: Boolean; What: Text): Text
    var
        Row: Record "USP Row";
        Host: TestPage "USP Card";
    begin
        State.Init(Target, Kind, Site);
        Tr := '';
        Host.OpenView();
        Mark('o');
        if Toggle then begin
            Host.ShowCtl.SetValue(true);
            Mark('show');
            Host.ShowCtl.SetValue(false);
            Mark('hide');
        end;
        Invoke(Host, What);
        Mark('a');
        Row.Get(2);
        Host.GoToRecord(Row);
        Mark('g');
        if What <> 'arm' then begin
            Invoke(Host, What);
            Mark('a2');
        end;
        Host.ReadPart.Invoke();
        Mark('r');
        Host.Close();
        Mark('c');
        exit(Tr);
    end;

    local procedure CardNoSrc(Kind: Integer): Text
    var
        Host: TestPage "USP Card NoSrc";
    begin
        State.Init(1, Kind, 0);
        Tr := '';
        Host.OpenView();
        Mark('o');
        Host.Ask.Invoke();
        Mark('a');
        Host.Ask.Invoke();
        Mark('a2');
        Host.Close();
        Mark('c');
        exit(Tr);
    end;

    local procedure Doc(Kind: Integer): Text
    var
        Row: Record "USP Row";
        Host: TestPage "USP Doc";
    begin
        State.Init(1, Kind, 0);
        Tr := '';
        Host.OpenView();
        Mark('o');
        Host.Ask.Invoke();
        Mark('a');
        Row.Get(2);
        Host.GoToRecord(Row);
        Mark('g');
        Host.Ask.Invoke();
        Mark('a2');
        Host.Close();
        Mark('c');
        exit(Tr);
    end;

    local procedure ListHost(Kind: Integer): Text
    var
        Row: Record "USP Row";
        Host: TestPage "USP List";
    begin
        State.Init(1, Kind, 0);
        Tr := '';
        Host.OpenView();
        Mark('o');
        Host.Ask.Invoke();
        Mark('a');
        Row.Get(2);
        Host.GoToRecord(Row);
        Mark('g');
        Host.Ask.Invoke();
        Mark('a2');
        Host.Close();
        Mark('c');
        exit(Tr);
    end;

    local procedure ListNoSrc(Kind: Integer): Text
    var
        Host: TestPage "USP List NoSrc";
    begin
        State.Init(1, Kind, 0);
        Tr := '';
        Host.OpenView();
        Mark('o');
        Host.Ask.Invoke();
        Mark('a');
        Host.Ask.Invoke();
        Mark('a2');
        Host.Close();
        Mark('c');
        exit(Tr);
    end;

    local procedure Wksh(Kind: Integer): Text
    var
        Row: Record "USP Row";
        Host: TestPage "USP Wksh";
    begin
        State.Init(1, Kind, 0);
        Tr := '';
        Host.OpenView();
        Mark('o');
        Host.Ask.Invoke();
        Mark('a');
        Row.Get(2);
        Host.GoToRecord(Row);
        Mark('g');
        Host.Ask.Invoke();
        Mark('a2');
        Host.Close();
        Mark('c');
        exit(Tr);
    end;

    local procedure WkshNoSrc(Kind: Integer): Text
    var
        Host: TestPage "USP Wksh NoSrc";
    begin
        State.Init(1, Kind, 0);
        Tr := '';
        Host.OpenView();
        Mark('o');
        Host.Ask.Invoke();
        Mark('a');
        Host.Ask.Invoke();
        Mark('a2');
        Host.Close();
        Mark('c');
        exit(Tr);
    end;
}
