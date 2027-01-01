// Host moves in steps while a part holds an entry too long for its field (al-runner 11383). GoToKey and GoToRecord go to
// the first row and then on, one row at a time. The first step that leaves the row of the host fails the save of the
// part and raises nothing for Close. A Card or Document that takes one more such step ends the test with
// RowEntryCollectionException, which asserterror does not catch, so those cells are on the List host only.
// Objects: OVNMoveTests.al. In the expected texts LEN stands for the length message.

codeunit 90891 "LT OVN Walk Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Text;

    local procedure Seed(Rows: Integer; Lines: Text)
    var
        H: Record "LT OVM Head";
        L: Record "LT OVM Line";
        N: Integer;
    begin
        H.DeleteAll();
        L.DeleteAll();
        for N := 1 to Rows do begin
            H."No." := 'H' + Format(N);
            H.Insert();
            if Lines.Contains(Format(N)) then begin
                L.Doc := H."No.";
                L.LineNo := 1;
                L.T := 'a' + Format(N);
                L.Insert();
            end;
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
        exit('The length of the string is 4, but it must be less than or equal to 2 characters. Value: abcd');
    end;

    local procedure StoredLines()
    var
        L: Record "LT OVM Line";
    begin
        if L.FindSet() then
            repeat
                Log += L.Doc + '.' + Format(L.LineNo) + '=' + L.T + ';';
            until L.Next() = 0;
    end;

    local procedure Start_C(var P: TestPage "LT OVM Card"; Rows: Integer; From: Text; Lines: Text; NewLine: Boolean)
    begin
        Seed(Rows, Lines);
        P.OpenEdit();
        P.GoToKey('H' + From);
        if NewLine then begin
            P.Lines.New();
            P.Lines.LineNo.SetValue(7);
        end;
        P.Lines.T.SetValue('abcd');
        ClearLastError();
    end;

    local procedure Look_C(var P: TestPage "LT OVM Card")
    begin
        Log += 'host=' + P."No.".Value() + ' line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
    end;

    local procedure Finish_C(var P: TestPage "LT OVM Card"; Expected: Text)
    begin
        Err('move');
        Look_C(P);
        StoredLines();
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Assert.AreEqual(Expected, Log.TrimEnd(), 'what the test saw');
    end;

    local procedure Start_D(var P: TestPage "LT OVM Document"; Rows: Integer; From: Text; Lines: Text; NewLine: Boolean)
    begin
        Seed(Rows, Lines);
        P.OpenEdit();
        P.GoToKey('H' + From);
        if NewLine then begin
            P.Lines.New();
            P.Lines.LineNo.SetValue(7);
        end;
        P.Lines.T.SetValue('abcd');
        ClearLastError();
    end;

    local procedure Look_D(var P: TestPage "LT OVM Document")
    begin
        Log += 'host=' + P."No.".Value() + ' line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
    end;

    local procedure Finish_D(var P: TestPage "LT OVM Document"; Expected: Text)
    begin
        Err('move');
        Look_D(P);
        StoredLines();
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Assert.AreEqual(Expected, Log.TrimEnd(), 'what the test saw');
    end;

    local procedure Start_L(var P: TestPage "LT OVM List"; Rows: Integer; From: Text; Lines: Text; NewLine: Boolean)
    begin
        Seed(Rows, Lines);
        P.OpenEdit();
        P.GoToKey('H' + From);
        if NewLine then begin
            P.Lines.New();
            P.Lines.LineNo.SetValue(7);
        end;
        P.Lines.T.SetValue('abcd');
        ClearLastError();
    end;

    local procedure Look_L(var P: TestPage "LT OVM List")
    begin
        Log += 'host=' + P."No.".Value() + ' line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + ' ';
        Err('read');
    end;

    local procedure Finish_L(var P: TestPage "LT OVM List"; Expected: Text)
    begin
        Err('move');
        Look_L(P);
        StoredLines();
        asserterror begin
            P.Close();
            Error('P7OK');
        end;
        Err(' close');
        Assert.AreEqual(Expected, Log.TrimEnd(), 'what the test saw');
    end;

    [Test]
    procedure C_S1Key1()
    var
        P: TestPage "LT OVM Card";
    begin
        Start_C(P, 3, '1', '123456', false);
        Ret(Format(P.GoToKey('H1')));
        Finish_C(P, 'ret=Yes move={|} host=H1 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={TestWrapped|LEN}');
    end;

    [Test]
    procedure D_S1Key1()
    var
        P: TestPage "LT OVM Document";
    begin
        Start_D(P, 3, '1', '123456', false);
        Ret(Format(P.GoToKey('H1')));
        Finish_D(P, 'ret=Yes move={|} host=H1 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={TestWrapped|LEN}');
    end;

    [Test]
    procedure L_S1Key1()
    var
        P: TestPage "LT OVM List";
    begin
        Start_L(P, 3, '1', '123456', false);
        Ret(Format(P.GoToKey('H1')));
        Finish_L(P, 'ret=Yes move={|} host=H1 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={TestWrapped|LEN}');
    end;

    [Test]
    procedure C_S1Key2()
    var
        P: TestPage "LT OVM Card";
    begin
        Start_C(P, 3, '1', '123456', false);
        Ret(Format(P.GoToKey('H2')));
        Finish_C(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H2 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={Dialog|P7OK}');
    end;

    [Test]
    procedure D_S1Key2()
    var
        P: TestPage "LT OVM Document";
    begin
        Start_D(P, 3, '1', '123456', false);
        Ret(Format(P.GoToKey('H2')));
        Finish_D(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H2 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={Dialog|P7OK}');
    end;

    [Test]
    procedure L_S1Key2()
    var
        P: TestPage "LT OVM List";
    begin
        Start_L(P, 3, '1', '123456', false);
        Ret(Format(P.GoToKey('H2')));
        Finish_L(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H2 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={Dialog|P7OK}');
    end;

    [Test]
    procedure C_S2Key1()
    var
        P: TestPage "LT OVM Card";
    begin
        Start_C(P, 3, '2', '123456', false);
        Ret(Format(P.GoToKey('H1')));
        Finish_C(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H1 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={Dialog|P7OK}');
    end;

    [Test]
    procedure D_S2Key1()
    var
        P: TestPage "LT OVM Document";
    begin
        Start_D(P, 3, '2', '123456', false);
        Ret(Format(P.GoToKey('H1')));
        Finish_D(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H1 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={Dialog|P7OK}');
    end;

    [Test]
    procedure L_S2Key1()
    var
        P: TestPage "LT OVM List";
    begin
        Start_L(P, 3, '2', '123456', false);
        Ret(Format(P.GoToKey('H1')));
        Finish_L(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H1 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={Dialog|P7OK}');
    end;

    [Test]
    procedure C_S3Key1()
    var
        P: TestPage "LT OVM Card";
    begin
        Start_C(P, 3, '3', '123456', false);
        Ret(Format(P.GoToKey('H1')));
        Finish_C(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H1 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={Dialog|P7OK}');
    end;

    [Test]
    procedure C_S1Next()
    var
        P: TestPage "LT OVM Card";
    begin
        Start_C(P, 3, '1', '123456', false);
        Ret(Format(P.Next()));
        Finish_C(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H2 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={Dialog|P7OK}');
    end;

    [Test]
    procedure L_S1Next()
    var
        P: TestPage "LT OVM List";
    begin
        Start_L(P, 3, '1', '123456', false);
        Ret(Format(P.Next()));
        Finish_L(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H2 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={Dialog|P7OK}');
    end;

    [Test]
    procedure D_S2Prev()
    var
        P: TestPage "LT OVM Document";
    begin
        Start_D(P, 3, '2', '123456', false);
        Ret(Format(P.Previous()));
        Finish_D(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H1 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={Dialog|P7OK}');
    end;

    [Test]
    procedure C_S1First()
    var
        P: TestPage "LT OVM Card";
    begin
        Start_C(P, 3, '1', '123456', false);
        Ret(Format(P.First()));
        Finish_C(P, 'ret=Yes move={|} host=H1 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={TestWrapped|LEN}');
    end;

    [Test]
    procedure L_S1First()
    var
        P: TestPage "LT OVM List";
    begin
        Start_L(P, 3, '1', '123456', false);
        Ret(Format(P.First()));
        Finish_L(P, 'ret=Yes move={|} host=H1 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={TestWrapped|LEN}');
    end;

    [Test]
    procedure D_S1Prev()
    var
        P: TestPage "LT OVM Document";
    begin
        Start_D(P, 3, '1', '123456', false);
        Ret(Format(P.Previous()));
        Finish_D(P, 'ret=No move={|} host=H1 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={TestWrapped|LEN}');
    end;

    [Test]
    procedure D_S3Last()
    var
        P: TestPage "LT OVM Document";
    begin
        Start_D(P, 3, '3', '123456', false);
        Ret(Format(P.Last()));
        Finish_D(P, 'ret=Yes move={|} host=H3 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={TestWrapped|LEN}');
    end;

    [Test]
    procedure L_S3Last()
    var
        P: TestPage "LT OVM List";
    begin
        Start_L(P, 3, '3', '123456', false);
        Ret(Format(P.Last()));
        Finish_L(P, 'ret=Yes move={|} host=H3 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={TestWrapped|LEN}');
    end;

    [Test]
    procedure D_S2First()
    var
        P: TestPage "LT OVM Document";
    begin
        Start_D(P, 3, '2', '123456', false);
        Ret(Format(P.First()));
        Finish_D(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H1 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={Dialog|P7OK}');
    end;

    [Test]
    procedure C_S3Next()
    var
        P: TestPage "LT OVM Card";
    begin
        Start_C(P, 3, '3', '123456', false);
        Ret(Format(P.Next()));
        Finish_C(P, 'ret=No move={|} host=H3 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={TestWrapped|LEN}');
    end;

    [Test]
    procedure D_S3Next()
    var
        P: TestPage "LT OVM Document";
    begin
        Start_D(P, 3, '3', '123456', false);
        Ret(Format(P.Next()));
        Finish_D(P, 'ret=No move={|} host=H3 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={TestWrapped|LEN}');
    end;

    [Test]
    procedure L_S3Next()
    var
        P: TestPage "LT OVM List";
    begin
        Start_L(P, 3, '3', '123456', false);
        Ret(Format(P.Next()));
        Finish_L(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H3 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={Dialog|P7OK}');
    end;

    [Test]
    procedure C_S1Rec2()
    var
        P: TestPage "LT OVM Card";
        H: Record "LT OVM Head";
    begin
        Start_C(P, 3, '1', '123456', false);
        H.Get('H2');
        Ret(Format(P.GoToRecord(H)));
        Finish_C(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H2 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={Dialog|P7OK}');
    end;

    [Test]
    procedure D_S1Rec2()
    var
        P: TestPage "LT OVM Document";
        H: Record "LT OVM Head";
    begin
        Start_D(P, 3, '1', '123456', false);
        H.Get('H2');
        Ret(Format(P.GoToRecord(H)));
        Finish_D(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H2 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={Dialog|P7OK}');
    end;

    [Test]
    procedure C_S3Rec1()
    var
        P: TestPage "LT OVM Card";
        H: Record "LT OVM Head";
    begin
        Start_C(P, 3, '3', '123456', false);
        H.Get('H1');
        Ret(Format(P.GoToRecord(H)));
        Finish_C(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H1 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={Dialog|P7OK}');
    end;

    [Test]
    procedure L_S1Key3()
    var
        P: TestPage "LT OVM List";
    begin
        Start_L(P, 3, '1', '123456', false);
        Ret(Format(P.GoToKey('H3')));
        Finish_L(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H3 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={Dialog|P7OK}');
    end;

    [Test]
    procedure L_S2Key3()
    var
        P: TestPage "LT OVM List";
    begin
        Start_L(P, 3, '2', '123456', false);
        Ret(Format(P.GoToKey('H3')));
        Finish_L(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H3 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={Dialog|P7OK}');
    end;

    [Test]
    procedure L_S3Rec2()
    var
        P: TestPage "LT OVM List";
        H: Record "LT OVM Head";
    begin
        Start_L(P, 3, '3', '123456', false);
        H.Get('H2');
        Ret(Format(P.GoToRecord(H)));
        Finish_L(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H2 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={Dialog|P7OK}');
    end;

    [Test]
    procedure L_S1Miss()
    var
        P: TestPage "LT OVM List";
    begin
        Start_L(P, 3, '1', '123456', false);
        Ret(Format(P.GoToKey('ZZ')));
        Finish_L(P, 'ret=No move={StringLengthExceeded|LEN} host=H1 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={Dialog|P7OK}');
    end;

    [Test]
    procedure L_F1Key4()
    var
        P: TestPage "LT OVM List";
    begin
        Start_L(P, 4, '1', '123456', false);
        Ret(Format(P.GoToKey('H4')));
        Finish_L(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H4 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3;H4.1=a4; close={Dialog|P7OK}');
    end;

    [Test]
    procedure C_F4Key1()
    var
        P: TestPage "LT OVM Card";
    begin
        Start_C(P, 4, '4', '123456', false);
        Ret(Format(P.GoToKey('H1')));
        Finish_C(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H1 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3;H4.1=a4; close={Dialog|P7OK}');
    end;

    [Test]
    procedure D_F4First()
    var
        P: TestPage "LT OVM Document";
    begin
        Start_D(P, 4, '4', '123456', false);
        Ret(Format(P.First()));
        Finish_D(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H1 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3;H4.1=a4; close={Dialog|P7OK}');
    end;

    [Test]
    procedure C_E1Key2()
    var
        P: TestPage "LT OVM Card";
    begin
        Start_C(P, 3, '1', '1', false);
        Ret(Format(P.GoToKey('H2')));
        Finish_C(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H2 line=1/abcd read={|} H1.1=a1; close={Dialog|P7OK}');
    end;

    [Test]
    procedure L_E3Key1()
    var
        P: TestPage "LT OVM List";
    begin
        Start_L(P, 3, '3', '3', false);
        Ret(Format(P.GoToKey('H1')));
        Finish_L(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H1 line=1/abcd read={|} H3.1=a3; close={Dialog|P7OK}');
    end;

    [Test]
    procedure C_N1Key1()
    var
        P: TestPage "LT OVM Card";
    begin
        Start_C(P, 3, '1', '123456', true);
        Ret(Format(P.GoToKey('H1')));
        Finish_C(P, 'ret=Yes move={|} host=H1 line=7/abcd read={|} H1.1=a1;H1.7=;H2.1=a2;H3.1=a3; close={TestWrapped|LEN}');
    end;

    [Test]
    procedure D_N1Key2()
    var
        P: TestPage "LT OVM Document";
    begin
        Start_D(P, 3, '1', '123456', true);
        Ret(Format(P.GoToKey('H2')));
        Finish_D(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H2 line=7/abcd read={|} H1.1=a1;H1.7=;H2.1=a2;H3.1=a3; close={Dialog|P7OK}');
    end;

    [Test]
    procedure L_N1Key3()
    var
        P: TestPage "LT OVM List";
    begin
        Start_L(P, 3, '1', '123456', true);
        Ret(Format(P.GoToKey('H3')));
        Finish_L(P, 'ret=Yes move={StringLengthExceeded|LEN} host=H3 line=7/abcd read={|} H1.1=a1;H1.7=;H2.1=a2;H3.1=a3; close={Dialog|P7OK}');
    end;

    [Test]
    procedure C_R1S1Miss()
    var
        P: TestPage "LT OVM Card";
    begin
        Start_C(P, 1, '1', '123456', false);
        Ret(Format(P.GoToKey('ZZ')));
        Finish_C(P, 'ret=No move={|} host=H1 line=1/abcd read={|} H1.1=a1; close={TestWrapped|LEN}');
    end;

    [Test]
    procedure D_R1S1Miss()
    var
        P: TestPage "LT OVM Document";
    begin
        Start_D(P, 1, '1', '123456', false);
        Ret(Format(P.GoToKey('ZZ')));
        Finish_D(P, 'ret=No move={|} host=H1 line=1/abcd read={|} H1.1=a1; close={TestWrapped|LEN}');
    end;

    [Test]
    procedure L_R1S1Miss()
    var
        P: TestPage "LT OVM List";
    begin
        Start_L(P, 1, '1', '123456', false);
        Ret(Format(P.GoToKey('ZZ')));
        Finish_L(P, 'ret=No move={StringLengthExceeded|LEN} host=H1 line=1/abcd read={|} H1.1=a1; close={Dialog|P7OK}');
    end;

    [Test]
    procedure C_R2S1Miss()
    var
        P: TestPage "LT OVM Card";
    begin
        Start_C(P, 2, '1', '123456', false);
        Ret(Format(P.GoToKey('ZZ')));
        Finish_C(P, 'ret=No move={StringLengthExceeded|LEN} host=H1 line=1/abcd read={|} H1.1=a1;H2.1=a2; close={Dialog|P7OK}');
    end;

    [Test]
    procedure D_R2S1Miss()
    var
        P: TestPage "LT OVM Document";
    begin
        Start_D(P, 2, '1', '123456', false);
        Ret(Format(P.GoToKey('ZZ')));
        Finish_D(P, 'ret=No move={StringLengthExceeded|LEN} host=H1 line=1/abcd read={|} H1.1=a1;H2.1=a2; close={Dialog|P7OK}');
    end;

    [Test]
    procedure L_R2S1Miss()
    var
        P: TestPage "LT OVM List";
    begin
        Start_L(P, 2, '1', '123456', false);
        Ret(Format(P.GoToKey('ZZ')));
        Finish_L(P, 'ret=No move={StringLengthExceeded|LEN} host=H1 line=1/abcd read={|} H1.1=a1;H2.1=a2; close={Dialog|P7OK}');
    end;

    [Test]
    procedure L_R2S2Miss()
    var
        P: TestPage "LT OVM List";
    begin
        Start_L(P, 2, '2', '123456', false);
        Ret(Format(P.GoToKey('ZZ')));
        Finish_L(P, 'ret=No move={StringLengthExceeded|LEN} host=H2 line=1/abcd read={|} H1.1=a1;H2.1=a2; close={Dialog|P7OK}');
    end;

    [Test]
    procedure C_TwoKey1()
    var
        P: TestPage "LT OVM Card";
    begin
        Start_C(P, 3, '1', '123456', false);
        Ret(Format(P.GoToKey('H2')));
        Err('move1');
        Look_C(P);
        Ret(Format(P.GoToKey('H1')));
        Finish_C(P, 'ret=Yes move1={StringLengthExceeded|LEN} host=H2 line=1/abcd read={|} ret=Yes move={|} host=H1 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={Dialog|P7OK}');
    end;

    [Test]
    procedure D_TwoKey1()
    var
        P: TestPage "LT OVM Document";
    begin
        Start_D(P, 3, '1', '123456', false);
        Ret(Format(P.GoToKey('H2')));
        Err('move1');
        Look_D(P);
        Ret(Format(P.GoToKey('H1')));
        Finish_D(P, 'ret=Yes move1={StringLengthExceeded|LEN} host=H2 line=1/abcd read={|} ret=Yes move={|} host=H1 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={Dialog|P7OK}');
    end;

    [Test]
    procedure L_TwoKey1()
    var
        P: TestPage "LT OVM List";
    begin
        Start_L(P, 3, '1', '123456', false);
        Ret(Format(P.GoToKey('H2')));
        Err('move1');
        Look_L(P);
        Ret(Format(P.GoToKey('H1')));
        Finish_L(P, 'ret=Yes move1={StringLengthExceeded|LEN} host=H2 line=1/abcd read={|} ret=Yes move={|} host=H1 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={Dialog|P7OK}');
    end;

    [Test]
    procedure L_TwoKey3()
    var
        P: TestPage "LT OVM List";
    begin
        Start_L(P, 3, '1', '123456', false);
        Ret(Format(P.GoToKey('H2')));
        Err('move1');
        Look_L(P);
        Ret(Format(P.GoToKey('H3')));
        Finish_L(P, 'ret=Yes move1={StringLengthExceeded|LEN} host=H2 line=1/abcd read={|} ret=Yes move={|} host=H3 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={Dialog|P7OK}');
    end;

    [Test]
    procedure L_TwoNext()
    var
        P: TestPage "LT OVM List";
    begin
        Start_L(P, 3, '1', '123456', false);
        Ret(Format(P.GoToKey('H2')));
        Err('move1');
        Look_L(P);
        Ret(Format(P.Next()));
        Finish_L(P, 'ret=Yes move1={StringLengthExceeded|LEN} host=H2 line=1/abcd read={|} ret=Yes move={|} host=H3 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={Dialog|P7OK}');
    end;

    [Test]
    procedure L_TwoMiss()
    var
        P: TestPage "LT OVM List";
    begin
        Start_L(P, 3, '1', '123456', false);
        Ret(Format(P.GoToKey('H2')));
        Err('move1');
        Look_L(P);
        Ret(Format(P.GoToKey('ZZ')));
        Finish_L(P, 'ret=Yes move1={StringLengthExceeded|LEN} host=H2 line=1/abcd read={|} ret=No move={|} host=H2 line=1/abcd read={|} H1.1=a1;H2.1=a2;H3.1=a3; close={Dialog|P7OK}');
    end;
}
