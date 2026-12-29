// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-editable-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); tables "LT PEM Line" and "LT PEM Head" (PartEditableMatrix.al); own pages and codeunits 50207 - 50212.
// local object: the way code opens the host, the part controls' Editable and Enabled and what the host sets in OnOpenPage are what the tests measure.
// Probe (al-runner issue 6924, next to 10709): what Editable() and Enabled() of a field of a part say behind Editable = <page variable> on the part control when
//   AL code opens the host. PartEditableMatrix.al, PartEditableFlips.al and PartEditableExprSources.al open every host with OpenEdit or OpenView of the test.
//   The reporter's host is a Card with a source table that an action of another page opens with Page.RunModal; its OnOpenPage sets the variable and CurrPage.Editable.
// Area (one test per cell):
//   host: Card or Document with a source table; every part is a ListPart linked by SubPageLink;
//   opened by: Page.RunModal(Id, Rec); a page variable with SetRecord and RunModal, without and with LookupMode(true), and with Editable(false) before RunModal;
//   Page.Run(Id, Rec) with a page handler, and with Trap; an action of another page with Page.RunModal in its code (the reporter's route), and with RunObject; OpenEdit (control);
//   the variable: false or true, set in OnOpenPage;
//   CurrPage.Editable in OnOpenPage: not set, or (routes Page.RunModal(Id, Rec), the action, OpenEdit) set to true or to false;
//   rows in the part: one, or none (routes Page.RunModal(Id, Rec), the action, OpenEdit).
// Observed, at the open and after a host action that turns the variable around: per part control <Quantity Editable()><Quantity Enabled()><Free Editable()>
//   <Free Enabled()><"No." Editable()><"No." Enabled()> as Y or N. Quantity is a field of Rec, Free shows a page variable, "No." has Editable = false. Part controls: EdFlag (Editable = Flag), EnFlag (Enabled = Flag),
//   EdLit (Editable = false), Plain (no property). host: Editable() of the page and of a host field with Editable = not Flag.
// Not measured: a CardPart, unlinked parts, a host without a source table, List and Worksheet hosts, a part in a group.
// Results (BC 27.5, 28.5 and 29.0 gave the same values; one rule fits all 72 cells):
//   - The way the host is opened, the page type and the number of rows in the part change nothing: every route reads as OpenEdit does.
//   - Part control EdFlag: with the variable false no field of the part is editable, Free included; with true the fields read as in the part Plain.
//     Enabled() stays true for all three fields.
//   - Part control EnFlag: with the variable false no field is enabled; Editable() reads as in the part Plain. "No." is never editable.
//   - EdLit reads as EdFlag with the variable false.
//   - After the host action has turned the variable around, the parts read as if the page had opened with the new value.
//   - CurrPage.Editable := true changes nothing. CurrPage.Editable := false and Editable(false) of the page variable make Quantity not editable in every part,
//     but Free, which shows a page variable, stays editable where the part control allows it.
// BC versions: 27, 28, 29

page 50207 "LT PMH Lines"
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

    trigger OnAfterGetRecord()
    begin
        FreeValue := Rec.Quantity;
    end;

    var
        FreeValue: Decimal;
}

page 50208 "LT PMH Card"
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
                field(OpenF; Rec.Open) { ApplicationArea = All; Editable = not Flag; }
            }
            part(EdFlag; "LT PMH Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EnFlag; "LT PMH Lines")
            {
                ApplicationArea = All;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EdLit; "LT PMH Lines")
            {
                ApplicationArea = All;
                Editable = false;
                SubPageLink = Head = field("No.");
            }
            part(Plain; "LT PMH Lines")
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
        }
    }

    trigger OnOpenPage()
    begin
        Flag := Mode.GetFlag();
        case Mode.GetPageEditable() of
            'true':
                CurrPage.Editable := true;
            'false':
                CurrPage.Editable := false;
        end;
    end;

    var
        Mode: Codeunit "LT PMH Mode";
        Flag: Boolean;
}

page 50209 "LT PMH Document"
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
                field(OpenF; Rec.Open) { ApplicationArea = All; Editable = not Flag; }
            }
            part(EdFlag; "LT PMH Lines")
            {
                ApplicationArea = All;
                Editable = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EnFlag; "LT PMH Lines")
            {
                ApplicationArea = All;
                Enabled = Flag;
                SubPageLink = Head = field("No.");
            }
            part(EdLit; "LT PMH Lines")
            {
                ApplicationArea = All;
                Editable = false;
                SubPageLink = Head = field("No.");
            }
            part(Plain; "LT PMH Lines")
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
        }
    }

    trigger OnOpenPage()
    begin
        Flag := Mode.GetFlag();
        case Mode.GetPageEditable() of
            'true':
                CurrPage.Editable := true;
            'false':
                CurrPage.Editable := false;
        end;
    end;

    var
        Mode: Codeunit "LT PMH Mode";
        Flag: Boolean;
}

page 50210 "LT PMH Caller"
{
    PageType = Card;
    SourceTable = "LT PEM Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(NoF; Rec."No.") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CodeCard)
            {
                ApplicationArea = All;
                Caption = 'Code Card';

                trigger OnAction()
                begin
                    Page.RunModal(Page::"LT PMH Card", Rec);
                end;
            }
            action(CodeDocument)
            {
                ApplicationArea = All;
                Caption = 'Code Document';

                trigger OnAction()
                begin
                    Page.RunModal(Page::"LT PMH Document", Rec);
                end;
            }
            action(ObjectCard)
            {
                ApplicationArea = All;
                Caption = 'Object Card';
                RunObject = page "LT PMH Card";
                RunPageLink = "No." = field("No.");
            }
            action(ObjectDocument)
            {
                ApplicationArea = All;
                Caption = 'Object Document';
                RunObject = page "LT PMH Document";
                RunPageLink = "No." = field("No.");
            }
        }
    }
}

codeunit 50211 "LT PMH Mode"
{
    SingleInstance = true;

    var
        FlagValue: Boolean;
        PageEditable: Text;
        Results: List of [Text];

    procedure SetMode(NewFlag: Boolean; NewPageEditable: Text)
    begin
        FlagValue := NewFlag;
        PageEditable := NewPageEditable;
        Clear(Results);
    end;

    procedure GetFlag(): Boolean
    begin
        exit(FlagValue);
    end;

    procedure GetPageEditable(): Text
    begin
        exit(PageEditable);
    end;

    procedure Add(Value: Text)
    begin
        Results.Add(Value);
    end;

    procedure ObserveAll(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('reads', Format(Results.Count()));
        if Results.Count() > 0 then
            Observer.Observe('open', Results.Get(1));
        if Results.Count() > 1 then
            Observer.Observe('turned', Results.Get(2));
    end;
}

codeunit 50212 "LT PMH Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Mode: Codeunit "LT PMH Mode";

    local procedure Initialize(var Head: Record "LT PEM Head"; Flag: Boolean; PageEditable: Text; WithRow: Boolean)
    var
        Line: Record "LT PEM Line";
    begin
        Line.DeleteAll(false);
        Head.DeleteAll(false);
        Head.Init();
        Head."No." := 'H1';
        Head.Insert(false);
        if WithRow then begin
            Line.Init();
            Line."No." := 'L1';
            Line.Quantity := 1;
            Line.Head := 'H1';
            Line.Insert(false);
        end;
        Mode.SetMode(Flag, PageEditable);
    end;

    local procedure YN(Value: Boolean): Text
    begin
        if Value then
            exit('Y');
        exit('N');
    end;

    local procedure ReadCard(var Host: TestPage "LT PMH Card"): Text
    begin
        exit(
            'EdFlag ' + YN(Host.EdFlag.Quantity.Editable()) + YN(Host.EdFlag.Quantity.Enabled()) + YN(Host.EdFlag.Free.Editable()) + YN(Host.EdFlag.Free.Enabled()) + YN(Host.EdFlag."No.".Editable()) + YN(Host.EdFlag."No.".Enabled()) +
            ' EnFlag ' + YN(Host.EnFlag.Quantity.Editable()) + YN(Host.EnFlag.Quantity.Enabled()) + YN(Host.EnFlag.Free.Editable()) + YN(Host.EnFlag.Free.Enabled()) + YN(Host.EnFlag."No.".Editable()) + YN(Host.EnFlag."No.".Enabled()) +
            ' EdLit ' + YN(Host.EdLit.Quantity.Editable()) + YN(Host.EdLit.Quantity.Enabled()) + YN(Host.EdLit.Free.Editable()) + YN(Host.EdLit.Free.Enabled()) + YN(Host.EdLit."No.".Editable()) + YN(Host.EdLit."No.".Enabled()) +
            ' Plain ' + YN(Host.Plain.Quantity.Editable()) + YN(Host.Plain.Quantity.Enabled()) + YN(Host.Plain.Free.Editable()) + YN(Host.Plain.Free.Enabled()) + YN(Host.Plain."No.".Editable()) + YN(Host.Plain."No.".Enabled()) +
            ' host ' + YN(Host.Editable()) + YN(Host.OpenF.Editable()));
    end;

    local procedure ReadTwiceCard(var Host: TestPage "LT PMH Card")
    begin
        Mode.Add(ReadCard(Host));
        Host.TurnFlag.Invoke();
        Mode.Add(ReadCard(Host));
    end;

    [ModalPageHandler]
    procedure ModalCard(var Host: TestPage "LT PMH Card")
    begin
        ReadTwiceCard(Host);
    end;

    [PageHandler]
    procedure HandleCard(var Host: TestPage "LT PMH Card")
    begin
        ReadTwiceCard(Host);
    end;

    local procedure ReadDocument(var Host: TestPage "LT PMH Document"): Text
    begin
        exit(
            'EdFlag ' + YN(Host.EdFlag.Quantity.Editable()) + YN(Host.EdFlag.Quantity.Enabled()) + YN(Host.EdFlag.Free.Editable()) + YN(Host.EdFlag.Free.Enabled()) + YN(Host.EdFlag."No.".Editable()) + YN(Host.EdFlag."No.".Enabled()) +
            ' EnFlag ' + YN(Host.EnFlag.Quantity.Editable()) + YN(Host.EnFlag.Quantity.Enabled()) + YN(Host.EnFlag.Free.Editable()) + YN(Host.EnFlag.Free.Enabled()) + YN(Host.EnFlag."No.".Editable()) + YN(Host.EnFlag."No.".Enabled()) +
            ' EdLit ' + YN(Host.EdLit.Quantity.Editable()) + YN(Host.EdLit.Quantity.Enabled()) + YN(Host.EdLit.Free.Editable()) + YN(Host.EdLit.Free.Enabled()) + YN(Host.EdLit."No.".Editable()) + YN(Host.EdLit."No.".Enabled()) +
            ' Plain ' + YN(Host.Plain.Quantity.Editable()) + YN(Host.Plain.Quantity.Enabled()) + YN(Host.Plain.Free.Editable()) + YN(Host.Plain.Free.Enabled()) + YN(Host.Plain."No.".Editable()) + YN(Host.Plain."No.".Enabled()) +
            ' host ' + YN(Host.Editable()) + YN(Host.OpenF.Editable()));
    end;

    local procedure ReadTwiceDocument(var Host: TestPage "LT PMH Document")
    begin
        Mode.Add(ReadDocument(Host));
        Host.TurnFlag.Invoke();
        Mode.Add(ReadDocument(Host));
    end;

    [ModalPageHandler]
    procedure ModalDocument(var Host: TestPage "LT PMH Document")
    begin
        ReadTwiceDocument(Host);
    end;

    [PageHandler]
    procedure HandleDocument(var Host: TestPage "LT PMH Document")
    begin
        ReadTwiceDocument(Host);
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartEditable_Card_RunModal_FlagFalse_NoFieldEditable()
    // CLAIM: Card host opened by Page.RunModal(Id, Rec), the variable is false, one row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Head, false, '', true);
        Page.RunModal(Page::"LT PMH Card", Head);
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Expect('turned', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartEditable_Card_RunModal_FlagTrue_FieldsEditable()
    // CLAIM: Card host opened by Page.RunModal(Id, Rec), the variable is true, one row in the part: in the part EdFlag Quantity and Free are editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Head, true, '', true);
        Page.RunModal(Page::"LT PMH Card", Head);
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartEditable_Card_VariableRunModal_FlagFalse_NoFieldEditable()
    // CLAIM: Card host opened by SetRecord and RunModal of a page variable, the variable is false, one row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        HostPage: Page "LT PMH Card";
    begin
        Initialize(Head, false, '', true);
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Expect('turned', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartEditable_Card_VariableRunModal_FlagTrue_FieldsEditable()
    // CLAIM: Card host opened by SetRecord and RunModal of a page variable, the variable is true, one row in the part: in the part EdFlag Quantity and Free are editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        HostPage: Page "LT PMH Card";
    begin
        Initialize(Head, true, '', true);
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartEditable_Card_VariableLookupMode_FlagFalse_NoFieldEditable()
    // CLAIM: Card host opened by LookupMode(true), SetRecord and RunModal of a page variable, the variable is false, one row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        HostPage: Page "LT PMH Card";
    begin
        Initialize(Head, false, '', true);
        HostPage.LookupMode(true);
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Expect('turned', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartEditable_Card_VariableLookupMode_FlagTrue_FieldsEditable()
    // CLAIM: Card host opened by LookupMode(true), SetRecord and RunModal of a page variable, the variable is true, one row in the part: in the part EdFlag Quantity and Free are editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        HostPage: Page "LT PMH Card";
    begin
        Initialize(Head, true, '', true);
        HostPage.LookupMode(true);
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartEditable_Card_VariableEditableFalse_FlagFalse_NoFieldEditable()
    // CLAIM: Card host opened by Editable(false), SetRecord and RunModal of a page variable, the variable is false, one row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        HostPage: Page "LT PMH Card";
    begin
        Initialize(Head, false, '', true);
        HostPage.Editable(false);
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag NNYNNN EdLit NYNYNY Plain NYYYNY host NN');
        Observer.Expect('turned', 'EdFlag NYYYNY EnFlag NYYYNY EdLit NYNYNY Plain NYYYNY host NN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartEditable_Card_VariableEditableFalse_FlagTrue_OnlyPageVariableEditable()
    // CLAIM: Card host opened by Editable(false), SetRecord and RunModal of a page variable, the variable is true, one row in the part: in the part EdFlag Free is editable and Quantity is not at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        HostPage: Page "LT PMH Card";
    begin
        Initialize(Head, true, '', true);
        HostPage.Editable(false);
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYYYNY EnFlag NYYYNY EdLit NYNYNY Plain NYYYNY host NN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag NNYNNN EdLit NYNYNY Plain NYYYNY host NN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartEditable_Card_RunHandler_FlagFalse_NoFieldEditable()
    // CLAIM: Card host opened by Page.Run(Id, Rec) with a page handler, the variable is false, one row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Head, false, '', true);
        Page.Run(Page::"LT PMH Card", Head);
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Expect('turned', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartEditable_Card_RunHandler_FlagTrue_FieldsEditable()
    // CLAIM: Card host opened by Page.Run(Id, Rec) with a page handler, the variable is true, one row in the part: in the part EdFlag Quantity and Free are editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Head, true, '', true);
        Page.Run(Page::"LT PMH Card", Head);
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Verify();
    end;

    [Test]
    procedure PartEditable_Card_RunTrap_FlagFalse_NoFieldEditable()
    // CLAIM: Card host opened by Page.Run(Id, Rec) after Trap, the variable is false, one row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT PMH Card";
    begin
        Initialize(Head, false, '', true);
        Host.Trap();
        Page.Run(Page::"LT PMH Card", Head);
        ReadTwiceCard(Host);
        Host.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Expect('turned', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Verify();
    end;

    [Test]
    procedure PartEditable_Card_RunTrap_FlagTrue_FieldsEditable()
    // CLAIM: Card host opened by Page.Run(Id, Rec) after Trap, the variable is true, one row in the part: in the part EdFlag Quantity and Free are editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT PMH Card";
    begin
        Initialize(Head, true, '', true);
        Host.Trap();
        Page.Run(Page::"LT PMH Card", Head);
        ReadTwiceCard(Host);
        Host.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartEditable_Card_ActionCode_FlagFalse_NoFieldEditable()
    // CLAIM: Card host opened by an action of another page that calls Page.RunModal(Id, Rec), the variable is false, one row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Caller: TestPage "LT PMH Caller";
    begin
        Initialize(Head, false, '', true);
        Caller.OpenEdit();
        Caller.GoToRecord(Head);
        Caller.CodeCard.Invoke();
        Caller.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Expect('turned', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartEditable_Card_ActionCode_FlagTrue_FieldsEditable()
    // CLAIM: Card host opened by an action of another page that calls Page.RunModal(Id, Rec), the variable is true, one row in the part: in the part EdFlag Quantity and Free are editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Caller: TestPage "LT PMH Caller";
    begin
        Initialize(Head, true, '', true);
        Caller.OpenEdit();
        Caller.GoToRecord(Head);
        Caller.CodeCard.Invoke();
        Caller.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartEditable_Card_ActionRunObject_FlagFalse_NoFieldEditable()
    // CLAIM: Card host opened by an action of another page with RunObject, the variable is false, one row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Caller: TestPage "LT PMH Caller";
    begin
        Initialize(Head, false, '', true);
        Caller.OpenEdit();
        Caller.GoToRecord(Head);
        Caller.ObjectCard.Invoke();
        Caller.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Expect('turned', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartEditable_Card_ActionRunObject_FlagTrue_FieldsEditable()
    // CLAIM: Card host opened by an action of another page with RunObject, the variable is true, one row in the part: in the part EdFlag Quantity and Free are editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Caller: TestPage "LT PMH Caller";
    begin
        Initialize(Head, true, '', true);
        Caller.OpenEdit();
        Caller.GoToRecord(Head);
        Caller.ObjectCard.Invoke();
        Caller.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Verify();
    end;

    [Test]
    procedure PartEditable_Card_OpenEdit_FlagFalse_NoFieldEditable()
    // CLAIM: Card host opened by OpenEdit of the test (control), the variable is false, one row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT PMH Card";
    begin
        Initialize(Head, false, '', true);
        Host.OpenEdit();
        Host.GoToRecord(Head);
        ReadTwiceCard(Host);
        Host.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Expect('turned', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Verify();
    end;

    [Test]
    procedure PartEditable_Card_OpenEdit_FlagTrue_FieldsEditable()
    // CLAIM: Card host opened by OpenEdit of the test (control), the variable is true, one row in the part: in the part EdFlag Quantity and Free are editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT PMH Card";
    begin
        Initialize(Head, true, '', true);
        Host.OpenEdit();
        Host.GoToRecord(Head);
        ReadTwiceCard(Host);
        Host.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartEditable_Card_RunModal_FlagFalse_PageEditableTrue_NoFieldEditable()
    // CLAIM: Card host opened by Page.RunModal(Id, Rec), the variable is false, CurrPage.Editable := true in OnOpenPage, one row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Head, false, 'true', true);
        Page.RunModal(Page::"LT PMH Card", Head);
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Expect('turned', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartEditable_Card_RunModal_FlagFalse_PageEditableFalse_NoFieldEditable()
    // CLAIM: Card host opened by Page.RunModal(Id, Rec), the variable is false, CurrPage.Editable := false in OnOpenPage, one row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Head, false, 'false', true);
        Page.RunModal(Page::"LT PMH Card", Head);
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag NNYNNN EdLit NYNYNY Plain NYYYNY host NN');
        Observer.Expect('turned', 'EdFlag NYYYNY EnFlag NYYYNY EdLit NYNYNY Plain NYYYNY host NN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartEditable_Card_RunModal_FlagFalse_NoRow_NoFieldEditable()
    // CLAIM: Card host opened by Page.RunModal(Id, Rec), the variable is false, no row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Head, false, '', false);
        Page.RunModal(Page::"LT PMH Card", Head);
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Expect('turned', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartEditable_Card_RunModal_FlagTrue_PageEditableTrue_FieldsEditable()
    // CLAIM: Card host opened by Page.RunModal(Id, Rec), the variable is true, CurrPage.Editable := true in OnOpenPage, one row in the part: in the part EdFlag Quantity and Free are editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Head, true, 'true', true);
        Page.RunModal(Page::"LT PMH Card", Head);
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartEditable_Card_RunModal_FlagTrue_PageEditableFalse_OnlyPageVariableEditable()
    // CLAIM: Card host opened by Page.RunModal(Id, Rec), the variable is true, CurrPage.Editable := false in OnOpenPage, one row in the part: in the part EdFlag Free is editable and Quantity is not at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Head, true, 'false', true);
        Page.RunModal(Page::"LT PMH Card", Head);
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYYYNY EnFlag NYYYNY EdLit NYNYNY Plain NYYYNY host NN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag NNYNNN EdLit NYNYNY Plain NYYYNY host NN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartEditable_Card_RunModal_FlagTrue_NoRow_FieldsEditable()
    // CLAIM: Card host opened by Page.RunModal(Id, Rec), the variable is true, no row in the part: in the part EdFlag Quantity and Free are editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Head, true, '', false);
        Page.RunModal(Page::"LT PMH Card", Head);
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartEditable_Card_ActionCode_FlagFalse_PageEditableTrue_NoFieldEditable()
    // CLAIM: Card host opened by an action of another page that calls Page.RunModal(Id, Rec), the variable is false, CurrPage.Editable := true in OnOpenPage, one row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Caller: TestPage "LT PMH Caller";
    begin
        Initialize(Head, false, 'true', true);
        Caller.OpenEdit();
        Caller.GoToRecord(Head);
        Caller.CodeCard.Invoke();
        Caller.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Expect('turned', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartEditable_Card_ActionCode_FlagFalse_PageEditableFalse_NoFieldEditable()
    // CLAIM: Card host opened by an action of another page that calls Page.RunModal(Id, Rec), the variable is false, CurrPage.Editable := false in OnOpenPage, one row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Caller: TestPage "LT PMH Caller";
    begin
        Initialize(Head, false, 'false', true);
        Caller.OpenEdit();
        Caller.GoToRecord(Head);
        Caller.CodeCard.Invoke();
        Caller.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag NNYNNN EdLit NYNYNY Plain NYYYNY host NN');
        Observer.Expect('turned', 'EdFlag NYYYNY EnFlag NYYYNY EdLit NYNYNY Plain NYYYNY host NN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartEditable_Card_ActionCode_FlagFalse_NoRow_NoFieldEditable()
    // CLAIM: Card host opened by an action of another page that calls Page.RunModal(Id, Rec), the variable is false, no row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Caller: TestPage "LT PMH Caller";
    begin
        Initialize(Head, false, '', false);
        Caller.OpenEdit();
        Caller.GoToRecord(Head);
        Caller.CodeCard.Invoke();
        Caller.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Expect('turned', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartEditable_Card_ActionCode_FlagTrue_PageEditableTrue_FieldsEditable()
    // CLAIM: Card host opened by an action of another page that calls Page.RunModal(Id, Rec), the variable is true, CurrPage.Editable := true in OnOpenPage, one row in the part: in the part EdFlag Quantity and Free are editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Caller: TestPage "LT PMH Caller";
    begin
        Initialize(Head, true, 'true', true);
        Caller.OpenEdit();
        Caller.GoToRecord(Head);
        Caller.CodeCard.Invoke();
        Caller.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartEditable_Card_ActionCode_FlagTrue_PageEditableFalse_OnlyPageVariableEditable()
    // CLAIM: Card host opened by an action of another page that calls Page.RunModal(Id, Rec), the variable is true, CurrPage.Editable := false in OnOpenPage, one row in the part: in the part EdFlag Free is editable and Quantity is not at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Caller: TestPage "LT PMH Caller";
    begin
        Initialize(Head, true, 'false', true);
        Caller.OpenEdit();
        Caller.GoToRecord(Head);
        Caller.CodeCard.Invoke();
        Caller.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYYYNY EnFlag NYYYNY EdLit NYNYNY Plain NYYYNY host NN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag NNYNNN EdLit NYNYNY Plain NYYYNY host NN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartEditable_Card_ActionCode_FlagTrue_NoRow_FieldsEditable()
    // CLAIM: Card host opened by an action of another page that calls Page.RunModal(Id, Rec), the variable is true, no row in the part: in the part EdFlag Quantity and Free are editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Caller: TestPage "LT PMH Caller";
    begin
        Initialize(Head, true, '', false);
        Caller.OpenEdit();
        Caller.GoToRecord(Head);
        Caller.CodeCard.Invoke();
        Caller.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Verify();
    end;

    [Test]
    procedure PartEditable_Card_OpenEdit_FlagFalse_PageEditableTrue_NoFieldEditable()
    // CLAIM: Card host opened by OpenEdit of the test (control), the variable is false, CurrPage.Editable := true in OnOpenPage, one row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT PMH Card";
    begin
        Initialize(Head, false, 'true', true);
        Host.OpenEdit();
        Host.GoToRecord(Head);
        ReadTwiceCard(Host);
        Host.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Expect('turned', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Verify();
    end;

    [Test]
    procedure PartEditable_Card_OpenEdit_FlagFalse_PageEditableFalse_NoFieldEditable()
    // CLAIM: Card host opened by OpenEdit of the test (control), the variable is false, CurrPage.Editable := false in OnOpenPage, one row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT PMH Card";
    begin
        Initialize(Head, false, 'false', true);
        Host.OpenEdit();
        Host.GoToRecord(Head);
        ReadTwiceCard(Host);
        Host.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag NNYNNN EdLit NYNYNY Plain NYYYNY host NN');
        Observer.Expect('turned', 'EdFlag NYYYNY EnFlag NYYYNY EdLit NYNYNY Plain NYYYNY host NN');
        Observer.Verify();
    end;

    [Test]
    procedure PartEditable_Card_OpenEdit_FlagFalse_NoRow_NoFieldEditable()
    // CLAIM: Card host opened by OpenEdit of the test (control), the variable is false, no row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT PMH Card";
    begin
        Initialize(Head, false, '', false);
        Host.OpenEdit();
        Host.GoToRecord(Head);
        ReadTwiceCard(Host);
        Host.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Expect('turned', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Verify();
    end;

    [Test]
    procedure PartEditable_Card_OpenEdit_FlagTrue_PageEditableTrue_FieldsEditable()
    // CLAIM: Card host opened by OpenEdit of the test (control), the variable is true, CurrPage.Editable := true in OnOpenPage, one row in the part: in the part EdFlag Quantity and Free are editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT PMH Card";
    begin
        Initialize(Head, true, 'true', true);
        Host.OpenEdit();
        Host.GoToRecord(Head);
        ReadTwiceCard(Host);
        Host.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Verify();
    end;

    [Test]
    procedure PartEditable_Card_OpenEdit_FlagTrue_PageEditableFalse_OnlyPageVariableEditable()
    // CLAIM: Card host opened by OpenEdit of the test (control), the variable is true, CurrPage.Editable := false in OnOpenPage, one row in the part: in the part EdFlag Free is editable and Quantity is not at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT PMH Card";
    begin
        Initialize(Head, true, 'false', true);
        Host.OpenEdit();
        Host.GoToRecord(Head);
        ReadTwiceCard(Host);
        Host.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYYYNY EnFlag NYYYNY EdLit NYNYNY Plain NYYYNY host NN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag NNYNNN EdLit NYNYNY Plain NYYYNY host NN');
        Observer.Verify();
    end;

    [Test]
    procedure PartEditable_Card_OpenEdit_FlagTrue_NoRow_FieldsEditable()
    // CLAIM: Card host opened by OpenEdit of the test (control), the variable is true, no row in the part: in the part EdFlag Quantity and Free are editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT PMH Card";
    begin
        Initialize(Head, true, '', false);
        Host.OpenEdit();
        Host.GoToRecord(Head);
        ReadTwiceCard(Host);
        Host.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartEditable_Document_RunModal_FlagFalse_NoFieldEditable()
    // CLAIM: Document host opened by Page.RunModal(Id, Rec), the variable is false, one row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Head, false, '', true);
        Page.RunModal(Page::"LT PMH Document", Head);
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Expect('turned', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartEditable_Document_RunModal_FlagTrue_FieldsEditable()
    // CLAIM: Document host opened by Page.RunModal(Id, Rec), the variable is true, one row in the part: in the part EdFlag Quantity and Free are editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Head, true, '', true);
        Page.RunModal(Page::"LT PMH Document", Head);
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartEditable_Document_VariableRunModal_FlagFalse_NoFieldEditable()
    // CLAIM: Document host opened by SetRecord and RunModal of a page variable, the variable is false, one row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        HostPage: Page "LT PMH Document";
    begin
        Initialize(Head, false, '', true);
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Expect('turned', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartEditable_Document_VariableRunModal_FlagTrue_FieldsEditable()
    // CLAIM: Document host opened by SetRecord and RunModal of a page variable, the variable is true, one row in the part: in the part EdFlag Quantity and Free are editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        HostPage: Page "LT PMH Document";
    begin
        Initialize(Head, true, '', true);
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartEditable_Document_VariableLookupMode_FlagFalse_NoFieldEditable()
    // CLAIM: Document host opened by LookupMode(true), SetRecord and RunModal of a page variable, the variable is false, one row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        HostPage: Page "LT PMH Document";
    begin
        Initialize(Head, false, '', true);
        HostPage.LookupMode(true);
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Expect('turned', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartEditable_Document_VariableLookupMode_FlagTrue_FieldsEditable()
    // CLAIM: Document host opened by LookupMode(true), SetRecord and RunModal of a page variable, the variable is true, one row in the part: in the part EdFlag Quantity and Free are editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        HostPage: Page "LT PMH Document";
    begin
        Initialize(Head, true, '', true);
        HostPage.LookupMode(true);
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartEditable_Document_VariableEditableFalse_FlagFalse_NoFieldEditable()
    // CLAIM: Document host opened by Editable(false), SetRecord and RunModal of a page variable, the variable is false, one row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        HostPage: Page "LT PMH Document";
    begin
        Initialize(Head, false, '', true);
        HostPage.Editable(false);
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag NNYNNN EdLit NYNYNY Plain NYYYNY host NN');
        Observer.Expect('turned', 'EdFlag NYYYNY EnFlag NYYYNY EdLit NYNYNY Plain NYYYNY host NN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartEditable_Document_VariableEditableFalse_FlagTrue_OnlyPageVariableEditable()
    // CLAIM: Document host opened by Editable(false), SetRecord and RunModal of a page variable, the variable is true, one row in the part: in the part EdFlag Free is editable and Quantity is not at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        HostPage: Page "LT PMH Document";
    begin
        Initialize(Head, true, '', true);
        HostPage.Editable(false);
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYYYNY EnFlag NYYYNY EdLit NYNYNY Plain NYYYNY host NN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag NNYNNN EdLit NYNYNY Plain NYYYNY host NN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartEditable_Document_RunHandler_FlagFalse_NoFieldEditable()
    // CLAIM: Document host opened by Page.Run(Id, Rec) with a page handler, the variable is false, one row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Head, false, '', true);
        Page.Run(Page::"LT PMH Document", Head);
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Expect('turned', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartEditable_Document_RunHandler_FlagTrue_FieldsEditable()
    // CLAIM: Document host opened by Page.Run(Id, Rec) with a page handler, the variable is true, one row in the part: in the part EdFlag Quantity and Free are editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Head, true, '', true);
        Page.Run(Page::"LT PMH Document", Head);
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Verify();
    end;

    [Test]
    procedure PartEditable_Document_RunTrap_FlagFalse_NoFieldEditable()
    // CLAIM: Document host opened by Page.Run(Id, Rec) after Trap, the variable is false, one row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT PMH Document";
    begin
        Initialize(Head, false, '', true);
        Host.Trap();
        Page.Run(Page::"LT PMH Document", Head);
        ReadTwiceDocument(Host);
        Host.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Expect('turned', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Verify();
    end;

    [Test]
    procedure PartEditable_Document_RunTrap_FlagTrue_FieldsEditable()
    // CLAIM: Document host opened by Page.Run(Id, Rec) after Trap, the variable is true, one row in the part: in the part EdFlag Quantity and Free are editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT PMH Document";
    begin
        Initialize(Head, true, '', true);
        Host.Trap();
        Page.Run(Page::"LT PMH Document", Head);
        ReadTwiceDocument(Host);
        Host.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartEditable_Document_ActionCode_FlagFalse_NoFieldEditable()
    // CLAIM: Document host opened by an action of another page that calls Page.RunModal(Id, Rec), the variable is false, one row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Caller: TestPage "LT PMH Caller";
    begin
        Initialize(Head, false, '', true);
        Caller.OpenEdit();
        Caller.GoToRecord(Head);
        Caller.CodeDocument.Invoke();
        Caller.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Expect('turned', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartEditable_Document_ActionCode_FlagTrue_FieldsEditable()
    // CLAIM: Document host opened by an action of another page that calls Page.RunModal(Id, Rec), the variable is true, one row in the part: in the part EdFlag Quantity and Free are editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Caller: TestPage "LT PMH Caller";
    begin
        Initialize(Head, true, '', true);
        Caller.OpenEdit();
        Caller.GoToRecord(Head);
        Caller.CodeDocument.Invoke();
        Caller.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartEditable_Document_ActionRunObject_FlagFalse_NoFieldEditable()
    // CLAIM: Document host opened by an action of another page with RunObject, the variable is false, one row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Caller: TestPage "LT PMH Caller";
    begin
        Initialize(Head, false, '', true);
        Caller.OpenEdit();
        Caller.GoToRecord(Head);
        Caller.ObjectDocument.Invoke();
        Caller.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Expect('turned', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartEditable_Document_ActionRunObject_FlagTrue_FieldsEditable()
    // CLAIM: Document host opened by an action of another page with RunObject, the variable is true, one row in the part: in the part EdFlag Quantity and Free are editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Caller: TestPage "LT PMH Caller";
    begin
        Initialize(Head, true, '', true);
        Caller.OpenEdit();
        Caller.GoToRecord(Head);
        Caller.ObjectDocument.Invoke();
        Caller.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Verify();
    end;

    [Test]
    procedure PartEditable_Document_OpenEdit_FlagFalse_NoFieldEditable()
    // CLAIM: Document host opened by OpenEdit of the test (control), the variable is false, one row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT PMH Document";
    begin
        Initialize(Head, false, '', true);
        Host.OpenEdit();
        Host.GoToRecord(Head);
        ReadTwiceDocument(Host);
        Host.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Expect('turned', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Verify();
    end;

    [Test]
    procedure PartEditable_Document_OpenEdit_FlagTrue_FieldsEditable()
    // CLAIM: Document host opened by OpenEdit of the test (control), the variable is true, one row in the part: in the part EdFlag Quantity and Free are editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT PMH Document";
    begin
        Initialize(Head, true, '', true);
        Host.OpenEdit();
        Host.GoToRecord(Head);
        ReadTwiceDocument(Host);
        Host.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartEditable_Document_RunModal_FlagFalse_PageEditableTrue_NoFieldEditable()
    // CLAIM: Document host opened by Page.RunModal(Id, Rec), the variable is false, CurrPage.Editable := true in OnOpenPage, one row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Head, false, 'true', true);
        Page.RunModal(Page::"LT PMH Document", Head);
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Expect('turned', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartEditable_Document_RunModal_FlagFalse_PageEditableFalse_NoFieldEditable()
    // CLAIM: Document host opened by Page.RunModal(Id, Rec), the variable is false, CurrPage.Editable := false in OnOpenPage, one row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Head, false, 'false', true);
        Page.RunModal(Page::"LT PMH Document", Head);
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag NNYNNN EdLit NYNYNY Plain NYYYNY host NN');
        Observer.Expect('turned', 'EdFlag NYYYNY EnFlag NYYYNY EdLit NYNYNY Plain NYYYNY host NN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartEditable_Document_RunModal_FlagFalse_NoRow_NoFieldEditable()
    // CLAIM: Document host opened by Page.RunModal(Id, Rec), the variable is false, no row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Head, false, '', false);
        Page.RunModal(Page::"LT PMH Document", Head);
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Expect('turned', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartEditable_Document_RunModal_FlagTrue_PageEditableTrue_FieldsEditable()
    // CLAIM: Document host opened by Page.RunModal(Id, Rec), the variable is true, CurrPage.Editable := true in OnOpenPage, one row in the part: in the part EdFlag Quantity and Free are editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Head, true, 'true', true);
        Page.RunModal(Page::"LT PMH Document", Head);
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartEditable_Document_RunModal_FlagTrue_PageEditableFalse_OnlyPageVariableEditable()
    // CLAIM: Document host opened by Page.RunModal(Id, Rec), the variable is true, CurrPage.Editable := false in OnOpenPage, one row in the part: in the part EdFlag Free is editable and Quantity is not at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Head, true, 'false', true);
        Page.RunModal(Page::"LT PMH Document", Head);
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYYYNY EnFlag NYYYNY EdLit NYNYNY Plain NYYYNY host NN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag NNYNNN EdLit NYNYNY Plain NYYYNY host NN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartEditable_Document_RunModal_FlagTrue_NoRow_FieldsEditable()
    // CLAIM: Document host opened by Page.RunModal(Id, Rec), the variable is true, no row in the part: in the part EdFlag Quantity and Free are editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
    begin
        Initialize(Head, true, '', false);
        Page.RunModal(Page::"LT PMH Document", Head);
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartEditable_Document_ActionCode_FlagFalse_PageEditableTrue_NoFieldEditable()
    // CLAIM: Document host opened by an action of another page that calls Page.RunModal(Id, Rec), the variable is false, CurrPage.Editable := true in OnOpenPage, one row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Caller: TestPage "LT PMH Caller";
    begin
        Initialize(Head, false, 'true', true);
        Caller.OpenEdit();
        Caller.GoToRecord(Head);
        Caller.CodeDocument.Invoke();
        Caller.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Expect('turned', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartEditable_Document_ActionCode_FlagFalse_PageEditableFalse_NoFieldEditable()
    // CLAIM: Document host opened by an action of another page that calls Page.RunModal(Id, Rec), the variable is false, CurrPage.Editable := false in OnOpenPage, one row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Caller: TestPage "LT PMH Caller";
    begin
        Initialize(Head, false, 'false', true);
        Caller.OpenEdit();
        Caller.GoToRecord(Head);
        Caller.CodeDocument.Invoke();
        Caller.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag NNYNNN EdLit NYNYNY Plain NYYYNY host NN');
        Observer.Expect('turned', 'EdFlag NYYYNY EnFlag NYYYNY EdLit NYNYNY Plain NYYYNY host NN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartEditable_Document_ActionCode_FlagFalse_NoRow_NoFieldEditable()
    // CLAIM: Document host opened by an action of another page that calls Page.RunModal(Id, Rec), the variable is false, no row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Caller: TestPage "LT PMH Caller";
    begin
        Initialize(Head, false, '', false);
        Caller.OpenEdit();
        Caller.GoToRecord(Head);
        Caller.CodeDocument.Invoke();
        Caller.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Expect('turned', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartEditable_Document_ActionCode_FlagTrue_PageEditableTrue_FieldsEditable()
    // CLAIM: Document host opened by an action of another page that calls Page.RunModal(Id, Rec), the variable is true, CurrPage.Editable := true in OnOpenPage, one row in the part: in the part EdFlag Quantity and Free are editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Caller: TestPage "LT PMH Caller";
    begin
        Initialize(Head, true, 'true', true);
        Caller.OpenEdit();
        Caller.GoToRecord(Head);
        Caller.CodeDocument.Invoke();
        Caller.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartEditable_Document_ActionCode_FlagTrue_PageEditableFalse_OnlyPageVariableEditable()
    // CLAIM: Document host opened by an action of another page that calls Page.RunModal(Id, Rec), the variable is true, CurrPage.Editable := false in OnOpenPage, one row in the part: in the part EdFlag Free is editable and Quantity is not at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Caller: TestPage "LT PMH Caller";
    begin
        Initialize(Head, true, 'false', true);
        Caller.OpenEdit();
        Caller.GoToRecord(Head);
        Caller.CodeDocument.Invoke();
        Caller.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYYYNY EnFlag NYYYNY EdLit NYNYNY Plain NYYYNY host NN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag NNYNNN EdLit NYNYNY Plain NYYYNY host NN');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartEditable_Document_ActionCode_FlagTrue_NoRow_FieldsEditable()
    // CLAIM: Document host opened by an action of another page that calls Page.RunModal(Id, Rec), the variable is true, no row in the part: in the part EdFlag Quantity and Free are editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Caller: TestPage "LT PMH Caller";
    begin
        Initialize(Head, true, '', false);
        Caller.OpenEdit();
        Caller.GoToRecord(Head);
        Caller.CodeDocument.Invoke();
        Caller.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Verify();
    end;

    [Test]
    procedure PartEditable_Document_OpenEdit_FlagFalse_PageEditableTrue_NoFieldEditable()
    // CLAIM: Document host opened by OpenEdit of the test (control), the variable is false, CurrPage.Editable := true in OnOpenPage, one row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT PMH Document";
    begin
        Initialize(Head, false, 'true', true);
        Host.OpenEdit();
        Host.GoToRecord(Head);
        ReadTwiceDocument(Host);
        Host.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Expect('turned', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Verify();
    end;

    [Test]
    procedure PartEditable_Document_OpenEdit_FlagFalse_PageEditableFalse_NoFieldEditable()
    // CLAIM: Document host opened by OpenEdit of the test (control), the variable is false, CurrPage.Editable := false in OnOpenPage, one row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT PMH Document";
    begin
        Initialize(Head, false, 'false', true);
        Host.OpenEdit();
        Host.GoToRecord(Head);
        ReadTwiceDocument(Host);
        Host.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag NNYNNN EdLit NYNYNY Plain NYYYNY host NN');
        Observer.Expect('turned', 'EdFlag NYYYNY EnFlag NYYYNY EdLit NYNYNY Plain NYYYNY host NN');
        Observer.Verify();
    end;

    [Test]
    procedure PartEditable_Document_OpenEdit_FlagFalse_NoRow_NoFieldEditable()
    // CLAIM: Document host opened by OpenEdit of the test (control), the variable is false, no row in the part: in the part EdFlag neither Quantity nor Free is editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT PMH Document";
    begin
        Initialize(Head, false, '', false);
        Host.OpenEdit();
        Host.GoToRecord(Head);
        ReadTwiceDocument(Host);
        Host.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Expect('turned', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Verify();
    end;

    [Test]
    procedure PartEditable_Document_OpenEdit_FlagTrue_PageEditableTrue_FieldsEditable()
    // CLAIM: Document host opened by OpenEdit of the test (control), the variable is true, CurrPage.Editable := true in OnOpenPage, one row in the part: in the part EdFlag Quantity and Free are editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT PMH Document";
    begin
        Initialize(Head, true, 'true', true);
        Host.OpenEdit();
        Host.GoToRecord(Head);
        ReadTwiceDocument(Host);
        Host.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Verify();
    end;

    [Test]
    procedure PartEditable_Document_OpenEdit_FlagTrue_PageEditableFalse_OnlyPageVariableEditable()
    // CLAIM: Document host opened by OpenEdit of the test (control), the variable is true, CurrPage.Editable := false in OnOpenPage, one row in the part: in the part EdFlag Free is editable and Quantity is not at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT PMH Document";
    begin
        Initialize(Head, true, 'false', true);
        Host.OpenEdit();
        Host.GoToRecord(Head);
        ReadTwiceDocument(Host);
        Host.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag NYYYNY EnFlag NYYYNY EdLit NYNYNY Plain NYYYNY host NN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag NNYNNN EdLit NYNYNY Plain NYYYNY host NN');
        Observer.Verify();
    end;

    [Test]
    procedure PartEditable_Document_OpenEdit_FlagTrue_NoRow_FieldsEditable()
    // CLAIM: Document host opened by OpenEdit of the test (control), the variable is true, no row in the part: in the part EdFlag Quantity and Free are editable at the open; the action turns the variable around.
    var
        Head: Record "LT PEM Head";
        Observer: Codeunit "Probe Observer";
        Host: TestPage "LT PMH Document";
    begin
        Initialize(Head, true, '', false);
        Host.OpenEdit();
        Host.GoToRecord(Head);
        ReadTwiceDocument(Host);
        Host.Close();
        Mode.ObserveAll(Observer);
        Observer.Expect('reads', '2');
        Observer.Expect('open', 'EdFlag YYYYNY EnFlag YYYYNY EdLit NYNYNY Plain YYYYNY host YN');
        Observer.Expect('turned', 'EdFlag NYNYNY EnFlag YNYNNN EdLit NYNYNY Plain YYYYNY host YY');
        Observer.Verify();
    end;
}
