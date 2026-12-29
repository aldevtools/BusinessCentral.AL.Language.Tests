// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onqueryclosepage-page-trigger
// Scope: in-scope
// Fixtures used: Assert (60021); own objects in R12427ClosePages.al
// Probe: al-runner issues 12427 and 12428. A Card reads its row again after another page's action or View(), and the row
//   is deleted, outside the page's view or filter, or OnFindRecord answers another row. Which close triggers run, in which
//   order and with which CloseAction, what happens when OnQueryClosePage answers false or raises or OnClosePage raises,
//   what a later read, SetValue, action, Close and OpenEdit do, and the same for an extension's and a subscriber's
//   triggers. Each test asserts one string: e = the event that closes the page, r = read, s = SetValue, a = action,
//   c = Close, o = OpenEdit; after each, the error text and code (or ok) and the triggers that ran since the step before
//   (F(Which) OnFindRecord, G OnAfterGetRecord, C OnAfterGetCurrRecord, Q:CloseAction, Z OnClosePage; x = extension,
//   s = subscriber).
// Result:
//   The platform closes the page: OnQueryClosePage (CloseAction OK, LookupCancel on a page run with RunModal), then
//   OnClosePage. A deleted row is not read first; a row outside the view or filter is. A false answer keeps the page open:
//   values are empty, SetValue raises TestRowNotFound, and Close asks again. An error in OnQueryClosePage closes the page
//   without OnClosePage; after another page's action the text is shown as a message, after View() nothing is raised.
//   An error in OnClosePage is raised wrapped after another page's action, and not raised after View().
// Measured on BC 28.5. CI runs 27.5 and 29.0 as well.
// Not measured: an OnQueryClosePage that answers false for a temporary source or a modal page; a temporary row removed
//   by something else than the page's own action; a ListPart or a Document page that closes this way.
// BC versions: 27, 28, 29

codeunit 86487 "RC Close Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        State: Codeunit "RC State";
        Change: Codeunit "RC Change";
        Refusing: Boolean;

    local procedure Init(Query: Text; Close: Text)
    var
        Row: Record "RC Row";
    begin
        Row.DeleteAll();
        Row."No." := 'X';
        Row.Txt := 'old';
        Row.Kind := 'A';
        Row.Insert();
        Row."No." := 'Y';
        Row.Txt := 'yold';
        Row.Insert();
        Commit();
        State.Setup(Query, Close);
        Refusing := Query = 'no';
    end;

    local procedure Res(): Text
    var
        T: Text;
    begin
        T := GetLastErrorText();
        if T <> 'ok' then
            T := T + ' [' + GetLastErrorCode() + ']';
        exit(T + ' {' + State.Take() + '}');
    end;

    local procedure Check(Expected: Text; Actual: Text)
    begin
        Assert.AreEqual(Expected, Actual, 'observed on real BC');
    end;

    local procedure Later(var P: TestPage "RC Card") T: Text
    var
        V: Text;
    begin
        asserterror begin
            V := P."No.".Value() + ',' + P.Txt.Value();
            Error('ok:%1', V);
        end;
        T := ' r=' + Res();
        asserterror begin
            P.Txt.SetValue('typed');
            Error('ok');
        end;
        T += ' s=' + Res();
        asserterror begin
            P.Own.Invoke();
            Error('ok');
        end;
        T += ' a=' + Res();
        // A page that refused stays open for later tests, so it may close from here on.
        if Refusing then
            State.Setup('yes', 'ok');
        asserterror begin
            P.Close();
            Error('ok');
        end;
        T += ' c=' + Res();
        asserterror begin
            P.OpenEdit();
            Error('ok:%1', P."No.".Value());
        end;
        T += ' o=' + Res();
    end;

    local procedure ByAction(Way: Text; Query: Text; Close: Text): Text
    var
        P: TestPage "RC Card";
        W: TestPage "RC Writer";
        T: Text;
    begin
        Init(Query, Close);
        if Way = 'view' then
            P.OpenView()
        else
            P.OpenEdit();
        P.First();
        W.OpenEdit();
        if Way = 'filter' then begin
            P.Filter.SetFilter(Txt, 'old');
            P.First();
        end;
        State.Take();
        asserterror begin
            case Way of
                'del', 'view':
                    W.Del.Invoke();
                'out':
                    W.Out.Invoke();
                'filter':
                    W.Put.Invoke();
                'jump':
                    W.Jump.Invoke();
            end;
            Error('ok');
        end;
        T := 'e=' + Res() + Later(P);
        exit(T);
    end;

    local procedure ByView(Way: Text; Query: Text; Close: Text): Text
    var
        P: TestPage "RC Card";
        T: Text;
    begin
        Init(Query, Close);
        P.OpenEdit();
        P.First();
        case Way of
            'del':
                Change.Delete('X');
            'out':
                Change.Kind('X', 'B');
            'jump':
                Change.Txt('X', 'jump');
        end;
        Commit();
        State.Take();
        asserterror begin
            P.View().Invoke();
            Error('ok');
        end;
        T := 'e=' + Res() + Later(P);
        exit(T);
    end;

    [Test]
    procedure Del_Yes()
    begin
        Check('e=ok {Q:OK Z} r=The TestPage is not open. [TestPageNotOpened] {} s=The TestPage is not open. [TestPageNotOpened] {} a=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {} o=ok:Y [Dialog] {F(=><) GY CY}', ByAction('del', 'yes', 'ok'));
    end;

    [Test]
    procedure Del_No()
    begin
        Check('e=ok {Q:OK} r=ok:, [Dialog] {} s=The row does not exist on the TestPage. [TestRowNotFound] {} a=ok {GX own GY F(=><) GY CY} c=ok {Q:OK Z} o=ok:Y [Dialog] {F(=><) GY CY}', ByAction('del', 'no', 'ok'));
    end;

    [Test]
    procedure Del_QueryErr()
    begin
        Check('e=Unhandled UI: Message qerr [MissingUIHandler] {Q:OK} r=The TestPage is not open. [TestPageNotOpened] {} s=The TestPage is not open. [TestPageNotOpened] {} a=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {} o=ok:Y [Dialog] {F(=><) GY CY}', ByAction('del', 'err', 'ok'));
    end;

    [Test]
    procedure Del_CloseErr()
    begin
        Check('e=One or more errors occurred while closing the page.\\zerr [TestWrapped] {Q:OK Z} r=The TestPage is not open. [TestPageNotOpened] {} s=The TestPage is not open. [TestPageNotOpened] {} a=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {} o=ok:Y [Dialog] {F(=><) GY CY}', ByAction('del', 'yes', 'err'));
    end;

    [Test]
    procedure Del_OpenView()
    begin
        Check('e=ok {Q:OK Z} r=The TestPage is not open. [TestPageNotOpened] {} s=The TestPage is not open. [TestPageNotOpened] {} a=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {} o=ok:Y [Dialog] {F(=><) GY CY}', ByAction('view', 'yes', 'ok'));
    end;

    [Test]
    procedure Out_Yes()
    begin
        Check('e=ok {F(=) Q:OK Z} r=The TestPage is not open. [TestPageNotOpened] {} s=The TestPage is not open. [TestPageNotOpened] {} a=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {} o=ok:Y [Dialog] {F(=><) GY CY}', ByAction('out', 'yes', 'ok'));
    end;

    [Test]
    procedure Out_No()
    begin
        Check('e=ok {F(=) Q:OK} r=ok:, [Dialog] {} s=The row does not exist on the TestPage. [TestRowNotFound] {} a=ok {GX own GY F(=><) GY CY} c=ok {Q:OK Z} o=ok:Y [Dialog] {F(=><) GY CY}', ByAction('out', 'no', 'ok'));
    end;

    [Test]
    procedure Out_QueryErr()
    begin
        Check('e=Unhandled UI: Message qerr [MissingUIHandler] {F(=) Q:OK} r=The TestPage is not open. [TestPageNotOpened] {} s=The TestPage is not open. [TestPageNotOpened] {} a=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {} o=ok:Y [Dialog] {F(=><) GY CY}', ByAction('out', 'err', 'ok'));
    end;

    [Test]
    procedure Out_CloseErr()
    begin
        Check('e=One or more errors occurred while closing the page.\\zerr [TestWrapped] {F(=) Q:OK Z} r=The TestPage is not open. [TestPageNotOpened] {} s=The TestPage is not open. [TestPageNotOpened] {} a=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {} o=ok:Y [Dialog] {F(=><) GY CY}', ByAction('out', 'yes', 'err'));
    end;

    [Test]
    procedure Filter_Yes()
    begin
        Check('e=ok {F(=) Q:OK Z} r=The TestPage is not open. [TestPageNotOpened] {} s=The TestPage is not open. [TestPageNotOpened] {} a=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {} o=ok:X [Dialog] {F(=><) GX CX}', ByAction('filter', 'yes', 'ok'));
    end;

    [Test]
    procedure Filter_No()
    begin
        Check('e=ok {F(=) Q:OK} r=ok:, [Dialog] {} s=The row does not exist on the TestPage. [TestRowNotFound] {} a=ok {own F(=><) C} c=ok {Q:OK Z} o=ok:X [Dialog] {F(=><) GX CX}', ByAction('filter', 'no', 'ok'));
    end;

    [Test]
    procedure Jump_Yes()
    begin
        Check('e=ok {F(=) GY CY Q:OK Z} r=The TestPage is not open. [TestPageNotOpened] {} s=The TestPage is not open. [TestPageNotOpened] {} a=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {} o=ok:X [Dialog] {F(=><) GX CX}', ByAction('jump', 'yes', 'ok'));
    end;

    [Test]
    procedure Jump_No()
    begin
        Check('e=ok {F(=) GY CY Q:OK} r=ok:, [Dialog] {} s=The row does not exist on the TestPage. [TestRowNotFound] {} a=ok {GY own GY F(=><) GY CY} c=ok {Q:OK Z} o=ok:X [Dialog] {F(=><) GX CX}', ByAction('jump', 'no', 'ok'));
    end;

    [Test]
    procedure ViewDel_Yes()
    begin
        Check('e=ok {F(=) Q:OK Z} r=The TestPage is not open. [TestPageNotOpened] {} s=The TestPage is not open. [TestPageNotOpened] {} a=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {} o=ok:Y [Dialog] {F(=><) GY CY}', ByView('del', 'yes', 'ok'));
    end;

    [Test]
    procedure ViewDel_No()
    begin
        Check('e=ok {F(=) Q:OK} r=ok:, [Dialog] {} s=The row does not exist on the TestPage. [TestRowNotFound] {} a=ok {GX own GY F(=><) GY CY} c=ok {Q:OK Z} o=ok:Y [Dialog] {F(=><) GY CY}', ByView('del', 'no', 'ok'));
    end;

    [Test]
    procedure ViewOut_Yes()
    begin
        Check('e=ok {F(=) Q:OK Z} r=The TestPage is not open. [TestPageNotOpened] {} s=The TestPage is not open. [TestPageNotOpened] {} a=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {} o=ok:Y [Dialog] {F(=><) GY CY}', ByView('out', 'yes', 'ok'));
    end;

    [Test]
    procedure ViewOut_No()
    begin
        Check('e=ok {F(=) Q:OK} r=ok:, [Dialog] {} s=The row does not exist on the TestPage. [TestRowNotFound] {} a=ok {GX own GY F(=><) GY CY} c=ok {Q:OK Z} o=ok:Y [Dialog] {F(=><) GY CY}', ByView('out', 'no', 'ok'));
    end;

    [Test]
    procedure ViewOut_QueryErr()
    begin
        Check('e=ok {F(=) Q:OK} r=The TestPage is not open. [TestPageNotOpened] {} s=The TestPage is not open. [TestPageNotOpened] {} a=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {} o=ok:Y [Dialog] {F(=><) GY CY}', ByView('out', 'err', 'ok'));
    end;

    [Test]
    procedure ViewOut_CloseErr()
    begin
        Check('e=ok {F(=) Q:OK Z} r=The TestPage is not open. [TestPageNotOpened] {} s=The TestPage is not open. [TestPageNotOpened] {} a=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {} o=ok:Y [Dialog] {F(=><) GY CY}', ByView('out', 'yes', 'err'));
    end;

    [Test]
    procedure ViewJump_Yes()
    begin
        Check('e=ok {F(=) GY CY Q:OK Z} r=The TestPage is not open. [TestPageNotOpened] {} s=The TestPage is not open. [TestPageNotOpened] {} a=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {} o=ok:X [Dialog] {F(=><) GX CX}', ByView('jump', 'yes', 'ok'));
    end;

    [Test]
    procedure ViewJump_No()
    begin
        Check('e=ok {F(=) GY CY Q:OK} r=ok:, [Dialog] {} s=The row does not exist on the TestPage. [TestRowNotFound] {} a=ok {GY own GY F(=><) GY CY} c=ok {Q:OK Z} o=ok:X [Dialog] {F(=><) GX CX}', ByView('jump', 'no', 'ok'));
    end;

    local procedure ExtDel(Query: Text; Close: Text): Text
    var
        P: TestPage "RC Ext Card";
        W: TestPage "RC Writer";
        T: Text;
        V: Text;
    begin
        Init(Query, Close);
        P.OpenEdit();
        P.First();
        W.OpenEdit();
        State.Take();
        asserterror begin
            W.Del.Invoke();
            Error('ok');
        end;
        T := 'e=' + Res();
        asserterror begin
            V := P."No.".Value() + ',' + P.Txt.Value();
            Error('ok:%1', V);
        end;
        T += ' r=' + Res();
        if Refusing then
            State.Setup('yes', 'ok');
        asserterror begin
            P.Close();
            Error('ok');
        end;
        T += ' c=' + Res();
        exit(T);
    end;

    local procedure SubDel(Query: Text; Close: Text): Text
    var
        P: TestPage "RC Sub Card";
        W: TestPage "RC Writer";
        T: Text;
        V: Text;
    begin
        Init(Query, Close);
        P.OpenEdit();
        P.First();
        W.OpenEdit();
        State.Take();
        asserterror begin
            W.Del.Invoke();
            Error('ok');
        end;
        T := 'e=' + Res();
        asserterror begin
            V := P."No.".Value() + ',' + P.Txt.Value();
            Error('ok:%1', V);
        end;
        T += ' r=' + Res();
        if Refusing then
            State.Setup('yes', 'ok');
        asserterror begin
            P.Close();
            Error('ok');
        end;
        T += ' c=' + Res();
        exit(T);
    end;

    [Test]
    procedure Ext_Yes()
    begin
        Check('e=ok {xQ:OK xZ} r=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {}', ExtDel('yes', 'ok'));
    end;

    [Test]
    procedure Ext_No()
    begin
        Check('e=ok {xQ:OK} r=ok:, [Dialog] {} c=ok {xQ:OK xZ}', ExtDel('no', 'ok'));
    end;

    [Test]
    procedure Ext_QueryErr()
    begin
        Check('e=Unhandled UI: Message qerr [MissingUIHandler] {xQ:OK} r=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {}', ExtDel('err', 'ok'));
    end;

    [Test]
    procedure Sub_Yes()
    begin
        Check('e=ok {sQ:X sZ} r=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {}', SubDel('yes', 'ok'));
    end;

    [Test]
    procedure Sub_No()
    begin
        Check('e=ok {sQ:X} r=ok:, [Dialog] {} c=ok {sQ:X sZ}', SubDel('no', 'ok'));
    end;

    [Test]
    procedure Sub_QueryErr()
    begin
        Check('e=Unhandled UI: Message qerr [MissingUIHandler] {sQ:X} r=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {}', SubDel('err', 'ok'));
    end;

    local procedure TempLater(var P: TestPage "RC Temp Card") T: Text
    var
        V: Text;
    begin
        asserterror begin
            V := P."No.".Value() + ',' + P.Txt.Value();
            Error('ok:%1', V);
        end;
        T := ' r=' + Res();
        asserterror begin
            P.Close();
            Error('ok');
        end;
        T += ' c=' + Res();
    end;

    [Test]
    procedure Temp_OwnDrop()
    var
        P: TestPage "RC Temp Card";
        T: Text;
    begin
        Init('yes', 'ok');
        P.OpenEdit();
        State.Take();
        asserterror begin
            P.Drop.Invoke();
            Error('ok');
        end;
        T := 'e=' + Res() + TempLater(P);
        Check('e=ok {GX Q:OK Z} r=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {}', T);
    end;

    [Test]
    procedure Temp_OwnDrop_View()
    var
        P: TestPage "RC Temp Card";
        T: Text;
    begin
        Init('yes', 'ok');
        P.OpenEdit();
        P.Drop.Invoke();
        State.Take();
        asserterror begin
            P.View().Invoke();
            Error('ok');
        end;
        T := 'e=' + Res() + TempLater(P);
        Check('e=The TestPage is not open. [TestPageNotOpened] {} r=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {}', T);
    end;

    local procedure ReadLater(var P: TestPage "RC Card") T: Text
    var
        V: Text;
    begin
        asserterror begin
            V := P."No.".Value() + ',' + P.Txt.Value();
            Error('ok:%1', V);
        end;
        T := ' r=' + Res();
    end;

    [Test]
    procedure Reinsert_SameKey()
    var
        P: TestPage "RC Card";
        W: TestPage "RC Writer";
        T: Text;
    begin
        Init('yes', 'ok');
        P.OpenEdit();
        P.First();
        W.OpenEdit();
        State.Take();
        asserterror begin
            W.Reins.Invoke();
            Error('ok');
        end;
        T := 'e=' + Res() + ReadLater(P);
        Check('e=ok {Q:OK Z} r=The TestPage is not open. [TestPageNotOpened] {}', T);
    end;

    [Test]
    [HandlerFunctions('DialogActionHandler')]
    procedure ModalPageAction_Writes()
    var
        P: TestPage "RC Card";
        W: TestPage "RC Writer";
        T: Text;
    begin
        Init('yes', 'ok');
        P.OpenEdit();
        P.First();
        W.OpenEdit();
        State.Take();
        asserterror begin
            W.Modal.Invoke();
            Error('ok');
        end;
        T := 'e=' + Res() + ReadLater(P);
        Check('e=ok {F(=) GX CX in} r=ok:X,modal [Dialog] {}', T);
    end;

    [ModalPageHandler]
    procedure DialogActionHandler(var D: TestPage "RC Dialog")
    begin
        D.PutX.Invoke();
        State.Add('in');
        D.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('WriterPageHandler')]
    procedure PageHandlerWrites_HeldCard()
    var
        P: TestPage "RC Card";
        T: Text;
    begin
        Init('yes', 'ok');
        P.OpenEdit();
        P.First();
        State.Take();
        asserterror begin
            Page.Run(Page::"RC Writer");
            Error('ok');
        end;
        T := 'e=' + Res() + ReadLater(P);
        Check('e=ok {F(=) GX CX in} r=ok:X,var [Dialog] {}', T);
    end;

    [PageHandler]
    procedure WriterPageHandler(var W: TestPage "RC Writer")
    begin
        W.Put.Invoke();
        State.Add('in');
    end;

    [Test]
    [HandlerFunctions('CardPageHandler')]
    procedure PageHandlerCard_WriterInside()
    var
        Row: Record "RC Row";
    begin
        Init('yes', 'ok');
        Row.Get('X');
        State.Take();
        asserterror begin
            Page.Run(Page::"RC Card", Row);
            Error('ok');
        end;
        Check('e=ok {F(=) GX CX [open] F(=) GX CX v=X,var Q:OK Z [del]}', 'e=' + Res());
    end;

    [PageHandler]
    procedure CardPageHandler(var P: TestPage "RC Card")
    var
        W: TestPage "RC Writer";
        V: Text;
    begin
        W.OpenEdit();
        State.Add('[open]');
        W.Put.Invoke();
        V := P."No.".Value() + ',' + P.Txt.Value();
        State.Add('v=' + V);
        W.Del.Invoke();
        State.Add('[del]');
    end;

    [Test]
    [HandlerFunctions('CardModalHandler')]
    procedure ModalCard_RowDeleted()
    var
        Row: Record "RC Row";
        A: Action;
    begin
        Init('yes', 'ok');
        Row.Get('X');
        State.Take();
        asserterror begin
            A := Page.RunModal(Page::"RC Card", Row);
            Error('ok:%1', Format(A));
        end;
        Check('e=ok:LookupCancel [Dialog] {F(=) GX CX [open] Q:LookupCancel Z [del]}', 'e=' + Res());
    end;

    [ModalPageHandler]
    procedure CardModalHandler(var P: TestPage "RC Card")
    var
        W: TestPage "RC Writer";
    begin
        W.OpenEdit();
        State.Add('[open]');
        W.Del.Invoke();
        State.Add('[del]');
    end;

    [Test]
    procedure List_JumpOnEquals()
    var
        P: TestPage "RC List";
        W: TestPage "RC Writer";
        T: Text;
        V: Text;
    begin
        Init('yes', 'ok');
        P.OpenEdit();
        P.First();
        W.OpenEdit();
        State.Take();
        asserterror begin
            W.Jump.Invoke();
            Error('ok');
        end;
        T := 'e=' + Res();
        asserterror begin
            V := P."No.".Value() + ',' + P.Txt.Value();
            Error('ok:%1', V);
        end;
        T += ' r=' + Res();
        asserterror begin
            V := Format(P.Next());
            Error('ok:%1 %2', V, P."No.".Value());
        end;
        T += ' n=' + Res();
        Check('e=ok {F(=) GY CY F(=) GY CY} r=ok:Y,yold [Dialog] {} n=ok:Yes  [Dialog] {C}', T);
    end;

    [Test]
    procedure List_JumpOnEquals_View()
    var
        P: TestPage "RC List";
        T: Text;
        V: Text;
    begin
        Init('yes', 'ok');
        P.OpenEdit();
        P.First();
        Change.Txt('X', 'jump');
        Commit();
        State.Take();
        asserterror begin
            P.View().Invoke();
            Error('ok');
        end;
        T := 'e=' + Res();
        asserterror begin
            V := P."No.".Value() + ',' + P.Txt.Value();
            Error('ok:%1', V);
        end;
        T += ' r=' + Res();
        Check('e=ok {F(=) GY CY F(=) GY CY} r=ok:Y,yold [Dialog] {}', T);
    end;
}
