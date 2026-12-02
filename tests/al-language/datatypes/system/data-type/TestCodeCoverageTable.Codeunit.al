// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-codecoveragelog-method
// Scope: in-scope
// Fixtures used: none (the Code Coverage table 2000000049 is a platform virtual table)
// Note: the companion to codeunit 60339 "Test Code Coverage Start Stop", which pins the
//       single-session state transitions. This codeunit pins two things 60339 does not:
//       the multi-session spelling CODECOVERAGELOG(TRUE, TRUE), and what the Code Coverage
//       table holds once recording stops.
//
//       Written for AlRunner#4468, where the runner started recording for the first time
//       and began serving the three code-coverage virtual tables through the platform's own
//       providers. The line-rows arm is the one a runner can only pass by projecting real AL
//       source; the DeleteAll arm is the one it must pass WITHOUT source, which is what makes
//       the pair discriminating.
// BC versions: 24+

codeunit 60341 "Test Code Coverage Table"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Initialize()
    var
        CodeCoverage: Record "Code Coverage";
    begin
        CodeCoverageLog(false, false);
        CodeCoverageLog(false, true);
        CodeCoverage.DeleteAll();
    end;

    local procedure DoubleIfAboveOne(Value: Integer): Integer
    begin
        if Value > 1 then
            exit(Value * 2);
        exit(Value);
    end;

    [Test]
    procedure CodeCoverageLog_MultiSession_StartThenQuery_ReportsRecording()
    begin
        Initialize();

        // [WHEN] multi-session recording is started
        // [THEN] the call reports back the requested state
        Assert.IsTrue(CodeCoverageLog(true, true), 'CODECOVERAGELOG(TRUE, TRUE) must return the requested state, TRUE.');

        // [THEN] and the query form reports that the session is recording
        Assert.IsTrue(CodeCoverageLog(), 'CODECOVERAGELOG() must answer true once multi-session recording has started.');

        // [THEN] stopping it returns the session to not-recording
        Assert.IsFalse(CodeCoverageLog(false, true), 'CODECOVERAGELOG(FALSE, TRUE) must return the requested state, FALSE.');
        Assert.IsFalse(CodeCoverageLog(), 'CODECOVERAGELOG() must answer false once multi-session recording has stopped.');
    end;

    [Test]
    procedure CodeCoverage_AfterRecording_HasHitLineForCoveredCodeunit()
    var
        CodeCoverage: Record "Code Coverage";
    begin
        Initialize();

        // [GIVEN] a procedure of this codeunit ran while recording
        CodeCoverageLog(true, false);
        Assert.AreEqual(6, DoubleIfAboveOne(3), 'the recorded procedure must run.');
        CodeCoverageLog(false, false);

        // [THEN] the Code Coverage table holds a code line of this codeunit that was hit
        CodeCoverage.SetRange("Object Type", CodeCoverage."Object Type"::Codeunit);
        CodeCoverage.SetRange("Object ID", Codeunit::"Test Code Coverage Table");
        CodeCoverage.SetRange("Line Type", CodeCoverage."Line Type"::Code);
        CodeCoverage.SetFilter("No. of Hits", '>0');
        Assert.IsFalse(CodeCoverage.IsEmpty(), 'recording must leave a hit code line for the codeunit that ran.');
    end;

    // The line rows are numbered by the object's source text, so a row's "Line No." is a line
    // of THIS file. DoubleIfAboveOne sits at lines 33-38; if it moves, move these numbers with it.
    [Test]
    procedure CodeCoverage_AfterRecording_LineRowsFollowTheSource()
    var
        CodeCoverage: Record "Code Coverage";
    begin
        Initialize();

        // [GIVEN] DoubleIfAboveOne(3) ran while recording: line 36 runs, line 37 does not
        CodeCoverageLog(true, false);
        Assert.AreEqual(6, DoubleIfAboveOne(3), 'the recorded procedure must run.');
        CodeCoverageLog(false, false);

        // [THEN] the procedure's declaration line is its Trigger/Function row
        Assert.IsTrue(CodeCoverage.Get(CodeCoverage."Object Type"::Codeunit, Codeunit::"Test Code Coverage Table", 33),
            'line 33, the declaration of DoubleIfAboveOne, must have a row.');
        Assert.AreEqual(Format(CodeCoverage."Line Type"::"Trigger/Function"), Format(CodeCoverage."Line Type"),
            'line 33 must be the Trigger/Function row of DoubleIfAboveOne.');

        // [THEN] the executed statement is a Code row that was hit
        Assert.IsTrue(CodeCoverage.Get(CodeCoverage."Object Type"::Codeunit, Codeunit::"Test Code Coverage Table", 36),
            'line 36, exit(Value * 2), must have a row.');
        Assert.AreEqual(Format(CodeCoverage."Line Type"::Code), Format(CodeCoverage."Line Type"), 'line 36 must be a Code row.');
        Assert.IsTrue(CodeCoverage."No. of Hits" > 0, 'line 36 ran, so its row must count a hit.');

        // [THEN] the statement that did not run is a Code row with no hits
        Assert.IsTrue(CodeCoverage.Get(CodeCoverage."Object Type"::Codeunit, Codeunit::"Test Code Coverage Table", 37),
            'line 37, exit(Value), must have a row.');
        Assert.AreEqual(Format(CodeCoverage."Line Type"::Code), Format(CodeCoverage."Line Type"), 'line 37 must be a Code row.');
        Assert.AreEqual(0, CodeCoverage."No. of Hits", 'line 37 did not run, so its row must count no hits.');
    end;

    [Test]
    procedure CodeCoverage_DeleteAll_AfterRecording_LeavesTableEmpty()
    var
        CodeCoverage: Record "Code Coverage";
    begin
        Initialize();

        // [GIVEN] something was recorded
        CodeCoverageLog(true, false);
        DoubleIfAboveOne(3);
        CodeCoverageLog(false, false);

        // [WHEN] the table is emptied
        CodeCoverage.DeleteAll();

        // [THEN] nothing is left, and reading it does not fail
        Assert.IsTrue(CodeCoverage.IsEmpty(), 'Code Coverage must be empty after DeleteAll.');
    end;

    [Test]
    procedure WC_WindowsLanguage_12297()
    var
        Observer: Codeunit "Probe Observer";
        WindowsLanguage: Record "Windows Language";
    begin
        WindowsLanguage.SetRange("Language ID", 12297);
        Observer.Observe('count', Format(WindowsLanguage.Count()));
        if WindowsLanguage.FindFirst() then begin
            Observer.Observe('name', WindowsLanguage.Name);
            Observer.Observe('abbreviated name', WindowsLanguage."Abbreviated Name");
            Observer.Observe('globally enabled', Format(WindowsLanguage."Globally Enabled"));
            Observer.Observe('stx file exist', Format(WindowsLanguage."STX File Exist"));
        end;
        WindowsLanguage.SetRange("Globally Enabled", true);
        Observer.Observe('count enabled', Format(WindowsLanguage.Count()));
        Observer.Observe('is empty enabled', Format(WindowsLanguage.IsEmpty()));
        Observer.Expect('count', '1');
        Observer.Expect('name', 'English (Zimbabwe)');
        Observer.Expect('abbreviated name', 'ENW');
        Observer.Expect('globally enabled', 'Yes');
        Observer.Expect('stx file exist', 'No');
        Observer.Expect('count enabled', '1');
        Observer.Expect('is empty enabled', 'No');
        Observer.Verify();
    end;

    local procedure Try(Op: Integer; A: Text; B: Text; N1: Integer; N2: Integer): Text
    var
        R: Text;
    begin
        if TryF(Op, A, B, N1, N2, R) then
            exit('[' + R + ']');
        exit('ERR:' + GetLastErrorText() + '/' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryF(Op: Integer; A: Text; B: Text; N1: Integer; N2: Integer; var R: Text)
    var
        TB: TextBuilder;
        I: Integer;
    begin
        case Op of
            1:
                R := A.Substring(N1);
            2:
                R := A.Substring(N1, N2);
            3:
                R := DelStr(A, N1);
            4:
                R := DelStr(A, N1, N2);
            5:
                R := InsStr(A, B, N1);
            6:
                R := IncStr(A);
            7:
                R := ConvertStr(A, B, '12345678'.Substring(1, StrLen(B)));
            8:
                R := Format(A.IndexOf(B, N1));
            9:
                R := Format(A.LastIndexOf(B, N1));
            10:
                R := Format(A.LastIndexOf(B));
            11:
                begin
                    TB.Append(A);
                    TB.Insert(N1, B);
                    R := TB.ToText();
                end;
            12:
                begin
                    TB.Append(A);
                    TB.Remove(N1, N2);
                    R := TB.ToText();
                end;
            13:
                begin
                    TB.Append(A);
                    TB.Replace(B, '#');
                    R := TB.ToText();
                end;
            14:
                R := CopyStr(A, N1, N2);
            15:
                R := Format(StrPos(A, B));
            16:
                R := A.Substring(N1, N2);
            17:
                R := Format(A.Contains(B));
            18:
                R := Format(A.StartsWith(B));
            19:
                R := Format(A.EndsWith(B));
            20:
                R := A.PadLeft(N1, 'x').PadRight(N1 + 2, 'y');
        end;
    end;

    // Corpus #664 item 20: IncStr(Text, BigInteger) (runtime 15.2) with steps and numbers beyond the Integer range.
    [Test]
    procedure BM_IncStr_BigIntegerIncrement()
    var
        O: Codeunit "Probe Observer";
    begin
        O.Observe('big_1', IncStrByBig('A1', 1));
        O.Observe('big_3e9', IncStrByBig('A1', BigOf(3000, 0)));
        O.Observe('big_neg_3e9', IncStrByBig('A5000000000', BigOf(-3000, 0)));
        O.Observe('big_neg_to_zero', IncStrByBig('A3000000000', BigOf(-3000, 0)));
        O.Observe('big_neg_below_zero', IncStrByBig('A1', BigOf(-3000, 0)));
        O.Observe('big_keeps_width', IncStrByBig('A0000000000001', BigOf(3000, 0)));
        O.Observe('big_digits_beyond_int', IncStrByBig('A9999999999', 1));
        O.Observe('big_zero', IncStrByBig('A5', 0));
        O.Observe('big_no_digits', IncStrByBig('ABC', BigOf(3000, 0)));
        O.Observe('noarg_digits_beyond_int', Try(6, 'A99999999999', '', 0, 0));
        O.Expect('big_1', '[A2]');
        O.Expect('big_3e9', '[A3000000001]');
        O.Expect('big_neg_3e9', '[A2000000000]');
        O.Expect('big_neg_to_zero', '[A0000000000]');
        O.Expect('big_neg_below_zero', 'ERR:The result of incrementing cannot be negative./InvalidOperation');
        O.Expect('big_keeps_width', '[A0003000000001]');
        O.Expect('big_digits_beyond_int', '[A10000000000]');
        O.Expect('big_zero', '[A5]');
        O.Expect('big_no_digits', '[]');
        O.Expect('noarg_digits_beyond_int', '[A100000000000]');
        O.Verify();
    end;

    local procedure IncStrByBig(T: Text; By: BigInteger): Text
    var
        R: Text;
    begin
        if TryIncByBig(T, By, R) then
            exit('[' + R + ']');
        exit('ERR:' + GetLastErrorText() + '/' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryIncByBig(T: Text; By: BigInteger; var R: Text)
    begin
        R := IncStr(T, By);
    end;

    local procedure BigOf(Millions: Integer; Rest: Integer): BigInteger
    var
        R: BigInteger;
    begin
        // A literal above 2147483647 is AL0103 even where a BigInteger is expected, so large values are built at run time.
        R := Millions;
        exit(R * 1000000 + Rest);
    end;

    [Test]
    procedure ClosingNormal()
    var
        Observer: Codeunit "Probe Observer";
        C: Date;
    begin
        C := ClosingDate(20231231D);
        Observer.Observe('closing', Format(C, 0, 9));
        Observer.Observe('closing text', Format(C));
        Observer.Observe('closing <> normal', Format(C <> 20231231D));
        Observer.Observe('closing = normal', Format(C = 20231231D));
        Observer.Observe('closing > normal', Format(C > 20231231D));
        Observer.Observe('closing > next day', Format(C > 20240101D));
        Observer.Observe('closing < next day', Format(C < 20240101D));
        Observer.Observe('normal of closing', Format(NormalDate(C), 0, 9));
        Observer.Observe('normal of normal', Format(NormalDate(20231231D), 0, 9));
        Observer.Observe('normal = original', Format(NormalDate(C) = 20231231D));
        asserterror Observer.Observe('closing 0D', Format(ClosingDate(0D), 0, 9));
        Observer.ObserveError('af30');
        asserterror Observer.Observe('closing 0D = 0D', Format(ClosingDate(0D) = 0D));
        Observer.ObserveError('af32');
        asserterror Observer.Observe('normal 0D', Format(NormalDate(0D), 0, 9));
        Observer.ObserveError('af34');
        Observer.Observe('closing of closing', Format(ClosingDate(ClosingDate(20231231D)) = ClosingDate(20231231D)));
        asserterror Observer.Observe('closing min', Format(ClosingDate(00010101D), 0, 9));
        Observer.ObserveError('af37');
        Observer.Observe('closing max', Format(ClosingDate(99991231D), 0, 9));
        Observer.Observe('normal closing max', Format(NormalDate(ClosingDate(99991231D)), 0, 9));
        Observer.Observe('Date2DMY closing d', Format(Date2DMY(C, 1)));
        Observer.Observe('Date2DMY closing m', Format(Date2DMY(C, 2)));
        Observer.Observe('Date2DMY closing y', Format(Date2DMY(C, 3)));
        Observer.Observe('Date2DWY closing', Format(Date2DWY(C, 1)));
        Observer.Observe('closing sorted after', Format(ClosingDate(20230101D) > 20231231D));
        Observer.Expect('closing', '2023-12-31');
        Observer.Expect('closing text', 'C12/31/23');
        Observer.Expect('closing <> normal', 'Yes');
        Observer.Expect('closing = normal', 'No');
        Observer.Expect('closing > normal', 'Yes');
        Observer.Expect('closing > next day', 'No');
        Observer.Expect('closing < next day', 'Yes');
        Observer.Expect('normal of closing', '2023-12-31');
        Observer.Expect('normal of normal', '2023-12-31');
        Observer.Expect('normal = original', 'Yes');
        Observer.Expect('af30|text', 'The date is not valid.');
        Observer.Expect('af30|code', 'DateInvalid');
        Observer.Expect('af32|text', 'The date is not valid.');
        Observer.Expect('af32|code', 'DateInvalid');
        Observer.Expect('af34|text', 'The date is not valid.');
        Observer.Expect('af34|code', 'DateInvalid');
        Observer.Expect('closing of closing', 'Yes');
        Observer.Expect('af37|text', 'The date is not valid.');
        Observer.Expect('af37|code', 'DateInvalid');
        Observer.Expect('closing max', '9999-12-31');
        Observer.Expect('normal closing max', '9999-12-31');
        Observer.Expect('Date2DMY closing d', '31');
        Observer.Expect('Date2DMY closing m', '12');
        Observer.Expect('Date2DMY closing y', '2023');
        Observer.Expect('Date2DWY closing', '7');
        Observer.Expect('closing sorted after', 'No');
        Observer.Verify();
    end;

    local procedure ED(Txt: Text; Fmt: Integer): Text
    var
        D: Date;
        Ok: Boolean;
    begin
        Ok := Evaluate(D, Txt, Fmt);
        exit(Format(Ok) + '|' + Format(D, 0, 9));
    end;

    local procedure ET(Txt: Text; Fmt: Integer): Text
    var
        T: Time;
        Ok: Boolean;
    begin
        Ok := Evaluate(T, Txt, Fmt);
        exit(Format(Ok) + '|' + Format(T, 0, 9));
    end;

    // Corpus issue 672 item 13 (AL issue 8256): the date text that Format(20260101D) gives in a dd.mm.yy region, read as a Time and
    // as a Date in this session (en-US).
    [Test]
    procedure BT_DottedShortDate_AsTimeAndDate()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('time 01.01.26', ET('01.01.26', 0));
        Observer.Observe('time 01.01.26 fmt 9', ET('01.01.26', 9));
        Observer.Observe('date 01.01.26', ED('01.01.26', 0));
        Observer.Observe('time 01.01.2026', ET('01.01.2026', 0));
        Observer.Observe('date 01.01.2026', ED('01.01.2026', 0));
        Observer.Expect('time 01.01.26', 'Yes|01:01:26');
        Observer.Expect('time 01.01.26 fmt 9', 'No|');
        Observer.Expect('date 01.01.26', 'Yes|2026-01-01');
        Observer.Expect('time 01.01.2026', 'Yes|01:01:20.26');
        Observer.Expect('date 01.01.2026', 'Yes|2026-01-01');
        Observer.Verify();
    end;
}
