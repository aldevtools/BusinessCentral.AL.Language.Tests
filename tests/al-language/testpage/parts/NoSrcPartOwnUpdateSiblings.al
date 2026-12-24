// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), ALT Universal (60000); pages and extensions 69190..69200
//   (NoSrcPartOwnUpdateSiblingsPages.al), and codeunits 62468, 62489 and page 62457, 62450, 62488 (NoSrcPartOwnUpdatePages.al)
//
// al-runner issue 10372: a part without a source table asks CurrPage.Update(false) through a procedure the host calls, on a
// host that has row triggers of its own and other parts with row triggers (the shape of Posted Sales Shipment with a
// sourceless FactBox from a page extension). NoSrcPartOwnUpdate.al measures no such host.
// Cells Sib_<host>_<site>_<call>_<route>. Hosts (Document unless named): HostAGR = logged OnOpenPage and OnAfterGetRecord;
// Sub = a linked subform with a logged OnAfterGetRecord; Box = a linked list factbox with a logged OnAfterGetCurrRecord;
// All = all three; Card = the same on a Card. Sites: AGCR = the page extension's OnAfterGetCurrRecord calls the part;
// Action = the extension's action calls it. Calls: UpdFalse, UpdTrue, Variant (record in a Variant, Update(false)), Quiet
// (no Update: the control). Routes: GoTo = OpenEdit, GoToRecord(row 2), action; View = OpenView, Next, action;
// Trap = Trap + Page.Run with row 1, GoToRecord(row 2), action.
// Each cell logs the triggers of every step and reads the part, the other parts and the host row.
codeunit 69201 "TP NSU Sib Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "TP NSU Log";

    local procedure Initialize()
    var
        Row: Record "ALT Universal";
    begin
        Row.DeleteAll();
        Log.Reset();
    end;

    local procedure SeedRows()
    var
        Row: Record "ALT Universal";
        No: Integer;
    begin
        for No := 1 to 2 do begin
            Row.Init();
            Row."Entry No." := No;
            Row."Text Field" := 'Hello from R' + Format(No);
            Row.Insert();
        end;
    end;

    [TryFunction]
    local procedure TryOpenEditHostAGR(var Host: TestPage "TP NSU Sib Agr Doc")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToHostAGR(var Host: TestPage "TP NSU Sib Agr Doc"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeHostAGR(var Host: TestPage "TP NSU Sib Agr Doc")
    begin
        Host.SibShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryReadPartHostAGR(var Host: TestPage "TP NSU Sib Agr Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryRowHostAGR(var Host: TestPage "TP NSU Sib Agr Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryCloseHostAGR(var Host: TestPage "TP NSU Sib Agr Doc")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenEditSub(var Host: TestPage "TP NSU Sib Sub Doc")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToSub(var Host: TestPage "TP NSU Sib Sub Doc"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeSub(var Host: TestPage "TP NSU Sib Sub Doc")
    begin
        Host.SibShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryReadPartSub(var Host: TestPage "TP NSU Sib Sub Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryReadLinesSub(var Host: TestPage "TP NSU Sib Sub Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines.LinkedMessage.Value();
    end;

    [TryFunction]
    local procedure TryRowSub(var Host: TestPage "TP NSU Sib Sub Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryCloseSub(var Host: TestPage "TP NSU Sib Sub Doc")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenEditBox(var Host: TestPage "TP NSU Sib Box Doc")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToBox(var Host: TestPage "TP NSU Sib Box Doc"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeBox(var Host: TestPage "TP NSU Sib Box Doc")
    begin
        Host.SibShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryReadPartBox(var Host: TestPage "TP NSU Sib Box Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryReadBoxBox(var Host: TestPage "TP NSU Sib Box Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box.BoxMessage.Value();
    end;

    [TryFunction]
    local procedure TryRowBox(var Host: TestPage "TP NSU Sib Box Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryCloseBox(var Host: TestPage "TP NSU Sib Box Doc")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenEditAll(var Host: TestPage "TP NSU Sib All Doc")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryOpenViewAll(var Host: TestPage "TP NSU Sib All Doc")
    begin
        Host.OpenView();
    end;

    [TryFunction]
    local procedure TryNextAll(var Host: TestPage "TP NSU Sib All Doc"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.Next();
    end;

    [TryFunction]
    local procedure TryRunAll(Row: Record "ALT Universal")
    begin
        Page.Run(Page::"TP NSU Sib All Doc", Row);
    end;

    [TryFunction]
    local procedure TryGoToAll(var Host: TestPage "TP NSU Sib All Doc"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeAll(var Host: TestPage "TP NSU Sib All Doc")
    begin
        Host.SibShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryReadPartAll(var Host: TestPage "TP NSU Sib All Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryReadLinesAll(var Host: TestPage "TP NSU Sib All Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines.LinkedMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadBoxAll(var Host: TestPage "TP NSU Sib All Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box.BoxMessage.Value();
    end;

    [TryFunction]
    local procedure TryRowAll(var Host: TestPage "TP NSU Sib All Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryCloseAll(var Host: TestPage "TP NSU Sib All Doc")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenEditCard(var Host: TestPage "TP NSU Sib All Card")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToCard(var Host: TestPage "TP NSU Sib All Card"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeCard(var Host: TestPage "TP NSU Sib All Card")
    begin
        Host.SibShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryReadPartCard(var Host: TestPage "TP NSU Sib All Card"; var Value: Text)
    begin
        Value := '';
        Value := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryReadLinesCard(var Host: TestPage "TP NSU Sib All Card"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines.LinkedMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadBoxCard(var Host: TestPage "TP NSU Sib All Card"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box.BoxMessage.Value();
    end;

    [TryFunction]
    local procedure TryRowCard(var Host: TestPage "TP NSU Sib All Card"; var Value: Text)
    begin
        Value := '';
        Value := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryCloseCard(var Host: TestPage "TP NSU Sib All Card")
    begin
        Host.Close();
    end;

    [Test]
    procedure Sib_HostAGR_AGCR_UpdFalse_GoTo()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Agr Doc";
        PartText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 1, true);
        Observer.Observe('open ok', Format(TryOpenEditHostAGR(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('part ok', Format(TryReadPartHostAGR(Host, PartText)));
        Observer.ObserveError('part');
        Observer.Observe('part', PartText);
        Observer.Observe('log read', Log.Take());
        Row.Get(2);
        Observer.Observe('next ok', Format(TryGoToHostAGR(Host, Row, Found)));
        Observer.ObserveError('next');
        Observer.Observe('found', Format(Found));
        Observer.Observe('log next', Log.Take());
        Observer.Observe('part next ok', Format(TryReadPartHostAGR(Host, PartText)));
        Observer.ObserveError('part next');
        Observer.Observe('part next', PartText);
        Observer.Observe('log read next', Log.Take());
        Observer.Observe('invoke ok', Format(TryInvokeHostAGR(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('part invoke ok', Format(TryReadPartHostAGR(Host, PartText)));
        Observer.ObserveError('part invoke');
        Observer.Observe('part invoke', PartText);
        Observer.Observe('log read invoke', Log.Take());
        Observer.Observe('row ok', Format(TryRowHostAGR(Host, PartText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', PartText);
        Observer.Observe('close ok', Format(TryCloseHostAGR(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure Sib_HostAGR_AGCR_Quiet_GoTo()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Agr Doc";
        PartText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Observer.Observe('open ok', Format(TryOpenEditHostAGR(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('part ok', Format(TryReadPartHostAGR(Host, PartText)));
        Observer.ObserveError('part');
        Observer.Observe('part', PartText);
        Observer.Observe('log read', Log.Take());
        Row.Get(2);
        Observer.Observe('next ok', Format(TryGoToHostAGR(Host, Row, Found)));
        Observer.ObserveError('next');
        Observer.Observe('found', Format(Found));
        Observer.Observe('log next', Log.Take());
        Observer.Observe('part next ok', Format(TryReadPartHostAGR(Host, PartText)));
        Observer.ObserveError('part next');
        Observer.Observe('part next', PartText);
        Observer.Observe('log read next', Log.Take());
        Observer.Observe('invoke ok', Format(TryInvokeHostAGR(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('part invoke ok', Format(TryReadPartHostAGR(Host, PartText)));
        Observer.ObserveError('part invoke');
        Observer.Observe('part invoke', PartText);
        Observer.Observe('log read invoke', Log.Take());
        Observer.Observe('row ok', Format(TryRowHostAGR(Host, PartText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', PartText);
        Observer.Observe('close ok', Format(TryCloseHostAGR(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure Sib_Sub_AGCR_UpdFalse_GoTo()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Sub Doc";
        PartText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 1, true);
        Observer.Observe('open ok', Format(TryOpenEditSub(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('part ok', Format(TryReadPartSub(Host, PartText)));
        Observer.ObserveError('part');
        Observer.Observe('part', PartText);
        Observer.Observe('log read', Log.Take());
        Observer.Observe('lines ok', Format(TryReadLinesSub(Host, PartText)));
        Observer.ObserveError('lines');
        Observer.Observe('lines', PartText);
        Observer.Observe('log sib', Log.Take());
        Row.Get(2);
        Observer.Observe('next ok', Format(TryGoToSub(Host, Row, Found)));
        Observer.ObserveError('next');
        Observer.Observe('found', Format(Found));
        Observer.Observe('log next', Log.Take());
        Observer.Observe('part next ok', Format(TryReadPartSub(Host, PartText)));
        Observer.ObserveError('part next');
        Observer.Observe('part next', PartText);
        Observer.Observe('log read next', Log.Take());
        Observer.Observe('lines next ok', Format(TryReadLinesSub(Host, PartText)));
        Observer.ObserveError('lines next');
        Observer.Observe('lines next', PartText);
        Observer.Observe('log sib next', Log.Take());
        Observer.Observe('invoke ok', Format(TryInvokeSub(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('part invoke ok', Format(TryReadPartSub(Host, PartText)));
        Observer.ObserveError('part invoke');
        Observer.Observe('part invoke', PartText);
        Observer.Observe('log read invoke', Log.Take());
        Observer.Observe('lines invoke ok', Format(TryReadLinesSub(Host, PartText)));
        Observer.ObserveError('lines invoke');
        Observer.Observe('lines invoke', PartText);
        Observer.Observe('log sib invoke', Log.Take());
        Observer.Observe('row ok', Format(TryRowSub(Host, PartText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', PartText);
        Observer.Observe('close ok', Format(TryCloseSub(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure Sib_Sub_AGCR_Quiet_GoTo()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Sub Doc";
        PartText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Observer.Observe('open ok', Format(TryOpenEditSub(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('part ok', Format(TryReadPartSub(Host, PartText)));
        Observer.ObserveError('part');
        Observer.Observe('part', PartText);
        Observer.Observe('log read', Log.Take());
        Observer.Observe('lines ok', Format(TryReadLinesSub(Host, PartText)));
        Observer.ObserveError('lines');
        Observer.Observe('lines', PartText);
        Observer.Observe('log sib', Log.Take());
        Row.Get(2);
        Observer.Observe('next ok', Format(TryGoToSub(Host, Row, Found)));
        Observer.ObserveError('next');
        Observer.Observe('found', Format(Found));
        Observer.Observe('log next', Log.Take());
        Observer.Observe('part next ok', Format(TryReadPartSub(Host, PartText)));
        Observer.ObserveError('part next');
        Observer.Observe('part next', PartText);
        Observer.Observe('log read next', Log.Take());
        Observer.Observe('lines next ok', Format(TryReadLinesSub(Host, PartText)));
        Observer.ObserveError('lines next');
        Observer.Observe('lines next', PartText);
        Observer.Observe('log sib next', Log.Take());
        Observer.Observe('invoke ok', Format(TryInvokeSub(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('part invoke ok', Format(TryReadPartSub(Host, PartText)));
        Observer.ObserveError('part invoke');
        Observer.Observe('part invoke', PartText);
        Observer.Observe('log read invoke', Log.Take());
        Observer.Observe('lines invoke ok', Format(TryReadLinesSub(Host, PartText)));
        Observer.ObserveError('lines invoke');
        Observer.Observe('lines invoke', PartText);
        Observer.Observe('log sib invoke', Log.Take());
        Observer.Observe('row ok', Format(TryRowSub(Host, PartText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', PartText);
        Observer.Observe('close ok', Format(TryCloseSub(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure Sib_Box_AGCR_UpdFalse_GoTo()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Box Doc";
        PartText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 1, true);
        Observer.Observe('open ok', Format(TryOpenEditBox(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('part ok', Format(TryReadPartBox(Host, PartText)));
        Observer.ObserveError('part');
        Observer.Observe('part', PartText);
        Observer.Observe('log read', Log.Take());
        Observer.Observe('box ok', Format(TryReadBoxBox(Host, PartText)));
        Observer.ObserveError('box');
        Observer.Observe('box', PartText);
        Observer.Observe('log sib', Log.Take());
        Row.Get(2);
        Observer.Observe('next ok', Format(TryGoToBox(Host, Row, Found)));
        Observer.ObserveError('next');
        Observer.Observe('found', Format(Found));
        Observer.Observe('log next', Log.Take());
        Observer.Observe('part next ok', Format(TryReadPartBox(Host, PartText)));
        Observer.ObserveError('part next');
        Observer.Observe('part next', PartText);
        Observer.Observe('log read next', Log.Take());
        Observer.Observe('box next ok', Format(TryReadBoxBox(Host, PartText)));
        Observer.ObserveError('box next');
        Observer.Observe('box next', PartText);
        Observer.Observe('log sib next', Log.Take());
        Observer.Observe('invoke ok', Format(TryInvokeBox(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('part invoke ok', Format(TryReadPartBox(Host, PartText)));
        Observer.ObserveError('part invoke');
        Observer.Observe('part invoke', PartText);
        Observer.Observe('log read invoke', Log.Take());
        Observer.Observe('box invoke ok', Format(TryReadBoxBox(Host, PartText)));
        Observer.ObserveError('box invoke');
        Observer.Observe('box invoke', PartText);
        Observer.Observe('log sib invoke', Log.Take());
        Observer.Observe('row ok', Format(TryRowBox(Host, PartText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', PartText);
        Observer.Observe('close ok', Format(TryCloseBox(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure Sib_Box_AGCR_Quiet_GoTo()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Box Doc";
        PartText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Observer.Observe('open ok', Format(TryOpenEditBox(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('part ok', Format(TryReadPartBox(Host, PartText)));
        Observer.ObserveError('part');
        Observer.Observe('part', PartText);
        Observer.Observe('log read', Log.Take());
        Observer.Observe('box ok', Format(TryReadBoxBox(Host, PartText)));
        Observer.ObserveError('box');
        Observer.Observe('box', PartText);
        Observer.Observe('log sib', Log.Take());
        Row.Get(2);
        Observer.Observe('next ok', Format(TryGoToBox(Host, Row, Found)));
        Observer.ObserveError('next');
        Observer.Observe('found', Format(Found));
        Observer.Observe('log next', Log.Take());
        Observer.Observe('part next ok', Format(TryReadPartBox(Host, PartText)));
        Observer.ObserveError('part next');
        Observer.Observe('part next', PartText);
        Observer.Observe('log read next', Log.Take());
        Observer.Observe('box next ok', Format(TryReadBoxBox(Host, PartText)));
        Observer.ObserveError('box next');
        Observer.Observe('box next', PartText);
        Observer.Observe('log sib next', Log.Take());
        Observer.Observe('invoke ok', Format(TryInvokeBox(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('part invoke ok', Format(TryReadPartBox(Host, PartText)));
        Observer.ObserveError('part invoke');
        Observer.Observe('part invoke', PartText);
        Observer.Observe('log read invoke', Log.Take());
        Observer.Observe('box invoke ok', Format(TryReadBoxBox(Host, PartText)));
        Observer.ObserveError('box invoke');
        Observer.Observe('box invoke', PartText);
        Observer.Observe('log sib invoke', Log.Take());
        Observer.Observe('row ok', Format(TryRowBox(Host, PartText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', PartText);
        Observer.Observe('close ok', Format(TryCloseBox(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure Sib_All_AGCR_UpdFalse_GoTo()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 1, true);
        Observer.Observe('open ok', Format(TryOpenEditAll(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('part ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part');
        Observer.Observe('part', PartText);
        Observer.Observe('log read', Log.Take());
        Observer.Observe('lines ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines');
        Observer.Observe('lines', PartText);
        Observer.Observe('box ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box');
        Observer.Observe('box', PartText);
        Observer.Observe('log sib', Log.Take());
        Row.Get(2);
        Observer.Observe('next ok', Format(TryGoToAll(Host, Row, Found)));
        Observer.ObserveError('next');
        Observer.Observe('found', Format(Found));
        Observer.Observe('log next', Log.Take());
        Observer.Observe('part next ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part next');
        Observer.Observe('part next', PartText);
        Observer.Observe('log read next', Log.Take());
        Observer.Observe('lines next ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines next');
        Observer.Observe('lines next', PartText);
        Observer.Observe('box next ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box next');
        Observer.Observe('box next', PartText);
        Observer.Observe('log sib next', Log.Take());
        Observer.Observe('invoke ok', Format(TryInvokeAll(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('part invoke ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part invoke');
        Observer.Observe('part invoke', PartText);
        Observer.Observe('log read invoke', Log.Take());
        Observer.Observe('lines invoke ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines invoke');
        Observer.Observe('lines invoke', PartText);
        Observer.Observe('box invoke ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box invoke');
        Observer.Observe('box invoke', PartText);
        Observer.Observe('log sib invoke', Log.Take());
        Observer.Observe('row ok', Format(TryRowAll(Host, PartText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', PartText);
        Observer.Observe('close ok', Format(TryCloseAll(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure Sib_All_AGCR_Quiet_GoTo()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Observer.Observe('open ok', Format(TryOpenEditAll(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('part ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part');
        Observer.Observe('part', PartText);
        Observer.Observe('log read', Log.Take());
        Observer.Observe('lines ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines');
        Observer.Observe('lines', PartText);
        Observer.Observe('box ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box');
        Observer.Observe('box', PartText);
        Observer.Observe('log sib', Log.Take());
        Row.Get(2);
        Observer.Observe('next ok', Format(TryGoToAll(Host, Row, Found)));
        Observer.ObserveError('next');
        Observer.Observe('found', Format(Found));
        Observer.Observe('log next', Log.Take());
        Observer.Observe('part next ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part next');
        Observer.Observe('part next', PartText);
        Observer.Observe('log read next', Log.Take());
        Observer.Observe('lines next ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines next');
        Observer.Observe('lines next', PartText);
        Observer.Observe('box next ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box next');
        Observer.Observe('box next', PartText);
        Observer.Observe('log sib next', Log.Take());
        Observer.Observe('invoke ok', Format(TryInvokeAll(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('part invoke ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part invoke');
        Observer.Observe('part invoke', PartText);
        Observer.Observe('log read invoke', Log.Take());
        Observer.Observe('lines invoke ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines invoke');
        Observer.Observe('lines invoke', PartText);
        Observer.Observe('box invoke ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box invoke');
        Observer.Observe('box invoke', PartText);
        Observer.Observe('log sib invoke', Log.Take());
        Observer.Observe('row ok', Format(TryRowAll(Host, PartText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', PartText);
        Observer.Observe('close ok', Format(TryCloseAll(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure Sib_Card_AGCR_UpdFalse_GoTo()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Card";
        PartText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 1, true);
        Observer.Observe('open ok', Format(TryOpenEditCard(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('part ok', Format(TryReadPartCard(Host, PartText)));
        Observer.ObserveError('part');
        Observer.Observe('part', PartText);
        Observer.Observe('log read', Log.Take());
        Observer.Observe('lines ok', Format(TryReadLinesCard(Host, PartText)));
        Observer.ObserveError('lines');
        Observer.Observe('lines', PartText);
        Observer.Observe('box ok', Format(TryReadBoxCard(Host, PartText)));
        Observer.ObserveError('box');
        Observer.Observe('box', PartText);
        Observer.Observe('log sib', Log.Take());
        Row.Get(2);
        Observer.Observe('next ok', Format(TryGoToCard(Host, Row, Found)));
        Observer.ObserveError('next');
        Observer.Observe('found', Format(Found));
        Observer.Observe('log next', Log.Take());
        Observer.Observe('part next ok', Format(TryReadPartCard(Host, PartText)));
        Observer.ObserveError('part next');
        Observer.Observe('part next', PartText);
        Observer.Observe('log read next', Log.Take());
        Observer.Observe('lines next ok', Format(TryReadLinesCard(Host, PartText)));
        Observer.ObserveError('lines next');
        Observer.Observe('lines next', PartText);
        Observer.Observe('box next ok', Format(TryReadBoxCard(Host, PartText)));
        Observer.ObserveError('box next');
        Observer.Observe('box next', PartText);
        Observer.Observe('log sib next', Log.Take());
        Observer.Observe('invoke ok', Format(TryInvokeCard(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('part invoke ok', Format(TryReadPartCard(Host, PartText)));
        Observer.ObserveError('part invoke');
        Observer.Observe('part invoke', PartText);
        Observer.Observe('log read invoke', Log.Take());
        Observer.Observe('lines invoke ok', Format(TryReadLinesCard(Host, PartText)));
        Observer.ObserveError('lines invoke');
        Observer.Observe('lines invoke', PartText);
        Observer.Observe('box invoke ok', Format(TryReadBoxCard(Host, PartText)));
        Observer.ObserveError('box invoke');
        Observer.Observe('box invoke', PartText);
        Observer.Observe('log sib invoke', Log.Take());
        Observer.Observe('row ok', Format(TryRowCard(Host, PartText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', PartText);
        Observer.Observe('close ok', Format(TryCloseCard(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure Sib_Card_AGCR_Quiet_GoTo()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Card";
        PartText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Observer.Observe('open ok', Format(TryOpenEditCard(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('part ok', Format(TryReadPartCard(Host, PartText)));
        Observer.ObserveError('part');
        Observer.Observe('part', PartText);
        Observer.Observe('log read', Log.Take());
        Observer.Observe('lines ok', Format(TryReadLinesCard(Host, PartText)));
        Observer.ObserveError('lines');
        Observer.Observe('lines', PartText);
        Observer.Observe('box ok', Format(TryReadBoxCard(Host, PartText)));
        Observer.ObserveError('box');
        Observer.Observe('box', PartText);
        Observer.Observe('log sib', Log.Take());
        Row.Get(2);
        Observer.Observe('next ok', Format(TryGoToCard(Host, Row, Found)));
        Observer.ObserveError('next');
        Observer.Observe('found', Format(Found));
        Observer.Observe('log next', Log.Take());
        Observer.Observe('part next ok', Format(TryReadPartCard(Host, PartText)));
        Observer.ObserveError('part next');
        Observer.Observe('part next', PartText);
        Observer.Observe('log read next', Log.Take());
        Observer.Observe('lines next ok', Format(TryReadLinesCard(Host, PartText)));
        Observer.ObserveError('lines next');
        Observer.Observe('lines next', PartText);
        Observer.Observe('box next ok', Format(TryReadBoxCard(Host, PartText)));
        Observer.ObserveError('box next');
        Observer.Observe('box next', PartText);
        Observer.Observe('log sib next', Log.Take());
        Observer.Observe('invoke ok', Format(TryInvokeCard(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('part invoke ok', Format(TryReadPartCard(Host, PartText)));
        Observer.ObserveError('part invoke');
        Observer.Observe('part invoke', PartText);
        Observer.Observe('log read invoke', Log.Take());
        Observer.Observe('lines invoke ok', Format(TryReadLinesCard(Host, PartText)));
        Observer.ObserveError('lines invoke');
        Observer.Observe('lines invoke', PartText);
        Observer.Observe('box invoke ok', Format(TryReadBoxCard(Host, PartText)));
        Observer.ObserveError('box invoke');
        Observer.Observe('box invoke', PartText);
        Observer.Observe('log sib invoke', Log.Take());
        Observer.Observe('row ok', Format(TryRowCard(Host, PartText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', PartText);
        Observer.Observe('close ok', Format(TryCloseCard(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure Sib_All_AGCR_Variant_GoTo()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 4, true);
        Observer.Observe('open ok', Format(TryOpenEditAll(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('part ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part');
        Observer.Observe('part', PartText);
        Observer.Observe('log read', Log.Take());
        Observer.Observe('lines ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines');
        Observer.Observe('lines', PartText);
        Observer.Observe('box ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box');
        Observer.Observe('box', PartText);
        Observer.Observe('log sib', Log.Take());
        Row.Get(2);
        Observer.Observe('next ok', Format(TryGoToAll(Host, Row, Found)));
        Observer.ObserveError('next');
        Observer.Observe('found', Format(Found));
        Observer.Observe('log next', Log.Take());
        Observer.Observe('part next ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part next');
        Observer.Observe('part next', PartText);
        Observer.Observe('log read next', Log.Take());
        Observer.Observe('lines next ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines next');
        Observer.Observe('lines next', PartText);
        Observer.Observe('box next ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box next');
        Observer.Observe('box next', PartText);
        Observer.Observe('log sib next', Log.Take());
        Observer.Observe('invoke ok', Format(TryInvokeAll(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('part invoke ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part invoke');
        Observer.Observe('part invoke', PartText);
        Observer.Observe('log read invoke', Log.Take());
        Observer.Observe('lines invoke ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines invoke');
        Observer.Observe('lines invoke', PartText);
        Observer.Observe('box invoke ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box invoke');
        Observer.Observe('box invoke', PartText);
        Observer.Observe('log sib invoke', Log.Take());
        Observer.Observe('row ok', Format(TryRowAll(Host, PartText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', PartText);
        Observer.Observe('close ok', Format(TryCloseAll(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure Sib_All_AGCR_UpdTrue_GoTo()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 2, true);
        Observer.Observe('open ok', Format(TryOpenEditAll(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('part ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part');
        Observer.Observe('part', PartText);
        Observer.Observe('log read', Log.Take());
        Observer.Observe('lines ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines');
        Observer.Observe('lines', PartText);
        Observer.Observe('box ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box');
        Observer.Observe('box', PartText);
        Observer.Observe('log sib', Log.Take());
        Row.Get(2);
        Observer.Observe('next ok', Format(TryGoToAll(Host, Row, Found)));
        Observer.ObserveError('next');
        Observer.Observe('found', Format(Found));
        Observer.Observe('log next', Log.Take());
        Observer.Observe('part next ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part next');
        Observer.Observe('part next', PartText);
        Observer.Observe('log read next', Log.Take());
        Observer.Observe('lines next ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines next');
        Observer.Observe('lines next', PartText);
        Observer.Observe('box next ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box next');
        Observer.Observe('box next', PartText);
        Observer.Observe('log sib next', Log.Take());
        Observer.Observe('invoke ok', Format(TryInvokeAll(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('part invoke ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part invoke');
        Observer.Observe('part invoke', PartText);
        Observer.Observe('log read invoke', Log.Take());
        Observer.Observe('lines invoke ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines invoke');
        Observer.Observe('lines invoke', PartText);
        Observer.Observe('box invoke ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box invoke');
        Observer.Observe('box invoke', PartText);
        Observer.Observe('log sib invoke', Log.Take());
        Observer.Observe('row ok', Format(TryRowAll(Host, PartText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', PartText);
        Observer.Observe('close ok', Format(TryCloseAll(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure Sib_HostAGR_Action_UpdFalse_GoTo()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Agr Doc";
        PartText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(6, 1, true);
        Observer.Observe('open ok', Format(TryOpenEditHostAGR(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('part ok', Format(TryReadPartHostAGR(Host, PartText)));
        Observer.ObserveError('part');
        Observer.Observe('part', PartText);
        Observer.Observe('log read', Log.Take());
        Row.Get(2);
        Observer.Observe('next ok', Format(TryGoToHostAGR(Host, Row, Found)));
        Observer.ObserveError('next');
        Observer.Observe('found', Format(Found));
        Observer.Observe('log next', Log.Take());
        Observer.Observe('part next ok', Format(TryReadPartHostAGR(Host, PartText)));
        Observer.ObserveError('part next');
        Observer.Observe('part next', PartText);
        Observer.Observe('log read next', Log.Take());
        Observer.Observe('invoke ok', Format(TryInvokeHostAGR(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('part invoke ok', Format(TryReadPartHostAGR(Host, PartText)));
        Observer.ObserveError('part invoke');
        Observer.Observe('part invoke', PartText);
        Observer.Observe('log read invoke', Log.Take());
        Observer.Observe('row ok', Format(TryRowHostAGR(Host, PartText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', PartText);
        Observer.Observe('close ok', Format(TryCloseHostAGR(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure Sib_HostAGR_Action_Quiet_GoTo()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib Agr Doc";
        PartText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(6, 3, true);
        Observer.Observe('open ok', Format(TryOpenEditHostAGR(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('part ok', Format(TryReadPartHostAGR(Host, PartText)));
        Observer.ObserveError('part');
        Observer.Observe('part', PartText);
        Observer.Observe('log read', Log.Take());
        Row.Get(2);
        Observer.Observe('next ok', Format(TryGoToHostAGR(Host, Row, Found)));
        Observer.ObserveError('next');
        Observer.Observe('found', Format(Found));
        Observer.Observe('log next', Log.Take());
        Observer.Observe('part next ok', Format(TryReadPartHostAGR(Host, PartText)));
        Observer.ObserveError('part next');
        Observer.Observe('part next', PartText);
        Observer.Observe('log read next', Log.Take());
        Observer.Observe('invoke ok', Format(TryInvokeHostAGR(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('part invoke ok', Format(TryReadPartHostAGR(Host, PartText)));
        Observer.ObserveError('part invoke');
        Observer.Observe('part invoke', PartText);
        Observer.Observe('log read invoke', Log.Take());
        Observer.Observe('row ok', Format(TryRowHostAGR(Host, PartText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', PartText);
        Observer.Observe('close ok', Format(TryCloseHostAGR(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure Sib_All_Action_UpdFalse_GoTo()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(6, 1, true);
        Observer.Observe('open ok', Format(TryOpenEditAll(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('part ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part');
        Observer.Observe('part', PartText);
        Observer.Observe('log read', Log.Take());
        Observer.Observe('lines ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines');
        Observer.Observe('lines', PartText);
        Observer.Observe('box ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box');
        Observer.Observe('box', PartText);
        Observer.Observe('log sib', Log.Take());
        Row.Get(2);
        Observer.Observe('next ok', Format(TryGoToAll(Host, Row, Found)));
        Observer.ObserveError('next');
        Observer.Observe('found', Format(Found));
        Observer.Observe('log next', Log.Take());
        Observer.Observe('part next ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part next');
        Observer.Observe('part next', PartText);
        Observer.Observe('log read next', Log.Take());
        Observer.Observe('lines next ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines next');
        Observer.Observe('lines next', PartText);
        Observer.Observe('box next ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box next');
        Observer.Observe('box next', PartText);
        Observer.Observe('log sib next', Log.Take());
        Observer.Observe('invoke ok', Format(TryInvokeAll(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('part invoke ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part invoke');
        Observer.Observe('part invoke', PartText);
        Observer.Observe('log read invoke', Log.Take());
        Observer.Observe('lines invoke ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines invoke');
        Observer.Observe('lines invoke', PartText);
        Observer.Observe('box invoke ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box invoke');
        Observer.Observe('box invoke', PartText);
        Observer.Observe('log sib invoke', Log.Take());
        Observer.Observe('row ok', Format(TryRowAll(Host, PartText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', PartText);
        Observer.Observe('close ok', Format(TryCloseAll(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure Sib_All_Action_Quiet_GoTo()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(6, 3, true);
        Observer.Observe('open ok', Format(TryOpenEditAll(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('part ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part');
        Observer.Observe('part', PartText);
        Observer.Observe('log read', Log.Take());
        Observer.Observe('lines ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines');
        Observer.Observe('lines', PartText);
        Observer.Observe('box ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box');
        Observer.Observe('box', PartText);
        Observer.Observe('log sib', Log.Take());
        Row.Get(2);
        Observer.Observe('next ok', Format(TryGoToAll(Host, Row, Found)));
        Observer.ObserveError('next');
        Observer.Observe('found', Format(Found));
        Observer.Observe('log next', Log.Take());
        Observer.Observe('part next ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part next');
        Observer.Observe('part next', PartText);
        Observer.Observe('log read next', Log.Take());
        Observer.Observe('lines next ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines next');
        Observer.Observe('lines next', PartText);
        Observer.Observe('box next ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box next');
        Observer.Observe('box next', PartText);
        Observer.Observe('log sib next', Log.Take());
        Observer.Observe('invoke ok', Format(TryInvokeAll(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('part invoke ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part invoke');
        Observer.Observe('part invoke', PartText);
        Observer.Observe('log read invoke', Log.Take());
        Observer.Observe('lines invoke ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines invoke');
        Observer.Observe('lines invoke', PartText);
        Observer.Observe('box invoke ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box invoke');
        Observer.Observe('box invoke', PartText);
        Observer.Observe('log sib invoke', Log.Take());
        Observer.Observe('row ok', Format(TryRowAll(Host, PartText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', PartText);
        Observer.Observe('close ok', Format(TryCloseAll(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure Sib_Card_Action_UpdFalse_GoTo()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Card";
        PartText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(6, 1, true);
        Observer.Observe('open ok', Format(TryOpenEditCard(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('part ok', Format(TryReadPartCard(Host, PartText)));
        Observer.ObserveError('part');
        Observer.Observe('part', PartText);
        Observer.Observe('log read', Log.Take());
        Observer.Observe('lines ok', Format(TryReadLinesCard(Host, PartText)));
        Observer.ObserveError('lines');
        Observer.Observe('lines', PartText);
        Observer.Observe('box ok', Format(TryReadBoxCard(Host, PartText)));
        Observer.ObserveError('box');
        Observer.Observe('box', PartText);
        Observer.Observe('log sib', Log.Take());
        Row.Get(2);
        Observer.Observe('next ok', Format(TryGoToCard(Host, Row, Found)));
        Observer.ObserveError('next');
        Observer.Observe('found', Format(Found));
        Observer.Observe('log next', Log.Take());
        Observer.Observe('part next ok', Format(TryReadPartCard(Host, PartText)));
        Observer.ObserveError('part next');
        Observer.Observe('part next', PartText);
        Observer.Observe('log read next', Log.Take());
        Observer.Observe('lines next ok', Format(TryReadLinesCard(Host, PartText)));
        Observer.ObserveError('lines next');
        Observer.Observe('lines next', PartText);
        Observer.Observe('box next ok', Format(TryReadBoxCard(Host, PartText)));
        Observer.ObserveError('box next');
        Observer.Observe('box next', PartText);
        Observer.Observe('log sib next', Log.Take());
        Observer.Observe('invoke ok', Format(TryInvokeCard(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('part invoke ok', Format(TryReadPartCard(Host, PartText)));
        Observer.ObserveError('part invoke');
        Observer.Observe('part invoke', PartText);
        Observer.Observe('log read invoke', Log.Take());
        Observer.Observe('lines invoke ok', Format(TryReadLinesCard(Host, PartText)));
        Observer.ObserveError('lines invoke');
        Observer.Observe('lines invoke', PartText);
        Observer.Observe('box invoke ok', Format(TryReadBoxCard(Host, PartText)));
        Observer.ObserveError('box invoke');
        Observer.Observe('box invoke', PartText);
        Observer.Observe('log sib invoke', Log.Take());
        Observer.Observe('row ok', Format(TryRowCard(Host, PartText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', PartText);
        Observer.Observe('close ok', Format(TryCloseCard(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure Sib_Card_Action_Quiet_GoTo()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Card";
        PartText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(6, 3, true);
        Observer.Observe('open ok', Format(TryOpenEditCard(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('part ok', Format(TryReadPartCard(Host, PartText)));
        Observer.ObserveError('part');
        Observer.Observe('part', PartText);
        Observer.Observe('log read', Log.Take());
        Observer.Observe('lines ok', Format(TryReadLinesCard(Host, PartText)));
        Observer.ObserveError('lines');
        Observer.Observe('lines', PartText);
        Observer.Observe('box ok', Format(TryReadBoxCard(Host, PartText)));
        Observer.ObserveError('box');
        Observer.Observe('box', PartText);
        Observer.Observe('log sib', Log.Take());
        Row.Get(2);
        Observer.Observe('next ok', Format(TryGoToCard(Host, Row, Found)));
        Observer.ObserveError('next');
        Observer.Observe('found', Format(Found));
        Observer.Observe('log next', Log.Take());
        Observer.Observe('part next ok', Format(TryReadPartCard(Host, PartText)));
        Observer.ObserveError('part next');
        Observer.Observe('part next', PartText);
        Observer.Observe('log read next', Log.Take());
        Observer.Observe('lines next ok', Format(TryReadLinesCard(Host, PartText)));
        Observer.ObserveError('lines next');
        Observer.Observe('lines next', PartText);
        Observer.Observe('box next ok', Format(TryReadBoxCard(Host, PartText)));
        Observer.ObserveError('box next');
        Observer.Observe('box next', PartText);
        Observer.Observe('log sib next', Log.Take());
        Observer.Observe('invoke ok', Format(TryInvokeCard(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('part invoke ok', Format(TryReadPartCard(Host, PartText)));
        Observer.ObserveError('part invoke');
        Observer.Observe('part invoke', PartText);
        Observer.Observe('log read invoke', Log.Take());
        Observer.Observe('lines invoke ok', Format(TryReadLinesCard(Host, PartText)));
        Observer.ObserveError('lines invoke');
        Observer.Observe('lines invoke', PartText);
        Observer.Observe('box invoke ok', Format(TryReadBoxCard(Host, PartText)));
        Observer.ObserveError('box invoke');
        Observer.Observe('box invoke', PartText);
        Observer.Observe('log sib invoke', Log.Take());
        Observer.Observe('row ok', Format(TryRowCard(Host, PartText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', PartText);
        Observer.Observe('close ok', Format(TryCloseCard(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure Sib_All_AGCR_UpdFalse_View()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 1, true);
        Observer.Observe('open ok', Format(TryOpenViewAll(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('part ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part');
        Observer.Observe('part', PartText);
        Observer.Observe('log read', Log.Take());
        Observer.Observe('lines ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines');
        Observer.Observe('lines', PartText);
        Observer.Observe('box ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box');
        Observer.Observe('box', PartText);
        Observer.Observe('log sib', Log.Take());
        Observer.Observe('next ok', Format(TryNextAll(Host, Found)));
        Observer.ObserveError('next');
        Observer.Observe('found', Format(Found));
        Observer.Observe('log next', Log.Take());
        Observer.Observe('part next ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part next');
        Observer.Observe('part next', PartText);
        Observer.Observe('log read next', Log.Take());
        Observer.Observe('lines next ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines next');
        Observer.Observe('lines next', PartText);
        Observer.Observe('box next ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box next');
        Observer.Observe('box next', PartText);
        Observer.Observe('log sib next', Log.Take());
        Observer.Observe('invoke ok', Format(TryInvokeAll(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('part invoke ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part invoke');
        Observer.Observe('part invoke', PartText);
        Observer.Observe('log read invoke', Log.Take());
        Observer.Observe('lines invoke ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines invoke');
        Observer.Observe('lines invoke', PartText);
        Observer.Observe('box invoke ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box invoke');
        Observer.Observe('box invoke', PartText);
        Observer.Observe('log sib invoke', Log.Take());
        Observer.Observe('row ok', Format(TryRowAll(Host, PartText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', PartText);
        Observer.Observe('close ok', Format(TryCloseAll(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure Sib_All_AGCR_Quiet_View()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Observer.Observe('open ok', Format(TryOpenViewAll(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('part ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part');
        Observer.Observe('part', PartText);
        Observer.Observe('log read', Log.Take());
        Observer.Observe('lines ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines');
        Observer.Observe('lines', PartText);
        Observer.Observe('box ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box');
        Observer.Observe('box', PartText);
        Observer.Observe('log sib', Log.Take());
        Observer.Observe('next ok', Format(TryNextAll(Host, Found)));
        Observer.ObserveError('next');
        Observer.Observe('found', Format(Found));
        Observer.Observe('log next', Log.Take());
        Observer.Observe('part next ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part next');
        Observer.Observe('part next', PartText);
        Observer.Observe('log read next', Log.Take());
        Observer.Observe('lines next ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines next');
        Observer.Observe('lines next', PartText);
        Observer.Observe('box next ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box next');
        Observer.Observe('box next', PartText);
        Observer.Observe('log sib next', Log.Take());
        Observer.Observe('invoke ok', Format(TryInvokeAll(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('part invoke ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part invoke');
        Observer.Observe('part invoke', PartText);
        Observer.Observe('log read invoke', Log.Take());
        Observer.Observe('lines invoke ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines invoke');
        Observer.Observe('lines invoke', PartText);
        Observer.Observe('box invoke ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box invoke');
        Observer.Observe('box invoke', PartText);
        Observer.Observe('log sib invoke', Log.Take());
        Observer.Observe('row ok', Format(TryRowAll(Host, PartText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', PartText);
        Observer.Observe('close ok', Format(TryCloseAll(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure Sib_All_AGCR_UpdFalse_Trap()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 1, true);
        Row.Get(1);
        Host.Trap();
        Observer.Observe('open ok', Format(TryRunAll(Row)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('part ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part');
        Observer.Observe('part', PartText);
        Observer.Observe('log read', Log.Take());
        Observer.Observe('lines ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines');
        Observer.Observe('lines', PartText);
        Observer.Observe('box ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box');
        Observer.Observe('box', PartText);
        Observer.Observe('log sib', Log.Take());
        Row.Get(2);
        Observer.Observe('next ok', Format(TryGoToAll(Host, Row, Found)));
        Observer.ObserveError('next');
        Observer.Observe('found', Format(Found));
        Observer.Observe('log next', Log.Take());
        Observer.Observe('part next ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part next');
        Observer.Observe('part next', PartText);
        Observer.Observe('log read next', Log.Take());
        Observer.Observe('lines next ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines next');
        Observer.Observe('lines next', PartText);
        Observer.Observe('box next ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box next');
        Observer.Observe('box next', PartText);
        Observer.Observe('log sib next', Log.Take());
        Observer.Observe('invoke ok', Format(TryInvokeAll(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('part invoke ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part invoke');
        Observer.Observe('part invoke', PartText);
        Observer.Observe('log read invoke', Log.Take());
        Observer.Observe('lines invoke ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines invoke');
        Observer.Observe('lines invoke', PartText);
        Observer.Observe('box invoke ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box invoke');
        Observer.Observe('box invoke', PartText);
        Observer.Observe('log sib invoke', Log.Take());
        Observer.Observe('row ok', Format(TryRowAll(Host, PartText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', PartText);
        Observer.Observe('close ok', Format(TryCloseAll(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure Sib_All_AGCR_Quiet_Trap()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Row.Get(1);
        Host.Trap();
        Observer.Observe('open ok', Format(TryRunAll(Row)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('part ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part');
        Observer.Observe('part', PartText);
        Observer.Observe('log read', Log.Take());
        Observer.Observe('lines ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines');
        Observer.Observe('lines', PartText);
        Observer.Observe('box ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box');
        Observer.Observe('box', PartText);
        Observer.Observe('log sib', Log.Take());
        Row.Get(2);
        Observer.Observe('next ok', Format(TryGoToAll(Host, Row, Found)));
        Observer.ObserveError('next');
        Observer.Observe('found', Format(Found));
        Observer.Observe('log next', Log.Take());
        Observer.Observe('part next ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part next');
        Observer.Observe('part next', PartText);
        Observer.Observe('log read next', Log.Take());
        Observer.Observe('lines next ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines next');
        Observer.Observe('lines next', PartText);
        Observer.Observe('box next ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box next');
        Observer.Observe('box next', PartText);
        Observer.Observe('log sib next', Log.Take());
        Observer.Observe('invoke ok', Format(TryInvokeAll(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('part invoke ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part invoke');
        Observer.Observe('part invoke', PartText);
        Observer.Observe('log read invoke', Log.Take());
        Observer.Observe('lines invoke ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines invoke');
        Observer.Observe('lines invoke', PartText);
        Observer.Observe('box invoke ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box invoke');
        Observer.Observe('box invoke', PartText);
        Observer.Observe('log sib invoke', Log.Take());
        Observer.Observe('row ok', Format(TryRowAll(Host, PartText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', PartText);
        Observer.Observe('close ok', Format(TryCloseAll(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure Sib_All_Action_UpdFalse_View()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(6, 1, true);
        Observer.Observe('open ok', Format(TryOpenViewAll(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('part ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part');
        Observer.Observe('part', PartText);
        Observer.Observe('log read', Log.Take());
        Observer.Observe('lines ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines');
        Observer.Observe('lines', PartText);
        Observer.Observe('box ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box');
        Observer.Observe('box', PartText);
        Observer.Observe('log sib', Log.Take());
        Observer.Observe('next ok', Format(TryNextAll(Host, Found)));
        Observer.ObserveError('next');
        Observer.Observe('found', Format(Found));
        Observer.Observe('log next', Log.Take());
        Observer.Observe('part next ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part next');
        Observer.Observe('part next', PartText);
        Observer.Observe('log read next', Log.Take());
        Observer.Observe('lines next ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines next');
        Observer.Observe('lines next', PartText);
        Observer.Observe('box next ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box next');
        Observer.Observe('box next', PartText);
        Observer.Observe('log sib next', Log.Take());
        Observer.Observe('invoke ok', Format(TryInvokeAll(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('part invoke ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part invoke');
        Observer.Observe('part invoke', PartText);
        Observer.Observe('log read invoke', Log.Take());
        Observer.Observe('lines invoke ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines invoke');
        Observer.Observe('lines invoke', PartText);
        Observer.Observe('box invoke ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box invoke');
        Observer.Observe('box invoke', PartText);
        Observer.Observe('log sib invoke', Log.Take());
        Observer.Observe('row ok', Format(TryRowAll(Host, PartText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', PartText);
        Observer.Observe('close ok', Format(TryCloseAll(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Verify();
    end;

    [Test]
    procedure Sib_All_Action_Quiet_View()
    var
        Observer: Codeunit "Probe Observer";
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Sib All Doc";
        PartText: Text;
        Found: Boolean;
    begin
        Initialize();
        SeedRows();
        Mode.Set(6, 3, true);
        Observer.Observe('open ok', Format(TryOpenViewAll(Host)));
        Observer.ObserveError('open');
        Observer.Observe('log open', Log.Take());
        Observer.Observe('part ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part');
        Observer.Observe('part', PartText);
        Observer.Observe('log read', Log.Take());
        Observer.Observe('lines ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines');
        Observer.Observe('lines', PartText);
        Observer.Observe('box ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box');
        Observer.Observe('box', PartText);
        Observer.Observe('log sib', Log.Take());
        Observer.Observe('next ok', Format(TryNextAll(Host, Found)));
        Observer.ObserveError('next');
        Observer.Observe('found', Format(Found));
        Observer.Observe('log next', Log.Take());
        Observer.Observe('part next ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part next');
        Observer.Observe('part next', PartText);
        Observer.Observe('log read next', Log.Take());
        Observer.Observe('lines next ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines next');
        Observer.Observe('lines next', PartText);
        Observer.Observe('box next ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box next');
        Observer.Observe('box next', PartText);
        Observer.Observe('log sib next', Log.Take());
        Observer.Observe('invoke ok', Format(TryInvokeAll(Host)));
        Observer.ObserveError('invoke');
        Observer.Observe('log invoke', Log.Take());
        Observer.Observe('part invoke ok', Format(TryReadPartAll(Host, PartText)));
        Observer.ObserveError('part invoke');
        Observer.Observe('part invoke', PartText);
        Observer.Observe('log read invoke', Log.Take());
        Observer.Observe('lines invoke ok', Format(TryReadLinesAll(Host, PartText)));
        Observer.ObserveError('lines invoke');
        Observer.Observe('lines invoke', PartText);
        Observer.Observe('box invoke ok', Format(TryReadBoxAll(Host, PartText)));
        Observer.ObserveError('box invoke');
        Observer.Observe('box invoke', PartText);
        Observer.Observe('log sib invoke', Log.Take());
        Observer.Observe('row ok', Format(TryRowAll(Host, PartText)));
        Observer.ObserveError('row');
        Observer.Observe('host row', PartText);
        Observer.Observe('close ok', Format(TryCloseAll(Host)));
        Observer.ObserveError('close');
        Observer.Observe('log close', Log.Take());
        Observer.Verify();
    end;
}
