// A page holds an entry too long for its own field (al-runner 11383), and the first call goes to a part that has no rows.
// Card and List are in LT OVN First Call Tests (EmptyC_*, EmptyL_*); these are the other page types.
//
// Rule: on a part without rows the answer of the first call depends on the page type. ConfirmationDialog: the calls raise nothing and
// Close() raises the entry. NavigatePage: the calls raise nothing and leave the length message as the last error. Document,
// StandardDialog, Worksheet and ListPlus: Value() and Next() leave the length message as the last error, New() and SetValue raise
// the error of the part.
// Fixtures: LT OVR Cell Log, Trigger Log and Page Holder, table LT OVR Named and the pages of OVNBoundaryObjects.al; the tables and
// list parts of OVNTriggerPartObjects.al; Assert. A cell is one test: the steps, and the log BC writes for them.
// Measured on BC 28.5.
// Not measured: a part that is not a list, a part that allows a new line.

codeunit 91118 "LT OVN Empty Part Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        L: Codeunit "LT OVR Cell Log";

    local procedure NP(Steps: Text; Expected: Text)
    var
        P: TestPage "LT OVR FldNP";
        S: Text;
    begin
        L.Data(3, 0);
        P.OpenEdit();
        foreach S in Steps.Split(' ') do begin
            asserterror begin
                case S of
                    'Long': P.Note.SetValue('abcdefghijk');
                    'PVal': L.Add('ret=' + P.Lines.LineNo.Value());
                    'PNext': L.Add('ret=' + Format(P.Lines.Next()));
                    'PNew': P.Lines.New();
                    'PSet': P.Lines.T.SetValue('ab');
                    'Show': L.Add('host=' + P.Note.Value() + ' line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + '/' + Format(P.Lines.T.Editable()));
                    'Close': P.Close();
                end;
                L.Done(S);
            end;
            L.After(S);
        end;
        L.Stored('end=');
        L.Finish(Expected);
    end;

    local procedure D(Steps: Text; Expected: Text)
    var
        P: TestPage "LT OVR FldD";
        S: Text;
    begin
        L.Data(3, 0);
        P.OpenEdit();
        foreach S in Steps.Split(' ') do begin
            asserterror begin
                case S of
                    'Long': P.Note.SetValue('abcdefghijk');
                    'PVal': L.Add('ret=' + P.Lines.LineNo.Value());
                    'PNext': L.Add('ret=' + Format(P.Lines.Next()));
                    'PNew': P.Lines.New();
                    'PSet': P.Lines.T.SetValue('ab');
                    'Show': L.Add('host=' + P.Note.Value() + ' line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + '/' + Format(P.Lines.T.Editable()));
                    'Close': P.Close();
                end;
                L.Done(S);
            end;
            L.After(S);
        end;
        L.Stored('end=');
        L.Finish(Expected);
    end;

    local procedure SD(Steps: Text; Expected: Text)
    var
        P: TestPage "LT OVR FldSD";
        S: Text;
    begin
        L.Data(3, 0);
        P.OpenEdit();
        foreach S in Steps.Split(' ') do begin
            asserterror begin
                case S of
                    'Long': P.Note.SetValue('abcdefghijk');
                    'PVal': L.Add('ret=' + P.Lines.LineNo.Value());
                    'PNext': L.Add('ret=' + Format(P.Lines.Next()));
                    'PNew': P.Lines.New();
                    'PSet': P.Lines.T.SetValue('ab');
                    'Show': L.Add('host=' + P.Note.Value() + ' line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + '/' + Format(P.Lines.T.Editable()));
                    'Close': P.Close();
                end;
                L.Done(S);
            end;
            L.After(S);
        end;
        L.Stored('end=');
        L.Finish(Expected);
    end;

    local procedure CD(Steps: Text; Expected: Text)
    var
        P: TestPage "LT OVR FldCD";
        S: Text;
    begin
        L.Data(3, 0);
        P.OpenEdit();
        foreach S in Steps.Split(' ') do begin
            asserterror begin
                case S of
                    'Long': P.Note.SetValue('abcdefghijk');
                    'PVal': L.Add('ret=' + P.Lines.LineNo.Value());
                    'PNext': L.Add('ret=' + Format(P.Lines.Next()));
                    'PNew': P.Lines.New();
                    'PSet': P.Lines.T.SetValue('ab');
                    'Show': L.Add('host=' + P.Note.Value() + ' line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + '/' + Format(P.Lines.T.Editable()));
                    'Close': P.Close();
                end;
                L.Done(S);
            end;
            L.After(S);
        end;
        L.Stored('end=');
        L.Finish(Expected);
    end;

    local procedure W(Steps: Text; Expected: Text)
    var
        P: TestPage "LT OVR FldW";
        S: Text;
    begin
        L.Data(3, 0);
        P.OpenEdit();
        foreach S in Steps.Split(' ') do begin
            asserterror begin
                case S of
                    'Long': P.Note.SetValue('abcdefghijk');
                    'PVal': L.Add('ret=' + P.Lines.LineNo.Value());
                    'PNext': L.Add('ret=' + Format(P.Lines.Next()));
                    'PNew': P.Lines.New();
                    'PSet': P.Lines.T.SetValue('ab');
                    'Show': L.Add('host=' + P.Note.Value() + ' line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + '/' + Format(P.Lines.T.Editable()));
                    'Close': P.Close();
                end;
                L.Done(S);
            end;
            L.After(S);
        end;
        L.Stored('end=');
        L.Finish(Expected);
    end;

    local procedure LP(Steps: Text; Expected: Text)
    var
        P: TestPage "LT OVR FldLP";
        S: Text;
    begin
        L.Data(3, 0);
        P.OpenEdit();
        foreach S in Steps.Split(' ') do begin
            asserterror begin
                case S of
                    'Long': P.Note.SetValue('abcdefghijk');
                    'PVal': L.Add('ret=' + P.Lines.LineNo.Value());
                    'PNext': L.Add('ret=' + Format(P.Lines.Next()));
                    'PNew': P.Lines.New();
                    'PSet': P.Lines.T.SetValue('ab');
                    'Show': L.Add('host=' + P.Note.Value() + ' line=' + P.Lines.LineNo.Value() + '/' + P.Lines.T.Value() + '/' + Format(P.Lines.T.Editable()));
                    'Close': P.Close();
                end;
                L.Done(S);
            end;
            L.After(S);
        end;
        L.Stored('end=');
        L.Finish(Expected);
    end;

    [Test]
    procedure NP_Val_none() begin NP('PVal Show Close', 'ret=0 PVal host= line=0//Yes Show Close end=3:H1()H2()H3()/0: '); end;

    [Test]
    procedure NP_Next_none() begin NP('PNext Show Close', 'ret=No PNext host= line=0//Yes Show Close end=3:H1()H2()H3()/0: '); end;

    [Test]
    procedure NP_New_none() begin NP('PNew Show Close', 'PNew host= line=0//Yes Show Close end=3:H1()H2()H3()/0: '); end;

    [Test]
    procedure NP_Set_none() begin NP('PSet Show Close', 'PSet host= line=0/ab/Yes Show Close end=3:H1()H2()H3()/1:0(ab) '); end;

    [Test]
    procedure NP_Val_long() begin NP('Long PVal Show Close', 'Long ret=0 PVal{StringLengthExceeded|LEN10} host=abcdefghijk line=0//Yes Show Close end=3:H1()H2()H3()/0: '); end;

    [Test]
    procedure NP_Next_long() begin NP('Long PNext Show Close', 'Long ret=No PNext{StringLengthExceeded|LEN10} host=abcdefghijk line=0//Yes Show Close end=3:H1()H2()H3()/0: '); end;

    [Test]
    procedure NP_New_long() begin NP('Long PNew Show Close', 'Long PNew{StringLengthExceeded|LEN10} host=abcdefghijk line=0//Yes Show Close end=3:H1()H2()H3()/0: '); end;

    [Test]
    procedure NP_Set_long() begin NP('Long PSet Show Close', 'Long PSet{StringLengthExceeded|LEN10} host=abcdefghijk line=0/ab/Yes Show Close end=3:H1()H2()H3()/0: '); end;

    [Test]
    procedure NP_Val_New_Set_long() begin NP('Long PVal PNew PSet Show Close', 'Long ret=0 PVal{StringLengthExceeded|LEN10} PNew PSet host=abcdefghijk line=0/ab/Yes Show Close end=3:H1()H2()H3()/0: '); end;

    [Test]
    procedure NP_Val_Set_Next_long() begin NP('Long PVal PSet PNext Show Close', 'Long ret=0 PVal{StringLengthExceeded|LEN10} PSet ret=Yes PNext host=abcdefghijk line=0//Yes Show Close end=3:H1()H2()H3()/1:0(ab) '); end;

    [Test]
    procedure NP_New_Set_long() begin NP('Long PNew PSet Show Close', 'Long PNew{StringLengthExceeded|LEN10} PSet host=abcdefghijk line=0/ab/Yes Show Close end=3:H1()H2()H3()/0: '); end;

    [Test]
    procedure D_Val_long() begin D('Long PVal Show Close', 'Long ret= PVal{StringLengthExceeded|LEN10} host=abcdefghijk line=//No Show Close end=3:H1()H2()H3()/0: '); end;

    [Test]
    procedure D_Next_long() begin D('Long PNext Show Close', 'Long ret=No PNext{StringLengthExceeded|LEN10} host=abcdefghijk line=//No Show Close end=3:H1()H2()H3()/0: '); end;

    [Test]
    procedure D_New_long() begin D('Long PNew Show Close', 'Long PNew!{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR Lines} host=abcdefghijk line=//No Show Close end=3:H1()H2()H3()/0: '); end;

    [Test]
    procedure D_Set_long() begin D('Long PSet Show Close', 'Long PSet!{TestRowNotFound|The row does not exist on the TestPage.} host=abcdefghijk line=//No Show Close end=3:H1()H2()H3()/0: '); end;

    [Test]
    procedure SD_Val_long() begin SD('Long PVal Show Close', 'Long ret= PVal{StringLengthExceeded|LEN10} host=abcdefghijk line=//No Show Close end=3:H1()H2()H3()/0: '); end;

    [Test]
    procedure SD_Next_long() begin SD('Long PNext Show Close', 'Long ret=No PNext{StringLengthExceeded|LEN10} host=abcdefghijk line=//No Show Close end=3:H1()H2()H3()/0: '); end;

    [Test]
    procedure SD_New_long() begin SD('Long PNew Show Close', 'Long PNew!{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR Lines} host=abcdefghijk line=//No Show Close end=3:H1()H2()H3()/0: '); end;

    [Test]
    procedure SD_Set_long() begin SD('Long PSet Show Close', 'Long PSet!{TestRowNotFound|The row does not exist on the TestPage.} host=abcdefghijk line=//No Show Close end=3:H1()H2()H3()/0: '); end;

    [Test]
    procedure CD_Val_long() begin CD('Long PVal Show Close', 'Long ret=0 PVal host=abcdefghijk line=0//Yes Show Close!{TestWrapped|ERRS\\LEN10} end=3:H1()H2()H3()/0: '); end;

    [Test]
    procedure CD_Next_long() begin CD('Long PNext Show Close', 'Long ret=No PNext host=abcdefghijk line=0//Yes Show Close!{TestWrapped|ERRS\\LEN10} end=3:H1()H2()H3()/0: '); end;

    [Test]
    procedure CD_New_long() begin CD('Long PNew Show Close', 'Long PNew host=abcdefghijk line=0//Yes Show Close!{TestWrapped|ERRS\\LEN10} end=3:H1()H2()H3()/0: '); end;

    [Test]
    procedure CD_Set_long() begin CD('Long PSet Show Close', 'Long PSet host=abcdefghijk line=0/ab/Yes Show Close!{TestWrapped|ERRS\\LEN10} end=3:H1()H2()H3()/0: '); end;

    [Test]
    procedure W_Val_long() begin W('Long PVal Show Close', 'Long ret= PVal{StringLengthExceeded|LEN10} host=abcdefghijk line=//No Show Close end=3:H1()H2()H3()/0: '); end;

    [Test]
    procedure W_Next_long() begin W('Long PNext Show Close', 'Long ret=No PNext{StringLengthExceeded|LEN10} host=abcdefghijk line=//No Show Close end=3:H1()H2()H3()/0: '); end;

    [Test]
    procedure W_New_long() begin W('Long PNew Show Close', 'Long PNew!{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR Lines} host=abcdefghijk line=//No Show Close end=3:H1()H2()H3()/0: '); end;

    [Test]
    procedure W_Set_long() begin W('Long PSet Show Close', 'Long PSet!{TestRowNotFound|The row does not exist on the TestPage.} host=abcdefghijk line=//No Show Close end=3:H1()H2()H3()/0: '); end;

    [Test]
    procedure LP_Val_long() begin LP('Long PVal Show Close', 'Long ret= PVal{StringLengthExceeded|LEN10} host=abcdefghijk line=//No Show Close end=3:H1()H2()H3()/0: '); end;

    [Test]
    procedure LP_Next_long() begin LP('Long PNext Show Close', 'Long ret=No PNext{StringLengthExceeded|LEN10} host=abcdefghijk line=//No Show Close end=3:H1()H2()H3()/0: '); end;

    [Test]
    procedure LP_New_long() begin LP('Long PNew Show Close', 'Long PNew!{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR Lines} host=abcdefghijk line=//No Show Close end=3:H1()H2()H3()/0: '); end;

    [Test]
    procedure LP_Set_long() begin LP('Long PSet Show Close', 'Long PSet!{TestRowNotFound|The row does not exist on the TestPage.} host=abcdefghijk line=//No Show Close end=3:H1()H2()H3()/0: '); end;
}
