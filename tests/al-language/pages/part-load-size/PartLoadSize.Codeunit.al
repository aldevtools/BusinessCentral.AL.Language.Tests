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

codeunit 60864 "PLS Load Size"
{
    Subtype = Test;

    var
        Log: Codeunit "PLS Log";
        Assert: Codeunit Assert;
        Host: TestPage "PLS Host RC";
        Cfg: Codeunit "PLS Cfg";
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
    procedure O_Below19_Above0()
    begin
        Start(0, 19, 0, 19);
        WalkBoth();
        Finish('|open:r200..238 m200 =200|next:moves=20 =0|prev:moves=20 =200');
    end;

    [Test]
    procedure O_Below50_Above50()
    begin
        Start(50, 50, 50, 50);
        WalkBoth();
        Finish('|open:r100..138 m100 =100|next:moves=101 [move 19 at 138: r138..178 m138] [move 39 at 178: r178..218 m178] [move 59 at 218: r218..258 m218] [move 79 at 258: r258..298 m258] [move 99 at 298: r298..300 m298] =0|prev:moves=101 =100');
    end;

    [Test]
    procedure S_Below0_Above0()
    begin
        Start(0, 0, 0, 0);
        Hold(200);
        Host.Ok.Invoke();
        Shown('ok');
        WalkBoth();
        Finish('|open:m200 =200|goto: =200|ok:m200 =200|next:moves=1 =0|prev:moves=1 =200');
    end;

    [Test]
    procedure S_Below0_Above3()
    begin
        Start(3, 0, 3, 0);
        Hold(200);
        Host.Ok.Invoke();
        Shown('ok');
        WalkBoth();
        Finish('|open:r194..200 m194 =194|goto:m196 m198..200 =200|ok:r200..194 m200 =200|next:moves=1 =0|prev:moves=4 =194');
    end;

    [Test]
    procedure S_Below18_Above0()
    begin
        Start(0, 18, 0, 18);
        Hold(200);
        Host.Ok.Invoke();
        Shown('ok');
        WalkBoth();
        Finish('|open:r200..236 m200 =200|goto: =200|ok:r200..236 m200 =200|next:moves=19 =0|prev:moves=19 =200');
    end;

    [Test]
    procedure S_Below19_Above0()
    begin
        Start(0, 19, 0, 19);
        Hold(200);
        Host.Ok.Invoke();
        Shown('ok');
        WalkBoth();
        Finish('|open:r200..238 m200 =200|goto: =200|ok:r200..238 m200 =200|next:moves=20 =0|prev:moves=20 =200');
    end;

    [Test]
    procedure S_Below20_Above0()
    begin
        Start(0, 20, 0, 20);
        Hold(200);
        Host.Ok.Invoke();
        Shown('ok');
        WalkBoth();
        Finish('|open:r200..238 m200 =200|goto: =200|ok:r200..238 m200 =200|next:moves=21 [move 19 at 238: r238..240 m238] =0|prev:moves=21 =200');
    end;

    [Test]
    procedure S_Below50_Above3()
    begin
        Start(3, 50, 3, 50);
        Hold(200);
        Host.Ok.Invoke();
        Shown('ok');
        WalkBoth();
        Finish('|open:r194..232 m194 =194|goto:m196 m198..200 =200|ok:r200..238 r200..194 m200 =200|next:moves=51 [move 19 at 238: r238..278 m238] [move 39 at 278: r278..300 m278] =0|prev:moves=54 =194');
    end;

    [Test]
    procedure S_Below0_Above19()
    begin
        Start(19, 0, 19, 0);
        Hold(200);
        Host.Ok.Invoke();
        Shown('ok');
        WalkBoth();
        Finish('|open:r162..200 m162 =162|goto:m164 m166..200 =200|ok:r200..162 m200 =200|next:moves=1 =0|prev:moves=20 =162');
    end;

    [Test]
    procedure S_Below0_Above20()
    begin
        Start(20, 0, 20, 0);
        Hold(200);
        Host.Ok.Invoke();
        Shown('ok');
        WalkBoth();
        Finish('|open:r160..198 m160 =160|goto:m162 m164..196 r198..200 m198..200 =200|ok:r200..160 m200 =200|next:moves=1 =0|prev:moves=21 =160');
    end;

    [Test]
    procedure S_Below0_Above21()
    begin
        Start(21, 0, 21, 0);
        Hold(200);
        Host.Ok.Invoke();
        Shown('ok');
        WalkBoth();
        Finish('|open:r158..196 m158 =158|goto:m160 m162..194 r196..200 m196..200 =200|ok:r200..160 r200 r160..158 m200 =200|next:moves=1 =0|prev:moves=22 =158');
    end;

    [Test]
    procedure S_Below0_Above90()
    begin
        Start(90, 0, 90, 0);
        Hold(200);
        Host.Ok.Invoke();
        Shown('ok');
        WalkBoth();
        Finish('|open:r20..58 r20 r20 c20 =20|goto:r22 r22 c22 r24 r24 c24 r26 r26 c26 r28 r28 c28 r30 r30 c30 r32 r32 c32 r34 r34 c34 r36 r36 c36 r38 r38 c38 r40 r40 c40 r42 r42 c42 r44 r44 c44 r46 r46 c46 r48 r48 c48 r50 r50 c50 r52 r52 c52 r54 r54 c54 r56 r56 c56 r58..98 r58 r58 c58 r60 r60 c60 r62 r62 c62 r64 r64 c64 r66 r66 c66 r68 r68 c68 r70 r70 c70 r72 r72 c72 r74 r74 c74 r76 r76 c76 r78 r78 c78 r80 r80 c80 r82 r82 c82 r84 r84 c84 r86 r86 c86 r88 r88 c88 r90 r90 c90 r92 r92 c92 r94 r94 c94 r96 r96 c96 r98..138 r98 r98 c98 m100..136 r138..178 m138..176 r178..200 m178..200 =200|ok:r200..160 r200 r160..120 r200 r120..80 m200 =200|next:moves=1 =0|prev:moves=61 [after the end: r78..40] =80');
    end;

    [Test]
    procedure S_Below3_Above90()
    begin
        Start(90, 3, 90, 3);
        Hold(200);
        Host.Ok.Invoke();
        Shown('ok');
        WalkBoth();
        Finish('|open:r20..58 r20 r20 c20 =20|goto:r22 r22 c22 r24 r24 c24 r26 r26 c26 r28 r28 c28 r30 r30 c30 r32 r32 c32 r34 r34 c34 r36 r36 c36 r38 r38 c38 r40 r40 c40 r42 r42 c42 r44 r44 c44 r46 r46 c46 r48 r48 c48 r50 r50 c50 r52 r52 c52 r54 r54 c54 r56 r56 c56 r58..98 r58 r58 c58 r60 r60 c60 r62 r62 c62 r64 r64 c64 r66 r66 c66 r68 r68 c68 r70 r70 c70 r72 r72 c72 r74 r74 c74 r76 r76 c76 r78 r78 c78 r80 r80 c80 r82 r82 c82 r84 r84 c84 r86 r86 c86 r88 r88 c88 r90 r90 c90 r92 r92 c92 r94 r94 c94 r96 r96 c96 r98..138 r98 r98 c98 m100..136 r138..178 m138..176 r178..206 m178..200 =200|ok:r200..206 r200..160 r200 r160..120 r200 r120..80 m200 =200|next:moves=4 =0|prev:moves=64 [after the end: r78..40] =80');
    end;

    [Test]
    procedure S_Below4_Above50()
    begin
        Start(50, 4, 50, 4);
        Hold(200);
        Host.Ok.Invoke();
        Shown('ok');
        WalkBoth();
        Finish('|open:r100..138 m100 =100|goto:m102 m104..136 r138..178 m138..176 r178..208 m178..200 =200|ok:r200..208 r200..160 r200 r160..100 m200 =200|next:moves=5 =0|prev:moves=55 =100');
    end;

    [Test]
    procedure S_Below8_Above90()
    begin
        Start(90, 8, 90, 8);
        Hold(200);
        Host.Ok.Invoke();
        Shown('ok');
        WalkBoth();
        Finish('|open:r20..58 r20 r20 c20 =20|goto:r22 r22 c22 r24 r24 c24 r26 r26 c26 r28 r28 c28 r30 r30 c30 r32 r32 c32 r34 r34 c34 r36 r36 c36 r38 r38 c38 r40 r40 c40 r42 r42 c42 r44 r44 c44 r46 r46 c46 r48 r48 c48 r50 r50 c50 r52 r52 c52 r54 r54 c54 r56 r56 c56 r58..98 r58 r58 c58 r60 r60 c60 r62 r62 c62 r64 r64 c64 r66 r66 c66 r68 r68 c68 r70 r70 c70 r72 r72 c72 r74 r74 c74 r76 r76 c76 r78 r78 c78 r80 r80 c80 r82 r82 c82 r84 r84 c84 r86 r86 c86 r88 r88 c88 r90 r90 c90 r92 r92 c92 r94 r94 c94 r96 r96 c96 r98..138 r98 r98 c98 m100..136 r138..178 m138..176 r178..216 m178..200 =200|ok:r200..216 r200..160 r200 r160..80 m200 =200|next:moves=9 =0|prev:moves=89 [move 70 at 78: r78..40 r78 r78 c78] [after the end: r38..20] =40');
    end;

    [Test]
    procedure S_Below9_Above50()
    begin
        Start(50, 9, 50, 9);
        Hold(200);
        Host.Ok.Invoke();
        Shown('ok');
        WalkBoth();
        Finish('|open:r100..138 m100 =100|goto:m102 m104..136 r138..178 m138..176 r178..218 m178..200 =200|ok:r200..218 r200..160 m200 =200|next:moves=10 =0|prev:moves=50 [move 31 at 158: r158..120 m158] [after the end: r118..100] =120');
    end;

    [Test]
    procedure S_Below10_Above90()
    begin
        Start(90, 10, 90, 10);
        Hold(200);
        Host.Ok.Invoke();
        Shown('ok');
        WalkBoth();
        Finish('|open:r20..58 r20 r20 c20 =20|goto:r22 r22 c22 r24 r24 c24 r26 r26 c26 r28 r28 c28 r30 r30 c30 r32 r32 c32 r34 r34 c34 r36 r36 c36 r38 r38 c38 r40 r40 c40 r42 r42 c42 r44 r44 c44 r46 r46 c46 r48 r48 c48 r50 r50 c50 r52 r52 c52 r54 r54 c54 r56 r56 c56 r58..98 r58 r58 c58 r60 r60 c60 r62 r62 c62 r64 r64 c64 r66 r66 c66 r68 r68 c68 r70 r70 c70 r72 r72 c72 r74 r74 c74 r76 r76 c76 r78 r78 c78 r80 r80 c80 r82 r82 c82 r84 r84 c84 r86 r86 c86 r88 r88 c88 r90 r90 c90 r92 r92 c92 r94 r94 c94 r96 r96 c96 r98..138 r98 r98 c98 m100..136 r138..178 m138..176 r178..218 m178..200 =200|ok:r200..220 r200..160 m200 =200|next:moves=11 =0|prev:moves=51 [move 32 at 158: r158..120 m158] [after the end: r118..80] =120');
    end;

    [Test]
    procedure S_Below18_Above50()
    begin
        Start(50, 18, 50, 18);
        Hold(200);
        Host.Ok.Invoke();
        Shown('ok');
        WalkBoth();
        Finish('|open:r100..138 m100 =100|goto:m102 m104..136 r138..178 m138..176 r178..218 m178..200 =200|ok:r200..236 r200..160 m200 =200|next:moves=19 =0|prev:moves=59 [move 40 at 158: r158..120 m158] [after the end: r118..100] =120');
    end;

    [Test]
    procedure S_Below50_Above50()
    begin
        Start(50, 50, 50, 50);
        Hold(200);
        Host.Ok.Invoke();
        Shown('ok');
        WalkBoth();
        Finish('|open:r100..138 m100 =100|goto:m102 m104..136 r138..178 m138..176 r178..218 m178..200 =200|ok:r200..238 r200..160 m200 =200|next:moves=51 [move 19 at 238: r238..278 m238] [move 39 at 278: r278..300 m278] =0|prev:moves=91 [move 72 at 158: r158..120 m158] [after the end: r118..100] =120');
    end;

    [Test]
    procedure S_Below50_Above90()
    begin
        Start(90, 50, 90, 50);
        Hold(200);
        Host.Ok.Invoke();
        Shown('ok');
        WalkBoth();
        Finish('|open:r20..58 r20 r20 c20 =20|goto:r22 r22 c22 r24 r24 c24 r26 r26 c26 r28 r28 c28 r30 r30 c30 r32 r32 c32 r34 r34 c34 r36 r36 c36 r38 r38 c38 r40 r40 c40 r42 r42 c42 r44 r44 c44 r46 r46 c46 r48 r48 c48 r50 r50 c50 r52 r52 c52 r54 r54 c54 r56 r56 c56 r58..98 r58 r58 c58 r60 r60 c60 r62 r62 c62 r64 r64 c64 r66 r66 c66 r68 r68 c68 r70 r70 c70 r72 r72 c72 r74 r74 c74 r76 r76 c76 r78 r78 c78 r80 r80 c80 r82 r82 c82 r84 r84 c84 r86 r86 c86 r88 r88 c88 r90 r90 c90 r92 r92 c92 r94 r94 c94 r96 r96 c96 r98..138 r98 r98 c98 m100..136 r138..178 m138..176 r178..218 m178..200 =200|ok:r200..238 r200..160 m200 =200|next:moves=51 [move 19 at 238: r238..278 m238] [move 39 at 278: r278..300 m278] =0|prev:moves=91 [move 72 at 158: r158..120 m158] [after the end: r118..80] =120');
    end;

    [Test]
    procedure X_Below0_Above90()
    begin
        Start(90, 0, 90, 0);
        Hold(200);
        Host.Chg.Invoke();
        Shown('chg');
        WalkBoth();
        Finish('|open:r20..58 r20 r20 c20 =20|goto:r22 r22 c22 r24 r24 c24 r26 r26 c26 r28 r28 c28 r30 r30 c30 r32 r32 c32 r34 r34 c34 r36 r36 c36 r38 r38 c38 r40 r40 c40 r42 r42 c42 r44 r44 c44 r46 r46 c46 r48 r48 c48 r50 r50 c50 r52 r52 c52 r54 r54 c54 r56 r56 c56 r58..98 r58 r58 c58 r60 r60 c60 r62 r62 c62 r64 r64 c64 r66 r66 c66 r68 r68 c68 r70 r70 c70 r72 r72 c72 r74 r74 c74 r76 r76 c76 r78 r78 c78 r80 r80 c80 r82 r82 c82 r84 r84 c84 r86 r86 c86 r88 r88 c88 r90 r90 c90 r92 r92 c92 r94 r94 c94 r96 r96 c96 r98..138 r98 r98 c98 m100..136 r138..178 m138..176 r178..200 m178..200 =200|chg:r201..161 r201 r161..121 r201 r121..81 m201 =201|next:moves=1 =0|prev:moves=61 [after the end: r79..41] =81');
    end;

    [Test]
    procedure X_Below50_Above50()
    begin
        Start(50, 50, 50, 50);
        Hold(200);
        Host.Chg.Invoke();
        Shown('chg');
        WalkBoth();
        Finish('|open:r100..138 m100 =100|goto:m102 m104..136 r138..178 m138..176 r178..218 m178..200 =200|chg:r201..239 r201..161 m201 =201|next:moves=51 [move 19 at 239: r239..279 m239] [move 39 at 279: r279..301 m279] =0|prev:moves=91 [move 72 at 159: r159..121 m159] [after the end: r119..101] =121');
    end;

    [Test]
    procedure H_Below0_Above21()
    begin
        Start(21, 0, 21, 0);
        Hold(200);
        Host.GoToKey('D2');
        Shown('hostmove');
        WalkBoth();
        Finish('|open:r158..196 m158 =158|goto:m160 m162..194 r196..200 m196..200 =200|hostmove:r201..161 r201 r161..159 m201 =201|next:moves=1 =0|prev:moves=22 =159');
    end;

    [Test]
    procedure H_Below0_Above90()
    begin
        Start(90, 0, 90, 0);
        Hold(200);
        Host.GoToKey('D2');
        Shown('hostmove');
        WalkBoth();
        Finish('|open:r20..58 r20 r20 c20 =20|goto:r22 r22 c22 r24 r24 c24 r26 r26 c26 r28 r28 c28 r30 r30 c30 r32 r32 c32 r34 r34 c34 r36 r36 c36 r38 r38 c38 r40 r40 c40 r42 r42 c42 r44 r44 c44 r46 r46 c46 r48 r48 c48 r50 r50 c50 r52 r52 c52 r54 r54 c54 r56 r56 c56 r58..98 r58 r58 c58 r60 r60 c60 r62 r62 c62 r64 r64 c64 r66 r66 c66 r68 r68 c68 r70 r70 c70 r72 r72 c72 r74 r74 c74 r76 r76 c76 r78 r78 c78 r80 r80 c80 r82 r82 c82 r84 r84 c84 r86 r86 c86 r88 r88 c88 r90 r90 c90 r92 r92 c92 r94 r94 c94 r96 r96 c96 r98..138 r98 r98 c98 m100..136 r138..178 m138..176 r178..200 m178..200 =200|hostmove:r201..161 r201 r161..121 m201 =201|next:moves=1 =0|prev:moves=41 [after the end: r119..81] =121');
    end;

    [Test]
    procedure H_Below3_Above50()
    begin
        Start(50, 3, 50, 3);
        Hold(200);
        Host.GoToKey('D2');
        Shown('hostmove');
        WalkBoth();
        Finish('|open:r100..138 m100 =100|goto:m102 m104..136 r138..178 m138..176 r178..206 m178..200 =200|hostmove:r201..207 r201..161 r201 r161..121 m201 =201|next:moves=4 =0|prev:moves=44 [after the end: r119..101] =121');
    end;

    [Test]
    procedure H_Below50_Above50()
    begin
        Start(50, 50, 50, 50);
        Hold(200);
        Host.GoToKey('D2');
        Shown('hostmove');
        WalkBoth();
        Finish('|open:r100..138 m100 =100|goto:m102 m104..136 r138..178 m138..176 r178..218 m178..200 =200|hostmove:r201..239 r201..161 m201 =201|next:moves=51 [move 19 at 239: r239..279 m239] [move 39 at 279: r279..301 m279] =0|prev:moves=91 [move 72 at 159: r159..121 m159] [after the end: r119..101] =121');
    end;

    [Test]
    procedure F_Below50_Above0()
    begin
        Start(0, 50, 0, 50);
        Hold(200);
        asserterror Host.Fail.Invoke();
        Shown('fail');
        Out += ' ret=' + Format(Host.Lines.Next());
        Shown('move');
        WalkBoth();
        Finish('|open:r200..238 m200 =200|goto: =200|fail: =200 ret=Yes|move:m202 r202..240 r202..200 m202 =202|next:moves=50 [move 19 at 240: r240..280 m240] [move 39 at 280: r280..300 m280] =0|prev:moves=51 =200');
    end;

    [Test]
    procedure F_Below0_Above90()
    begin
        Start(90, 0, 90, 0);
        Hold(200);
        asserterror Host.Fail.Invoke();
        Shown('fail');
        Out += ' ret=' + Format(Host.Lines.Next());
        Shown('move');
        WalkBoth();
        Finish('|open:r20..58 r20 r20 c20 =20|goto:r22 r22 c22 r24 r24 c24 r26 r26 c26 r28 r28 c28 r30 r30 c30 r32 r32 c32 r34 r34 c34 r36 r36 c36 r38 r38 c38 r40 r40 c40 r42 r42 c42 r44 r44 c44 r46 r46 c46 r48 r48 c48 r50 r50 c50 r52 r52 c52 r54 r54 c54 r56 r56 c56 r58..98 r58 r58 c58 r60 r60 c60 r62 r62 c62 r64 r64 c64 r66 r66 c66 r68 r68 c68 r70 r70 c70 r72 r72 c72 r74 r74 c74 r76 r76 c76 r78 r78 c78 r80 r80 c80 r82 r82 c82 r84 r84 c84 r86 r86 c86 r88 r88 c88 r90 r90 c90 r92 r92 c92 r94 r94 c94 r96 r96 c96 r98..138 r98 r98 c98 m100..136 r138..178 m138..176 r178..200 m178..200 =200|fail: =200 ret=Yes|move:c0 r200 r200..160 r200 r160..120 r200 r120..80 m200 c0 =0|next:moves=0 =0|prev:moves=61 [after the end: r78..40] =80');
    end;

    [Test]
    procedure F_Below3_Above50()
    begin
        Start(50, 3, 50, 3);
        Hold(200);
        asserterror Host.Fail.Invoke();
        Shown('fail');
        Out += ' ret=' + Format(Host.Lines.Next());
        Shown('move');
        WalkBoth();
        Finish('|open:r100..138 m100 =100|goto:m102 m104..136 r138..178 m138..176 r178..206 m178..200 =200|fail: =200 ret=Yes|move:m202 r202..206 r202..162 r202 r162..122 r202 r122..100 m202 =202|next:moves=3 =0|prev:moves=54 =100');
    end;

    [Test]
    procedure F_Below18_Above21()
    begin
        Start(21, 18, 21, 18);
        Hold(200);
        asserterror Host.Fail.Invoke();
        Shown('fail');
        Out += ' ret=' + Format(Host.Lines.Next());
        Shown('move');
        WalkBoth();
        Finish('|open:r158..196 m158 =158|goto:m160 m162..194 r196..236 m196..200 =200|fail: =200 ret=Yes|move:m202 r202..236 r202..162 m202 =202|next:moves=18 =0|prev:moves=38 [after the end: r160..158] =162');
    end;

    [Test]
    procedure G_Below0_Above90()
    begin
        Start(90, 0, 90, 0);
        Hold(200);
        asserterror Host.ChgFail.Invoke();
        Shown('fail');
        Out += ' ret=' + Format(Host.Lines.Next());
        Shown('move');
        WalkBoth();
        Finish('|open:r20..58 r20 r20 c20 =20|goto:r22 r22 c22 r24 r24 c24 r26 r26 c26 r28 r28 c28 r30 r30 c30 r32 r32 c32 r34 r34 c34 r36 r36 c36 r38 r38 c38 r40 r40 c40 r42 r42 c42 r44 r44 c44 r46 r46 c46 r48 r48 c48 r50 r50 c50 r52 r52 c52 r54 r54 c54 r56 r56 c56 r58..98 r58 r58 c58 r60 r60 c60 r62 r62 c62 r64 r64 c64 r66 r66 c66 r68 r68 c68 r70 r70 c70 r72 r72 c72 r74 r74 c74 r76 r76 c76 r78 r78 c78 r80 r80 c80 r82 r82 c82 r84 r84 c84 r86 r86 c86 r88 r88 c88 r90 r90 c90 r92 r92 c92 r94 r94 c94 r96 r96 c96 r98..138 r98 r98 c98 m100..136 r138..178 m138..176 r178..200 m178..200 =200|fail: =200 ret=Yes|move:c0 r21..59 r21 r59..99 r21 r21 c21 =21|next:moves=91 [move 39 at 99: r99..139 m99] [move 59 at 139: r139..179 m139] [move 79 at 179: r179..201 m179] =0|prev:moves=91 =21');
    end;

    [Test]
    procedure G_Below3_Above50()
    begin
        Start(50, 3, 50, 3);
        Hold(200);
        asserterror Host.ChgFail.Invoke();
        Shown('fail');
        Out += ' ret=' + Format(Host.Lines.Next());
        Shown('move');
        WalkBoth();
        Finish('|open:r100..138 m100 =100|goto:m102 m104..136 r138..178 m138..176 r178..206 m178..200 =200|fail: =200 ret=Yes|move:m202 r203..207 r203..163 r203 r163..123 r203 r123..101 m203 =203|next:moves=3 =0|prev:moves=54 =101');
    end;

    [Test]
    procedure G_Below50_Above50()
    begin
        Start(50, 50, 50, 50);
        Hold(200);
        asserterror Host.ChgFail.Invoke();
        Shown('fail');
        Out += ' ret=' + Format(Host.Lines.Next());
        Shown('move');
        WalkBoth();
        Finish('|open:r100..138 m100 =100|goto:m102 m104..136 r138..178 m138..176 r178..218 m178..200 =200|fail: =200 ret=Yes|move:m202 r203..241 r203..163 m203 =203|next:moves=50 [move 19 at 241: r241..281 m241] [move 39 at 281: r281..301 m281] =0|prev:moves=90 [move 71 at 161: r161..123 m161] [after the end: r121..101] =123');
    end;

    [Test]
    procedure N_Below50_Above50()
    begin
        Start(50, 50, 50, 50);
        Hold(200);
        Host.New();
        Seg('new');
        Host.GoToKey('D1');
        Shown('back');
        WalkBoth();
        Finish('|open:r100..138 m100 =100|goto:m102 m104..136 r138..178 m138..176 r178..218 m178..200 =200|new:|back: =200|next:moves=51 [move 9 at 218: r218..258 m218] [move 29 at 258: r258..298 m258] [move 49 at 298: r298..300 m298] =0|prev:moves=101 =100');
    end;

    [Test]
    procedure C_Rows3_HeldFirst()
    begin
        Start(0, 2, 0, 0);
        Hold(200);
        Cfg.Set(199);
        Host.Ins.Invoke();
        Shown('ins');
        WalkBoth();
        Finish('|open:r200..204 m200 =200|goto: =200|ins:r200..204 r200 r199 m200 =200|next:moves=3 =0|prev:moves=4 =199');
    end;

    [Test]
    procedure C_Rows3_HeldSecond()
    begin
        Start(1, 1, 0, 0);
        Hold(200);
        Cfg.Set(199);
        Host.Ins.Invoke();
        Shown('ins');
        WalkBoth();
        Finish('|open:r198..202 m198 =198|goto:m200 =200|ins:r200..202 r200 r199 r198..200 r200 c200 =200|next:moves=2 =0|prev:moves=4 =198');
    end;

    [Test]
    procedure C_Rows3_HeldLast()
    begin
        Start(2, 0, 0, 0);
        Hold(200);
        Cfg.Set(199);
        Host.Ins.Invoke();
        Shown('ins');
        WalkBoth();
        Finish('|open:r196..200 m196 =196|goto:m198 m200 =200|ins:r200 r199 r198..196 m200 =200|next:moves=1 =0|prev:moves=4 =196');
    end;

    [Test]
    procedure C_Rows20_HeldFirst()
    begin
        Start(0, 19, 0, 0);
        Hold(200);
        Cfg.Set(199);
        Host.Ins.Invoke();
        Shown('ins');
        WalkBoth();
        Finish('|open:r200..238 m200 =200|goto: =200|ins:r200..238 r200 r199 m200 =200|next:moves=20 =0|prev:moves=21 =199');
    end;

    [Test]
    procedure C_Rows20_HeldSecond()
    begin
        Start(1, 18, 0, 0);
        Hold(200);
        Cfg.Set(199);
        Host.Ins.Invoke();
        Shown('ins');
        WalkBoth();
        Finish('|open:r198..236 m198 =198|goto:m200 =200|ins:r200..236 r200 r199 r198..200 r200 c200 =200|next:moves=19 =0|prev:moves=21 =198');
    end;

    [Test]
    procedure C_Rows20_HeldLast()
    begin
        Start(19, 0, 0, 0);
        Hold(200);
        Cfg.Set(199);
        Host.Ins.Invoke();
        Shown('ins');
        WalkBoth();
        Finish('|open:r162..200 m162 =162|goto:m164 m166..200 =200|ins:r200 r199 r198..162 m200 =200|next:moves=1 =0|prev:moves=21 =162');
    end;

    [Test]
    procedure C_Rows21_HeldFirst()
    begin
        Start(0, 20, 0, 0);
        Hold(200);
        Cfg.Set(199);
        Host.Ins.Invoke();
        Shown('ins');
        WalkBoth();
        Finish('|open:r200..238 m200 =200|goto: =200|ins:r200..238 r200 r199 m200 =200|next:moves=21 [move 19 at 238: r238..240 m238] =0|prev:moves=22 =199');
    end;

    [Test]
    procedure C_Rows21_HeldSecond()
    begin
        Start(1, 19, 0, 0);
        Hold(200);
        Cfg.Set(199);
        Host.Ins.Invoke();
        Shown('ins');
        WalkBoth();
        Finish('|open:r198..236 m198 =198|goto:m200 =200|ins:r200..238 r200 r199 r198..200 r200 c200 =200|next:moves=20 =0|prev:moves=22 =198');
    end;

    [Test]
    procedure C_Rows21_HeldLast()
    begin
        Start(20, 0, 0, 0);
        Hold(200);
        Cfg.Set(199);
        Host.Ins.Invoke();
        Shown('ins');
        WalkBoth();
        Finish('|open:r160..198 m160 =160|goto:m162 m164..196 r198..200 m198..200 =200|ins:r200 r199 r198..162 r200 r162..160 m200 =200|next:moves=1 =0|prev:moves=22 =160');
    end;

    [Test]
    procedure BRC_Last_Above21()
    begin
        Start(1, 1, 21, 2);
        Hold(200);
        asserterror Host.ChgFail.Invoke();
        Shown('fail');
        Out += ' ret=' + Format(Host.Lines.Last());
        Shown('move');
        WalkBoth();
        Finish('|open:r198..202 m198 =198|goto:m200 =200|fail: =200 ret=Yes|move:c0 m202 r203..205 r203..163 r203 r163..159 m203 =203|next:moves=2 =0|prev:moves=24 =159');
    end;

    [Test]
    procedure BRC_Next_Above21()
    begin
        Start(1, 1, 21, 2);
        Hold(200);
        asserterror Host.ChgFail.Invoke();
        Shown('fail');
        Out += ' ret=' + Format(Host.Lines.Next());
        Shown('move');
        WalkBoth();
        Finish('|open:r198..202 m198 =198|goto:m200 =200|fail: =200 ret=Yes|move:m202 r203..205 r203..163 r203 r163..159 m203 =203|next:moves=2 =0|prev:moves=24 =159');
    end;

    [Test]
    procedure BRC_First_Above21()
    begin
        Start(1, 1, 21, 2);
        Hold(200);
        asserterror Host.ChgFail.Invoke();
        Shown('fail');
        Out += ' ret=' + Format(Host.Lines.First());
        Shown('move');
        WalkBoth();
        Finish('|open:r198..202 m198 =198|goto:m200 =200|fail: =200 ret=Yes|move:m198 r199..205 r199..159 m199 =199|next:moves=4 =0|prev:moves=24 =159');
    end;

    // The cells below check the one load after the host move or the action, not the walks.
    // Kind: 'H' the host moves to another header, 'X' an action changes the link, 'S' an action changes nothing.
    // Down = rows from the landed line downward, that line included. Above = rows above it.
    local procedure Load(Kind: Text[1]; Above1: Integer; Below1: Integer; Held: Integer; Above2: Integer; Below2: Integer; Expected: Text)
    begin
        Start(Above1, Below1, Above2, Below2);
        Hold(Held);
        Out := '';
        case Kind of
            'H':
                Host.GoToKey('D2');
            'X':
                Host.Chg.Invoke();
            'S':
                Host.Ok.Invoke();
        end;
        Shown('load');
        Finish('|load:' + Expected);
    end;

    // Both headers have the same number of lines.
    local procedure Same(Kind: Text[1]; Down: Integer; Above: Integer; Expected: Text)
    begin
        Load(Kind, Above, Down - 1, 200, Above, Down - 1, Expected);
    end;

    // H_D<Down>_A<Above>: a second page upward only when Down + 20 is less than 25.
    [Test]
    procedure H_D1_A20() begin Same('H', 1, 20, 'r201..161 m201 =201'); end;

    [Test]
    procedure H_D1_A40() begin Same('H', 1, 40, 'r201..161 r201 r161..121 m201 =201'); end;

    [Test]
    procedure H_D1_A41() begin Same('H', 1, 41, 'r201..161 r201 r161..121 m201 =201'); end;

    [Test]
    procedure H_D2_A50() begin Same('H', 2, 50, 'r201..203 r201..161 r201 r161..121 m201 =201'); end;

    [Test]
    procedure H_D3_A50() begin Same('H', 3, 50, 'r201..205 r201..161 r201 r161..121 m201 =201'); end;

    [Test]
    procedure H_D4_A21() begin Same('H', 4, 21, 'r201..207 r201..161 r201 r161..159 m201 =201'); end;

    [Test]
    procedure H_D4_A50() begin Same('H', 4, 50, 'r201..207 r201..161 r201 r161..121 m201 =201'); end;

    [Test]
    procedure H_D5_A20() begin Same('H', 5, 20, 'r201..209 r201..161 m201 =201'); end;

    [Test]
    procedure H_D5_A21() begin Same('H', 5, 21, 'r201..209 r201..161 m201 =201'); end;

    [Test]
    procedure H_D5_A40() begin Same('H', 5, 40, 'r201..209 r201..161 m201 =201'); end;

    [Test]
    procedure H_D5_A50() begin Same('H', 5, 50, 'r201..209 r201..161 m201 =201'); end;

    [Test]
    procedure H_D6_A50() begin Same('H', 6, 50, 'r201..211 r201..161 m201 =201'); end;

    [Test]
    procedure H_D9_A21() begin Same('H', 9, 21, 'r201..217 r201..161 m201 =201'); end;

    [Test]
    procedure H_D9_A50() begin Same('H', 9, 50, 'r201..217 r201..161 m201 =201'); end;

    [Test]
    procedure H_D10_A21() begin Same('H', 10, 21, 'r201..219 r201..161 m201 =201'); end;

    [Test]
    procedure H_D10_A41() begin Same('H', 10, 41, 'r201..219 r201..161 m201 =201'); end;

    [Test]
    procedure H_D11_A21() begin Same('H', 11, 21, 'r201..221 r201..161 m201 =201'); end;

    [Test]
    procedure H_D11_A41() begin Same('H', 11, 41, 'r201..221 r201..161 m201 =201'); end;

    [Test]
    procedure H_D19_A21() begin Same('H', 19, 21, 'r201..237 r201..161 m201 =201'); end;

    [Test]
    procedure H_D19_A41() begin Same('H', 19, 41, 'r201..237 r201..161 m201 =201'); end;

    [Test]
    procedure H_D20_A50() begin Same('H', 20, 50, 'r201..239 r201..161 m201 =201'); end;

    // The first header has another number of lines: 1, 101, or the held line is past the last line of the second header.
    [Test]
    procedure H_Old1_D5_A50() begin Load('H', 0, 0, 200, 50, 4, 'r201..209 r201..161 m201 =201'); end;

    [Test]
    procedure H_Old1_D10_A50() begin Load('H', 0, 0, 200, 50, 9, 'r201..219 r201..161 m201 =201'); end;

    [Test]
    procedure H_Old101_D1_A0() begin Load('H', 50, 50, 200, 0, 0, 'm201 =201'); end;

    [Test]
    procedure H_Old101_D2_A1() begin Load('H', 50, 50, 200, 1, 1, 'r201..203 r201..199 m201 =201'); end;

    [Test]
    procedure H_Past_D1_A50() begin Load('H', 50, 20, 230, 50, 2, 'r205..165 r205 r165..125 m205 =205'); end;

    [Test]
    procedure H_Past_D1_A2() begin Load('H', 50, 20, 230, 2, 0, 'r201..197 m201 =201'); end;

    // X: the same view lengths after an action that changes the link.
    [Test]
    procedure X_D1_A20() begin Same('X', 1, 20, 'r201..161 m201 =201'); end;

    [Test]
    procedure X_D1_A21() begin Same('X', 1, 21, 'r201..161 r201 r161..159 m201 =201'); end;

    [Test]
    procedure X_D1_A40() begin Same('X', 1, 40, 'r201..161 r201 r161..121 r201 r121 r201 c201 =201'); end;

    [Test]
    procedure X_D1_A41() begin Same('X', 1, 41, 'r201..161 r201 r161..121 r201 r121..119 m201 =201'); end;

    [Test]
    procedure X_D4_A50() begin Same('X', 4, 50, 'r201..207 r201..161 r201 r161..121 r201 r121..101 m201 =201'); end;

    [Test]
    procedure X_D5_A20() begin Same('X', 5, 20, 'r201..209 r201..161 m201 =201'); end;

    [Test]
    procedure X_D5_A21() begin Same('X', 5, 21, 'r201..209 r201..161 r201 r161..159 m201 =201'); end;

    [Test]
    procedure X_D5_A40() begin Same('X', 5, 40, 'r201..209 r201..161 r201 r161..121 m201 =201'); end;

    [Test]
    procedure X_D5_A41() begin Same('X', 5, 41, 'r201..209 r201..161 r201 r161..119 m201 =201'); end;

    [Test]
    procedure X_D9_A50() begin Same('X', 9, 50, 'r201..217 r201..161 r201 r161..101 m201 =201'); end;

    [Test]
    procedure X_D10_A41() begin Same('X', 10, 41, 'r201..219 r201..161 r201 r161..119 m201 =201'); end;

    [Test]
    procedure X_D10_A50() begin Same('X', 10, 50, 'r201..219 r201..161 m201 =201'); end;

    [Test]
    procedure X_D11_A41() begin Same('X', 11, 41, 'r201..221 r201..161 r201 r161..119 m201 =201'); end;

    [Test]
    procedure X_D19_A41() begin Same('X', 19, 41, 'r201..237 r201..161 m201 =201'); end;

    // X_L<lines>_<place of the landed line>: views of every length keep the line.
    [Test]
    procedure X_L1() begin Same('X', 1, 0, 'm201 =201'); end;

    [Test]
    procedure X_L2_First() begin Same('X', 2, 0, 'r201..203 m201 =201'); end;

    [Test]
    procedure X_L2_Last() begin Same('X', 1, 1, 'r201..199 m201 =201'); end;

    [Test]
    procedure X_L3_Middle() begin Same('X', 2, 1, 'r201..203 r201..199 m201 =201'); end;

    [Test]
    procedure X_L3_Last() begin Same('X', 1, 2, 'r201..197 m201 =201'); end;

    [Test]
    procedure X_L20_First() begin Same('X', 20, 0, 'r201..239 m201 =201'); end;

    [Test]
    procedure X_L20_Middle() begin Same('X', 11, 9, 'r201..221 r201..183 m201 =201'); end;

    [Test]
    procedure X_L20_Last() begin Same('X', 1, 19, 'r201..163 m201 =201'); end;

    [Test]
    procedure X_L21_First() begin Same('X', 21, 0, 'r201..239 m201 =201'); end;

    [Test]
    procedure X_L21_Middle() begin Same('X', 11, 10, 'r201..221 r201..181 m201 =201'); end;

    [Test]
    procedure X_L41_Middle() begin Same('X', 21, 20, 'r201..239 r201..161 m201 =201'); end;

    // W_<lines above>_<lines below the held line before the action>_D<Down>_A<Above>: what the part loaded before the action
    // decides how far it reads upward.
    [Test]
    procedure W_0_9_D5_A50() begin Load('X', 0, 9, 200, 50, 4, 'r201..209 r201..161 m201 =201'); end;

    [Test]
    procedure W_0_19_D5_A50() begin Load('X', 0, 19, 200, 50, 4, 'r201..209 r201..161 m201 =201'); end;

    [Test]
    procedure W_9_0_D1_A50() begin Load('X', 9, 0, 200, 50, 0, 'r201..161 r201 r161..121 m201 =201'); end;

    [Test]
    procedure W_9_0_D5_A50() begin Load('X', 9, 0, 200, 50, 4, 'r201..209 r201..161 r201 r161..121 m201 =201'); end;

    [Test]
    procedure W_9_0_D30_A50() begin Load('X', 9, 0, 200, 50, 29, 'r201..239 r201..161 r201 r161..121 m201 =201'); end;

    [Test]
    procedure W_10_9_D5_A50() begin Load('X', 10, 9, 200, 50, 4, 'r201..209 r201..161 r201 r161..121 m201 =201'); end;

    [Test]
    procedure W_16_0_D1_A50() begin Load('X', 16, 0, 200, 50, 0, 'r201..161 r201 r161..121 m201 =201'); end;

    [Test]
    procedure W_18_0_D1_A50() begin Load('X', 18, 0, 200, 50, 0, 'r201..161 r201 r161..121 r201 r121..101 m201 =201'); end;

    [Test]
    procedure W_19_0_D5_A50() begin Load('X', 19, 0, 200, 50, 4, 'r201..209 r201..161 r201 r161..121 m201 =201'); end;

    [Test]
    procedure W_20_0_D5_A50() begin Load('X', 20, 0, 200, 50, 4, 'r201..209 r201..161 r201 r161..101 m201 =201'); end;

    [Test]
    procedure W_20_4_D5_A50() begin Load('X', 20, 4, 200, 50, 4, 'r201..209 r201..161 r201 r161..101 m201 =201'); end;

    [Test]
    procedure W_10_10_D5_A50() begin Load('X', 10, 10, 200, 50, 4, 'r201..209 r201..161 m201 =201'); end;

    [Test]
    procedure W_50_50_D5_A50() begin Load('X', 50, 50, 200, 50, 4, 'r201..209 r201..161 m201 =201'); end;

    [Test]
    procedure W_50_50_D1_A50() begin Load('X', 50, 50, 200, 50, 0, 'r201..161 m201 =201'); end;

    [Test]
    procedure W_40_0_D1_A50() begin Load('X', 40, 0, 200, 50, 0, 'r201..161 r201 r161..121 r201 r121..101 m201 =201'); end;

    [Test]
    procedure W_50_4_D30_A50() begin Load('X', 50, 4, 200, 50, 29, 'r201..239 r201..161 r201 r161..101 m201 =201'); end;

    // S: an action that changes nothing.
    [Test]
    procedure S_D1_A40() begin Same('S', 1, 40, 'r200..160 r200 r160..120 r200 r120 r200 c200 =200'); end;

    [Test]
    procedure S_D5_A21() begin Same('S', 5, 21, 'r200..208 r200..160 r200 r160..158 m200 =200'); end;

    [Test]
    procedure S_D10_A41() begin Same('S', 10, 41, 'r200..218 r200..160 r200 r160..118 m200 =200'); end;

    [Test]
    procedure S_D18_A41() begin Same('S', 18, 41, 'r200..234 r200..160 r200 r160..118 m200 =200'); end;
}
