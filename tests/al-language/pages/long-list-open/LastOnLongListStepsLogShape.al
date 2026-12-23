// Fixtures used: log codeunit 53670 of the LastOnLongListSteps* probe files. It only shortens a log text.

codeunit 53670 "LAL Log Shape"
{
    // A log of N entries as "N:entries". A block of entries that repeats 3 or more times, each time with every row number one higher,
    // is written once as {block}xTIMES with the row numbers of the first time.
    procedure Shrink(Log: Text): Text
    var
        Tokens: List of [Text];
        Result: Text;
        Count: Text;
        At: Integer;
        Size: Integer;
        BestSize: Integer;
        Times: Integer;
        BestTimes: Integer;
        i: Integer;
    begin
        At := StrPos(Log, ':');
        Count := CopyStr(Log, 1, At);
        if CopyStr(Log, At + 1) = '' then
            exit(Log);
        Tokens := CopyStr(Log, At + 1).Split(';');
        At := 1;
        while At <= Tokens.Count() do begin
            BestSize := 1;
            BestTimes := 1;
            for Size := 1 to 12 do begin
                Times := 1;
                while Repeats(Tokens, At, Size, Times) do
                    Times += 1;
                if (Times >= 3) and (Times * Size > BestTimes * BestSize) then begin
                    BestSize := Size;
                    BestTimes := Times;
                end;
            end;
            if Result <> '' then
                Result += ';';
            if BestTimes = 1 then
                Result += Tokens.Get(At)
            else begin
                Result += '{' + Tokens.Get(At);
                for i := 1 to BestSize - 1 do
                    Result += ';' + Tokens.Get(At + i);
                Result += '}x' + Format(BestTimes);
            end;
            At += BestSize * BestTimes;
        end;
        exit(Count + Result);
    end;

    local procedure Repeats(Tokens: List of [Text]; At: Integer; Size: Integer; Times: Integer): Boolean
    var
        i: Integer;
        Before: Text;
        After: Text;
        BeforeRow: Integer;
        AfterRow: Integer;
    begin
        if At + (Times + 1) * Size - 1 > Tokens.Count() then
            exit(false);
        for i := 0 to Size - 1 do begin
            Before := Tokens.Get(At + (Times - 1) * Size + i);
            After := Tokens.Get(At + Times * Size + i);
            if Evaluate(BeforeRow, CopyStr(Before, 2)) and Evaluate(AfterRow, CopyStr(After, 2)) then begin
                if (CopyStr(Before, 1, 1) <> CopyStr(After, 1, 1)) or (AfterRow <> BeforeRow + 1) then
                    exit(false);
            end else
                if Before <> After then
                    exit(false);
        end;
        exit(true);
    end;
}
