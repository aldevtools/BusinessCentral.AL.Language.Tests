// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onaftergetrecord-page-trigger
// Scope: in-scope
//
// How many rows of a linked ListPart Business Central reads in one load. The part logs every OnAfterGetRecord
// (r<Line No.>) and OnAfterGetCurrRecord (c<Line No.>). A run of r two apart is written r200..238.
// "r x, r x, c x" is written mx, and a run of those mA..B. The held line is 200 (201 after the link changed).
// "BelowN_AboveM" = N rows below the held line and M rows above it. |name: starts the log of one step,
// =x is the row the part shows after it. |next: and |prev: walk to the end and list the moves that read more rows.
// Cells: O first open, S action that succeeds, X it changes the link, H host moves to another header,
// F first move after a failed action, G the same with the link changed and committed, N New() on the host,
// C an action inserts a line before the held one, BR/BRC Last/Next/First after a failed action that
// changed the link (without/with OnAfterGetCurrRecord).
// Measured on the 28 series. Not measured: temporary parts, OnFindRecord/OnNextRecord parts, const links,
// a sorting other than the primary key, the web client.

codeunit 60863 "PLS Load Size No Curr"
{
    Subtype = Test;

    var
        Log: Codeunit "PLS Log R";
        Assert: Codeunit Assert;
        Host: TestPage "PLS Host R";
        Out: Text;

    local procedure Seg(Name: Text)
    begin
        Out += '|' + Name + ':' + Log.Take();
    end;

    local procedure Shown(Name: Text)
    begin
        Seg(Name);
        Out += ' =' + Host.Lines."Line No.".Value();
    end;

    local procedure Plain(Reads: Text; Row: Text): Boolean
    begin
        exit(Reads in ['', 'c' + Row, 'r' + Row, 'r' + Row + ' r' + Row + ' c' + Row]);
    end;

    // The error text is cut at 2,048 characters: "rX rX cX" is written mX, and a run of them mA..B.
    local procedure Compact(Source: Text) Result: Text
    var
        Token: Text;
        FirstNo: Integer;
        LastNo: Integer;
        No: Integer;
        i: Integer;
    begin
        for i := 99 to 302 do
            Source := Source.Replace(StrSubstNo('r%1 r%1 c%1', i), 'm' + Format(i));
        foreach Token in Source.Split(' ') do
            if (StrLen(Token) > 1) and (CopyStr(Token, 1, 1) = 'm') and Evaluate(No, CopyStr(Token, 2)) then begin
                if (FirstNo <> 0) and ((No = LastNo + 2) or (No = LastNo - 2)) then
                    LastNo := No
                else begin
                    Result += Run(FirstNo, LastNo);
                    FirstNo := No;
                    LastNo := No;
                end;
            end else begin
                Result += Run(FirstNo, LastNo);
                FirstNo := 0;
                Result += ' ' + Token;
            end;
        Result += Run(FirstNo, LastNo);
        Result := DelChr(Result, '<', ' ');
    end;

    local procedure Run(FirstNo: Integer; LastNo: Integer): Text
    begin
        if FirstNo = 0 then
            exit('');
        if FirstNo = LastNo then
            exit(' m' + Format(FirstNo));
        exit(' m' + Format(FirstNo) + '..' + Format(LastNo));
    end;

    // One move at a time. A move that reads only the shown row is only counted.
    local procedure Walk(Name: Text; Forward: Boolean)
    var
        Moved: Boolean;
        Reads: Text;
        Extra: Text;
        n: Integer;
    begin
        repeat
            if Forward then
                Moved := Host.Lines.Next()
            else
                Moved := Host.Lines.Previous();
            Reads := Log.Take();
            if Moved then
                n += 1;
            if Moved then begin
                if not Plain(Reads, Host.Lines."Line No.".Value()) then
                    Extra += ' [move ' + Format(n) + ' at ' + Host.Lines."Line No.".Value() + ': ' + Reads + ']';
            end else
                if Reads <> '' then
                    Extra += ' [after the end: ' + Reads + ']';
        until (not Moved) or (n > 120);
        Out += '|' + Name + ':moves=' + Format(n) + Extra + ' =' + Host.Lines."Line No.".Value();
    end;

    local procedure WalkBoth()
    begin
        Walk('next', true);
        Walk('prev', false);
    end;

    local procedure Start(Above1: Integer; Below1: Integer; Above2: Integer; Below2: Integer)
    var
        Data: Codeunit "PLS Data";
    begin
        Data.Make(Above1, Below1, Above2, Below2);
        Out := '';
        Clear(Host);
        Log.Reset();
        Host.OpenEdit();
        Shown('open');
    end;

    local procedure Hold(LineNo: Integer)
    begin
        Host.Lines.GoToKey(LineNo);
        Shown('goto');
    end;

    local procedure Finish(Expected: Text)
    begin
        Host.Close();
        Assert.AreEqual(Expected, Compact(Out), 'rows the part read');
    end;

    [Test]
    procedure BR_Last_Above0()
    begin
        Start(1, 1, 0, 2);
        Hold(200);
        asserterror Host.ChgFail.Invoke();
        Shown('fail');
        Out += ' ret=' + Format(Host.Lines.Last());
        Shown('move');
        WalkBoth();
        Finish('|open:r198..202 r198 =198|goto: =200|fail:r200 =200 ret=Yes|move:r201..205 r201 =201|next:moves=3 =0|prev:moves=3 =201');
    end;

    [Test]
    procedure BR_Next_Above0()
    begin
        Start(1, 1, 0, 2);
        Hold(200);
        asserterror Host.ChgFail.Invoke();
        Shown('fail');
        Out += ' ret=' + Format(Host.Lines.Next());
        Shown('move');
        WalkBoth();
        Finish('|open:r198..202 r198 =198|goto: =200|fail:r200 =200 ret=Yes|move:r201..205 r201 =201|next:moves=3 =0|prev:moves=3 =201');
    end;

    [Test]
    procedure BR_First_Above0()
    begin
        Start(1, 1, 0, 2);
        Hold(200);
        asserterror Host.ChgFail.Invoke();
        Shown('fail');
        Out += ' ret=' + Format(Host.Lines.First());
        Shown('move');
        WalkBoth();
        Finish('|open:r198..202 r198 =198|goto: =200|fail:r200 =200 ret=Yes|move:r201..205 r201 =201|next:moves=3 =0|prev:moves=3 =201');
    end;

    [Test]
    procedure BR_Last_Above1()
    begin
        Start(1, 1, 1, 2);
        Hold(200);
        asserterror Host.ChgFail.Invoke();
        Shown('fail');
        Out += ' ret=' + Format(Host.Lines.Last());
        Shown('move');
        WalkBoth();
        Finish('|open:r198..202 r198 =198|goto: =200|fail:r200 =200 ret=Yes|move:r199..205 r199 =199|next:moves=4 =0|prev:moves=4 =199');
    end;

    [Test]
    procedure BR_Next_Above1()
    begin
        Start(1, 1, 1, 2);
        Hold(200);
        asserterror Host.ChgFail.Invoke();
        Shown('fail');
        Out += ' ret=' + Format(Host.Lines.Next());
        Shown('move');
        WalkBoth();
        Finish('|open:r198..202 r198 =198|goto: =200|fail:r200 =200 ret=Yes|move:r201..205 r201..199 =201|next:moves=3 =0|prev:moves=4 =199');
    end;

    [Test]
    procedure BR_First_Above1()
    begin
        Start(1, 1, 1, 2);
        Hold(200);
        asserterror Host.ChgFail.Invoke();
        Shown('fail');
        Out += ' ret=' + Format(Host.Lines.First());
        Shown('move');
        WalkBoth();
        Finish('|open:r198..202 r198 =198|goto: =200|fail:r200 =200 ret=Yes|move:r201..205 r201..199 =201|next:moves=3 =0|prev:moves=4 =199');
    end;

    [Test]
    procedure BR_Last_Above9()
    begin
        Start(1, 1, 9, 2);
        Hold(200);
        asserterror Host.ChgFail.Invoke();
        Shown('fail');
        Out += ' ret=' + Format(Host.Lines.Last());
        Shown('move');
        WalkBoth();
        Finish('|open:r198..202 r198 =198|goto: =200|fail:r200 =200 ret=Yes|move:r183..205 r183 =183|next:moves=12 =0|prev:moves=12 =183');
    end;

    [Test]
    procedure BR_Next_Above9()
    begin
        Start(1, 1, 9, 2);
        Hold(200);
        asserterror Host.ChgFail.Invoke();
        Shown('fail');
        Out += ' ret=' + Format(Host.Lines.Next());
        Shown('move');
        WalkBoth();
        Finish('|open:r198..202 r198 =198|goto: =200|fail:r200 =200 ret=Yes|move:r201..205 r201..183 =201|next:moves=3 =0|prev:moves=12 =183');
    end;

    [Test]
    procedure BR_First_Above9()
    begin
        Start(1, 1, 9, 2);
        Hold(200);
        asserterror Host.ChgFail.Invoke();
        Shown('fail');
        Out += ' ret=' + Format(Host.Lines.First());
        Shown('move');
        WalkBoth();
        Finish('|open:r198..202 r198 =198|goto: =200|fail:r200 =200 ret=Yes|move:r201..205 r201..183 =201|next:moves=3 =0|prev:moves=12 =183');
    end;

    [Test]
    procedure BR_Last_Above21()
    begin
        Start(1, 1, 21, 2);
        Hold(200);
        asserterror Host.ChgFail.Invoke();
        Shown('fail');
        Out += ' ret=' + Format(Host.Lines.Last());
        Shown('move');
        WalkBoth();
        Finish('|open:r198..202 r198 =198|goto: =200|fail:r200 =200 ret=Yes|move:r159..197 r159 r197..205 =159|next:moves=24 =0|prev:moves=24 =159');
    end;

    [Test]
    procedure BR_Next_Above21()
    begin
        Start(1, 1, 21, 2);
        Hold(200);
        asserterror Host.ChgFail.Invoke();
        Shown('fail');
        Out += ' ret=' + Format(Host.Lines.Next());
        Shown('move');
        WalkBoth();
        Finish('|open:r198..202 r198 =198|goto: =200|fail:r200 =200 ret=Yes|move:r201..205 r201..161 r201 r161..159 =201|next:moves=3 =0|prev:moves=24 =159');
    end;

    [Test]
    procedure BR_First_Above21()
    begin
        Start(1, 1, 21, 2);
        Hold(200);
        asserterror Host.ChgFail.Invoke();
        Shown('fail');
        Out += ' ret=' + Format(Host.Lines.First());
        Shown('move');
        WalkBoth();
        Finish('|open:r198..202 r198 =198|goto: =200|fail:r200 =200 ret=Yes|move:r201..205 r201..161 r201 r161..159 =201|next:moves=3 =0|prev:moves=24 =159');
    end;
}
