// A page holds an entry too long for its own field (al-runner 11383), and the test makes the first call on a part of the page.
// That call saves the host, which fails; a ConfirmationDialog and a part without a source table keep the entry. The later
// calls of a cell show what the part answers afterwards.
// The log of a cell: what each call answers (ret=), the last error after it, the stored rows (db=, end=), what the page shows
// (host=, line=) and the error of Close. LEN stands for the length message. Expected texts: BC 28.5.
//
// Left out as repetitions (6 cells): same page, same kind of call, same text in BC. Kept cell = the ones it stands for.
// Draft_FldL_New_long = FldL_New_long
// Draft_NoLL_New_long = NoLL_New_long
// Draft_FldC_New_long = FldC_New_long
// Draft_NoLC_New_long = NoLC_New_long
// EmptyC_Next_long = EmptyC_Last_long
// EmptyL_Next_long = EmptyL_Last_long

codeunit 91104 "LT OVN First Call Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Text;

    local procedure Data(Rows: Integer)
    var
        H: Record "LT OVR Head";
        L: Record "LT OVR Line";
        N: Integer;
        M: Integer;
    begin
        H.DeleteAll();
        L.DeleteAll();
        for N := 1 to Rows do begin
            H."No." := 'H' + Format(N);
            H.Note := '';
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

    local procedure EmptyData()
    var
        H: Record "LT OVR Head";
        L: Record "LT OVR Line";
        N: Integer;
    begin
        H.DeleteAll();
        L.DeleteAll();
        for N := 1 to 3 do begin
            H."No." := 'H' + Format(N);
            H.Insert();
        end;
        Commit();
        Log := '';
    end;

    local procedure Err(Tag: Text)
    var
        T: Text;
    begin
        case GetLastErrorCode() of
            '':
                T := CopyStr(GetLastErrorText(), 1, 60);
            'StringLengthExceeded':
                T := 'LEN';
            'TestRowNotFound':
                T := 'ROW';
            'DB:ClientInsertDenied':
                // cut before the Id of the page, which depends on the object ids of this app
                T := GetLastErrorCode() + '|' + CopyStr(GetLastErrorText(), 1, StrPos(GetLastErrorText(), ', Id = ') - 1);
            else
                T := GetLastErrorCode() + '|' + CopyStr(GetLastErrorText(), 1, 70);
        end;
        Log += Tag + '{' + T + '} ';
        ClearLastError();
    end;

    local procedure Stored(Tag: Text)
    var
        H: Record "LT OVR Head";
    begin
        Log += Tag;
        if H.FindSet() then
            repeat
                Log += H."No." + '(' + H.Note + ')';
            until H.Next() = 0;
        Log += ' ';
    end;

    local procedure Lines(Tag: Text)
    var
        L: Record "LT OVR Line";
    begin
        Log += Tag;
        L.SetRange(Doc, 'H1');
        if L.FindSet() then
            repeat
                Log += Format(L.LineNo) + '(' + L.T + ')';
            until L.Next() = 0;
        Log += ' ';
    end;

    // The Id of the page is cut off, so that the text does not depend on the object ids of this app.
    local procedure Short(Message: Text): Text
    begin
        if StrPos(Message, ', Id = ') > 0 then
            exit(CopyStr(Message, 1, StrPos(Message, ', Id = ') - 1));
        exit(CopyStr(Message, 1, 60));
    end;

    [Test]
    procedure Draft_FldL_Val_long()
    var
        P: TestPage "LT OVR FldL";
    begin
        Data(3);
        P.OpenEdit();
        P.New();
        P."No.".SetValue('H9');
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H9 ret= m{LEN} db=H1()H2()H3()H9() host=H9/abcdefghijk h{} line= r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Draft_NoLL_Val_long()
    var
        P: TestPage "LT OVR NoLL";
    begin
        Data(3);
        P.OpenEdit();
        P.New();
        P."No.".SetValue('H9');
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H9 ret=1 m{LEN} db=H1()H2()H3()H9() host=H9/abcdefghijk h{} line=1 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Draft_FldL_New_long()
    var
        P: TestPage "LT OVR FldL";
    begin
        Data(3);
        P.OpenEdit();
        P.New();
        P."No.".SetValue('H9');
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.Lines.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVR Lines, Id = 91061.');
    end;

    [Test]
    procedure Draft_NoLL_New_long()
    var
        P: TestPage "LT OVR NoLL";
    begin
        Data(3);
        P.OpenEdit();
        P.New();
        P."No.".SetValue('H9');
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.Lines.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVR Lines, Id = 91061.');
    end;

    [Test]
    procedure Draft_FldL_Next_long()
    var
        P: TestPage "LT OVR FldL";
    begin
        Data(3);
        P.OpenEdit();
        P.New();
        P."No.".SetValue('H9');
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H9 ret=No m{LEN} db=H1()H2()H3()H9() host=H9/abcdefghijk h{} line= r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Draft_NoLL_Next_long()
    var
        P: TestPage "LT OVR NoLL";
    begin
        Data(3);
        P.OpenEdit();
        P.New();
        P."No.".SetValue('H9');
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H9 ret=Yes m{LEN} db=H1()H2()H3()H9() host=H9/abcdefghijk h{} line=2 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Draft_FldC_Val_long()
    var
        P: TestPage "LT OVR FldC";
    begin
        Data(3);
        P.OpenEdit();
        P.New();
        P."No.".SetValue('H9');
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H9 ret= m{LEN} db=H1()H2()H3()H9() host=H9/abcdefghijk h{} line= r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Draft_NoLC_Val_long()
    var
        P: TestPage "LT OVR NoLC";
    begin
        Data(3);
        P.OpenEdit();
        P.New();
        P."No.".SetValue('H9');
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H9 ret=1 m{LEN} db=H1()H2()H3()H9() host=H9/abcdefghijk h{} line=1 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Draft_FldC_New_long()
    var
        P: TestPage "LT OVR FldC";
    begin
        Data(3);
        P.OpenEdit();
        P.New();
        P."No.".SetValue('H9');
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.Lines.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVR Lines, Id = 91061.');
    end;

    [Test]
    procedure Draft_NoLC_New_long()
    var
        P: TestPage "LT OVR NoLC";
    begin
        Data(3);
        P.OpenEdit();
        P.New();
        P."No.".SetValue('H9');
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.Lines.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVR Lines, Id = 91061.');
    end;

    [Test]
    procedure Draft_FldC_Next_long()
    var
        P: TestPage "LT OVR FldC";
    begin
        Data(3);
        P.OpenEdit();
        P.New();
        P."No.".SetValue('H9');
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H9 ret=No m{LEN} db=H1()H2()H3()H9() host=H9/abcdefghijk h{} line= r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Draft_NoLC_Next_long()
    var
        P: TestPage "LT OVR NoLC";
    begin
        Data(3);
        P.OpenEdit();
        P.New();
        P."No.".SetValue('H9');
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H9 ret=Yes m{LEN} db=H1()H2()H3()H9() host=H9/abcdefghijk h{} line=2 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldL_Val_long()
    var
        P: TestPage "LT OVR FldL";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=1 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldL_Next_long()
    var
        P: TestPage "LT OVR FldL";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=Yes m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=2 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure NoLL_Val_long()
    var
        P: TestPage "LT OVR NoLL";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=1 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure NoLL_Next_long()
    var
        P: TestPage "LT OVR NoLL";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=Yes m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=2 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure CstL_Val_long()
    var
        P: TestPage "LT OVR CstL";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=1 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure CstL_New_long()
    var
        P: TestPage "LT OVR CstL";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.Lines.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVR Lines, Id = 91061.');
    end;

    [Test]
    procedure CstL_Next_long()
    var
        P: TestPage "LT OVR CstL";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=Yes m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=2 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FltL_Val_long()
    var
        P: TestPage "LT OVR FltL";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=1 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FltL_New_long()
    var
        P: TestPage "LT OVR FltL";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.Lines.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVR Lines, Id = 91061.');
    end;

    [Test]
    procedure FltL_Next_long()
    var
        P: TestPage "LT OVR FltL";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=Yes m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=2 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure TmpPL_Val_long()
    var
        P: TestPage "LT OVR TmpPL";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=3 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=3 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure TmpPL_New_long()
    var
        P: TestPage "LT OVR TmpPL";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.Lines.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVR TmpLines, Id = 91062.');
    end;

    [Test]
    procedure TmpPL_Next_long()
    var
        P: TestPage "LT OVR TmpPL";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=No m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=3 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure VarL_Val_long()
    var
        P: TestPage "LT OVR VarL";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=0 m{} db=H1()H2()H3() host=H1/abcdefghijk h{} line=0 r{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldC_Val_long()
    var
        P: TestPage "LT OVR FldC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=1 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldC_Next_long()
    var
        P: TestPage "LT OVR FldC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=Yes m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=2 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure NoLC_Val_long()
    var
        P: TestPage "LT OVR NoLC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=1 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure NoLC_Next_long()
    var
        P: TestPage "LT OVR NoLC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=Yes m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=2 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure CstC_Val_long()
    var
        P: TestPage "LT OVR CstC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=1 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure CstC_New_long()
    var
        P: TestPage "LT OVR CstC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.Lines.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVR Lines, Id = 91061.');
    end;

    [Test]
    procedure CstC_Next_long()
    var
        P: TestPage "LT OVR CstC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=Yes m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=2 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FltC_Val_long()
    var
        P: TestPage "LT OVR FltC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=1 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FltC_New_long()
    var
        P: TestPage "LT OVR FltC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.Lines.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVR Lines, Id = 91061.');
    end;

    [Test]
    procedure FltC_Next_long()
    var
        P: TestPage "LT OVR FltC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=Yes m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=2 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure TmpPC_Val_long()
    var
        P: TestPage "LT OVR TmpPC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=3 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=3 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure TmpPC_New_long()
    var
        P: TestPage "LT OVR TmpPC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.Lines.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVR TmpLines, Id = 91062.');
    end;

    [Test]
    procedure TmpPC_Next_long()
    var
        P: TestPage "LT OVR TmpPC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=No m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=3 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure VarC_Val_long()
    var
        P: TestPage "LT OVR VarC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=0 m{} db=H1()H2()H3() host=H1/abcdefghijk h{} line=0 r{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldD_Val_long()
    var
        P: TestPage "LT OVR FldD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=1 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldD_New_long()
    var
        P: TestPage "LT OVR FldD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.Lines.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVR Lines, Id = 91061.');
    end;

    [Test]
    procedure FldD_Next_long()
    var
        P: TestPage "LT OVR FldD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=Yes m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=2 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure NoLD_Val_long()
    var
        P: TestPage "LT OVR NoLD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=1 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure NoLD_New_long()
    var
        P: TestPage "LT OVR NoLD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.Lines.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVR Lines, Id = 91061.');
    end;

    [Test]
    procedure NoLD_Next_long()
    var
        P: TestPage "LT OVR NoLD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=Yes m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=2 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldCD_Val_long()
    var
        P: TestPage "LT OVR FldCD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} db=H1()H2()H3() host=H1/abcdefghijk h{} line=1 r{} close{TestWrapped|One or more errors occurred while closing the page.\\The length of the} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldCD_New_long()
    var
        P: TestPage "LT OVR FldCD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        P.Lines.New();
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 m{} db=H1()H2()H3() host=H1/abcdefghijk h{} line=0 r{} close{TestWrapped|One or more errors occurred while closing the page.\\The length of the} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldCD_Next_long()
    var
        P: TestPage "LT OVR FldCD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=Yes m{} db=H1()H2()H3() host=H1/abcdefghijk h{} line=2 r{} close{TestWrapped|One or more errors occurred while closing the page.\\The length of the} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure NoLCD_Val_long()
    var
        P: TestPage "LT OVR NoLCD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} db=H1()H2()H3() host=H1/abcdefghijk h{} line=1 r{} close{TestWrapped|One or more errors occurred while closing the page.\\The length of the} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure NoLCD_New_long()
    var
        P: TestPage "LT OVR NoLCD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        P.Lines.New();
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 m{} db=H1()H2()H3() host=H1/abcdefghijk h{} line=0 r{} close{TestWrapped|One or more errors occurred while closing the page.\\The length of the} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure NoLCD_Next_long()
    var
        P: TestPage "LT OVR NoLCD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=Yes m{} db=H1()H2()H3() host=H1/abcdefghijk h{} line=2 r{} close{TestWrapped|One or more errors occurred while closing the page.\\The length of the} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldSD_Val_long()
    var
        P: TestPage "LT OVR FldSD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=1 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldSD_New_long()
    var
        P: TestPage "LT OVR FldSD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.Lines.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVR Lines, Id = 91061.');
    end;

    [Test]
    procedure FldSD_Next_long()
    var
        P: TestPage "LT OVR FldSD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=Yes m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=2 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure NoLSD_Val_long()
    var
        P: TestPage "LT OVR NoLSD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=1 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure NoLSD_New_long()
    var
        P: TestPage "LT OVR NoLSD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.Lines.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVR Lines, Id = 91061.');
    end;

    [Test]
    procedure NoLSD_Next_long()
    var
        P: TestPage "LT OVR NoLSD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=Yes m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=2 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldW_Val_long()
    var
        P: TestPage "LT OVR FldW";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=1 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldW_New_long()
    var
        P: TestPage "LT OVR FldW";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.Lines.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVR Lines, Id = 91061.');
    end;

    [Test]
    procedure FldW_Next_long()
    var
        P: TestPage "LT OVR FldW";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=Yes m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=2 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure NoLW_Val_long()
    var
        P: TestPage "LT OVR NoLW";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=1 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure NoLW_New_long()
    var
        P: TestPage "LT OVR NoLW";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.Lines.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVR Lines, Id = 91061.');
    end;

    [Test]
    procedure NoLW_Next_long()
    var
        P: TestPage "LT OVR NoLW";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=Yes m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=2 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldLP_Val_long()
    var
        P: TestPage "LT OVR FldLP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=1 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldLP_New_long()
    var
        P: TestPage "LT OVR FldLP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.Lines.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVR Lines, Id = 91061.');
    end;

    [Test]
    procedure FldLP_Next_long()
    var
        P: TestPage "LT OVR FldLP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=Yes m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=2 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure NoLLP_Val_long()
    var
        P: TestPage "LT OVR NoLLP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=1 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure NoLLP_New_long()
    var
        P: TestPage "LT OVR NoLLP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.Lines.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVR Lines, Id = 91061.');
    end;

    [Test]
    procedure NoLLP_Next_long()
    var
        P: TestPage "LT OVR NoLLP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=Yes m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=2 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldNP_Val_long()
    var
        P: TestPage "LT OVR FldNP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=1 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldNP_New_long()
    var
        P: TestPage "LT OVR FldNP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        P.Lines.New();
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=0 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldNP_Next_long()
    var
        P: TestPage "LT OVR FldNP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=Yes m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=2 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldCD_No_long()
    var
        P: TestPage "LT OVR FldCD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.No().Invoke();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} db=H1()H2()H3() host=H1/abcdefghijk h{} line=1 r{} close{TestWrapped|One or more errors occurred while closing the page.\\The length of the} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldCD_NoNoCall_long()
    var
        P: TestPage "LT OVR FldCD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.No().Invoke();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|One or more errors occurred while closing the page.\\The length of the} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldSD_OK_long()
    var
        P: TestPage "LT OVR FldSD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.OK().Invoke();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=1 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldSD_OKNoCall_long()
    var
        P: TestPage "LT OVR FldSD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.OK().Invoke();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldSD_Cancel_long()
    var
        P: TestPage "LT OVR FldSD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Cancel().Invoke();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=1 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldSD_CancelNoCall_long()
    var
        P: TestPage "LT OVR FldSD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Cancel().Invoke();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure TmpL_Val_long()
    var
        P: TestPage "LT OVR TmpL";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=1 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure TmpL_New_long()
    var
        P: TestPage "LT OVR TmpL";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.Lines.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVR Lines, Id = 91061.');
    end;

    [Test]
    procedure TmpL_Next_long()
    var
        P: TestPage "LT OVR TmpL";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=Yes m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=2 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure TmpC_Val_long()
    var
        P: TestPage "LT OVR TmpC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=1 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure TmpC_New_long()
    var
        P: TestPage "LT OVR TmpC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.Lines.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVR Lines, Id = 91061.');
    end;

    [Test]
    procedure TmpC_Next_long()
    var
        P: TestPage "LT OVR TmpC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        Log += 'line=' + P.Lines.LineNo.Value() + ' ';
        Err('r');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=Yes m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} line=2 r{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_L_V1SV2_long()
    var
        P: TestPage "LT OVR TwoL";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines2.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_L_V1SN2_long()
    var
        P: TestPage "LT OVR TwoL";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.Lines2.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVR Lines, Id = 91061.');
    end;

    [Test]
    procedure Two_L_V1SX2_long()
    var
        P: TestPage "LT OVR TwoL";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines2.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} ret=Yes m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_L_V1SV1_long()
    var
        P: TestPage "LT OVR TwoL";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} ret=1 m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_L_V1SN1_long()
    var
        P: TestPage "LT OVR TwoL";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        P.Lines.New();
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_L_SV2_long()
    var
        P: TestPage "LT OVR TwoL";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines2.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_L_SV1V2_long()
    var
        P: TestPage "LT OVR TwoL";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Log += 'ret=' + Format(P.Lines2.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} ret=1 m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_L_SV1N2_long()
    var
        P: TestPage "LT OVR TwoL";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        asserterror P.Lines2.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVR Lines, Id = 91061.');
    end;

    [Test]
    procedure Two_L_SV1X2_long()
    var
        P: TestPage "LT OVR TwoL";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Log += 'ret=' + Format(P.Lines2.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} ret=Yes m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_L_V2SV1_long()
    var
        P: TestPage "LT OVR TwoL";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines2.LineNo.Value()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_L_X1SV2_long()
    var
        P: TestPage "LT OVR TwoL";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines2.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=Yes m{} ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_L_V1HSV1_long()
    var
        P: TestPage "LT OVR TwoL";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        P.Next();
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} m{} ret=1 m{} db=H1()H2()H3() host=H2/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_L_V1HSV2_long()
    var
        P: TestPage "LT OVR TwoL";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        P.Next();
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines2.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} m{} ret=1 m{LEN} db=H1()H2()H3() host=H2/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_C_V1SV2_long()
    var
        P: TestPage "LT OVR TwoC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines2.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_C_V1SN2_long()
    var
        P: TestPage "LT OVR TwoC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.Lines2.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVR Lines, Id = 91061.');
    end;

    [Test]
    procedure Two_C_V1SX2_long()
    var
        P: TestPage "LT OVR TwoC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines2.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} ret=Yes m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_C_V1SV1_long()
    var
        P: TestPage "LT OVR TwoC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} ret=1 m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_C_V1SN1_long()
    var
        P: TestPage "LT OVR TwoC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        P.Lines.New();
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_C_SV2_long()
    var
        P: TestPage "LT OVR TwoC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines2.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_C_SV1V2_long()
    var
        P: TestPage "LT OVR TwoC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Log += 'ret=' + Format(P.Lines2.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} ret=1 m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_C_SV1N2_long()
    var
        P: TestPage "LT OVR TwoC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        asserterror P.Lines2.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVR Lines, Id = 91061.');
    end;

    [Test]
    procedure Two_C_SV1X2_long()
    var
        P: TestPage "LT OVR TwoC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Log += 'ret=' + Format(P.Lines2.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} ret=Yes m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_C_V2SV1_long()
    var
        P: TestPage "LT OVR TwoC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines2.LineNo.Value()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_C_X1SV2_long()
    var
        P: TestPage "LT OVR TwoC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines2.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=Yes m{} ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_C_V1HSV1_long()
    var
        P: TestPage "LT OVR TwoC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        P.Next();
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} m{} ret=1 m{} db=H1()H2()H3() host=H2/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_C_V1HSV2_long()
    var
        P: TestPage "LT OVR TwoC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        P.Next();
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines2.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} m{} ret=1 m{LEN} db=H1()H2()H3() host=H2/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_D_V1SV2_long()
    var
        P: TestPage "LT OVR TwoD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines2.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_D_V1SN2_long()
    var
        P: TestPage "LT OVR TwoD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.Lines2.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVR Lines, Id = 91061.');
    end;

    [Test]
    procedure Two_D_V1SX2_long()
    var
        P: TestPage "LT OVR TwoD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines2.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} ret=Yes m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_D_V1SV1_long()
    var
        P: TestPage "LT OVR TwoD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} ret=1 m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_D_V1SN1_long()
    var
        P: TestPage "LT OVR TwoD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        P.Lines.New();
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_D_SV2_long()
    var
        P: TestPage "LT OVR TwoD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines2.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_D_SV1V2_long()
    var
        P: TestPage "LT OVR TwoD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Log += 'ret=' + Format(P.Lines2.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} ret=1 m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_D_SV1N2_long()
    var
        P: TestPage "LT OVR TwoD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        asserterror P.Lines2.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVR Lines, Id = 91061.');
    end;

    [Test]
    procedure Two_D_SV1X2_long()
    var
        P: TestPage "LT OVR TwoD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Log += 'ret=' + Format(P.Lines2.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} ret=Yes m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_D_V2SV1_long()
    var
        P: TestPage "LT OVR TwoD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines2.LineNo.Value()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_D_X1SV2_long()
    var
        P: TestPage "LT OVR TwoD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines2.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=Yes m{} ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_D_V1HSV1_long()
    var
        P: TestPage "LT OVR TwoD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        P.Next();
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} m{} ret=1 m{} db=H1()H2()H3() host=H2/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_D_V1HSV2_long()
    var
        P: TestPage "LT OVR TwoD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        P.Next();
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines2.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} m{} ret=1 m{LEN} db=H1()H2()H3() host=H2/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_CD_V1SV2_long()
    var
        P: TestPage "LT OVR TwoCD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines2.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} ret=1 m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|One or more errors occurred while closing the page.\\The length of the} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_CD_V1SN2_long()
    var
        P: TestPage "LT OVR TwoCD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        P.Lines2.New();
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|One or more errors occurred while closing the page.\\The length of the} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_CD_V1SX2_long()
    var
        P: TestPage "LT OVR TwoCD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines2.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} ret=Yes m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|One or more errors occurred while closing the page.\\The length of the} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_CD_V1SV1_long()
    var
        P: TestPage "LT OVR TwoCD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} ret=1 m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|One or more errors occurred while closing the page.\\The length of the} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_CD_V1SN1_long()
    var
        P: TestPage "LT OVR TwoCD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        P.Lines.New();
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|One or more errors occurred while closing the page.\\The length of the} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_CD_SV2_long()
    var
        P: TestPage "LT OVR TwoCD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines2.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|One or more errors occurred while closing the page.\\The length of the} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_CD_SV1V2_long()
    var
        P: TestPage "LT OVR TwoCD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Log += 'ret=' + Format(P.Lines2.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} ret=1 m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|One or more errors occurred while closing the page.\\The length of the} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_CD_SV1N2_long()
    var
        P: TestPage "LT OVR TwoCD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        P.Lines2.New();
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|One or more errors occurred while closing the page.\\The length of the} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_CD_SV1X2_long()
    var
        P: TestPage "LT OVR TwoCD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Log += 'ret=' + Format(P.Lines2.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} ret=Yes m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|One or more errors occurred while closing the page.\\The length of the} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_CD_V2SV1_long()
    var
        P: TestPage "LT OVR TwoCD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines2.LineNo.Value()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} ret=1 m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|One or more errors occurred while closing the page.\\The length of the} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_CD_X1SV2_long()
    var
        P: TestPage "LT OVR TwoCD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines2.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=Yes m{} ret=1 m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|One or more errors occurred while closing the page.\\The length of the} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_SD_V1SV2_long()
    var
        P: TestPage "LT OVR TwoSD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines2.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_SD_V1SN2_long()
    var
        P: TestPage "LT OVR TwoSD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror P.Lines2.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVR Lines, Id = 91061.');
    end;

    [Test]
    procedure Two_SD_V1SX2_long()
    var
        P: TestPage "LT OVR TwoSD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines2.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} ret=Yes m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_SD_V1SV1_long()
    var
        P: TestPage "LT OVR TwoSD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} ret=1 m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_SD_V1SN1_long()
    var
        P: TestPage "LT OVR TwoSD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        P.Lines.New();
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_SD_SV2_long()
    var
        P: TestPage "LT OVR TwoSD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines2.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_SD_SV1V2_long()
    var
        P: TestPage "LT OVR TwoSD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Log += 'ret=' + Format(P.Lines2.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} ret=1 m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_SD_SV1N2_long()
    var
        P: TestPage "LT OVR TwoSD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        asserterror P.Lines2.New();
        Assert.ExpectedErrorCode('DB:ClientInsertDenied');
        Assert.ExpectedError('New method failed because Insert is not allowed. Page = LT OVR Lines, Id = 91061.');
    end;

    [Test]
    procedure Two_SD_SV1X2_long()
    var
        P: TestPage "LT OVR TwoSD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Log += 'ret=' + Format(P.Lines2.Next()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{LEN} ret=Yes m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_SD_V2SV1_long()
    var
        P: TestPage "LT OVR TwoSD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines2.LineNo.Value()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=1 m{} ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Two_SD_X1SV2_long()
    var
        P: TestPage "LT OVR TwoSD";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        Log += 'ret=' + Format(P.Lines.Next()) + ' ';
        Err('m');
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Lines2.LineNo.Value()) + ' ';
        Err('m');
        Stored('db=');
        Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Assert.AreEqual('at=H1 ret=Yes m{} ret=1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldNP_PEd_long()
    var
        P: TestPage "LT OVR FldNP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.LineNo.Editable()) + ' ';
            Err('PEd');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=Yes PEd{LEN} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldNP_PTEd_long()
    var
        P: TestPage "LT OVR FldNP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.T.Editable()) + ' ';
            Err('PTEd');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=Yes PTEd{LEN} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldNP_PValPEd_long()
    var
        P: TestPage "LT OVR FldNP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
            Err('PVal');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.LineNo.Editable()) + ' ';
            Err('PEd');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=1 PVal{LEN} r{Dialog|P7OK} ret=Yes PEd{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldNP_PValPTEd_long()
    var
        P: TestPage "LT OVR FldNP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
            Err('PVal');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.T.Editable()) + ' ';
            Err('PTEd');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=1 PVal{LEN} r{Dialog|P7OK} ret=Yes PTEd{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldNP_PValPLastPNext_long()
    var
        P: TestPage "LT OVR FldNP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
            Err('PVal');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.Last()) + ' ';
            Err('PLast');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.Next()) + ' ';
            Err('PNext');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=1 PVal{LEN} r{Dialog|P7OK} ret=Yes PLast{} r{Dialog|P7OK} ret=Yes PNext{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldNP_PLastPNext_long()
    var
        P: TestPage "LT OVR FldNP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.Last()) + ' ';
            Err('PLast');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.Next()) + ' ';
            Err('PNext');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=Yes PLast{LEN} r{Dialog|P7OK} ret=Yes PNext{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldNP_PNewPEd_long()
    var
        P: TestPage "LT OVR FldNP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.Lines.New();
            Err('PNew');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.LineNo.Editable()) + ' ';
            Err('PEd');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} PNew{LEN} r{Dialog|P7OK} ret=Yes PEd{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldNP_PNewPTEd_long()
    var
        P: TestPage "LT OVR FldNP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.Lines.New();
            Err('PNew');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.T.Editable()) + ' ';
            Err('PTEd');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} PNew{LEN} r{Dialog|P7OK} ret=Yes PTEd{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldNP_PNewPT_long()
    var
        P: TestPage "LT OVR FldNP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.Lines.New();
            Err('PNew');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.T.Value()) + ' ';
            Err('PT');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} PNew{LEN} r{Dialog|P7OK} ret= PT{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldNP_PValPNewPTEd_long()
    var
        P: TestPage "LT OVR FldNP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
            Err('PVal');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.Lines.New();
            Err('PNew');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.T.Editable()) + ' ';
            Err('PTEd');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=1 PVal{LEN} r{Dialog|P7OK} PNew{} r{Dialog|P7OK} ret=Yes PTEd{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldNP_PValPSetPT_long()
    var
        P: TestPage "LT OVR FldNP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
            Err('PVal');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.Lines.T.SetValue('ab');
            Err('PSet');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.T.Value()) + ' ';
            Err('PT');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=1 PVal{LEN} r{Dialog|P7OK} PSet{} r{Dialog|P7OK} ret=ab PT{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldNP_PNewPNoPT_long()
    var
        P: TestPage "LT OVR FldNP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.Lines.New();
            Err('PNew');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.Lines.LineNo.SetValue(9);
            Err('PNo');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.T.Value()) + ' ';
            Err('PT');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} PNew{LEN} r{Dialog|P7OK} PNo{} r{Dialog|P7OK} ret= PT{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldNP_PNewPNext_long()
    var
        P: TestPage "LT OVR FldNP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.Lines.New();
            Err('PNew');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.Next()) + ' ';
            Err('PNext');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} PNew{LEN} r{Dialog|P7OK} ret=No PNext{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldNP_PLastPNextPNextPT_long()
    var
        P: TestPage "LT OVR FldNP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.Last()) + ' ';
            Err('PLast');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.Next()) + ' ';
            Err('PNext');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.Next()) + ' ';
            Err('PNext');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.T.Value()) + ' ';
            Err('PT');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=Yes PLast{LEN} r{Dialog|P7OK} ret=Yes PNext{} r{Dialog|P7OK} ret=No PNext{} r{Dialog|P7OK} ret= PT{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure NoLNP_PEd_long()
    var
        P: TestPage "LT OVR NoLNP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.LineNo.Editable()) + ' ';
            Err('PEd');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=Yes PEd{LEN} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure NoLNP_PTEd_long()
    var
        P: TestPage "LT OVR NoLNP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.T.Editable()) + ' ';
            Err('PTEd');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=Yes PTEd{LEN} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure NoLNP_PValPEd_long()
    var
        P: TestPage "LT OVR NoLNP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
            Err('PVal');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.LineNo.Editable()) + ' ';
            Err('PEd');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=1 PVal{LEN} r{Dialog|P7OK} ret=Yes PEd{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure NoLNP_PValPTEd_long()
    var
        P: TestPage "LT OVR NoLNP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
            Err('PVal');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.T.Editable()) + ' ';
            Err('PTEd');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=1 PVal{LEN} r{Dialog|P7OK} ret=Yes PTEd{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure NoLNP_PValPLastPNext_long()
    var
        P: TestPage "LT OVR NoLNP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
            Err('PVal');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.Last()) + ' ';
            Err('PLast');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.Next()) + ' ';
            Err('PNext');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=1 PVal{LEN} r{Dialog|P7OK} ret=Yes PLast{} r{Dialog|P7OK} ret=Yes PNext{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure NoLNP_PLastPNext_long()
    var
        P: TestPage "LT OVR NoLNP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.Last()) + ' ';
            Err('PLast');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.Next()) + ' ';
            Err('PNext');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=Yes PLast{LEN} r{Dialog|P7OK} ret=Yes PNext{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure NoLNP_PNewPEd_long()
    var
        P: TestPage "LT OVR NoLNP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.Lines.New();
            Err('PNew');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.LineNo.Editable()) + ' ';
            Err('PEd');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} PNew{LEN} r{Dialog|P7OK} ret=Yes PEd{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure NoLNP_PNewPTEd_long()
    var
        P: TestPage "LT OVR NoLNP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.Lines.New();
            Err('PNew');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.T.Editable()) + ' ';
            Err('PTEd');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} PNew{LEN} r{Dialog|P7OK} ret=Yes PTEd{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure NoLNP_PNewPT_long()
    var
        P: TestPage "LT OVR NoLNP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.Lines.New();
            Err('PNew');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.T.Value()) + ' ';
            Err('PT');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} PNew{LEN} r{Dialog|P7OK} ret= PT{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure NoLNP_PValPNewPTEd_long()
    var
        P: TestPage "LT OVR NoLNP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
            Err('PVal');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.Lines.New();
            Err('PNew');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.T.Editable()) + ' ';
            Err('PTEd');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=1 PVal{LEN} r{Dialog|P7OK} PNew{} r{Dialog|P7OK} ret=Yes PTEd{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure NoLNP_PValPSetPT_long()
    var
        P: TestPage "LT OVR NoLNP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
            Err('PVal');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.Lines.T.SetValue('ab');
            Err('PSet');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.T.Value()) + ' ';
            Err('PT');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=1 PVal{LEN} r{Dialog|P7OK} PSet{} r{Dialog|P7OK} ret=ab PT{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure NoLNP_PNewPNoPT_long()
    var
        P: TestPage "LT OVR NoLNP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.Lines.New();
            Err('PNew');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.Lines.LineNo.SetValue(9);
            Err('PNo');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.T.Value()) + ' ';
            Err('PT');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} PNew{LEN} r{Dialog|P7OK} PNo{} r{Dialog|P7OK} ret= PT{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure NoLNP_PNewPNext_long()
    var
        P: TestPage "LT OVR NoLNP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.Lines.New();
            Err('PNew');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.Next()) + ' ';
            Err('PNext');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} PNew{LEN} r{Dialog|P7OK} ret=No PNext{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure NoLNP_PLastPNextPNextPT_long()
    var
        P: TestPage "LT OVR NoLNP";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.Last()) + ' ';
            Err('PLast');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.Next()) + ' ';
            Err('PNext');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.Next()) + ' ';
            Err('PNext');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.T.Value()) + ' ';
            Err('PT');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=Yes PLast{LEN} r{Dialog|P7OK} ret=Yes PNext{} r{Dialog|P7OK} ret=No PNext{} r{Dialog|P7OK} ret= PT{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldC_PEd_long()
    var
        P: TestPage "LT OVR FldC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.LineNo.Editable()) + ' ';
            Err('PEd');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=No PEd{LEN} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldC_PTEd_long()
    var
        P: TestPage "LT OVR FldC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.T.Editable()) + ' ';
            Err('PTEd');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=No PTEd{LEN} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldC_PValPEd_long()
    var
        P: TestPage "LT OVR FldC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
            Err('PVal');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.LineNo.Editable()) + ' ';
            Err('PEd');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=1 PVal{LEN} r{Dialog|P7OK} ret=No PEd{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldC_PValPTEd_long()
    var
        P: TestPage "LT OVR FldC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
            Err('PVal');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.T.Editable()) + ' ';
            Err('PTEd');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=1 PVal{LEN} r{Dialog|P7OK} ret=No PTEd{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldC_PValPLastPNext_long()
    var
        P: TestPage "LT OVR FldC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
            Err('PVal');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.Last()) + ' ';
            Err('PLast');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.Next()) + ' ';
            Err('PNext');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=1 PVal{LEN} r{Dialog|P7OK} ret=Yes PLast{} r{Dialog|P7OK} ret=No PNext{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldC_PLastPNext_long()
    var
        P: TestPage "LT OVR FldC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.Last()) + ' ';
            Err('PLast');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.Next()) + ' ';
            Err('PNext');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=Yes PLast{LEN} r{Dialog|P7OK} ret=No PNext{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldC_PNewPEd_long()
    var
        P: TestPage "LT OVR FldC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.Lines.New();
            Err('PNew');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.LineNo.Editable()) + ' ';
            Err('PEd');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR Lines} ret=No PEd{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldC_PNewPTEd_long()
    var
        P: TestPage "LT OVR FldC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.Lines.New();
            Err('PNew');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.T.Editable()) + ' ';
            Err('PTEd');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR Lines} ret=No PTEd{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldC_PNewPT_long()
    var
        P: TestPage "LT OVR FldC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.Lines.New();
            Err('PNew');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.T.Value()) + ' ';
            Err('PT');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR Lines} ret=11 PT{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldC_PValPNewPTEd_long()
    var
        P: TestPage "LT OVR FldC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
            Err('PVal');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.Lines.New();
            Err('PNew');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.T.Editable()) + ' ';
            Err('PTEd');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=1 PVal{LEN} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR Lines} ret=No PTEd{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldC_PValPSetPT_long()
    var
        P: TestPage "LT OVR FldC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
            Err('PVal');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.Lines.T.SetValue('ab');
            Err('PSet');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.T.Value()) + ' ';
            Err('PT');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=1 PVal{LEN} r{Dialog|P7OK} PSet{} r{Dialog|P7OK} ret=ab PT{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldC_PNewPNoPT_long()
    var
        P: TestPage "LT OVR FldC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.Lines.New();
            Err('PNew');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.Lines.LineNo.SetValue(9);
            Err('PNo');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.T.Value()) + ' ';
            Err('PT');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR Lines} PNo{} r{Dialog|P7OK} ret=11 PT{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldC_PNewPNext_long()
    var
        P: TestPage "LT OVR FldC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.Lines.New();
            Err('PNew');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.Next()) + ' ';
            Err('PNext');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR Lines} ret=Yes PNext{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure FldC_PLastPNextPNextPT_long()
    var
        P: TestPage "LT OVR FldC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        asserterror begin
            P.Note.SetValue('abcdefghijk');
            Err('Long');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.Last()) + ' ';
            Err('PLast');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.Next()) + ' ';
            Err('PNext');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.Next()) + ' ';
            Err('PNext');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Lines.T.Value()) + ' ';
            Err('PT');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
        Lines('lines=');
        asserterror begin
            Log += 'host=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Error('P7OK');
        end;
        Err('h');
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err('close');
        Stored('end=');
        Lines('lines=');
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=Yes PLast{LEN} r{Dialog|P7OK} ret=No PNext{} r{Dialog|P7OK} ret=No PNext{} r{Dialog|P7OK} ret=14 PT{} r{Dialog|P7OK} db=H1()H2()H3() lines=1(11)2(12)3(13)4(14) host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3() lines=1(11)2(12)3(13)4(14)', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EmptyC_Val_long()
    var
        P: TestPage "LT OVR FldC";
        L: Record "LT OVR Line";
    begin
        EmptyData();
        P.OpenEdit();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror begin
            Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
            Log += 'err=' + CopyStr(GetLastErrorText(), 1, 30) + ' ';
            Error('P7OK');
        end;
        Log += Short(GetLastErrorText()) + ' ';
        ClearLastError();
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' host=' + P.Note.Value() + ' ';
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Log += Short(GetLastErrorText()) + ' lines=' + Format(L.Count());
        Assert.AreEqual('ret= err=The length of the string is 11 P7OK line=/ host=abcdefghijk P7OK lines=0', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EmptyC_Next_long()
    var
        P: TestPage "LT OVR FldC";
        L: Record "LT OVR Line";
    begin
        EmptyData();
        P.OpenEdit();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror begin
            Log += 'ret=' + Format(P.Lines.Next()) + ' ';
            Log += 'err=' + CopyStr(GetLastErrorText(), 1, 30) + ' ';
            Error('P7OK');
        end;
        Log += Short(GetLastErrorText()) + ' ';
        ClearLastError();
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' host=' + P.Note.Value() + ' ';
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Log += Short(GetLastErrorText()) + ' lines=' + Format(L.Count());
        Assert.AreEqual('ret=No err=The length of the string is 11 P7OK line=/ host=abcdefghijk P7OK lines=0', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EmptyC_New_long()
    var
        P: TestPage "LT OVR FldC";
        L: Record "LT OVR Line";
    begin
        EmptyData();
        P.OpenEdit();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror begin
            P.Lines.New();
            Log += 'err=' + CopyStr(GetLastErrorText(), 1, 30) + ' ';
            Error('P7OK');
        end;
        Log += Short(GetLastErrorText()) + ' ';
        ClearLastError();
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' host=' + P.Note.Value() + ' ';
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Log += Short(GetLastErrorText()) + ' lines=' + Format(L.Count());
        Assert.AreEqual('New method failed because Insert is not allowed. Page = LT OVR Lines line=/ host=abcdefghijk P7OK lines=0', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EmptyC_Set_long()
    var
        P: TestPage "LT OVR FldC";
        L: Record "LT OVR Line";
    begin
        EmptyData();
        P.OpenEdit();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror begin
            P.Lines.T.SetValue('ab');
            Log += 'err=' + CopyStr(GetLastErrorText(), 1, 30) + ' ';
            Error('P7OK');
        end;
        Log += Short(GetLastErrorText()) + ' ';
        ClearLastError();
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' host=' + P.Note.Value() + ' ';
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Log += Short(GetLastErrorText()) + ' lines=' + Format(L.Count());
        Assert.AreEqual('The row does not exist on the TestPage. line=/ host=abcdefghijk P7OK lines=0', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EmptyC_Ed_long()
    var
        P: TestPage "LT OVR FldC";
        L: Record "LT OVR Line";
    begin
        EmptyData();
        P.OpenEdit();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror begin
            Log += 'ret=' + Format(P.Lines.T.Editable()) + ' ';
            Log += 'err=' + CopyStr(GetLastErrorText(), 1, 30) + ' ';
            Error('P7OK');
        end;
        Log += Short(GetLastErrorText()) + ' ';
        ClearLastError();
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' host=' + P.Note.Value() + ' ';
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Log += Short(GetLastErrorText()) + ' lines=' + Format(L.Count());
        Assert.AreEqual('ret=No err=The length of the string is 11 P7OK line=/ host=abcdefghijk P7OK lines=0', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EmptyL_Val_long()
    var
        P: TestPage "LT OVR FldL";
        L: Record "LT OVR Line";
    begin
        EmptyData();
        P.OpenEdit();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror begin
            Log += 'ret=' + Format(P.Lines.LineNo.Value()) + ' ';
            Log += 'err=' + CopyStr(GetLastErrorText(), 1, 30) + ' ';
            Error('P7OK');
        end;
        Log += Short(GetLastErrorText()) + ' ';
        ClearLastError();
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' host=' + P.Note.Value() + ' ';
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Log += Short(GetLastErrorText()) + ' lines=' + Format(L.Count());
        Assert.AreEqual('ret= err=The length of the string is 11 P7OK line=/ host=abcdefghijk P7OK lines=0', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EmptyL_Next_long()
    var
        P: TestPage "LT OVR FldL";
        L: Record "LT OVR Line";
    begin
        EmptyData();
        P.OpenEdit();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror begin
            Log += 'ret=' + Format(P.Lines.Next()) + ' ';
            Log += 'err=' + CopyStr(GetLastErrorText(), 1, 30) + ' ';
            Error('P7OK');
        end;
        Log += Short(GetLastErrorText()) + ' ';
        ClearLastError();
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' host=' + P.Note.Value() + ' ';
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Log += Short(GetLastErrorText()) + ' lines=' + Format(L.Count());
        Assert.AreEqual('ret=No err=The length of the string is 11 P7OK line=/ host=abcdefghijk P7OK lines=0', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EmptyL_New_long()
    var
        P: TestPage "LT OVR FldL";
        L: Record "LT OVR Line";
    begin
        EmptyData();
        P.OpenEdit();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror begin
            P.Lines.New();
            Log += 'err=' + CopyStr(GetLastErrorText(), 1, 30) + ' ';
            Error('P7OK');
        end;
        Log += Short(GetLastErrorText()) + ' ';
        ClearLastError();
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' host=' + P.Note.Value() + ' ';
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Log += Short(GetLastErrorText()) + ' lines=' + Format(L.Count());
        Assert.AreEqual('New method failed because Insert is not allowed. Page = LT OVR Lines line=/ host=abcdefghijk P7OK lines=0', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EmptyL_Set_long()
    var
        P: TestPage "LT OVR FldL";
        L: Record "LT OVR Line";
    begin
        EmptyData();
        P.OpenEdit();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror begin
            P.Lines.T.SetValue('ab');
            Log += 'err=' + CopyStr(GetLastErrorText(), 1, 30) + ' ';
            Error('P7OK');
        end;
        Log += Short(GetLastErrorText()) + ' ';
        ClearLastError();
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' host=' + P.Note.Value() + ' ';
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Log += Short(GetLastErrorText()) + ' lines=' + Format(L.Count());
        Assert.AreEqual('The row does not exist on the TestPage. line=/ host=abcdefghijk P7OK lines=0', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EmptyL_Ed_long()
    var
        P: TestPage "LT OVR FldL";
        L: Record "LT OVR Line";
    begin
        EmptyData();
        P.OpenEdit();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        asserterror begin
            Log += 'ret=' + Format(P.Lines.T.Editable()) + ' ';
            Log += 'err=' + CopyStr(GetLastErrorText(), 1, 30) + ' ';
            Error('P7OK');
        end;
        Log += Short(GetLastErrorText()) + ' ';
        ClearLastError();
        Log += 'line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' host=' + P.Note.Value() + ' ';
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Log += Short(GetLastErrorText()) + ' lines=' + Format(L.Count());
        Assert.AreEqual('ret=No err=The length of the string is 11 P7OK line=/ host=abcdefghijk P7OK lines=0', Log.TrimEnd(), 'what the test saw');
    end;
}
