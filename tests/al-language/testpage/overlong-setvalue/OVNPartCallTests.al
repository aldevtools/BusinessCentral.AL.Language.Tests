// A page holds an entry too long for its own field (al-runner 11383): the first call on a part of the page, the calls after it,
// and FindFirstField on every kind of control.
// The first call on a part saves the host, whatever the call is: the save fails, nothing is raised and the call goes on. From then
// on the part takes no new line and its fields say they are not editable, but SetValue still writes them.
// FindFirstField answers whether the row the page stands on shows the value; an earlier row that shows it too changes nothing.
// LEN stands for the length message. The log of a cell: what each call answers, the last error after it, what the page shows,
// the error of Close, and the stored rows.

codeunit 90956 "LT OVN Part Call Tests"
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
    procedure L_Last()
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=4/14 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Next()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=2/12 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Prev()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Previous()) + ' ';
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
    procedure L_First()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.First()) + ' ';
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_KeyHit()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.GoToKey('H1', 2)) + ' ';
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=2/12 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_KeyMiss()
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
    procedure L_Rec()
    var
        P: TestPage "LT OVO List";
        L: Record "LT OVM Line";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        L.Get('H1', 2);
        Log += 'ret=' + Format(P.Lines.GoToRecord(L)) + ' ';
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=2/12 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_FF()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.FindFirstField(P.Lines.LineNo, 2)) + ' ';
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=2/12 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_FFmiss()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.FindFirstField(P.Lines.LineNo, 99)) + ' ';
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
    procedure L_FN()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.FindNextField(P.Lines.LineNo, 3)) + ' ';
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=3/13 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_FP()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.FindPreviousField(P.Lines.LineNo, 1)) + ' ';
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
    procedure L_New()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.Lines.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVM Lines, Id = 90915.');
    end;

    [Test]
    procedure L_SetFlt()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        P.Lines.Filter.SetFilter(LineNo, '2');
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
        Assert.AreEqual('move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=2/12 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_GetFlt()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Filter.GetFilter(LineNo)) + ' ';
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
        Assert.AreEqual('ret= move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_VErr()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.ValidationErrorCount()) + ' ';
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
        Assert.AreEqual('ret=0 move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Cap()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Caption()) + ' ';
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
        Assert.AreEqual('ret=LT OVM Lines move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Enab()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Enabled()) + ' ';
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_fVal()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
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
        Assert.AreEqual('ret=1 move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_fInt()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.AsInteger()) + ' ';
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
        Assert.AreEqual('ret=1 move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_fAss()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        P.Lines.LineNo.AssertEquals(1);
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
        Assert.AreEqual('move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_fVis()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.T.Visible()) + ' ';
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_fEdt()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.T.Editable()) + ' ';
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
    procedure L_fCap()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.T.Caption()) + ' ';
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
        Assert.AreEqual('ret=T move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_fSet()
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
        Assert.AreEqual('move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/zz read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_ValNext()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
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
        Assert.AreEqual('ret=1 move={StringLengthExceeded|LEN} ret=Yes move={|} host=H1 note=abcdefghijk hread={|} line=2/12 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_FirstNext()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.First()) + ' ';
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} ret=Yes move={|} host=H1 note=abcdefghijk hread={|} line=2/12 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_NextNext()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} ret=Yes move={|} host=H1 note=abcdefghijk hread={|} line=3/13 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_LastPrev()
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
        Log += 'ret=' + Format(P.Lines.Previous()) + ' ';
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} ret=Yes move={|} host=H1 note=abcdefghijk hread={|} line=3/13 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_ValSet()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('move');
        P.Lines.T.SetValue('zz');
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
        Assert.AreEqual('ret=1 move={StringLengthExceeded|LEN} move={|} host=H1 note=abcdefghijk hread={|} line=1/zz read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_ValKey()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('move');
        Log += 'ret=' + Format(P.Lines.GoToKey('H1', 2)) + ' ';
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
        Assert.AreEqual('ret=1 move={StringLengthExceeded|LEN} ret=Yes move={|} host=H1 note=abcdefghijk hread={|} line=2/12 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_NextVal()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('move');
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} ret=2 move={|} host=H1 note=abcdefghijk hread={|} line=2/12 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_FEdt_none()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.T.Editable()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} host=H1 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_PEdt_none()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Editable()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} host=H1 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_New_none()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        ClearLastError();
        P.Lines.New();
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('move={|} host=H1 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_ValFEdt_none()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('move');
        Log += 'ret=' + Format(P.Lines.T.Editable()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=1 move={|} ret=Yes move={|} host=H1 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_ValNew_none()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('move');
        P.Lines.New();
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=1 move={|} move={|} host=H1 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_NextFEdt_none()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('move');
        Log += 'ret=' + Format(P.Lines.T.Editable()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} ret=Yes move={|} host=H1 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_FEdt_ok()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('ok');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.T.Editable()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} host=H1 note=ok hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_PEdt_ok()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('ok');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Editable()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} host=H1 note=ok hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_New_ok()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('ok');
        ClearLastError();
        P.Lines.New();
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('move={|} host=H1 note=ok hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_ValNew_ok()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('ok');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('move');
        P.Lines.New();
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=1 move={|} move={|} host=H1 note=ok hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_FEdt_long()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.T.Editable()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_PEdt_long()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Editable()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_New_long()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.Lines.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVM Lines, Id = 90915.');
    end;

    [Test]
    procedure L_ValFEdt_long()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('move');
        Log += 'ret=' + Format(P.Lines.T.Editable()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=1 move={StringLengthExceeded|LEN} ret=No move={|} host=H1 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_ValNew_long()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('move');
        asserterror P.Lines.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVM Lines, Id = 90915.');
    end;

    [Test]
    procedure L_NextFEdt_long()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('move');
        Log += 'ret=' + Format(P.Lines.T.Editable()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} ret=No move={|} host=H1 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_fSet_store()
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
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        P.Close();
        Err(' close');
        Stored();
        Assert.AreEqual('move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|}  close={|} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_ValSet_store()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('move');
        P.Lines.T.SetValue('zz');
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        P.Close();
        Err(' close');
        Stored();
        Assert.AreEqual('ret=1 move={StringLengthExceeded|LEN} move={|} host=H1 note=abcdefghijk hread={|}  close={|} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_NextSet_store()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('move');
        P.Lines.T.SetValue('zz');
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        P.Close();
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} move={|} host=H1 note=abcdefghijk hread={|}  close={|} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_SetNext_store()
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
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        P.Close();
        Err(' close');
        Stored();
        Assert.AreEqual('move={StringLengthExceeded|LEN} ret=Yes move={|} host=H1 note=abcdefghijk hread={|}  close={|} H1()H2()H3()H1.1=zz;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_ValFlt_store()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('move');
        P.Lines.Filter.SetFilter(LineNo, '2');
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        P.Close();
        Err(' close');
        Stored();
        Assert.AreEqual('ret=1 move={StringLengthExceeded|LEN} move={|} host=H1 note=abcdefghijk hread={|}  close={|} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_SetHost_store()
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
        Log += 'ret=' + Format(P.Next()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        P.Close();
        Err(' close');
        Stored();
        Assert.AreEqual('move={StringLengthExceeded|LEN} ret=No move={|} host=H1 note=abcdefghijk hread={|}  close={|} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_ValHost_store()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('move');
        Log += 'ret=' + Format(P.Next()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        P.Close();
        Err(' close');
        Stored();
        Assert.AreEqual('ret=1 move={StringLengthExceeded|LEN} ret=No move={|} host=H1 note=abcdefghijk hread={|}  close={|} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Last()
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=4/14 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Next()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=2/12 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Prev()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Previous()) + ' ';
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
    procedure C_First()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.First()) + ' ';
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_KeyHit()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.GoToKey('H1', 2)) + ' ';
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=2/12 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_KeyMiss()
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
    procedure C_Rec()
    var
        P: TestPage "LT OVO Card";
        L: Record "LT OVM Line";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        L.Get('H1', 2);
        Log += 'ret=' + Format(P.Lines.GoToRecord(L)) + ' ';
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=2/12 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_FF()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.FindFirstField(P.Lines.LineNo, 2)) + ' ';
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=2/12 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_FFmiss()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.FindFirstField(P.Lines.LineNo, 99)) + ' ';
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
    procedure C_FN()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.FindNextField(P.Lines.LineNo, 3)) + ' ';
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=3/13 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_FP()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.FindPreviousField(P.Lines.LineNo, 1)) + ' ';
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
    procedure C_New()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.Lines.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVM Lines, Id = 90915.');
    end;

    [Test]
    procedure C_SetFlt()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        P.Lines.Filter.SetFilter(LineNo, '2');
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
        Assert.AreEqual('move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=2/12 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_GetFlt()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Filter.GetFilter(LineNo)) + ' ';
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
        Assert.AreEqual('ret= move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_VErr()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.ValidationErrorCount()) + ' ';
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
        Assert.AreEqual('ret=0 move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Cap()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Caption()) + ' ';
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
        Assert.AreEqual('ret=LT OVM Lines move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Enab()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Enabled()) + ' ';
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_fVal()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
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
        Assert.AreEqual('ret=1 move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_fInt()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.AsInteger()) + ' ';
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
        Assert.AreEqual('ret=1 move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_fAss()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        P.Lines.LineNo.AssertEquals(1);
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
        Assert.AreEqual('move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_fVis()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.T.Visible()) + ' ';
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_fEdt()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.T.Editable()) + ' ';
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
    procedure C_fCap()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.T.Caption()) + ' ';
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
        Assert.AreEqual('ret=T move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_fSet()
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
        Assert.AreEqual('move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/zz read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_ValNext()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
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
        Assert.AreEqual('ret=1 move={StringLengthExceeded|LEN} ret=Yes move={|} host=H1 note=abcdefghijk hread={|} line=2/12 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_FirstNext()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.First()) + ' ';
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} ret=Yes move={|} host=H1 note=abcdefghijk hread={|} line=2/12 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_NextNext()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} ret=Yes move={|} host=H1 note=abcdefghijk hread={|} line=3/13 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_LastPrev()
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
        Log += 'ret=' + Format(P.Lines.Previous()) + ' ';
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} ret=Yes move={|} host=H1 note=abcdefghijk hread={|} line=3/13 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_ValSet()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('move');
        P.Lines.T.SetValue('zz');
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
        Assert.AreEqual('ret=1 move={StringLengthExceeded|LEN} move={|} host=H1 note=abcdefghijk hread={|} line=1/zz read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_ValKey()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('move');
        Log += 'ret=' + Format(P.Lines.GoToKey('H1', 2)) + ' ';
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
        Assert.AreEqual('ret=1 move={StringLengthExceeded|LEN} ret=Yes move={|} host=H1 note=abcdefghijk hread={|} line=2/12 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_NextVal()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('move');
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} ret=2 move={|} host=H1 note=abcdefghijk hread={|} line=2/12 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_FEdt_none()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.T.Editable()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} host=H1 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_PEdt_none()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Editable()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} host=H1 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_New_none()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        ClearLastError();
        P.Lines.New();
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('move={|} host=H1 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_ValFEdt_none()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('move');
        Log += 'ret=' + Format(P.Lines.T.Editable()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=1 move={|} ret=Yes move={|} host=H1 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_ValNew_none()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('move');
        P.Lines.New();
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=1 move={|} move={|} host=H1 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_NextFEdt_none()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('move');
        Log += 'ret=' + Format(P.Lines.T.Editable()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} ret=Yes move={|} host=H1 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_FEdt_ok()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('ok');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.T.Editable()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} host=H1 note=ok hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_PEdt_ok()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('ok');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Editable()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} host=H1 note=ok hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_New_ok()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('ok');
        ClearLastError();
        P.Lines.New();
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('move={|} host=H1 note=ok hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_ValNew_ok()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('ok');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('move');
        P.Lines.New();
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=1 move={|} move={|} host=H1 note=ok hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_FEdt_long()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.T.Editable()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_PEdt_long()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Editable()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_New_long()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.Lines.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVM Lines, Id = 90915.');
    end;

    [Test]
    procedure C_ValFEdt_long()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('move');
        Log += 'ret=' + Format(P.Lines.T.Editable()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=1 move={StringLengthExceeded|LEN} ret=No move={|} host=H1 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_ValNew_long()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('move');
        asserterror P.Lines.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVM Lines, Id = 90915.');
    end;

    [Test]
    procedure C_NextFEdt_long()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('move');
        Log += 'ret=' + Format(P.Lines.T.Editable()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} ret=No move={|} host=H1 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_fSet_store()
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
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        P.Close();
        Err(' close');
        Stored();
        Assert.AreEqual('move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|}  close={|} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_ValSet_store()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('move');
        P.Lines.T.SetValue('zz');
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        P.Close();
        Err(' close');
        Stored();
        Assert.AreEqual('ret=1 move={StringLengthExceeded|LEN} move={|} host=H1 note=abcdefghijk hread={|}  close={|} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_NextSet_store()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('move');
        P.Lines.T.SetValue('zz');
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        P.Close();
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} move={|} host=H1 note=abcdefghijk hread={|}  close={|} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_SetNext_store()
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
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        P.Close();
        Err(' close');
        Stored();
        Assert.AreEqual('move={StringLengthExceeded|LEN} ret=Yes move={|} host=H1 note=abcdefghijk hread={|}  close={|} H1()H2()H3()H1.1=zz;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_ValFlt_store()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('move');
        P.Lines.Filter.SetFilter(LineNo, '2');
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        P.Close();
        Err(' close');
        Stored();
        Assert.AreEqual('ret=1 move={StringLengthExceeded|LEN} move={|} host=H1 note=abcdefghijk hread={|}  close={|} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_SetHost_store()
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
        Log += 'ret=' + Format(P.Next()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        P.Close();
        Err(' close');
        Stored();
        Assert.AreEqual('move={StringLengthExceeded|LEN} ret=No move={|} host=H1 note=abcdefghijk hread={|}  close={|} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_ValHost_store()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('move');
        Log += 'ret=' + Format(P.Next()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        P.Close();
        Err(' close');
        Stored();
        Assert.AreEqual('ret=1 move={StringLengthExceeded|LEN} ret=No move={|} host=H1 note=abcdefghijk hread={|}  close={|} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;
}

codeunit 90957 "LT OVN Own Find Tests"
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
    procedure L_Note_H1_own()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, true);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Note, 'abcdefghijk')) + ' ';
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
        Assert.AreEqual('ret=Yes move={|} host=H1 note=abcdefghijk hread={|} line=1/11 read={StringLengthExceeded|LEN}  close={Dialog|P7OK} H1(n1)H2(n2)H3(n3)H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Note_H1_n1()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, true);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Note, 'n1')) + ' ';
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
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1(n1)H2(n2)H3(n3)H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Note_H1_n3()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, true);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Note, 'n3')) + ' ';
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
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1(n1)H2(n2)H3(n3)H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Note_H2_own()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, true);
        P.OpenEdit();
        P.GoToKey('H2');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Note, 'abcdefghijk')) + ' ';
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|} line=1/21 read={|}  close={Dialog|P7OK} H1(n1)H2(n2)H3(n3)H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Note_H2_n2()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, true);
        P.OpenEdit();
        P.GoToKey('H2');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Note, 'n2')) + ' ';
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
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|} line=1/21 read={|}  close={Dialog|P7OK} H1(n1)H2(n2)H3(n3)H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Note_H2_n1()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, true);
        P.OpenEdit();
        P.GoToKey('H2');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Note, 'n1')) + ' ';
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
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|} line=1/21 read={|}  close={Dialog|P7OK} H1(n1)H2(n2)H3(n3)H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Note_H2_n3()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, true);
        P.OpenEdit();
        P.GoToKey('H2');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Note, 'n3')) + ' ';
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
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|} line=1/21 read={|}  close={Dialog|P7OK} H1(n1)H2(n2)H3(n3)H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Expr_H1_XH1()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Expr, 'XH1')) + ' ';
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
        Assert.AreEqual('ret=Yes move={|} host=H1 note=abcdefghijk hread={|} line=1/11 read={StringLengthExceeded|LEN}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Expr_H1_XH3()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Expr, 'XH3')) + ' ';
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
    procedure L_Expr_H2_XH2()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Expr, 'XH2')) + ' ';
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|} line=1/21 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Expr_H2_XH1()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Expr, 'XH1')) + ' ';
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
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|} line=1/21 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Expr_H2_XH3()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Expr, 'XH3')) + ' ';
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
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|} line=1/21 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Expr_H2_XZZ()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Expr, 'XZZ')) + ' ';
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
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|} line=1/21 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Same_H1_C_none()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Same, 'C')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={|} host=H1 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Same_H1_C_long()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Same, 'C')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Same2_H1_CC_none()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Same2, 'CC')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} host=H1 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Same2_H1_CC_long()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Same2, 'CC')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} host=H1 note=abcdefghijk hread={|}  close={TestWrapped|LEN} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Lns_H1_t3_none()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Lns, '3')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={|} host=H1 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Lns_H1_t3_long()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Lns, '3')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Lns_H1_i3_none()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Lns, 3)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} host=H2 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Lns_H1_i3_long()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Lns, 3)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Lns_H1_i4_none()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Lns, 4)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} host=H1 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Lns_H1_i4_long()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Lns, 4)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} host=H1 note=abcdefghijk hread={|}  close={TestWrapped|LEN} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Num_H1_T_none()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Num, true)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} host=H1 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Num_H1_T_long()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Num, true)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} host=H1 note=abcdefghijk hread={|}  close={TestWrapped|LEN} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Num_H1_F_none()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Num, false)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} host=H2 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Num_H1_F_long()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Num, false)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Num_H1_tYes_none()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Num, 'Yes')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={|} host=H1 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Num_H1_tYes_long()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Num, 'Yes')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Same_H2_C_none()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Same, 'C')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={|} host=H2 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Same_H2_C_long()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Same, 'C')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Same2_H2_CC_none()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Same2, 'CC')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} host=H1 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Same2_H2_CC_long()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Same2, 'CC')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Lns_H2_t3_none()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Lns, '3')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={|} host=H2 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Lns_H2_t3_long()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Lns, '3')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Lns_H2_i3_none()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Lns, 3)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} host=H2 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Lns_H2_i3_long()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Lns, 3)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Lns_H2_i4_none()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Lns, 4)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} host=H1 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Lns_H2_i4_long()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Lns, 4)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Num_H2_T_none()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Num, true)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} host=H1 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Num_H2_T_long()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Num, true)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Num_H2_F_none()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Num, false)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} host=H2 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Num_H2_F_long()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Num, false)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Num_H2_tYes_none()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Num, 'Yes')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={|} host=H2 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L_Num_H2_tYes_long()
    var
        P: TestPage "LT OVO Find List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Num, 'Yes')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Note_H1_own()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, true);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Note, 'abcdefghijk')) + ' ';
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1(n1)H2(n2)H3(n3)H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Note_H1_n1()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, true);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Note, 'n1')) + ' ';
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
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1(n1)H2(n2)H3(n3)H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Note_H1_n3()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, true);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Note, 'n3')) + ' ';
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
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1(n1)H2(n2)H3(n3)H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Note_H2_own()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, true);
        P.OpenEdit();
        P.GoToKey('H2');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Note, 'abcdefghijk')) + ' ';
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|} line=1/21 read={|}  close={Dialog|P7OK} H1(n1)H2(n2)H3(n3)H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Note_H2_n2()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, true);
        P.OpenEdit();
        P.GoToKey('H2');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Note, 'n2')) + ' ';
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
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|} line=1/21 read={|}  close={Dialog|P7OK} H1(n1)H2(n2)H3(n3)H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Note_H2_n1()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, true);
        P.OpenEdit();
        P.GoToKey('H2');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Note, 'n1')) + ' ';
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
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|} line=1/21 read={|}  close={Dialog|P7OK} H1(n1)H2(n2)H3(n3)H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Note_H2_n3()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, true);
        P.OpenEdit();
        P.GoToKey('H2');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Note, 'n3')) + ' ';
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
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|} line=1/21 read={|}  close={Dialog|P7OK} H1(n1)H2(n2)H3(n3)H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Expr_H1_XH1()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Expr, 'XH1')) + ' ';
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Expr_H1_XH3()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Expr, 'XH3')) + ' ';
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
    procedure C_Expr_H2_XH2()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Expr, 'XH2')) + ' ';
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|} line=1/21 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Expr_H2_XH1()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Expr, 'XH1')) + ' ';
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
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|} line=1/21 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Expr_H2_XH3()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Expr, 'XH3')) + ' ';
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
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|} line=1/21 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Expr_H2_XZZ()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Expr, 'XZZ')) + ' ';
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
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|} line=1/21 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Same_H1_C_none()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Same, 'C')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={|} host=H1 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Same_H1_C_long()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Same, 'C')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Same2_H1_CC_none()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Same2, 'CC')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} host=H1 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Same2_H1_CC_long()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Same2, 'CC')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Lns_H1_t3_none()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Lns, '3')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={|} host=H1 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Lns_H1_t3_long()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Lns, '3')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Lns_H1_i3_none()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Lns, 3)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} host=H2 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Lns_H1_i3_long()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Lns, 3)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Lns_H1_i4_none()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Lns, 4)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} host=H1 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Lns_H1_i4_long()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Lns, 4)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Num_H1_T_none()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Num, true)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} host=H1 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Num_H1_T_long()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Num, true)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Num_H1_F_none()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Num, false)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} host=H2 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Num_H1_F_long()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Num, false)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Num_H1_tYes_none()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Num, 'Yes')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={|} host=H1 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Num_H1_tYes_long()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Num, 'Yes')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H1 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Same_H2_C_none()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Same, 'C')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={|} host=H2 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Same_H2_C_long()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Same, 'C')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Same2_H2_CC_none()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Same2, 'CC')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} host=H1 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Same2_H2_CC_long()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Same2, 'CC')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Lns_H2_t3_none()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Lns, '3')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={|} host=H2 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Lns_H2_t3_long()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Lns, '3')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Lns_H2_i3_none()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Lns, 3)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} host=H2 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Lns_H2_i3_long()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Lns, 3)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Lns_H2_i4_none()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Lns, 4)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} host=H1 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Lns_H2_i4_long()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Lns, 4)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Num_H2_T_none()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Num, true)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} host=H1 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Num_H2_T_long()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Num, true)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Num_H2_F_none()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Num, false)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={|} host=H2 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Num_H2_F_long()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Num, false)) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Num_H2_tYes_none()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Num, 'Yes')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={|} host=H2 note= hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_Num_H2_tYes_long()
    var
        P: TestPage "LT OVO Find Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H2');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P.Num, 'Yes')) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H2 note=abcdefghijk hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure One_FF_NoIns()
    var
        P: TestPage "LT OVO NoIns List";
    begin
        Data(1, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P."No.", 'ZZ')) + ' ';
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
    procedure One_FFraw_NoIns()
    var
        P: TestPage "LT OVO NoIns List";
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
        Assert.AreEqual('move={TestRowNotFound|The row does not exist on the TestPage.} host=H1 note=abcdefghijk hread={|} line=1/11 read={StringLengthExceeded|LEN}  close={Dialog|P7OK} H1()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure One_FF_Plain()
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
    procedure One_FFraw_Plain()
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
    procedure One_FF_Card()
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
    procedure One_FFraw_Card()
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
    procedure One_Keyraw_NoIns()
    var
        P: TestPage "LT OVO NoIns List";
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
        Assert.AreEqual('move={TestRowNotFound|The row does not exist on the TestPage.} host=H1 note=abcdefghijk hread={|} line=1/11 read={StringLengthExceeded|LEN}  close={Dialog|P7OK} H1()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure One_FN_NoIns()
    var
        P: TestPage "LT OVO NoIns List";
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
        Assert.AreEqual('ret=No move={|} host=H1 note=abcdefghijk hread={|} line=1/11 read={StringLengthExceeded|LEN}  close={Dialog|P7OK} H1()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Big_Plain_First()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue(12345678901L);
        ClearLastError();
        Log += 'ret=' + Format(P.First()) + ' ';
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
        Assert.AreEqual('ret=Yes move={|} host=H1 note=12345678901 hread={|} line=1/11 read={StringLengthExceeded|LEN}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Big_Plain_Next()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue(12345678901L);
        ClearLastError();
        Log += 'ret=' + Format(P.Next()) + ' ';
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
        Assert.AreEqual('ret=No move={StringLengthExceeded|LEN} host=H1 note=12345678901 hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Big_Plain_Same1()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue(12345678901L);
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H1')) + ' ';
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
        Assert.AreEqual('ret=Yes move={|} host=H1 note=12345678901 hread={|} line=1/11 read={StringLengthExceeded|LEN}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Big_Plain_FF()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue(12345678901L);
        ClearLastError();
        Log += 'ret=' + Format(P.FindFirstField(P."No.", 'H1')) + ' ';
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
        Assert.AreEqual('ret=Yes move={|} host=H1 note=12345678901 hread={|} line=1/11 read={StringLengthExceeded|LEN}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Big_Plain_PVal()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue(12345678901L);
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=1 move={StringLengthExceeded|LEN} host=H1 note=12345678901 hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Big_Plain_Close()
    var
        P: TestPage "LT OVO List";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue(12345678901L);
        ClearLastError();
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('host=H1 note=12345678901 hread={|}  close={TestWrapped|LEN} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Big_Card_First()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue(12345678901L);
        ClearLastError();
        Log += 'ret=' + Format(P.First()) + ' ';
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H1 note=12345678901 hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Big_Card_Same1()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue(12345678901L);
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H1')) + ' ';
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
        Assert.AreEqual('ret=Yes move={StringLengthExceeded|LEN} host=H1 note=12345678901 hread={|} line=1/11 read={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Big_Card_PVal()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue(12345678901L);
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('move');
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('ret=1 move={StringLengthExceeded|LEN} host=H1 note=12345678901 hread={|}  close={Dialog|P7OK} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Big_Card_Close()
    var
        P: TestPage "LT OVO Card";
    begin
        Data(3, false);
        P.OpenEdit();
        P.GoToKey('H1');
        P.Note.SetValue(12345678901L);
        ClearLastError();
        Log += 'host=' + P."No.".Value() + ' note=' + P.Note.Value() + ' ';
        Err('hread');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Stored();
        Assert.AreEqual('host=H1 note=12345678901 hread={|}  close={TestWrapped|LEN} H1()H2()H3()H1.1=11;H1.2=12;H1.3=13;H1.4=14;', Log.TrimEnd(), 'what the test saw');
    end;
}

page 90958 "LT OVO Find List"
{
    PageType = List;
    SourceTable = "LT OVO Head";
    ApplicationArea = All;
    layout { area(Content) { repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } field(Expr; 'X' + Rec."No.") { ApplicationArea = All; } field(Same; 'C') { ApplicationArea = All; } field(Same2; 'CC') { ApplicationArea = All; } field(Num; Rec."No." <> 'H2') { ApplicationArea = All; } field(Lns; Rec.Lns) { ApplicationArea = All; } } part(Lines; "LT OVM Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); } } }
}

page 90959 "LT OVO Find Card"
{
    PageType = Card;
    SourceTable = "LT OVO Head";
    ApplicationArea = All;
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } field(Note; Rec.Note) { ApplicationArea = All; } field(Expr; 'X' + Rec."No.") { ApplicationArea = All; } field(Same; 'C') { ApplicationArea = All; } field(Same2; 'CC') { ApplicationArea = All; } field(Num; Rec."No." <> 'H2') { ApplicationArea = All; } field(Lns; Rec.Lns) { ApplicationArea = All; } part(Lines; "LT OVM Lines") { ApplicationArea = All; SubPageLink = Doc = field("No."); } } }
}
