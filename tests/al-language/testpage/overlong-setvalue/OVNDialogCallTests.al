// A ConfirmationDialog holds an entry too long for its own field (al-runner 11383), and the test types into a control of its
// part or runs an action of its part, as the first call on the part or after Value(). Then No(), Yes() or Close().
// Long = the too long entry; PSet = 'ab' and PLong = a too long text in the part; PAct = an action that logs the row; PUpd = one that calls CurrPage.Update().
//
// Rule: SetValue and an action on a part of a ConfirmationDialog leave the entry of the dialog held. No() and Close() then raise it;
// Yes() raises nothing, GetLastErrorText() holds it and the Close() after it raises it.
// Fixtures: LT OVR Cell Log, Trigger Log and Page Holder, table LT OVR Named and the pages of OVNBoundaryObjects.al; the tables and
// list parts of OVNTriggerPartObjects.al; Assert. A cell is one test: the steps, and the log BC writes for them.
// Measured on BC 28.5.
// Not measured: the other page types, a part that is not a list.

codeunit 91117 "LT OVN Dialog Call Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        L: Codeunit "LT OVR Cell Log";

    local procedure Cell(Steps: Text; Expected: Text)
    var
        P: TestPage "LT OVR ActCD";
        S: Text;
    begin
        L.Data(3, 2);
        P.OpenEdit();
        foreach S in Steps.Split(' ') do begin
            asserterror begin
                case S of
                    'Long':
                        P.Note.SetValue('abcdefghijk');
                    'PVal':
                        L.Add('ret=' + P.Lines.LineNo.Value());
                    'PSet':
                        P.Lines.T.SetValue('ab');
                    'PLong':
                        P.Lines.T.SetValue('abc');
                    'PNext':
                        L.Add('ret=' + Format(P.Lines.Next()));
                    'PAct':
                        P.Lines.Act.Invoke();
                    'PUpd':
                        P.Lines.Upd.Invoke();
                    'Show':
                        begin
                            L.Add('host=' + P."No.".Value() + '/' + P.Note.Value());
                            L.Add('line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value());
                            L.Stored('db=');
                        end;
                    'No':
                        P.No().Invoke();
                    'Yes':
                        P.Yes().Invoke();
                    'Close':
                        P.Close();
                end;
                L.Done(S);
            end;
            L.After(S);
        end;
        L.Stored('end=');
        L.Finish(Expected);
    end;

    [Test]
    procedure PSet_No_none() begin Cell('PSet Show No Close', 'PSet host=H1/ line=1/ab db=3:H1()H2()H3()/2:1(11)2(12) Show No Close!{TestPageNotOpened|The TestPage is not open.} end=3:H1()H2()H3()/2:1(ab)2(12) '); end;

    [Test]
    procedure PSet_Yes_none() begin Cell('PSet Show Yes Close', 'PSet host=H1/ line=1/ab db=3:H1()H2()H3()/2:1(11)2(12) Show Yes Close!{TestPageNotOpened|The TestPage is not open.} end=3:H1()H2()H3()/2:1(ab)2(12) '); end;

    [Test]
    procedure PSet_Close_none() begin Cell('PSet Show Close', 'PSet host=H1/ line=1/ab db=3:H1()H2()H3()/2:1(11)2(12) Show Close end=3:H1()H2()H3()/2:1(ab)2(12) '); end;

    [Test]
    procedure PAct_No_none() begin Cell('PAct Show No Close', 'PAct[act1;] host=H1/ line=1/11 db=3:H1()H2()H3()/2:1(11)2(12) Show No Close!{TestPageNotOpened|The TestPage is not open.} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    procedure PAct_Yes_none() begin Cell('PAct Show Yes Close', 'PAct[act1;] host=H1/ line=1/11 db=3:H1()H2()H3()/2:1(11)2(12) Show Yes Close!{TestPageNotOpened|The TestPage is not open.} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    procedure PAct_Close_none() begin Cell('PAct Show Close', 'PAct[act1;] host=H1/ line=1/11 db=3:H1()H2()H3()/2:1(11)2(12) Show Close end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    procedure PSet_No_long() begin Cell('Long PSet Show No Close', 'Long PSet host=H1/abcdefghijk line=1/ab db=3:H1()H2()H3()/2:1(11)2(12) Show No!{TestWrapped|ERRS\\LEN10} Close!{TestPageNotOpened|The TestPage is not open.} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    procedure PSet_Yes_long() begin Cell('Long PSet Show Yes Close', 'Long PSet host=H1/abcdefghijk line=1/ab db=3:H1()H2()H3()/2:1(11)2(12) Show Yes{StringLengthExceeded|LEN10} Close!{TestWrapped|ERRS\\LEN10} end=3:H1()H2()H3()/2:1(ab)2(12) '); end;

    [Test]
    procedure PSet_Close_long() begin Cell('Long PSet Show Close', 'Long PSet host=H1/abcdefghijk line=1/ab db=3:H1()H2()H3()/2:1(11)2(12) Show Close!{TestWrapped|ERRS\\LEN10} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    procedure PAct_No_long() begin Cell('Long PAct Show No Close', 'Long PAct[act1;] host=H1/abcdefghijk line=1/11 db=3:H1()H2()H3()/2:1(11)2(12) Show No!{TestWrapped|ERRS\\LEN10} Close!{TestPageNotOpened|The TestPage is not open.} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    procedure PAct_Yes_long() begin Cell('Long PAct Show Yes Close', 'Long PAct[act1;] host=H1/abcdefghijk line=1/11 db=3:H1()H2()H3()/2:1(11)2(12) Show Yes{StringLengthExceeded|LEN10} Close!{TestWrapped|ERRS\\LEN10} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    procedure PAct_Close_long() begin Cell('Long PAct Show Close', 'Long PAct[act1;] host=H1/abcdefghijk line=1/11 db=3:H1()H2()H3()/2:1(11)2(12) Show Close!{TestWrapped|ERRS\\LEN10} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    procedure PVal_PSet_No_long() begin Cell('Long PVal PSet Show No Close', 'Long ret=1 PVal PSet host=H1/abcdefghijk line=1/ab db=3:H1()H2()H3()/2:1(11)2(12) Show No!{TestWrapped|ERRS\\LEN10} Close!{TestPageNotOpened|The TestPage is not open.} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    procedure PVal_PSet_Yes_long() begin Cell('Long PVal PSet Show Yes Close', 'Long ret=1 PVal PSet host=H1/abcdefghijk line=1/ab db=3:H1()H2()H3()/2:1(11)2(12) Show Yes{StringLengthExceeded|LEN10} Close!{TestWrapped|ERRS\\LEN10} end=3:H1()H2()H3()/2:1(ab)2(12) '); end;

    [Test]
    procedure PVal_PSet_Close_long() begin Cell('Long PVal PSet Show Close', 'Long ret=1 PVal PSet host=H1/abcdefghijk line=1/ab db=3:H1()H2()H3()/2:1(11)2(12) Show Close!{TestWrapped|ERRS\\LEN10} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    procedure PVal_PAct_No_long() begin Cell('Long PVal PAct Show No Close', 'Long ret=1 PVal PAct[act1;] host=H1/abcdefghijk line=1/11 db=3:H1()H2()H3()/2:1(11)2(12) Show No!{TestWrapped|ERRS\\LEN10} Close!{TestPageNotOpened|The TestPage is not open.} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    procedure PVal_PAct_Yes_long() begin Cell('Long PVal PAct Show Yes Close', 'Long ret=1 PVal PAct[act1;] host=H1/abcdefghijk line=1/11 db=3:H1()H2()H3()/2:1(11)2(12) Show Yes{StringLengthExceeded|LEN10} Close!{TestWrapped|ERRS\\LEN10} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    procedure PVal_PAct_Close_long() begin Cell('Long PVal PAct Show Close', 'Long ret=1 PVal PAct[act1;] host=H1/abcdefghijk line=1/11 db=3:H1()H2()H3()/2:1(11)2(12) Show Close!{TestWrapped|ERRS\\LEN10} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    procedure PUpd_No_long() begin Cell('Long PUpd Show No Close', 'Long PUpd[upd1;] host=H1/abcdefghijk line=1/11 db=3:H1()H2()H3()/2:1(11)2(12) Show No!{TestWrapped|ERRS\\LEN10} Close!{TestPageNotOpened|The TestPage is not open.} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    procedure PUpd_Yes_long() begin Cell('Long PUpd Show Yes Close', 'Long PUpd[upd1;] host=H1/abcdefghijk line=1/11 db=3:H1()H2()H3()/2:1(11)2(12) Show Yes{StringLengthExceeded|LEN10} Close!{TestWrapped|ERRS\\LEN10} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    procedure PUpd_Close_long() begin Cell('Long PUpd Show Close', 'Long PUpd[upd1;] host=H1/abcdefghijk line=1/11 db=3:H1()H2()H3()/2:1(11)2(12) Show Close!{TestWrapped|ERRS\\LEN10} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    procedure PUpd_Close_none() begin Cell('PUpd Show Close', 'PUpd[upd1;] host=H1/ line=1/11 db=3:H1()H2()H3()/2:1(11)2(12) Show Close end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    procedure PLong_No_long() begin Cell('Long PLong Show No Close', 'Long PLong host=H1/abcdefghijk line=1/abc db=3:H1()H2()H3()/2:1(11)2(12) Show No{StringLengthExceeded|LEN10} Close end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    procedure PLong_Yes_long() begin Cell('Long PLong Show Yes Close', 'Long PLong host=H1/abcdefghijk line=1/abc db=3:H1()H2()H3()/2:1(11)2(12) Show Yes{StringLengthExceeded|LEN10} Close end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    procedure PLong_Close_long() begin Cell('Long PLong Show Close', 'Long PLong host=H1/abcdefghijk line=1/abc db=3:H1()H2()H3()/2:1(11)2(12) Show Close!{TestWrapped|LEN2} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    procedure PLong_PAct_Close_long() begin Cell('Long PLong PAct Show Close', 'Long PLong PAct{StringLengthExceeded|LEN2} host=H1/abcdefghijk line=1/abc db=3:H1()H2()H3()/2:1(11)2(12) Show Close end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    procedure PLong_PAct_Close_none() begin Cell('PLong PAct Show Close', 'PLong PAct{StringLengthExceeded|LEN2} host=H1/ line=1/abc db=3:H1()H2()H3()/2:1(11)2(12) Show Close end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    procedure PSet_PAct_Close_long() begin Cell('Long PSet PAct Show Close', 'Long PSet PAct[act1;] host=H1/abcdefghijk line=1/ab db=3:H1()H2()H3()/2:1(ab)2(12) Show Close!{TestWrapped|ERRS\\LEN10} end=3:H1()H2()H3()/2:1(ab)2(12) '); end;

    [Test]
    procedure PSet_PNext_Close_long() begin Cell('Long PSet PNext Show Close', 'Long PSet ret=Yes PNext host=H1/abcdefghijk line=2/12 db=3:H1()H2()H3()/2:1(ab)2(12) Show Close!{TestWrapped|ERRS\\LEN10} end=3:H1()H2()H3()/2:1(ab)2(12) '); end;

    [Test]
    procedure PSet_Close_nosteps_long() begin Cell('Long PSet Close', 'Long PSet Close!{TestWrapped|ERRS\\LEN10} end=3:H1()H2()H3()/2:1(11)2(12) '); end;
}
