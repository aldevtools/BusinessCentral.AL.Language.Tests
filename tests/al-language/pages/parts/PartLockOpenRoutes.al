// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-editable-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160); table 68007 and pages 68068 to 68071 (PartLockAfterHostSteps.al); table 79804
//   (PartEditableMatrix.al); own page 68072 (actions that open the hosts) and codeunit 68041 (the tests)
// local object: the actions of page 68072 open the hosts with RunObject; the handlers and the route of each test are what the
//   tests measure.
// Probe (al-runner pull request 11844): a part locks itself with CurrPage.Editable(false) in OnOpenPage. The host page is opened
//   by code: Page.RunModal, Page.Run, a page variable, a page variable with LookupMode(true), an action with RunObject; with and
//   without a record, with a handler and with Trap. The part controls' Editable is an expression that changes between the open of
//   the parts and the first row of the host: EdStatus (Rec.Status = Open) and EdShown (a variable that OnOpenPage sets) go from
//   true to false, and the action Reopen turns them back; EdRec (Rec.Open) goes from false to true in the RowOn tests; in the
//   OpenRow tests the expressions stay true. The answer per part is Quantity.Editable(), Quantity.Enabled() and Free.Editable()
//   (Free is a page variable); then the row the host shows and Host.Editable().
//   Tests: PartRoute_<host>_<route>_<step>. Reopen: the action, then a read. ReadReopen: a read, the action, a read.
//   The read parts do not depend on the SingleInstance switch of PartLockAfterHostSteps.al (only EdFlag does).
// BC versions: 27, 28, 29

page 68072 "LT PLS Caller"
{
    PageType = Card;
    SourceTable = "LT PLS Head";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(No; Rec."No.") { ApplicationArea = All; }
        }
    }

    actions
    {
        area(Processing)
        {
            action(RunCard) { ApplicationArea = All; Caption = 'Run Card'; RunObject = page "LT PLS Card"; }
            action(LinkCard) { ApplicationArea = All; Caption = 'Link Card'; RunObject = page "LT PLS Card"; RunPageLink = "No." = field("No."); }
            action(OnRecCard) { ApplicationArea = All; Caption = 'On Rec Card'; RunObject = page "LT PLS Card"; RunPageOnRec = true; }
            action(RunDocument) { ApplicationArea = All; Caption = 'Run Document'; RunObject = page "LT PLS Document"; }
            action(LinkDocument) { ApplicationArea = All; Caption = 'Link Document'; RunObject = page "LT PLS Document"; RunPageLink = "No." = field("No."); }
            action(OnRecDocument) { ApplicationArea = All; Caption = 'On Rec Document'; RunObject = page "LT PLS Document"; RunPageOnRec = true; }
        }
    }
}

codeunit 68041 "LT PLS Routes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Reads: Text;
        ReadsRow: Boolean;
        ReadsBefore: Boolean;
        Reopens: Boolean;

    local procedure Initialize(RowIsOpen: Boolean; NewReadsBefore: Boolean; NewReopens: Boolean)
    var
        Head: Record "LT PLS Head";
        Line: Record "LT PEM Line";
    begin
        Head.DeleteAll(false);
        Line.DeleteAll(false);
        Head."No." := 'H1';
        Head.Status := Head.Status::Released;
        if RowIsOpen then
            Head.Status := Head.Status::Open;
        Head.Insert(false);
        Line."No." := 'L1';
        Line.Head := Head."No.";
        Line.Quantity := 1;
        Line.Insert(false);
        Reads := '';
        ReadsRow := false;
        ReadsBefore := NewReadsBefore;
        Reopens := NewReopens;
    end;

    local procedure InitializeRowOn()
    var
        Head: Record "LT PLS Head";
    begin
        Initialize(false, false, false);
        Head.ModifyAll(Open, true, false);
        ReadsRow := true;
    end;

    local procedure YN(Value: Boolean): Text
    begin
        if Value then
            exit('Y');
        exit('N');
    end;

    local procedure ReadCard(var Host: TestPage "LT PLS Card")
    begin
        Reads += ' ' + YN(Host.EdStatus.Quantity.Editable()) + YN(Host.EdStatus.Quantity.Enabled()) + YN(Host.EdStatus.Free.Editable());
        Reads += ' ' + YN(Host.EdShown.Quantity.Editable()) + YN(Host.EdShown.Quantity.Enabled()) + YN(Host.EdShown.Free.Editable());
    end;

    local procedure ReadRowCard(var Host: TestPage "LT PLS Card")
    begin
        Reads += ' ' + YN(Host.Plain.Quantity.Editable()) + YN(Host.Plain.Quantity.Enabled()) + YN(Host.Plain.Free.Editable());
        Reads += ' ' + YN(Host.EdRec.Quantity.Editable()) + YN(Host.EdRec.Quantity.Enabled()) + YN(Host.EdRec.Free.Editable());
    end;

    local procedure UseCard(var Host: TestPage "LT PLS Card")
    begin
        if ReadsRow then
            ReadRowCard(Host);
        if ReadsBefore then
            ReadCard(Host);
        if Reopens then begin
            Host.Reopen.Invoke();
            ReadCard(Host);
        end;
        Reads += ' ' + Host.No.Value() + ' ' + YN(Host.Editable());
    end;

    [ModalPageHandler]
    procedure ModalCard(var Host: TestPage "LT PLS Card")
    begin
        UseCard(Host);
    end;

    [PageHandler]
    procedure HandleCard(var Host: TestPage "LT PLS Card")
    begin
        UseCard(Host);
    end;

    local procedure ReadDocument(var Host: TestPage "LT PLS Document")
    begin
        Reads += ' ' + YN(Host.EdStatus.Quantity.Editable()) + YN(Host.EdStatus.Quantity.Enabled()) + YN(Host.EdStatus.Free.Editable());
        Reads += ' ' + YN(Host.EdShown.Quantity.Editable()) + YN(Host.EdShown.Quantity.Enabled()) + YN(Host.EdShown.Free.Editable());
    end;

    local procedure ReadRowDocument(var Host: TestPage "LT PLS Document")
    begin
        Reads += ' ' + YN(Host.Plain.Quantity.Editable()) + YN(Host.Plain.Quantity.Enabled()) + YN(Host.Plain.Free.Editable());
        Reads += ' ' + YN(Host.EdRec.Quantity.Editable()) + YN(Host.EdRec.Quantity.Enabled()) + YN(Host.EdRec.Free.Editable());
    end;

    local procedure UseDocument(var Host: TestPage "LT PLS Document")
    begin
        if ReadsRow then
            ReadRowDocument(Host);
        if ReadsBefore then
            ReadDocument(Host);
        if Reopens then begin
            Host.Reopen.Invoke();
            ReadDocument(Host);
        end;
        Reads += ' ' + Host.No.Value() + ' ' + YN(Host.Editable());
    end;

    [ModalPageHandler]
    procedure ModalDocument(var Host: TestPage "LT PLS Document")
    begin
        UseDocument(Host);
    end;

    [PageHandler]
    procedure HandleDocument(var Host: TestPage "LT PLS Document")
    begin
        UseDocument(Host);
    end;

    [Test]
    procedure PartRoute_Card_OpenView_Reopen()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, false, true);
        Host.OpenView();
        UseCard(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYY NYY H1 N');
        Observer.Verify();
    end;

    [Test]
    procedure PartRoute_Card_OpenView_ReadReopen()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, true, true);
        Host.OpenView();
        UseCard(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN NYY NYY H1 N');
        Observer.Verify();
    end;

    [Test]
    procedure PartRoute_Card_OpenView_OpenRow()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, true, true);
        Host.OpenView();
        UseCard(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYY NYY NYY NYY H1 N');
        Observer.Verify();
    end;

    [Test]
    procedure PartRoute_Card_OpenView_RowOn()
    var
        Host: TestPage "LT PLS Card";
    begin
        InitializeRowOn();
        Host.OpenView();
        UseCard(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYY NYY H1 N');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartRoute_Card_RunModalRec_Reopen()
    var
        Head: Record "LT PLS Head";
    begin
        Initialize(false, false, true);
        Head.Get('H1');
        Page.RunModal(Page::"LT PLS Card", Head);
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartRoute_Card_RunModalRec_ReadReopen()
    var
        Head: Record "LT PLS Head";
    begin
        Initialize(false, true, true);
        Head.Get('H1');
        Page.RunModal(Page::"LT PLS Card", Head);
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartRoute_Card_RunModalRec_OpenRow()
    var
        Head: Record "LT PLS Head";
    begin
        Initialize(true, true, true);
        Head.Get('H1');
        Page.RunModal(Page::"LT PLS Card", Head);
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN NYN NYN H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartRoute_Card_RunModalRec_RowOn()
    var
        Head: Record "LT PLS Head";
    begin
        InitializeRowOn();
        Head.Get('H1');
        Page.RunModal(Page::"LT PLS Card", Head);
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartRoute_Card_RunModal_Reopen()
    begin
        Initialize(false, false, true);
        Page.RunModal(Page::"LT PLS Card");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartRoute_Card_RunModal_ReadReopen()
    begin
        Initialize(false, true, true);
        Page.RunModal(Page::"LT PLS Card");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartRoute_Card_RunModal_OpenRow()
    begin
        Initialize(true, true, true);
        Page.RunModal(Page::"LT PLS Card");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN NYN NYN H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartRoute_Card_RunModal_RowOn()
    begin
        InitializeRowOn();
        Page.RunModal(Page::"LT PLS Card");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartRoute_Card_Variable_Reopen()
    var
        HostPage: Page "LT PLS Card";
    begin
        Initialize(false, false, true);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartRoute_Card_Variable_ReadReopen()
    var
        HostPage: Page "LT PLS Card";
    begin
        Initialize(false, true, true);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartRoute_Card_Variable_OpenRow()
    var
        HostPage: Page "LT PLS Card";
    begin
        Initialize(true, true, true);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN NYN NYN H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartRoute_Card_Variable_RowOn()
    var
        HostPage: Page "LT PLS Card";
    begin
        InitializeRowOn();
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartRoute_Card_VariableRec_Reopen()
    var
        Head: Record "LT PLS Head";
        HostPage: Page "LT PLS Card";
    begin
        Initialize(false, false, true);
        Head.Get('H1');
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartRoute_Card_VariableRec_ReadReopen()
    var
        Head: Record "LT PLS Head";
        HostPage: Page "LT PLS Card";
    begin
        Initialize(false, true, true);
        Head.Get('H1');
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartRoute_Card_VariableRec_OpenRow()
    var
        Head: Record "LT PLS Head";
        HostPage: Page "LT PLS Card";
    begin
        Initialize(true, true, true);
        Head.Get('H1');
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN NYN NYN H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartRoute_Card_VariableRec_RowOn()
    var
        Head: Record "LT PLS Head";
        HostPage: Page "LT PLS Card";
    begin
        InitializeRowOn();
        Head.Get('H1');
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartRoute_Card_LookupMode_Reopen()
    var
        HostPage: Page "LT PLS Card";
    begin
        Initialize(false, false, true);
        HostPage.LookupMode(true);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartRoute_Card_LookupMode_ReadReopen()
    var
        HostPage: Page "LT PLS Card";
    begin
        Initialize(false, true, true);
        HostPage.LookupMode(true);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartRoute_Card_LookupMode_OpenRow()
    var
        HostPage: Page "LT PLS Card";
    begin
        Initialize(true, true, true);
        HostPage.LookupMode(true);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartRoute_Card_LookupMode_RowOn()
    var
        HostPage: Page "LT PLS Card";
    begin
        InitializeRowOn();
        HostPage.LookupMode(true);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartRoute_Card_LookupModeRec_Reopen()
    var
        Head: Record "LT PLS Head";
        HostPage: Page "LT PLS Card";
    begin
        Initialize(false, false, true);
        Head.Get('H1');
        HostPage.LookupMode(true);
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartRoute_Card_LookupModeRec_ReadReopen()
    var
        Head: Record "LT PLS Head";
        HostPage: Page "LT PLS Card";
    begin
        Initialize(false, true, true);
        Head.Get('H1');
        HostPage.LookupMode(true);
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartRoute_Card_LookupModeRec_OpenRow()
    var
        Head: Record "LT PLS Head";
        HostPage: Page "LT PLS Card";
    begin
        Initialize(true, true, true);
        Head.Get('H1');
        HostPage.LookupMode(true);
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartRoute_Card_LookupModeRec_RowOn()
    var
        Head: Record "LT PLS Head";
        HostPage: Page "LT PLS Card";
    begin
        InitializeRowOn();
        Head.Get('H1');
        HostPage.LookupMode(true);
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartRoute_Card_LookupModeLocked_Reopen()
    var
        HostPage: Page "LT PLS Card";
    begin
        Initialize(false, false, true);
        HostPage.LookupMode(true);
        HostPage.Editable(false);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 N');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartRoute_Card_LookupModeLocked_ReadReopen()
    var
        HostPage: Page "LT PLS Card";
    begin
        Initialize(false, true, true);
        HostPage.LookupMode(true);
        HostPage.Editable(false);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 N');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartRoute_Card_LookupModeLocked_OpenRow()
    var
        HostPage: Page "LT PLS Card";
    begin
        Initialize(true, true, true);
        HostPage.LookupMode(true);
        HostPage.Editable(false);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY YYY YYY H1 N');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartRoute_Card_LookupModeLocked_RowOn()
    var
        HostPage: Page "LT PLS Card";
    begin
        InitializeRowOn();
        HostPage.LookupMode(true);
        HostPage.Editable(false);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 N');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartRoute_Card_LookupModeRun_Reopen()
    var
        HostPage: Page "LT PLS Card";
    begin
        Initialize(false, false, true);
        HostPage.LookupMode(true);
        HostPage.Run();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartRoute_Card_LookupModeRun_ReadReopen()
    var
        HostPage: Page "LT PLS Card";
    begin
        Initialize(false, true, true);
        HostPage.LookupMode(true);
        HostPage.Run();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartRoute_Card_LookupModeRun_OpenRow()
    var
        HostPage: Page "LT PLS Card";
    begin
        Initialize(true, true, true);
        HostPage.LookupMode(true);
        HostPage.Run();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartRoute_Card_LookupModeRun_RowOn()
    var
        HostPage: Page "LT PLS Card";
    begin
        InitializeRowOn();
        HostPage.LookupMode(true);
        HostPage.Run();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartRoute_Card_VariableLocked_Reopen()
    var
        HostPage: Page "LT PLS Card";
    begin
        Initialize(false, false, true);
        HostPage.Editable(false);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYY NYY H1 N');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartRoute_Card_VariableLocked_ReadReopen()
    var
        HostPage: Page "LT PLS Card";
    begin
        Initialize(false, true, true);
        HostPage.Editable(false);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN NYY NYY H1 N');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartRoute_Card_VariableLocked_OpenRow()
    var
        HostPage: Page "LT PLS Card";
    begin
        Initialize(true, true, true);
        HostPage.Editable(false);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYY NYY NYY NYY H1 N');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalCard')]
    procedure PartRoute_Card_VariableLocked_RowOn()
    var
        HostPage: Page "LT PLS Card";
    begin
        InitializeRowOn();
        HostPage.Editable(false);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYY NYY H1 N');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartRoute_Card_RunHandler_Reopen()
    begin
        Initialize(false, false, true);
        Page.Run(Page::"LT PLS Card");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartRoute_Card_RunHandler_ReadReopen()
    begin
        Initialize(false, true, true);
        Page.Run(Page::"LT PLS Card");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartRoute_Card_RunHandler_OpenRow()
    begin
        Initialize(true, true, true);
        Page.Run(Page::"LT PLS Card");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN NYN NYN H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartRoute_Card_RunHandler_RowOn()
    begin
        InitializeRowOn();
        Page.Run(Page::"LT PLS Card");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartRoute_Card_RunRecHandler_Reopen()
    var
        Head: Record "LT PLS Head";
    begin
        Initialize(false, false, true);
        Head.Get('H1');
        Page.Run(Page::"LT PLS Card", Head);
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartRoute_Card_RunRecHandler_ReadReopen()
    var
        Head: Record "LT PLS Head";
    begin
        Initialize(false, true, true);
        Head.Get('H1');
        Page.Run(Page::"LT PLS Card", Head);
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartRoute_Card_RunRecHandler_OpenRow()
    var
        Head: Record "LT PLS Head";
    begin
        Initialize(true, true, true);
        Head.Get('H1');
        Page.Run(Page::"LT PLS Card", Head);
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN NYN NYN H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartRoute_Card_RunRecHandler_RowOn()
    var
        Head: Record "LT PLS Head";
    begin
        InitializeRowOn();
        Head.Get('H1');
        Page.Run(Page::"LT PLS Card", Head);
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    procedure PartRoute_Card_RunTrap_Reopen()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, false, true);
        Host.Trap();
        Page.Run(Page::"LT PLS Card");
        UseCard(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    procedure PartRoute_Card_RunTrap_ReadReopen()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, true, true);
        Host.Trap();
        Page.Run(Page::"LT PLS Card");
        UseCard(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    procedure PartRoute_Card_RunTrap_OpenRow()
    var
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, true, true);
        Host.Trap();
        Page.Run(Page::"LT PLS Card");
        UseCard(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN NYN NYN H1 Y');
        Observer.Verify();
    end;

    [Test]
    procedure PartRoute_Card_RunTrap_RowOn()
    var
        Host: TestPage "LT PLS Card";
    begin
        InitializeRowOn();
        Host.Trap();
        Page.Run(Page::"LT PLS Card");
        UseCard(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    procedure PartRoute_Card_RunRecTrap_Reopen()
    var
        Head: Record "LT PLS Head";
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, false, true);
        Head.Get('H1');
        Host.Trap();
        Page.Run(Page::"LT PLS Card", Head);
        UseCard(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    procedure PartRoute_Card_RunRecTrap_ReadReopen()
    var
        Head: Record "LT PLS Head";
        Host: TestPage "LT PLS Card";
    begin
        Initialize(false, true, true);
        Head.Get('H1');
        Host.Trap();
        Page.Run(Page::"LT PLS Card", Head);
        UseCard(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    procedure PartRoute_Card_RunRecTrap_OpenRow()
    var
        Head: Record "LT PLS Head";
        Host: TestPage "LT PLS Card";
    begin
        Initialize(true, true, true);
        Head.Get('H1');
        Host.Trap();
        Page.Run(Page::"LT PLS Card", Head);
        UseCard(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN NYN NYN H1 Y');
        Observer.Verify();
    end;

    [Test]
    procedure PartRoute_Card_RunRecTrap_RowOn()
    var
        Head: Record "LT PLS Head";
        Host: TestPage "LT PLS Card";
    begin
        InitializeRowOn();
        Head.Get('H1');
        Host.Trap();
        Page.Run(Page::"LT PLS Card", Head);
        UseCard(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartRoute_Card_VariableRun_Reopen()
    var
        HostPage: Page "LT PLS Card";
    begin
        Initialize(false, false, true);
        HostPage.Run();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartRoute_Card_VariableRun_ReadReopen()
    var
        HostPage: Page "LT PLS Card";
    begin
        Initialize(false, true, true);
        HostPage.Run();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartRoute_Card_VariableRun_OpenRow()
    var
        HostPage: Page "LT PLS Card";
    begin
        Initialize(true, true, true);
        HostPage.Run();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN NYN NYN H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartRoute_Card_VariableRun_RowOn()
    var
        HostPage: Page "LT PLS Card";
    begin
        InitializeRowOn();
        HostPage.Run();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartRoute_Card_Action_Reopen()
    var
        Caller: TestPage "LT PLS Caller";
    begin
        Initialize(false, false, true);
        Caller.OpenEdit();
        Caller.RunCard.Invoke();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartRoute_Card_Action_ReadReopen()
    var
        Caller: TestPage "LT PLS Caller";
    begin
        Initialize(false, true, true);
        Caller.OpenEdit();
        Caller.RunCard.Invoke();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartRoute_Card_Action_OpenRow()
    var
        Caller: TestPage "LT PLS Caller";
    begin
        Initialize(true, true, true);
        Caller.OpenEdit();
        Caller.RunCard.Invoke();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN NYN NYN H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartRoute_Card_Action_RowOn()
    var
        Caller: TestPage "LT PLS Caller";
    begin
        InitializeRowOn();
        Caller.OpenEdit();
        Caller.RunCard.Invoke();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    procedure PartRoute_Card_ActionTrap_Reopen()
    var
        Host: TestPage "LT PLS Card";
        Caller: TestPage "LT PLS Caller";
    begin
        Initialize(false, false, true);
        Caller.OpenEdit();
        Host.Trap();
        Caller.RunCard.Invoke();
        UseCard(Host);
        Host.Close();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    procedure PartRoute_Card_ActionTrap_ReadReopen()
    var
        Host: TestPage "LT PLS Card";
        Caller: TestPage "LT PLS Caller";
    begin
        Initialize(false, true, true);
        Caller.OpenEdit();
        Host.Trap();
        Caller.RunCard.Invoke();
        UseCard(Host);
        Host.Close();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    procedure PartRoute_Card_ActionTrap_OpenRow()
    var
        Host: TestPage "LT PLS Card";
        Caller: TestPage "LT PLS Caller";
    begin
        Initialize(true, true, true);
        Caller.OpenEdit();
        Host.Trap();
        Caller.RunCard.Invoke();
        UseCard(Host);
        Host.Close();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN NYN NYN H1 Y');
        Observer.Verify();
    end;

    [Test]
    procedure PartRoute_Card_ActionTrap_RowOn()
    var
        Host: TestPage "LT PLS Card";
        Caller: TestPage "LT PLS Caller";
    begin
        InitializeRowOn();
        Caller.OpenEdit();
        Host.Trap();
        Caller.RunCard.Invoke();
        UseCard(Host);
        Host.Close();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartRoute_Card_ActionLink_Reopen()
    var
        Caller: TestPage "LT PLS Caller";
    begin
        Initialize(false, false, true);
        Caller.OpenEdit();
        Caller.LinkCard.Invoke();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartRoute_Card_ActionLink_ReadReopen()
    var
        Caller: TestPage "LT PLS Caller";
    begin
        Initialize(false, true, true);
        Caller.OpenEdit();
        Caller.LinkCard.Invoke();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartRoute_Card_ActionLink_OpenRow()
    var
        Caller: TestPage "LT PLS Caller";
    begin
        Initialize(true, true, true);
        Caller.OpenEdit();
        Caller.LinkCard.Invoke();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN NYN NYN H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartRoute_Card_ActionLink_RowOn()
    var
        Caller: TestPage "LT PLS Caller";
    begin
        InitializeRowOn();
        Caller.OpenEdit();
        Caller.LinkCard.Invoke();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartRoute_Card_ActionOnRec_Reopen()
    var
        Caller: TestPage "LT PLS Caller";
    begin
        Initialize(false, false, true);
        Caller.OpenEdit();
        Caller.OnRecCard.Invoke();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartRoute_Card_ActionOnRec_ReadReopen()
    var
        Caller: TestPage "LT PLS Caller";
    begin
        Initialize(false, true, true);
        Caller.OpenEdit();
        Caller.OnRecCard.Invoke();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartRoute_Card_ActionOnRec_OpenRow()
    var
        Caller: TestPage "LT PLS Caller";
    begin
        Initialize(true, true, true);
        Caller.OpenEdit();
        Caller.OnRecCard.Invoke();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN NYN NYN H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleCard')]
    procedure PartRoute_Card_ActionOnRec_RowOn()
    var
        Caller: TestPage "LT PLS Caller";
    begin
        InitializeRowOn();
        Caller.OpenEdit();
        Caller.OnRecCard.Invoke();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    procedure PartRoute_Document_OpenView_Reopen()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, false, true);
        Host.OpenView();
        UseDocument(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYY NYY H1 N');
        Observer.Verify();
    end;

    [Test]
    procedure PartRoute_Document_OpenView_ReadReopen()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, true, true);
        Host.OpenView();
        UseDocument(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN NYY NYY H1 N');
        Observer.Verify();
    end;

    [Test]
    procedure PartRoute_Document_OpenView_OpenRow()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, true, true);
        Host.OpenView();
        UseDocument(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYY NYY NYY NYY H1 N');
        Observer.Verify();
    end;

    [Test]
    procedure PartRoute_Document_OpenView_RowOn()
    var
        Host: TestPage "LT PLS Document";
    begin
        InitializeRowOn();
        Host.OpenView();
        UseDocument(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYY NYY H1 N');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartRoute_Document_RunModalRec_Reopen()
    var
        Head: Record "LT PLS Head";
    begin
        Initialize(false, false, true);
        Head.Get('H1');
        Page.RunModal(Page::"LT PLS Document", Head);
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartRoute_Document_RunModalRec_ReadReopen()
    var
        Head: Record "LT PLS Head";
    begin
        Initialize(false, true, true);
        Head.Get('H1');
        Page.RunModal(Page::"LT PLS Document", Head);
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartRoute_Document_RunModalRec_OpenRow()
    var
        Head: Record "LT PLS Head";
    begin
        Initialize(true, true, true);
        Head.Get('H1');
        Page.RunModal(Page::"LT PLS Document", Head);
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN NYN NYN H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartRoute_Document_RunModalRec_RowOn()
    var
        Head: Record "LT PLS Head";
    begin
        InitializeRowOn();
        Head.Get('H1');
        Page.RunModal(Page::"LT PLS Document", Head);
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartRoute_Document_RunModal_Reopen()
    begin
        Initialize(false, false, true);
        Page.RunModal(Page::"LT PLS Document");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartRoute_Document_RunModal_ReadReopen()
    begin
        Initialize(false, true, true);
        Page.RunModal(Page::"LT PLS Document");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartRoute_Document_RunModal_OpenRow()
    begin
        Initialize(true, true, true);
        Page.RunModal(Page::"LT PLS Document");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN NYN NYN H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartRoute_Document_RunModal_RowOn()
    begin
        InitializeRowOn();
        Page.RunModal(Page::"LT PLS Document");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartRoute_Document_Variable_Reopen()
    var
        HostPage: Page "LT PLS Document";
    begin
        Initialize(false, false, true);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartRoute_Document_Variable_ReadReopen()
    var
        HostPage: Page "LT PLS Document";
    begin
        Initialize(false, true, true);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartRoute_Document_Variable_OpenRow()
    var
        HostPage: Page "LT PLS Document";
    begin
        Initialize(true, true, true);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN NYN NYN H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartRoute_Document_Variable_RowOn()
    var
        HostPage: Page "LT PLS Document";
    begin
        InitializeRowOn();
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartRoute_Document_VariableRec_Reopen()
    var
        Head: Record "LT PLS Head";
        HostPage: Page "LT PLS Document";
    begin
        Initialize(false, false, true);
        Head.Get('H1');
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartRoute_Document_VariableRec_ReadReopen()
    var
        Head: Record "LT PLS Head";
        HostPage: Page "LT PLS Document";
    begin
        Initialize(false, true, true);
        Head.Get('H1');
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartRoute_Document_VariableRec_OpenRow()
    var
        Head: Record "LT PLS Head";
        HostPage: Page "LT PLS Document";
    begin
        Initialize(true, true, true);
        Head.Get('H1');
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN NYN NYN H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartRoute_Document_VariableRec_RowOn()
    var
        Head: Record "LT PLS Head";
        HostPage: Page "LT PLS Document";
    begin
        InitializeRowOn();
        Head.Get('H1');
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartRoute_Document_LookupMode_Reopen()
    var
        HostPage: Page "LT PLS Document";
    begin
        Initialize(false, false, true);
        HostPage.LookupMode(true);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartRoute_Document_LookupMode_ReadReopen()
    var
        HostPage: Page "LT PLS Document";
    begin
        Initialize(false, true, true);
        HostPage.LookupMode(true);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartRoute_Document_LookupMode_OpenRow()
    var
        HostPage: Page "LT PLS Document";
    begin
        Initialize(true, true, true);
        HostPage.LookupMode(true);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartRoute_Document_LookupMode_RowOn()
    var
        HostPage: Page "LT PLS Document";
    begin
        InitializeRowOn();
        HostPage.LookupMode(true);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartRoute_Document_LookupModeRec_Reopen()
    var
        Head: Record "LT PLS Head";
        HostPage: Page "LT PLS Document";
    begin
        Initialize(false, false, true);
        Head.Get('H1');
        HostPage.LookupMode(true);
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartRoute_Document_LookupModeRec_ReadReopen()
    var
        Head: Record "LT PLS Head";
        HostPage: Page "LT PLS Document";
    begin
        Initialize(false, true, true);
        Head.Get('H1');
        HostPage.LookupMode(true);
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartRoute_Document_LookupModeRec_OpenRow()
    var
        Head: Record "LT PLS Head";
        HostPage: Page "LT PLS Document";
    begin
        Initialize(true, true, true);
        Head.Get('H1');
        HostPage.LookupMode(true);
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartRoute_Document_LookupModeRec_RowOn()
    var
        Head: Record "LT PLS Head";
        HostPage: Page "LT PLS Document";
    begin
        InitializeRowOn();
        Head.Get('H1');
        HostPage.LookupMode(true);
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartRoute_Document_LookupModeLocked_Reopen()
    var
        HostPage: Page "LT PLS Document";
    begin
        Initialize(false, false, true);
        HostPage.LookupMode(true);
        HostPage.Editable(false);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 N');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartRoute_Document_LookupModeLocked_ReadReopen()
    var
        HostPage: Page "LT PLS Document";
    begin
        Initialize(false, true, true);
        HostPage.LookupMode(true);
        HostPage.Editable(false);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 N');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartRoute_Document_LookupModeLocked_OpenRow()
    var
        HostPage: Page "LT PLS Document";
    begin
        Initialize(true, true, true);
        HostPage.LookupMode(true);
        HostPage.Editable(false);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY YYY YYY H1 N');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartRoute_Document_LookupModeLocked_RowOn()
    var
        HostPage: Page "LT PLS Document";
    begin
        InitializeRowOn();
        HostPage.LookupMode(true);
        HostPage.Editable(false);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 N');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartRoute_Document_LookupModeRun_Reopen()
    var
        HostPage: Page "LT PLS Document";
    begin
        Initialize(false, false, true);
        HostPage.LookupMode(true);
        HostPage.Run();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartRoute_Document_LookupModeRun_ReadReopen()
    var
        HostPage: Page "LT PLS Document";
    begin
        Initialize(false, true, true);
        HostPage.LookupMode(true);
        HostPage.Run();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartRoute_Document_LookupModeRun_OpenRow()
    var
        HostPage: Page "LT PLS Document";
    begin
        Initialize(true, true, true);
        HostPage.LookupMode(true);
        HostPage.Run();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartRoute_Document_LookupModeRun_RowOn()
    var
        HostPage: Page "LT PLS Document";
    begin
        InitializeRowOn();
        HostPage.LookupMode(true);
        HostPage.Run();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartRoute_Document_VariableLocked_Reopen()
    var
        HostPage: Page "LT PLS Document";
    begin
        Initialize(false, false, true);
        HostPage.Editable(false);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYY NYY H1 N');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartRoute_Document_VariableLocked_ReadReopen()
    var
        HostPage: Page "LT PLS Document";
    begin
        Initialize(false, true, true);
        HostPage.Editable(false);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN NYY NYY H1 N');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartRoute_Document_VariableLocked_OpenRow()
    var
        HostPage: Page "LT PLS Document";
    begin
        Initialize(true, true, true);
        HostPage.Editable(false);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYY NYY NYY NYY H1 N');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ModalDocument')]
    procedure PartRoute_Document_VariableLocked_RowOn()
    var
        HostPage: Page "LT PLS Document";
    begin
        InitializeRowOn();
        HostPage.Editable(false);
        HostPage.RunModal();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYY NYY H1 N');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartRoute_Document_RunHandler_Reopen()
    begin
        Initialize(false, false, true);
        Page.Run(Page::"LT PLS Document");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartRoute_Document_RunHandler_ReadReopen()
    begin
        Initialize(false, true, true);
        Page.Run(Page::"LT PLS Document");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartRoute_Document_RunHandler_OpenRow()
    begin
        Initialize(true, true, true);
        Page.Run(Page::"LT PLS Document");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN NYN NYN H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartRoute_Document_RunHandler_RowOn()
    begin
        InitializeRowOn();
        Page.Run(Page::"LT PLS Document");
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartRoute_Document_RunRecHandler_Reopen()
    var
        Head: Record "LT PLS Head";
    begin
        Initialize(false, false, true);
        Head.Get('H1');
        Page.Run(Page::"LT PLS Document", Head);
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartRoute_Document_RunRecHandler_ReadReopen()
    var
        Head: Record "LT PLS Head";
    begin
        Initialize(false, true, true);
        Head.Get('H1');
        Page.Run(Page::"LT PLS Document", Head);
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartRoute_Document_RunRecHandler_OpenRow()
    var
        Head: Record "LT PLS Head";
    begin
        Initialize(true, true, true);
        Head.Get('H1');
        Page.Run(Page::"LT PLS Document", Head);
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN NYN NYN H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartRoute_Document_RunRecHandler_RowOn()
    var
        Head: Record "LT PLS Head";
    begin
        InitializeRowOn();
        Head.Get('H1');
        Page.Run(Page::"LT PLS Document", Head);
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    procedure PartRoute_Document_RunTrap_Reopen()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, false, true);
        Host.Trap();
        Page.Run(Page::"LT PLS Document");
        UseDocument(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    procedure PartRoute_Document_RunTrap_ReadReopen()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, true, true);
        Host.Trap();
        Page.Run(Page::"LT PLS Document");
        UseDocument(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    procedure PartRoute_Document_RunTrap_OpenRow()
    var
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, true, true);
        Host.Trap();
        Page.Run(Page::"LT PLS Document");
        UseDocument(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN NYN NYN H1 Y');
        Observer.Verify();
    end;

    [Test]
    procedure PartRoute_Document_RunTrap_RowOn()
    var
        Host: TestPage "LT PLS Document";
    begin
        InitializeRowOn();
        Host.Trap();
        Page.Run(Page::"LT PLS Document");
        UseDocument(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    procedure PartRoute_Document_RunRecTrap_Reopen()
    var
        Head: Record "LT PLS Head";
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, false, true);
        Head.Get('H1');
        Host.Trap();
        Page.Run(Page::"LT PLS Document", Head);
        UseDocument(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    procedure PartRoute_Document_RunRecTrap_ReadReopen()
    var
        Head: Record "LT PLS Head";
        Host: TestPage "LT PLS Document";
    begin
        Initialize(false, true, true);
        Head.Get('H1');
        Host.Trap();
        Page.Run(Page::"LT PLS Document", Head);
        UseDocument(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    procedure PartRoute_Document_RunRecTrap_OpenRow()
    var
        Head: Record "LT PLS Head";
        Host: TestPage "LT PLS Document";
    begin
        Initialize(true, true, true);
        Head.Get('H1');
        Host.Trap();
        Page.Run(Page::"LT PLS Document", Head);
        UseDocument(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN NYN NYN H1 Y');
        Observer.Verify();
    end;

    [Test]
    procedure PartRoute_Document_RunRecTrap_RowOn()
    var
        Head: Record "LT PLS Head";
        Host: TestPage "LT PLS Document";
    begin
        InitializeRowOn();
        Head.Get('H1');
        Host.Trap();
        Page.Run(Page::"LT PLS Document", Head);
        UseDocument(Host);
        Host.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartRoute_Document_VariableRun_Reopen()
    var
        HostPage: Page "LT PLS Document";
    begin
        Initialize(false, false, true);
        HostPage.Run();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartRoute_Document_VariableRun_ReadReopen()
    var
        HostPage: Page "LT PLS Document";
    begin
        Initialize(false, true, true);
        HostPage.Run();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartRoute_Document_VariableRun_OpenRow()
    var
        HostPage: Page "LT PLS Document";
    begin
        Initialize(true, true, true);
        HostPage.Run();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN NYN NYN H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartRoute_Document_VariableRun_RowOn()
    var
        HostPage: Page "LT PLS Document";
    begin
        InitializeRowOn();
        HostPage.Run();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartRoute_Document_Action_Reopen()
    var
        Caller: TestPage "LT PLS Caller";
    begin
        Initialize(false, false, true);
        Caller.OpenEdit();
        Caller.RunDocument.Invoke();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartRoute_Document_Action_ReadReopen()
    var
        Caller: TestPage "LT PLS Caller";
    begin
        Initialize(false, true, true);
        Caller.OpenEdit();
        Caller.RunDocument.Invoke();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartRoute_Document_Action_OpenRow()
    var
        Caller: TestPage "LT PLS Caller";
    begin
        Initialize(true, true, true);
        Caller.OpenEdit();
        Caller.RunDocument.Invoke();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN NYN NYN H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartRoute_Document_Action_RowOn()
    var
        Caller: TestPage "LT PLS Caller";
    begin
        InitializeRowOn();
        Caller.OpenEdit();
        Caller.RunDocument.Invoke();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    procedure PartRoute_Document_ActionTrap_Reopen()
    var
        Host: TestPage "LT PLS Document";
        Caller: TestPage "LT PLS Caller";
    begin
        Initialize(false, false, true);
        Caller.OpenEdit();
        Host.Trap();
        Caller.RunDocument.Invoke();
        UseDocument(Host);
        Host.Close();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    procedure PartRoute_Document_ActionTrap_ReadReopen()
    var
        Host: TestPage "LT PLS Document";
        Caller: TestPage "LT PLS Caller";
    begin
        Initialize(false, true, true);
        Caller.OpenEdit();
        Host.Trap();
        Caller.RunDocument.Invoke();
        UseDocument(Host);
        Host.Close();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    procedure PartRoute_Document_ActionTrap_OpenRow()
    var
        Host: TestPage "LT PLS Document";
        Caller: TestPage "LT PLS Caller";
    begin
        Initialize(true, true, true);
        Caller.OpenEdit();
        Host.Trap();
        Caller.RunDocument.Invoke();
        UseDocument(Host);
        Host.Close();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN NYN NYN H1 Y');
        Observer.Verify();
    end;

    [Test]
    procedure PartRoute_Document_ActionTrap_RowOn()
    var
        Host: TestPage "LT PLS Document";
        Caller: TestPage "LT PLS Caller";
    begin
        InitializeRowOn();
        Caller.OpenEdit();
        Host.Trap();
        Caller.RunDocument.Invoke();
        UseDocument(Host);
        Host.Close();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartRoute_Document_ActionLink_Reopen()
    var
        Caller: TestPage "LT PLS Caller";
    begin
        Initialize(false, false, true);
        Caller.OpenEdit();
        Caller.LinkDocument.Invoke();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartRoute_Document_ActionLink_ReadReopen()
    var
        Caller: TestPage "LT PLS Caller";
    begin
        Initialize(false, true, true);
        Caller.OpenEdit();
        Caller.LinkDocument.Invoke();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartRoute_Document_ActionLink_OpenRow()
    var
        Caller: TestPage "LT PLS Caller";
    begin
        Initialize(true, true, true);
        Caller.OpenEdit();
        Caller.LinkDocument.Invoke();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN NYN NYN H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartRoute_Document_ActionLink_RowOn()
    var
        Caller: TestPage "LT PLS Caller";
    begin
        InitializeRowOn();
        Caller.OpenEdit();
        Caller.LinkDocument.Invoke();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartRoute_Document_ActionOnRec_Reopen()
    var
        Caller: TestPage "LT PLS Caller";
    begin
        Initialize(false, false, true);
        Caller.OpenEdit();
        Caller.OnRecDocument.Invoke();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartRoute_Document_ActionOnRec_ReadReopen()
    var
        Caller: TestPage "LT PLS Caller";
    begin
        Initialize(false, true, true);
        Caller.OpenEdit();
        Caller.OnRecDocument.Invoke();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN YYY YYY H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartRoute_Document_ActionOnRec_OpenRow()
    var
        Caller: TestPage "LT PLS Caller";
    begin
        Initialize(true, true, true);
        Caller.OpenEdit();
        Caller.OnRecDocument.Invoke();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN NYN NYN NYN H1 Y');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandleDocument')]
    procedure PartRoute_Document_ActionOnRec_RowOn()
    var
        Caller: TestPage "LT PLS Caller";
    begin
        InitializeRowOn();
        Caller.OpenEdit();
        Caller.OnRecDocument.Invoke();
        Caller.Close();
        Observer.Observe('reads', Reads);
        Observer.Expect('reads', ' NYN YYY H1 Y');
        Observer.Verify();
    end;
}
