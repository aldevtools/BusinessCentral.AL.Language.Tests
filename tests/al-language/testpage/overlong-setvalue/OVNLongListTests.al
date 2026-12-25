// A List whose OnFindRecord and OnNextRecord log their calls holds an entry too long for its field (al-runner 11383) after the
// test moved to another place of the list: which triggers run at the step after the entry, and what the step answers.
// [F-Yes;N1=1x50;] = OnFindRecord('-') answered Yes, then OnNextRecord(1) answered 1, 50 times. Mid = GoToKey of the middle row.
// NI = the list has no line for a new row (InsertAllowed = false), WL = it has one. The number is the number of rows.
//
// Rule: at the step after the too long entry Next(), Previous(), First() and a Last() that was there before run no
// OnFindRecord and no OnNextRecord; the page answers from the rows it has read. Last() from the first rows reads on with
// OnNextRecord.
// Fixtures: LT OVR Cell Log, Trigger Log and Page Holder, table LT OVR Named and the pages of OVNBoundaryObjects.al; the tables and
// list parts of OVNTriggerPartObjects.al; Assert. A cell is one test: the steps, and the log BC writes for them.
// Measured on BC 28.5.
// Not measured: other numbers of rows, a list with a source table filter, the other page types.

codeunit 91113 "LT OVN Long List Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        L: Codeunit "LT OVR Cell Log";

    local procedure NI(Rows: Integer; Steps: Text; Expected: Text)
    var
        P: TestPage "LT OVR LogNI";
        S: Text;
    begin
        L.Data(Rows, 0);
        P.OpenEdit();
        foreach S in ('Open ' + Steps + ' Show Close').Split(' ') do begin
            asserterror begin
                case S of
                    'Long': P.Note.SetValue('abcdefghijk');
                    'First': L.Add('ret=' + Format(P.First()));
                    'Last': L.Add('ret=' + Format(P.Last()));
                    'Next': L.Add('ret=' + Format(P.Next()));
                    'Prev': L.Add('ret=' + Format(P.Previous()));
                    'Mid': L.Add('ret=' + Format(P.GoToKey(L.RowKey(Rows div 2 + 1, Rows))));
                    'Show': L.Add(P."No.".Value() + '/' + P.Note.Value());
                    'Close': P.Close();
                end;
                L.Done(S);
            end;
            L.After(S);
        end;
        L.Finish(Expected);
    end;

    local procedure WL(Rows: Integer; Steps: Text; Expected: Text)
    var
        P: TestPage "LT OVR LogL";
        S: Text;
    begin
        L.Data(Rows, 0);
        P.OpenEdit();
        foreach S in ('Open ' + Steps + ' Show Close').Split(' ') do begin
            asserterror begin
                case S of
                    'Long': P.Note.SetValue('abcdefghijk');
                    'First': L.Add('ret=' + Format(P.First()));
                    'Last': L.Add('ret=' + Format(P.Last()));
                    'Next': L.Add('ret=' + Format(P.Next()));
                    'Prev': L.Add('ret=' + Format(P.Previous()));
                    'Mid': L.Add('ret=' + Format(P.GoToKey(L.RowKey(Rows div 2 + 1, Rows))));
                    'Show': L.Add(P."No.".Value() + '/' + P.Note.Value());
                    'Close': P.Close();
                end;
                L.Done(S);
            end;
            L.After(S);
        end;
        L.Finish(Expected);
    end;

    [Test]
    procedure NI200_Last_Next_none() begin NI(200, 'Last Next', 'Open[F=><Yes;N1=1x19;N-1=0;] ret=Yes Last[N1=1x180;N1=0;] ret=No Next H200/ Show Close '); end;

    [Test]
    procedure NI200_Last_Prev_none() begin NI(200, 'Last Prev', 'Open[F=><Yes;N1=1x19;N-1=0;] ret=Yes Last[N1=1x180;N1=0;] ret=Yes Prev H199/ Show Close '); end;

    [Test]
    procedure NI200_Last_long_Next() begin NI(200, 'Last Long Next', 'Open[F=><Yes;N1=1x19;N-1=0;] ret=Yes Last[N1=1x180;N1=0;] Long ret=No Next H200/abcdefghijk Show Close!{TestWrapped|LEN10} '); end;

    [Test]
    procedure NI200_Last_long_Prev() begin NI(200, 'Last Long Prev', 'Open[F=><Yes;N1=1x19;N-1=0;] ret=Yes Last[N1=1x180;N1=0;] Long ret=No Prev{StringLengthExceeded|LEN10} H200/abcdefghijk Show Close '); end;

    [Test]
    procedure NI200_Last_long_First() begin NI(200, 'Last Long First', 'Open[F=><Yes;N1=1x19;N-1=0;] ret=Yes Last[N1=1x180;N1=0;] Long ret=No First{StringLengthExceeded|LEN10} H200/abcdefghijk Show Close '); end;

    [Test]
    procedure NI200_Last_long_Last() begin NI(200, 'Last Long Last', 'Open[F=><Yes;N1=1x19;N-1=0;] ret=Yes Last[N1=1x180;N1=0;] Long ret=Yes Last H200/abcdefghijk Show Close!{TestWrapped|LEN10} '); end;

    [Test]
    procedure NI200_Last_long() begin NI(200, 'Last Long', 'Open[F=><Yes;N1=1x19;N-1=0;] ret=Yes Last[N1=1x180;N1=0;] Long H200/abcdefghijk Show Close!{TestWrapped|LEN10} '); end;

    [Test]
    procedure NI200_LastPrev_long_Next() begin NI(200, 'Last Prev Long Next', 'Open[F=><Yes;N1=1x19;N-1=0;] ret=Yes Last[N1=1x180;N1=0;] ret=Yes Prev Long ret=No Next{StringLengthExceeded|LEN10} H199/abcdefghijk Show Close '); end;

    [Test]
    procedure NI200_LastPrev_long_Prev() begin NI(200, 'Last Prev Long Prev', 'Open[F=><Yes;N1=1x19;N-1=0;] ret=Yes Last[N1=1x180;N1=0;] ret=Yes Prev Long ret=No Prev{StringLengthExceeded|LEN10} H199/abcdefghijk Show Close '); end;

    [Test]
    procedure NI200_Mid_long_Next() begin NI(200, 'Mid Long Next', 'Open[F=><Yes;N1=1x19;N-1=0;] ret=Yes Mid[N1=1x100;] Long ret=No Next{StringLengthExceeded|LEN10} H101/abcdefghijk Show Close '); end;

    [Test]
    procedure NI200_Mid_long_Prev() begin NI(200, 'Mid Long Prev', 'Open[F=><Yes;N1=1x19;N-1=0;] ret=Yes Mid[N1=1x100;] Long ret=No Prev{StringLengthExceeded|LEN10} H101/abcdefghijk Show Close '); end;

    [Test]
    procedure NI200_LastFirst_long_Prev() begin NI(200, 'Last First Long Prev', 'Open[F=><Yes;N1=1x19;N-1=0;] ret=Yes Last[N1=1x180;N1=0;] ret=Yes First Long ret=No Prev H001/abcdefghijk Show Close!{TestWrapped|LEN10} '); end;

    [Test]
    procedure NI200_long_Next() begin NI(200, 'Long Next', 'Open[F=><Yes;N1=1x19;N-1=0;] Long ret=No Next{StringLengthExceeded|LEN10} H001/abcdefghijk Show Close '); end;

    [Test]
    procedure NI200_long_Last() begin NI(200, 'Long Last', 'Open[F=><Yes;N1=1x19;N-1=0;] Long ret=Yes Last{StringLengthExceeded|LEN10}[N1=1x180;N1=0;] H001/abcdefghijk Show Close '); end;

    [Test]
    procedure NI3_Last_long_Next() begin NI(3, 'Last Long Next', 'Open[F=><Yes;N1=1x2;N1=0;N-1=0;] ret=Yes Last Long ret=No Next H3/abcdefghijk Show Close!{TestWrapped|LEN10} '); end;

    [Test]
    procedure NI3_Last_long_Prev() begin NI(3, 'Last Long Prev', 'Open[F=><Yes;N1=1x2;N1=0;N-1=0;] ret=Yes Last Long ret=No Prev{StringLengthExceeded|LEN10} H3/abcdefghijk Show Close '); end;

    [Test]
    procedure NI60_Last_long_Next() begin NI(60, 'Last Long Next', 'Open[F=><Yes;N1=1x19;N-1=0;] ret=Yes Last[N1=1x40;N1=0;] Long ret=No Next H060/abcdefghijk Show Close!{TestWrapped|LEN10} '); end;

    [Test]
    procedure NI60_Last_long_Prev() begin NI(60, 'Last Long Prev', 'Open[F=><Yes;N1=1x19;N-1=0;] ret=Yes Last[N1=1x40;N1=0;] Long ret=No Prev{StringLengthExceeded|LEN10} H060/abcdefghijk Show Close '); end;

    [Test]
    procedure WL200_Last_Next_none() begin WL(200, 'Last Next', 'Open[F=><Yes;N1=1x19;N-1=0;] ret=Yes Last[N1=1x180;N1=0;] ret=Yes Next / Show Close '); end;

    [Test]
    procedure WL200_Last_long_Next() begin WL(200, 'Last Long Next', 'Open[F=><Yes;N1=1x19;N-1=0;] ret=Yes Last[N1=1x180;N1=0;] Long ret=No Next{StringLengthExceeded|LEN10} H200/abcdefghijk Show Close '); end;

    [Test]
    procedure WL200_Last_long_Prev() begin WL(200, 'Last Long Prev', 'Open[F=><Yes;N1=1x19;N-1=0;] ret=Yes Last[N1=1x180;N1=0;] Long ret=No Prev{StringLengthExceeded|LEN10} H200/abcdefghijk Show Close '); end;

    [Test]
    procedure WL200_Last_long_Last() begin WL(200, 'Last Long Last', 'Open[F=><Yes;N1=1x19;N-1=0;] ret=Yes Last[N1=1x180;N1=0;] Long ret=Yes Last{StringLengthExceeded|LEN10} H200/abcdefghijk Show Close '); end;

    [Test]
    procedure WL200_Mid_long_Next() begin WL(200, 'Mid Long Next', 'Open[F=><Yes;N1=1x19;N-1=0;] ret=Yes Mid[N1=1x100;] Long ret=No Next{StringLengthExceeded|LEN10} H101/abcdefghijk Show Close '); end;

    [Test]
    procedure WL3_Last_long_Next() begin WL(3, 'Last Long Next', 'Open[F=><Yes;N1=1x2;N1=0;N-1=0;] ret=Yes Last Long ret=No Next{StringLengthExceeded|LEN10} H3/abcdefghijk Show Close '); end;
}
