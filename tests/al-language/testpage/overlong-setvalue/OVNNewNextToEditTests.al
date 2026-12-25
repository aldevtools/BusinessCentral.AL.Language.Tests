// New() on a page with InsertAllowed = false while one control has a valid typed value and another holds an entry too long for
// its field (al-runner 11383), in both orders, and with the valid value alone. LT OVN New Denied Tests has the entry alone.
//
// Rule: New() is denied, the entry stays and Close() raises it; the valid value is not stored then. The caption in the message of the
// denied New() differs by page type.
// Fixtures: LT OVR Cell Log, Trigger Log and Page Holder, table LT OVR Named and the pages of OVNBoundaryObjects.al; the tables and
// list parts of OVNTriggerPartObjects.al; Assert. A cell is one test: the steps, and the log BC writes for them.
// Measured on BC 28.5.
// Not measured: two valid values next to the entry, a page that allows Insert.

codeunit 91114 "LT OVN New Next To Edit Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        L: Codeunit "LT OVR Cell Log";

    local procedure C(Steps: Text; Expected: Text)
    var
        P: TestPage "LT OVR NmC";
        S: Text;
    begin
        L.Data(3, 0);
        P.OpenEdit();
        foreach S in Steps.Split(' ') do begin
            asserterror begin
                case S of
                    'Name': P.Name.SetValue('x');
                    'Long': P.Note.SetValue('abcdefghijk');
                    'New': P.New();
                    'Show': L.Add(P."No.".Value() + '/' + P.Name.Value() + '/' + P.Note.Value());
                    'Close': P.Close();
                end;
                L.Done(S);
            end;
            L.After(S);
        end;
        L.StoredNamed('end=');
        L.Finish(Expected);
    end;

    local procedure Li(Steps: Text; Expected: Text)
    var
        P: TestPage "LT OVR NmL";
        S: Text;
    begin
        L.Data(3, 0);
        P.OpenEdit();
        foreach S in Steps.Split(' ') do begin
            asserterror begin
                case S of
                    'Name': P.Name.SetValue('x');
                    'Long': P.Note.SetValue('abcdefghijk');
                    'New': P.New();
                    'Show': L.Add(P."No.".Value() + '/' + P.Name.Value() + '/' + P.Note.Value());
                    'Close': P.Close();
                end;
                L.Done(S);
            end;
            L.After(S);
        end;
        L.StoredNamed('end=');
        L.Finish(Expected);
    end;

    local procedure D(Steps: Text; Expected: Text)
    var
        P: TestPage "LT OVR NmD";
        S: Text;
    begin
        L.Data(3, 0);
        P.OpenEdit();
        foreach S in Steps.Split(' ') do begin
            asserterror begin
                case S of
                    'Name': P.Name.SetValue('x');
                    'Long': P.Note.SetValue('abcdefghijk');
                    'New': P.New();
                    'Show': L.Add(P."No.".Value() + '/' + P.Name.Value() + '/' + P.Note.Value());
                    'Close': P.Close();
                end;
                L.Done(S);
            end;
            L.After(S);
        end;
        L.StoredNamed('end=');
        L.Finish(Expected);
    end;

    local procedure CD(Steps: Text; Expected: Text)
    var
        P: TestPage "LT OVR NmCD";
        S: Text;
    begin
        L.Data(3, 0);
        P.OpenEdit();
        foreach S in Steps.Split(' ') do begin
            asserterror begin
                case S of
                    'Name': P.Name.SetValue('x');
                    'Long': P.Note.SetValue('abcdefghijk');
                    'New': P.New();
                    'Show': L.Add(P."No.".Value() + '/' + P.Name.Value() + '/' + P.Note.Value());
                    'Close': P.Close();
                end;
                L.Done(S);
            end;
            L.After(S);
        end;
        L.StoredNamed('end=');
        L.Finish(Expected);
    end;

    local procedure SD(Steps: Text; Expected: Text)
    var
        P: TestPage "LT OVR NmSD";
        S: Text;
    begin
        L.Data(3, 0);
        P.OpenEdit();
        foreach S in Steps.Split(' ') do begin
            asserterror begin
                case S of
                    'Name': P.Name.SetValue('x');
                    'Long': P.Note.SetValue('abcdefghijk');
                    'New': P.New();
                    'Show': L.Add(P."No.".Value() + '/' + P.Name.Value() + '/' + P.Note.Value());
                    'Close': P.Close();
                end;
                L.Done(S);
            end;
            L.After(S);
        end;
        L.StoredNamed('end=');
        L.Finish(Expected);
    end;

    local procedure W(Steps: Text; Expected: Text)
    var
        P: TestPage "LT OVR NmW";
        S: Text;
    begin
        L.Data(3, 0);
        P.OpenEdit();
        foreach S in Steps.Split(' ') do begin
            asserterror begin
                case S of
                    'Name': P.Name.SetValue('x');
                    'Long': P.Note.SetValue('abcdefghijk');
                    'New': P.New();
                    'Show': L.Add(P."No.".Value() + '/' + P.Name.Value() + '/' + P.Note.Value());
                    'Close': P.Close();
                end;
                L.Done(S);
            end;
            L.After(S);
        end;
        L.StoredNamed('end=');
        L.Finish(Expected);
    end;

    local procedure LP(Steps: Text; Expected: Text)
    var
        P: TestPage "LT OVR NmLP";
        S: Text;
    begin
        L.Data(3, 0);
        P.OpenEdit();
        foreach S in Steps.Split(' ') do begin
            asserterror begin
                case S of
                    'Name': P.Name.SetValue('x');
                    'Long': P.Note.SetValue('abcdefghijk');
                    'New': P.New();
                    'Show': L.Add(P."No.".Value() + '/' + P.Name.Value() + '/' + P.Note.Value());
                    'Close': P.Close();
                end;
                L.Done(S);
            end;
            L.After(S);
        end;
        L.StoredNamed('end=');
        L.Finish(Expected);
    end;

    local procedure NP(Steps: Text; Expected: Text)
    var
        P: TestPage "LT OVR NmNP";
        S: Text;
    begin
        L.Data(3, 0);
        P.OpenEdit();
        foreach S in Steps.Split(' ') do begin
            asserterror begin
                case S of
                    'Name': P.Name.SetValue('x');
                    'Long': P.Note.SetValue('abcdefghijk');
                    'New': P.New();
                    'Show': L.Add(P."No.".Value() + '/' + P.Name.Value() + '/' + P.Note.Value());
                    'Close': P.Close();
                end;
                L.Done(S);
            end;
            L.After(S);
        end;
        L.StoredNamed('end=');
        L.Finish(Expected);
    end;

    [Test]
    procedure C_Name() begin C('Name New Show Close', 'Name New!{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NmC - H1} H1/x/ Show Close end=3:H1(x,)H2(,)H3(,) '); end;

    [Test]
    procedure C_NameLong() begin C('Name Long New Show Close', 'Name Long New!{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NmC - H1} H1/x/abcdefghijk Show Close!{TestWrapped|LEN10} end=3:H1(,)H2(,)H3(,) '); end;

    [Test]
    procedure C_LongName() begin C('Long Name New Show Close', 'Long Name New!{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NmC - H1} H1/x/abcdefghijk Show Close!{TestWrapped|LEN10} end=3:H1(,)H2(,)H3(,) '); end;

    [Test]
    procedure L_Name() begin Li('Name New Show Close', 'Name New!{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NmL} H1/x/ Show Close end=3:H1(x,)H2(,)H3(,) '); end;

    [Test]
    procedure L_NameLong() begin Li('Name Long New Show Close', 'Name Long New!{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NmL} H1/x/abcdefghijk Show Close!{TestWrapped|LEN10} end=3:H1(,)H2(,)H3(,) '); end;

    [Test]
    procedure L_LongName() begin Li('Long Name New Show Close', 'Long Name New!{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NmL} H1/x/abcdefghijk Show Close!{TestWrapped|LEN10} end=3:H1(,)H2(,)H3(,) '); end;

    [Test]
    procedure D_Name() begin D('Name New Show Close', 'Name New!{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NmD - H1} H1/x/ Show Close end=3:H1(x,)H2(,)H3(,) '); end;

    [Test]
    procedure D_NameLong() begin D('Name Long New Show Close', 'Name Long New!{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NmD - H1} H1/x/abcdefghijk Show Close!{TestWrapped|LEN10} end=3:H1(,)H2(,)H3(,) '); end;

    [Test]
    procedure D_LongName() begin D('Long Name New Show Close', 'Long Name New!{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NmD - H1} H1/x/abcdefghijk Show Close!{TestWrapped|LEN10} end=3:H1(,)H2(,)H3(,) '); end;

    [Test]
    procedure CD_Name() begin CD('Name New Show Close', 'Name New!{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NmCD - H1} H1/x/ Show Close{NSFormNotOpened|Server page is not open.} end=3:H1(,)H2(,)H3(,) '); end;

    [Test]
    procedure CD_NameLong() begin CD('Name Long New Show Close', 'Name Long New!{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NmCD - H1} H1/x/abcdefghijk Show Close!{TestWrapped|ERRS\\LEN10} end=3:H1(,)H2(,)H3(,) '); end;

    [Test]
    procedure CD_LongName() begin CD('Long Name New Show Close', 'Long Name New!{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NmCD - H1} H1/x/abcdefghijk Show Close!{TestWrapped|ERRS\\LEN10} end=3:H1(,)H2(,)H3(,) '); end;

    [Test]
    procedure SD_Name() begin SD('Name New Show Close', 'Name New!{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NmSD - H1} H1/x/ Show Close end=3:H1(x,)H2(,)H3(,) '); end;

    [Test]
    procedure SD_NameLong() begin SD('Name Long New Show Close', 'Name Long New!{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NmSD - H1} H1/x/abcdefghijk Show Close!{TestWrapped|LEN10} end=3:H1(,)H2(,)H3(,) '); end;

    [Test]
    procedure SD_LongName() begin SD('Long Name New Show Close', 'Long Name New!{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NmSD - H1} H1/x/abcdefghijk Show Close!{TestWrapped|LEN10} end=3:H1(,)H2(,)H3(,) '); end;

    [Test]
    procedure W_Name() begin W('Name New Show Close', 'Name New!{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NmW} H1/x/ Show Close end=3:H1(x,)H2(,)H3(,) '); end;

    [Test]
    procedure W_NameLong() begin W('Name Long New Show Close', 'Name Long New!{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NmW} H1/x/abcdefghijk Show Close!{TestWrapped|LEN10} end=3:H1(,)H2(,)H3(,) '); end;

    [Test]
    procedure W_LongName() begin W('Long Name New Show Close', 'Long Name New!{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NmW} H1/x/abcdefghijk Show Close!{TestWrapped|LEN10} end=3:H1(,)H2(,)H3(,) '); end;

    [Test]
    procedure LP_Name() begin LP('Name New Show Close', 'Name New!{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NmLP - H1} H1/x/ Show Close end=3:H1(x,)H2(,)H3(,) '); end;

    [Test]
    procedure LP_NameLong() begin LP('Name Long New Show Close', 'Name Long New!{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NmLP - H1} H1/x/abcdefghijk Show Close!{TestWrapped|LEN10} end=3:H1(,)H2(,)H3(,) '); end;

    [Test]
    procedure LP_LongName() begin LP('Long Name New Show Close', 'Long Name New!{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NmLP - H1} H1/x/abcdefghijk Show Close!{TestWrapped|LEN10} end=3:H1(,)H2(,)H3(,) '); end;

    [Test]
    procedure NP_Name() begin NP('Name New Show Close', 'Name New!{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NmNP} H1/x/ Show Close end=3:H1(x,)H2(,)H3(,) '); end;

    [Test]
    procedure NP_NameLong() begin NP('Name Long New Show Close', 'Name Long New!{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NmNP} H1/x/abcdefghijk Show Close!{TestWrapped|LEN10} end=3:H1(,)H2(,)H3(,) '); end;

    [Test]
    procedure NP_LongName() begin NP('Long Name New Show Close', 'Long Name New!{DB:ClientInsertDenied|New method failed because Insert is not allowed. Page = LT OVR NmNP} H1/x/abcdefghijk Show Close!{TestWrapped|LEN10} end=3:H1(,)H2(,)H3(,) '); end;
}
