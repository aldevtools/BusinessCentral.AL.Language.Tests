// The third shared trace, for a test file with a third private log (the first two use "SH Trace" and "SH Trace 2"): each log moves to its own trace, so their lines no
// longer mix. It has the lines, the separator and the member names of "SH Trace" (Add, Joined, Take, Get, Dump, Text, Clear, Wipe,
// Count, SetSeparator), without the table and the answers, and one more thing: a mode, a number that a subscriber or a handler reads
// while the test runs (SetMode, Mode, GetMode). AL has no overloads, so Reset takes the mode: Reset(0) is a trace with no mode.
// Reset(n) empties the lines, sets the mode n and restores the default format ('a;b;'); SetMode(n) changes the mode only.
// A test calls Reset(...) first: the instance lives as long as the session and every test codeunit of the session shares it.
// singleinstance-shared-on-purpose: the trace is one fixture for every test codeunit that uses it; each test calls Reset(...) first.
codeunit 53003 "SH Trace 3"
{
    SingleInstance = true;

    var
        Lines: List of [Text];
        CurrentMode: Integer;
        Separator: Text;
        SeparatorBetween: Boolean;
        Custom: Boolean;

    procedure Reset(NewMode: Integer)
    begin
        Clear();
        CurrentMode := NewMode;
        Custom := false;
    end;

    /// Sets the format of Joined(), Take() and the aliases below, until the next Reset(...). Between = false: every line is followed by
    /// Sep ('a;b;' for ';'). Between = true: Sep is put between the lines only ('a;b' for ';'). The default is Sep ';', Between = false.
    procedure SetSeparator(Sep: Text; Between: Boolean)
    begin
        Separator := Sep;
        SeparatorBetween := Between;
        Custom := true;
    end;

    procedure SetMode(NewMode: Integer)
    begin
        CurrentMode := NewMode;
    end;

    procedure Mode(): Integer
    begin
        exit(CurrentMode);
    end;

    procedure GetMode(): Integer
    begin
        exit(CurrentMode);
    end;

    procedure Add(Line: Text)
    begin
        Lines.Add(Line);
    end;

    procedure Count(): Integer
    begin
        exit(Lines.Count());
    end;

    /// The lines joined as 'a;b;c;' (every line ends with a semicolon), or in the format SetSeparator chose.
    procedure Joined() Result: Text
    var
        Line: Text;
    begin
        foreach Line in Lines do
            if not Custom then
                Result += Line + ';'
            else
                if SeparatorBetween then begin
                    if Result <> '' then
                        Result += Separator;
                    Result += Line;
                end else
                    Result += Line + Separator;
    end;

    /// The lines as Joined(), then the trace is emptied (the mode stays).
    procedure Take() Result: Text
    begin
        Result := Joined();
        Clear();
    end;

    /// The lines as Joined(), and the trace keeps them.
    procedure Get(): Text
    begin
        exit(Joined());
    end;

    /// The lines as Joined(), and the trace keeps them.
    procedure Dump(): Text
    begin
        exit(Joined());
    end;

    /// The lines as Joined(), and the trace keeps them.
    procedure Text(): Text
    begin
        exit(Joined());
    end;

    /// Empties the lines. The mode stays.
    procedure Clear()
    begin
        if Lines.Count() > 0 then
            Lines.RemoveRange(1, Lines.Count());
    end;

    /// Empties the lines, like Clear().
    procedure Wipe()
    begin
        Clear();
    end;
}
