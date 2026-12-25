// A page holds an entry too long for its own field (al-runner 11383): what a call that looks for the row the page stands on,
// or that finds no other row, does to the save, and what the first call on a part of the page does.
// A page without a repeater fails its save at every call. A list fails it at the first step that leaves its row, and at
// Last() on its last row when it has the line for a new row. No call runs a page trigger, and Close raises nothing.
// In the expected texts LEN stands for the length message. The line and its page: OVNMoveTests.al.

codeunit 90929 "LT OVN Own Row Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Trg: Codeunit "LT OVO Trigger Log";
        Log: Text;

    local procedure Seed(Rows: Integer)
    var
        H: Record "LT OVO Head";
        L: Record "LT OVM Line";
        N: Integer;
    begin
        H.DeleteAll();
        L.DeleteAll();
        for N := 1 to Rows do begin
            H."No." := 'H' + Format(N);
            H.Insert();
            L.Doc := H."No.";
            L.LineNo := 1;
            L.T := 'a' + Format(N);
            L.Insert();
        end;
        Commit();
        Log := '';
    end;

    local procedure Ret(Value: Text)
    begin
        Log += 'ret=' + Value + ' ';
    end;

    local procedure Err(Tag: Text)
    begin
        Log += Tag + '={' + GetLastErrorCode() + '|' + GetLastErrorText().Replace(LenText(), 'LEN') + '} ';
        ClearLastError();
    end;

    local procedure LenText(): Text
    begin
        exit('The length of the string is 11, but it must be less than or equal to 10 characters. Value: abcdefghijk');
    end;

    local procedure NothingStored()
    var
        H: Record "LT OVO Head";
    begin
        H.SetFilter(Note, '<>%1', '');
        Assert.RecordIsEmpty(H);
    end;

    local procedure Start_L(var P: TestPage "LT OVO List"; Rows: Integer; From: Code[10])
    begin
        Seed(Rows);
        P.OpenEdit();
        P.GoToKey(From);
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Trg.Take();
    end;

    local procedure Finish_L(var P: TestPage "LT OVO List"; Expected: Text)
    begin
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Assert.ExpectedError('P7OK');
        Assert.AreEqual(Expected, Log.TrimEnd(), 'what the test saw');
        Assert.AreEqual('', Trg.Take(), 'the page triggers that ran');
        NothingStored();
    end;

    local procedure Start_N(var P: TestPage "LT OVO NoIns List"; Rows: Integer; From: Code[10])
    begin
        Seed(Rows);
        P.OpenEdit();
        P.GoToKey(From);
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Trg.Take();
    end;

    local procedure Finish_N(var P: TestPage "LT OVO NoIns List"; Expected: Text)
    begin
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Assert.ExpectedError('P7OK');
        Assert.AreEqual(Expected, Log.TrimEnd(), 'what the test saw');
        Assert.AreEqual('', Trg.Take(), 'the page triggers that ran');
        NothingStored();
    end;

    local procedure Start_C(var P: TestPage "LT OVO Card"; Rows: Integer; From: Code[10])
    begin
        Seed(Rows);
        P.OpenEdit();
        P.GoToKey(From);
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Trg.Take();
    end;

    local procedure Finish_C(var P: TestPage "LT OVO Card"; Expected: Text)
    begin
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Assert.ExpectedError('P7OK');
        Assert.AreEqual(Expected, Log.TrimEnd(), 'what the test saw');
        Assert.AreEqual('', Trg.Take(), 'the page triggers that ran');
        NothingStored();
    end;

    local procedure Start_D(var P: TestPage "LT OVO Document"; Rows: Integer; From: Code[10])
    begin
        Seed(Rows);
        P.OpenEdit();
        P.GoToKey(From);
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Trg.Take();
    end;

    local procedure Finish_D(var P: TestPage "LT OVO Document"; Expected: Text)
    begin
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Assert.ExpectedError('P7OK');
        Assert.AreEqual(Expected, Log.TrimEnd(), 'what the test saw');
        Assert.AreEqual('', Trg.Take(), 'the page triggers that ran');
        NothingStored();
    end;

    local procedure Start_S(var P: TestPage "LT OVO Std Dialog"; Rows: Integer; From: Code[10])
    begin
        Seed(Rows);
        P.OpenEdit();
        P.GoToKey(From);
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Trg.Take();
    end;

    local procedure Finish_S(var P: TestPage "LT OVO Std Dialog"; Expected: Text)
    begin
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Assert.ExpectedError('P7OK');
        Assert.AreEqual(Expected, Log.TrimEnd(), 'what the test saw');
        Assert.AreEqual('', Trg.Take(), 'the page triggers that ran');
        NothingStored();
    end;

    local procedure Start_T(var P: TestPage "LT OVO Get Trg List"; Rows: Integer; From: Code[10])
    begin
        Seed(Rows);
        P.OpenEdit();
        P.GoToKey(From);
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Trg.Take();
    end;

    local procedure Finish_T(var P: TestPage "LT OVO Get Trg List"; Expected: Text)
    begin
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Assert.ExpectedError('P7OK');
        Assert.AreEqual(Expected, Log.TrimEnd(), 'what the test saw');
        Assert.AreEqual('', Trg.Take(), 'the page triggers that ran');
        NothingStored();
    end;

    local procedure Start_F(var P: TestPage "LT OVO Find Trg List"; Rows: Integer; From: Code[10])
    begin
        Seed(Rows);
        P.OpenEdit();
        P.GoToKey(From);
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Trg.Take();
    end;

    local procedure Finish_F(var P: TestPage "LT OVO Find Trg List"; Expected: Text)
    begin
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Assert.ExpectedError('P7OK');
        Assert.AreEqual(Expected, Log.TrimEnd(), 'what the test saw');
        Assert.AreEqual('', Trg.Take(), 'the page triggers that ran');
        NothingStored();
    end;

    local procedure Start_X(var P: TestPage "LT OVO Next Trg List"; Rows: Integer; From: Code[10])
    begin
        Seed(Rows);
        P.OpenEdit();
        P.GoToKey(From);
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Trg.Take();
    end;

    local procedure Finish_X(var P: TestPage "LT OVO Next Trg List"; Expected: Text)
    begin
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Assert.ExpectedError('P7OK');
        Assert.AreEqual(Expected, Log.TrimEnd(), 'what the test saw');
        Assert.AreEqual('', Trg.Take(), 'the page triggers that ran');
        NothingStored();
    end;

    local procedure Start_A(var P: TestPage "LT OVO Trg Card"; Rows: Integer; From: Code[10])
    begin
        Seed(Rows);
        P.OpenEdit();
        P.GoToKey(From);
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Trg.Take();
    end;

    local procedure Finish_A(var P: TestPage "LT OVO Trg Card"; Expected: Text)
    begin
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Assert.ExpectedError('P7OK');
        Assert.AreEqual(Expected, Log.TrimEnd(), 'what the test saw');
        Assert.AreEqual('', Trg.Take(), 'the page triggers that ran');
        NothingStored();
    end;

    [Test]
    procedure L_FirstOn1()
    var
        P: TestPage "LT OVO List";
    begin
        Start_L(P, 3, 'H1');
        Ret(Format(P.First()));
        Err('move');
        Finish_L(P, 'ret=Yes move={|} host=H1 note=abcdefghijk hread={|} line=1/a1 read={StringLengthExceeded|LEN}');
    end;

    [Test]
    procedure C_FirstOn1()
    var
        P: TestPage "LT OVO Card";
    begin
        Start_C(P, 3, 'H1');
        Ret(Format(P.First()));
        Err('move');
        Finish_C(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/a1 read={|}');
    end;

    [Test]
    procedure L_LastOn3()
    var
        P: TestPage "LT OVO List";
    begin
        Start_L(P, 3, 'H3');
        Ret(Format(P.Last()));
        Err('move');
        Finish_L(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H3 note=abcdefghijk hread={|} line=1/a3 read={|}');
    end;

    [Test]
    procedure C_LastOn3()
    var
        P: TestPage "LT OVO Card";
    begin
        Start_C(P, 3, 'H3');
        Ret(Format(P.Last()));
        Err('move');
        Finish_C(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H3 note=abcdefghijk hread={|} line=1/a3 read={|}');
    end;

    [Test]
    procedure L_PrevOn1()
    var
        P: TestPage "LT OVO List";
    begin
        Start_L(P, 3, 'H1');
        Ret(Format(P.Previous()));
        Err('move');
        Finish_L(P, 'ret=No move={|} host=H1 note=abcdefghijk hread={|} line=1/a1 read={StringLengthExceeded|LEN}');
    end;

    [Test]
    procedure C_PrevOn1()
    var
        P: TestPage "LT OVO Card";
    begin
        Start_C(P, 3, 'H1');
        Ret(Format(P.Previous()));
        Err('move');
        Finish_C(P, 'ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/a1 read={|}');
    end;

    [Test]
    procedure L_NextOn3()
    var
        P: TestPage "LT OVO List";
    begin
        Start_L(P, 3, 'H3');
        Ret(Format(P.Next()));
        Err('move');
        Finish_L(P, 'ret=No move={StringLengthExceeded|LEN} host=H3 note=abcdefghijk hread={|} line=1/a3 read={|}');
    end;

    [Test]
    procedure N_NextOn3()
    var
        P: TestPage "LT OVO NoIns List";
    begin
        Start_N(P, 3, 'H3');
        Ret(Format(P.Next()));
        Err('move');
        Finish_N(P, 'ret=No move={|} host=H3 note=abcdefghijk hread={|} line=1/a3 read={StringLengthExceeded|LEN}');
    end;

    [Test]
    procedure C_NextOn3()
    var
        P: TestPage "LT OVO Card";
    begin
        Start_C(P, 3, 'H3');
        Ret(Format(P.Next()));
        Err('move');
        Finish_C(P, 'ret=No move={StringLengthExceeded|LEN} host=H3 note=abcdefghijk hread={|} line=1/a3 read={|}');
    end;

    [Test]
    procedure C_Same1()
    var
        P: TestPage "LT OVO Card";
    begin
        Start_C(P, 3, 'H1');
        Ret(Format(P.GoToKey('H1')));
        Err('move');
        Finish_C(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/a1 read={|}');
    end;

    [Test]
    procedure D_Same1()
    var
        P: TestPage "LT OVO Document";
    begin
        Start_D(P, 3, 'H1');
        Ret(Format(P.GoToKey('H1')));
        Err('move');
        Finish_D(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/a1 read={|}');
    end;

    [Test]
    procedure L_Same2()
    var
        P: TestPage "LT OVO List";
    begin
        Start_L(P, 3, 'H2');
        Ret(Format(P.GoToKey('H2')));
        Err('move');
        Finish_L(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|} line=1/a2 read={|}');
    end;

    [Test]
    procedure C_Same2()
    var
        P: TestPage "LT OVO Card";
    begin
        Start_C(P, 3, 'H2');
        Ret(Format(P.GoToKey('H2')));
        Err('move');
        Finish_C(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|} line=1/a2 read={|}');
    end;

    [Test]
    procedure C_MissOne()
    var
        P: TestPage "LT OVO Card";
    begin
        Start_C(P, 1, 'H1');
        Ret(Format(P.GoToKey('ZZ')));
        Err('move');
        Finish_C(P, 'ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/a1 read={|}');
    end;

    [Test]
    procedure L_Miss1of3()
    var
        P: TestPage "LT OVO List";
    begin
        Start_L(P, 3, 'H1');
        Ret(Format(P.GoToKey('ZZ')));
        Err('move');
        Finish_L(P, 'ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/a1 read={|}');
    end;

    [Test]
    procedure C_Miss1of3()
    var
        P: TestPage "LT OVO Card";
    begin
        Start_C(P, 3, 'H1');
        Ret(Format(P.GoToKey('ZZ')));
        Err('move');
        Finish_C(P, 'ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/a1 read={|}');
    end;

    [Test]
    procedure L_FindSame()
    var
        P: TestPage "LT OVO List";
    begin
        Start_L(P, 3, 'H1');
        Ret(Format(P.FindFirstField(P."No.", 'H1')));
        Err('move');
        Finish_L(P, 'ret=Yes move={|} host=H1 note=abcdefghijk hread={|} line=1/a1 read={StringLengthExceeded|LEN}');
    end;

    [Test]
    procedure C_FindSame()
    var
        P: TestPage "LT OVO Card";
    begin
        Start_C(P, 3, 'H1');
        Ret(Format(P.FindFirstField(P."No.", 'H1')));
        Err('move');
        Finish_C(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/a1 read={|}');
    end;

    [Test]
    procedure L_FindNone()
    var
        P: TestPage "LT OVO List";
    begin
        Start_L(P, 3, 'H1');
        Ret(Format(P.FindFirstField(P."No.", 'ZZ')));
        Err('move');
        Finish_L(P, 'ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/a1 read={|}');
    end;

    [Test]
    procedure C_FindNone()
    var
        P: TestPage "LT OVO Card";
    begin
        Start_C(P, 3, 'H1');
        Ret(Format(P.FindFirstField(P."No.", 'ZZ')));
        Err('move');
        Finish_C(P, 'ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/a1 read={|}');
    end;

    [Test]
    procedure L_FailSame()
    var
        P: TestPage "LT OVO List";
    begin
        Start_L(P, 3, 'H1');
        Ret(Format(P.Next()));
        Err('move');
        Ret(Format(P.GoToKey('H1')));
        Err('move');
        Finish_L(P, 'ret=No move={StringLengthExceeded|LEN} ret=Yes move={|} host=H1 note=abcdefghijk hread={|} line=1/a1 read={|}');
    end;

    [Test]
    procedure C_FailSame()
    var
        P: TestPage "LT OVO Card";
    begin
        Start_C(P, 3, 'H1');
        Ret(Format(P.Next()));
        Err('move');
        Ret(Format(P.GoToKey('H1')));
        Err('move');
        Finish_C(P, 'ret=No move={StringLengthExceeded|LEN} ret=Yes move={|} host=H1 note=abcdefghijk hread={|} line=1/a1 read={|}');
    end;

    [Test]
    procedure L_FailFirst()
    var
        P: TestPage "LT OVO List";
    begin
        Start_L(P, 3, 'H1');
        Ret(Format(P.Next()));
        Err('move');
        Ret(Format(P.First()));
        Err('move');
        Finish_L(P, 'ret=No move={StringLengthExceeded|LEN} ret=Yes move={|} host=H1 note=abcdefghijk hread={|} line=1/a1 read={|}');
    end;

    [Test]
    procedure C_FailFirst()
    var
        P: TestPage "LT OVO Card";
    begin
        Start_C(P, 3, 'H1');
        Ret(Format(P.Next()));
        Err('move');
        Ret(Format(P.First()));
        Err('move');
        Finish_C(P, 'ret=No move={StringLengthExceeded|LEN} ret=Yes move={|} host=H1 note=abcdefghijk hread={|} line=1/a1 read={|}');
    end;

    [Test]
    procedure L_FindNextNone()
    var
        P: TestPage "LT OVO List";
    begin
        Start_L(P, 3, 'H3');
        Ret(Format(P.FindNextField(P."No.", 'ZZ')));
        Err('move');
        Finish_L(P, 'ret=No move={StringLengthExceeded|LEN} host=H3 note=abcdefghijk hread={|} line=1/a3 read={|}');
    end;

    [Test]
    procedure L_FindSame2()
    var
        P: TestPage "LT OVO List";
    begin
        Start_L(P, 3, 'H2');
        Ret(Format(P.FindFirstField(P."No.", 'H2')));
        Err('move');
        Finish_L(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|} line=1/a2 read={|}');
    end;

    [Test]
    procedure C_FindSame2()
    var
        P: TestPage "LT OVO Card";
    begin
        Start_C(P, 3, 'H2');
        Ret(Format(P.FindFirstField(P."No.", 'H2')));
        Err('move');
        Finish_C(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|} line=1/a2 read={|}');
    end;

    [Test]
    procedure L_FPnone1()
    var
        P: TestPage "LT OVO List";
    begin
        Start_L(P, 3, 'H1');
        Ret(Format(P.FindPreviousField(P."No.", 'ZZ')));
        Err('move');
        Finish_L(P, 'ret=No move={|} host=H1 note=abcdefghijk hread={|} line=1/a1 read={StringLengthExceeded|LEN}');
    end;

    [Test]
    procedure C_FPnone1()
    var
        P: TestPage "LT OVO Card";
    begin
        Start_C(P, 3, 'H1');
        Ret(Format(P.FindPreviousField(P."No.", 'ZZ')));
        Err('move');
        Finish_C(P, 'ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/a1 read={|}');
    end;

    [Test]
    procedure L_FPnone2()
    var
        P: TestPage "LT OVO List";
    begin
        Start_L(P, 3, 'H2');
        Ret(Format(P.FindPreviousField(P."No.", 'ZZ')));
        Err('move');
        Finish_L(P, 'ret=No move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|} line=1/a2 read={|}');
    end;

    [Test]
    procedure L_ReadPart()
    var
        P: TestPage "LT OVO List";
    begin
        Start_L(P, 3, 'H1');
        Finish_L(P, 'host=H1 note=abcdefghijk hread={|} line=1/a1 read={StringLengthExceeded|LEN}');
    end;

    [Test]
    procedure C_ReadPart()
    var
        P: TestPage "LT OVO Card";
    begin
        Start_C(P, 3, 'H1');
        Finish_C(P, 'host=H1 note=abcdefghijk hread={|} line=1/a1 read={StringLengthExceeded|LEN}');
    end;

    [Test]
    procedure D_ReadPart()
    var
        P: TestPage "LT OVO Document";
    begin
        Start_D(P, 3, 'H1');
        Finish_D(P, 'host=H1 note=abcdefghijk hread={|} line=1/a1 read={StringLengthExceeded|LEN}');
    end;

    [Test]
    procedure L_PartFirst()
    var
        P: TestPage "LT OVO List";
    begin
        Start_L(P, 3, 'H1');
        Ret(Format(P.Lines.First()));
        Err('move');
        Finish_L(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/a1 read={|}');
    end;

    [Test]
    procedure C_PartFirst()
    var
        P: TestPage "LT OVO Card";
    begin
        Start_C(P, 3, 'H1');
        Ret(Format(P.Lines.First()));
        Err('move');
        Finish_C(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/a1 read={|}');
    end;

    [Test]
    procedure D_PartFirst()
    var
        P: TestPage "LT OVO Document";
    begin
        Start_D(P, 3, 'H1');
        Ret(Format(P.Lines.First()));
        Err('move');
        Finish_D(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/a1 read={|}');
    end;

    [Test]
    procedure L_PartNext()
    var
        P: TestPage "LT OVO List";
    begin
        Start_L(P, 3, 'H1');
        Ret(Format(P.Lines.Next()));
        Err('move');
        Finish_L(P, 'ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/a1 read={|}');
    end;

    [Test]
    procedure C_PartNext()
    var
        P: TestPage "LT OVO Card";
    begin
        Start_C(P, 3, 'H1');
        Ret(Format(P.Lines.Next()));
        Err('move');
        Finish_C(P, 'ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/a1 read={|}');
    end;

    [Test]
    procedure N_LastOn3()
    var
        P: TestPage "LT OVO NoIns List";
    begin
        Start_N(P, 3, 'H3');
        Ret(Format(P.Last()));
        Err('move');
        Finish_N(P, 'ret=Yes move={|} host=H3 note=abcdefghijk hread={|} line=1/a3 read={StringLengthExceeded|LEN}');
    end;

    [Test]
    procedure S_LastOn3()
    var
        P: TestPage "LT OVO Std Dialog";
    begin
        Start_S(P, 3, 'H3');
        Ret(Format(P.Last()));
        Err('move');
        Finish_S(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H3 note=abcdefghijk hread={|} line=1/a3 read={|}');
    end;

    [Test]
    procedure N_FNnone3()
    var
        P: TestPage "LT OVO NoIns List";
    begin
        Start_N(P, 3, 'H3');
        Ret(Format(P.FindNextField(P."No.", 'ZZ')));
        Err('move');
        Finish_N(P, 'ret=No move={|} host=H3 note=abcdefghijk hread={|} line=1/a3 read={StringLengthExceeded|LEN}');
    end;

    [Test]
    procedure S_FirstOn1()
    var
        P: TestPage "LT OVO Std Dialog";
    begin
        Start_S(P, 3, 'H1');
        Ret(Format(P.First()));
        Err('move');
        Finish_S(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/a1 read={|}');
    end;

    [Test]
    procedure S_Same1()
    var
        P: TestPage "LT OVO Std Dialog";
    begin
        Start_S(P, 3, 'H1');
        Ret(Format(P.GoToKey('H1')));
        Err('move');
        Finish_S(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/a1 read={|}');
    end;

    [Test]
    procedure S_NextOn3()
    var
        P: TestPage "LT OVO Std Dialog";
    begin
        Start_S(P, 3, 'H3');
        Ret(Format(P.Next()));
        Err('move');
        Finish_S(P, 'ret=No move={StringLengthExceeded|LEN} host=H3 note=abcdefghijk hread={|} line=1/a3 read={|}');
    end;

    [Test]
    procedure T_First()
    var
        P: TestPage "LT OVO Get Trg List";
    begin
        Start_T(P, 3, 'H1');
        Ret(Format(P.First()));
        Err('move');
        Finish_T(P, 'ret=Yes move={|} host=H1 note=abcdefghijk hread={|} line=1/a1 read={StringLengthExceeded|LEN}');
    end;

    [Test]
    procedure T_Same1()
    var
        P: TestPage "LT OVO Get Trg List";
    begin
        Start_T(P, 3, 'H1');
        Ret(Format(P.GoToKey('H1')));
        Err('move');
        Finish_T(P, 'ret=Yes move={|} host=H1 note=abcdefghijk hread={|} line=1/a1 read={StringLengthExceeded|LEN}');
    end;

    [Test]
    procedure T_Find()
    var
        P: TestPage "LT OVO Get Trg List";
    begin
        Start_T(P, 3, 'H1');
        Ret(Format(P.FindFirstField(P."No.", 'H1')));
        Err('move');
        Finish_T(P, 'ret=Yes move={|} host=H1 note=abcdefghijk hread={|} line=1/a1 read={StringLengthExceeded|LEN}');
    end;

    [Test]
    procedure T_Same2()
    var
        P: TestPage "LT OVO Get Trg List";
    begin
        Start_T(P, 3, 'H2');
        Ret(Format(P.GoToKey('H2')));
        Err('move');
        Finish_T(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|} line=1/a2 read={|}');
    end;

    [Test]
    procedure T_Miss()
    var
        P: TestPage "LT OVO Get Trg List";
    begin
        Start_T(P, 3, 'H1');
        Ret(Format(P.GoToKey('ZZ')));
        Err('move');
        Finish_T(P, 'ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/a1 read={|}');
    end;

    [Test]
    procedure F_First()
    var
        P: TestPage "LT OVO Find Trg List";
    begin
        Start_F(P, 3, 'H1');
        Ret(Format(P.First()));
        Err('move');
        Finish_F(P, 'ret=Yes move={|} host=H1 note=abcdefghijk hread={|} line=1/a1 read={StringLengthExceeded|LEN}');
    end;

    [Test]
    procedure F_Same1()
    var
        P: TestPage "LT OVO Find Trg List";
    begin
        Start_F(P, 3, 'H1');
        Ret(Format(P.GoToKey('H1')));
        Err('move');
        Finish_F(P, 'ret=Yes move={|} host=H1 note=abcdefghijk hread={|} line=1/a1 read={StringLengthExceeded|LEN}');
    end;

    [Test]
    procedure F_Find()
    var
        P: TestPage "LT OVO Find Trg List";
    begin
        Start_F(P, 3, 'H1');
        Ret(Format(P.FindFirstField(P."No.", 'H1')));
        Err('move');
        Finish_F(P, 'ret=Yes move={|} host=H1 note=abcdefghijk hread={|} line=1/a1 read={StringLengthExceeded|LEN}');
    end;

    [Test]
    procedure F_Same2()
    var
        P: TestPage "LT OVO Find Trg List";
    begin
        Start_F(P, 3, 'H2');
        Ret(Format(P.GoToKey('H2')));
        Err('move');
        Finish_F(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|} line=1/a2 read={|}');
    end;

    [Test]
    procedure F_Miss()
    var
        P: TestPage "LT OVO Find Trg List";
    begin
        Start_F(P, 3, 'H1');
        Ret(Format(P.GoToKey('ZZ')));
        Err('move');
        Finish_F(P, 'ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/a1 read={|}');
    end;

    [Test]
    procedure X_First()
    var
        P: TestPage "LT OVO Next Trg List";
    begin
        Start_X(P, 3, 'H1');
        Ret(Format(P.First()));
        Err('move');
        Finish_X(P, 'ret=Yes move={|} host=H1 note=abcdefghijk hread={|} line=1/a1 read={StringLengthExceeded|LEN}');
    end;

    [Test]
    procedure X_Same1()
    var
        P: TestPage "LT OVO Next Trg List";
    begin
        Start_X(P, 3, 'H1');
        Ret(Format(P.GoToKey('H1')));
        Err('move');
        Finish_X(P, 'ret=Yes move={|} host=H1 note=abcdefghijk hread={|} line=1/a1 read={StringLengthExceeded|LEN}');
    end;

    [Test]
    procedure X_Find()
    var
        P: TestPage "LT OVO Next Trg List";
    begin
        Start_X(P, 3, 'H1');
        Ret(Format(P.FindFirstField(P."No.", 'H1')));
        Err('move');
        Finish_X(P, 'ret=Yes move={|} host=H1 note=abcdefghijk hread={|} line=1/a1 read={StringLengthExceeded|LEN}');
    end;

    [Test]
    procedure X_Same2()
    var
        P: TestPage "LT OVO Next Trg List";
    begin
        Start_X(P, 3, 'H2');
        Ret(Format(P.GoToKey('H2')));
        Err('move');
        Finish_X(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|} line=1/a2 read={|}');
    end;

    [Test]
    procedure X_Miss()
    var
        P: TestPage "LT OVO Next Trg List";
    begin
        Start_X(P, 3, 'H1');
        Ret(Format(P.GoToKey('ZZ')));
        Err('move');
        Finish_X(P, 'ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/a1 read={|}');
    end;

    [Test]
    procedure A_First()
    var
        P: TestPage "LT OVO Trg Card";
    begin
        Start_A(P, 3, 'H1');
        Ret(Format(P.First()));
        Err('move');
        Finish_A(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/a1 read={|}');
    end;

    [Test]
    procedure A_Same1()
    var
        P: TestPage "LT OVO Trg Card";
    begin
        Start_A(P, 3, 'H1');
        Ret(Format(P.GoToKey('H1')));
        Err('move');
        Finish_A(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/a1 read={|}');
    end;

    [Test]
    procedure A_Find()
    var
        P: TestPage "LT OVO Trg Card";
    begin
        Start_A(P, 3, 'H1');
        Ret(Format(P.FindFirstField(P."No.", 'H1')));
        Err('move');
        Finish_A(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/a1 read={|}');
    end;

    [Test]
    procedure A_Same2()
    var
        P: TestPage "LT OVO Trg Card";
    begin
        Start_A(P, 3, 'H2');
        Ret(Format(P.GoToKey('H2')));
        Err('move');
        Finish_A(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|} line=1/a2 read={|}');
    end;

    [Test]
    procedure A_Miss()
    var
        P: TestPage "LT OVO Trg Card";
    begin
        Start_A(P, 3, 'H1');
        Ret(Format(P.GoToKey('ZZ')));
        Err('move');
        Finish_A(P, 'ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/a1 read={|}');
    end;
}

codeunit 90931 "LT OVO Trigger Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}

table 90928 "LT OVO Head"
{
    fields { field(1; "No."; Code[10]) { } field(2; Note; Text[10]) { } field(3; Lns; Integer) { FieldClass = FlowField; CalcFormula = count("LT OVM Line" where(Doc = field("No."))); Editable = false; } }
    keys { key(PK; "No.") { Clustered = true; } }
}

page 90938 "LT OVO List"
{
    PageType = List;
    SourceTable = "LT OVO Head";
    ApplicationArea = All;
    layout { area(Content) { repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } } part(Lines; "LT OVM Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); } } }
}

page 90939 "LT OVO NoIns List"
{
    PageType = List;
    SourceTable = "LT OVO Head";
    ApplicationArea = All;
    InsertAllowed = false;
    layout { area(Content) { repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } } part(Lines; "LT OVM Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); } } }
}

page 90942 "LT OVO Card"
{
    PageType = Card;
    SourceTable = "LT OVO Head";
    ApplicationArea = All;
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } part(Lines; "LT OVM Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); } } }
}

page 90944 "LT OVO Document"
{
    PageType = Document;
    SourceTable = "LT OVO Head";
    ApplicationArea = All;
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } part(Lines; "LT OVM Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); } } }
}

page 90945 "LT OVO Std Dialog"
{
    PageType = StandardDialog;
    SourceTable = "LT OVO Head";
    ApplicationArea = All;
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } part(Lines; "LT OVM Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); } } }
}

page 90946 "LT OVO Get Trg List"
{
    PageType = List;
    SourceTable = "LT OVO Head";
    ApplicationArea = All;
    layout { area(Content) { repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } } part(Lines; "LT OVM Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); } } }

    trigger OnAfterGetRecord()
    begin
        Trg.Add('agr');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Trg.Add('agcr');
    end;

    var
        Trg: Codeunit "LT OVO Trigger Log";
}

page 90947 "LT OVO Find Trg List"
{
    PageType = List;
    SourceTable = "LT OVO Head";
    ApplicationArea = All;
    layout { area(Content) { repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } } part(Lines; "LT OVM Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); } } }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        Trg.Add('find');
        exit(Rec.Find(Which));
    end;

    var
        Trg: Codeunit "LT OVO Trigger Log";
}

page 90948 "LT OVO Next Trg List"
{
    PageType = List;
    SourceTable = "LT OVO Head";
    ApplicationArea = All;
    layout { area(Content) { repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } } part(Lines; "LT OVM Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); } } }

    trigger OnNextRecord(Steps: Integer): Integer
    begin
        Trg.Add('next');
        exit(Rec.Next(Steps));
    end;

    var
        Trg: Codeunit "LT OVO Trigger Log";
}

page 90949 "LT OVO Trg Card"
{
    PageType = Card;
    SourceTable = "LT OVO Head";
    ApplicationArea = All;
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } part(Lines; "LT OVM Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); } } }

    trigger OnAfterGetRecord()
    begin
        Trg.Add('agr');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Trg.Add('agcr');
    end;

    var
        Trg: Codeunit "LT OVO Trigger Log";
}
