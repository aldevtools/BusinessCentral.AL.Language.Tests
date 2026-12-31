// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onfindrecord-page-trigger
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5+
// Facts: what BC reads at the close of a page whose list part was filled before the part's first read.
// Result: observe round.
// Fixtures used: PartHostFilledCloseObjects.al, PartHostFilledOpenObjects.al, "Probe Observer".
codeunit 79713 "PHF Close Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Initialize(Rows: Integer; Position: Integer)
    var
        Host: Record "PHF Host";
        Line: Record "PHF Row";
        Log: Codeunit "PHF Log";
    begin
        Host.DeleteAll();
        Line.DeleteAll();
        Host."No." := 'H1';
        Host.Insert();
        Log.Setup(Rows, Position, 'HostGetRecord');
    end;

    [Test]
    procedure Card_PartFilledOnRowTwoOfTwenty_OpenAndClose()
    var
        Log: Codeunit "PHF Log";
        Card: TestPage "PHF Card";
    begin
        Initialize(20, 2);
        Card.OpenView();
        Observer.Observe('open', Log.Take());
        Card.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Card_PartFilledOnRowTenOfTwenty_OpenAndClose()
    var
        Log: Codeunit "PHF Log";
        Card: TestPage "PHF Card";
    begin
        Initialize(20, 10);
        Card.OpenView();
        Observer.Observe('open', Log.Take());
        Card.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Card_PartFilledOnRowTwoOfFive_OpenAndClose()
    var
        Log: Codeunit "PHF Log";
        Card: TestPage "PHF Card";
    begin
        Initialize(5, 2);
        Card.OpenView();
        Observer.Observe('open', Log.Take());
        Card.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure TwoParts_FilledOnRowThree_Close()
    var
        Log: Codeunit "PHF Log";
        Card: TestPage "PHF Two Card";
    begin
        Initialize(3, 3);
        Card.OpenView();
        Observer.Observe('open', Log.Take());
        Card.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure CloseTriggers_PartFilledOnRowThree_Close()
    var
        Log: Codeunit "PHF Log";
        Card: TestPage "PHF Close Card";
    begin
        Initialize(3, 3);
        Card.OpenView();
        Observer.Observe('open', Log.Take());
        Card.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure CloseTriggers_PartFilledOnRowThree_Ok()
    var
        Log: Codeunit "PHF Log";
        Card: TestPage "PHF Close Card";
    begin
        Initialize(3, 3);
        Card.OpenView();
        Observer.Observe('open', Log.Take());
        Card.OK().Invoke();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Card_PartFilledOnRowThree_Ok()
    var
        Log: Codeunit "PHF Log";
        Card: TestPage "PHF Card";
    begin
        Initialize(3, 3);
        Card.OpenView();
        Observer.Observe('open', Log.Take());
        Card.OK().Invoke();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Card_PartFilledOnRowOne_Close()
    var
        Log: Codeunit "PHF Log";
        Card: TestPage "PHF Card";
    begin
        Initialize(3, 1);
        Card.OpenView();
        Observer.Observe('open', Log.Take());
        Card.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Action_PartMovedToRowFive_Close()
    var
        Log: Codeunit "PHF Log";
        Card: TestPage "PHF Act Card";
    begin
        Initialize(5, 3);
        Card.OpenView();
        Observer.Observe('open', Log.Take());
        Card.MoveLast.Invoke();
        Observer.Observe('act', Log.Take());
        Card.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Action_PartMovedToRowFive_ReadsOnAfter()
    var
        Log: Codeunit "PHF Log";
        Card: TestPage "PHF Act Card";
    begin
        Initialize(5, 3);
        Card.OpenView();
        Observer.Observe('open', Log.Take());
        Card.MoveLast.Invoke();
        Observer.Observe('act', Log.Take());
        Observer.Observe('value', Card.Lines.LineNo.Value());
        Observer.Observe('previous', Format(Card.Lines.Previous(), 0, 9));
        Observer.Observe('moves', Log.Take());
        Card.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Action_PartHidden_Close()
    var
        Log: Codeunit "PHF Log";
        Card: TestPage "PHF Act Card";
    begin
        Initialize(3, 3);
        Card.OpenView();
        Observer.Observe('open', Log.Take());
        Card.Hide.Invoke();
        Observer.Observe('act', Log.Take());
        Observer.Observe('visible', Format(Card.Lines.Visible(), 0, 9));
        Observer.Observe('visible_log', Log.Take());
        Card.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Action_PartHiddenWithUpdate_Close()
    var
        Log: Codeunit "PHF Log";
        Card: TestPage "PHF Act Card";
    begin
        Initialize(3, 3);
        Card.OpenView();
        Observer.Observe('open', Log.Take());
        Card.HideUpdate.Invoke();
        Observer.Observe('act', Log.Take());
        Observer.Observe('visible', Format(Card.Lines.Visible(), 0, 9));
        Observer.Observe('visible_log', Log.Take());
        Card.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Action_NoAction_Close()
    var
        Log: Codeunit "PHF Log";
        Card: TestPage "PHF Act Card";
    begin
        Initialize(3, 3);
        Card.OpenView();
        Observer.Observe('open', Log.Take());
        Card.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Action_PageCodeCloses()
    var
        Log: Codeunit "PHF Log";
        Card: TestPage "PHF Act Card";
    begin
        Initialize(3, 3);
        Card.OpenView();
        Observer.Observe('open', Log.Take());
        Card.Shut.Invoke();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    procedure Nested_PartFilledOnRowThree_Close()
    var
        Log: Codeunit "PHF Log";
        Card: TestPage "PHF Outer Card";
    begin
        Initialize(3, 3);
        Card.OpenView();
        Observer.Observe('open', Log.Take());
        Card.Close();
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Modal_HandlerCallsCloseHandler')]
    procedure Modal_HandlerCallsClose()
    var
        Log: Codeunit "PHF Log";
    begin
        Initialize(3, 3);
        Page.RunModal(Page::"PHF Card");
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Modal_HandlerRaisesHandler')]
    procedure Modal_HandlerRaises()
    var
        Log: Codeunit "PHF Log";
    begin
        Initialize(3, 3);
        asserterror Page.RunModal(Page::"PHF Card");
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Modal_HandlerInvokesOkHandler')]
    procedure Modal_HandlerInvokesOk()
    var
        Log: Codeunit "PHF Log";
    begin
        Initialize(3, 3);
        Page.RunModal(Page::"PHF Card");
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalTwoParts_HandlerLeavesOpenHandler')]
    procedure ModalTwoParts_HandlerLeavesOpen()
    var
        Log: Codeunit "PHF Log";
    begin
        Initialize(3, 3);
        Page.RunModal(Page::"PHF Two Card");
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalCloseTriggers_HandlerLeavesOpenHandler')]
    procedure ModalCloseTriggers_HandlerLeavesOpen()
    var
        Log: Codeunit "PHF Log";
    begin
        Initialize(3, 3);
        Page.RunModal(Page::"PHF Close Card");
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('ModalPageCodeClosesHandler')]
    procedure ModalPageCodeCloses()
    var
        Log: Codeunit "PHF Log";
    begin
        Initialize(3, 3);
        Page.RunModal(Page::"PHF Act Card");
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Run_HandlerRaisesHandler')]
    procedure Run_HandlerRaises()
    var
        Log: Codeunit "PHF Log";
    begin
        Initialize(3, 3);
        asserterror Page.Run(Page::"PHF Card");
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('Run_HandlerLeavesOpenHandler')]
    procedure Run_HandlerLeavesOpen()
    var
        Log: Codeunit "PHF Log";
    begin
        Initialize(3, 3);
        Page.Run(Page::"PHF Card");
        Observer.Observe('close', Log.Take());
        Observer.Finish();
    end;

    [ModalPageHandler]
    procedure Modal_HandlerCallsCloseHandler(var Card: TestPage "PHF Card")
    var
        Log: Codeunit "PHF Log";
    begin
        Observer.Observe('open', Log.Take());
        Card.Close();
        Observer.Observe('handler', Log.Take());
    end;

    [ModalPageHandler]
    procedure Modal_HandlerRaisesHandler(var Card: TestPage "PHF Card")
    var
        Log: Codeunit "PHF Log";
    begin
        Observer.Observe('open', Log.Take());
        Error('boom');
        Observer.Observe('handler', Log.Take());
    end;

    [ModalPageHandler]
    procedure Modal_HandlerInvokesOkHandler(var Card: TestPage "PHF Card")
    var
        Log: Codeunit "PHF Log";
    begin
        Observer.Observe('open', Log.Take());
        Card.OK().Invoke();
        Observer.Observe('handler', Log.Take());
    end;

    [ModalPageHandler]
    procedure ModalTwoParts_HandlerLeavesOpenHandler(var Card: TestPage "PHF Two Card")
    var
        Log: Codeunit "PHF Log";
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('handler', Log.Take());
    end;

    [ModalPageHandler]
    procedure ModalCloseTriggers_HandlerLeavesOpenHandler(var Card: TestPage "PHF Close Card")
    var
        Log: Codeunit "PHF Log";
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('handler', Log.Take());
    end;

    [ModalPageHandler]
    procedure ModalPageCodeClosesHandler(var Card: TestPage "PHF Act Card")
    var
        Log: Codeunit "PHF Log";
    begin
        Observer.Observe('open', Log.Take());
        Card.Shut.Invoke();
        Observer.Observe('handler', Log.Take());
    end;

    [PageHandler]
    procedure Run_HandlerRaisesHandler(var Card: TestPage "PHF Card")
    var
        Log: Codeunit "PHF Log";
    begin
        Observer.Observe('open', Log.Take());
        Error('boom');
        Observer.Observe('handler', Log.Take());
    end;

    [PageHandler]
    procedure Run_HandlerLeavesOpenHandler(var Card: TestPage "PHF Card")
    var
        Log: Codeunit "PHF Log";
    begin
        Observer.Observe('open', Log.Take());
        Observer.Observe('handler', Log.Take());
    end;
}
