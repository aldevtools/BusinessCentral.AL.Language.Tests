// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onqueryclosepage-page-trigger
// Scope: in-scope
// Fixtures used: Assert (60021); own objects in R12427ClosePages.al and R12427ClosePartsPages.al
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
//   With parts the platform walks the parts from the layout's end (FactBoxes first, a part hidden by an expression
//   included), then the page. The tests after List_JumpOnEquals_View cover this, their log is Q<tag>:CloseAction and
//   Z<tag> (see R12427ClosePartsPages.al for the tags and the objects).
// Measured on BC 28.5. CI runs 27.5 and 29.0 as well.
// Not measured: an OnQueryClosePage that answers false for a temporary source or a modal page; a temporary row removed
//   by something else than the page's own action; a ListPart closed this way on its own.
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
        PState: Codeunit "RCP State";
        More: Codeunit "RCP More State";
        InHandler: Text;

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

    // Pages with parts, hidden parts, subscribers and a page without OnFindRecord (objects in R12427ClosePartsPages.al).
    // Path: del/out = another page's action deletes row X or takes it out of the view, viewdel/viewout = the row is
    // changed first and then View().Invoke() on the page, ...only = no other row in the view.

    local procedure PartsInit(Path: Text; Faults: Text)
    var
        Row: Record "RCP Row";
        Line: Record "RCP Line";
    begin
        Row.DeleteAll();
        Line.DeleteAll();
        Row."No." := 'X';
        Row.Kind := 'A';
        Row.Insert();
        if not Path.Contains('noline') then begin
            Line."No." := 'X';
            Line."Line No." := 1;
            Line.Insert();
        end;
        if not Path.Contains('only') then begin
            Row."No." := 'Y';
            Row.Insert();
            Line."No." := 'Y';
            Line.Insert();
        end;
        Commit();
        PState.Setup(Faults);
        More.Setup(Faults);
    end;

    local procedure PartsBefore(Path: Text)
    var
        Row: Record "RCP Row";
    begin
        if Path.StartsWith('viewdel') then begin
            Row.Get('X');
            Row.Delete();
        end;
        if Path.StartsWith('viewout') then begin
            Row.Get('X');
            Row.Kind := 'B';
            Row.Modify();
        end;
        Commit();
        PState.Take();
        ClearLastError();
    end;

    local procedure PartsWrite(Path: Text; var W: TestPage "RCP Writer")
    begin
        if Path.StartsWith('del') then
            W.Del.Invoke();
        if Path.StartsWith('out') then
            W.Out.Invoke();
    end;

    // The error text, its code unless the text is exactly "ok", and the log since the step before.
    local procedure PartsRes(): Text
    var
        T: Text;
    begin
        T := GetLastErrorText();
        if T <> 'ok' then
            T := T + ' [' + GetLastErrorCode() + ']';
        exit(T + ' {' + PState.Take() + '}');
    end;

    // The same, but no code for any text that starts with "ok".
    local procedure MoreRes(): Text
    var
        T: Text;
    begin
        T := GetLastErrorText();
        if not T.StartsWith('ok') then
            T := T + ' [' + GetLastErrorCode() + ']';
        exit(T + ' {' + PState.Take() + '}');
    end;

    local procedure Host(Path: Text; Faults: Text) T: Text
    var
        P: TestPage "RCP Host";
        W: TestPage "RCP Writer";
        V: Text;
    begin
        PartsInit(Path, Faults);
        P.OpenEdit();
        P.First();
        W.OpenEdit();
        PartsBefore(Path);
        asserterror begin
            if Path.StartsWith('view') then
                P.View().Invoke()
            else
                PartsWrite(Path, W);
            Error('ok');
        end;
        T := 'e=' + PartsRes();
        asserterror begin
            V := P."No.".Value();
            Error('ok:%1', V);
        end;
        T += ' r=' + PartsRes();
        asserterror begin
            P.Own.Invoke();
            Error('ok');
        end;
        T += ' a=' + PartsRes();
        PState.ClearFaults();
        asserterror begin
            P.Close();
            Error('ok');
        end;
        T += ' c=' + PartsRes();
    end;

    // Without CloseStep the page stays open: the test asserts nothing about its later close.
    local procedure Doc(Path: Text; Faults: Text; CloseStep: Boolean) T: Text
    var
        P: TestPage "RCP Doc";
        W: TestPage "RCP Writer";
        V: Text;
    begin
        PartsInit(Path, Faults);
        P.OpenEdit();
        P.First();
        W.OpenEdit();
        PartsBefore(Path);
        asserterror begin
            if Path.StartsWith('view') then
                P.View().Invoke()
            else
                PartsWrite(Path, W);
            Error('ok');
        end;
        T := 'e=' + PartsRes();
        asserterror begin
            V := P."No.".Value();
            Error('ok:%1', V);
        end;
        T += ' r=' + PartsRes();
        PState.ClearFaults();
        if CloseStep then begin
            asserterror begin
                P.Close();
                Error('ok');
            end;
            T += ' c=' + PartsRes();
        end;
    end;

    local procedure HiddenLast(Path: Text) T: Text
    var
        P: TestPage "RCP Hidden Last";
        W: TestPage "RCP Writer";
        V: Text;
    begin
        PartsInit(Path, '');
        P.OpenEdit();
        P.First();
        W.OpenEdit();
        PartsBefore(Path);
        asserterror begin
            PartsWrite(Path, W);
            Error('ok');
        end;
        T := 'e=' + PartsRes();
        asserterror begin
            V := P."No.".Value();
            Error('ok:%1', V);
        end;
        T += ' r=' + PartsRes();
        asserterror begin
            P.Close();
            Error('ok');
        end;
        T += ' c=' + PartsRes();
    end;

    local procedure HiddenFirst(Path: Text) T: Text
    var
        P: TestPage "RCP Hidden First";
        W: TestPage "RCP Writer";
        V: Text;
    begin
        PartsInit(Path, '');
        P.OpenEdit();
        P.First();
        W.OpenEdit();
        PartsBefore(Path);
        asserterror begin
            PartsWrite(Path, W);
            Error('ok');
        end;
        T := 'e=' + PartsRes();
        asserterror begin
            V := P."No.".Value();
            Error('ok:%1', V);
        end;
        T += ' r=' + PartsRes();
        asserterror begin
            P.Close();
            Error('ok');
        end;
        T += ' c=' + PartsRes();
    end;

    local procedure SubCard(Path: Text; Faults: Text) T: Text
    var
        P: TestPage "RCP Sub Card";
        W: TestPage "RCP Writer";
        V: Text;
    begin
        PartsInit(Path, Faults);
        P.OpenEdit();
        P.First();
        W.OpenEdit();
        PartsBefore(Path);
        asserterror begin
            P.View().Invoke();
            Error('ok');
        end;
        T := 'e=' + PartsRes();
        asserterror begin
            V := P."No.".Value();
            Error('ok:%1', V);
        end;
        T += ' r=' + PartsRes();
        PState.ClearFaults();
        asserterror begin
            P.Close();
            Error('ok');
        end;
        T += ' c=' + PartsRes();
    end;

    local procedure NoFind(Path: Text; Faults: Text) T: Text
    var
        P: TestPage "RCP No Find";
        W: TestPage "RCP Writer";
        V: Text;
    begin
        PartsInit(Path, Faults);
        P.OpenEdit();
        P.First();
        W.OpenEdit();
        PartsBefore(Path);
        asserterror begin
            if Path.StartsWith('view') then
                P.View().Invoke()
            else
                PartsWrite(Path, W);
            Error('ok');
        end;
        T := 'e=' + PartsRes();
        asserterror begin
            V := P."No.".Value();
            Error('ok:%1', V);
        end;
        T += ' r=' + PartsRes();
        asserterror begin
            P.Own.Invoke();
            Error('ok');
        end;
        T += ' a=' + PartsRes();
        asserterror begin
            V := P."No.".Value();
            Error('ok:%1', V);
        end;
        T += ' r2=' + PartsRes();
        PState.ClearFaults();
        asserterror begin
            P.Close();
            Error('ok');
        end;
        T += ' c=' + PartsRes();
    end;

    // No Close step: a refused page stays open.
    local procedure NoFindOnly(Path: Text; Faults: Text; ReadFirst: Boolean) T: Text
    var
        P: TestPage "RCP No Find";
        W: TestPage "RCP Writer";
        V: Text;
    begin
        PartsInit(Path, Faults);
        P.OpenEdit();
        P.First();
        W.OpenEdit();
        PartsBefore(Path);
        asserterror begin
            if Path.StartsWith('view') then
                P.View().Invoke()
            else
                PartsWrite(Path, W);
            Error('ok:%1', GetLastErrorText());
        end;
        T := 'e=' + MoreRes();
        if ReadFirst then begin
            asserterror begin
                V := P."No.".Value();
                Error('ok:%1', V);
            end;
            T += ' r=' + MoreRes();
        end;
        asserterror begin
            P.Own.Invoke();
            Error('ok');
        end;
        T += ' a=' + MoreRes();
        asserterror begin
            V := P."No.".Value();
            Error('ok:%1', V);
        end;
        T += ' r2=' + MoreRes();
        PState.ClearFaults();
    end;

    // r and r2 read the page's "No." and the part's "No.".
    local procedure Both(Path: Text; Faults: Text) T: Text
    var
        P: TestPage "RCP Both Host";
        W: TestPage "RCP Writer";
        Line: Record "RCP Line";
        V: Text;
        I: Integer;
    begin
        PartsInit(Path, Faults);
        P.OpenEdit();
        P.First();
        W.OpenEdit();
        PartsBefore(Path);
        asserterror begin
            if Path.StartsWith('view') then
                P.View().Invoke()
            else
                PartsWrite(Path, W);
            Line.SetRange("No.", 'W');
            Error('ok:%1|n=%2', GetLastErrorText(), Line.Count());
        end;
        T := 'e=' + MoreRes();
        asserterror begin
            V := P."No.".Value();
            Error('ok:%1', V);
        end;
        T += ' r=' + MoreRes();
        asserterror begin
            V := P.P."No.".Value();
            Error('ok:%1', V);
        end;
        T += ',' + MoreRes();
        asserterror begin
            P.Own.Invoke();
            Error('ok');
        end;
        T += ' a=' + MoreRes();
        asserterror begin
            V := P."No.".Value();
            Error('ok:%1', V);
        end;
        T += ' r2=' + MoreRes();
        asserterror begin
            V := P.P."No.".Value();
            Error('ok:%1', V);
        end;
        T += ',' + MoreRes();
        PState.ClearFaults();
        More.Setup('');
        for I := 1 to 2 do begin
            asserterror begin
                P.Close();
                Error('ok');
            end;
            T += ' c=' + MoreRes();
        end;
    end;

    local procedure Quiet(Path: Text) T: Text
    var
        P: TestPage "RCP Quiet Host";
        W: TestPage "RCP Writer";
        V: Text;
    begin
        PartsInit(Path, '');
        P.OpenEdit();
        P.First();
        W.OpenEdit();
        PartsBefore(Path);
        asserterror begin
            P.View().Invoke();
            Error('ok:%1', GetLastErrorText());
        end;
        T := 'e=' + MoreRes();
        asserterror begin
            V := P."No.".Value();
            Error('ok:%1', V);
        end;
        T += ' r=' + MoreRes();
    end;

    local procedure QuietHidden(Path: Text) T: Text
    var
        P: TestPage "RCP Quiet Hidden";
        W: TestPage "RCP Writer";
        V: Text;
    begin
        PartsInit(Path, '');
        P.OpenEdit();
        P.First();
        W.OpenEdit();
        PartsBefore(Path);
        asserterror begin
            P.View().Invoke();
            Error('ok:%1', GetLastErrorText());
        end;
        T := 'e=' + MoreRes();
        asserterror begin
            V := P."No.".Value();
            Error('ok:%1', V);
        end;
        T += ' r=' + MoreRes();
    end;

    local procedure QuietNever(Path: Text) T: Text
    var
        P: TestPage "RCP Quiet Never";
        W: TestPage "RCP Writer";
        V: Text;
    begin
        PartsInit(Path, '');
        P.OpenEdit();
        P.First();
        W.OpenEdit();
        PartsBefore(Path);
        asserterror begin
            P.View().Invoke();
            Error('ok:%1', GetLastErrorText());
        end;
        T := 'e=' + MoreRes();
        asserterror begin
            V := P."No.".Value();
            Error('ok:%1', V);
        end;
        T += ' r=' + MoreRes();
    end;

    [PageHandler]
    procedure HostHandler(var P: TestPage "RCP Host")
    var
        W: TestPage "RCP Writer";
        V: Text;
    begin
        W.OpenEdit();
        PState.Take();
        asserterror begin
            W.Del.Invoke();
            Error('ok');
        end;
        InHandler := 'e=' + PartsRes();
        asserterror begin
            V := P."No.".Value();
            Error('ok:%1', V);
        end;
        InHandler += ' r=' + PartsRes();
        PState.ClearFaults();
    end;

    [MessageHandler]
    procedure PartsMessage(M: Text[1024])
    begin
        PState.Add('M(' + M + ')');
    end;

    [Test]
    procedure Doc_Del_Yes()
    begin
        Check('e=ok {Qc:None Qb:None Qa:None Qas:X Qh:OK Zc Zb Za Zas Zh} r=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {}', Doc('del', '', true));
    end;

    [Test]
    procedure HLast_Del_Yes()
    begin
        Check('e=ok {Qb:None Qa:None Qas:X Qh:OK Zb Za Zas Zh} r=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {}', HiddenLast('del'));
    end;

    [Test]
    procedure HFirst_Del_Yes()
    begin
        Check('e=ok {Qa:None Qas:X Qb:None Qh:OK Za Zas Zb Zh} r=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {}', HiddenFirst('del'));
    end;

    [Test]
    procedure Doc_ViewOut_Yes()
    begin
        Check('e=Server page is not open. [NSFormNotOpened] {Qc:None Qb:None Qa:None Qas:X Qh:OK Zc Zb Za Zas Zh} r=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {}', Doc('viewout', '', true));
    end;

    [Test]
    procedure Doc_Del_BQErr()
    begin
        Check('e=Unhandled UI: Message Qb raised [MissingUIHandler] {Qc:None Qb:None} r=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {}', Doc('del', 'Qb=err;', true));
    end;

    [Test]
    procedure Doc_Del_AZErr()
    begin
        Check('e=One or more errors occurred while closing the page.\\Za raised [TestWrapped] {Qc:None Qb:None Qa:None Qas:X Qh:OK Zc Zb Za Zh} r=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {}', Doc('del', 'Za=err;', true));
    end;

    [Test]
    procedure Both_Del_TwoZErr()
    begin
        Check('e=One or more errors occurred while closing the page.\\Zp raised [TestWrapped] {Qp:None Qps:X:true Qh:OK Qbs:X:true Zp Zh} r=The TestPage is not open. [TestPageNotOpened] {},The TestPage is not open. [TestPageNotOpened] {} a=The TestPage is not open. [TestPageNotOpened] {} r2=The TestPage is not open. [TestPageNotOpened] {},The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {}', Both('del', 'Zp=err;Zh=err;'));
    end;

    [Test]
    procedure Host_Del_PartZErr()
    begin
        Check('e=One or more errors occurred while closing the page.\\Za raised [TestWrapped] {Qa:None Qas:X Qh:OK Za Zh Zhs} r=The TestPage is not open. [TestPageNotOpened] {} a=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {}', Host('del', 'Za=err;'));
    end;

    [Test]
    procedure Host_ViewOut_PartZErr()
    begin
        Check('e=Server page is not open. [NSFormNotOpened] {Qa:None Qas:X Qh:OK Za Zh Zhs} r=The TestPage is not open. [TestPageNotOpened] {} a=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {}', Host('viewout', 'Za=err;'));
    end;

    [Test]
    procedure Sub_ViewOut_CloseErr()
    begin
        Check('e=ok {Qs:X Zs} r=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {}', SubCard('viewout', 'Zs=err;'));
    end;

    [Test]
    procedure Both_Del_PartNo()
    begin
        Check('e=ok:|n=0 {Qp:None Qps:X:true} r=ok: {},ok: {} a=ok {ownX} r2=ok:Y {},ok:Y {} c=ok {Qp:None Qps:Y:true Qh:OK Qbs:Y:true Zp Zh} c=The TestPage is not open. [TestPageNotOpened] {}', Both('del', 'Qp=no;'));
    end;

    [Test]
    procedure Both_Del_PartNo_SubForce()
    begin
        Check('e=ok:|n=0 {Qp:None Qps:X:true} r=ok: {},ok: {} a=ok {ownX} r2=ok:Y {},ok:Y {} c=ok {Qp:None Qps:Y:true Qh:OK Qbs:Y:true Zp Zh} c=The TestPage is not open. [TestPageNotOpened] {}', Both('del', 'Qp=no;Qps=force;'));
    end;

    [Test]
    procedure Both_Del_PageNo_SubForce()
    begin
        Check('e=ok:|n=0 {Qp:None Qps:X:true Qh:OK Qbs:X:true} r=ok: {},ok: {} a=ok {ownX} r2=ok:Y {},ok:Y {} c=ok {Qp:None Qps:Y:true Qh:OK Qbs:Y:true Zp Zh} c=The TestPage is not open. [TestPageNotOpened] {}', Both('del', 'Qh=no;Qbs=force;'));
    end;

    [Test]
    [HandlerFunctions('PartsMessage')]
    procedure Host_Del_PartQErr_Msg()
    begin
        Check('e=ok {Qa:None M(Qa raised)} r=ok: [Dialog] {} a=ok {GX own GY GY CY} c=ok {Qa:None Qas:Y Qh:OK Za Zas Zh Zhs}', Host('del', 'Qa=err;'));
    end;

    [Test]
    [HandlerFunctions('PartsMessage')]
    procedure Host_ViewDel_PartQErr_Msg()
    begin
        Check('e=ok {Qa:None M(Qa raised)} r=ok: [Dialog] {} a=ok {GX own GY GY CY} c=ok {Qa:None Qas:Y Qh:OK Za Zas Zh Zhs}', Host('viewdel', 'Qa=err;'));
    end;

    [Test]
    procedure Host_Del_PartQEmpty()
    begin
        Check('e=ok {Qa:None} r=ok: [Dialog] {} a=ok {GX own GY GY CY} c=ok {Qa:None Qas:Y Qh:OK Za Zas Zh Zhs}', Host('del', 'Qa=empty;'));
    end;

    [Test]
    procedure Host_Del_PartZEmpty()
    begin
        Check('e=One or more errors occurred while closing the page.\\Exception of type ''Microsoft.Dynamics.Nav.Types.Exceptions.NavNCLDialogException'' was thrown. [TestWrapped] {Qa:None Qas:X Qh:OK Za Zh Zhs} r=The TestPage is not open. [TestPageNotOpened] {} a=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {}', Host('del', 'Za=empty;'));
    end;

    [Test]
    procedure Both_Del_PartConfirm_NoHandler()
    begin
        Check('e=Unhandled UI: Confirm close? [TestWrapped] {Qp:None} r=The TestPage is not open. [TestPageNotOpened] {},The TestPage is not open. [TestPageNotOpened] {} a=The TestPage is not open. [TestPageNotOpened] {} r2=The TestPage is not open. [TestPageNotOpened] {},The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {}', Both('del', 'Qp=confirm;'));
    end;

    [Test]
    procedure Both_ViewOut_PageQWrite()
    begin
        Check('e=ok:Unhandled UI: Message Qh wrote|n=1 {Qp:None Qps:X:true} r=The TestPage is not open. [TestPageNotOpened] {},The TestPage is not open. [TestPageNotOpened] {} a=The TestPage is not open. [TestPageNotOpened] {} r2=The TestPage is not open. [TestPageNotOpened] {},The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {} c=The TestPage is not open. [TestPageNotOpened] {}', Both('viewout', 'Qh=wrerr;'));
    end;

    [Test]
    procedure Quiet_ViewOut()
    begin
        Check('e=Server page is not open. [NSFormNotOpened] {} r=The TestPage is not open. [TestPageNotOpened] {}', Quiet('viewout'));
    end;

    [Test]
    procedure Quiet_ViewOut_NoLine()
    begin
        Check('e=ok: {} r=The TestPage is not open. [TestPageNotOpened] {}', Quiet('viewout noline'));
    end;

    [Test]
    procedure QuietNever_ViewOut()
    begin
        Check('e=ok: {} r=The TestPage is not open. [TestPageNotOpened] {}', QuietNever('viewout'));
    end;

    [Test]
    procedure QuietHidden_ViewOut()
    begin
        Check('e=Server page is not open. [NSFormNotOpened] {} r=The TestPage is not open. [TestPageNotOpened] {}', QuietHidden('viewout'));
    end;

    [Test]
    procedure Both_OutOnly_PageNo()
    begin
        Check('e=ok:|n=0 {Qp:None Qps:X:true Qh:OK Qbs::true} r=ok: {},ok: {} a=ok {own} r2=ok: {},ok: {} c=ok {Qp:None Qps::true Qh:OK Qbs::true Zp Zh} c=The TestPage is not open. [TestPageNotOpened] {}', Both('outonly', 'Qh=no;'));
    end;

    [Test]
    procedure Both_ViewDelOnly_PageNo()
    begin
        Check('e=ok:|n=0 {Qp:None Qps:X:true Qh:OK Qbs::true} r=ok: {},ok: {} a=ok {own} r2=ok: {},ok: {} c=ok {Qp:None Qps::true Qh:OK Qbs::true Zp Zh} c=The TestPage is not open. [TestPageNotOpened] {}', Both('viewdelonly', 'Qh=no;'));
    end;

    [Test]
    procedure Both_DelOnly_PartNo()
    begin
        Check('e=ok:|n=0 {Qp:None Qps:X:true} r=ok: {},ok: {} a=ok {ownX} r2=ok: {},ok: {} c=ok {Qp:None Qps::true Qh:OK Qbs::true Zp Zh} c=The TestPage is not open. [TestPageNotOpened] {}', Both('delonly', 'Qp=no;'));
    end;

    [Test]
    procedure NoFind_ViewDel_No()
    begin
        Check('e=ok {Qh:OK} r=ok: [Dialog] {} a=ok {GX ownX GY GY CY} r2=ok:Y [Dialog] {} c=ok {Qh:OK Zh}', NoFind('viewdel', 'Qh=no;'));
    end;

    [Test]
    procedure NoFind_OutOnly_No()
    begin
        Check('e=ok {Qh:OK} r=ok: [Dialog] {} a=ok {own C} r2=ok: [Dialog] {} c=ok {Qh:OK Zh}', NoFind('outonly', 'Qh=no;'));
    end;

    [Test]
    [HandlerFunctions('HostHandler')]
    procedure Handler_Del_PartNo()
    var
        T: Text;
    begin
        PartsInit('del', 'Qa=no;');
        asserterror begin
            Page.Run(Page::"RCP Host");
            Error('ok');
        end;
        T := InHandler + ' end=' + PartsRes();
        Check('e=ok {Qa:None Qas:X} r=ok: [Dialog] {} end=ok {Qa:None Qas: Qh:OK Za Zas Zh Zhs}', T);
    end;

    // The tests below end with their page still open.

    [Test]
    procedure Doc_Del_BNo()
    begin
        Check('e=ok {Qc:None Qb:None} r=ok: [Dialog] {}', Doc('del', 'Qb=no;', false));
    end;

    [Test]
    procedure NoFind_ViewDelOnly_No()
    begin
        Check('e=ok: {Qh:OK} a=ok {own} r2=ok: {}', NoFindOnly('viewdelonly', 'Qh=no;', false));
    end;

    [Test]
    procedure NoFind_ViewOutOnly_No()
    begin
        Check('e=ok: {Qh:OK} a=ok {own} r2=ok: {}', NoFindOnly('viewoutonly', 'Qh=no;', false));
    end;

    // A read of "No." before the action changes nothing: after View() OnAfterGetCurrRecord does not run either way, after
    // another page's action it does.
    [Test]
    procedure NoFind_ViewDelOnly_No_ReadFirst()
    begin
        Check('e=ok: {Qh:OK} r=ok: {} a=ok {own} r2=ok: {}', NoFindOnly('viewdelonly', 'Qh=no;', true));
    end;

    [Test]
    procedure NoFind_OutOnly_No_ReadFirst()
    begin
        Check('e=ok: {Qh:OK} r=ok: {} a=ok {own C} r2=ok: {}', NoFindOnly('outonly', 'Qh=no;', true));
    end;
}
