// A page holds an entry too long for its own field (al-runner 11383), and the list has OnFindRecord or OnNextRecord triggers.
// The rows that the triggers serve decide whether a call saves the page or keeps the entry, not the rows of the table.
// The log of a cell: what each call answers (ret=), the last error after it, the stored rows (db=, end=), what the page shows
// (host=, line=) and the error of Close. LEN stands for the length message. Expected texts: BC 28.5.
//
// Left out as repetitions (102 cells): same page, same kind of call, same text in BC. Kept cell = the ones it stands for.
// Buf1_KeyOth_long = Buf1_KeyMiss_long, Buf1_FFoth_long, Buf1_FFmiss_long
// Buf1_KeyOwn_long = Buf1_RecOwn_long, Buf1_FFown_long
// Buf1C_Next_long = Buf1C_Prev_long
// Buf1C_First_long = Buf1C_Last_long
// Buf1C_KeyOth_long = Buf1C_KeyMiss_long, Buf1C_FFoth_long, Buf1C_FFmiss_long
// Buf1C_KeyOwn_long = Buf1C_RecOwn_long, Buf1C_FFown_long
// Buf1C_FNoth_long = Buf1C_FPoth_long
// Buf1NI_Next_long = Buf1NI_Prev_long
// Buf1NI_First_long = Buf1NI_Last_long
// Buf1NI_KeyOth_long = Buf1NI_KeyMiss_long, Buf1NI_FFoth_long, Buf1NI_FFmiss_long
// Buf1NI_KeyOwn_long = Buf1NI_RecOwn_long, Buf1NI_FFown_long
// Buf1NI_FNoth_long = Buf1NI_FPoth_long
// BufM_KeyOth_long = BufM_KeyMiss_long, BufM_FFoth_long, BufM_FFmiss_long
// BufM_KeyOwn_long = BufM_RecOwn_long, BufM_FFown_long
// BufMC_Next_long = BufMC_Prev_long
// BufMC_First_long = BufMC_Last_long
// BufMC_KeyOth_long = BufMC_KeyMiss_long, BufMC_FFoth_long, BufMC_FFmiss_long
// BufMC_KeyOwn_long = BufMC_RecOwn_long, BufMC_FFown_long
// BufMC_FNoth_long = BufMC_FPoth_long
// BufMNI_KeyOth_long = BufMNI_KeyMiss_long, BufMNI_FFoth_long, BufMNI_FFmiss_long
// BufMNI_KeyOwn_long = BufMNI_RecOwn_long, BufMNI_FFown_long
// EndF_KeyOth_long = EndF_KeyMiss_long, EndF_FFoth_long, EndF_FFmiss_long
// EndF_KeyOwn_long = EndF_RecOwn_long, EndF_FFown_long
// EndN_KeyOth_long = EndN_KeyMiss_long, EndN_FFoth_long, EndN_FFmiss_long, Mid_EndN_KeyOwn_long, Mid_EndN_FFown_long
// EndN_KeyOwn_long = EndN_RecOwn_long, EndN_FFown_long, Mid_EndN_KeyOth_long
// EndNC_Next_long = EndNC_Prev_long
// EndNC_First_long = EndNC_Last_long
// EndNC_KeyOth_long = EndNC_KeyMiss_long, EndNC_FFoth_long, EndNC_FFmiss_long
// EndNC_KeyOwn_long = EndNC_RecOwn_long, EndNC_FFown_long
// EndNC_FNoth_long = EndNC_FPoth_long
// EndNNI_Next_long = EndNNI_Prev_long
// EndNNI_First_long = EndNNI_Last_long
// EndNNI_KeyOth_long = EndNNI_KeyMiss_long, EndNNI_FFoth_long, EndNNI_FFmiss_long
// EndNNI_KeyOwn_long = EndNNI_RecOwn_long, EndNNI_FFown_long
// EndNNI_FNoth_long = EndNNI_FPoth_long
// Mid_EndP_Prev_long = Mid_EndP_First_long, Mid_EndP_Next_long
// Mid_EndP_KeyOth_long = Mid_EndP_KeyMiss_long, Mid_EndP_FFoth_long
// Mid_EndP_KeyOwn_long = Mid_EndP_FFown_long
// Mid_Buf2_Next_long = Mid_Buf2_Prev_long, Mid_Buf2_First_long
// Mid_Buf2_KeyOth_long = Mid_Buf2_KeyMiss_long, Mid_Buf2_FFoth_long
// Mid_Buf2_KeyOwn_long = Mid_Buf2_RecOwn_long, Mid_Buf2_FFown_long
// EndN_Prev_long = Mid_EndN_Prev_long
// EndN_First_long = Mid_EndN_First_long
// EndN_Next_long = Mid_EndN_Next_long
// EndN_Last_long = Mid_EndN_Last_long
// EndN_FPoth_long = Mid_EndN_FPoth_long
// Mid_Skip_Prev_long = Mid_Skip_Next_long, Mid_Skip_First_long
// Mid_Pass_Prev_long = Mid_Pass_First_long, Mid_Pass_Next_long
// Mid_Pass_KeyOth_long = Mid_Pass_KeyMiss_long
// Mid_EndF_Prev_long = Mid_EndF_First_long, Mid_EndF_Next_long
// Mid_EndF_KeyOwn_long = Mid_EndF_FFown_long
// Pass_KeyOth_long = Pass_KeyMiss_long, Pass_FFoth_long, Pass_FFmiss_long
// Pass_KeyOwn_long = Pass_RecOwn_long, Pass_FFown_long
// Skip_KeyOth_long = Skip_KeyMiss_long, Skip_FFoth_long, Skip_FFmiss_long
// Skip_KeyOwn_long = Skip_RecOwn_long, Skip_FFown_long

codeunit 91103 "LT OVN Row Trigger Tests"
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
    procedure Buf1_Next_long()
    var
        P: TestPage "LT OVR Buf1";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Next()) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Buf1_Prev_long()
    var
        P: TestPage "LT OVR Buf1";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Previous()) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Buf1_First_long()
    var
        P: TestPage "LT OVR Buf1";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.First()) + ' ';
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
        Assert.AreEqual('at=H1 ret=Yes m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Buf1_Last_long()
    var
        P: TestPage "LT OVR Buf1";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Last()) + ' ';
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
        Assert.AreEqual('at=H1 ret=Yes m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Buf1_KeyOwn_long()
    var
        P: TestPage "LT OVR Buf1";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H1')) + ' ';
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
        Assert.AreEqual('at=H1 ret=Yes m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Buf1_KeyOth_long()
    var
        P: TestPage "LT OVR Buf1";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H2')) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Buf1_FNoth_long()
    var
        P: TestPage "LT OVR Buf1";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindNextField(P."No.", 'H2')) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Buf1_FPoth_long()
    var
        P: TestPage "LT OVR Buf1";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindPreviousField(P."No.", 'H2')) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Buf1_New_long()
    var
        P: TestPage "LT OVR Buf1";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        P.New();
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
        Assert.AreEqual('at=H1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Buf1C_Next_long()
    var
        P: TestPage "LT OVR Buf1C";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Next()) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Buf1C_First_long()
    var
        P: TestPage "LT OVR Buf1C";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.First()) + ' ';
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
        Assert.AreEqual('at=H1 ret=Yes m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Buf1C_KeyOwn_long()
    var
        P: TestPage "LT OVR Buf1C";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H1')) + ' ';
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
        Assert.AreEqual('at=H1 ret=Yes m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Buf1C_KeyOth_long()
    var
        P: TestPage "LT OVR Buf1C";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H2')) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Buf1C_FNoth_long()
    var
        P: TestPage "LT OVR Buf1C";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindNextField(P."No.", 'H2')) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Buf1C_New_long()
    var
        P: TestPage "LT OVR Buf1C";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        P.New();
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
        Assert.AreEqual('at=H1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Buf1NI_Next_long()
    var
        P: TestPage "LT OVR Buf1NI";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Next()) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Buf1NI_First_long()
    var
        P: TestPage "LT OVR Buf1NI";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.First()) + ' ';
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
        Assert.AreEqual('at=H1 ret=Yes m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Buf1NI_KeyOwn_long()
    var
        P: TestPage "LT OVR Buf1NI";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H1')) + ' ';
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
        Assert.AreEqual('at=H1 ret=Yes m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Buf1NI_KeyOth_long()
    var
        P: TestPage "LT OVR Buf1NI";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H2')) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Buf1NI_FNoth_long()
    var
        P: TestPage "LT OVR Buf1NI";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindNextField(P."No.", 'H2')) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure BufM_Next_long()
    var
        P: TestPage "LT OVR BufM";
    begin
        Data(1);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Next()) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{LEN} db=H1() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure BufM_Prev_long()
    var
        P: TestPage "LT OVR BufM";
    begin
        Data(1);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Previous()) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{} db=H1() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure BufM_First_long()
    var
        P: TestPage "LT OVR BufM";
    begin
        Data(1);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.First()) + ' ';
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
        Assert.AreEqual('at=H1 ret=Yes m{} db=H1() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure BufM_Last_long()
    var
        P: TestPage "LT OVR BufM";
    begin
        Data(1);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Last()) + ' ';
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
        Assert.AreEqual('at=H1 ret=Yes m{LEN} db=H1() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure BufM_KeyOwn_long()
    var
        P: TestPage "LT OVR BufM";
    begin
        Data(1);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H1')) + ' ';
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
        Assert.AreEqual('at=H1 ret=Yes m{} db=H1() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure BufM_KeyOth_long()
    var
        P: TestPage "LT OVR BufM";
    begin
        Data(1);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H2')) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{LEN} db=H1() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure BufM_FNoth_long()
    var
        P: TestPage "LT OVR BufM";
    begin
        Data(1);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindNextField(P."No.", 'H2')) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{LEN} db=H1() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure BufM_FPoth_long()
    var
        P: TestPage "LT OVR BufM";
    begin
        Data(1);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindPreviousField(P."No.", 'H2')) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{} db=H1() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure BufM_New_long()
    var
        P: TestPage "LT OVR BufM";
    begin
        Data(1);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        P.New();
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
        Assert.AreEqual('at=H1 m{LEN} db=H1() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure BufMC_Next_long()
    var
        P: TestPage "LT OVR BufMC";
    begin
        Data(1);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Next()) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{LEN} db=H1() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure BufMC_First_long()
    var
        P: TestPage "LT OVR BufMC";
    begin
        Data(1);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.First()) + ' ';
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
        Assert.AreEqual('at=H1 ret=Yes m{LEN} db=H1() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure BufMC_KeyOwn_long()
    var
        P: TestPage "LT OVR BufMC";
    begin
        Data(1);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H1')) + ' ';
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
        Assert.AreEqual('at=H1 ret=Yes m{LEN} db=H1() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure BufMC_KeyOth_long()
    var
        P: TestPage "LT OVR BufMC";
    begin
        Data(1);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H2')) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{LEN} db=H1() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure BufMC_FNoth_long()
    var
        P: TestPage "LT OVR BufMC";
    begin
        Data(1);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindNextField(P."No.", 'H2')) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{LEN} db=H1() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure BufMC_New_long()
    var
        P: TestPage "LT OVR BufMC";
    begin
        Data(1);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        P.New();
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
        Assert.AreEqual('at=H1 m{LEN} db=H1() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure BufMNI_Next_long()
    var
        P: TestPage "LT OVR BufMNI";
    begin
        Data(1);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Next()) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{LEN} db=H1() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure BufMNI_Prev_long()
    var
        P: TestPage "LT OVR BufMNI";
    begin
        Data(1);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Previous()) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{} db=H1() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure BufMNI_First_long()
    var
        P: TestPage "LT OVR BufMNI";
    begin
        Data(1);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.First()) + ' ';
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
        Assert.AreEqual('at=H1 ret=Yes m{} db=H1() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure BufMNI_Last_long()
    var
        P: TestPage "LT OVR BufMNI";
    begin
        Data(1);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Last()) + ' ';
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
        Assert.AreEqual('at=H1 ret=Yes m{LEN} db=H1() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure BufMNI_KeyOwn_long()
    var
        P: TestPage "LT OVR BufMNI";
    begin
        Data(1);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H1')) + ' ';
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
        Assert.AreEqual('at=H1 ret=Yes m{} db=H1() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure BufMNI_KeyOth_long()
    var
        P: TestPage "LT OVR BufMNI";
    begin
        Data(1);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H2')) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{LEN} db=H1() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure BufMNI_FNoth_long()
    var
        P: TestPage "LT OVR BufMNI";
    begin
        Data(1);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindNextField(P."No.", 'H2')) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{LEN} db=H1() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure BufMNI_FPoth_long()
    var
        P: TestPage "LT OVR BufMNI";
    begin
        Data(1);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindPreviousField(P."No.", 'H2')) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{} db=H1() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EndF_Next_long()
    var
        P: TestPage "LT OVR EndF";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Next()) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EndF_Prev_long()
    var
        P: TestPage "LT OVR EndF";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Previous()) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EndF_First_long()
    var
        P: TestPage "LT OVR EndF";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.First()) + ' ';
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
        Assert.AreEqual('at=H1 ret=Yes m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EndF_Last_long()
    var
        P: TestPage "LT OVR EndF";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Last()) + ' ';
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
        Assert.AreEqual('at=H1 ret=Yes m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EndF_KeyOwn_long()
    var
        P: TestPage "LT OVR EndF";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H1')) + ' ';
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
        Assert.AreEqual('at=H1 ret=Yes m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EndF_KeyOth_long()
    var
        P: TestPage "LT OVR EndF";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H2')) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EndF_FNoth_long()
    var
        P: TestPage "LT OVR EndF";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindNextField(P."No.", 'H2')) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EndF_FPoth_long()
    var
        P: TestPage "LT OVR EndF";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindPreviousField(P."No.", 'H2')) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EndF_New_long()
    var
        P: TestPage "LT OVR EndF";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        P.New();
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
        Assert.AreEqual('at=H1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EndN_Next_long()
    var
        P: TestPage "LT OVR EndN";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Next()) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EndN_Prev_long()
    var
        P: TestPage "LT OVR EndN";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Previous()) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EndN_First_long()
    var
        P: TestPage "LT OVR EndN";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.First()) + ' ';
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
        Assert.AreEqual('at=H1 ret=Yes m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EndN_Last_long()
    var
        P: TestPage "LT OVR EndN";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Last()) + ' ';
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
        Assert.AreEqual('at=H1 ret=Yes m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EndN_KeyOwn_long()
    var
        P: TestPage "LT OVR EndN";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H1')) + ' ';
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
        Assert.AreEqual('at=H1 ret=Yes m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EndN_KeyOth_long()
    var
        P: TestPage "LT OVR EndN";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H2')) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EndN_FNoth_long()
    var
        P: TestPage "LT OVR EndN";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindNextField(P."No.", 'H2')) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EndN_FPoth_long()
    var
        P: TestPage "LT OVR EndN";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindPreviousField(P."No.", 'H2')) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EndN_New_long()
    var
        P: TestPage "LT OVR EndN";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        P.New();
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
        Assert.AreEqual('at=H1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EndNC_Next_long()
    var
        P: TestPage "LT OVR EndNC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Next()) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EndNC_First_long()
    var
        P: TestPage "LT OVR EndNC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.First()) + ' ';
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
        Assert.AreEqual('at=H1 ret=Yes m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EndNC_KeyOwn_long()
    var
        P: TestPage "LT OVR EndNC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H1')) + ' ';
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
        Assert.AreEqual('at=H1 ret=Yes m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EndNC_KeyOth_long()
    var
        P: TestPage "LT OVR EndNC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H2')) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EndNC_FNoth_long()
    var
        P: TestPage "LT OVR EndNC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindNextField(P."No.", 'H2')) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EndNC_New_long()
    var
        P: TestPage "LT OVR EndNC";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        P.New();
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
        Assert.AreEqual('at=H1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EndNNI_Next_long()
    var
        P: TestPage "LT OVR EndNNI";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Next()) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EndNNI_First_long()
    var
        P: TestPage "LT OVR EndNNI";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.First()) + ' ';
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
        Assert.AreEqual('at=H1 ret=Yes m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EndNNI_KeyOwn_long()
    var
        P: TestPage "LT OVR EndNNI";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H1')) + ' ';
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
        Assert.AreEqual('at=H1 ret=Yes m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EndNNI_KeyOth_long()
    var
        P: TestPage "LT OVR EndNNI";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H2')) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure EndNNI_FNoth_long()
    var
        P: TestPage "LT OVR EndNNI";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindNextField(P."No.", 'H2')) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Mid_EndP_Prev_long()
    var
        P: TestPage "LT OVR EndP";
    begin
        Data(3);
        P.OpenEdit();
        P.Next();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Previous()) + ' ';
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
        Assert.AreEqual('at=H2 ret=No m{LEN} db=H1()H2()H3() host=H2/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Mid_EndP_Last_long()
    var
        P: TestPage "LT OVR EndP";
    begin
        Data(3);
        P.OpenEdit();
        P.Next();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Last()) + ' ';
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
        Assert.AreEqual('at=H2 ret=Yes m{LEN} db=H1()H2()H3() host=H2/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Mid_EndP_KeyOwn_long()
    var
        P: TestPage "LT OVR EndP";
    begin
        Data(3);
        P.OpenEdit();
        P.Next();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H2')) + ' ';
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
        Assert.AreEqual('at=H2 ret=Yes m{LEN} db=H1()H2()H3() host=H2/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Mid_EndP_KeyOth_long()
    var
        P: TestPage "LT OVR EndP";
    begin
        Data(3);
        P.OpenEdit();
        P.Next();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H1')) + ' ';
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
        Assert.AreEqual('at=H2 ret=No m{LEN} db=H1()H2()H3() host=H2/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Mid_EndP_FPoth_long()
    var
        P: TestPage "LT OVR EndP";
    begin
        Data(3);
        P.OpenEdit();
        P.Next();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindPreviousField(P."No.", 'H1')) + ' ';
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
        Assert.AreEqual('at=H2 ret=No m{LEN} db=H1()H2()H3() host=H2/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Mid_Buf2_Next_long()
    var
        P: TestPage "LT OVR Buf2";
    begin
        Data(3);
        P.OpenEdit();
        P.Next();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Next()) + ' ';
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
        Assert.AreEqual('at=H2 ret=No m{LEN} db=H1()H2()H3() host=H2/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Mid_Buf2_Last_long()
    var
        P: TestPage "LT OVR Buf2";
    begin
        Data(3);
        P.OpenEdit();
        P.Next();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Last()) + ' ';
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
        Assert.AreEqual('at=H2 ret=Yes m{LEN} db=H1()H2()H3() host=H2/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Mid_Buf2_KeyOwn_long()
    var
        P: TestPage "LT OVR Buf2";
    begin
        Data(3);
        P.OpenEdit();
        P.Next();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H2')) + ' ';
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
        Assert.AreEqual('at=H2 ret=Yes m{LEN} db=H1()H2()H3() host=H2/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Mid_Buf2_KeyOth_long()
    var
        P: TestPage "LT OVR Buf2";
    begin
        Data(3);
        P.OpenEdit();
        P.Next();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H3')) + ' ';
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
        Assert.AreEqual('at=H2 ret=No m{LEN} db=H1()H2()H3() host=H2/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Mid_Buf2_FNoth_long()
    var
        P: TestPage "LT OVR Buf2";
    begin
        Data(3);
        P.OpenEdit();
        P.Next();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindNextField(P."No.", 'H3')) + ' ';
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
        Assert.AreEqual('at=H2 ret=No m{LEN} db=H1()H2()H3() host=H2/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Mid_Skip_Prev_long()
    var
        P: TestPage "LT OVR Skip";
    begin
        Data(3);
        P.OpenEdit();
        P.Next();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Previous()) + ' ';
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
        Assert.AreEqual('at=H3 ret=No m{LEN} db=H1()H2()H3() host=H3/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Mid_Skip_Last_long()
    var
        P: TestPage "LT OVR Skip";
    begin
        Data(3);
        P.OpenEdit();
        P.Next();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Last()) + ' ';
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
        Assert.AreEqual('at=H3 ret=Yes m{LEN} db=H1()H2()H3() host=H3/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Mid_Skip_KeyOwn_long()
    var
        P: TestPage "LT OVR Skip";
    begin
        Data(3);
        P.OpenEdit();
        P.Next();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H3')) + ' ';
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
        Assert.AreEqual('at=H3 ret=Yes m{LEN} db=H1()H2()H3() host=H3/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Mid_Skip_KeyOth_long()
    var
        P: TestPage "LT OVR Skip";
    begin
        Data(3);
        P.OpenEdit();
        P.Next();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H2')) + ' ';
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
        Assert.AreEqual('at=H3 ret=No m{LEN} db=H1()H2()H3() host=H3/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Mid_Skip_FPoth_long()
    var
        P: TestPage "LT OVR Skip";
    begin
        Data(3);
        P.OpenEdit();
        P.Next();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindPreviousField(P."No.", 'H2')) + ' ';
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
        Assert.AreEqual('at=H3 ret=No m{LEN} db=H1()H2()H3() host=H3/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Mid_Pass_Prev_long()
    var
        P: TestPage "LT OVR Pass";
    begin
        Data(3);
        P.OpenEdit();
        P.Next();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Previous()) + ' ';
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
        Assert.AreEqual('at=H2 ret=No m{LEN} db=H1()H2()H3() host=H2/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Mid_Pass_Last_long()
    var
        P: TestPage "LT OVR Pass";
    begin
        Data(3);
        P.OpenEdit();
        P.Next();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Last()) + ' ';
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
        Assert.AreEqual('at=H2 ret=Yes m{LEN} db=H1()H2()H3() host=H2/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Mid_Pass_KeyOwn_long()
    var
        P: TestPage "LT OVR Pass";
    begin
        Data(3);
        P.OpenEdit();
        P.Next();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H2')) + ' ';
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
        Assert.AreEqual('at=H2 ret=Yes m{LEN} db=H1()H2()H3() host=H2/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Mid_Pass_KeyOth_long()
    var
        P: TestPage "LT OVR Pass";
    begin
        Data(3);
        P.OpenEdit();
        P.Next();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H1')) + ' ';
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
        Assert.AreEqual('at=H2 ret=No m{LEN} db=H1()H2()H3() host=H2/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Mid_Pass_FPoth_long()
    var
        P: TestPage "LT OVR Pass";
    begin
        Data(3);
        P.OpenEdit();
        P.Next();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindPreviousField(P."No.", 'H1')) + ' ';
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
        Assert.AreEqual('at=H2 ret=No m{LEN} db=H1()H2()H3() host=H2/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Mid_EndF_Prev_long()
    var
        P: TestPage "LT OVR EndF";
    begin
        Data(3);
        P.OpenEdit();
        P.Next();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Previous()) + ' ';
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
        Assert.AreEqual('at=H2 ret=No m{LEN} db=H1()H2()H3() host=H2/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Mid_EndF_Last_long()
    var
        P: TestPage "LT OVR EndF";
    begin
        Data(3);
        P.OpenEdit();
        P.Next();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Last()) + ' ';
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
        Assert.AreEqual('at=H2 ret=Yes m{LEN} db=H1()H2()H3() host=H2/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Mid_EndF_KeyOwn_long()
    var
        P: TestPage "LT OVR EndF";
    begin
        Data(3);
        P.OpenEdit();
        P.Next();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H2')) + ' ';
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
        Assert.AreEqual('at=H2 ret=Yes m{LEN} db=H1()H2()H3() host=H2/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Mid_EndF_KeyMiss_long()
    var
        P: TestPage "LT OVR EndF";
    begin
        Data(3);
        P.OpenEdit();
        P.Next();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('ZZ')) + ' ';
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
        Assert.AreEqual('at=H2 ret=No m{LEN} db=H1()H2()H3() host=H2/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Pass_Next_long()
    var
        P: TestPage "LT OVR Pass";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Next()) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Pass_Prev_long()
    var
        P: TestPage "LT OVR Pass";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Previous()) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Pass_First_long()
    var
        P: TestPage "LT OVR Pass";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.First()) + ' ';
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
        Assert.AreEqual('at=H1 ret=Yes m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Pass_Last_long()
    var
        P: TestPage "LT OVR Pass";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Last()) + ' ';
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
        Assert.AreEqual('at=H1 ret=Yes m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Pass_KeyOwn_long()
    var
        P: TestPage "LT OVR Pass";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H1')) + ' ';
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
        Assert.AreEqual('at=H1 ret=Yes m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Pass_KeyOth_long()
    var
        P: TestPage "LT OVR Pass";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H2')) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Pass_FNoth_long()
    var
        P: TestPage "LT OVR Pass";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindNextField(P."No.", 'H2')) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Pass_FPoth_long()
    var
        P: TestPage "LT OVR Pass";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindPreviousField(P."No.", 'H2')) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Pass_New_long()
    var
        P: TestPage "LT OVR Pass";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        P.New();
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
        Assert.AreEqual('at=H1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Skip_Next_long()
    var
        P: TestPage "LT OVR Skip";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Next()) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Skip_Prev_long()
    var
        P: TestPage "LT OVR Skip";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Previous()) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Skip_First_long()
    var
        P: TestPage "LT OVR Skip";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.First()) + ' ';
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
        Assert.AreEqual('at=H1 ret=Yes m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Skip_Last_long()
    var
        P: TestPage "LT OVR Skip";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.Last()) + ' ';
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
        Assert.AreEqual('at=H1 ret=Yes m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Skip_KeyOwn_long()
    var
        P: TestPage "LT OVR Skip";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H1')) + ' ';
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
        Assert.AreEqual('at=H1 ret=Yes m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Skip_KeyOth_long()
    var
        P: TestPage "LT OVR Skip";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.GoToKey('H3')) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Skip_FNoth_long()
    var
        P: TestPage "LT OVR Skip";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindNextField(P."No.", 'H3')) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Skip_FPoth_long()
    var
        P: TestPage "LT OVR Skip";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        Log += 'ret=' + Format(P.FindPreviousField(P."No.", 'H3')) + ' ';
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
        Assert.AreEqual('at=H1 ret=No m{} db=H1()H2()H3() host=H1/abcdefghijk h{} close{TestWrapped|The length of the string is 11, but it must be less than or equal to 1} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure Skip_New_long()
    var
        P: TestPage "LT OVR Skip";
    begin
        Data(3);
        P.OpenEdit();
        Log += 'at=' + P."No.".Value() + ' ';
        ClearLastError();
        P.Note.SetValue('abcdefghijk');
        ClearLastError();
        P.New();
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
        Assert.AreEqual('at=H1 m{LEN} db=H1()H2()H3() host=H1/abcdefghijk h{} close{Dialog|P7OK} end=H1()H2()H3()', Log.TrimEnd(), 'what the test saw');
    end;
}
