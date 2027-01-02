// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-al-control-statements#for-to-downto-control-structure
// Scope: in-scope (Cloud-compatible)
// Fixtures used: ALT Universal (60000), Probe Observer (69160), ALTFixtureCleanup
// Area: a `for` loop with a Decimal that has a fraction or does not fit the loop variable. Start and end x `to` and `downto` x loop variable
//   (Decimal as a local, a global, an array element, a var parameter and a field; Integer, BigInteger, Byte, Char, Option) x the type of the
//   bound, a body that moves the variable or the end, the order in which the bounds are read, and the variable after an error.
//   A cell lists the variable in each round, then `after` and the variable. An error ends it with `overflow <value> to <type>`, or its text.
//   Skipped: an Enum or Boolean variable.
// BC versions: 27, 28, 29 by CI
codeunit 85377 "DEC ForLoop Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        FixtureCleanup: Codeunit ALTFixtureCleanup;
        Observer: Codeunit "Probe Observer";
        Rounds: Text;
        Global: Decimal;

    local procedure Initialize()
    begin
        FixtureCleanup.Initialize();
        Clear(Observer);
        Rounds := '';
    end;

    local procedure Show(Value: Decimal)
    begin
        Rounds += Format(Value, 0, 9) + ';';
    end;

    local procedure After(Value: Decimal)
    begin
        Rounds += ' after ' + Format(Value, 0, 9);
    end;

    /// A bound that notes when it is read.
    local procedure Read(Value: Decimal): Decimal
    begin
        Rounds += '(' + Format(Value, 0, 9) + ')';
        exit(Value);
    end;

    local procedure Cell(Name: Text; Returned: Boolean; Expected: Text)
    var
        ErrorText: Text;
        Pos: Integer;
    begin
        if not Returned then begin
            ErrorText := GetLastErrorText();
            Pos := StrPos(ErrorText, ' value ');
            if StrPos(ErrorText, 'Overflow under conversion of') = 1 then
                ErrorText := 'overflow ' + CopyStr(ErrorText, Pos + 7);
            Rounds += ' ' + ErrorText;
        end;
        Observer.Observe(Name, Rounds);
        Observer.Expect(Name, Expected);
        Rounds := '';
    end;

    local procedure DecimalTo(Start: Decimal; Stop: Decimal; Expected: Text)
    var
        X: Decimal;
    begin
        for X := Start to Stop do
            Show(X);
        After(X);
        Cell(Format(Start, 0, 9) + ' to ' + Format(Stop, 0, 9), true, Expected);
    end;

    local procedure DecimalDownTo(Start: Decimal; Stop: Decimal; Expected: Text)
    var
        X: Decimal;
    begin
        for X := Start downto Stop do
            Show(X);
        After(X);
        Cell(Format(Start, 0, 9) + ' downto ' + Format(Stop, 0, 9), true, Expected);
    end;

    [Test]
    // CLAIM: a Decimal loop variable takes the start with its fraction and goes up by 1 while it is not past the end; an end that is met leaves the variable there, one that is not met leaves it one step past.
    procedure For_DecimalVariable_To_StepsByOneFromTheFraction()
    begin
        Initialize();

        DecimalTo(1.5, 4, '1.5;2.5;3.5; after 4.5');
        DecimalTo(1.5, 4.5, '1.5;2.5;3.5;4.5; after 4.5');
        DecimalTo(1.5, 4.4, '1.5;2.5;3.5; after 4.5');
        DecimalTo(1, 3.5, '1;2;3; after 4');
        DecimalTo(0.1, 2.05, '0.1;1.1; after 2.1');
        DecimalTo(-1.5, 1.5, '-1.5;-0.5;0.5;1.5; after 1.5');
        DecimalTo(2.5, 2.5, '2.5; after 2.5');
        DecimalTo(2.4, 2.5, '2.4; after 3.4');
        DecimalTo(2.5, 2.4, ' after 2.5');
        DecimalTo(0.000000000000000001, 2, '0.000000000000000001;1;2; after 2');

        Observer.Verify();
    end;

    [Test]
    // CLAIM: `downto` mirrors `to` with a step of -1.
    procedure For_DecimalVariable_DownTo_StepsByMinusOneFromTheFraction()
    begin
        Initialize();

        DecimalDownTo(4, 1.5, '4;3;2; after 1');
        DecimalDownTo(4.5, 1.5, '4.5;3.5;2.5;1.5; after 1.5');
        DecimalDownTo(3.5, 1, '3.5;2.5;1.5; after 0.5');
        DecimalDownTo(-1.5, -4.5, '-1.5;-2.5;-3.5;-4.5; after -4.5');
        DecimalDownTo(2.5, 2.4, '2.5; after 1.5');
        DecimalDownTo(2.4, 2.5, ' after 2.4');

        Observer.Verify();
    end;

    [Test]
    // CLAIM: the next round starts from the value the body left in the variable; a body that puts it at or behind the end is the last round and the variable keeps that value. The end is read once, before the first round.
    procedure For_DecimalVariable_BodyMovesIt_NextRoundStartsThere()
    var
        X: Decimal;
        Stop: Decimal;
        Round: Integer;
    begin
        Initialize();

        for X := 1.5 to 6.5 do begin
            Show(X);
            X += 1;
        end;
        After(X);
        Cell('body adds 1', true, '1.5;3.5;5.5; after 6.5');

        for X := 1 to 4 do begin
            Show(X);
            X += 0.5;
        end;
        After(X);
        Cell('body adds a half', true, '1;2.5;4; after 4.5');

        for X := 1 to 4 do begin
            Show(X);
            X += 5;
        end;
        After(X);
        Cell('body jumps past the end', true, '1; after 6');

        for X := 1.5 to 4.5 do begin
            Round += 1;
            Show(X);
            if Round = 2 then
                X := 1;
        end;
        After(X);
        Cell('body goes back', true, '1.5;2.5;2;3;4; after 5');

        Stop := 4.5;
        for X := 1.5 to Stop do begin
            Show(X);
            Stop := 1;
        end;
        After(X);
        Cell('body changes the end', true, '1.5;2.5;3.5;4.5; after 4.5');

        for X := 1.5 to 4.7 do begin
            if X = 2.5 then
                continue;
            Show(X);
        end;
        After(X);
        Cell('continue', true, '1.5;3.5;4.5; after 5.5');

        for X := 1.5 to 4.7 do begin
            if X > 3 then
                break;
            Show(X);
        end;
        After(X);
        Cell('break', true, '1.5;2.5; after 3.5');

        Observer.Verify();
    end;

    local procedure VarParameter(var X: Decimal)
    begin
        for X := 1.5 to 3 do
            Show(X);
    end;

    [Test]
    // CLAIM: a field, an array element, a global and a var parameter step like a local variable.
    procedure For_DecimalVariable_OtherPlaces_StepAlike()
    var
        Row: Record "ALT Universal";
        X: array[2] of Decimal;
        Y: Decimal;
    begin
        Initialize();

        for Row."Decimal Field" := 1.5 to 3 do
            Show(Row."Decimal Field");
        After(Row."Decimal Field");
        Cell('field', true, '1.5;2.5; after 3.5');

        for X[2] := 1.5 to 3 do
            Show(X[2]);
        After(X[2]);
        Cell('array element', true, '1.5;2.5; after 3.5');

        for Global := 1.5 to 3 do
            Show(Global);
        After(Global);
        Cell('global', true, '1.5;2.5; after 3.5');

        VarParameter(Y);
        After(Y);
        Cell('var parameter', true, '1.5;2.5; after 3.5');

        Observer.Verify();
    end;

    [Test]
    // CLAIM: a Decimal loop variable takes a bound of any other number type as its number.
    procedure For_DecimalVariable_BoundOfOtherType_TakesItsNumber()
    var
        X: Decimal;
        I: Integer;
        B: BigInteger;
        Y: Byte;
        C: Char;
        D: Duration;
        O: Option A,B,C,D;
    begin
        Initialize();
        I := 2;
        B := 2;
        Y := 2;
        C := 2;
        D := 2;
        O := O::C;

        for X := 0.5 to I do
            Show(X);
        After(X);
        Cell('Integer', true, '0.5;1.5; after 2.5');
        for X := 0.5 to B do
            Show(X);
        After(X);
        Cell('BigInteger', true, '0.5;1.5; after 2.5');
        for X := 0.5 to Y do
            Show(X);
        After(X);
        Cell('Byte', true, '0.5;1.5; after 2.5');
        for X := 0.5 to C do
            Show(X);
        After(X);
        Cell('Char', true, '0.5;1.5; after 2.5');
        for X := 0.5 to D do
            Show(X);
        After(X);
        Cell('Duration', true, '0.5;1.5; after 2.5');
        for X := 0.5 to O do
            Show(X);
        After(X);
        Cell('Option', true, '0.5;1.5; after 2.5');
        for X := I to 3.5 do
            Show(X);
        After(X);
        Cell('Integer start', true, '2;3; after 4');

        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryInteger(var X: Integer; Start: Decimal; Stop: Decimal; Up: Boolean)
    begin
        if Up then
            for X := Read(Start) to Read(Stop) do
                Show(X)
        else
            for X := Read(Start) downto Read(Stop) do
                Show(X);
    end;

    [Test]
    // CLAIM: a Decimal bound takes the type Integer of the loop variable. A bound with a fraction or outside the type raises the overflow error: the start before the end is read and before the variable changes, the end with the variable at the start.
    procedure For_IntegerVariable_DecimalBounds_ConvertedOrOverflow()
    var
        X: Integer;
    begin
        Initialize();

        X := 7;
        Cell('whole', TryInteger(X, 1, 3, true), '(1)(3)1;2;3;');
        Cell('whole downto', TryInteger(X, 3, 1, false), '(3)(1)3;2;1;');
        X := 7;
        Cell('start fraction', TryInteger(X, 1.5, 4, true), '(1.5) overflow 1.5 to System.Int32.');
        After(X);
        Cell('variable after start fraction', true, ' after 7');
        Cell('end fraction', TryInteger(X, 2, 3.5, true), '(2)(3.5) overflow 3.5 to System.Int32.');
        After(X);
        Cell('variable after end fraction', true, ' after 2');
        Cell('both fraction', TryInteger(X, 1.5, 3.5, true), '(1.5) overflow 1.5 to System.Int32.');
        Cell('downto start fraction', TryInteger(X, 3.5, 2, false), '(3.5) overflow 3.5 to System.Int32.');
        Cell('downto end fraction', TryInteger(X, 4, 1.5, false), '(4)(1.5) overflow 1.5 to System.Int32.');
        Cell('empty range with a fraction', TryInteger(X, 4, 1.5, true), '(4)(1.5) overflow 1.5 to System.Int32.');
        Cell('end outside', TryInteger(X, 1, 2147483648.0, true), '(1)(2147483648) overflow 2147483648.0 to System.Int32.');
        Cell('start outside', TryInteger(X, 2147483648.0, 1, true), '(2147483648) overflow 2147483648.0 to System.Int32.');

        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryBigInteger(var X: BigInteger; Start: Decimal; Stop: Decimal; Up: Boolean)
    begin
        if Up then
            for X := Read(Start) to Read(Stop) do
                Show(X)
        else
            for X := Read(Start) downto Read(Stop) do
                Show(X);
    end;

    [TryFunction]
    local procedure TryBigIntegerEnd(var X: BigInteger; Stop: Decimal)
    begin
        // Without Read: Format raises for a value this large.
        for X := 1 to Stop do
            Show(X);
    end;

    [Test]
    // CLAIM: a Decimal bound takes the type BigInteger of the loop variable. A bound with a fraction or outside the type raises the overflow error: the start before the end is read and before the variable changes, the end with the variable at the start.
    procedure For_BigIntegerVariable_DecimalBounds_ConvertedOrOverflow()
    var
        X: BigInteger;
    begin
        Initialize();

        X := 7;
        Cell('whole', TryBigInteger(X, 1, 3, true), '(1)(3)1;2;3;');
        Cell('whole downto', TryBigInteger(X, 3, 1, false), '(3)(1)3;2;1;');
        X := 7;
        Cell('start fraction', TryBigInteger(X, 1.5, 4, true), '(1.5) overflow 1.5 to System.Int64.');
        After(X);
        Cell('variable after start fraction', true, ' after 7');
        Cell('end fraction', TryBigInteger(X, 2, 3.5, true), '(2)(3.5) overflow 3.5 to System.Int64.');
        After(X);
        Cell('variable after end fraction', true, ' after 2');
        Cell('both fraction', TryBigInteger(X, 1.5, 3.5, true), '(1.5) overflow 1.5 to System.Int64.');
        Cell('downto start fraction', TryBigInteger(X, 3.5, 2, false), '(3.5) overflow 3.5 to System.Int64.');
        Cell('downto end fraction', TryBigInteger(X, 4, 1.5, false), '(4)(1.5) overflow 1.5 to System.Int64.');
        Cell('empty range with a fraction', TryBigInteger(X, 4, 1.5, true), '(4)(1.5) overflow 1.5 to System.Int64.');
        Cell('end outside', TryBigIntegerEnd(X, 9223372036854775808.0), ' overflow 9223372036854775810 to System.Int64.');

        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryByte(var X: Byte; Start: Decimal; Stop: Decimal; Up: Boolean)
    begin
        if Up then
            for X := Read(Start) to Read(Stop) do
                Show(X)
        else
            for X := Read(Start) downto Read(Stop) do
                Show(X);
    end;

    [Test]
    // CLAIM: a Decimal bound takes the type Byte of the loop variable. A bound with a fraction or outside the type raises the overflow error: the start before the end is read and before the variable changes, the end with the variable at the start.
    procedure For_ByteVariable_DecimalBounds_ConvertedOrOverflow()
    var
        X: Byte;
    begin
        Initialize();

        X := 7;
        Cell('whole', TryByte(X, 1, 3, true), '(1)(3)1;2;3;');
        Cell('whole downto', TryByte(X, 3, 1, false), '(3)(1)3;2;1;');
        X := 7;
        Cell('start fraction', TryByte(X, 1.5, 4, true), '(1.5) overflow 1.5 to System.Byte.');
        After(X);
        Cell('variable after start fraction', true, ' after 7');
        Cell('end fraction', TryByte(X, 2, 3.5, true), '(2)(3.5) overflow 3.5 to System.Byte.');
        After(X);
        Cell('variable after end fraction', true, ' after 2');
        Cell('both fraction', TryByte(X, 1.5, 3.5, true), '(1.5) overflow 1.5 to System.Byte.');
        Cell('downto start fraction', TryByte(X, 3.5, 2, false), '(3.5) overflow 3.5 to System.Byte.');
        Cell('downto end fraction', TryByte(X, 4, 1.5, false), '(4)(1.5) overflow 1.5 to System.Byte.');
        Cell('empty range with a fraction', TryByte(X, 4, 1.5, true), '(4)(1.5) overflow 1.5 to System.Byte.');
        Cell('end outside', TryByte(X, 1, 256.0, true), '(1)(256) overflow 256.0 to System.Byte.');
        Cell('start outside', TryByte(X, 256.0, 1, true), '(256) overflow 256.0 to System.Byte.');

        Observer.Verify();
    end;

    [TryFunction]
    local procedure TryChar(var X: Char; Start: Decimal; Stop: Decimal; Up: Boolean)
    begin
        if Up then
            for X := Read(Start) to Read(Stop) do
                Show(0 + X)
        else
            for X := Read(Start) downto Read(Stop) do
                Show(0 + X);
    end;

    [Test]
    // CLAIM: a Decimal bound takes the type Char of the loop variable. A bound with a fraction or outside the type raises the overflow error: the start before the end is read and before the variable changes, the end with the variable at the start.
    procedure For_CharVariable_DecimalBounds_ConvertedOrOverflow()
    var
        X: Char;
    begin
        Initialize();

        X := 7;
        Cell('whole', TryChar(X, 1, 3, true), '(1)(3)1;2;3;');
        Cell('whole downto', TryChar(X, 3, 1, false), '(3)(1)3;2;1;');
        X := 7;
        Cell('start fraction', TryChar(X, 1.5, 4, true), '(1.5) overflow 1.5 to System.Char.');
        After(X);
        Cell('variable after start fraction', true, ' after 7');
        Cell('end fraction', TryChar(X, 2, 3.5, true), '(2)(3.5) overflow 3.5 to System.Char.');
        After(X);
        Cell('variable after end fraction', true, ' after 2');
        Cell('both fraction', TryChar(X, 1.5, 3.5, true), '(1.5) overflow 1.5 to System.Char.');
        Cell('downto start fraction', TryChar(X, 3.5, 2, false), '(3.5) overflow 3.5 to System.Char.');
        Cell('downto end fraction', TryChar(X, 4, 1.5, false), '(4)(1.5) overflow 1.5 to System.Char.');
        Cell('empty range with a fraction', TryChar(X, 4, 1.5, true), '(4)(1.5) overflow 1.5 to System.Char.');
        Cell('end outside', TryChar(X, 1, 65536.0, true), '(1)(65536) overflow 65536.0 to System.Char.');
        Cell('start outside', TryChar(X, 65536.0, 1, true), '(65536) overflow 65536.0 to System.Char.');

        Observer.Verify();
    end;
    [TryFunction]
    local procedure TryOption(var X: Option A,B,C,D; Start: Decimal; Stop: Decimal)
    begin
        for X := Read(Start) to Read(Stop) do
            Rounds += Format(X) + ';';
    end;

    [Test]
    // CLAIM: an Option loop variable converts its bounds as an Integer one does; the error names Int32.
    procedure For_OptionVariable_DecimalBounds_ConvertedToInteger()
    var
        X: Option A,B,C,D;
    begin
        Initialize();

        X := X::D;
        Cell('whole', TryOption(X, 1, 2), '(1)(2)B;C;');
        Cell('start fraction', TryOption(X, 0.5, 2), '(0.5) overflow 0.5 to System.Int32.');
        Cell('end fraction', TryOption(X, 0, 2.5), '(0)(2.5) overflow 2.5 to System.Int32.');

        Observer.Verify();
    end;
}
