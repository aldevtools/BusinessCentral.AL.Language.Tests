// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testing-application
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/codeunit/codeunit-run-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (AL Runner: Message / Confirm / StrMenu inside a guarded Codeunit.Run in a test codeunit's OnRun). Written against BC 29.0,
// observed first in a standalone app on BC 27.5, 28.5 and 29.0 (all 30 observations read the same on the three) and then in the corpus
// app on 29.0. DiscoveryOnRun.al (codeunits "LT DO Msg" / "LT DO Confirm") asserts only that such an OnRun reaches its end; this file
// pins what the guarded Codeunit.Run sees.
//
// Facts in plain words:
//   - A Message, Confirm or StrMenu with no handler, inside Codeunit.Run, raises an error in the called codeunit: the guarded
//     Run returns false, GetLastErrorText is 'Unhandled UI: <kind> <text>' ('Unhandled UI: Message M text', 'Unhandled UI: Confirm C question?',
//     'Unhandled UI: StrMenu One,Two' - the StrMenu options only, not the instruction) and GetLastErrorCode is MissingUIHandler.
//     GetLastErrorCallStack is not empty. The called codeunit stops at the call: the code after it does not run, and the answer
//     variable of Confirm / StrMenu is never assigned (no default answer: the default argument of Confirm does not matter).
//   - The same text and code come out in the test codeunit's OnRun ("OnRun_*_Guarded": the log row written by OnRun reads the same
//     for every run of that OnRun), in a test method without handler (guarded and unguarded; asserterror catches it) and for a direct
//     Message / Confirm / StrMenu in a test method (asserterror).
//   - Message then Error in the called codeunit: the Message raises first, so the text is the Message's and the Error is never reached.
//     With a MessageHandler bound in a test method the Message is handled and the Error then raises: Run false, text 'E after', code Dialog.
//   - Control: an Error alone gives the plain text and code Dialog (not MissingUIHandler), also in OnRun.
//   - With handlers (test methods): Run returns true, no error; the handler sees the text ('M text', 'C question?', 'One,Two' with the
//     instruction 'Instr'); the called codeunit gets the handler's reply (Confirm Yes or No, StrMenu 2), and the Confirm default does not change it.
//
// Local facts, NOT asserted here (a test codeunit gets no result on the Linux legs and cannot hold them): an OnRun that runs the same
// codeunits with a plain Codeunit.Run (the result not used) and no handler fails in the suite fill; the codeunit is missing from the
// suite and the other codeunits run normally (measured with a standalone app on 27.5, 28.5 and 29.0).
// The number of OnRun runs that write a row is a harness reading (suite fill plus run, see DiscoveryOnRun.al) and is not asserted; the
// test asserts that OnRun ran and that all its rows are equal.
// Not measured: the TestRunnerHub route, Page.Run / Hyperlink in this shape.
// Object ids 76530, 76532-76535, 76538-76543, 76550 and 76756-76759 (free on master and on every open pull request head on 2026-12-10).
// BC versions: 27.5, 28.5, 29.0

table 76756 "LT UU Log"
{
    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; Source; Text[30]) { }
        field(3; Info; Text[250]) { }
    }
    keys { key(PK; "Entry No.") { Clustered = true; } }
}

// singleinstance-shared-on-purpose: the probe asks what a called codeunit did before and after an unhandled UI call; every test codeunit of this file clears it first and reads it after its own Codeunit.Run.
codeunit 76530 "LT UU SI"
{
    SingleInstance = true;

    procedure Reset()
    begin
        Marks := '';
        Answer := '';
    end;

    procedure Mark(M: Text)
    begin
        Marks += M + ';';
    end;

    procedure SetAnswer(A: Text)
    begin
        Answer := A;
    end;

    procedure GetMarks(): Text
    begin
        exit(Marks);
    end;

    procedure GetAnswer(): Text
    begin
        exit(Answer);
    end;

    var
        Marks: Text;
        Answer: Text;
}

codeunit 76757 "LT UU Msg"
{
    trigger OnRun()
    var
        SI: Codeunit "LT UU SI";
    begin
        SI.Mark('before');
        Message('M text');
        SI.Mark('after');
    end;
}

codeunit 76532 "LT UU Confirm True"
{
    trigger OnRun()
    var
        SI: Codeunit "LT UU SI";
        A: Boolean;
    begin
        SI.Mark('before');
        A := Confirm('C question?', true);
        SI.SetAnswer(Format(A));
        SI.Mark('after');
    end;
}

codeunit 76533 "LT UU Confirm False"
{
    trigger OnRun()
    var
        SI: Codeunit "LT UU SI";
        A: Boolean;
    begin
        SI.Mark('before');
        A := Confirm('C question?', false);
        SI.SetAnswer(Format(A));
        SI.Mark('after');
    end;
}

codeunit 76534 "LT UU StrMenu"
{
    trigger OnRun()
    var
        SI: Codeunit "LT UU SI";
        N: Integer;
    begin
        SI.Mark('before');
        N := StrMenu('One,Two', 2, 'Instr');
        SI.SetAnswer(Format(N));
        SI.Mark('after');
    end;
}

codeunit 76535 "LT UU Msg Then Error"
{
    trigger OnRun()
    var
        SI: Codeunit "LT UU SI";
    begin
        SI.Mark('before');
        Message('M text');
        SI.Mark('between');
        Error('E after');
    end;
}

codeunit 76758 "LT UU Error Only"
{
    trigger OnRun()
    var
        SI: Codeunit "LT UU SI";
    begin
        SI.Mark('before');
        Error('E only');
    end;
}

codeunit 76759 "LT UU Log Helper"
{
    procedure Add(P: Text; Info: Text)
    var
        Log: Record "LT UU Log";
    begin
        Log.Init();
        Log.Source := CopyStr(P, 1, 30);
        Log.Info := CopyStr(Info, 1, 250);
        Log.Insert();
    end;

    procedure Report(P: Text; Ok: Boolean)
    var
        SI: Codeunit "LT UU SI";
        HasStack: Text;
    begin
        if GetLastErrorCallStack() <> '' then
            HasStack := 'yes'
        else
            HasStack := 'no';
        Add(P, StrSubstNo('ok=%1 text=%2 code=%3 stack=%4 marks=%5 answer=%6', Ok, GetLastErrorText(), GetLastErrorCode(), HasStack, SI.GetMarks(), SI.GetAnswer()));
    end;

    // OnRun runs once in the suite fill and once in the run on some routes; the number of rows is a harness reading and is not
    // observed. Observed: that OnRun ran at all, and that every row of the cell reads the same.
    procedure Dump(P: Text; var Observer: Codeunit "Probe Observer")
    var
        Log: Record "LT UU Log";
        First: Text;
        Same: Boolean;
    begin
        Log.SetRange(Source, P);
        Observer.Observe('ran', Format(not Log.IsEmpty()));
        Same := true;
        if Log.FindSet() then begin
            First := Log.Info;
            repeat
                if Log.Info <> First then
                    Same := false;
            until Log.Next() = 0;
        end;
        Observer.Observe('rows_equal', Format(Same));
        Observer.Observe('row', First);
    end;
}

codeunit 76538 "LT UU OR Msg"
{
    Subtype = Test;

    trigger OnRun()
    var
        H: Codeunit "LT UU Log Helper";
        SI: Codeunit "LT UU SI";
        Try: Codeunit "LT UU Msg";
        Ok: Boolean;
    begin
        SI.Reset();
        ClearLastError();
        Ok := Try.Run();
        H.Report('G', Ok);
        Commit();
    end;

    [Test]
    procedure OnRun_Msg_Guarded()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT UU Log Helper";
    begin
        H.Dump('G', Observer);
        Observer.Expect('ran', 'Yes');
        Observer.Expect('rows_equal', 'Yes');
        Observer.Expect('row', 'ok=No text=Unhandled UI: Message M text code=MissingUIHandler stack=yes marks=before; answer=');
        Observer.Verify();
    end;
}

codeunit 76539 "LT UU OR ConfirmTrue"
{
    Subtype = Test;

    trigger OnRun()
    var
        H: Codeunit "LT UU Log Helper";
        SI: Codeunit "LT UU SI";
        Try: Codeunit "LT UU Confirm True";
        Ok: Boolean;
    begin
        SI.Reset();
        ClearLastError();
        Ok := Try.Run();
        H.Report('H', Ok);
        Commit();
    end;

    [Test]
    procedure OnRun_ConfirmTrue_Guarded()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT UU Log Helper";
    begin
        H.Dump('H', Observer);
        Observer.Expect('ran', 'Yes');
        Observer.Expect('rows_equal', 'Yes');
        Observer.Expect('row', 'ok=No text=Unhandled UI: Confirm C question? code=MissingUIHandler stack=yes marks=before; answer=');
        Observer.Verify();
    end;
}

codeunit 76540 "LT UU OR ConfirmFalse"
{
    Subtype = Test;

    trigger OnRun()
    var
        H: Codeunit "LT UU Log Helper";
        SI: Codeunit "LT UU SI";
        Try: Codeunit "LT UU Confirm False";
        Ok: Boolean;
    begin
        SI.Reset();
        ClearLastError();
        Ok := Try.Run();
        H.Report('H2', Ok);
        Commit();
    end;

    [Test]
    procedure OnRun_ConfirmFalse_Guarded()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT UU Log Helper";
    begin
        H.Dump('H2', Observer);
        Observer.Expect('ran', 'Yes');
        Observer.Expect('rows_equal', 'Yes');
        Observer.Expect('row', 'ok=No text=Unhandled UI: Confirm C question? code=MissingUIHandler stack=yes marks=before; answer=');
        Observer.Verify();
    end;
}

codeunit 76541 "LT UU OR StrMenu"
{
    Subtype = Test;

    trigger OnRun()
    var
        H: Codeunit "LT UU Log Helper";
        SI: Codeunit "LT UU SI";
        Try: Codeunit "LT UU StrMenu";
        Ok: Boolean;
    begin
        SI.Reset();
        ClearLastError();
        Ok := Try.Run();
        H.Report('I', Ok);
        Commit();
    end;

    [Test]
    procedure OnRun_StrMenu_Guarded()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT UU Log Helper";
    begin
        H.Dump('I', Observer);
        Observer.Expect('ran', 'Yes');
        Observer.Expect('rows_equal', 'Yes');
        Observer.Expect('row', 'ok=No text=Unhandled UI: StrMenu One,Two code=MissingUIHandler stack=yes marks=before; answer=');
        Observer.Verify();
    end;
}

codeunit 76542 "LT UU OR MsgThenError"
{
    Subtype = Test;

    trigger OnRun()
    var
        H: Codeunit "LT UU Log Helper";
        SI: Codeunit "LT UU SI";
        Try: Codeunit "LT UU Msg Then Error";
        Ok: Boolean;
    begin
        SI.Reset();
        ClearLastError();
        Ok := Try.Run();
        H.Report('J', Ok);
        Commit();
    end;

    [Test]
    procedure OnRun_MsgThenError_Guarded()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT UU Log Helper";
    begin
        H.Dump('J', Observer);
        Observer.Expect('ran', 'Yes');
        Observer.Expect('rows_equal', 'Yes');
        Observer.Expect('row', 'ok=No text=Unhandled UI: Message M text code=MissingUIHandler stack=yes marks=before; answer=');
        Observer.Verify();
    end;
}

codeunit 76543 "LT UU OR ErrorOnly"
{
    Subtype = Test;

    trigger OnRun()
    var
        H: Codeunit "LT UU Log Helper";
        SI: Codeunit "LT UU SI";
        Try: Codeunit "LT UU Error Only";
        Ok: Boolean;
    begin
        SI.Reset();
        ClearLastError();
        Ok := Try.Run();
        H.Report('E', Ok);
        Commit();
    end;

    [Test]
    procedure OnRun_ErrorOnly_Guarded()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT UU Log Helper";
    begin
        H.Dump('E', Observer);
        Observer.Expect('ran', 'Yes');
        Observer.Expect('rows_equal', 'Yes');
        Observer.Expect('row', 'ok=No text=E only code=Dialog stack=yes marks=before; answer=');
        Observer.Verify();
    end;
}

codeunit 76550 "LT UU Controls"
{
    Subtype = Test;

    [Test]
    procedure Direct_Msg_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        SI: Codeunit "LT UU SI";
        Ok: Boolean;
        A: Boolean;
        N: Integer;
    begin
        SI.Reset();
        ClearLastError();
        asserterror Message('direct text');
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Unhandled UI: Message direct text');
        Observer.Expect('err|code', 'MissingUIHandler');
        Observer.Verify();
    end;

    [Test]
    procedure Direct_Confirm_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        SI: Codeunit "LT UU SI";
        Ok: Boolean;
        A: Boolean;
        N: Integer;
    begin
        SI.Reset();
        ClearLastError();
        asserterror A := Confirm('direct q?', true);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Unhandled UI: Confirm direct q?');
        Observer.Expect('err|code', 'MissingUIHandler');
        Observer.Verify();
    end;

    [Test]
    procedure Direct_ConfirmF_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        SI: Codeunit "LT UU SI";
        Ok: Boolean;
        A: Boolean;
        N: Integer;
    begin
        SI.Reset();
        ClearLastError();
        asserterror A := Confirm('direct q?', false);
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Unhandled UI: Confirm direct q?');
        Observer.Expect('err|code', 'MissingUIHandler');
        Observer.Verify();
    end;

    [Test]
    procedure Direct_StrMenu_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        SI: Codeunit "LT UU SI";
        Ok: Boolean;
        A: Boolean;
        N: Integer;
    begin
        SI.Reset();
        ClearLastError();
        asserterror N := StrMenu('One,Two', 2, 'Instr');
        Observer.ObserveError('err');
        Observer.Expect('err|text', 'Unhandled UI: StrMenu One,Two');
        Observer.Expect('err|code', 'MissingUIHandler');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MsgH')]
    procedure Direct_Msg_Handler()
    var
        Observer: Codeunit "Probe Observer";
        SI: Codeunit "LT UU SI";
        Ok: Boolean;
        A: Boolean;
        N: Integer;
    begin
        SI.Reset();
        Message('direct text');
        Observer.Observe('seen', SI.GetAnswer());
        Observer.Expect('seen', 'msg:direct text');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ConfYes')]
    procedure Direct_Confirm_HandlerYes()
    var
        Observer: Codeunit "Probe Observer";
        SI: Codeunit "LT UU SI";
        Ok: Boolean;
        A: Boolean;
        N: Integer;
    begin
        SI.Reset();
        A := Confirm('direct q?', false);
        Observer.Observe('a', Format(A));
        Observer.Observe('seen', SI.GetAnswer());
        Observer.Expect('a', 'Yes');
        Observer.Expect('seen', 'q:direct q?');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ConfNo')]
    procedure Direct_Confirm_HandlerNo()
    var
        Observer: Codeunit "Probe Observer";
        SI: Codeunit "LT UU SI";
        Ok: Boolean;
        A: Boolean;
        N: Integer;
    begin
        SI.Reset();
        A := Confirm('direct q?', true);
        Observer.Observe('a', Format(A));
        Observer.Observe('seen', SI.GetAnswer());
        Observer.Expect('a', 'No');
        Observer.Expect('seen', 'q:direct q?');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MenuH')]
    procedure Direct_StrMenu_Handler()
    var
        Observer: Codeunit "Probe Observer";
        SI: Codeunit "LT UU SI";
        Ok: Boolean;
        A: Boolean;
        N: Integer;
    begin
        SI.Reset();
        N := StrMenu('One,Two', 1, 'Instr');
        Observer.Observe('n', Format(N));
        Observer.Observe('seen', SI.GetAnswer());
        Observer.Expect('n', '2');
        Observer.Expect('seen', 'o:One,Two|i:Instr');
        Observer.Verify();
    end;

    [Test]
    procedure Guarded_Msg_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        SI: Codeunit "LT UU SI";
        Ok: Boolean;
        A: Boolean;
        N: Integer;
    begin
        SI.Reset();
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"LT UU Msg");
        Observer.Observe('ok', Format(Ok));
        Observer.ObserveError('err');
        Observer.Observe('marks', SI.GetMarks());
        Observer.Observe('answer', SI.GetAnswer());
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'Unhandled UI: Message M text');
        Observer.Expect('err|code', 'MissingUIHandler');
        Observer.Expect('marks', 'before;');
        Observer.Expect('answer', '');
        Observer.Verify();
    end;

    [Test]
    procedure Guarded_ConfirmTrue_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        SI: Codeunit "LT UU SI";
        Ok: Boolean;
        A: Boolean;
        N: Integer;
    begin
        SI.Reset();
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"LT UU Confirm True");
        Observer.Observe('ok', Format(Ok));
        Observer.ObserveError('err');
        Observer.Observe('marks', SI.GetMarks());
        Observer.Observe('answer', SI.GetAnswer());
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'Unhandled UI: Confirm C question?');
        Observer.Expect('err|code', 'MissingUIHandler');
        Observer.Expect('marks', 'before;');
        Observer.Expect('answer', '');
        Observer.Verify();
    end;

    [Test]
    procedure Guarded_ConfirmFalse_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        SI: Codeunit "LT UU SI";
        Ok: Boolean;
        A: Boolean;
        N: Integer;
    begin
        SI.Reset();
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"LT UU Confirm False");
        Observer.Observe('ok', Format(Ok));
        Observer.ObserveError('err');
        Observer.Observe('marks', SI.GetMarks());
        Observer.Observe('answer', SI.GetAnswer());
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'Unhandled UI: Confirm C question?');
        Observer.Expect('err|code', 'MissingUIHandler');
        Observer.Expect('marks', 'before;');
        Observer.Expect('answer', '');
        Observer.Verify();
    end;

    [Test]
    procedure Guarded_StrMenu_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        SI: Codeunit "LT UU SI";
        Ok: Boolean;
        A: Boolean;
        N: Integer;
    begin
        SI.Reset();
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"LT UU StrMenu");
        Observer.Observe('ok', Format(Ok));
        Observer.ObserveError('err');
        Observer.Observe('marks', SI.GetMarks());
        Observer.Observe('answer', SI.GetAnswer());
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'Unhandled UI: StrMenu One,Two');
        Observer.Expect('err|code', 'MissingUIHandler');
        Observer.Expect('marks', 'before;');
        Observer.Expect('answer', '');
        Observer.Verify();
    end;

    [Test]
    procedure Guarded_MsgThenError_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        SI: Codeunit "LT UU SI";
        Ok: Boolean;
        A: Boolean;
        N: Integer;
    begin
        SI.Reset();
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"LT UU Msg Then Error");
        Observer.Observe('ok', Format(Ok));
        Observer.ObserveError('err');
        Observer.Observe('marks', SI.GetMarks());
        Observer.Observe('answer', SI.GetAnswer());
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'Unhandled UI: Message M text');
        Observer.Expect('err|code', 'MissingUIHandler');
        Observer.Expect('marks', 'before;');
        Observer.Expect('answer', '');
        Observer.Verify();
    end;

    [Test]
    procedure Guarded_ErrorOnly_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        SI: Codeunit "LT UU SI";
        Ok: Boolean;
        A: Boolean;
        N: Integer;
    begin
        SI.Reset();
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"LT UU Error Only");
        Observer.Observe('ok', Format(Ok));
        Observer.ObserveError('err');
        Observer.Observe('marks', SI.GetMarks());
        Observer.Observe('answer', SI.GetAnswer());
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'E only');
        Observer.Expect('err|code', 'Dialog');
        Observer.Expect('marks', 'before;');
        Observer.Expect('answer', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MsgH')]
    procedure Guarded_Msg_Handler()
    var
        Observer: Codeunit "Probe Observer";
        SI: Codeunit "LT UU SI";
        Ok: Boolean;
        A: Boolean;
        N: Integer;
    begin
        SI.Reset();
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"LT UU Msg");
        Observer.Observe('ok', Format(Ok));
        Observer.ObserveError('err');
        Observer.Observe('marks', SI.GetMarks());
        Observer.Observe('answer', SI.GetAnswer());
        Observer.Expect('ok', 'Yes');
        Observer.Expect('err|text', '');
        Observer.Expect('err|code', '');
        Observer.Expect('marks', 'before;after;');
        Observer.Expect('answer', 'msg:M text');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ConfYes')]
    procedure Guarded_ConfirmTrue_Handler()
    var
        Observer: Codeunit "Probe Observer";
        SI: Codeunit "LT UU SI";
        Ok: Boolean;
        A: Boolean;
        N: Integer;
    begin
        SI.Reset();
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"LT UU Confirm True");
        Observer.Observe('ok', Format(Ok));
        Observer.ObserveError('err');
        Observer.Observe('marks', SI.GetMarks());
        Observer.Observe('answer', SI.GetAnswer());
        Observer.Expect('ok', 'Yes');
        Observer.Expect('err|text', '');
        Observer.Expect('err|code', '');
        Observer.Expect('marks', 'before;after;');
        Observer.Expect('answer', 'Yes');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ConfNo')]
    procedure Guarded_ConfirmFalse_Handler()
    var
        Observer: Codeunit "Probe Observer";
        SI: Codeunit "LT UU SI";
        Ok: Boolean;
        A: Boolean;
        N: Integer;
    begin
        SI.Reset();
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"LT UU Confirm False");
        Observer.Observe('ok', Format(Ok));
        Observer.ObserveError('err');
        Observer.Observe('marks', SI.GetMarks());
        Observer.Observe('answer', SI.GetAnswer());
        Observer.Expect('ok', 'Yes');
        Observer.Expect('err|text', '');
        Observer.Expect('err|code', '');
        Observer.Expect('marks', 'before;after;');
        Observer.Expect('answer', 'No');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MenuH')]
    procedure Guarded_StrMenu_Handler()
    var
        Observer: Codeunit "Probe Observer";
        SI: Codeunit "LT UU SI";
        Ok: Boolean;
        A: Boolean;
        N: Integer;
    begin
        SI.Reset();
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"LT UU StrMenu");
        Observer.Observe('ok', Format(Ok));
        Observer.ObserveError('err');
        Observer.Observe('marks', SI.GetMarks());
        Observer.Observe('answer', SI.GetAnswer());
        Observer.Expect('ok', 'Yes');
        Observer.Expect('err|text', '');
        Observer.Expect('err|code', '');
        Observer.Expect('marks', 'before;after;');
        Observer.Expect('answer', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MsgH')]
    procedure Guarded_MsgThenError_Handler()
    var
        Observer: Codeunit "Probe Observer";
        SI: Codeunit "LT UU SI";
        Ok: Boolean;
        A: Boolean;
        N: Integer;
    begin
        SI.Reset();
        ClearLastError();
        Ok := Codeunit.Run(Codeunit::"LT UU Msg Then Error");
        Observer.Observe('ok', Format(Ok));
        Observer.ObserveError('err');
        Observer.Observe('marks', SI.GetMarks());
        Observer.Observe('answer', SI.GetAnswer());
        Observer.Expect('ok', 'No');
        Observer.Expect('err|text', 'E after');
        Observer.Expect('err|code', 'Dialog');
        Observer.Expect('marks', 'before;between;');
        Observer.Expect('answer', 'msg:M text');
        Observer.Verify();
    end;

    [Test]
    procedure Unguarded_Msg_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        SI: Codeunit "LT UU SI";
        Ok: Boolean;
        A: Boolean;
        N: Integer;
    begin
        SI.Reset();
        ClearLastError();
        asserterror Codeunit.Run(Codeunit::"LT UU Msg");
        Observer.ObserveError('err');
        Observer.Observe('marks', SI.GetMarks());
        Observer.Expect('err|text', 'Unhandled UI: Message M text');
        Observer.Expect('err|code', 'MissingUIHandler');
        Observer.Expect('marks', 'before;');
        Observer.Verify();
    end;

    [Test]
    procedure Unguarded_ConfirmTrue_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        SI: Codeunit "LT UU SI";
        Ok: Boolean;
        A: Boolean;
        N: Integer;
    begin
        SI.Reset();
        ClearLastError();
        asserterror Codeunit.Run(Codeunit::"LT UU Confirm True");
        Observer.ObserveError('err');
        Observer.Observe('marks', SI.GetMarks());
        Observer.Expect('err|text', 'Unhandled UI: Confirm C question?');
        Observer.Expect('err|code', 'MissingUIHandler');
        Observer.Expect('marks', 'before;');
        Observer.Verify();
    end;

    [Test]
    procedure Unguarded_StrMenu_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        SI: Codeunit "LT UU SI";
        Ok: Boolean;
        A: Boolean;
        N: Integer;
    begin
        SI.Reset();
        ClearLastError();
        asserterror Codeunit.Run(Codeunit::"LT UU StrMenu");
        Observer.ObserveError('err');
        Observer.Observe('marks', SI.GetMarks());
        Observer.Expect('err|text', 'Unhandled UI: StrMenu One,Two');
        Observer.Expect('err|code', 'MissingUIHandler');
        Observer.Expect('marks', 'before;');
        Observer.Verify();
    end;

    [Test]
    procedure Unguarded_MsgThenError_NoHandler()
    var
        Observer: Codeunit "Probe Observer";
        SI: Codeunit "LT UU SI";
        Ok: Boolean;
        A: Boolean;
        N: Integer;
    begin
        SI.Reset();
        ClearLastError();
        asserterror Codeunit.Run(Codeunit::"LT UU Msg Then Error");
        Observer.ObserveError('err');
        Observer.Observe('marks', SI.GetMarks());
        Observer.Expect('err|text', 'Unhandled UI: Message M text');
        Observer.Expect('err|code', 'MissingUIHandler');
        Observer.Expect('marks', 'before;');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('MsgH')]
    procedure Unguarded_Msg_Handler()
    var
        Observer: Codeunit "Probe Observer";
        SI: Codeunit "LT UU SI";
        Ok: Boolean;
        A: Boolean;
        N: Integer;
    begin
        SI.Reset();
        Codeunit.Run(Codeunit::"LT UU Msg");
        Observer.Observe('marks', SI.GetMarks());
        Observer.Expect('marks', 'before;after;');
        Observer.Verify();
    end;

    [MessageHandler]
    procedure MsgH(Msg: Text[1024])
    var
        SI: Codeunit "LT UU SI";
    begin
        SI.SetAnswer('msg:' + Msg);
    end;

    [ConfirmHandler]
    procedure ConfYes(Q: Text[1024]; var Reply: Boolean)
    var
        SI: Codeunit "LT UU SI";
    begin
        SI.SetAnswer('q:' + Q);
        Reply := true;
    end;

    [ConfirmHandler]
    procedure ConfNo(Q: Text[1024]; var Reply: Boolean)
    var
        SI: Codeunit "LT UU SI";
    begin
        SI.SetAnswer('q:' + Q);
        Reply := false;
    end;

    [StrMenuHandler]
    procedure MenuH(Options: Text[1024]; var Choice: Integer; Instruction: Text[1024])
    var
        SI: Codeunit "LT UU SI";
    begin
        SI.SetAnswer('o:' + Options + '|i:' + Instruction);
        Choice := 2;
    end;
}
