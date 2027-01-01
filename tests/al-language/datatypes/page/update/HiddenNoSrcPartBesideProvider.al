// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures: HiddenNoSrcPartBesideProviderPages.al (codeunit 87204, pages 87204 to 87208, page extensions 87207 and 87208), ALT Universal.
// Question (al-runner issue 10372): a FactBox part without a source table is hidden and was never shown, and calls its own CurrPage.Update. What does
//   BC do when the host also has a part that is linked through Provider = the subform? The Hidden_* cells of NoSrcPartOwnUpdate.al have no such link.
// Test names: Hidden_<host>_<parts>_From<who asks>_<call>_<route>, ShownLater_* = the asking part becomes visible at the second move.
//   Hosts: ExtProvider = a Document; one page extension adds the linked part, calls it from OnOpenPage, and adds the asking part. BaseProvider = a
//     Card that has the linked part itself; the extension adds only the asking part.
//   Parts: DetailHidden, DetailShown = the linked part, with a shown subform. LinesHidden = the subform is hidden and the linked part is shown.
//     BothHidden = both are hidden.
//   Who asks: RowTrigger = OnAfterGetCurrRecord of the extension hands the text to the part, Action = its action does.
//   Calls: UpdateFalse, UpdateTrue, UpdateFalseVariant (the record in a Variant), NoUpdate (the control without an Update).
//   Routes: OpenEdit, OpenView, Trapped (Page.Run with row 1).
// Steps: open, move to row 2, next line of the subform, ask, read the line and the linked part, move to row 1, ask, read the linked part and the
//   asking part, close. The next line and the read of the line are only in the tests with a shown subform (DetailHidden, DetailShown), the reads of
//   the linked part only in those where it is shown (DetailShown, LinesHidden). Each step gives the triggers it ran: Ho, Hr = OnOpenPage and
//   OnAfterGetRecord of the host; Eo, Ec = OnOpenPage and OnAfterGetCurrRecord of the extension; Dp = the call to the linked part; Ps, Pu = the
//   asking part got the text, its Update returned; L<n>, Lc<n> = OnAfterGetRecord and OnAfterGetCurrRecord of the subform on row n; D<n>, Dc<n> =
//   of the linked part; Act, End = the action.
// Result (measured on 27.5, 28.5 and 29.0, the same on all three): CurrPage.Update of the hidden part does nothing that a test can see, also beside a
//   part with a Provider link. From the row trigger and from the action, with false and with true, on both hosts and on every route, each step
//   succeeds and runs exactly the triggers of its NoUpdate control (_SameAsNoUpdate). The subform keeps its current line and the linked part keeps the
//   row of that line, whether they are shown or hidden. The asking part gives the text it was handed last, also when it is shown later
//   (_PartGivesLastText names the controls).
// Not measured: a host Update or SaveRecord beside the ask, an asking part that is linked itself, RunModal, OpenNew, a write in the subform.
// BC versions: 27, 28, 29

codeunit 87205 "HPV Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        State: Codeunit "HPV State";

    local procedure Initialize(Site: Integer; Call: Integer; ShowLines: Boolean; ShowDetail: Boolean)
    var
        Row: Record "ALT Universal";
        HostNo: Integer;
        LineNo: Integer;
    begin
        Row.DeleteAll();
        for HostNo := 1 to 2 do begin
            AddRow(HostNo, 0, false);
            for LineNo := 1 to 2 do begin
                AddRow(HostNo * 10 + LineNo, HostNo, false);
                AddRow(HostNo * 100 + LineNo, HostNo * 10 + LineNo, true);
            end;
        end;
        State.Set(Site, Call, ShowLines, ShowDetail);
    end;

    local procedure AddRow(EntryNo: Integer; Parent: Integer; Detail: Boolean)
    var
        Row: Record "ALT Universal";
    begin
        Row.Init();
        Row."Entry No." := EntryNo;
        Row."Integer Field" := Parent;
        Row."Boolean Field" := Detail;
        Row."Text Field" := 'R' + Format(EntryNo);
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
    local procedure TryOpenEditDoc(var Host: TestPage "HPV Document")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryOpenViewDoc(var Host: TestPage "HPV Document")
    begin
        Host.OpenView();
    end;

    [TryFunction]
    local procedure TryRunDoc(Row: Record "ALT Universal")
    begin
        Page.Run(Page::"HPV Document", Row);
    end;

    [TryFunction]
    local procedure TryGoToDoc(var Host: TestPage "HPV Document"; EntryNo: Integer; var Found: Boolean)
    var
        Row: Record "ALT Universal";
    begin
        Found := false;
        Row.Get(EntryNo);
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryNextLineDoc(var Host: TestPage "HPV Document"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.Lines.Next();
    end;

    [TryFunction]
    local procedure TryAskDoc(var Host: TestPage "HPV Document")
    begin
        Host.Ask.Invoke();
    end;

    [TryFunction]
    local procedure TryReadMessageDoc(var Host: TestPage "HPV Document"; var Value: Text)
    begin
        Value := '';
        Value := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryReadDetailDoc(var Host: TestPage "HPV Document"; var Value: Text)
    begin
        Value := '';
        Value := Host.Detail.DetailText.Value();
    end;

    [TryFunction]
    local procedure TryReadLineDoc(var Host: TestPage "HPV Document"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines.LineText.Value();
    end;

    [TryFunction]
    local procedure TryCloseDoc(var Host: TestPage "HPV Document")
    begin
        Host.Close();
    end;

    [TryFunction]
    local procedure TryOpenEditCard(var Host: TestPage "HPV Card")
    begin
        Host.OpenEdit();
    end;

    [TryFunction]
    local procedure TryOpenViewCard(var Host: TestPage "HPV Card")
    begin
        Host.OpenView();
    end;

    [TryFunction]
    local procedure TryRunCard(Row: Record "ALT Universal")
    begin
        Page.Run(Page::"HPV Card", Row);
    end;

    [TryFunction]
    local procedure TryGoToCard(var Host: TestPage "HPV Card"; EntryNo: Integer; var Found: Boolean)
    var
        Row: Record "ALT Universal";
    begin
        Found := false;
        Row.Get(EntryNo);
        Found := Host.GoToRecord(Row);
    end;

    [TryFunction]
    local procedure TryNextLineCard(var Host: TestPage "HPV Card"; var Found: Boolean)
    begin
        Found := false;
        Found := Host.Lines.Next();
    end;

    [TryFunction]
    local procedure TryAskCard(var Host: TestPage "HPV Card")
    begin
        Host.Ask.Invoke();
    end;

    [TryFunction]
    local procedure TryReadMessageCard(var Host: TestPage "HPV Card"; var Value: Text)
    begin
        Value := '';
        Value := Host.MessagePart.MsgText.Value();
    end;

    [TryFunction]
    local procedure TryReadDetailCard(var Host: TestPage "HPV Card"; var Value: Text)
    begin
        Value := '';
        Value := Host.Detail.DetailText.Value();
    end;

    [TryFunction]
    local procedure TryReadLineCard(var Host: TestPage "HPV Card"; var Value: Text)
    begin
        Value := '';
        Value := Host.Lines.LineText.Value();
    end;

    [TryFunction]
    local procedure TryCloseCard(var Host: TestPage "HPV Card")
    begin
        Host.Close();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_ExtProvider_DetailHidden_FromRowTrigger_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 1, true, false);
        Ok := TryOpenEditDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;Ps;Pu;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Pu;Hr;Ec;Ps;Pu;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_ExtProvider_DetailHidden_FromRowTrigger_UpdateFalse_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 1, true, false);
        Ok := TryOpenViewDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;Ps;Pu;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Pu;Hr;Ec;Ps;Pu;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_ExtProvider_DetailHidden_FromRowTrigger_UpdateTrue_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 2, true, false);
        Ok := TryOpenEditDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;Ps;Pu;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Pu;Hr;Ec;Ps;Pu;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_ExtProvider_DetailHidden_FromRowTrigger_UpdateTrue_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 2, true, false);
        Ok := TryOpenViewDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;Ps;Pu;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Pu;Hr;Ec;Ps;Pu;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part with a Provider link; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_ExtProvider_DetailHidden_FromRowTrigger_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 3, true, false);
        Ok := TryOpenEditDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;Ps;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Hr;Ec;Ps;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part with a Provider link; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_ExtProvider_DetailHidden_FromRowTrigger_NoUpdate_OpenView_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 3, true, false);
        Ok := TryOpenViewDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;Ps;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Hr;Ec;Ps;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_ExtProvider_DetailHidden_FromRowTrigger_UpdateFalseVariant_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 4, true, false);
        Ok := TryOpenEditDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;Ps;Pu;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Pu;Hr;Ec;Ps;Pu;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_ExtProvider_DetailHidden_FromRowTrigger_UpdateFalseVariant_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 4, true, false);
        Ok := TryOpenViewDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;Ps;Pu;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Pu;Hr;Ec;Ps;Pu;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden until the last move asks beside a hidden part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure ShownLater_ExtProvider_DetailHidden_FromRowTrigger_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 1, true, false);
        Ok := TryOpenEditDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        State.ShowMessageFromNow();
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message shown', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;Ps;Pu;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Pu;Hr;Ec;Ps;Pu;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('message shown', 'R1 []');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden until the last move asks beside a hidden part with a Provider link; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure ShownLater_ExtProvider_DetailHidden_FromRowTrigger_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 3, true, false);
        Ok := TryOpenEditDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        State.ShowMessageFromNow();
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message shown', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;Ps;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Hr;Ec;Ps;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('message shown', 'R1 []');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_ExtProvider_DetailHidden_FromAction_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 1, true, false);
        Ok := TryOpenEditDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_ExtProvider_DetailHidden_FromAction_UpdateFalse_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 1, true, false);
        Ok := TryOpenViewDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_ExtProvider_DetailHidden_FromAction_UpdateTrue_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 2, true, false);
        Ok := TryOpenEditDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_ExtProvider_DetailHidden_FromAction_UpdateTrue_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 2, true, false);
        Ok := TryOpenViewDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part with a Provider link; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_ExtProvider_DetailHidden_FromAction_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 3, true, false);
        Ok := TryOpenEditDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;Ps;End;Hr;Hr;Ec;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;Ps;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part with a Provider link; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_ExtProvider_DetailHidden_FromAction_NoUpdate_OpenView_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 3, true, false);
        Ok := TryOpenViewDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;Ps;End;Hr;Hr;Ec;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;Ps;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_ExtProvider_DetailHidden_FromAction_UpdateFalseVariant_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 4, true, false);
        Ok := TryOpenEditDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_ExtProvider_DetailHidden_FromAction_UpdateFalseVariant_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 4, true, false);
        Ok := TryOpenViewDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden until the last move asks beside a hidden part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure ShownLater_ExtProvider_DetailHidden_FromAction_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 1, true, false);
        Ok := TryOpenEditDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        State.ShowMessageFromNow();
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message shown', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('message shown', 'R2 []');
        Observer.Expect('ask 2', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden until the last move asks beside a hidden part with a Provider link; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure ShownLater_ExtProvider_DetailHidden_FromAction_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 3, true, false);
        Ok := TryOpenEditDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        State.ShowMessageFromNow();
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message shown', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;Ps;End;Hr;Hr;Ec;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('message shown', 'R2 []');
        Observer.Expect('ask 2', 'Hr;Act;Ps;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_ExtProvider_DetailHidden_FromRowTrigger_UpdateFalse_Trapped_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 1, true, false);
        Row.Get(1);
        Host.Trap();
        Ok := TryRunDoc(Row);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;Ps;Pu;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Pu;Hr;Ec;Ps;Pu;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Hr;Hr;Ec;Ps;Pu;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('to 1', 'Yes [Hr;Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part with a Provider link; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_ExtProvider_DetailHidden_FromRowTrigger_NoUpdate_Trapped_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 3, true, false);
        Row.Get(1);
        Host.Trap();
        Ok := TryRunDoc(Row);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;Ps;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Hr;Ec;Ps;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Hr;Hr;Ec;Ps;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('to 1', 'Yes [Hr;Hr;Ec;Ps;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_ExtProvider_DetailShown_FromRowTrigger_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 1, true, true);
        Ok := TryOpenEditDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;Ps;Pu;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Pu;Hr;Ec;Ps;Pu;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('detail', 'R202 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_ExtProvider_DetailShown_FromRowTrigger_UpdateFalse_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 1, true, true);
        Ok := TryOpenViewDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;Ps;Pu;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Pu;Hr;Ec;Ps;Pu;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('detail', 'R202 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_ExtProvider_DetailShown_FromRowTrigger_UpdateTrue_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 2, true, true);
        Ok := TryOpenEditDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;Ps;Pu;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Pu;Hr;Ec;Ps;Pu;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('detail', 'R202 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_ExtProvider_DetailShown_FromRowTrigger_UpdateTrue_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 2, true, true);
        Ok := TryOpenViewDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;Ps;Pu;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Pu;Hr;Ec;Ps;Pu;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('detail', 'R202 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part with a Provider link; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_ExtProvider_DetailShown_FromRowTrigger_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 3, true, true);
        Ok := TryOpenEditDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;Ps;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Hr;Ec;Ps;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('detail', 'R202 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part with a Provider link; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_ExtProvider_DetailShown_FromRowTrigger_NoUpdate_OpenView_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 3, true, true);
        Ok := TryOpenViewDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;Ps;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Hr;Ec;Ps;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('detail', 'R202 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_ExtProvider_DetailShown_FromRowTrigger_UpdateFalseVariant_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 4, true, true);
        Ok := TryOpenEditDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;Ps;Pu;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Pu;Hr;Ec;Ps;Pu;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('detail', 'R202 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_ExtProvider_DetailShown_FromRowTrigger_UpdateFalseVariant_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 4, true, true);
        Ok := TryOpenViewDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;Ps;Pu;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Pu;Hr;Ec;Ps;Pu;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('detail', 'R202 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden until the last move asks beside a shown part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure ShownLater_ExtProvider_DetailShown_FromRowTrigger_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 1, true, true);
        Ok := TryOpenEditDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        State.ShowMessageFromNow();
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message shown', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;Ps;Pu;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Pu;Hr;Ec;Ps;Pu;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('detail', 'R202 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('message shown', 'R1 []');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden until the last move asks beside a shown part with a Provider link; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure ShownLater_ExtProvider_DetailShown_FromRowTrigger_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 3, true, true);
        Ok := TryOpenEditDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        State.ShowMessageFromNow();
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message shown', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;Ps;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Hr;Ec;Ps;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('detail', 'R202 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('message shown', 'R1 []');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_ExtProvider_DetailShown_FromAction_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 1, true, true);
        Ok := TryOpenEditDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('detail', 'R202 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_ExtProvider_DetailShown_FromAction_UpdateFalse_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 1, true, true);
        Ok := TryOpenViewDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('detail', 'R202 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_ExtProvider_DetailShown_FromAction_UpdateTrue_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 2, true, true);
        Ok := TryOpenEditDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('detail', 'R202 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_ExtProvider_DetailShown_FromAction_UpdateTrue_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 2, true, true);
        Ok := TryOpenViewDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('detail', 'R202 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part with a Provider link; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_ExtProvider_DetailShown_FromAction_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 3, true, true);
        Ok := TryOpenEditDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;Ps;End;Hr;Hr;Ec;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('detail', 'R202 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;Ps;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part with a Provider link; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_ExtProvider_DetailShown_FromAction_NoUpdate_OpenView_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 3, true, true);
        Ok := TryOpenViewDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;Ps;End;Hr;Hr;Ec;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('detail', 'R202 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;Ps;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_ExtProvider_DetailShown_FromAction_UpdateFalseVariant_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 4, true, true);
        Ok := TryOpenEditDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('detail', 'R202 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_ExtProvider_DetailShown_FromAction_UpdateFalseVariant_OpenView_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 4, true, true);
        Ok := TryOpenViewDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('detail', 'R202 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden until the last move asks beside a shown part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure ShownLater_ExtProvider_DetailShown_FromAction_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 1, true, true);
        Ok := TryOpenEditDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        State.ShowMessageFromNow();
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message shown', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('detail', 'R202 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('message shown', 'R2 []');
        Observer.Expect('ask 2', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden until the last move asks beside a shown part with a Provider link; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure ShownLater_ExtProvider_DetailShown_FromAction_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 3, true, true);
        Ok := TryOpenEditDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        State.ShowMessageFromNow();
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message shown', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;Ps;End;Hr;Hr;Ec;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('detail', 'R202 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('message shown', 'R2 []');
        Observer.Expect('ask 2', 'Hr;Act;Ps;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_ExtProvider_DetailShown_FromRowTrigger_UpdateFalse_Trapped_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 1, true, true);
        Row.Get(1);
        Host.Trap();
        Ok := TryRunDoc(Row);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;Ps;Pu;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Pu;Hr;Ec;Ps;Pu;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Hr;Hr;Ec;Ps;Pu;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('detail', 'R202 []');
        Observer.Expect('to 1', 'Yes [Hr;Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part with a Provider link; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_ExtProvider_DetailShown_FromRowTrigger_NoUpdate_Trapped_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 3, true, true);
        Row.Get(1);
        Host.Trap();
        Ok := TryRunDoc(Row);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineDoc(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineDoc(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;Ps;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Hr;Ec;Ps;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Hr;Hr;Ec;Ps;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('detail', 'R202 []');
        Observer.Expect('to 1', 'Yes [Hr;Hr;Ec;Ps;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part whose Provider is hidden; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_ExtProvider_LinesHidden_FromRowTrigger_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 1, false, true);
        Ok := TryOpenEditDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;Ps;Pu;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Pu;Hr;Ec;Ps;Pu;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L21;L22;L21;L21;Lc21;D201;D201;Dc201;');
        Observer.Expect('detail', 'R201 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part whose Provider is hidden; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_ExtProvider_LinesHidden_FromRowTrigger_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 3, false, true);
        Ok := TryOpenEditDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;Ps;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Hr;Ec;Ps;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;L21;L22;L21;L21;Lc21;D201;D201;Dc201;');
        Observer.Expect('detail', 'R201 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part whose Provider is hidden; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_ExtProvider_LinesHidden_FromAction_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 1, false, true);
        Ok := TryOpenEditDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('ask', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;');
        Observer.Expect('detail', 'R201 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part whose Provider is hidden; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_ExtProvider_LinesHidden_FromAction_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 3, false, true);
        Ok := TryOpenEditDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailDoc(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('ask', 'Hr;Act;Ps;End;Hr;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;');
        Observer.Expect('detail', 'R201 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;Ps;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part whose Provider is hidden too; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_ExtProvider_BothHidden_FromRowTrigger_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 1, false, false);
        Ok := TryOpenEditDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;Ps;Pu;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Pu;Hr;Ec;Ps;Pu;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L21;L22;L21;L21;Lc21;D201;D201;Dc201;');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part whose Provider is hidden too; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_ExtProvider_BothHidden_FromRowTrigger_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 3, false, false);
        Ok := TryOpenEditDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;Ps;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Hr;Ec;Ps;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;L21;L22;L21;L21;Lc21;D201;D201;Dc201;');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part whose Provider is hidden too; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_ExtProvider_BothHidden_FromAction_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 1, false, false);
        Ok := TryOpenEditDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('ask', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part whose Provider is hidden too; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_ExtProvider_BothHidden_FromAction_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Document";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 3, false, false);
        Ok := TryOpenEditDoc(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToDoc(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryGoToDoc(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskDoc(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageDoc(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseDoc(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Eo;Dp;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('ask', 'Hr;Act;Ps;End;Hr;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;Ps;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_BaseProvider_DetailHidden_FromRowTrigger_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Card";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 1, true, false);
        Ok := TryOpenEditCard(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToCard(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineCard(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineCard(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToCard(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageCard(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseCard(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Hr;Ec;Ps;Pu;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Pu;Hr;Ec;Ps;Pu;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_BaseProvider_DetailHidden_FromRowTrigger_UpdateTrue_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Card";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 2, true, false);
        Ok := TryOpenEditCard(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToCard(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineCard(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineCard(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToCard(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageCard(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseCard(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Hr;Ec;Ps;Pu;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Pu;Hr;Ec;Ps;Pu;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part with a Provider link; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_BaseProvider_DetailHidden_FromRowTrigger_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Card";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 3, true, false);
        Ok := TryOpenEditCard(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToCard(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineCard(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineCard(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToCard(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageCard(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseCard(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Hr;Ec;Ps;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Hr;Ec;Ps;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_BaseProvider_DetailHidden_FromAction_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Card";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 1, true, false);
        Ok := TryOpenEditCard(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToCard(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineCard(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineCard(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToCard(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageCard(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseCard(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_BaseProvider_DetailHidden_FromAction_UpdateTrue_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Card";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 2, true, false);
        Ok := TryOpenEditCard(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToCard(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineCard(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineCard(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToCard(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageCard(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseCard(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part with a Provider link; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_BaseProvider_DetailHidden_FromAction_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Card";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 3, true, false);
        Ok := TryOpenEditCard(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToCard(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineCard(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineCard(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToCard(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageCard(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseCard(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;Ps;End;Hr;Hr;Ec;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;Ps;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_BaseProvider_DetailHidden_FromRowTrigger_UpdateFalse_Trapped_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "HPV Card";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 1, true, false);
        Row.Get(1);
        Host.Trap();
        Ok := TryRunCard(Row);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToCard(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineCard(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineCard(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToCard(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageCard(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseCard(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Hr;Ec;Ps;Pu;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Pu;Hr;Ec;Ps;Pu;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Hr;Hr;Ec;Ps;Pu;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('to 1', 'Yes [Hr;Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part with a Provider link; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_BaseProvider_DetailHidden_FromRowTrigger_NoUpdate_Trapped_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "HPV Card";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 3, true, false);
        Row.Get(1);
        Host.Trap();
        Ok := TryRunCard(Row);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToCard(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineCard(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineCard(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToCard(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageCard(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseCard(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Hr;Ec;Ps;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Hr;Ec;Ps;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Hr;Hr;Ec;Ps;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('to 1', 'Yes [Hr;Hr;Ec;Ps;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_BaseProvider_DetailShown_FromRowTrigger_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Card";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 1, true, true);
        Ok := TryOpenEditCard(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToCard(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineCard(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineCard(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadDetailCard(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToCard(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailCard(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageCard(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseCard(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Hr;Ec;Ps;Pu;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Pu;Hr;Ec;Ps;Pu;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('detail', 'R202 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_BaseProvider_DetailShown_FromRowTrigger_UpdateTrue_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Card";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 2, true, true);
        Ok := TryOpenEditCard(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToCard(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineCard(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineCard(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadDetailCard(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToCard(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailCard(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageCard(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseCard(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Hr;Ec;Ps;Pu;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Pu;Hr;Ec;Ps;Pu;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('detail', 'R202 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part with a Provider link; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_BaseProvider_DetailShown_FromRowTrigger_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Card";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 3, true, true);
        Ok := TryOpenEditCard(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToCard(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineCard(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineCard(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadDetailCard(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToCard(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailCard(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageCard(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseCard(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Hr;Ec;Ps;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Hr;Ec;Ps;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('detail', 'R202 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_BaseProvider_DetailShown_FromAction_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Card";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 1, true, true);
        Ok := TryOpenEditCard(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToCard(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineCard(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineCard(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadDetailCard(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToCard(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailCard(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageCard(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseCard(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('detail', 'R202 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_BaseProvider_DetailShown_FromAction_UpdateTrue_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Card";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 2, true, true);
        Ok := TryOpenEditCard(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToCard(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineCard(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineCard(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadDetailCard(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToCard(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailCard(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageCard(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseCard(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('detail', 'R202 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part with a Provider link; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_BaseProvider_DetailShown_FromAction_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Card";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 3, true, true);
        Ok := TryOpenEditCard(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToCard(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineCard(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineCard(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadDetailCard(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToCard(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailCard(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageCard(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseCard(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;Ps;End;Hr;Hr;Ec;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('detail', 'R202 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;Ps;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part with a Provider link; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_BaseProvider_DetailShown_FromRowTrigger_UpdateFalse_Trapped_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "HPV Card";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 1, true, true);
        Row.Get(1);
        Host.Trap();
        Ok := TryRunCard(Row);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToCard(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineCard(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineCard(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadDetailCard(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToCard(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailCard(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageCard(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseCard(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Hr;Ec;Ps;Pu;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Pu;Hr;Ec;Ps;Pu;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Hr;Hr;Ec;Ps;Pu;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('detail', 'R202 []');
        Observer.Expect('to 1', 'Yes [Hr;Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part with a Provider link; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_BaseProvider_DetailShown_FromRowTrigger_NoUpdate_Trapped_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "ALT Universal";
        Host: TestPage "HPV Card";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 3, true, true);
        Row.Get(1);
        Host.Trap();
        Ok := TryRunCard(Row);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToCard(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryNextLineCard(Host, Found);
        See(Observer, 'next line', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadLineCard(Host, Value);
        See(Observer, 'line', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadDetailCard(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToCard(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailCard(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageCard(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseCard(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Hr;Ec;Ps;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Hr;Ec;Ps;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('next line', 'Yes [L22;L22;Lc22;D202;D202;Dc202;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Hr;Hr;Ec;Ps;L22;L21;L22;L22;Lc22;D202;D202;Dc202;');
        Observer.Expect('line', 'R22 []');
        Observer.Expect('detail', 'R202 []');
        Observer.Expect('to 1', 'Yes [Hr;Hr;Ec;Ps;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part whose Provider is hidden; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_BaseProvider_LinesHidden_FromRowTrigger_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Card";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 1, false, true);
        Ok := TryOpenEditCard(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToCard(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadDetailCard(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToCard(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailCard(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageCard(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseCard(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Hr;Ec;Ps;Pu;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Pu;Hr;Ec;Ps;Pu;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L21;L22;L21;L21;Lc21;D201;D201;Dc201;');
        Observer.Expect('detail', 'R201 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part whose Provider is hidden; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_BaseProvider_LinesHidden_FromRowTrigger_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Card";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 3, false, true);
        Ok := TryOpenEditCard(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToCard(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadDetailCard(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToCard(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailCard(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageCard(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseCard(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Hr;Ec;Ps;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Hr;Ec;Ps;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;L21;L22;L21;L21;Lc21;D201;D201;Dc201;');
        Observer.Expect('detail', 'R201 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part whose Provider is hidden; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_BaseProvider_LinesHidden_FromAction_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Card";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 1, false, true);
        Ok := TryOpenEditCard(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToCard(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadDetailCard(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToCard(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailCard(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageCard(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseCard(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('ask', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;');
        Observer.Expect('detail', 'R201 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a shown part whose Provider is hidden; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_BaseProvider_LinesHidden_FromAction_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Card";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 3, false, true);
        Ok := TryOpenEditCard(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToCard(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryReadDetailCard(Host, Value);
        See(Observer, 'detail', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryGoToCard(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadDetailCard(Host, Value);
        See(Observer, 'detail 2', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryReadMessageCard(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseCard(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('ask', 'Hr;Act;Ps;End;Hr;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;');
        Observer.Expect('detail', 'R201 []');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;Ps;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('detail 2', 'R102 []');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part whose Provider is hidden too; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_BaseProvider_BothHidden_FromRowTrigger_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Card";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 1, false, false);
        Ok := TryOpenEditCard(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToCard(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryGoToCard(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageCard(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseCard(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Hr;Ec;Ps;Pu;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Pu;Hr;Ec;Ps;Pu;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L21;L22;L21;L21;Lc21;D201;D201;Dc201;');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;Pu;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part whose Provider is hidden too; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_BaseProvider_BothHidden_FromRowTrigger_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Card";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(1, 3, false, false);
        Ok := TryOpenEditCard(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToCard(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryGoToCard(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageCard(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseCard(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Hr;Ec;Ps;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Ps;Hr;Ec;Ps;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('ask', 'Hr;Act;End;Hr;Hr;Ec;Ps;L21;L22;L21;L21;Lc21;D201;D201;Dc201;');
        Observer.Expect('to 1', 'Yes [Hr;Ec;Ps;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;End;Hr;Hr;Ec;Ps;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part whose Provider is hidden too; its CurrPage.Update runs no trigger and moves no part more than the control without an Update
    [Test]
    procedure Hidden_BaseProvider_BothHidden_FromAction_UpdateFalse_OpenEdit_SameAsNoUpdate()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Card";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 1, false, false);
        Ok := TryOpenEditCard(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToCard(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryGoToCard(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageCard(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseCard(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('ask', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;Ps;Pu;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    // CLAIM: a part without a source table that is hidden and never shown asks beside a hidden part whose Provider is hidden too; without an Update every step succeeds and the part gives the last text it was handed
    [Test]
    procedure Hidden_BaseProvider_BothHidden_FromAction_NoUpdate_OpenEdit_PartGivesLastText()
    var
        Observer: Codeunit "Probe Observer";
        Host: TestPage "HPV Card";
        Value: Text;
        Found: Boolean;
        Ok: Boolean;
    begin
        Initialize(2, 3, false, false);
        Ok := TryOpenEditCard(Host);
        See(Observer, 'open', Ok, State.Take());
        Ok := TryGoToCard(Host, 2, Found);
        See(Observer, 'to 2', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask', Ok, State.Take());
        Ok := TryGoToCard(Host, 1, Found);
        See(Observer, 'to 1', Ok, Format(Found) + ' [' + State.Take() + ']');
        Ok := TryAskCard(Host);
        See(Observer, 'ask 2', Ok, State.Take());
        Ok := TryReadMessageCard(Host, Value);
        See(Observer, 'message', Ok, Value + ' [' + State.Take() + ']');
        Ok := TryCloseCard(Host);
        See(Observer, 'close', Ok, State.Take());
        Observer.Expect('open', 'Ho;Hr;Ec;L11;L12;L11;L11;Lc11;D101;D101;Dc101;');
        Observer.Expect('to 2', 'Yes [Hr;Ec;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;]');
        Observer.Expect('ask', 'Hr;Act;Ps;End;Hr;Hr;Ec;L21;L22;L21;L21;Lc21;D201;D201;Dc201;');
        Observer.Expect('to 1', 'Yes [Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;]');
        Observer.Expect('ask 2', 'Hr;Act;Ps;End;Hr;Hr;Ec;L12;L11;L12;L12;Lc12;D102;D102;Dc102;');
        Observer.Expect('message', 'R1 []');
        Observer.Expect('close', '');
        Observer.Verify();
    end;
}
