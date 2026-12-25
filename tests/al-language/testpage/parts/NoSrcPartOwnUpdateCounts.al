// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000)
//
// Probe (al-runner issue 10372): the Sib_All_* cells of NoSrcPartOwnUpdate.al with two and with three of each thing beside the sourceless
// part that asks CurrPage.Update(false): linked subforms, linked list factboxes, sourceless factboxes, field() entries in each
// SubPageLink, parts hidden at the open (the others never show) and page extensions with OnAfterGetCurrRecord.
//   cells Cnt_<count>_<site>_<call>: AGCR = the first extension's OnAfterGetCurrRecord calls the part, Action = its action does;
//   UpdFalse = the procedure runs Update(false), Quiet = no Update (the control). Each cell: OpenEdit, GoToRecord(row 2), the
//   action; it logs the triggers of every step and reads the part, the first linked subform, the first linked factbox and the
//   host row.
//   Result: not measured yet (observe).
codeunit 69218 "TP NSU Own Update Count Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "TP NSU Log";
        CntObserver: Codeunit "Probe Observer";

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
    begin
        Row.Init();
        Row."Entry No." := 1;
        Row."Text Field" := 'Hello from R1';
        Row.Insert();
        Row.Init();
        Row."Entry No." := 2;
        Row."Text Field" := 'Hello from R2';
        Row.Insert();
    end;

    local procedure See(var Observer: Codeunit "Probe Observer"; Name: Text; Ok: Boolean; Value: Text)
    begin
        if not Ok then
            Value := GetLastErrorCode() + ': ' + GetLastErrorText() + ' ' + Value;
        ClearLastError();
        Observer.Observe(Name, Value);
    end;

    [TryFunction]
    local procedure TryOpenTwo(var Host: TestPage "TP NSU Cnt Two Doc")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToTwo(var Host: TestPage "TP NSU Cnt Two Doc"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeTwo(var Host: TestPage "TP NSU Cnt Two Doc")
    begin
        Host.SibShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryReadPartTwo(var Host: TestPage "TP NSU Cnt Two Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryReadLinesTwo(var Host: TestPage "TP NSU Cnt Two Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines1.LinkedMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadBoxTwo(var Host: TestPage "TP NSU Cnt Two Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box1.BoxMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadRowTwo(var Host: TestPage "TP NSU Cnt Two Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryCloseTwo(var Host: TestPage "TP NSU Cnt Two Doc")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenThree(var Host: TestPage "TP NSU Cnt Three Doc")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryGoToThree(var Host: TestPage "TP NSU Cnt Three Doc"; Row: Record "ALT Universal"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryInvokeThree(var Host: TestPage "TP NSU Cnt Three Doc")
    begin
        Host.SibShowMsg.Invoke();
    end;

    [TryFunction]
    local procedure TryReadPartThree(var Host: TestPage "TP NSU Cnt Three Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryReadLinesThree(var Host: TestPage "TP NSU Cnt Three Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines1.LinkedMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadBoxThree(var Host: TestPage "TP NSU Cnt Three Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.Box1.BoxMessage.Value();
    end;

    [TryFunction]
    local procedure TryReadRowThree(var Host: TestPage "TP NSU Cnt Three Doc"; var Value: Text)
    begin
        Value := '';
        Value := Host.RowNo.Value();
    end;

    [TryFunction]
    local procedure TryCloseThree(var Host: TestPage "TP NSU Cnt Three Doc")
    begin
        Host.Close();
    end;

    // Cnt_Two_AGCR_UpdFalse: two of each; the extension's OnAfterGetCurrRecord calls the part with CurrPage.Update(false).
    // CLAIM: observe, not measured yet.
    [Test]
    procedure Cnt_Two_AGCR_UpdFalse()
    var
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Cnt Two Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        CntObserver.Discard();
        Initialize();
        SeedRows();
        Mode.Set(3, 1, true);
        Ok := TryOpenTwo(Host);
        See(CntObserver, 'open', Ok, Log.Take());
        Ok := TryReadPartTwo(Host, PartText);
        See(CntObserver, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesTwo(Host, PartText);
        See(CntObserver, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxTwo(Host, PartText);
        See(CntObserver, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowTwo(Host, PartText);
        See(CntObserver, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToTwo(Host, Row, Found);
        See(CntObserver, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartTwo(Host, PartText);
        See(CntObserver, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesTwo(Host, PartText);
        See(CntObserver, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxTwo(Host, PartText);
        See(CntObserver, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowTwo(Host, PartText);
        See(CntObserver, 'row next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeTwo(Host);
        See(CntObserver, 'invoke', Ok, Log.Take());
        Ok := TryReadPartTwo(Host, PartText);
        See(CntObserver, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesTwo(Host, PartText);
        See(CntObserver, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxTwo(Host, PartText);
        See(CntObserver, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowTwo(Host, PartText);
        See(CntObserver, 'row invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseTwo(Host);
        See(CntObserver, 'close', Ok, Log.Take());
        CntObserver.Finish();
    end;

    [Test]
    procedure Cnt_Two_AGCR_UpdFalse_More1()
    begin
        CntObserver.More();
    end;

    [Test]
    procedure Cnt_Two_AGCR_UpdFalse_More2()
    begin
        CntObserver.More();
    end;

    [Test]
    procedure Cnt_Two_AGCR_UpdFalse_More3()
    begin
        CntObserver.More();
    end;

    [Test]
    procedure Cnt_Two_AGCR_UpdFalse_More4()
    begin
        CntObserver.More();
    end;

    // Cnt_Two_AGCR_Quiet: two of each; the extension's OnAfterGetCurrRecord calls the part without CurrPage.Update (control).
    // CLAIM: observe, not measured yet.
    [Test]
    procedure Cnt_Two_AGCR_Quiet()
    var
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Cnt Two Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        CntObserver.Discard();
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Ok := TryOpenTwo(Host);
        See(CntObserver, 'open', Ok, Log.Take());
        Ok := TryReadPartTwo(Host, PartText);
        See(CntObserver, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesTwo(Host, PartText);
        See(CntObserver, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxTwo(Host, PartText);
        See(CntObserver, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowTwo(Host, PartText);
        See(CntObserver, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToTwo(Host, Row, Found);
        See(CntObserver, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartTwo(Host, PartText);
        See(CntObserver, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesTwo(Host, PartText);
        See(CntObserver, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxTwo(Host, PartText);
        See(CntObserver, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowTwo(Host, PartText);
        See(CntObserver, 'row next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeTwo(Host);
        See(CntObserver, 'invoke', Ok, Log.Take());
        Ok := TryReadPartTwo(Host, PartText);
        See(CntObserver, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesTwo(Host, PartText);
        See(CntObserver, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxTwo(Host, PartText);
        See(CntObserver, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowTwo(Host, PartText);
        See(CntObserver, 'row invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseTwo(Host);
        See(CntObserver, 'close', Ok, Log.Take());
        CntObserver.Finish();
    end;

    [Test]
    procedure Cnt_Two_AGCR_Quiet_More1()
    begin
        CntObserver.More();
    end;

    [Test]
    procedure Cnt_Two_AGCR_Quiet_More2()
    begin
        CntObserver.More();
    end;

    [Test]
    procedure Cnt_Two_AGCR_Quiet_More3()
    begin
        CntObserver.More();
    end;

    [Test]
    procedure Cnt_Two_AGCR_Quiet_More4()
    begin
        CntObserver.More();
    end;

    // Cnt_Two_Action_UpdFalse: two of each; the extension's action calls the part with CurrPage.Update(false).
    // CLAIM: observe, not measured yet.
    [Test]
    procedure Cnt_Two_Action_UpdFalse()
    var
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Cnt Two Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        CntObserver.Discard();
        Initialize();
        SeedRows();
        Mode.Set(6, 1, true);
        Ok := TryOpenTwo(Host);
        See(CntObserver, 'open', Ok, Log.Take());
        Ok := TryReadPartTwo(Host, PartText);
        See(CntObserver, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesTwo(Host, PartText);
        See(CntObserver, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxTwo(Host, PartText);
        See(CntObserver, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowTwo(Host, PartText);
        See(CntObserver, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToTwo(Host, Row, Found);
        See(CntObserver, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartTwo(Host, PartText);
        See(CntObserver, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesTwo(Host, PartText);
        See(CntObserver, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxTwo(Host, PartText);
        See(CntObserver, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowTwo(Host, PartText);
        See(CntObserver, 'row next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeTwo(Host);
        See(CntObserver, 'invoke', Ok, Log.Take());
        Ok := TryReadPartTwo(Host, PartText);
        See(CntObserver, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesTwo(Host, PartText);
        See(CntObserver, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxTwo(Host, PartText);
        See(CntObserver, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowTwo(Host, PartText);
        See(CntObserver, 'row invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseTwo(Host);
        See(CntObserver, 'close', Ok, Log.Take());
        CntObserver.Finish();
    end;

    [Test]
    procedure Cnt_Two_Action_UpdFalse_More1()
    begin
        CntObserver.More();
    end;

    [Test]
    procedure Cnt_Two_Action_UpdFalse_More2()
    begin
        CntObserver.More();
    end;

    [Test]
    procedure Cnt_Two_Action_UpdFalse_More3()
    begin
        CntObserver.More();
    end;

    [Test]
    procedure Cnt_Two_Action_UpdFalse_More4()
    begin
        CntObserver.More();
    end;

    // Cnt_Two_Action_Quiet: two of each; the extension's action calls the part without CurrPage.Update (control).
    // CLAIM: observe, not measured yet.
    [Test]
    procedure Cnt_Two_Action_Quiet()
    var
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Cnt Two Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        CntObserver.Discard();
        Initialize();
        SeedRows();
        Mode.Set(6, 3, true);
        Ok := TryOpenTwo(Host);
        See(CntObserver, 'open', Ok, Log.Take());
        Ok := TryReadPartTwo(Host, PartText);
        See(CntObserver, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesTwo(Host, PartText);
        See(CntObserver, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxTwo(Host, PartText);
        See(CntObserver, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowTwo(Host, PartText);
        See(CntObserver, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToTwo(Host, Row, Found);
        See(CntObserver, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartTwo(Host, PartText);
        See(CntObserver, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesTwo(Host, PartText);
        See(CntObserver, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxTwo(Host, PartText);
        See(CntObserver, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowTwo(Host, PartText);
        See(CntObserver, 'row next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeTwo(Host);
        See(CntObserver, 'invoke', Ok, Log.Take());
        Ok := TryReadPartTwo(Host, PartText);
        See(CntObserver, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesTwo(Host, PartText);
        See(CntObserver, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxTwo(Host, PartText);
        See(CntObserver, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowTwo(Host, PartText);
        See(CntObserver, 'row invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseTwo(Host);
        See(CntObserver, 'close', Ok, Log.Take());
        CntObserver.Finish();
    end;

    [Test]
    procedure Cnt_Two_Action_Quiet_More1()
    begin
        CntObserver.More();
    end;

    [Test]
    procedure Cnt_Two_Action_Quiet_More2()
    begin
        CntObserver.More();
    end;

    [Test]
    procedure Cnt_Two_Action_Quiet_More3()
    begin
        CntObserver.More();
    end;

    [Test]
    procedure Cnt_Two_Action_Quiet_More4()
    begin
        CntObserver.More();
    end;

    // Cnt_Three_AGCR_UpdFalse: three of each; the extension's OnAfterGetCurrRecord calls the part with CurrPage.Update(false).
    // CLAIM: observe, not measured yet.
    [Test]
    procedure Cnt_Three_AGCR_UpdFalse()
    var
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Cnt Three Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        CntObserver.Discard();
        Initialize();
        SeedRows();
        Mode.Set(3, 1, true);
        Ok := TryOpenThree(Host);
        See(CntObserver, 'open', Ok, Log.Take());
        Ok := TryReadPartThree(Host, PartText);
        See(CntObserver, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesThree(Host, PartText);
        See(CntObserver, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxThree(Host, PartText);
        See(CntObserver, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowThree(Host, PartText);
        See(CntObserver, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToThree(Host, Row, Found);
        See(CntObserver, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartThree(Host, PartText);
        See(CntObserver, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesThree(Host, PartText);
        See(CntObserver, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxThree(Host, PartText);
        See(CntObserver, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowThree(Host, PartText);
        See(CntObserver, 'row next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeThree(Host);
        See(CntObserver, 'invoke', Ok, Log.Take());
        Ok := TryReadPartThree(Host, PartText);
        See(CntObserver, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesThree(Host, PartText);
        See(CntObserver, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxThree(Host, PartText);
        See(CntObserver, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowThree(Host, PartText);
        See(CntObserver, 'row invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseThree(Host);
        See(CntObserver, 'close', Ok, Log.Take());
        CntObserver.Finish();
    end;

    [Test]
    procedure Cnt_Three_AGCR_UpdFalse_More1()
    begin
        CntObserver.More();
    end;

    [Test]
    procedure Cnt_Three_AGCR_UpdFalse_More2()
    begin
        CntObserver.More();
    end;

    [Test]
    procedure Cnt_Three_AGCR_UpdFalse_More3()
    begin
        CntObserver.More();
    end;

    [Test]
    procedure Cnt_Three_AGCR_UpdFalse_More4()
    begin
        CntObserver.More();
    end;

    // Cnt_Three_AGCR_Quiet: three of each; the extension's OnAfterGetCurrRecord calls the part without CurrPage.Update (control).
    // CLAIM: observe, not measured yet.
    [Test]
    procedure Cnt_Three_AGCR_Quiet()
    var
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Cnt Three Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        CntObserver.Discard();
        Initialize();
        SeedRows();
        Mode.Set(3, 3, true);
        Ok := TryOpenThree(Host);
        See(CntObserver, 'open', Ok, Log.Take());
        Ok := TryReadPartThree(Host, PartText);
        See(CntObserver, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesThree(Host, PartText);
        See(CntObserver, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxThree(Host, PartText);
        See(CntObserver, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowThree(Host, PartText);
        See(CntObserver, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToThree(Host, Row, Found);
        See(CntObserver, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartThree(Host, PartText);
        See(CntObserver, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesThree(Host, PartText);
        See(CntObserver, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxThree(Host, PartText);
        See(CntObserver, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowThree(Host, PartText);
        See(CntObserver, 'row next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeThree(Host);
        See(CntObserver, 'invoke', Ok, Log.Take());
        Ok := TryReadPartThree(Host, PartText);
        See(CntObserver, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesThree(Host, PartText);
        See(CntObserver, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxThree(Host, PartText);
        See(CntObserver, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowThree(Host, PartText);
        See(CntObserver, 'row invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseThree(Host);
        See(CntObserver, 'close', Ok, Log.Take());
        CntObserver.Finish();
    end;

    [Test]
    procedure Cnt_Three_AGCR_Quiet_More1()
    begin
        CntObserver.More();
    end;

    [Test]
    procedure Cnt_Three_AGCR_Quiet_More2()
    begin
        CntObserver.More();
    end;

    [Test]
    procedure Cnt_Three_AGCR_Quiet_More3()
    begin
        CntObserver.More();
    end;

    [Test]
    procedure Cnt_Three_AGCR_Quiet_More4()
    begin
        CntObserver.More();
    end;

    // Cnt_Three_Action_UpdFalse: three of each; the extension's action calls the part with CurrPage.Update(false).
    // CLAIM: observe, not measured yet.
    [Test]
    procedure Cnt_Three_Action_UpdFalse()
    var
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Cnt Three Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        CntObserver.Discard();
        Initialize();
        SeedRows();
        Mode.Set(6, 1, true);
        Ok := TryOpenThree(Host);
        See(CntObserver, 'open', Ok, Log.Take());
        Ok := TryReadPartThree(Host, PartText);
        See(CntObserver, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesThree(Host, PartText);
        See(CntObserver, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxThree(Host, PartText);
        See(CntObserver, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowThree(Host, PartText);
        See(CntObserver, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToThree(Host, Row, Found);
        See(CntObserver, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartThree(Host, PartText);
        See(CntObserver, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesThree(Host, PartText);
        See(CntObserver, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxThree(Host, PartText);
        See(CntObserver, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowThree(Host, PartText);
        See(CntObserver, 'row next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeThree(Host);
        See(CntObserver, 'invoke', Ok, Log.Take());
        Ok := TryReadPartThree(Host, PartText);
        See(CntObserver, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesThree(Host, PartText);
        See(CntObserver, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxThree(Host, PartText);
        See(CntObserver, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowThree(Host, PartText);
        See(CntObserver, 'row invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseThree(Host);
        See(CntObserver, 'close', Ok, Log.Take());
        CntObserver.Finish();
    end;

    [Test]
    procedure Cnt_Three_Action_UpdFalse_More1()
    begin
        CntObserver.More();
    end;

    [Test]
    procedure Cnt_Three_Action_UpdFalse_More2()
    begin
        CntObserver.More();
    end;

    [Test]
    procedure Cnt_Three_Action_UpdFalse_More3()
    begin
        CntObserver.More();
    end;

    [Test]
    procedure Cnt_Three_Action_UpdFalse_More4()
    begin
        CntObserver.More();
    end;

    // Cnt_Three_Action_Quiet: three of each; the extension's action calls the part without CurrPage.Update (control).
    // CLAIM: observe, not measured yet.
    [Test]
    procedure Cnt_Three_Action_Quiet()
    var
        Mode: Codeunit "TP NSU Trig Mode";
        Row: Record "ALT Universal";
        Host: TestPage "TP NSU Cnt Three Doc";
        PartText: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        CntObserver.Discard();
        Initialize();
        SeedRows();
        Mode.Set(6, 3, true);
        Ok := TryOpenThree(Host);
        See(CntObserver, 'open', Ok, Log.Take());
        Ok := TryReadPartThree(Host, PartText);
        See(CntObserver, 'part', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesThree(Host, PartText);
        See(CntObserver, 'lines', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxThree(Host, PartText);
        See(CntObserver, 'box', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowThree(Host, PartText);
        See(CntObserver, 'row', Ok, PartText + ' [' + Log.Take() + ']');
        Row.Get(2);
        Ok := TryGoToThree(Host, Row, Found);
        See(CntObserver, 'next', Ok, Format(Found) + ' [' + Log.Take() + ']');
        Ok := TryReadPartThree(Host, PartText);
        See(CntObserver, 'part next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesThree(Host, PartText);
        See(CntObserver, 'lines next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxThree(Host, PartText);
        See(CntObserver, 'box next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowThree(Host, PartText);
        See(CntObserver, 'row next', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryInvokeThree(Host);
        See(CntObserver, 'invoke', Ok, Log.Take());
        Ok := TryReadPartThree(Host, PartText);
        See(CntObserver, 'part invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadLinesThree(Host, PartText);
        See(CntObserver, 'lines invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadBoxThree(Host, PartText);
        See(CntObserver, 'box invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryReadRowThree(Host, PartText);
        See(CntObserver, 'row invoke', Ok, PartText + ' [' + Log.Take() + ']');
        Ok := TryCloseThree(Host);
        See(CntObserver, 'close', Ok, Log.Take());
        CntObserver.Finish();
    end;

    [Test]
    procedure Cnt_Three_Action_Quiet_More1()
    begin
        CntObserver.More();
    end;

    [Test]
    procedure Cnt_Three_Action_Quiet_More2()
    begin
        CntObserver.More();
    end;

    [Test]
    procedure Cnt_Three_Action_Quiet_More3()
    begin
        CntObserver.More();
    end;

    [Test]
    procedure Cnt_Three_Action_Quiet_More4()
    begin
        CntObserver.More();
    end;
}
