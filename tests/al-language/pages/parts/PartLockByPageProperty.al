// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-editable-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); tables 79804 and 79805 (PartEditableMatrix.al); own pages 68016, 68023, 68024,
//   68028 and codeunits 68010 (a SingleInstance switch) and 68012 (the tests)
// local object: the host page type, the part controls' Editable and Enabled properties, the code that locks a page and the
//   way the host is opened are what the tests measure.
// Probe (al-runner pull request 11844): what TestField.Editable() and Enabled() of a part field answer when the host or the
//   part page runs CurrPage.Editable(false) (never, in OnOpenPage, in an action) or the caller locks a page variable,
//   for a Card and a Document host with eight part controls, opened by RunModal, a page variable, DrillDown, Lookup,
//   OpenEdit, OpenView and an action with RunPageMode = View, with and without a part row, before and after the host
//   turns the variable the part controls read.
// BC versions: 27, 28, 29

page 68016 "LT PKL Lines"
{
    PageType = ListPart;
    SourceTable = "LT PEM Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { ApplicationArea = All; Editable = false; }
                field(Quantity; Rec.Quantity) { ApplicationArea = All; }
                field(Free; FreeValue) { ApplicationArea = All; Caption = 'Free'; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(LockPart)
            {
                ApplicationArea = All;
                Caption = 'Lock Part';

                trigger OnAction()
                begin
                    CurrPage.Editable(false);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        if Mode.PartLocksInOpen() then
            CurrPage.Editable(false);
    end;

    trigger OnAfterGetRecord()
    begin
        FreeValue := Rec.Quantity;
    end;

    var
        Mode: Codeunit "LT PKL Mode";
        FreeValue: Decimal;
}

page 68023 "LT PKL Card"
{
    PageType = Card;
    SourceTable = "LT PEM Head";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(OpenF; Rec.Open) { ApplicationArea = All; }
                field(HostFree; HostFreeValue) { ApplicationArea = All; Caption = 'Host Free'; }
            }
            part(EdFlag; "LT PKL Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EnFlag; "LT PKL Lines")
            {
                ApplicationArea = All;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(Both; "LT PKL Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EdOff; "LT PKL Lines")
            {
                ApplicationArea = All;
                Editable = false;
                SubPageLink = Head = field("No.");
            }
            part(EnOff; "LT PKL Lines")
            {
                ApplicationArea = All;
                Enabled = false;
                SubPageLink = Head = field("No.");
            }
            part(EdOn; "LT PKL Lines")
            {
                ApplicationArea = All;
                Editable = true;
                SubPageLink = Head = field("No.");
            }
            part(EnOn; "LT PKL Lines")
            {
                ApplicationArea = All;
                Enabled = true;
                SubPageLink = Head = field("No.");
            }
            part(Plain; "LT PKL Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(TurnFlag)
            {
                ApplicationArea = All;
                Caption = 'Turn';

                trigger OnAction()
                begin
                    Flag := not Flag;
                end;
            }
            action(LockHost)
            {
                ApplicationArea = All;
                Caption = 'Lock Host';

                trigger OnAction()
                begin
                    CurrPage.Editable(false);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Flag := Mode.GetFlag();
        if Mode.HostLocksInOpen() then
            CurrPage.Editable := false;
    end;

    var
        Mode: Codeunit "LT PKL Mode";
        Flag: Boolean;
        HostFreeValue: Integer;
}

page 68024 "LT PKL Document"
{
    PageType = Document;
    SourceTable = "LT PEM Head";
    InsertAllowed = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(OpenF; Rec.Open) { ApplicationArea = All; }
                field(HostFree; HostFreeValue) { ApplicationArea = All; Caption = 'Host Free'; }
            }
            part(EdFlag; "LT PKL Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EnFlag; "LT PKL Lines")
            {
                ApplicationArea = All;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(Both; "LT PKL Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EdOff; "LT PKL Lines")
            {
                ApplicationArea = All;
                Editable = false;
                SubPageLink = Head = field("No.");
            }
            part(EnOff; "LT PKL Lines")
            {
                ApplicationArea = All;
                Enabled = false;
                SubPageLink = Head = field("No.");
            }
            part(EdOn; "LT PKL Lines")
            {
                ApplicationArea = All;
                Editable = true;
                SubPageLink = Head = field("No.");
            }
            part(EnOn; "LT PKL Lines")
            {
                ApplicationArea = All;
                Enabled = true;
                SubPageLink = Head = field("No.");
            }
            part(Plain; "LT PKL Lines")
            {
                ApplicationArea = All;
                SubPageLink = Head = field("No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(TurnFlag)
            {
                ApplicationArea = All;
                Caption = 'Turn';

                trigger OnAction()
                begin
                    Flag := not Flag;
                end;
            }
            action(LockHost)
            {
                ApplicationArea = All;
                Caption = 'Lock Host';

                trigger OnAction()
                begin
                    CurrPage.Editable(false);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Flag := Mode.GetFlag();
        if Mode.HostLocksInOpen() then
            CurrPage.Editable := false;
    end;

    var
        Mode: Codeunit "LT PKL Mode";
        Flag: Boolean;
        HostFreeValue: Integer;
}

page 68028 "LT PKL Caller"
{
    PageType = Card;
    SourceTable = "LT PEM Line";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(DrillCard; Rec.Quantity) { ApplicationArea = All; DrillDownPageId = "LT PKL Card"; }
            field(DrillDocument; Rec.Quantity) { ApplicationArea = All; DrillDownPageId = "LT PKL Document"; }
            field(LookupCard; Rec.Head) { ApplicationArea = All; TableRelation = "LT PEM Head"; LookupPageId = "LT PKL Card"; }
            field(LookupDocument; Rec.Head) { ApplicationArea = All; TableRelation = "LT PEM Head"; LookupPageId = "LT PKL Document"; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ViewCard) { ApplicationArea = All; Caption = 'View Card'; RunObject = page "LT PKL Card"; RunPageMode = View; }
            action(ViewDocument) { ApplicationArea = All; Caption = 'View Document'; RunObject = page "LT PKL Document"; RunPageMode = View; }
        }
    }
}

codeunit 68010 "LT PKL Mode"
{
    SingleInstance = true;

    var
        FlagValue: Boolean;
        HostLock: Text;
        PartLock: Text;
        Results: List of [Text];

    procedure SetLocks(NewHostLock: Text; NewPartLock: Text)
    begin
        HostLock := NewHostLock;
        PartLock := NewPartLock;
    end;

    procedure SetFlag(NewFlag: Boolean)
    begin
        FlagValue := NewFlag;
        Clear(Results);
    end;

    procedure GetFlag(): Boolean
    begin
        exit(FlagValue);
    end;

    procedure HostLocksInOpen(): Boolean
    begin
        exit(HostLock = 'Open');
    end;

    procedure HostLocksInAction(): Boolean
    begin
        exit(HostLock = 'Action');
    end;

    procedure PartLocksInOpen(): Boolean
    begin
        exit(PartLock = 'Open');
    end;

    procedure PartLocksInAction(): Boolean
    begin
        exit(PartLock = 'Action');
    end;

    procedure Add(Value: Text)
    begin
        Results.Add(Value);
    end;

    procedure Take(Index: Integer): Text
    begin
        if Results.Count() < Index then
            exit('not read');
        exit(Results.Get(Index));
    end;
}

codeunit 68012 "LT PKL Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Mode: Codeunit "LT PKL Mode";

    local procedure Initialize(var Head: Record "LT PEM Head"; var CallerLine: Record "LT PEM Line"; Flag: Boolean; WithRow: Boolean)
    begin
        CallerLine.DeleteAll(false);
        Head.DeleteAll(false);
        Head.Init();
        Head."No." := 'H1';
        Head.Insert(false);
        if WithRow then begin
            CallerLine.Init();
            CallerLine."No." := 'L1';
            CallerLine.Quantity := 1;
            CallerLine.Head := 'H1';
            CallerLine.Insert(false);
        end;
        CallerLine.Init();
        CallerLine."No." := 'Z1';
        CallerLine.Quantity := 0;
        CallerLine.Head := '';
        CallerLine.Insert(false);
        Mode.SetFlag(Flag);
    end;

    local procedure YN(Value: Boolean): Text
    begin
        if Value then
            exit('Y');
        exit('N');
    end;

    local procedure ReadCard(var Host: TestPage "LT PKL Card")
    begin
        Mode.Add(
            'EdFlag ' + YN(Host.EdFlag.Quantity.Editable()) + YN(Host.EdFlag.Quantity.Enabled()) + YN(Host.EdFlag.Free.Editable()) + YN(Host.EdFlag.Free.Enabled()) + YN(Host.EdFlag."No.".Editable()) + YN(Host.EdFlag."No.".Enabled()) + YN(Host.EdFlag.LockPart.Enabled()) +
            ' EnFlag ' + YN(Host.EnFlag.Quantity.Editable()) + YN(Host.EnFlag.Quantity.Enabled()) + YN(Host.EnFlag.Free.Editable()) + YN(Host.EnFlag.Free.Enabled()) + YN(Host.EnFlag."No.".Editable()) + YN(Host.EnFlag."No.".Enabled()) + YN(Host.EnFlag.LockPart.Enabled()) +
            ' Both ' + YN(Host.Both.Quantity.Editable()) + YN(Host.Both.Quantity.Enabled()) + YN(Host.Both.Free.Editable()) + YN(Host.Both.Free.Enabled()) + YN(Host.Both."No.".Editable()) + YN(Host.Both."No.".Enabled()) + YN(Host.Both.LockPart.Enabled()) +
            ' EdOff ' + YN(Host.EdOff.Quantity.Editable()) + YN(Host.EdOff.Quantity.Enabled()) + YN(Host.EdOff.Free.Editable()) + YN(Host.EdOff.Free.Enabled()) + YN(Host.EdOff."No.".Editable()) + YN(Host.EdOff."No.".Enabled()) + YN(Host.EdOff.LockPart.Enabled()) +
            ' EnOff ' + YN(Host.EnOff.Quantity.Editable()) + YN(Host.EnOff.Quantity.Enabled()) + YN(Host.EnOff.Free.Editable()) + YN(Host.EnOff.Free.Enabled()) + YN(Host.EnOff."No.".Editable()) + YN(Host.EnOff."No.".Enabled()) + YN(Host.EnOff.LockPart.Enabled()) +
            ' EdOn ' + YN(Host.EdOn.Quantity.Editable()) + YN(Host.EdOn.Quantity.Enabled()) + YN(Host.EdOn.Free.Editable()) + YN(Host.EdOn.Free.Enabled()) + YN(Host.EdOn."No.".Editable()) + YN(Host.EdOn."No.".Enabled()) + YN(Host.EdOn.LockPart.Enabled()) +
            ' EnOn ' + YN(Host.EnOn.Quantity.Editable()) + YN(Host.EnOn.Quantity.Enabled()) + YN(Host.EnOn.Free.Editable()) + YN(Host.EnOn.Free.Enabled()) + YN(Host.EnOn."No.".Editable()) + YN(Host.EnOn."No.".Enabled()) + YN(Host.EnOn.LockPart.Enabled()) +
            ' Plain ' + YN(Host.Plain.Quantity.Editable()) + YN(Host.Plain.Quantity.Enabled()) + YN(Host.Plain.Free.Editable()) + YN(Host.Plain.Free.Enabled()) + YN(Host.Plain."No.".Editable()) + YN(Host.Plain."No.".Enabled()) + YN(Host.Plain.LockPart.Enabled()));
        Mode.Add(YN(Host.Editable()) + YN(Host.OpenF.Editable()) + YN(Host.OpenF.Enabled()) + YN(Host.HostFree.Editable()));
    end;

    local procedure UseCard(var Host: TestPage "LT PKL Card")
    begin
        if Mode.HostLocksInAction() then
            Host.LockHost.Invoke();
        if Mode.PartLocksInAction() then begin
            Host.EdFlag.LockPart.Invoke();
            Host.EnFlag.LockPart.Invoke();
            Host.Both.LockPart.Invoke();
            Host.EdOff.LockPart.Invoke();
            Host.EnOff.LockPart.Invoke();
            Host.EdOn.LockPart.Invoke();
            Host.EnOn.LockPart.Invoke();
            Host.Plain.LockPart.Invoke();
        end;
        ReadCard(Host);
        Host.TurnFlag.Invoke();
        ReadCard(Host);
    end;

    [ModalPageHandler]
    procedure ModalCard(var Host: TestPage "LT PKL Card")
    begin
        UseCard(Host);
    end;

    [PageHandler]
    procedure HandleCard(var Host: TestPage "LT PKL Card")
    begin
        UseCard(Host);
    end;

    local procedure ReadDocument(var Host: TestPage "LT PKL Document")
    begin
        Mode.Add(
            'EdFlag ' + YN(Host.EdFlag.Quantity.Editable()) + YN(Host.EdFlag.Quantity.Enabled()) + YN(Host.EdFlag.Free.Editable()) + YN(Host.EdFlag.Free.Enabled()) + YN(Host.EdFlag."No.".Editable()) + YN(Host.EdFlag."No.".Enabled()) + YN(Host.EdFlag.LockPart.Enabled()) +
            ' EnFlag ' + YN(Host.EnFlag.Quantity.Editable()) + YN(Host.EnFlag.Quantity.Enabled()) + YN(Host.EnFlag.Free.Editable()) + YN(Host.EnFlag.Free.Enabled()) + YN(Host.EnFlag."No.".Editable()) + YN(Host.EnFlag."No.".Enabled()) + YN(Host.EnFlag.LockPart.Enabled()) +
            ' Both ' + YN(Host.Both.Quantity.Editable()) + YN(Host.Both.Quantity.Enabled()) + YN(Host.Both.Free.Editable()) + YN(Host.Both.Free.Enabled()) + YN(Host.Both."No.".Editable()) + YN(Host.Both."No.".Enabled()) + YN(Host.Both.LockPart.Enabled()) +
            ' EdOff ' + YN(Host.EdOff.Quantity.Editable()) + YN(Host.EdOff.Quantity.Enabled()) + YN(Host.EdOff.Free.Editable()) + YN(Host.EdOff.Free.Enabled()) + YN(Host.EdOff."No.".Editable()) + YN(Host.EdOff."No.".Enabled()) + YN(Host.EdOff.LockPart.Enabled()) +
            ' EnOff ' + YN(Host.EnOff.Quantity.Editable()) + YN(Host.EnOff.Quantity.Enabled()) + YN(Host.EnOff.Free.Editable()) + YN(Host.EnOff.Free.Enabled()) + YN(Host.EnOff."No.".Editable()) + YN(Host.EnOff."No.".Enabled()) + YN(Host.EnOff.LockPart.Enabled()) +
            ' EdOn ' + YN(Host.EdOn.Quantity.Editable()) + YN(Host.EdOn.Quantity.Enabled()) + YN(Host.EdOn.Free.Editable()) + YN(Host.EdOn.Free.Enabled()) + YN(Host.EdOn."No.".Editable()) + YN(Host.EdOn."No.".Enabled()) + YN(Host.EdOn.LockPart.Enabled()) +
            ' EnOn ' + YN(Host.EnOn.Quantity.Editable()) + YN(Host.EnOn.Quantity.Enabled()) + YN(Host.EnOn.Free.Editable()) + YN(Host.EnOn.Free.Enabled()) + YN(Host.EnOn."No.".Editable()) + YN(Host.EnOn."No.".Enabled()) + YN(Host.EnOn.LockPart.Enabled()) +
            ' Plain ' + YN(Host.Plain.Quantity.Editable()) + YN(Host.Plain.Quantity.Enabled()) + YN(Host.Plain.Free.Editable()) + YN(Host.Plain.Free.Enabled()) + YN(Host.Plain."No.".Editable()) + YN(Host.Plain."No.".Enabled()) + YN(Host.Plain.LockPart.Enabled()));
        Mode.Add(YN(Host.Editable()) + YN(Host.OpenF.Editable()) + YN(Host.OpenF.Enabled()) + YN(Host.HostFree.Editable()));
    end;

    local procedure UseDocument(var Host: TestPage "LT PKL Document")
    begin
        if Mode.HostLocksInAction() then
            Host.LockHost.Invoke();
        if Mode.PartLocksInAction() then begin
            Host.EdFlag.LockPart.Invoke();
            Host.EnFlag.LockPart.Invoke();
            Host.Both.LockPart.Invoke();
            Host.EdOff.LockPart.Invoke();
            Host.EnOff.LockPart.Invoke();
            Host.EdOn.LockPart.Invoke();
            Host.EnOn.LockPart.Invoke();
            Host.Plain.LockPart.Invoke();
        end;
        ReadDocument(Host);
        Host.TurnFlag.Invoke();
        ReadDocument(Host);
    end;

    [ModalPageHandler]
    procedure ModalDocument(var Host: TestPage "LT PKL Document")
    begin
        UseDocument(Host);
    end;

    [PageHandler]
    procedure HandleDocument(var Host: TestPage "LT PKL Document")
    begin
        UseDocument(Host);
    end;

    local procedure RunRunModalCard(Flag: Boolean; WithRow: Boolean)
    var
        Head: Record "LT PEM Head";
        CallerLine: Record "LT PEM Line";
    begin
        Initialize(Head, CallerLine, Flag, WithRow);
        Page.RunModal(Page::"LT PKL Card", Head);
    end;

    local procedure RunVariableCard(Flag: Boolean; WithRow: Boolean)
    var
        Head: Record "LT PEM Head";
        CallerLine: Record "LT PEM Line";
        HostPage: Page "LT PKL Card";
    begin
        Initialize(Head, CallerLine, Flag, WithRow);
        HostPage.SetRecord(Head);
        HostPage.RunModal();
    end;

    local procedure RunVariableLockedCard(Flag: Boolean; WithRow: Boolean)
    var
        Head: Record "LT PEM Head";
        CallerLine: Record "LT PEM Line";
        HostPage: Page "LT PKL Card";
    begin
        Initialize(Head, CallerLine, Flag, WithRow);
        HostPage.Editable(false);
        HostPage.SetRecord(Head);
        HostPage.RunModal();
    end;

    local procedure RunDrillDownCard(Flag: Boolean; WithRow: Boolean)
    var
        Head: Record "LT PEM Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PKL Caller";
    begin
        Initialize(Head, CallerLine, Flag, WithRow);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.DrillCard.DrillDown();
        Caller.Close();
    end;

    local procedure RunLookupCard(Flag: Boolean; WithRow: Boolean)
    var
        Head: Record "LT PEM Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PKL Caller";
    begin
        Initialize(Head, CallerLine, Flag, WithRow);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.LookupCard.Lookup();
        Caller.Close();
    end;

    local procedure RunOpenEditCard(Flag: Boolean; WithRow: Boolean)
    var
        Head: Record "LT PEM Head";
        CallerLine: Record "LT PEM Line";
        Host: TestPage "LT PKL Card";
    begin
        Initialize(Head, CallerLine, Flag, WithRow);
        Host.OpenEdit();
        Host.GoToRecord(Head);
        UseCard(Host);
        Host.Close();
    end;

    local procedure RunOpenViewCard(Flag: Boolean; WithRow: Boolean)
    var
        Head: Record "LT PEM Head";
        CallerLine: Record "LT PEM Line";
        Host: TestPage "LT PKL Card";
    begin
        Initialize(Head, CallerLine, Flag, WithRow);
        Host.OpenView();
        Host.GoToRecord(Head);
        UseCard(Host);
        Host.Close();
    end;

    local procedure RunRunViewCard(Flag: Boolean; WithRow: Boolean)
    var
        Head: Record "LT PEM Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PKL Caller";
    begin
        Initialize(Head, CallerLine, Flag, WithRow);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.ViewCard.Invoke();
        Caller.Close();
    end;

    local procedure RunRunModalDocument(Flag: Boolean; WithRow: Boolean)
    var
        Head: Record "LT PEM Head";
        CallerLine: Record "LT PEM Line";
    begin
        Initialize(Head, CallerLine, Flag, WithRow);
        Page.RunModal(Page::"LT PKL Document", Head);
    end;

    local procedure RunVariableDocument(Flag: Boolean; WithRow: Boolean)
    var
        Head: Record "LT PEM Head";
        CallerLine: Record "LT PEM Line";
        HostPage: Page "LT PKL Document";
    begin
        Initialize(Head, CallerLine, Flag, WithRow);
        HostPage.SetRecord(Head);
        HostPage.RunModal();
    end;

    local procedure RunVariableLockedDocument(Flag: Boolean; WithRow: Boolean)
    var
        Head: Record "LT PEM Head";
        CallerLine: Record "LT PEM Line";
        HostPage: Page "LT PKL Document";
    begin
        Initialize(Head, CallerLine, Flag, WithRow);
        HostPage.Editable(false);
        HostPage.SetRecord(Head);
        HostPage.RunModal();
    end;

    local procedure RunDrillDownDocument(Flag: Boolean; WithRow: Boolean)
    var
        Head: Record "LT PEM Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PKL Caller";
    begin
        Initialize(Head, CallerLine, Flag, WithRow);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.DrillDocument.DrillDown();
        Caller.Close();
    end;

    local procedure RunLookupDocument(Flag: Boolean; WithRow: Boolean)
    var
        Head: Record "LT PEM Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PKL Caller";
    begin
        Initialize(Head, CallerLine, Flag, WithRow);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.LookupDocument.Lookup();
        Caller.Close();
    end;

    local procedure RunOpenEditDocument(Flag: Boolean; WithRow: Boolean)
    var
        Head: Record "LT PEM Head";
        CallerLine: Record "LT PEM Line";
        Host: TestPage "LT PKL Document";
    begin
        Initialize(Head, CallerLine, Flag, WithRow);
        Host.OpenEdit();
        Host.GoToRecord(Head);
        UseDocument(Host);
        Host.Close();
    end;

    local procedure RunOpenViewDocument(Flag: Boolean; WithRow: Boolean)
    var
        Head: Record "LT PEM Head";
        CallerLine: Record "LT PEM Line";
        Host: TestPage "LT PKL Document";
    begin
        Initialize(Head, CallerLine, Flag, WithRow);
        Host.OpenView();
        Host.GoToRecord(Head);
        UseDocument(Host);
        Host.Close();
    end;

    local procedure RunRunViewDocument(Flag: Boolean; WithRow: Boolean)
    var
        Head: Record "LT PEM Head";
        CallerLine: Record "LT PEM Line";
        Caller: TestPage "LT PKL Caller";
    begin
        Initialize(Head, CallerLine, Flag, WithRow);
        Caller.OpenEdit();
        Caller.GoToRecord(CallerLine);
        Caller.ViewDocument.Invoke();
        Caller.Close();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartLock_Card_RunModal_HostNone_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'None');
        RunRunModalCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunModalCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunModalCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunModalCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartLock_Card_RunModal_HostNone_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'Open');
        RunRunModalCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunModalCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunModalCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunModalCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag NYNYNYY Both YYYYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag NYNYNYY EnFlag NYNYNYY Both NYNYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag NYNYNYY Both YYYYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag NYNYNYY EnFlag NYNYNYY Both NYNYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartLock_Card_RunModal_HostNone_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'Action');
        RunRunModalCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunModalCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunModalCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunModalCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartLock_Card_RunModal_HostOpen_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'None');
        RunRunModalCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunModalCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunModalCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunModalCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYN');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYN');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYN');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYN');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYN');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYN');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYN');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartLock_Card_RunModal_HostOpen_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'Open');
        RunRunModalCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunModalCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunModalCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunModalCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYN');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYN');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYN');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYN');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYN');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYN');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYN');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartLock_Card_RunModal_HostOpen_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'Action');
        RunRunModalCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunModalCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunModalCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunModalCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYN');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYN');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYN');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYN');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYN');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYN');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYN');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartLock_Card_RunModal_HostAction_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'None');
        RunRunModalCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunModalCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunModalCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunModalCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartLock_Card_RunModal_HostAction_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'Open');
        RunRunModalCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunModalCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunModalCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunModalCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag NYNYNYY Both YYYYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag NYNYNYY EnFlag NYNYNYY Both NYNYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag NYNYNYY Both YYYYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag NYNYNYY EnFlag NYNYNYY Both NYNYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartLock_Card_RunModal_HostAction_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'Action');
        RunRunModalCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunModalCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunModalCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunModalCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartLock_Card_Variable_HostNone_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'None');
        RunVariableCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunVariableCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunVariableCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunVariableCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartLock_Card_Variable_HostNone_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'Open');
        RunVariableCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunVariableCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunVariableCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunVariableCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag NYNYNYY Both YYYYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag NYNYNYY EnFlag NYNYNYY Both NYNYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag NYNYNYY Both YYYYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag NYNYNYY EnFlag NYNYNYY Both NYNYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartLock_Card_Variable_HostNone_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'Action');
        RunVariableCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunVariableCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunVariableCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunVariableCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartLock_Card_Variable_HostOpen_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'None');
        RunVariableCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunVariableCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunVariableCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunVariableCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYN');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYN');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYN');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYN');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYN');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYN');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYN');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartLock_Card_Variable_HostOpen_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'Open');
        RunVariableCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunVariableCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunVariableCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunVariableCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYN');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYN');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYN');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYN');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYN');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYN');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYN');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartLock_Card_Variable_HostOpen_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'Action');
        RunVariableCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunVariableCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunVariableCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunVariableCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYN');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYN');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYN');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYN');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYN');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYN');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYN');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartLock_Card_Variable_HostVar_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Var', 'None');
        RunVariableLockedCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunVariableLockedCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunVariableLockedCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunVariableLockedCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYN');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYN');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYN');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYN');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYN');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYN');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYN');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartLock_Card_Variable_HostVar_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Var', 'Open');
        RunVariableLockedCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunVariableLockedCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunVariableLockedCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunVariableLockedCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYN');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYN');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYN');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYN');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYN');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYN');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYN');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartLock_Card_Variable_HostVar_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Var', 'Action');
        RunVariableLockedCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunVariableLockedCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunVariableLockedCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunVariableLockedCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYN');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYN');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYN');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYN');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYN');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYN');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYN');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartLock_Card_Variable_HostAction_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'None');
        RunVariableCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunVariableCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunVariableCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunVariableCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartLock_Card_Variable_HostAction_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'Open');
        RunVariableCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunVariableCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunVariableCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunVariableCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag NYNYNYY Both YYYYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag NYNYNYY EnFlag NYNYNYY Both NYNYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag NYNYNYY Both YYYYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag NYNYNYY EnFlag NYNYNYY Both NYNYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartLock_Card_Variable_HostAction_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'Action');
        RunVariableCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunVariableCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunVariableCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunVariableCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartLock_Card_DrillDown_HostNone_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'None');
        RunDrillDownCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunDrillDownCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunDrillDownCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunDrillDownCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartLock_Card_DrillDown_HostNone_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'Open');
        RunDrillDownCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunDrillDownCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunDrillDownCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunDrillDownCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartLock_Card_DrillDown_HostNone_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'Action');
        RunDrillDownCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunDrillDownCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunDrillDownCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunDrillDownCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartLock_Card_DrillDown_HostOpen_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'None');
        RunDrillDownCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunDrillDownCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunDrillDownCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunDrillDownCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartLock_Card_DrillDown_HostOpen_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'Open');
        RunDrillDownCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunDrillDownCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunDrillDownCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunDrillDownCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartLock_Card_DrillDown_HostOpen_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'Action');
        RunDrillDownCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunDrillDownCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunDrillDownCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunDrillDownCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartLock_Card_DrillDown_HostAction_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'None');
        RunDrillDownCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunDrillDownCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunDrillDownCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunDrillDownCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartLock_Card_DrillDown_HostAction_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'Open');
        RunDrillDownCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunDrillDownCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunDrillDownCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunDrillDownCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartLock_Card_DrillDown_HostAction_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'Action');
        RunDrillDownCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunDrillDownCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunDrillDownCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunDrillDownCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartLock_Card_Lookup_HostNone_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'None');
        RunLookupCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunLookupCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunLookupCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunLookupCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartLock_Card_Lookup_HostNone_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'Open');
        RunLookupCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunLookupCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunLookupCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunLookupCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartLock_Card_Lookup_HostNone_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'Action');
        RunLookupCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunLookupCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunLookupCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunLookupCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartLock_Card_Lookup_HostOpen_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'None');
        RunLookupCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunLookupCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunLookupCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunLookupCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYN');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYN');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYN');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYN');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYN');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYN');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYN');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartLock_Card_Lookup_HostOpen_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'Open');
        RunLookupCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunLookupCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunLookupCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunLookupCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYN');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYN');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYN');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYN');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYN');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYN');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYN');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartLock_Card_Lookup_HostOpen_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'Action');
        RunLookupCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunLookupCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunLookupCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunLookupCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYN');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYN');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYN');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYN');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYN');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYN');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYN');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartLock_Card_Lookup_HostAction_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'None');
        RunLookupCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunLookupCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunLookupCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunLookupCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartLock_Card_Lookup_HostAction_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'Open');
        RunLookupCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunLookupCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunLookupCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunLookupCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartLock_Card_Lookup_HostAction_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'Action');
        RunLookupCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunLookupCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunLookupCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunLookupCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Card_OpenEdit_HostNone_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'None');
        RunOpenEditCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenEditCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenEditCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenEditCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Card_OpenEdit_HostNone_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'Open');
        RunOpenEditCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenEditCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenEditCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenEditCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag NYNYNYY Both YYYYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag NYNYNYY EnFlag NYNYNYY Both NYNYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag NYNYNYY Both YYYYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag NYNYNYY EnFlag NYNYNYY Both NYNYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Card_OpenEdit_HostNone_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'Action');
        RunOpenEditCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenEditCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenEditCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenEditCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Card_OpenEdit_HostOpen_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'None');
        RunOpenEditCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenEditCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenEditCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenEditCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYN');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYN');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYN');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYN');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYN');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYN');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYN');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Card_OpenEdit_HostOpen_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'Open');
        RunOpenEditCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenEditCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenEditCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenEditCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYN');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYN');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYN');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYN');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYN');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYN');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYN');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Card_OpenEdit_HostOpen_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'Action');
        RunOpenEditCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenEditCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenEditCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenEditCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYN');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYN');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYN');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYN');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYN');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYN');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYN');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Card_OpenEdit_HostAction_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'None');
        RunOpenEditCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenEditCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenEditCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenEditCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Card_OpenEdit_HostAction_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'Open');
        RunOpenEditCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenEditCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenEditCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenEditCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag NYNYNYY Both YYYYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag NYNYNYY EnFlag NYNYNYY Both NYNYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag NYNYNYY Both YYYYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag NYNYNYY EnFlag NYNYNYY Both NYNYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Card_OpenEdit_HostAction_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'Action');
        RunOpenEditCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenEditCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenEditCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenEditCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Card_OpenView_HostNone_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'None');
        RunOpenViewCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenViewCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenViewCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenViewCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Card_OpenView_HostNone_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'Open');
        RunOpenViewCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenViewCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenViewCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenViewCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Card_OpenView_HostNone_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'Action');
        RunOpenViewCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenViewCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenViewCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenViewCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Card_OpenView_HostOpen_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'None');
        RunOpenViewCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenViewCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenViewCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenViewCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Card_OpenView_HostOpen_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'Open');
        RunOpenViewCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenViewCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenViewCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenViewCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Card_OpenView_HostOpen_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'Action');
        RunOpenViewCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenViewCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenViewCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenViewCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Card_OpenView_HostAction_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'None');
        RunOpenViewCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenViewCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenViewCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenViewCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Card_OpenView_HostAction_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'Open');
        RunOpenViewCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenViewCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenViewCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenViewCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Card_OpenView_HostAction_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'Action');
        RunOpenViewCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenViewCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenViewCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenViewCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartLock_Card_RunView_HostNone_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'None');
        RunRunViewCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunViewCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunViewCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunViewCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartLock_Card_RunView_HostNone_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'Open');
        RunRunViewCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunViewCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunViewCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunViewCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartLock_Card_RunView_HostNone_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'Action');
        RunRunViewCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunViewCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunViewCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunViewCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartLock_Card_RunView_HostOpen_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'None');
        RunRunViewCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunViewCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunViewCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunViewCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartLock_Card_RunView_HostOpen_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'Open');
        RunRunViewCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunViewCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunViewCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunViewCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartLock_Card_RunView_HostOpen_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'Action');
        RunRunViewCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunViewCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunViewCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunViewCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartLock_Card_RunView_HostAction_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'None');
        RunRunViewCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunViewCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunViewCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunViewCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartLock_Card_RunView_HostAction_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'Open');
        RunRunViewCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunViewCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunViewCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunViewCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartLock_Card_RunView_HostAction_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'Action');
        RunRunViewCard(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunViewCard(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunViewCard(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunViewCard(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartLock_Document_RunModal_HostNone_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'None');
        RunRunModalDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunModalDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunModalDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunModalDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartLock_Document_RunModal_HostNone_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'Open');
        RunRunModalDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunModalDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunModalDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunModalDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag NYNYNYY Both YYYYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag NYNYNYY EnFlag NYNYNYY Both NYNYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag NYNYNYY Both YYYYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag NYNYNYY EnFlag NYNYNYY Both NYNYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartLock_Document_RunModal_HostNone_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'Action');
        RunRunModalDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunModalDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunModalDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunModalDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartLock_Document_RunModal_HostOpen_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'None');
        RunRunModalDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunModalDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunModalDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunModalDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYN');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYN');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYN');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYN');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYN');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYN');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYN');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartLock_Document_RunModal_HostOpen_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'Open');
        RunRunModalDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunModalDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunModalDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunModalDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYN');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYN');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYN');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYN');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYN');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYN');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYN');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartLock_Document_RunModal_HostOpen_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'Action');
        RunRunModalDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunModalDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunModalDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunModalDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYN');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYN');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYN');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYN');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYN');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYN');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYN');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartLock_Document_RunModal_HostAction_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'None');
        RunRunModalDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunModalDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunModalDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunModalDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartLock_Document_RunModal_HostAction_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'Open');
        RunRunModalDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunModalDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunModalDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunModalDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag NYNYNYY Both YYYYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag NYNYNYY EnFlag NYNYNYY Both NYNYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag NYNYNYY Both YYYYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag NYNYNYY EnFlag NYNYNYY Both NYNYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartLock_Document_RunModal_HostAction_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'Action');
        RunRunModalDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunModalDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunModalDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunModalDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartLock_Document_Variable_HostNone_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'None');
        RunVariableDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunVariableDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunVariableDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunVariableDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartLock_Document_Variable_HostNone_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'Open');
        RunVariableDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunVariableDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunVariableDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunVariableDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag NYNYNYY Both YYYYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag NYNYNYY EnFlag NYNYNYY Both NYNYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag NYNYNYY Both YYYYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag NYNYNYY EnFlag NYNYNYY Both NYNYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartLock_Document_Variable_HostNone_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'Action');
        RunVariableDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunVariableDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunVariableDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunVariableDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartLock_Document_Variable_HostOpen_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'None');
        RunVariableDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunVariableDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunVariableDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunVariableDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYN');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYN');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYN');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYN');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYN');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYN');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYN');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartLock_Document_Variable_HostOpen_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'Open');
        RunVariableDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunVariableDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunVariableDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunVariableDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYN');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYN');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYN');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYN');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYN');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYN');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYN');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartLock_Document_Variable_HostOpen_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'Action');
        RunVariableDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunVariableDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunVariableDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunVariableDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYN');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYN');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYN');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYN');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYN');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYN');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYN');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartLock_Document_Variable_HostVar_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Var', 'None');
        RunVariableLockedDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunVariableLockedDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunVariableLockedDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunVariableLockedDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYN');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYN');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYN');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYN');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYN');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYN');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYN');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartLock_Document_Variable_HostVar_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Var', 'Open');
        RunVariableLockedDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunVariableLockedDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunVariableLockedDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunVariableLockedDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYN');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYN');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYN');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYN');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYN');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYN');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYN');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartLock_Document_Variable_HostVar_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Var', 'Action');
        RunVariableLockedDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunVariableLockedDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunVariableLockedDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunVariableLockedDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYN');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYN');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYN');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYN');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYN');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYN');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYN');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartLock_Document_Variable_HostAction_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'None');
        RunVariableDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunVariableDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunVariableDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunVariableDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartLock_Document_Variable_HostAction_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'Open');
        RunVariableDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunVariableDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunVariableDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunVariableDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag NYNYNYY Both YYYYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag NYNYNYY EnFlag NYNYNYY Both NYNYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag NYNYNYY Both YYYYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag NYNYNYY EnFlag NYNYNYY Both NYNYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartLock_Document_Variable_HostAction_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'Action');
        RunVariableDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunVariableDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunVariableDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunVariableDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartLock_Document_DrillDown_HostNone_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'None');
        RunDrillDownDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunDrillDownDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunDrillDownDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunDrillDownDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartLock_Document_DrillDown_HostNone_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'Open');
        RunDrillDownDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunDrillDownDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunDrillDownDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunDrillDownDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartLock_Document_DrillDown_HostNone_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'Action');
        RunDrillDownDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunDrillDownDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunDrillDownDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunDrillDownDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartLock_Document_DrillDown_HostOpen_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'None');
        RunDrillDownDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunDrillDownDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunDrillDownDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunDrillDownDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartLock_Document_DrillDown_HostOpen_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'Open');
        RunDrillDownDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunDrillDownDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunDrillDownDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunDrillDownDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartLock_Document_DrillDown_HostOpen_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'Action');
        RunDrillDownDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunDrillDownDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunDrillDownDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunDrillDownDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartLock_Document_DrillDown_HostAction_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'None');
        RunDrillDownDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunDrillDownDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunDrillDownDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunDrillDownDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartLock_Document_DrillDown_HostAction_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'Open');
        RunDrillDownDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunDrillDownDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunDrillDownDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunDrillDownDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartLock_Document_DrillDown_HostAction_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'Action');
        RunDrillDownDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunDrillDownDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunDrillDownDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunDrillDownDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartLock_Document_Lookup_HostNone_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'None');
        RunLookupDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunLookupDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunLookupDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunLookupDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartLock_Document_Lookup_HostNone_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'Open');
        RunLookupDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunLookupDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunLookupDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunLookupDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartLock_Document_Lookup_HostNone_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'Action');
        RunLookupDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunLookupDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunLookupDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunLookupDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartLock_Document_Lookup_HostOpen_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'None');
        RunLookupDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunLookupDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunLookupDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunLookupDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYN');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYN');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYN');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYN');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYN');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYN');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYN');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartLock_Document_Lookup_HostOpen_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'Open');
        RunLookupDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunLookupDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunLookupDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunLookupDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYN');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYN');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYN');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYN');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYN');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYN');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYN');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartLock_Document_Lookup_HostOpen_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'Action');
        RunLookupDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunLookupDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunLookupDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunLookupDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYN');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYN');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYN');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYN');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYN');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYN');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYN');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartLock_Document_Lookup_HostAction_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'None');
        RunLookupDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunLookupDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunLookupDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunLookupDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartLock_Document_Lookup_HostAction_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'Open');
        RunLookupDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunLookupDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunLookupDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunLookupDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartLock_Document_Lookup_HostAction_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'Action');
        RunLookupDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunLookupDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunLookupDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunLookupDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Document_OpenEdit_HostNone_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'None');
        RunOpenEditDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenEditDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenEditDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenEditDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Document_OpenEdit_HostNone_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'Open');
        RunOpenEditDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenEditDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenEditDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenEditDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag NYNYNYY Both YYYYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag NYNYNYY EnFlag NYNYNYY Both NYNYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag NYNYNYY Both YYYYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag NYNYNYY EnFlag NYNYNYY Both NYNYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Document_OpenEdit_HostNone_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'Action');
        RunOpenEditDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenEditDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenEditDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenEditDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Document_OpenEdit_HostOpen_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'None');
        RunOpenEditDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenEditDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenEditDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenEditDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYN');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYN');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYN');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYN');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYN');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYN');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYN');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Document_OpenEdit_HostOpen_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'Open');
        RunOpenEditDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenEditDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenEditDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenEditDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYN');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYN');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYN');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYN');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYN');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYN');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYN');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Document_OpenEdit_HostOpen_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'Action');
        RunOpenEditDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenEditDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenEditDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenEditDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYN');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYN');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYN');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYN');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYN');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYN');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYN');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYN');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Document_OpenEdit_HostAction_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'None');
        RunOpenEditDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenEditDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenEditDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenEditDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Document_OpenEdit_HostAction_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'Open');
        RunOpenEditDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenEditDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenEditDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenEditDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag NYNYNYY Both YYYYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag NYNYNYY EnFlag NYNYNYY Both NYNYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag NYNYNYY Both YYYYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag NYNYNYY EnFlag NYNYNYY Both NYNYNYY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNNNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNNNNNY EdOn NYNYNYY EnOn NYNYNYY Plain NYNYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Document_OpenEdit_HostAction_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'Action');
        RunOpenEditDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenEditDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenEditDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenEditDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false open host', 'YYYY');
        Observer.Expect('row false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row false turned host', 'YYYY');
        Observer.Expect('row true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true open host', 'YYYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('row true turned host', 'YYYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false open host', 'YYYY');
        Observer.Expect('empty false turned', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty false turned host', 'YYYY');
        Observer.Expect('empty true open', 'EdFlag YYYYNYY EnFlag YYYYNYY Both YYYYNYY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true open host', 'YYYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag YNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff YNYNNNY EdOn YYYYNYY EnOn YYYYNYY Plain YYYYNYY');
        Observer.Expect('empty true turned host', 'YYYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Document_OpenView_HostNone_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'None');
        RunOpenViewDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenViewDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenViewDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenViewDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Document_OpenView_HostNone_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'Open');
        RunOpenViewDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenViewDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenViewDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenViewDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Document_OpenView_HostNone_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'Action');
        RunOpenViewDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenViewDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenViewDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenViewDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Document_OpenView_HostOpen_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'None');
        RunOpenViewDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenViewDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenViewDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenViewDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Document_OpenView_HostOpen_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'Open');
        RunOpenViewDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenViewDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenViewDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenViewDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Document_OpenView_HostOpen_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'Action');
        RunOpenViewDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenViewDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenViewDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenViewDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Document_OpenView_HostAction_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'None');
        RunOpenViewDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenViewDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenViewDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenViewDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Document_OpenView_HostAction_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'Open');
        RunOpenViewDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenViewDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenViewDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenViewDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    procedure PartLock_Document_OpenView_HostAction_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'Action');
        RunOpenViewDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunOpenViewDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunOpenViewDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunOpenViewDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartLock_Document_RunView_HostNone_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'None');
        RunRunViewDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunViewDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunViewDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunViewDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartLock_Document_RunView_HostNone_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'Open');
        RunRunViewDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunViewDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunViewDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunViewDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartLock_Document_RunView_HostNone_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('None', 'Action');
        RunRunViewDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunViewDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunViewDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunViewDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartLock_Document_RunView_HostOpen_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'None');
        RunRunViewDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunViewDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunViewDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunViewDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartLock_Document_RunView_HostOpen_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'Open');
        RunRunViewDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunViewDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunViewDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunViewDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartLock_Document_RunView_HostOpen_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Open', 'Action');
        RunRunViewDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunViewDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunViewDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunViewDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartLock_Document_RunView_HostAction_PartNone()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'None');
        RunRunViewDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunViewDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunViewDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunViewDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartLock_Document_RunView_HostAction_PartOpen()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'Open');
        RunRunViewDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunViewDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunViewDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunViewDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartLock_Document_RunView_HostAction_PartAction()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Mode.SetLocks('Action', 'Action');
        RunRunViewDocument(false, true);
        Observer.Observe('row false open', Mode.Take(1));
        Observer.Observe('row false open host', Mode.Take(2));
        Observer.Observe('row false turned', Mode.Take(3));
        Observer.Observe('row false turned host', Mode.Take(4));
        RunRunViewDocument(true, true);
        Observer.Observe('row true open', Mode.Take(1));
        Observer.Observe('row true open host', Mode.Take(2));
        Observer.Observe('row true turned', Mode.Take(3));
        Observer.Observe('row true turned host', Mode.Take(4));
        RunRunViewDocument(false, false);
        Observer.Observe('empty false open', Mode.Take(1));
        Observer.Observe('empty false open host', Mode.Take(2));
        Observer.Observe('empty false turned', Mode.Take(3));
        Observer.Observe('empty false turned host', Mode.Take(4));
        RunRunViewDocument(true, false);
        Observer.Observe('empty true open', Mode.Take(1));
        Observer.Observe('empty true open host', Mode.Take(2));
        Observer.Observe('empty true turned', Mode.Take(3));
        Observer.Observe('empty true turned host', Mode.Take(4));
        Observer.Expect('row false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false open host', 'NNYY');
        Observer.Expect('row false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row false turned host', 'NNYY');
        Observer.Expect('row true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true open host', 'NNYY');
        Observer.Expect('row true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('row true turned host', 'NNYY');
        Observer.Expect('empty false open', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false open host', 'NNYY');
        Observer.Expect('empty false turned', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty false turned host', 'NNYY');
        Observer.Expect('empty true open', 'EdFlag NYYYNYY EnFlag NYYYNYY Both NYYYNYY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true open host', 'NNYY');
        Observer.Expect('empty true turned', 'EdFlag NYNYNYY EnFlag NNYNNNY Both NNNNNNY EdOff NYNYNYY EnOff NNYNNNY EdOn NYYYNYY EnOn NYYYNYY Plain NYYYNYY');
        Observer.Expect('empty true turned host', 'NNYY');
        Observer.Verify();
    end;
}
