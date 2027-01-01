// A page holds an entry too long for its own field (al-runner 11383), and a call finds nothing or a part is at its last line.
// GoToKey, GoToRecord and FindFirstField raise the missing row when the test does not use their answer, also when the save of the
// page fails at the same call, and again at the second call. FindNextField and FindPreviousField raise nothing.
// After the save of the page has failed, Next() on the last line of its part answers No and the part stays there.
// LEN stands for the length message. The log of a cell: what each call answers, the last error after it, what the page shows,
// the error of Close, and the stored rows.

codeunit 90960 "LT OVN Miss Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Text;

    local procedure Data(Rows: Integer; Notes: Boolean)
    var
        H: Record "LT OVO Head";
        L: Record "LT OVM Line";
        N: Integer;
        M: Integer;
    begin
        H.DeleteAll();
        L.DeleteAll();
        for N := 1 to Rows do begin
            H."No." := 'H' + Format(N);
            if Notes then
                H.Note := 'n' + Format(N);
            H.Insert();
            for M := 1 to 3 + N mod 2 do begin
                L.Doc := H."No.";
                L.LineNo := M;
                L.T := Format(N) + Format(M);
                L.Insert();
            end;
        end;
        Log := '';
        Commit();
    end;

    local procedure Err(Tag: Text)
    begin
        Log += Tag + '={' + GetLastErrorCode() + '|' + Short(GetLastErrorText()) + '} ';
        ClearLastError();
    end;

    local procedure Stored()
    var
        L: Record "LT OVM Line";
        H: Record "LT OVO Head";
    begin
        if H.FindSet() then
            repeat
                Log += H."No." + '(' + H.Note + ')';
            until H.Next() = 0;
        L.SetRange(Doc, 'H1');
        if L.FindSet() then
            repeat
                Log += L.Doc + '.' + Format(L.LineNo) + '=' + L.T + ';';
            until L.Next() = 0;
    end;

    local procedure Short(Message: Text): Text
    begin
        exit(Message.Replace('The length of the string is 11, but it must be less than or equal to 10 characters. Value: abcdefghijk', 'LEN')
            .Replace('The length of the string is 11, but it must be less than or equal to 10 characters. Value: 12345678901', 'LEN'));
    end;

    [Test]
    procedure L_Key_1()
    var
        P: TestPage "LT OVO List";
    begin
        Data(1, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.GoToKey('ZZ');
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('move={TestRowNotFound|The row does not exist on the TestPage.} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_FFirst_1()
    var
        P: TestPage "LT OVO List";
    begin
        Data(1, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.FindFirstField(P."No.", 'ZZ');
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('move={TestRowNotFound|The row does not exist on the TestPage.} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_FNext_1()
    var
        P: TestPage "LT OVO List";
    begin
        Data(1, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror begin
            P.FindNextField(P."No.", 'ZZ');
            Error('P7OK');
        end;
        Assert.AreEqual('P7OK', GetLastErrorText(), 'what the call raised');
    end;

    [Test]
    procedure L_FNextUsed_1()
    var
        P: TestPage "LT OVO List";
    begin
        Data(1, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindNextField(P."No.", 'ZZ')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_FPrevious_1()
    var
        P: TestPage "LT OVO List";
    begin
        Data(1, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror begin
            P.FindPreviousField(P."No.", 'ZZ');
            Error('P7OK');
        end;
        Assert.AreEqual('P7OK', GetLastErrorText(), 'what the call raised');
    end;

    [Test]
    procedure L_FPreviousUsed_1()
    var
        P: TestPage "LT OVO List";
    begin
        Data(1, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindPreviousField(P."No.", 'ZZ')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={|} host=H1 note=abcdefghijk hread={|} line=1/11 read={StringLengthExceeded|LEN}  close={Dialog|P7OK} H1()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Key_3()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.GoToKey('ZZ');
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('move={TestRowNotFound|The row does not exist on the TestPage.} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_FFirst_3()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.FindFirstField(P."No.", 'ZZ');
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('move={TestRowNotFound|The row does not exist on the TestPage.} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_FNext_3()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror begin
            P.FindNextField(P."No.", 'ZZ');
            Error('P7OK');
        end;
        Assert.AreEqual('P7OK', GetLastErrorText(), 'what the call raised');
    end;

    [Test]
    procedure L_FNextUsed_3()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindNextField(P."No.", 'ZZ')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_FPrevious_3()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror begin
            P.FindPreviousField(P."No.", 'ZZ');
            Error('P7OK');
        end;
        Assert.AreEqual('P7OK', GetLastErrorText(), 'what the call raised');
    end;

    [Test]
    procedure L_FPreviousUsed_3()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindPreviousField(P."No.", 'ZZ')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={|} host=H1 note=abcdefghijk hread={|} line=1/11 read={StringLengthExceeded|LEN}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Twice()
    var
        P: TestPage "LT OVO List";
    begin
        Data(1, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P."No.", 'ZZ')) + ' ';
        Err('move');
        asserterror P.FindFirstField(P."No.", 'ZZ');
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} move={TestRowNotFound|The row does not exist on the TestPage.} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_TwiceKey()
    var
        P: TestPage "LT OVO List";
    begin
        Data(1, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('ZZ')) + ' ';
        Err('move');
        asserterror P.GoToKey('ZZ');
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} move={TestRowNotFound|The row does not exist on the TestPage.} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_PLastNext()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Last()) + ' ';
        Err('move');
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} ret=No move={|} host=H1 note=abcdefghijk hread={|} line=4/14 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_PLastNextNext()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Last()) + ' ';
        Err('move');
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('move');
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} ret=No move={|} ret=No move={|} host=H1 note=abcdefghijk hread={|} line=4/14 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_PLastSetNext()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Last()) + ' ';
        Err('move');
        P.Lines.T.SetValue('zz');
        Err('move');
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} move={|} ret=No move={|} host=H1 note=abcdefghijk hread={|} line=4/zz read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_PSetLastLast()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        P.Lines.T.SetValue('zz');
        Err('move');
        Log += 'ret=' + Format(P.Lines.Last()) + ' ';
        Err('move');
        Log += 'ret=' + Format(P.Lines.Last()) + ' ';
        Err('move');
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('move={StringLengthExceeded|LEN} ret=Yes move={|} ret=Yes move={|} ret=No move={|} host=H1 note=abcdefghijk hread={|} line=4/14 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_HFailPLastNext()
    var
        P: TestPage "LT OVO List";
    begin
        Data(1, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('ZZ')) + ' ';
        Err('move');
        Log += 'ret=' + Format(P.Lines.Last()) + ' ';
        Err('move');
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} ret=Yes move={|} ret=No move={|} host=H1 note=abcdefghijk hread={|} line=4/14 read={|}  close={Dialog|P7OK} H1()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_PKeyMissNext()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.GoToKey('H1', 99)) + ' ';
        Err('move');
        Log += 'ret=' + Format(P.Lines.Last()) + ' ';
        Err('move');
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} ret=Yes move={|} ret=No move={|} host=H1 note=abcdefghijk hread={|} line=4/14 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Rec_1()
    var
        P: TestPage "LT OVO List";
        H: Record "LT OVO Head";
    begin
        Data(1, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        H."No." := 'ZZ';
        asserterror P.GoToRecord(H);
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('move={TestRowNotFound|The row does not exist on the TestPage.} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_RecUsed_1()
    var
        P: TestPage "LT OVO List";
        H: Record "LT OVO Head";
    begin
        Data(1, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        H."No." := 'ZZ';
        Log += 'ret=' + Format(P.GoToRecord(H)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Rec_3()
    var
        P: TestPage "LT OVO List";
        H: Record "LT OVO Head";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        H."No." := 'ZZ';
        asserterror P.GoToRecord(H);
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('move={TestRowNotFound|The row does not exist on the TestPage.} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_RecUsed_3()
    var
        P: TestPage "LT OVO List";
        H: Record "LT OVO Head";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        H."No." := 'ZZ';
        Log += 'ret=' + Format(P.GoToRecord(H)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_RecTwice()
    var
        P: TestPage "LT OVO List";
        H: Record "LT OVO Head";
    begin
        Data(1, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        H."No." := 'ZZ';
        Log += 'ret=' + Format(P.GoToRecord(H)) + ' ';
        Err('move');
        asserterror P.GoToRecord(H);
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} move={TestRowNotFound|The row does not exist on the TestPage.} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Key_1()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(1, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.GoToKey('ZZ');
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('move={TestRowNotFound|The row does not exist on the TestPage.} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_FFirst_1()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(1, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.FindFirstField(P."No.", 'ZZ');
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('move={TestRowNotFound|The row does not exist on the TestPage.} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_FNext_1()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(1, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror begin
            P.FindNextField(P."No.", 'ZZ');
            Error('P7OK');
        end;
        Assert.AreEqual('P7OK', GetLastErrorText(), 'what the call raised');
    end;

    [Test]
    procedure C_FNextUsed_1()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(1, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindNextField(P."No.", 'ZZ')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_FPrevious_1()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(1, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror begin
            P.FindPreviousField(P."No.", 'ZZ');
            Error('P7OK');
        end;
        Assert.AreEqual('P7OK', GetLastErrorText(), 'what the call raised');
    end;

    [Test]
    procedure C_FPreviousUsed_1()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(1, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindPreviousField(P."No.", 'ZZ')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Key_3()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.GoToKey('ZZ');
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('move={TestRowNotFound|The row does not exist on the TestPage.} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_FFirst_3()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.FindFirstField(P."No.", 'ZZ');
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('move={TestRowNotFound|The row does not exist on the TestPage.} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_FNext_3()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror begin
            P.FindNextField(P."No.", 'ZZ');
            Error('P7OK');
        end;
        Assert.AreEqual('P7OK', GetLastErrorText(), 'what the call raised');
    end;

    [Test]
    procedure C_FNextUsed_3()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindNextField(P."No.", 'ZZ')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_FPrevious_3()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror begin
            P.FindPreviousField(P."No.", 'ZZ');
            Error('P7OK');
        end;
        Assert.AreEqual('P7OK', GetLastErrorText(), 'what the call raised');
    end;

    [Test]
    procedure C_FPreviousUsed_3()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindPreviousField(P."No.", 'ZZ')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Twice()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(1, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P."No.", 'ZZ')) + ' ';
        Err('move');
        asserterror P.FindFirstField(P."No.", 'ZZ');
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} move={TestRowNotFound|The row does not exist on the TestPage.} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_TwiceKey()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(1, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('ZZ')) + ' ';
        Err('move');
        asserterror P.GoToKey('ZZ');
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} move={TestRowNotFound|The row does not exist on the TestPage.} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_PLastNext()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Last()) + ' ';
        Err('move');
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} ret=No move={|} host=H1 note=abcdefghijk hread={|} line=4/14 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_PLastNextNext()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Last()) + ' ';
        Err('move');
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('move');
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} ret=No move={|} ret=No move={|} host=H1 note=abcdefghijk hread={|} line=4/14 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_PLastSetNext()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Last()) + ' ';
        Err('move');
        P.Lines.T.SetValue('zz');
        Err('move');
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} move={|} ret=No move={|} host=H1 note=abcdefghijk hread={|} line=4/zz read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_PSetLastLast()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        P.Lines.T.SetValue('zz');
        Err('move');
        Log += 'ret=' + Format(P.Lines.Last()) + ' ';
        Err('move');
        Log += 'ret=' + Format(P.Lines.Last()) + ' ';
        Err('move');
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('move={StringLengthExceeded|LEN} ret=Yes move={|} ret=Yes move={|} ret=No move={|} host=H1 note=abcdefghijk hread={|} line=4/14 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_HFailPLastNext()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(1, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('ZZ')) + ' ';
        Err('move');
        Log += 'ret=' + Format(P.Lines.Last()) + ' ';
        Err('move');
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} ret=Yes move={|} ret=No move={|} host=H1 note=abcdefghijk hread={|} line=4/14 read={|}  close={Dialog|P7OK} H1()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_PKeyMissNext()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.GoToKey('H1', 99)) + ' ';
        Err('move');
        Log += 'ret=' + Format(P.Lines.Last()) + ' ';
        Err('move');
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} ret=Yes move={|} ret=No move={|} host=H1 note=abcdefghijk hread={|} line=4/14 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Rec_1()
    var
        P: TestPage "LT OVO Card";
        H: Record "LT OVO Head";
    begin
        Data(1, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        H."No." := 'ZZ';
        asserterror P.GoToRecord(H);
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('move={TestRowNotFound|The row does not exist on the TestPage.} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_RecUsed_1()
    var
        P: TestPage "LT OVO Card";
        H: Record "LT OVO Head";
    begin
        Data(1, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        H."No." := 'ZZ';
        Log += 'ret=' + Format(P.GoToRecord(H)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Rec_3()
    var
        P: TestPage "LT OVO Card";
        H: Record "LT OVO Head";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        H."No." := 'ZZ';
        asserterror P.GoToRecord(H);
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('move={TestRowNotFound|The row does not exist on the TestPage.} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_RecUsed_3()
    var
        P: TestPage "LT OVO Card";
        H: Record "LT OVO Head";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        H."No." := 'ZZ';
        Log += 'ret=' + Format(P.GoToRecord(H)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_RecTwice()
    var
        P: TestPage "LT OVO Card";
        H: Record "LT OVO Head";
    begin
        Data(1, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        H."No." := 'ZZ';
        Log += 'ret=' + Format(P.GoToRecord(H)) + ' ';
        Err('move');
        asserterror P.GoToRecord(H);
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} move={TestRowNotFound|The row does not exist on the TestPage.} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;
}
