// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-application#handler-methods
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); the CEM fixtures of CemFixtures.al (objects 99500..99512, codeunit 99512 sets the scene)
// local object: the handlers raise errors the other CEM files do not
// Probe (runner pull request 10794, page shapes it left unmeasured; the pinned handler error is the plain Error of
//   CemHandlerCaughtErrors.al): Page.RunModal of the CEM Card and CEM List, by object id and with a Page variable, and a
//   ModalPageHandler that (a) sets Ref to a value the TableRelation does not hold, (b) sets Code to 11 characters, (c) sets Name to
//   31 characters, (d) calls Confirm and (e) Message with no handler for them, (f) calls Close while OnClosePage raises, (g) calls
//   Close while OnQueryClosePage raises, (h) invokes OK while OnClosePage raises, (i) sets a Name that makes the table OnModify
//   raise and invokes Cancel, (j) the same and calls Close.
// Readings: how the call ended (RunModal result, or error text and code), the triggers that ran, the rows afterwards.
// BC versions: 27, 28, 29
// Every test binds only ModalPageHandlers (CemCardModalOther, CemListModalOther).
codeunit 57976 "PSP CEM Modal Other Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "CEM Cfg";
        Help: Codeunit "CEM Help";
        Runner: Codeunit "CEM Runner";

    [ModalPageHandler]
    procedure CemCardModalOther(var P: TestPage "CEM Card")
    begin
        case Cfg.Mode() of
            10:
                P.Ref.SetValue('NOCODE');
            11:
                P.Code.SetValue('ELEVENCHARS');
            12:
                P.Name.SetValue('0123456789012345678901234567890');
            20:
                if Confirm('CEM confirm?') then;
            21:
                Message('CEM message');
            30:
                P.Close();
            31:
                P.OK().Invoke();
            32:
                begin
                    P.Name.SetValue('FAILMOD');
                    P.Cancel().Invoke();
                end;
            33:
                begin
                    P.Name.SetValue('FAILMOD');
                    P.Close();
                end;
        end;
    end;

    [ModalPageHandler]
    procedure CemListModalOther(var P: TestPage "CEM List")
    begin
        case Cfg.Mode() of
            10:
                P.Ref.SetValue('NOCODE');
            11:
                P.Code.SetValue('ELEVENCHARS');
            12:
                P.Name.SetValue('0123456789012345678901234567890');
            20:
                if Confirm('CEM confirm?') then;
            21:
                Message('CEM message');
            30:
                P.Close();
            31:
                P.OK().Invoke();
            32:
                begin
                    P.Name.SetValue('FAILMOD');
                    P.Cancel().Invoke();
                end;
            33:
                begin
                    P.Name.SetValue('FAILMOD');
                    P.Close();
                end;
        end;
    end;

    [Test]
    [HandlerFunctions('CemCardModalOther')]
    procedure CardRunModalStatic_Handler_TestValidation_Relation()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('none', 'card', 10);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Card", Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemCardModalOther')]
    procedure CardRunModalStatic_Handler_TestValidation_CodeLength()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('none', 'card', 11);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Card", Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemCardModalOther')]
    procedure CardRunModalStatic_Handler_TestValidation_NameLength()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('none', 'card', 12);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Card", Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemCardModalOther')]
    procedure CardRunModalStatic_Handler_ConfirmNoHandler()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('none', 'card', 20);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Card", Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemCardModalOther')]
    procedure CardRunModalStatic_Handler_MessageNoHandler()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('none', 'card', 21);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Card", Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemCardModalOther')]
    procedure CardRunModalStatic_Handler_Close_OnClosePageRaises()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('close', 'card', 30);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Card", Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemCardModalOther')]
    procedure CardRunModalStatic_Handler_Close_OnQueryClosePageRaises()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('query', 'card', 30);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Card", Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemCardModalOther')]
    procedure CardRunModalStatic_Handler_OkInvoke_OnClosePageRaises()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('close', 'card', 31);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Card", Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemCardModalOther')]
    procedure CardRunModalStatic_Handler_CancelInvoke_TableOnModifyRaises()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('none', 'card', 32);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Card", Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemCardModalOther')]
    procedure CardRunModalStatic_Handler_Close_AfterSetValue_TableOnModifyRaises()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('none', 'card', 33);
        Row.Get('R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM Card", Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemCardModalOther')]
    procedure CardRunModalVariable_Handler_TestValidation_Relation()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('none', 'card', 10);
        Row.Get('R1');
        asserterror begin
            Res := Runner.ModalCardVariable(Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemCardModalOther')]
    procedure CardRunModalVariable_Handler_TestValidation_CodeLength()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('none', 'card', 11);
        Row.Get('R1');
        asserterror begin
            Res := Runner.ModalCardVariable(Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemCardModalOther')]
    procedure CardRunModalVariable_Handler_TestValidation_NameLength()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('none', 'card', 12);
        Row.Get('R1');
        asserterror begin
            Res := Runner.ModalCardVariable(Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemCardModalOther')]
    procedure CardRunModalVariable_Handler_ConfirmNoHandler()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('none', 'card', 20);
        Row.Get('R1');
        asserterror begin
            Res := Runner.ModalCardVariable(Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemCardModalOther')]
    procedure CardRunModalVariable_Handler_MessageNoHandler()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('none', 'card', 21);
        Row.Get('R1');
        asserterror begin
            Res := Runner.ModalCardVariable(Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemCardModalOther')]
    procedure CardRunModalVariable_Handler_Close_OnClosePageRaises()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('close', 'card', 30);
        Row.Get('R1');
        asserterror begin
            Res := Runner.ModalCardVariable(Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemCardModalOther')]
    procedure CardRunModalVariable_Handler_Close_OnQueryClosePageRaises()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('query', 'card', 30);
        Row.Get('R1');
        asserterror begin
            Res := Runner.ModalCardVariable(Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemCardModalOther')]
    procedure CardRunModalVariable_Handler_OkInvoke_OnClosePageRaises()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('close', 'card', 31);
        Row.Get('R1');
        asserterror begin
            Res := Runner.ModalCardVariable(Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemCardModalOther')]
    procedure CardRunModalVariable_Handler_CancelInvoke_TableOnModifyRaises()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('none', 'card', 32);
        Row.Get('R1');
        asserterror begin
            Res := Runner.ModalCardVariable(Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemCardModalOther')]
    procedure CardRunModalVariable_Handler_Close_AfterSetValue_TableOnModifyRaises()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('none', 'card', 33);
        Row.Get('R1');
        asserterror begin
            Res := Runner.ModalCardVariable(Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemListModalOther')]
    procedure ListRunModalStatic_Handler_TestValidation_Relation()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('none', 'list', 10);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM List", Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemListModalOther')]
    procedure ListRunModalStatic_Handler_TestValidation_CodeLength()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('none', 'list', 11);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM List", Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemListModalOther')]
    procedure ListRunModalStatic_Handler_TestValidation_NameLength()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('none', 'list', 12);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM List", Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemListModalOther')]
    procedure ListRunModalStatic_Handler_ConfirmNoHandler()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('none', 'list', 20);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM List", Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemListModalOther')]
    procedure ListRunModalStatic_Handler_MessageNoHandler()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('none', 'list', 21);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM List", Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemListModalOther')]
    procedure ListRunModalStatic_Handler_Close_OnClosePageRaises()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('close', 'list', 30);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM List", Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemListModalOther')]
    procedure ListRunModalStatic_Handler_Close_OnQueryClosePageRaises()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('query', 'list', 30);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM List", Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemListModalOther')]
    procedure ListRunModalStatic_Handler_OkInvoke_OnClosePageRaises()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('close', 'list', 31);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM List", Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemListModalOther')]
    procedure ListRunModalStatic_Handler_CancelInvoke_TableOnModifyRaises()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('none', 'list', 32);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM List", Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemListModalOther')]
    procedure ListRunModalStatic_Handler_Close_AfterSetValue_TableOnModifyRaises()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('none', 'list', 33);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Res := Page.RunModal(Page::"CEM List", Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemListModalOther')]
    procedure ListRunModalVariable_Handler_TestValidation_Relation()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('none', 'list', 10);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Res := Runner.ModalListVariable(Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemListModalOther')]
    procedure ListRunModalVariable_Handler_TestValidation_CodeLength()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('none', 'list', 11);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Res := Runner.ModalListVariable(Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemListModalOther')]
    procedure ListRunModalVariable_Handler_TestValidation_NameLength()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('none', 'list', 12);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Res := Runner.ModalListVariable(Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemListModalOther')]
    procedure ListRunModalVariable_Handler_ConfirmNoHandler()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('none', 'list', 20);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Res := Runner.ModalListVariable(Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemListModalOther')]
    procedure ListRunModalVariable_Handler_MessageNoHandler()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('none', 'list', 21);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Res := Runner.ModalListVariable(Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemListModalOther')]
    procedure ListRunModalVariable_Handler_Close_OnClosePageRaises()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('close', 'list', 30);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Res := Runner.ModalListVariable(Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemListModalOther')]
    procedure ListRunModalVariable_Handler_Close_OnQueryClosePageRaises()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('query', 'list', 30);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Res := Runner.ModalListVariable(Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemListModalOther')]
    procedure ListRunModalVariable_Handler_OkInvoke_OnClosePageRaises()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('close', 'list', 31);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Res := Runner.ModalListVariable(Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemListModalOther')]
    procedure ListRunModalVariable_Handler_CancelInvoke_TableOnModifyRaises()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('none', 'list', 32);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Res := Runner.ModalListVariable(Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;

    [Test]
    [HandlerFunctions('CemListModalOther')]
    procedure ListRunModalVariable_Handler_Close_AfterSetValue_TableOnModifyRaises()
    var
        O: Codeunit "Probe Observer";
        Row: Record "CEM Row";
        Res: Action;
    begin
        Help.Setup('none', 'list', 33);
        Row.Get('R1');
        Row.SetRange("Code", 'R1');
        asserterror begin
            Res := Runner.ModalListVariable(Row);
            O.Observe('returned', Format(Res) + ' | ' + Cfg.Peek() + '| ' + Help.Names());
            Error('CEM_NO_ERROR');
        end;
        O.ObserveError('end');
        O.Observe('log', Cfg.Take());
        O.Observe('rows', Help.Names());
        Cfg.Quiet();
        O.Finish();
    end;
}
