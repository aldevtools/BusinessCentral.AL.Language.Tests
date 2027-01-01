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
// changed the link (without/with OnAfterGetCurrRecord). L_ and B_ the part went to its last line first (B_ and
// back to the held one) before the link changed.
// <Steps>_<Above1>_<Below1>_200_<Below2> and HXWV_<Above1>_<Below1>_<Above2>_<Below2>: one letter is one step, and
// the lines are around 700. Above1/Below1 = lines above/below line 700 under the first header; the second view has
// 200 (HXWV: Above2) lines above line 701 and Below2 below it. Grid_D<n>: n lines from the landed line downward.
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
    local procedure Compact(Source: Text): Text
    begin
        exit(CompactRange(Source, 99, 302));
    end;

    local procedure CompactRange(Source: Text; FromNo: Integer; ToNo: Integer) Result: Text
    var
        Token: Text;
        FirstNo: Integer;
        LastNo: Integer;
        No: Integer;
        i: Integer;
    begin
        for i := FromNo to ToNo do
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

    [Test]
    procedure H_D20_A0() begin Same('H', 20, 0, 'r201..239 m201 =201'); end;

    // L: the part goes to its last line. B: and back to the held line. Then the action changes the link.
    local procedure FromLast(Kind: Text[1]; Above1: Integer; Below1: Integer; Held: Integer; Above2: Integer; Below2: Integer; Expected: Text)
    begin
        Start(Above1, Below1, Above2, Below2);
        Hold(Held);
        Host.Lines.Last();
        if Kind = 'B' then begin
            Host.Lines.GoToKey(Held);
            Shown('back');
        end else
            Shown('last');
        Host.Chg.Invoke();
        Shown('load');
        WalkBoth();
        Finish(Expected);
    end;

    [Test]
    procedure L_20_0_D5_A50()
    begin
        FromLast('L', 20, 0, 160, 50, 4,
            '|open:r160..198 m160 =160|goto: =160|last:r198..200 c0 m200 =200|load:r201..209 r201..161 r201 r161..101 m201 =201|next:moves=5 =0|prev:moves=55 =101');
    end;

    [Test]
    procedure B_50_50_D5_A50()
    begin
        FromLast('B', 50, 50, 200, 50, 4,
            '|open:r100..138 m100 =100|goto:m102 m104..136 r138..178 m138..176 r178..218 m178..200 =200|back:r218..300 c0 m300 m100..200 =200|load:r201..209 r201..161 r201 r161..101 m201 =201|next:moves=5 =0|prev:moves=55 =101');
    end;

    [Test]
    procedure B_50_9_D10_A50()
    begin
        FromLast('B', 50, 9, 200, 50, 9,
            '|open:r100..138 m100 =100|goto:m102 m104..136 r138..178 m138..176 r178..218 m178..200 =200|back:r218 c0 m218 m100..200 =200|load:r201..219 r201..161 r201 r161..101 m201 =201|next:moves=10 =0|prev:moves=60 =101');
    end;

    // One letter of Steps is one step; the lines are around 700. H: GoToKey(700) of the part. L, F, N, P: Last, First,
    // Next, Previous of the part. X, K: an action sets the link to D2, to D1. S: an action that changes nothing.
    // 1, 2: the host goes to D1, to D2. W, V: Next to the blank line, Previous to the first line (BlankRun only).
    local procedure Step(Name: Text[1])
    begin
        case Name of
            'H':
                Host.Lines.GoToKey(700);
            'L':
                Host.Lines.Last();
            'F':
                Host.Lines.First();
            'N':
                Host.Lines.Next();
            'P':
                Host.Lines.Previous();
            'X':
                Host.Chg.Invoke();
            'K':
                Host.Back.Invoke();
            'S':
                Host.Ok.Invoke();
            '1':
                Host.GoToKey('D1');
            '2':
                Host.GoToKey('D2');
        end;
    end;

    local procedure OpenAt700(Above1: Integer; Below1: Integer; Above2: Integer; Below2: Integer)
    var
        Data: Codeunit "PLS Data";
    begin
        Data.MakeAt(700, Above1, Below1, Above2, Below2);
        Out := '';
        Clear(Host);
        Log.Reset();
        Host.OpenEdit();
    end;

    local procedure StepRun(Steps: Text; Above1: Integer; Below1: Integer; Above2: Integer; Below2: Integer; Expected: Text)
    var
        i: Integer;
    begin
        OpenAt700(Above1, Below1, Above2, Below2);
        Shown('O');
        for i := 1 to StrLen(Steps) do begin
            Step(CopyStr(Steps, i, 1));
            Shown(CopyStr(Steps, i, 1));
        end;
        Host.Close();
        Assert.AreEqual(Expected, CompactRange(Out, 290, 830), 'rows the part read');
    end;

    // The same steps, but only the last one is written: what it reads and the line shown after it.
    local procedure LastStep(Steps: Text; Above1: Integer; Below1: Integer; Above2: Integer; Below2: Integer; Expected: Text)
    var
        i: Integer;
    begin
        OpenAt700(Above1, Below1, Above2, Below2);
        for i := 1 to StrLen(Steps) - 1 do begin
            Step(CopyStr(Steps, i, 1));
            Log.Take();
        end;
        Step(CopyStr(Steps, StrLen(Steps), 1));
        Shown(CopyStr(Steps, StrLen(Steps), 1));
        Host.Close();
        Assert.AreEqual(Expected, CompactRange(Out, 290, 830), 'rows the last step read');
    end;

    // Last and a move up past the rows held, then an action: every line above the line is counted again.
    [Test]
    procedure HLHX_50_50_200_4()
    begin
        LastStep('HLHX', 50, 50, 200, 4, '|X:r701..709 r701..661 r701 r661..581 m701 =701');
    end;

    [Test]
    procedure HLHX_60_50_200_4()
    begin
        LastStep('HLHX', 60, 50, 200, 4, '|X:r701..709 r701..661 r701 r661..581 m701 =701');
    end;

    [Test]
    procedure HLHX_61_50_200_4()
    begin
        LastStep('HLHX', 61, 50, 200, 4, '|X:r701..709 r701..661 r701 r661..581 m701 =701');
    end;

    [Test]
    procedure HLHX_100_50_200_4()
    begin
        LastStep('HLHX', 100, 50, 200, 4, '|X:r701..709 r701..661 r701 r661..581 m701 =701');
    end;

    [Test]
    procedure HLHS_100_50_0_0()
    begin
        LastStep('HLHS', 100, 50, 0, 0, '|S:r700..738 r700..660 r700 r660..580 m700 =700');
    end;

    // A second page downward after the action: read with 1 to 5 lines counted above the line, not with 6.
    [Test]
    procedure HX_1_0_50_40()
    begin
        LastStep('HX', 1, 0, 50, 40, '|X:r701..739 r701..661 r701 r661..621 r701 r739..779 m701 =701');
    end;

    [Test]
    procedure HX_2_0_50_22()
    begin
        LastStep('HX', 2, 0, 50, 22, '|X:r701..739 r701..661 r701 r661..621 r701 r739..745 m701 =701');
    end;

    [Test]
    procedure HX_3_0_50_20()
    begin
        LastStep('HX', 3, 0, 50, 20, '|X:r701..739 r701..661 r701 r661..621 r701 r739..741 m701 =701');
    end;

    [Test]
    procedure HX_3_0_50_21()
    begin
        LastStep('HX', 3, 0, 50, 21, '|X:r701..739 r701..661 r701 r661..621 r701 r739..743 m701 =701');
    end;

    [Test]
    procedure HX_4_0_50_40()
    begin
        LastStep('HX', 4, 0, 50, 40, '|X:r701..739 r701..661 r701 r661..621 r701 r739..779 m701 =701');
    end;

    [Test]
    procedure HX_5_0_50_60()
    begin
        LastStep('HX', 5, 0, 50, 60, '|X:r701..739 r701..661 r701 r661..621 r701 r739..779 m701 =701');
    end;

    [Test]
    procedure HX_6_0_50_40()
    begin
        LastStep('HX', 6, 0, 50, 40, '|X:r701..739 r701..661 r701 r661..621 m701 =701');
    end;

    // The same second page in views with fewer lines above the line, and with more lines below it.
    [Test]
    procedure HX_1_0_0_20()
    begin
        LastStep('HX', 1, 0, 0, 20, '|X:r701..739 r701 r739..741 m701 =701');
    end;

    [Test]
    procedure HX_2_0_1_24()
    begin
        LastStep('HX', 2, 0, 1, 24, '|X:r701..739 r701..699 r701 r739..749 m701 =701');
    end;

    [Test]
    procedure HX_4_0_10_60()
    begin
        LastStep('HX', 4, 0, 10, 60, '|X:r701..739 r701..681 r701 r739..779 m701 =701');
    end;

    [Test]
    procedure HX_3_0_19_40()
    begin
        LastStep('HX', 3, 0, 19, 40, '|X:r701..739 r701..663 r701 r739..779 m701 =701');
    end;

    [Test]
    procedure HX_5_0_20_24()
    begin
        LastStep('HX', 5, 0, 20, 24, '|X:r701..739 r701..661 r701 r739..749 m701 =701');
    end;

    [Test]
    procedure HX_2_0_50_60()
    begin
        LastStep('HX', 2, 0, 50, 60, '|X:r701..739 r701..661 r701 r661..621 r701 r739..779 m701 =701');
    end;

    [Test]
    procedure HX_3_0_50_22()
    begin
        LastStep('HX', 3, 0, 50, 22, '|X:r701..739 r701..661 r701 r661..621 r701 r739..745 m701 =701');
    end;

    // Last, then a move up past the lines held, onto a line with few lines above it.
    [Test]
    procedure HLHX_1_40_200_4()
    begin
        LastStep('HLHX', 1, 40, 200, 4, '|X:r701..709 r701..661 r701 r661..621 m701 =701');
    end;

    [Test]
    procedure HLHX_5_40_200_4()
    begin
        LastStep('HLHX', 5, 40, 200, 4, '|X:r701..709 r701..661 r701 r661..621 m701 =701');
    end;

    [Test]
    procedure HLHX_6_40_200_4()
    begin
        LastStep('HLHX', 6, 40, 200, 4, '|X:r701..709 r701..661 r701 r661..621 m701 =701');
    end;

    [Test]
    procedure HLHX_19_40_200_4()
    begin
        LastStep('HLHX', 19, 40, 200, 4, '|X:r701..709 r701..661 r701 r661..621 m701 =701');
    end;

    // One move at a time. Written: each move that reads more than the line shown.
    local procedure BlankWalk(Forward: Boolean) Extra: Text
    var
        Moved: Boolean;
        Reads: Text;
        Row: Text;
        n: Integer;
    begin
        repeat
            if Forward then
                Moved := Host.Lines.Next()
            else
                Moved := Host.Lines.Previous();
            Reads := Log.Take();
            Row := Host.Lines."Line No.".Value();
            if Moved then
                n += 1;
            if not Plain(Reads, Row) then
                Extra += ' [' + Format(n) + ' at ' + Row + ': ' + Reads + ']';
        until (not Moved) or (Forward and (Row in ['', '0'])) or (n > 150);
        Extra += ' n' + Format(n);
    end;

    // The part goes to line 700, then the steps. Each step is written with its reads and the line shown after it.
    local procedure BlankRun(Steps: Text; Above1: Integer; Below1: Integer; Above2: Integer; Below2: Integer; Expected: Text)
    var
        Name: Text[1];
        Walked: Text;
        Compacted: Text;
        i: Integer;
        No: Integer;
    begin
        OpenAt700(Above1, Below1, Above2, Below2);
        Log.Take();
        for i := 1 to StrLen(Steps) do begin
            Name := CopyStr(Steps, i, 1);
            Walked := '';
            case Name of
                'W':
                    Walked := BlankWalk(true);
                'V':
                    Walked := BlankWalk(false);
                else
                    Step(Name);
            end;
            if Name = 'H' then
                Log.Take()
            else
                Out += '|' + Name + ':' + Log.Take() + Walked + ' =' + Host.Lines."Line No.".Value();
        end;
        Host.Close();
        // "rX rX cX" is written mX; a run of them stays as it is.
        Compacted := Out;
        for No := 290 to 1200 do
            Compacted := Compacted.Replace(StrSubstNo('r%1 r%1 c%1', No), 'm' + Format(No));
        Assert.AreEqual(Expected, Compacted, 'rows the part read');
    end;

    // The part stands on line 200 with Above1 lines above it. An action links it to a view with 50 lines above the
    // landed line and Down lines from it downward. Then Next to the blank line and Previous to the first line. P[] holds
    // the reads of the Previous that does not move: it is empty when the page above was already read.
    local procedure GridCell(Above1: Integer; Down: Integer) Result: Text
    var
        Data: Codeunit "PLS Data";
        Moves: Integer;
    begin
        Data.Make(Above1, 0, 50, Down - 1);
        Clear(Host);
        Log.Reset();
        Host.OpenEdit();
        Host.Lines.GoToKey(200);
        Log.Take();
        Host.Chg.Invoke();
        Log.Take();
        while Host.Lines.Next() do begin
            Moves += 1;
            Log.Take();
        end;
        Result := 'N[' + Log.Take() + ']';
        while Host.Lines.Previous() do begin
            Moves += 1;
            Log.Take();
        end;
        Result += 'P[' + Log.Take() + '] m' + Format(Moves);
        Host.Close();
    end;

    // Above1 = 1..20 lines above. Neighbors with the same result are written once: |first-last:result.
    local procedure Grid(Down: Integer; Expected: Text)
    var
        Result: Text;
        Previous: Text;
        Written: Text;
        Above1: Integer;
        First: Integer;
    begin
        First := 1;
        for Above1 := 1 to 20 do begin
            Result := GridCell(Above1, Down);
            if (Above1 > 1) and (Result <> Previous) then begin
                Written += GridRange(First, Above1 - 1) + Previous;
                First := Above1;
            end;
            Previous := Result;
        end;
        Written += GridRange(First, 20) + Previous;
        Assert.AreEqual(Expected, Written, 'reads at the blank line by the lines above');
    end;

    local procedure GridRange(First: Integer; Last: Integer): Text
    begin
        if First = Last then
            exit('|' + Format(First) + ':');
        exit('|' + Format(First) + '-' + Format(Last) + ':');
    end;

    [Test]
    procedure Grid_D1() begin Grid(1, '|1-20:N[]P[] m52'); end;

    [Test]
    procedure Grid_D2() begin Grid(2, '|1-20:N[]P[] m54'); end;

    [Test]
    procedure Grid_D3() begin Grid(3, '|1-20:N[]P[] m56'); end;

    [Test]
    procedure Grid_D4() begin Grid(4, '|1-18:N[]P[] m58|19:N[]P[r119..101] m48|20:N[]P[] m58'); end;

    [Test]
    procedure Grid_D5() begin Grid(5, '|1-17:N[]P[] m60|18-19:N[]P[r119..101] m50|20:N[]P[] m60'); end;

    [Test]
    procedure Grid_D6() begin Grid(6, '|1-16:N[]P[] m62|17-19:N[]P[r119..101] m52|20:N[]P[] m62'); end;

    [Test]
    procedure Grid_D7() begin Grid(7, '|1-15:N[]P[] m64|16-19:N[]P[r119..101] m54|20:N[]P[] m64'); end;

    [Test]
    procedure Grid_D8() begin Grid(8, '|1-14:N[]P[] m66|15-19:N[]P[r119..101] m56|20:N[]P[] m66'); end;

    [Test]
    procedure Grid_D9() begin Grid(9, '|1-13:N[]P[] m68|14-19:N[]P[r119..101] m58|20:N[]P[] m68'); end;

    [Test]
    procedure Grid_D10() begin Grid(10, '|1-12:N[]P[] m70|13-19:N[]P[r119..101] m60|20:N[]P[] m70'); end;

    [Test]
    procedure Grid_D11() begin Grid(11, '|1-11:N[]P[] m72|12-19:N[]P[r119..101] m62|20:N[]P[] m72'); end;

    [Test]
    procedure Grid_D12() begin Grid(12, '|1-10:N[]P[] m74|11-19:N[]P[r119..101] m64|20:N[]P[] m74'); end;

    [Test]
    procedure Grid_D13() begin Grid(13, '|1-9:N[]P[] m76|10-19:N[]P[r119..101] m66|20:N[]P[] m76'); end;

    [Test]
    procedure Grid_D14() begin Grid(14, '|1-8:N[]P[] m78|9-19:N[]P[r119..101] m68|20:N[]P[] m78'); end;

    [Test]
    procedure Grid_D15() begin Grid(15, '|1-7:N[]P[] m80|8-19:N[]P[r119..101] m70|20:N[]P[] m80'); end;

    [Test]
    procedure Grid_D16() begin Grid(16, '|1-6:N[]P[] m82|7-19:N[]P[r119..101] m72|20:N[]P[] m82'); end;

    [Test]
    procedure Grid_D17() begin Grid(17, '|1-5:N[]P[] m84|6-19:N[]P[r119..101] m74|20:N[]P[] m84'); end;

    [Test]
    procedure Grid_D18() begin Grid(18, '|1-4:N[]P[] m86|5-19:N[]P[r119..101] m76|20:N[]P[] m86'); end;

    [Test]
    procedure Grid_D19() begin Grid(19, '|1-3:N[]P[] m88|4-19:N[]P[r119..101] m78|20:N[]P[] m88'); end;

    [Test]
    procedure Grid_D20() begin Grid(20, '|1-2:N[]P[] m90|3-19:N[]P[r119..101] m80|20:N[]P[] m90'); end;

    [Test]
    procedure Grid_D21() begin Grid(21, '|1:N[]P[] m92|2-19:N[]P[r119..101] m82|20:N[]P[] m92'); end;

    [Test]
    procedure H2S_50_50_200_0()
    begin
        StepRun('H2S', 50, 50, 200, 0,
            '|O:r600..638 m600 =600|H:m602 m604..636 r638..678 m638..676 r678..718 m678..700 =700|2:r701..661 m701 =701|S:r701..661 r701 r661..621 r701 r621..581 m701 =701');
    end;

    [Test]
    procedure H2S_50_50_200_4()
    begin
        StepRun('H2S', 50, 50, 200, 4,
            '|O:r600..638 m600 =600|H:m602 m604..636 r638..678 m638..676 r678..718 m678..700 =700|2:r701..709 r701..661 m701 =701|S:r701..709 r701..661 r701 r661..581 m701 =701');
    end;

    [Test]
    procedure H2S_9_0_200_50()
    begin
        StepRun('H2S', 9, 0, 200, 50,
            '|O:r682..700 m682 =682|H:m684 m686..700 =700|2:r701..739 r701..661 m701 =701|S:r701..739 r701..661 r701 r661..581 m701 =701');
    end;

    [Test]
    procedure HLHX_20_40_200_4()
    begin
        StepRun('HLHX', 20, 40, 200, 4,
            '|O:r660..698 m660 =660|H:m662 m664..696 r698..738 m698..700 =700|L:r738..780 c0 m780 =780|H:m660 m662..700 =700|X:r701..709 r701..661 r701 r661..581 m701 =701');
    end;

    [Test]
    procedure HX_150_0_200_4()
    begin
        StepRun('HX', 150, 0, 200, 4,
            '|O:r400..438 m400 =400|H:m402 m404..436 r438..478 m438..476 r478..518 m478..516 r518..558 m518..556 r558..598 m558..596 r598..638 m598..636 r638..678 m638..676 r678..700 m678..700 =700|X:r701..709 r701..661 r701 r661..581 m701 =701');
    end;

    [Test]
    procedure HX_19_0_200_4()
    begin
        StepRun('HX', 19, 0, 200, 4,
            '|O:r662..700 m662 =662|H:m664 m666..700 =700|X:r701..709 r701..661 r701 r661..621 m701 =701');
    end;

    [Test]
    procedure HXKS_50_50_200_4()
    begin
        StepRun('HXKS', 50, 50, 200, 4,
            '|O:r600..638 m600 =600|H:m602 m604..636 r638..678 m638..676 r678..718 m678..700 =700|X:r701..709 r701..661 m701 =701|K:r702..740 r702..662 r702 r662..600 m702 =702|S:r702..740 r702..662 r702 r662..600 m702 =702');
    end;

    [Test]
    procedure HXNS_19_0_200_14()
    begin
        StepRun('HXNS', 19, 0, 200, 14,
            '|O:r662..700 m662 =662|H:m664 m666..700 =700|X:r701..729 r701..661 r701 r661..621 m701 =701|N:m703 =703|S:r703..729 r703..663 r703 r663..583 m703 =703');
    end;

    [Test]
    procedure HXS_20_0_200_50()
    begin
        StepRun('HXS', 20, 0, 200, 50,
            '|O:r660..698 m660 =660|H:m662 m664..696 r698..700 m698..700 =700|X:r701..739 r701..661 r701 r661..581 m701 =701|S:r701..739 r701..661 r701 r661..581 m701 =701');
    end;

    [Test]
    procedure LFNX_30_0_200_4()
    begin
        StepRun('LFNX', 30, 0, 200, 4,
            '|O:r640..678 m640 =640|L:r678..700 c0 m700 =700|F:m640 =640|N:m642 =642|X:r643..681 r643..603 r643 r603..563 r643 r681..709 m643 =643');
    end;

    [Test]
    procedure HXWV_17_0_50_4()
    begin
        BlankRun('HXWV', 17, 0, 50, 4,
            '|X:r701..709 r701..661 r701 r661..621 m701 =701|W: [5 at 0: c0 r621..601] n5 =0|V: n55 =601');
    end;

    [Test]
    procedure HXWV_18_0_50_4()
    begin
        BlankRun('HXWV', 18, 0, 50, 4,
            '|X:r701..709 r701..661 r701 r661..621 m701 =701|W: n5 =0|V: [45 at 621: r619..601] n45 =621');
    end;

    [Test]
    procedure HXWV_1_0_50_20()
    begin
        BlankRun('HXWV', 1, 0, 50, 20,
            '|X:r701..739 r701..661 r701 r661..621 r701 r739..741 m701 =701|W: [21 at 0: c0 r621..601] n21 =0|V: n71 =601');
    end;

    [Test]
    procedure HXWV_17_0_90_0()
    begin
        BlankRun('HXWV', 17, 0, 90, 0,
            '|X:r701..661 r701 r661..621 r701 r621..581 m701 =701|W: [1 at 0: c0 r581..541] n1 =0|V: [81 at 541: r539..521] n81 =541');
    end;

    [Test]
    procedure HXWV_20_0_90_2()
    begin
        BlankRun('HXWV', 20, 0, 90, 2,
            '|X:r701..705 r701..661 r701 r661..621 r701 r621..581 m701 =701|W: n3 =0|V: [63 at 581: r579..541] n63 =581');
    end;

    [Test]
    procedure HXLWV_9_0_50_4()
    begin
        BlankRun('HXLWV', 9, 0, 50, 4,
            '|X:r701..709 r701..661 r701 r661..621 m701 =701|L:c0 r621..601 m709 =709|W: n1 =0|V: n55 =601');
    end;

    [Test]
    procedure HXWPWV_9_0_90_4()
    begin
        BlankRun('HXWPWV', 9, 0, 90, 4,
            '|X:r701..709 r701..661 r701 r661..621 m701 =701|W: [5 at 0: c0 r621..581] n5 =0|P:m709 =709|W: n1 =0|V: [65 at 581: r579..541] n65 =581');
    end;

    [Test]
    procedure HXWPSWV_9_0_90_4()
    begin
        BlankRun('HXWPSWV', 9, 0, 90, 4,
            '|X:r701..709 r701..661 r701 r661..621 m701 =701|W: [5 at 0: c0 r621..581] n5 =0|P:m709 =709|S:r709..669 r709 r669..629 r709 r629..589 m709 =709|W: n1 =0|V: [61 at 589: r587..549] n61 =589');
    end;
}
