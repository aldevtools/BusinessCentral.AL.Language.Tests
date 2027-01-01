// A page holds an entry too long for its own field (al-runner 11383), and New() is called where InsertAllowed is false.
// The log of a cell: what each call answers (ret=), the last error after it, the stored rows (db=, end=), what the page shows
// (host=, line=) and the error of Close. LEN stands for the length message. Expected texts: BC 28.5.

codeunit 91105 "LT OVN New Denied Tests"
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

    [Test]
    procedure L3_New_long()
    var
        P: TestPage "LT OVR NIL";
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
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NIL} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L1_New_long()
    var
        P: TestPage "LT OVR NIL";
    begin
        Data(1);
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
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NIL} db=H1() host=H1/abcdefghijk h{Dialog|P7OK} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L3_NewRead_long()
    var
        P: TestPage "LT OVR NIL";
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
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'now=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Err('Read');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NIL} now=H1/abcdefghijk Read{} r{Dialog|P7OK} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L3_NewNew_long()
    var
        P: TestPage "LT OVR NIL";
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
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NIL} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NIL} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L1_NewNew_long()
    var
        P: TestPage "LT OVR NIL";
    begin
        Data(1);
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
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NIL} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NIL} db=H1() host=H1/abcdefghijk h{Dialog|P7OK} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L3_NewNext_long()
    var
        P: TestPage "LT OVR NIL";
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
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Next()) + ' ';
            Err('Next');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NIL} ret=No Next{LEN} r{Dialog|P7OK} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L3_NewOk_long()
    var
        P: TestPage "LT OVR NIL";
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
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.Note.SetValue('ok');
            Err('Ok');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NIL} Ok{} r{Dialog|P7OK} db=H1()H2()H3() host=H1/ok h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L3_NextNew_long()
    var
        P: TestPage "LT OVR NIL";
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
            Log += 'ret=' + Format(P.Next()) + ' ';
            Err('Next');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=No Next{LEN} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NIL} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L3_FirstNew_long()
    var
        P: TestPage "LT OVR NIL";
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
            Log += 'ret=' + Format(P.First()) + ' ';
            Err('First');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=Yes First{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NIL} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure L3_KeyNew_long()
    var
        P: TestPage "LT OVR NIL";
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
            Log += 'ret=' + Format(P.GoToKey('H2')) + ' ';
            Err('Key');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=No Key{LEN} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NIL} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C3_New_long()
    var
        P: TestPage "LT OVR NIC";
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
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NIC - H1} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C1_New_long()
    var
        P: TestPage "LT OVR NIC";
    begin
        Data(1);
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
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NIC - H1} db=H1() host=H1/abcdefghijk h{Dialog|P7OK} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C3_NewRead_long()
    var
        P: TestPage "LT OVR NIC";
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
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'now=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Err('Read');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NIC - H1} now=H1/abcdefghijk Read{} r{Dialog|P7OK} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C3_NewNew_long()
    var
        P: TestPage "LT OVR NIC";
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
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NIC - H1} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NIC - H1} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C1_NewNew_long()
    var
        P: TestPage "LT OVR NIC";
    begin
        Data(1);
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
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NIC - H1} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NIC - H1} db=H1() host=H1/abcdefghijk h{Dialog|P7OK} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C3_NewNext_long()
    var
        P: TestPage "LT OVR NIC";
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
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Next()) + ' ';
            Err('Next');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NIC - H1} ret=No Next{LEN} r{Dialog|P7OK} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C3_NewOk_long()
    var
        P: TestPage "LT OVR NIC";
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
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.Note.SetValue('ok');
            Err('Ok');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NIC - H1} Ok{} r{Dialog|P7OK} db=H1()H2()H3() host=H1/ok h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C3_NextNew_long()
    var
        P: TestPage "LT OVR NIC";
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
            Log += 'ret=' + Format(P.Next()) + ' ';
            Err('Next');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=No Next{LEN} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NIC - H1} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C3_FirstNew_long()
    var
        P: TestPage "LT OVR NIC";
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
            Log += 'ret=' + Format(P.First()) + ' ';
            Err('First');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=Yes First{LEN} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NIC - H1} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C3_KeyNew_long()
    var
        P: TestPage "LT OVR NIC";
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
            Log += 'ret=' + Format(P.GoToKey('H2')) + ' ';
            Err('Key');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=No Key{LEN} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NIC - H1} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure D3_New_long()
    var
        P: TestPage "LT OVR NID";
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
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NID - H1} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure D3_NewRead_long()
    var
        P: TestPage "LT OVR NID";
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
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'now=' + P."No.".Value() + '/' + P.Note.Value() + ' ';
            Err('Read');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NID - H1} now=H1/abcdefghijk Read{} r{Dialog|P7OK} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure D3_NewNew_long()
    var
        P: TestPage "LT OVR NID";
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
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NID - H1} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NID - H1} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure D3_NewNext_long()
    var
        P: TestPage "LT OVR NID";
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
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            Log += 'ret=' + Format(P.Next()) + ' ';
            Err('Next');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NID - H1} ret=No Next{LEN} r{Dialog|P7OK} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure D3_NewOk_long()
    var
        P: TestPage "LT OVR NID";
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
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.Note.SetValue('ok');
            Err('Ok');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NID - H1} Ok{} r{Dialog|P7OK} db=H1()H2()H3() host=H1/ok h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure D3_NextNew_long()
    var
        P: TestPage "LT OVR NID";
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
            Log += 'ret=' + Format(P.Next()) + ' ';
            Err('Next');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=No Next{LEN} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NID - H1} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure D3_FirstNew_long()
    var
        P: TestPage "LT OVR NID";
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
            Log += 'ret=' + Format(P.First()) + ' ';
            Err('First');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=Yes First{LEN} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NID - H1} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure D3_KeyNew_long()
    var
        P: TestPage "LT OVR NID";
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
            Log += 'ret=' + Format(P.GoToKey('H2')) + ' ';
            Err('Key');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=No Key{LEN} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NID - H1} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure CD3_New_long()
    var
        P: TestPage "LT OVR NICD";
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
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NICD - H1} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{TestWrapped|One or more errors occurred while closing the page.\\The length of the} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure CD3_NewNew_long()
    var
        P: TestPage "LT OVR NICD";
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
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NICD - H1} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NICD - H1} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{TestWrapped|One or more errors occurred while closing the page.\\The length of the} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure CD3_NextNew_long()
    var
        P: TestPage "LT OVR NICD";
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
            Log += 'ret=' + Format(P.Next()) + ' ';
            Err('Next');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=Yes Next{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NICD - H2} db=H1()H2()H3() host=H2/ h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure SD3_New_long()
    var
        P: TestPage "LT OVR NISD";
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
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NISD - H1} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure SD3_NewNew_long()
    var
        P: TestPage "LT OVR NISD";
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
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NISD - H1} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NISD - H1} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure SD3_NextNew_long()
    var
        P: TestPage "LT OVR NISD";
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
            Log += 'ret=' + Format(P.Next()) + ' ';
            Err('Next');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=No Next{LEN} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NISD - H1} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure W3_New_long()
    var
        P: TestPage "LT OVR NIW";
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
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NIW} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure W3_NewNew_long()
    var
        P: TestPage "LT OVR NIW";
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
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NIW} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NIW} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure W3_NextNew_long()
    var
        P: TestPage "LT OVR NIW";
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
            Log += 'ret=' + Format(P.Next()) + ' ';
            Err('Next');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=No Next{LEN} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NIW} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure LP3_New_long()
    var
        P: TestPage "LT OVR NILP";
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
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NILP - H1} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure LP3_NewNew_long()
    var
        P: TestPage "LT OVR NILP";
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
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NILP - H1} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NILP - H1} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure LP3_NextNew_long()
    var
        P: TestPage "LT OVR NILP";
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
            Log += 'ret=' + Format(P.Next()) + ' ';
            Err('Next');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=No Next{LEN} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NILP - H1} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure NP3_New_long()
    var
        P: TestPage "LT OVR NINP";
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
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NINP} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure NP3_NewNew_long()
    var
        P: TestPage "LT OVR NINP";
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
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NINP} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NINP} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure NP3_NextNew_long()
    var
        P: TestPage "LT OVR NINP";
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
            Log += 'ret=' + Format(P.Next()) + ' ';
            Err('Next');
            Error('P7OK');
        end;
        Err('r');
        asserterror begin
            P.New();
            Err('New');
            Error('P7OK');
        end;
        Err('r');
        Stored('db=');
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
        Assert.AreEqual('at=H1 Long{} r{Dialog|P7OK} ret=No Next{LEN} r{Dialog|P7OK} r{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NINP} db=H1()H2()H3() host=H1/abcdefghijk h{Dialog|P7OK} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;
}
